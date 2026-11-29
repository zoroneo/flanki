"""Zero-token local RapidOCR recovery for missing or summarized TOEIC passages.

Scans only the source PDF pages covering missing/summarized Part 6/7 question
groups, reconstructs column reading order via bounding boxes, strips watermarks,
and populates verbatim ``context_passage`` text into ``extracted/ets*.json``.
Any unresolved question groups are logged to ``reports/remaining_for_agent.json``.
"""

from __future__ import annotations

import argparse
import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path

import numpy as np
import pypdfium2 as pdfium
from rapidocr_onnxruntime import RapidOCR

DEFAULT_SOURCE_DIR = Path(
    r"D:\TOEIC_MS_THANH_2026\2.KHÓA GIẢI ĐỀ VIDEO 23-24-25\1. TÀI LIỆU ETS 23-24-25"
)
DEFAULT_STAGING_DIR = Path(r"D:\TOEIC_STAGING")

_SUMMARY_MARKERS = (
    "verbatim text omitted",
    "**summary of",
    "(summary)",
    "same context as",
    "brochure summary",
    "web page summary",
    "article summary",
    "advertisement summary",
    "e-mail summary",
    "summary of letter",
    "summary of text",
    "summary of e-mail",
    "summary of online",
    "not enough context",
    "trang trước",
    "previous page",
    "omitted due to",
)

_WATERMARK_RE = re.compile(
    r"(?:ms\s*thanh|zalo\s*tu\s*van|tiktok|youtube|facebook|anhngumsthanh|091[\.\s]?286)",
    re.IGNORECASE,
)

# Handles OCR spacing quirks like "Questions176-180 refer to..."
_PASSAGE_HEADER_RE = re.compile(
    r"Questions?\s*(\d{3})\s*[-–—to]+\s*(\d{3})\s*(?:refer|refers)?\s*to",
    re.IGNORECASE,
)
_Q_START_RE = re.compile(r"^\s*(\d{3})\s*[\.\)]\s+[A-Za-z]")


@dataclass
class RecoveryStats:
    """Summary metrics from local RapidOCR passage recovery."""

    tests_scanned: int = 0
    pages_ocrd: int = 0
    passages_recovered: int = 0
    questions_updated: int = 0
    unresolved_groups: int = 0


def _find_reading_pdf(source_dir: Path, year: str, test_num: int) -> tuple[Path | None, int, int]:
    """Return (pdf_path, part67_page_start_0idx, part67_page_end_0idx)."""
    if year == "2024":
        p = source_dir / "ETS 2024" / "EBOOK 2024" / "EBOOK (READING)" / f"READING TEST {test_num}.pdf"
        return (p if p.exists() else None, 6, 29)
    if year == "2025":
        p = source_dir / "ETS 2025" / "EBOOK LISTENING-READING" / "EBOOK READING" / f"TEST {test_num}.pdf"
        return (p if p.exists() else None, 6, 34)
    if year == "2023":
        p = source_dir / "ETS 2023" / "EBOOK 2023 (LISTENING - READING)" / "ETS 2023 RC.pdf"
        # Exact 0-indexed page boundaries in ETS 2023 RC.pdf: T1=19..51, T2=51..81, ..., T10=291..329
        est_start = 19 if test_num == 1 else 51 + (test_num - 2) * 30
        est_end = 51 if test_num == 1 else (329 if test_num == 10 else est_start + 30)
        return (p if p.exists() else None, est_start, est_end)
    return (None, 0, 0)


def _sort_ocr_lines(raw_res: list, page_width: float) -> list[str]:
    """Order RapidOCR boxes into reading order (auto-detect 1-col vs 2-col)."""
    if not raw_res:
        return []
    items = []
    wide_boxes = 0
    for box, text, _score in raw_res:
        txt = text.strip()
        if not txt or _WATERMARK_RE.search(txt):
            continue
        xs = [pt[0] for pt in box]
        ys = [pt[1] for pt in box]
        x_min, x_max = min(xs), max(xs)
        y_top = min(ys)
        x_center = (x_min + x_max) / 2.0
        if x_min < page_width * 0.43 and x_max > page_width * 0.57:
            wide_boxes += 1
        items.append((x_center, y_top, txt))

    if not items:
        return []

    is_single_col = (wide_boxes / len(items)) > 0.25
    if is_single_col:
        items.sort(key=lambda it: (round(it[1] / 12), it[0]))
    else:
        left = sorted([it for it in items if it[0] < page_width * 0.5], key=lambda it: (round(it[1] / 12), it[0]))
        right = sorted([it for it in items if it[0] >= page_width * 0.5], key=lambda it: (round(it[1] / 12), it[0]))
        items = left + right

    return [it[2] for it in items]


def _ocr_pdf_window(
    pdf_path: Path,
    p_start: int,
    p_end: int,
    ocr: RapidOCR,
    cache_dir: Path,
    year: str,
    test_num: int,
    stats: RecoveryStats,
) -> str:
    """OCR pages [p_start, p_end) with disk caching and return combined text."""
    doc = pdfium.PdfDocument(str(pdf_path))
    try:
        total = len(doc)
        hi = min(p_end, total)
        page_texts: list[str] = []
        for idx in range(max(0, p_start), hi):
            cache_file = cache_dir / f"ets{year}_t{test_num:02d}_p{idx + 1:03d}.txt"
            if not cache_file.exists() and year == "2023":
                # Reuse any already-cached page from ETS 2023 RC.pdf regardless of test tag
                alt = next(cache_dir.glob(f"ets2023_t*_p{idx + 1:03d}.txt"), None)
                if alt is not None:
                    cache_file = alt
            if cache_file.exists():
                page_texts.append(cache_file.read_text(encoding="utf-8"))
                continue
            pil_img = doc[idx].render(scale=150 / 72).to_pil()
            img_np = np.array(pil_img)
            raw_res, _ = ocr(img_np)
            lines = _sort_ocr_lines(raw_res or [], pil_img.width)
            joined = "\n".join(lines)
            cache_file.write_text(joined, encoding="utf-8")
            stats.pages_ocrd += 1
            page_texts.append(joined)
        return "\n".join(page_texts)
    finally:
        doc.close()


def extract_passage_blocks(text: str) -> dict[tuple[int, int], str]:
    """Extract {(q_lo, q_hi): passage_text} from ordered OCR text."""
    lines = text.splitlines()
    blocks: dict[tuple[int, int], str] = {}
    i = 0
    while i < len(lines):
        m = _PASSAGE_HEADER_RE.search(lines[i])
        if not m:
            i += 1
            continue
        q_lo, q_hi = int(m.group(1)), int(m.group(2))
        if not (131 <= q_lo <= q_hi <= 200 and (q_hi - q_lo) <= 5):
            i += 1
            continue

        collected = [lines[i]]
        j = i + 1
        while j < len(lines):
            line = lines[j]
            # Stop if the first question of this group starts (or another group starts)
            qm = _Q_START_RE.match(line)
            if qm and q_lo <= int(qm.group(1)) <= q_hi:
                break
            next_hdr = _PASSAGE_HEADER_RE.search(line)
            if next_hdr and int(next_hdr.group(1)) != q_lo:
                break
            collected.append(line)
            j += 1

        passage = "\n".join(collected).strip()
        if len(passage) >= 80:
            blocks[(q_lo, q_hi)] = passage
        i = j
    return blocks


def _needs_passage(q: dict) -> bool:
    num = q["question_number"]
    if not (131 <= num <= 200):
        return False
    cp = (q.get("context_passage") or "").strip()
    if not cp:
        return True
    blob = f"{q.get('question_text', '')}\n{cp}\n{q.get('explanation', '')}".lower()
    return any(marker in blob for marker in _SUMMARY_MARKERS)


def recover_passages(
    source_dir: Path = DEFAULT_SOURCE_DIR,
    staging_dir: Path = DEFAULT_STAGING_DIR,
) -> RecoveryStats:
    """Recover missing/summarized Part 6/7 context passages using local RapidOCR."""
    extracted_dir = staging_dir / "extracted"
    cache_dir = staging_dir / "ocr_cache"
    reports_dir = staging_dir / "reports"
    cache_dir.mkdir(parents=True, exist_ok=True)
    reports_dir.mkdir(parents=True, exist_ok=True)

    ocr = RapidOCR()
    stats = RecoveryStats()
    remaining: list[dict] = []

    for json_path in sorted(extracted_dir.glob("ets*_test*.json")):
        m = re.match(r"ets(\d{4})_test(\d{2})\.json", json_path.name)
        if not m:
            continue
        year, test_num = m.group(1), int(m.group(2))
        data = json.loads(json_path.read_text(encoding="utf-8"))
        qs = data.get("questions", [])
        target_nums = [q["question_number"] for q in qs if _needs_passage(q)]
        if not target_nums:
            continue

        stats.tests_scanned += 1
        pdf_path, p_start, p_end = _find_reading_pdf(source_dir, year, test_num)
        if pdf_path is None:
            remaining.append({"file": json_path.name, "year": year, "test": test_num, "missing": target_nums})
            continue

        # Narrow window for 2024/2025 when only 176..180 is missing (always around p17-24)
        if year in ("2024", "2025") and min(target_nums) >= 170 and max(target_nums) <= 185:
            p_start, p_end = 16, 25

        ocr_text = _ocr_pdf_window(pdf_path, p_start, p_end, ocr, cache_dir, year, test_num, stats)
        blocks = extract_passage_blocks(ocr_text)

        updated_nums: set[int] = set()
        for q in qs:
            num = q["question_number"]
            if num not in target_nums:
                continue
            for (q_lo, q_hi), passage in blocks.items():
                if q_lo <= num <= q_hi:
                    q["context_passage"] = passage
                    # Clear stale summary note inside explanation if it said "missing context"
                    ex = q.get("explanation") or ""
                    if any(mk in ex.lower() for mk in _SUMMARY_MARKERS):
                        q["explanation"] = "Xem đoạn văn gốc đã khôi phục ở trên và đối chiếu đáp án đúng."
                    updated_nums.add(num)
                    stats.questions_updated += 1
                    break

        stats.passages_recovered += len({
            rng for rng in blocks if any(rng[0] <= n <= rng[1] for n in updated_nums)
        })
        json_path.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")

        still_missing = [n for n in target_nums if n not in updated_nums]
        if still_missing:
            remaining.append({
                "file": json_path.name,
                "year": year,
                "test": test_num,
                "missing": still_missing,
            })

    stats.unresolved_groups = len(remaining)
    (reports_dir / "remaining_for_agent.json").write_text(
        json.dumps(remaining, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )
    return stats


def main() -> int:
    """CLI entrypoint."""
    parser = argparse.ArgumentParser(description="Recover TOEIC passages via local RapidOCR.")
    parser.add_argument("--source-dir", type=Path, default=DEFAULT_SOURCE_DIR)
    parser.add_argument("--staging-dir", type=Path, default=DEFAULT_STAGING_DIR)
    args = parser.parse_args()

    stats = recover_passages(args.source_dir, args.staging_dir)
    print(json.dumps(asdict(stats), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
