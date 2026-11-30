"""Prepare local TOEIC Foundation course inputs into staging and upload to Supabase.

Runs 100% locally (zero LLM tokens) to:
1. Compress the 8 Listening Part 1-2 MP3 files into ``staging/media/audio/``
   with storage keys ``toeic/foundation/audio/...``.
2. Filter watermark/logo PNGs and convert kept Part 1 images to WebP in
   ``staging/media/images/`` with storage keys ``toeic/foundation/images/...``.
3. Split the 2 scanned PDFs (``1. LÝ THUYẾT VĂN PHẠM`` 87p, ``2. BÀI TẬP`` 54p)
   into 5-page PDF chunks (<= 8 MB, bitmap WebP fallback if oversized).
4. Parse all 13 text-layer PDFs in ``C. Bài Tập Làm Thêm`` into
   ``raw_extra_exercises.json``, extracting answer keys automatically from
   yellow highlight boxes or bolded option spans in ``PART 2: ĐÁP ÁN``.
5. Optionally upload media to Supabase ``flanki_media`` via ``--upload``.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import shutil
import subprocess
from collections import Counter
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any

import pymupdf
import pypdfium2 as pdfium
from PIL import Image

DEFAULT_SOURCE_DIR = Path(r"D:\TOEIC_MS_THANH_2026")
DEFAULT_MARKDOWN_DIR = Path(r"D:\TOEIC_MS_THANH_2026_MARKDOWN")
DEFAULT_STAGING_DIR = Path(r"D:\TOEIC_STAGING\grammar_course")
DEFAULT_MEDIA_OUT_DIR = DEFAULT_STAGING_DIR / "media"
MEDIA_STORAGE_PREFIX = "toeic/foundation"

_QUESTION_START_RE = re.compile(
    r"^\s*(?:Question\s+)?(\d{1,3})\.\s*(.*)$", re.IGNORECASE
)
_OPTION_MARKER_RE = re.compile(r"(?:^|\s)([A-Da-d])\.\s+")
_BARE_OPTION_LINE_RE = re.compile(r"^\s*([a-dA-D])\s+(\S.*)$")
_PART1_TEST_RE = re.compile(r"PART\s*([12])\s*[-_ ]*TEST\s*(\d+)", re.IGNORECASE)


@dataclass(frozen=True)
class PrepConfig:
    """Configuration for local TOEIC Foundation course preparation."""

    source_dir: Path = DEFAULT_SOURCE_DIR
    markdown_dir: Path = DEFAULT_MARKDOWN_DIR
    staging_dir: Path = DEFAULT_STAGING_DIR
    media_out_dir: Path = DEFAULT_MEDIA_OUT_DIR
    chunk_pages: int = 5
    max_chunk_mb: float = 8.0
    render_dpi: int = 150
    max_image_edge: int = 1600
    min_image_bytes: int = 6 * 1024
    duplicate_logo_max_bytes: int = 25 * 1024
    min_image_side: int = 45
    banner_aspect_ratio: float = 5.5
    banner_max_height: int = 65
    webp_quality: int = 85
    skip_audio: bool = False


@dataclass
class ChunkRecord:
    """Metadata for a split PDF chunk."""

    source_name: str
    kind: str  # "theory" | "practice_listening"
    chunk_index: int
    page_start: int
    page_end: int
    output_paths: list[str]
    format: str
    total_size_bytes: int


@dataclass
class ImageRecord:
    """Audit record for a kept or filtered PNG image."""

    source_rel_path: str
    sha256_prefix: str
    width: int
    height: int
    original_bytes: int
    status: str
    reason: str
    output_path: str | None = None
    output_bytes: int = 0


@dataclass
class AudioRecord:
    """Metadata for a compressed Listening MP3."""

    source_rel_path: str
    part: int
    test_num: int
    asset_key: str
    original_bytes: int
    output_path: str | None
    output_bytes: int
    status: str


@dataclass
class ParsedQuestion:
    """Structured exercise parsed from a text-layer PDF."""

    source_file: str
    topic_folder: str
    question_number: int
    prompt: str
    options: list[str]
    correct_letter: str | None
    correct_answer: str | None
    key_source: str  # "yellow_highlight" | "bold_span" | "missing"
    needs_verification: bool


def find_foundation_dir(root: Path) -> Path:
    """Locate the ``1.KHÓA TOEIC CĂN BẢN...`` directory inside [root]."""
    for entry in sorted(root.iterdir()):
        if entry.is_dir() and entry.name.startswith("1."):
            return entry
    raise FileNotFoundError(f"Foundation course folder not found in {root}")


def sha256_prefix(path: Path, length: int = 12) -> str:
    """Return short SHA-256 hex digest of a file."""
    h = hashlib.sha256()
    with path.open("rb") as f:
        while chunk := f.read(65536):
            h.update(chunk)
    return h.hexdigest()[:length]


def clean_ws(text: str) -> str:
    """Collapse arbitrary whitespace runs into single spaces."""
    return re.sub(r"\s+", " ", text).strip()


def normalize_question_options(
    body_text: str,
) -> tuple[str, list[str]] | None:
    """Split a raw question block into (prompt, [optA, optB, optC, optD])."""
    cleaned = clean_ws(body_text)
    matches = list(_OPTION_MARKER_RE.finditer(cleaned))
    # Select the last monotonic A -> B -> C -> D sequence
    by_letter: dict[str, list[re.Match[str]]] = {"A": [], "B": [], "C": [], "D": []}
    for m in matches:
        by_letter[m.group(1).upper()].append(m)
    if not all(by_letter.values()):
        return None

    # Find valid A < B < C < D starting from first plausible A after prompt text
    chosen: list[re.Match[str]] | None = None
    for ma in by_letter["A"]:
        mb = next((x for x in by_letter["B"] if x.start() > ma.end()), None)
        if not mb:
            continue
        mc = next((x for x in by_letter["C"] if x.start() > mb.end()), None)
        if not mc:
            continue
        md = next((x for x in by_letter["D"] if x.start() > mc.end()), None)
        if not md:
            continue
        chosen = [ma, mb, mc, md]
        break

    if chosen is None:
        return None

    prompt = cleaned[: chosen[0].start()].strip()
    options: list[str] = []
    for i, match in enumerate(chosen):
        start = match.end()
        end = chosen[i + 1].start() if i + 1 < len(chosen) else len(cleaned)
        opt_text = cleaned[start:end].strip()
        if not opt_text:
            return None
        options.append(opt_text)

    if not prompt:
        return None
    return prompt, options


def parse_part1_questions_from_pages(
    pages_lines: list[list[str]],
) -> dict[int, tuple[str, list[str]]]:
    """Parse numbered questions from text lines before ``PART 2``."""
    blocks: dict[int, list[str]] = {}
    current_q: int | None = None

    for lines in pages_lines:
        for raw in lines:
            line = raw.strip()
            if not line:
                continue
            upper = line.upper()
            if upper.startswith("ANH NGỮ MS THANH") or upper.startswith(
                "KHÓA GIẢI ĐỀ CĂN BẢN"
            ):
                continue
            if upper in ("PART 1:", "BÀI TẬP", "PART 2:", "ĐÁP ÁN"):
                continue
            if "BÀI TẬP" in upper and ("CÓ ĐÁP ÁN" in upper or "PART" in upper):
                continue
            m = _QUESTION_START_RE.match(line)
            if m:
                q_num = int(m.group(1))
                # Ignore stray standalone numbers from headers/footers like "2."
                rest = m.group(2).strip()
                if rest or current_q is None:
                    current_q = q_num
                    blocks.setdefault(current_q, [])
                    if rest:
                        blocks[current_q].append(rest)
                    continue
            if current_q is not None:
                bare_opt = _BARE_OPTION_LINE_RE.match(line)
                if bare_opt and bare_opt.group(1).lower() in ("a", "b", "c", "d"):
                    blocks[current_q].append(
                        f"{bare_opt.group(1)}. {bare_opt.group(2)}"
                    )
                else:
                    blocks[current_q].append(line)

    parsed: dict[int, tuple[str, list[str]]] = {}
    for q_num, q_lines in sorted(blocks.items()):
        result = normalize_question_options(" ".join(q_lines))
        if result is not None:
            parsed[q_num] = result
    return parsed


def _is_yellow_fill(fill: Any) -> bool:
    if not fill or len(fill) < 3:
        return False
    return fill[0] >= 0.9 and fill[1] >= 0.9 and fill[2] <= 0.15


def _extract_yellow_answers(
    doc: pymupdf.Document, answer_page_start: int
) -> dict[int, str]:
    """Extract {question_number: 'A'|'B'|'C'|'D'} from yellow highlights."""
    hits: list[tuple[int, float, str]] = []
    for p_idx in range(answer_page_start, len(doc)):
        page = doc[p_idx]
        for d in page.get_drawings():
            if not _is_yellow_fill(d.get("fill")):
                continue
            rect = d["rect"]
            if rect.height >= 40 or rect.width >= 300:
                continue
            inside = clean_ws(page.get_text("text", clip=rect))
            m = re.match(r"^([A-Da-d])\.\s*(.+)$", inside)
            if m:
                hits.append((p_idx, rect.y0, m.group(1).upper()))
    # Associate each yellow hit to the nearest preceding question marker on/before its y
    q_positions: list[tuple[int, float, int]] = []
    for p_idx in range(answer_page_start, len(doc)):
        page = doc[p_idx]
        for b in page.get_text("dict").get("blocks", []):
            for l in b.get("lines", []):
                txt = "".join(s["text"] for s in l.get("spans", [])).strip()
                m = _QUESTION_START_RE.match(txt)
                if m:
                    q_positions.append((p_idx, l["bbox"][1], int(m.group(1))))

    answers: dict[int, str] = {}
    for hp, hy, letter in hits:
        prev_qs = [
            (qp, qy, qn)
            for qp, qy, qn in q_positions
            if qp < hp or (qp == hp and qy <= hy + 4.0)
        ]
        if prev_qs:
            answers[prev_qs[-1][2]] = letter
    return answers


def _extract_bold_answers(
    doc: pymupdf.Document, answer_page_start: int
) -> dict[int, str]:
    """Extract {question_number: 'A'|'B'|'C'|'D'} when the answer option is bolded."""
    current_q: int | None = None
    bold_by_q: dict[int, set[str]] = {}
    seen_opts_by_q: dict[int, set[str]] = {}
    in_part2 = False

    for p_idx in range(answer_page_start, len(doc)):
        page = doc[p_idx]
        for b in page.get_text("dict").get("blocks", []):
            for l in b.get("lines", []):
                line_txt = "".join(s["text"] for s in l.get("spans", [])).strip()
                if not line_txt:
                    continue
                if "PART 2" in line_txt.upper() or "ĐÁP ÁN" in line_txt.upper():
                    in_part2 = True
                if not in_part2:
                    continue
                qm = _QUESTION_START_RE.match(line_txt)
                if qm and qm.group(2).strip():
                    current_q = int(qm.group(1))
                    bold_by_q.setdefault(current_q, set())
                    seen_opts_by_q.setdefault(current_q, set())
                if current_q is None:
                    continue
                for s in l.get("spans", []):
                    st = s["text"].strip()
                    om = re.match(r"^([A-Da-d])\.\s*", st)
                    if om:
                        letter = om.group(1).upper()
                        seen_opts_by_q[current_q].add(letter)
                        is_bold = bool(s.get("flags", 0) & 16) or (
                            "bold" in s.get("font", "").lower()
                        )
                        if is_bold:
                            bold_by_q[current_q].add(letter)

    answers: dict[int, str] = {}
    for q_num, bold_letters in bold_by_q.items():
        if len(bold_letters) == 1 and len(seen_opts_by_q.get(q_num, set())) >= 3:
            answers[q_num] = next(iter(bold_letters))
    return answers


def parse_extra_pdf(pdf_path: Path, topic_folder: str) -> list[ParsedQuestion]:
    """Parse questions and answer keys from a single text-layer PDF."""
    doc = pymupdf.open(pdf_path)
    part1_lines: list[list[str]] = []
    answer_page_start: int | None = None

    for p_idx, page in enumerate(doc):
        text = page.get_text("text")
        lines = text.splitlines()
        marker_idx = next(
            (
                i
                for i, l in enumerate(lines)
                if "PART 2:" in l.upper()
                or ("PART 2" in l.upper() and p_idx > 0)
                or l.strip().upper() == "ĐÁP ÁN"
            ),
            None,
        )
        if marker_idx is not None and answer_page_start is None:
            part1_lines.append(lines[:marker_idx])
            answer_page_start = p_idx
            break
        part1_lines.append(lines)

    parsed_qs = parse_part1_questions_from_pages(part1_lines)

    answers: dict[int, str] = {}
    key_source = "missing"
    if answer_page_start is not None:
        yellow = _extract_yellow_answers(doc, answer_page_start)
        if len(yellow) >= max(1, len(parsed_qs) // 2):
            answers = yellow
            key_source = "yellow_highlight"
        else:
            bold = _extract_bold_answers(doc, answer_page_start)
            if len(bold) >= max(1, len(parsed_qs) // 2):
                answers = bold
                key_source = "bold_span"

    results: list[ParsedQuestion] = []
    for q_num, (prompt, options) in parsed_qs.items():
        letter = answers.get(q_num)
        correct_ans = None
        if letter is not None:
            idx = ord(letter) - ord("A")
            if 0 <= idx < len(options):
                correct_ans = options[idx]
        results.append(
            ParsedQuestion(
                source_file=pdf_path.name,
                topic_folder=topic_folder,
                question_number=q_num,
                prompt=prompt,
                options=options,
                correct_letter=letter if correct_ans else None,
                correct_answer=correct_ans,
                key_source=key_source if correct_ans else "missing",
                needs_verification=correct_ans is None,
            )
        )
    return results


def compress_foundation_audio(
    foundation_src: Path, cfg: PrepConfig
) -> list[AudioRecord]:
    """Compress the 8 Listening Part 1-2 MP3s into assets/media/grammar/audio/."""
    audio_out_dir = cfg.media_out_dir / "audio"
    audio_out_dir.mkdir(parents=True, exist_ok=True)
    ffmpeg_bin = shutil.which("ffmpeg")
    records: list[AudioRecord] = []

    mp3_files = sorted(foundation_src.rglob("*.mp3"))
    for mp3 in mp3_files:
        m = _PART1_TEST_RE.search(mp3.stem)
        part = int(m.group(1)) if m else 0
        test_num = int(m.group(2)) if m else 0
        out_name = f"part{part}_test{test_num}.mp3" if m else mp3.name.lower()
        out_path = audio_out_dir / out_name
        asset_key = f"{MEDIA_STORAGE_PREFIX}/audio/{out_name}"
        orig_bytes = mp3.stat().st_size

        if cfg.skip_audio or ffmpeg_bin is None:
            status = "skipped_no_ffmpeg" if ffmpeg_bin is None else "skipped"
            records.append(
                AudioRecord(
                    source_rel_path=str(mp3.relative_to(foundation_src)),
                    part=part,
                    test_num=test_num,
                    asset_key=asset_key,
                    original_bytes=orig_bytes,
                    output_path=str(out_path) if out_path.exists() else None,
                    output_bytes=out_path.stat().st_size if out_path.exists() else 0,
                    status=status,
                )
            )
            continue

        if out_path.exists() and out_path.stat().st_size > 0:
            records.append(
                AudioRecord(
                    source_rel_path=str(mp3.relative_to(foundation_src)),
                    part=part,
                    test_num=test_num,
                    asset_key=asset_key,
                    original_bytes=orig_bytes,
                    output_path=str(out_path),
                    output_bytes=out_path.stat().st_size,
                    status="skipped_exists",
                )
            )
            continue

        subprocess.run(
            [
                ffmpeg_bin,
                "-y",
                "-i",
                str(mp3),
                "-ac",
                "1",
                "-b:a",
                "64k",
                str(out_path),
            ],
            check=True,
            capture_output=True,
            timeout=120,
        )
        records.append(
            AudioRecord(
                source_rel_path=str(mp3.relative_to(foundation_src)),
                part=part,
                test_num=test_num,
                asset_key=asset_key,
                original_bytes=orig_bytes,
                output_path=str(out_path),
                output_bytes=out_path.stat().st_size,
                status="compressed",
            )
        )
    return records


def process_listening_images(
    foundation_md: Path, cfg: PrepConfig
) -> list[ImageRecord]:
    """Filter watermark/logo PNGs from ``2. BÀI TẬP`` and convert kept ones to WebP."""
    img_dir = (
        foundation_md
        / "A. Lý Thuyết"
        / "2. BÀI TẬP VĂN PHẠM - LISTENING_artifacts"
    )
    if not img_dir.exists():
        # Docling sometimes writes directly into A. Lý Thuyết/images
        alt = foundation_md / "A. Lý Thuyết" / "images"
        img_dir = alt if alt.exists() else foundation_md

    pngs = sorted(
        p
        for p in img_dir.rglob("*.png")
        if "2." in p.parent.name or "images" in p.parent.name
    )
    # Scope specifically to Listening Part 1 images referenced in 2. BÀI TẬP VĂN PHẠM - LISTENING.md
    listening_md = foundation_md / "A. Lý Thuyết" / "2. BÀI TẬP VĂN PHẠM - LISTENING.md"
    referenced_names: list[str] = []
    if listening_md.exists():
        md_text = listening_md.read_text(encoding="utf-8")
        idx = md_text.find("PART 01")
        if idx < 0:
            idx = md_text.find("BÀI TẬP LISTENING")
        end_idx = md_text.find("PART 02", idx) if idx >= 0 else -1
        if idx >= 0:
            part_section = md_text[idx:end_idx] if end_idx > idx else md_text[idx:]
            referenced_names = re.findall(
                r"!\[[^\]]*\]\(([^)]+\.png)\)", part_section, re.IGNORECASE
            )

    candidate_paths: list[Path] = []
    if referenced_names:
        seen_p: set[Path] = set()
        for rel in referenced_names:
            cand = (listening_md.parent / rel).resolve()
            if cand.exists() and cand not in seen_p:
                seen_p.add(cand)
                candidate_paths.append(cand)
    else:
        candidate_paths = pngs

    hashes = {p: sha256_prefix(p) for p in candidate_paths}
    hash_counts = Counter(hashes.values())

    out_dir = cfg.media_out_dir / "images"
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob("part1_img_*.webp"):
        old.unlink()
    records: list[ImageRecord] = []
    kept_idx = 0

    for p in candidate_paths:
        orig_bytes = p.stat().st_size
        h = hashes[p]
        with Image.open(p) as im:
            w, h_px = im.size

        reason = ""
        if orig_bytes < cfg.min_image_bytes:
            reason = f"below_{cfg.min_image_bytes}_bytes"
        elif min(w, h_px) < cfg.min_image_side:
            reason = f"side_below_{cfg.min_image_side}px"
        elif (
            w / max(1, h_px) > cfg.banner_aspect_ratio
            and h_px < cfg.banner_max_height
        ):
            reason = "horizontal_banner"
        elif hash_counts[h] >= 2 and orig_bytes < cfg.duplicate_logo_max_bytes:
            reason = "duplicate_logo"

        rel_str = str(p.relative_to(foundation_md))
        if reason:
            records.append(
                ImageRecord(
                    source_rel_path=rel_str,
                    sha256_prefix=h,
                    width=w,
                    height=h_px,
                    original_bytes=orig_bytes,
                    status="filtered",
                    reason=reason,
                )
            )
            continue

        kept_idx += 1
        out_name = f"part1_img_{kept_idx:02d}_{h}.webp"
        out_path = out_dir / out_name
        with Image.open(p) as im:
            rgb = im.convert("RGB")
            if max(rgb.size) > cfg.max_image_edge:
                rgb.thumbnail(
                    (cfg.max_image_edge, cfg.max_image_edge),
                    Image.Resampling.LANCZOS,
                )
            rgb.save(out_path, "WEBP", quality=cfg.webp_quality, method=6)

        records.append(
            ImageRecord(
                source_rel_path=rel_str,
                sha256_prefix=h,
                width=w,
                height=h_px,
                original_bytes=orig_bytes,
                status="kept",
                reason="valid_part1_image",
                output_path=str(out_path),
                output_bytes=out_path.stat().st_size,
            )
        )
    return records


def split_scanned_pdf(
    pdf_path: Path, kind: str, cfg: PrepConfig
) -> list[ChunkRecord]:
    """Split a scanned PDF into <= max_chunk_mb 5-page PDF chunks (WebP fallback)."""
    chunks_dir = cfg.staging_dir / "chunks" / kind
    chunks_dir.mkdir(parents=True, exist_ok=True)
    max_bytes = int(cfg.max_chunk_mb * 1024 * 1024)

    doc = pymupdf.open(pdf_path)
    total_pages = len(doc)
    records: list[ChunkRecord] = []

    for chunk_idx, start in enumerate(range(0, total_pages, cfg.chunk_pages), 1):
        end = min(total_pages - 1, start + cfg.chunk_pages - 1)
        out_pdf = chunks_dir / f"{kind}_chunk_{chunk_idx:02d}_p{start+1:02d}-{end+1:02d}.pdf"
        sub = pymupdf.open()
        sub.insert_pdf(doc, from_page=start, to_page=end)
        sub.save(out_pdf, garbage=4, deflate=True)
        sub.close()

        if out_pdf.stat().st_size <= max_bytes:
            records.append(
                ChunkRecord(
                    source_name=pdf_path.name,
                    kind=kind,
                    chunk_index=chunk_idx,
                    page_start=start + 1,
                    page_end=end + 1,
                    output_paths=[str(out_pdf)],
                    format="pdf",
                    total_size_bytes=out_pdf.stat().st_size,
                )
            )
            continue

        # Fallback: render pages to WebP
        out_pdf.unlink(missing_ok=True)
        pdf_doc = pdfium.PdfDocument(str(pdf_path))
        webp_paths: list[str] = []
        total_webp_bytes = 0
        scale = cfg.render_dpi / 72.0
        for p_idx in range(start, end + 1):
            bitmap = pdf_doc[p_idx].render(scale=scale)
            pil_img = bitmap.to_pil().convert("RGB")
            wp = chunks_dir / f"{kind}_p{p_idx+1:03d}.webp"
            pil_img.save(wp, "WEBP", quality=cfg.webp_quality)
            webp_paths.append(str(wp))
            total_webp_bytes += wp.stat().st_size
        pdf_doc.close()
        records.append(
            ChunkRecord(
                source_name=pdf_path.name,
                kind=kind,
                chunk_index=chunk_idx,
                page_start=start + 1,
                page_end=end + 1,
                output_paths=webp_paths,
                format="webp_pages",
                total_size_bytes=total_webp_bytes,
            )
        )

    doc.close()
    return records


def run_prep(cfg: PrepConfig) -> dict[str, Any]:
    """Execute full Phase 1 local preparation pipeline."""
    foundation_src = find_foundation_dir(cfg.source_dir)
    foundation_md = find_foundation_dir(cfg.markdown_dir)

    cfg.staging_dir.mkdir(parents=True, exist_ok=True)
    reports_dir = cfg.staging_dir / "reports"
    reports_dir.mkdir(parents=True, exist_ok=True)

    # 1. Audio compression
    audio_records = compress_foundation_audio(foundation_src, cfg)

    # 2. Listening Part 1 images
    image_records = process_listening_images(foundation_md, cfg)
    csv_path = reports_dir / "filtered_images.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=[
                "source_rel_path",
                "sha256_prefix",
                "width",
                "height",
                "original_bytes",
                "status",
                "reason",
                "output_path",
                "output_bytes",
            ],
        )
        writer.writeheader()
        for rec in image_records:
            writer.writerow(asdict(rec))

    # 3. Split 2 scanned PDFs
    theory_pdf = (
        foundation_src
        / "A. Lý Thuyết"
        / "1. LÝ THUYẾT VĂN PHẠM (KHÓA GIẢI ĐỀ CĂN BẢN).pdf"
    )
    practice_pdf = (
        foundation_src / "A. Lý Thuyết" / "2. BÀI TẬP VĂN PHẠM - LISTENING.pdf"
    )
    chunks = [
        *split_scanned_pdf(theory_pdf, "theory", cfg),
        *split_scanned_pdf(practice_pdf, "practice_listening", cfg),
    ]

    # 4. Parse 13 text-layer PDFs in C. Bài Tập Làm Thêm
    c_dir = (
        foundation_src
        / "C. Bài Tập Làm Thêm [Từng Chủ Điểm Văn Phạm] & Video Giải Thích Chi Tiết"
    )
    extra_questions: list[ParsedQuestion] = []
    file_summaries: list[dict[str, Any]] = []
    for pdf_path in sorted(c_dir.rglob("*.pdf")):
        qs = parse_extra_pdf(pdf_path, pdf_path.parent.name)
        with_key = sum(1 for q in qs if q.correct_answer is not None)
        extra_questions.extend(qs)
        file_summaries.append(
            {
                "file": pdf_path.name,
                "topic_folder": pdf_path.parent.name,
                "total_questions": len(qs),
                "with_answer_key": with_key,
                "missing_answer_key": len(qs) - with_key,
                "key_source": qs[0].key_source if qs else "none",
            }
        )

    raw_extra_path = cfg.staging_dir / "raw_extra_exercises.json"
    raw_extra_path.write_text(
        json.dumps(
            {
                "total_questions": len(extra_questions),
                "with_answer_key": sum(
                    1 for q in extra_questions if q.correct_answer is not None
                ),
                "missing_answer_key": sum(
                    1 for q in extra_questions if q.correct_answer is None
                ),
                "files": file_summaries,
                "questions": [asdict(q) for q in extra_questions],
            },
            ensure_ascii=False,
            indent=2,
        ),
        encoding="utf-8",
    )

    manifest = {
        "source_dir": str(foundation_src),
        "markdown_dir": str(foundation_md),
        "staging_dir": str(cfg.staging_dir),
        "media_out_dir": str(cfg.media_out_dir),
        "summary": {
            "audio_files": len(audio_records),
            "images_kept": sum(1 for r in image_records if r.status == "kept"),
            "images_filtered": sum(
                1 for r in image_records if r.status == "filtered"
            ),
            "pdf_chunks": len(chunks),
            "extra_questions_total": len(extra_questions),
            "extra_questions_with_key": sum(
                1 for q in extra_questions if q.correct_answer is not None
            ),
        },
        "audio": [asdict(r) for r in audio_records],
        "images": [
            {
                **asdict(r),
                "storage_key": f"{MEDIA_STORAGE_PREFIX}/images/{Path(r.output_path).name}"
                if r.output_path
                else None,
            }
            for r in image_records
            if r.status == "kept"
        ],
        "chunks": [asdict(c) for c in chunks],
        "extra_files": file_summaries,
    }
    manifest_path = cfg.staging_dir / "manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    return manifest


def upload_foundation_media(manifest: dict[str, Any]) -> tuple[int, int]:
    """Upload staged foundation audio and images to Supabase `flanki_media`."""
    import os
    from tool.seed_toeic_supabase import load_env_file, upload_media_files

    env_vals = load_env_file(Path(".env"))
    supabase_url = os.environ.get("SUPABASE_URL") or env_vals.get("SUPABASE_URL", "")
    service_key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY") or env_vals.get(
        "SUPABASE_SERVICE_ROLE_KEY", ""
    )
    if not supabase_url or not service_key:
        raise RuntimeError(
            "Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in environment or .env"
        )

    media_index: dict[str, Path] = {}
    for a in manifest.get("audio", []):
        if a.get("asset_key") and a.get("output_path"):
            media_index[a["asset_key"]] = Path(a["output_path"])
    for im in manifest.get("images", []):
        if im.get("storage_key") and im.get("output_path"):
            media_index[im["storage_key"]] = Path(im["output_path"])

    return upload_media_files(
        list(media_index.keys()),
        media_index,
        supabase_url=supabase_url,
        service_key=service_key,
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, default=DEFAULT_SOURCE_DIR)
    parser.add_argument("--markdown-dir", type=Path, default=DEFAULT_MARKDOWN_DIR)
    parser.add_argument("--staging-dir", type=Path, default=DEFAULT_STAGING_DIR)
    parser.add_argument("--media-out-dir", type=Path, default=DEFAULT_MEDIA_OUT_DIR)
    parser.add_argument("--skip-audio", action="store_true")
    parser.add_argument(
        "--upload",
        action="store_true",
        help="Upload staged audio/images to Supabase flanki_media bucket",
    )
    args = parser.parse_args()

    cfg = PrepConfig(
        source_dir=args.source_dir,
        markdown_dir=args.markdown_dir,
        staging_dir=args.staging_dir,
        media_out_dir=args.media_out_dir,
        skip_audio=args.skip_audio,
    )
    manifest = run_prep(cfg)
    if args.upload:
        uploaded, failed = upload_foundation_media(manifest)
        manifest["summary"]["media_uploaded"] = uploaded
        manifest["summary"]["media_failed"] = failed
    print(json.dumps(manifest["summary"], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
