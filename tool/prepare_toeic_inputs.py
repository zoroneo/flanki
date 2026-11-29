"""Prepare local TOEIC PDF, PNG, and MP3 inputs into a clean staging directory.

This script runs 100% locally (zero LLM tokens) to prepare:
1. 4-5 page PDF chunks (with automatic bitmap/WebP fallback when scanned PDFs
   exceed ``--max-chunk-mb``).
2. Deduplicated, watermark-filtered WebP images from Docling PNG outputs.
3. 64 kbps mono MP3 audio files via ``ffmpeg`` (optional ``--skip-audio``).
4. A structured ``manifest.json`` and ``reports/filtered_images.csv``.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import shutil
import subprocess
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Iterable

import pypdfium2 as pdfium
from PIL import Image

DEFAULT_SOURCE_DIR = Path(r"D:\TOEIC_MS_THANH_2026")
DEFAULT_MARKDOWN_DIR = Path(r"D:\TOEIC_MS_THANH_2026_MARKDOWN")
DEFAULT_OUTPUT_DIR = Path(r"D:\TOEIC_STAGING")

_TEST_NUM_RE = re.compile(r"test[_\s-]*0?(\d{1,2})\b", re.IGNORECASE)
_YEAR_RE = re.compile(r"\bETS\s*(2023|2024|2025)\b", re.IGNORECASE)


@dataclass(frozen=True)
class SourceItem:
    """Represents a discovered source PDF, image, or audio file."""

    path: Path
    rel_path: str
    kind: str  # "pdf" | "image" | "audio"
    source_type: str
    year: str | None
    test_num: int | None
    size_bytes: int


@dataclass
class ChunkRecord:
    """Metadata for a single produced PDF or rendered-page chunk."""

    source_rel_path: str
    source_type: str
    year: str | None
    test_num: int | None
    chunk_index: int
    page_start: int
    page_end: int
    output_paths: list[str]
    format: str  # "pdf" | "webp_pages"
    total_size_bytes: int


@dataclass
class ImageRecord:
    """Metadata for a kept WebP image or a filtered-out PNG."""

    source_rel_path: str
    year: str | None
    test_num: int | None
    sha256_prefix: str
    width: int
    height: int
    original_bytes: int
    status: str  # "kept" | "filtered"
    reason: str
    output_path: str | None = None
    output_bytes: int = 0


@dataclass
class AudioRecord:
    """Metadata for a compressed MP3 file."""

    source_rel_path: str
    year: str | None
    test_num: int | None
    original_bytes: int
    output_path: str | None
    output_bytes: int
    status: str  # "compressed" | "skipped_exists" | "skipped_no_ffmpeg" | "error"


@dataclass
class PrepConfig:
    """Configuration options for TOEIC input preparation."""

    source_dir: Path = DEFAULT_SOURCE_DIR
    markdown_dir: Path = DEFAULT_MARKDOWN_DIR
    output_dir: Path = DEFAULT_OUTPUT_DIR
    scope: str = "pilot"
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
    dry_run: bool = False


@dataclass
class PrepStats:
    """Aggregated summary metrics for manifest reporting."""

    pdfs_total: int = 0
    chunks_created: int = 0
    images_total: int = 0
    images_kept: int = 0
    images_filtered: int = 0
    audio_total: int = 0
    audio_compressed: int = 0
    source_bytes: int = 0
    staged_bytes: int = 0
    warnings: list[str] = field(default_factory=list)


def _slugify(text: str) -> str:
    slug = re.sub(r"[^a-zA-Z0-9]+", "_", text).strip("_").lower()
    return slug or "item"


def _extract_year_and_test(rel_path: str) -> tuple[str | None, int | None]:
    year_match = _YEAR_RE.search(rel_path)
    year = year_match.group(1) if year_match else None
    test_match = _TEST_NUM_RE.search(rel_path)
    test_num = int(test_match.group(1)) if test_match else None
    return year, test_num


def classify_pdf_type(rel_path: str) -> str:
    """Classify a PDF path into its functional TOEIC category."""
    upper = rel_path.upper()
    if "1.KHÓA TOEIC CĂN BẢN" in upper or "C. BÀI TẬP LÀM THÊM" in upper:
        return "grammar_theory" if "LÝ THUYẾT" in upper else "grammar_drill"
    if "FILE ĐỤC LỖ" in upper or "BÀI TẬP LISTENING" in upper:
        return "listening_drill"
    if "ĐÁP ÁN" in upper or "ANSWER KEY" in upper:
        if "TRANSCRIPT" in upper:
            return "transcript_and_key"
        return "answer_key"
    if "TRANSCRIPT" in upper or "SCRIPT" in upper:
        return "transcript"
    if "LISTENING" in upper or "ETS 2023 LC" in upper:
        return "exam_listening"
    if "READING" in upper or "ETS 2023 RC" in upper:
        return "exam_reading"
    return "other_pdf"


def matches_scope(item: SourceItem, scope: str) -> bool:
    """Check whether a source item belongs to the requested execution scope."""
    if scope == "all":
        return True
    if scope == "grammar":
        return item.source_type in {"grammar_theory", "grammar_drill"}
    if scope in {"ets2023", "ets2024", "ets2025"}:
        return item.year == scope.replace("ets", "")
    if scope == "pilot":
        if item.year != "2024":
            return False
        if item.source_type in {"listening_drill", "transcript"}:
            return False
        if item.source_type == "answer_key":
            return True
        if item.kind == "image" and item.test_num is None and item.source_type in {
            "exam_listening",
            "exam_reading",
        }:
            return True
        return item.test_num == 1
    raise ValueError(f"Unsupported scope: {scope}")


def discover_sources(config: PrepConfig) -> list[SourceItem]:
    """Scan source and markdown directories and return scope-filtered items."""
    items: list[SourceItem] = []

    if config.source_dir.exists():
        for path in sorted(config.source_dir.rglob("*")):
            if not path.is_file():
                continue
            ext = path.suffix.lower()
            if ext not in {".pdf", ".mp3"}:
                continue
            rel = str(path.relative_to(config.source_dir))
            year, test_num = _extract_year_and_test(rel)
            if ext == ".pdf":
                kind = "pdf"
                stype = classify_pdf_type(rel)
            else:
                kind = "audio"
                stype = "basic_audio" if year is None else "exam_audio"
            item = SourceItem(
                path=path,
                rel_path=rel,
                kind=kind,
                source_type=stype,
                year=year,
                test_num=test_num,
                size_bytes=path.stat().st_size,
            )
            if matches_scope(item, config.scope):
                items.append(item)

    if config.markdown_dir.exists():
        for path in sorted(config.markdown_dir.rglob("*.png")):
            if not path.is_file():
                continue
            rel = str(path.relative_to(config.markdown_dir))
            year, test_num = _extract_year_and_test(rel)
            stype = classify_pdf_type(rel)
            item = SourceItem(
                path=path,
                rel_path=rel,
                kind="image",
                source_type=stype,
                year=year,
                test_num=test_num,
                size_bytes=path.stat().st_size,
            )
            if matches_scope(item, config.scope):
                items.append(item)

    return items


def _ensure_within(base: Path, target: Path) -> Path:
    resolved_base = base.resolve()
    resolved_target = target.resolve()
    if resolved_base not in resolved_target.parents and resolved_base != resolved_target:
        raise ValueError(f"Refusing path outside output directory: {resolved_target}")
    return resolved_target


def _render_pages_to_webp(
    src_doc: pdfium.PdfDocument,
    page_indices: Iterable[int],
    out_dir: Path,
    stem: str,
    config: PrepConfig,
) -> list[Path]:
    scale = config.render_dpi / 72.0
    outputs: list[Path] = []
    for idx in page_indices:
        page = src_doc[idx]
        bitmap = page.render(scale=scale)
        pil_img = bitmap.to_pil()
        if max(pil_img.size) > config.max_image_edge:
            pil_img.thumbnail(
                (config.max_image_edge, config.max_image_edge),
                Image.Resampling.LANCZOS,
            )
        out_path = _ensure_within(out_dir, out_dir / f"{stem}_p{idx + 1:03d}.webp")
        pil_img.save(out_path, format="WEBP", quality=config.webp_quality, method=4)
        outputs.append(out_path)
    return outputs


def chunk_pdf_file(item: SourceItem, config: PrepConfig) -> list[ChunkRecord]:
    """Split a PDF into <=chunk_pages chunks, falling back to WebP if oversized."""
    year_seg = f"ets{item.year}" if item.year else "basic"
    slug = _slugify(Path(item.rel_path).stem)
    chunk_dir = config.output_dir / "chunks" / year_seg / f"{item.source_type}_{slug}"
    max_bytes = int(config.max_chunk_mb * 1024 * 1024)
    records: list[ChunkRecord] = []

    src_doc = pdfium.PdfDocument(str(item.path))
    try:
        total_pages = len(src_doc)
        for chunk_idx, start in enumerate(range(0, total_pages, config.chunk_pages), start=1):
            end = min(start + config.chunk_pages, total_pages)
            page_indices = list(range(start, end))
            chunk_name = f"chunk_{chunk_idx:03d}_p{start + 1:03d}-{end:03d}.pdf"

            if config.dry_run:
                records.append(
                    ChunkRecord(
                        source_rel_path=item.rel_path,
                        source_type=item.source_type,
                        year=item.year,
                        test_num=item.test_num,
                        chunk_index=chunk_idx,
                        page_start=start + 1,
                        page_end=end,
                        output_paths=[str(chunk_dir / chunk_name)],
                        format="pdf",
                        total_size_bytes=0,
                    )
                )
                continue

            chunk_dir.mkdir(parents=True, exist_ok=True)
            out_pdf_path = _ensure_within(chunk_dir, chunk_dir / chunk_name)
            out_doc = pdfium.PdfDocument.new()
            try:
                out_doc.import_pages(src_doc, pages=page_indices)
                out_doc.save(str(out_pdf_path))
            finally:
                out_doc.close()

            pdf_size = out_pdf_path.stat().st_size
            if pdf_size <= max_bytes:
                records.append(
                    ChunkRecord(
                        source_rel_path=item.rel_path,
                        source_type=item.source_type,
                        year=item.year,
                        test_num=item.test_num,
                        chunk_index=chunk_idx,
                        page_start=start + 1,
                        page_end=end,
                        output_paths=[str(out_pdf_path)],
                        format="pdf",
                        total_size_bytes=pdf_size,
                    )
                )
            else:
                out_pdf_path.unlink(missing_ok=True)
                webp_paths = _render_pages_to_webp(
                    src_doc,
                    page_indices,
                    chunk_dir,
                    f"chunk_{chunk_idx:03d}",
                    config,
                )
                tot_bytes = sum(p.stat().st_size for p in webp_paths)
                records.append(
                    ChunkRecord(
                        source_rel_path=item.rel_path,
                        source_type=item.source_type,
                        year=item.year,
                        test_num=item.test_num,
                        chunk_index=chunk_idx,
                        page_start=start + 1,
                        page_end=end,
                        output_paths=[str(p) for p in webp_paths],
                        format="webp_pages",
                        total_size_bytes=tot_bytes,
                    )
                )
    finally:
        src_doc.close()

    return records


def _classify_image_filter(
    size_bytes: int,
    width: int,
    height: int,
    hash_count: int,
    config: PrepConfig,
) -> tuple[bool, str]:
    if hash_count >= 2 and size_bytes < config.duplicate_logo_max_bytes:
        return False, "duplicate_logo"
    if size_bytes < config.min_image_bytes:
        return False, "too_small"
    if min(width, height) < config.min_image_side:
        return False, "tiny_dimension"
    if height > 0 and (width / height) > config.banner_aspect_ratio and height < config.banner_max_height:
        return False, "thin_banner"
    return True, "ok"


def process_images(items: list[SourceItem], config: PrepConfig) -> list[ImageRecord]:
    """Filter watermark/logo PNGs, deduplicate by SHA-256, and convert to WebP."""
    hash_counts: dict[str, int] = {}
    file_hashes: dict[Path, str] = {}

    for item in items:
        digest = hashlib.sha256(item.path.read_bytes()).hexdigest()[:16]
        file_hashes[item.path] = digest
        hash_counts[digest] = hash_counts.get(digest, 0) + 1

    seen_kept_hashes: set[str] = set()
    records: list[ImageRecord] = []

    for item in items:
        digest = file_hashes[item.path]
        with Image.open(item.path) as im:
            width, height = im.size

        keep, reason = _classify_image_filter(
            item.size_bytes,
            width,
            height,
            hash_counts[digest],
            config,
        )
        if keep and digest in seen_kept_hashes:
            keep = False
            reason = "duplicate_content"

        if not keep:
            records.append(
                ImageRecord(
                    source_rel_path=item.rel_path,
                    year=item.year,
                    test_num=item.test_num,
                    sha256_prefix=digest,
                    width=width,
                    height=height,
                    original_bytes=item.size_bytes,
                    status="filtered",
                    reason=reason,
                )
            )
            continue

        seen_kept_hashes.add(digest)
        year_seg = f"ets{item.year}" if item.year else "basic"
        parent_slug = _slugify(item.path.parent.parent.name)
        out_dir = config.output_dir / "media" / "images" / year_seg / parent_slug
        out_path = out_dir / f"{item.path.stem}.webp"

        if not config.dry_run:
            out_dir.mkdir(parents=True, exist_ok=True)
            safe_out = _ensure_within(out_dir, out_path)
            with Image.open(item.path) as im:
                rgb = im.convert("RGBA") if im.mode in ("RGBA", "LA", "P") else im.convert("RGB")
                rgb.save(safe_out, format="WEBP", quality=config.webp_quality, method=4)
            out_bytes = safe_out.stat().st_size
            out_str = str(safe_out)
        else:
            out_bytes = 0
            out_str = str(out_path)

        records.append(
            ImageRecord(
                source_rel_path=item.rel_path,
                year=item.year,
                test_num=item.test_num,
                sha256_prefix=digest,
                width=width,
                height=height,
                original_bytes=item.size_bytes,
                status="kept",
                reason="ok",
                output_path=out_str,
                output_bytes=out_bytes,
            )
        )

    return records


def compress_audio(
    items: list[SourceItem],
    config: PrepConfig,
    ffmpeg_bin: str | None = None,
) -> list[AudioRecord]:
    """Compress MP3 files to 64 kbps mono via ffmpeg."""
    if config.skip_audio:
        return []

    resolved_ffmpeg = ffmpeg_bin or shutil.which("ffmpeg")
    records: list[AudioRecord] = []

    for item in items:
        year_seg = f"ets{item.year}" if item.year else "basic"
        out_dir = config.output_dir / "media" / "audio" / year_seg
        out_name = f"{_slugify(item.path.stem)}.mp3"
        out_path = out_dir / out_name

        if resolved_ffmpeg is None:
            records.append(
                AudioRecord(
                    source_rel_path=item.rel_path,
                    year=item.year,
                    test_num=item.test_num,
                    original_bytes=item.size_bytes,
                    output_path=None,
                    output_bytes=0,
                    status="skipped_no_ffmpeg",
                )
            )
            continue

        if config.dry_run:
            records.append(
                AudioRecord(
                    source_rel_path=item.rel_path,
                    year=item.year,
                    test_num=item.test_num,
                    original_bytes=item.size_bytes,
                    output_path=str(out_path),
                    output_bytes=0,
                    status="compressed",
                )
            )
            continue

        out_dir.mkdir(parents=True, exist_ok=True)
        safe_out = _ensure_within(out_dir, out_path)
        if safe_out.exists() and safe_out.stat().st_size > 0:
            records.append(
                AudioRecord(
                    source_rel_path=item.rel_path,
                    year=item.year,
                    test_num=item.test_num,
                    original_bytes=item.size_bytes,
                    output_path=str(safe_out),
                    output_bytes=safe_out.stat().st_size,
                    status="skipped_exists",
                )
            )
            continue

        cmd = [
            resolved_ffmpeg,
            "-y",
            "-i",
            str(item.path),
            "-vn",
            "-ac",
            "1",
            "-ar",
            "22050",
            "-b:a",
            "64k",
            str(safe_out),
        ]
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=180, check=False)
        if proc.returncode != 0:
            records.append(
                AudioRecord(
                    source_rel_path=item.rel_path,
                    year=item.year,
                    test_num=item.test_num,
                    original_bytes=item.size_bytes,
                    output_path=None,
                    output_bytes=0,
                    status="error",
                )
            )
            continue

        records.append(
            AudioRecord(
                source_rel_path=item.rel_path,
                year=item.year,
                test_num=item.test_num,
                original_bytes=item.size_bytes,
                output_path=str(safe_out),
                output_bytes=safe_out.stat().st_size,
                status="compressed",
            )
        )

    return records


def _write_reports_and_manifest(
    config: PrepConfig,
    stats: PrepStats,
    chunks: list[ChunkRecord],
    images: list[ImageRecord],
    audio: list[AudioRecord],
) -> None:
    if config.dry_run:
        return

    reports_dir = config.output_dir / "reports"
    reports_dir.mkdir(parents=True, exist_ok=True)
    csv_path = _ensure_within(reports_dir, reports_dir / "filtered_images.csv")

    with csv_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["source_rel_path", "reason", "width", "height", "original_bytes", "sha256"])
        for img in images:
            if img.status == "filtered":
                writer.writerow([
                    img.source_rel_path,
                    img.reason,
                    img.width,
                    img.height,
                    img.original_bytes,
                    img.sha256_prefix,
                ])

    manifest_path = _ensure_within(config.output_dir, config.output_dir / "manifest.json")
    manifest = {
        "scope": config.scope,
        "chunk_pages": config.chunk_pages,
        "max_chunk_mb": config.max_chunk_mb,
        "stats": asdict(stats),
        "chunks": [asdict(c) for c in chunks],
        "images": [asdict(i) for i in images if i.status == "kept"],
        "audio": [asdict(a) for a in audio],
    }
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")


def run_preparation(config: PrepConfig) -> PrepStats:
    """Execute the full Step 1 preparation pipeline and return summary stats."""
    items = discover_sources(config)
    pdfs = [i for i in items if i.kind == "pdf"]
    imgs = [i for i in items if i.kind == "image"]
    auds = [i for i in items if i.kind == "audio"]

    chunks: list[ChunkRecord] = []
    for pdf_item in pdfs:
        chunks.extend(chunk_pdf_file(pdf_item, config))

    image_records = process_images(imgs, config)
    audio_records = compress_audio(auds, config)

    stats = PrepStats(
        pdfs_total=len(pdfs),
        chunks_created=len(chunks),
        images_total=len(imgs),
        images_kept=sum(1 for i in image_records if i.status == "kept"),
        images_filtered=sum(1 for i in image_records if i.status == "filtered"),
        audio_total=len(auds),
        audio_compressed=sum(1 for a in audio_records if a.status in {"compressed", "skipped_exists"}),
        source_bytes=sum(i.size_bytes for i in items),
        staged_bytes=(
            sum(c.total_size_bytes for c in chunks)
            + sum(i.output_bytes for i in image_records if i.status == "kept")
            + sum(a.output_bytes for a in audio_records)
        ),
    )

    if any(a.status == "skipped_no_ffmpeg" for a in audio_records):
        stats.warnings.append(
            "ffmpeg not found on PATH; audio files skipped. Install via: winget install Gyan.FFmpeg"
        )

    _write_reports_and_manifest(config, stats, chunks, image_records, audio_records)
    return stats


def _build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Prepare TOEIC PDFs, PNGs, and MP3s locally.")
    parser.add_argument("--source-dir", type=Path, default=DEFAULT_SOURCE_DIR)
    parser.add_argument("--markdown-dir", type=Path, default=DEFAULT_MARKDOWN_DIR)
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT_DIR)
    parser.add_argument(
        "--scope",
        choices=["pilot", "ets2023", "ets2024", "ets2025", "grammar", "all"],
        default="pilot",
    )
    parser.add_argument("--chunk-pages", type=int, default=5)
    parser.add_argument("--max-chunk-mb", type=float, default=8.0)
    parser.add_argument("--skip-audio", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    return parser


def main() -> int:
    """CLI entrypoint."""
    args = _build_arg_parser().parse_args()
    config = PrepConfig(
        source_dir=args.source_dir,
        markdown_dir=args.markdown_dir,
        output_dir=args.output_dir,
        scope=args.scope,
        chunk_pages=args.chunk_pages,
        max_chunk_mb=args.max_chunk_mb,
        skip_audio=args.skip_audio,
        dry_run=args.dry_run,
    )
    stats = run_preparation(config)
    print(json.dumps(asdict(stats), indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
