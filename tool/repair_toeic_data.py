"""Deterministic zero-token repair & validation for extracted TOEIC JSON files.

Performs:
1. Map Docling ``![Image](images/...)`` refs to staged WebP storage keys and
   strip filtered watermark/icon refs.
2. Propagate ``context_passage`` across sibling questions in the same Part 6/7 group.
3. Map 180 Part 1 photos (Q1-Q6) and Part 3/4 graphic images from ``EBOOK LISTENING``
   markdown files using ``manifest.json``.
4. Attach compressed MP3 storage keys to Listening questions (Q1-Q100).
5. Run comprehensive quality audit across all 30 tests (6,000 questions).
"""

from __future__ import annotations

import argparse
import json
import re
from collections import Counter
from dataclasses import asdict, dataclass, field
from pathlib import Path

DEFAULT_STAGING_DIR = Path(r"D:\TOEIC_STAGING")
DEFAULT_MARKDOWN_DIR = Path(
    r"D:\TOEIC_MS_THANH_2026_MARKDOWN\2.KHÓA GIẢI ĐỀ VIDEO 23-24-25\1. TÀI LIỆU ETS 23-24-25"
)

_IMG_REF_RE = re.compile(r"!\[[^\]]*\]\(images/([A-Za-z0-9_.-]+\.png)\)")
_RANGE_RE = re.compile(r"(\d{3})\s*[-–]\s*(\d{3})")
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


@dataclass
class RepairStats:
    """Counts of deterministic repairs applied."""

    files_processed: int = 0
    img_refs_mapped: int = 0
    img_refs_stripped: int = 0
    passages_propagated: int = 0
    part1_images_mapped: int = 0
    graphic_images_mapped: int = 0
    audio_urls_set: int = 0


@dataclass
class AuditReport:
    """Quality validation summary across extracted TOEIC tests."""

    files_checked: int = 0
    total_questions: int = 0
    missing_questions: int = 0
    bad_answers: int = 0
    bad_options: int = 0
    empty_questions: int = 0
    broken_img_refs: int = 0
    part67_no_passage: int = 0
    summary_or_missing_ctx: int = 0
    part34_audio_placeholder: int = 0
    short_explanations: int = 0
    part1_missing_image: int = 0
    listening_missing_audio: int = 0
    issues_by_file: dict[str, dict[str, int]] = field(default_factory=dict)


def _storage_image_key(year: str | None, webp_path: Path) -> str:
    yr = f"ets{year}" if year else "basic"
    return f"toeic/{yr}/images/{webp_path.name}"


def _storage_audio_key(year: str, test_num: int) -> str:
    if year == "2024":
        return f"toeic/ets2024/audio/test_{test_num:02d}_고속.mp3"
    return f"toeic/ets{year}/audio/test_{test_num:02d}.mp3"


def _find_listening_md(markdown_dir: Path, year: str, test_num: int) -> Path | None:
    if year == "2023":
        p = markdown_dir / "ETS 2023" / "EBOOK 2023 (LISTENING - READING)" / "ETS 2023 LC" / "LISTENING (ĐÃ EDIT)" / f"TEST {test_num}.md"
    elif year == "2024":
        p = markdown_dir / "ETS 2024" / "EBOOK 2024" / "EBOOK (LISTENING)" / f"LISTENING TEST {test_num}.md"
    elif year == "2025":
        p = markdown_dir / "ETS 2025" / "EBOOK LISTENING-READING" / "EBOOK LISTENING" / f"TEST {test_num}.md"
    else:
        return None
    return p if p.exists() else None


def build_image_lookup(manifest: dict) -> dict[str, tuple[str, str]]:
    """Map original PNG filename -> (storage_key, local_webp_path)."""
    lookup: dict[str, tuple[str, str]] = {}
    for entry in manifest.get("images", []):
        png_name = Path(entry["source_rel_path"]).name
        webp_path = Path(entry["output_path"])
        key = _storage_image_key(entry.get("year"), webp_path)
        lookup[png_name] = (key, str(webp_path))
    return lookup


def build_audio_lookup(staging_dir: Path) -> dict[tuple[str, int], tuple[str, str]]:
    """Map (year, test_num) -> (storage_key, local_mp3_path) from audio_manifest.json or disk."""
    lookup: dict[tuple[str, int], tuple[str, str]] = {}
    audio_manifest = staging_dir / "audio_manifest.json"
    if audio_manifest.exists():
        records = json.loads(audio_manifest.read_text(encoding="utf-8"))
        for rec in records:
            yr = rec.get("year")
            t_num = rec.get("test_num")
            out_p = rec.get("output_path")
            if yr in {"2023", "2024", "2025"} and t_num is not None and out_p and Path(out_p).exists():
                key = f"toeic/ets{yr}/audio/test_{int(t_num):02d}.mp3"
                lookup[(yr, int(t_num))] = (key, out_p)
        return lookup

    for yr in ("2023", "2024", "2025"):
        audio_dir = staging_dir / "media" / "audio" / f"ets{yr}"
        if not audio_dir.exists():
            continue
        for mp3 in audio_dir.glob("*.mp3"):
            m = re.search(r"(\d{1,2})", mp3.stem)
            if m:
                t_num = int(m.group(1))
                key = f"toeic/ets{yr}/audio/test_{t_num:02d}.mp3"
                lookup[(yr, t_num)] = (key, str(mp3))
    return lookup


def _extract_listening_images(
    md_path: Path | None,
    img_lookup: dict[str, tuple[str, str]],
) -> tuple[list[str], list[str]]:
    """Return (part1_6_keys, post_part2_graphic_keys) from an EBOOK LISTENING markdown file."""
    if md_path is None or not md_path.exists():
        return [], []
    txt = md_path.read_text(encoding="utf-8", errors="replace")
    m1 = re.search(r"PART\s*1", txt, re.I)
    m2 = re.search(r"PART\s*2", txt, re.I)
    sec1 = txt[m1.start():m2.start()] if (m1 and m2) else txt[:3000]
    sec34 = txt[m2.start():] if m2 else ""

    p1_keys = [
        img_lookup[name][0]
        for name in _IMG_REF_RE.findall(sec1)
        if name in img_lookup
    ]
    p34_keys = [
        img_lookup[name][0]
        for name in _IMG_REF_RE.findall(sec34)
        if name in img_lookup
    ]
    # Keep last 6 kept images before PART 2 (skips the Part 1 Directions sample photo)
    return p1_keys[-6:], p34_keys


def _clean_inline_images(
    text: str,
    img_lookup: dict[str, tuple[str, str]],
    stats: RepairStats,
) -> tuple[str, str | None]:
    """Replace valid images/ refs with storage keys, strip filtered watermark refs."""
    first_key: str | None = None

    def _repl(match: re.Match[str]) -> str:
        nonlocal first_key
        fname = match.group(1)
        if fname in img_lookup:
            key = img_lookup[fname][0]
            if first_key is None:
                first_key = key
            stats.img_refs_mapped += 1
            return f"![Image]({key})"
        stats.img_refs_stripped += 1
        return ""

    cleaned = _IMG_REF_RE.sub(_repl, text)
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned).strip()
    return cleaned, first_key


def repair_dataset(
    staging_dir: Path = DEFAULT_STAGING_DIR,
    markdown_dir: Path = DEFAULT_MARKDOWN_DIR,
) -> RepairStats:
    """Apply deterministic repairs across all extracted JSON files in staging_dir/extracted."""
    extracted_dir = staging_dir / "extracted"
    manifest = json.loads((staging_dir / "manifest.json").read_text(encoding="utf-8"))
    img_lookup = build_image_lookup(manifest)
    audio_lookup = build_audio_lookup(staging_dir)
    stats = RepairStats()

    for json_path in sorted(extracted_dir.glob("ets*_test*.json")):
        m = re.match(r"ets(\d{4})_test(\d{2})\.json", json_path.name)
        if not m:
            continue
        year, test_num = m.group(1), int(m.group(2))
        data = json.loads(json_path.read_text(encoding="utf-8"))
        qs = data.get("questions", [])
        by_num = {q["question_number"]: q for q in qs}

        # 1. Clean inline images/ refs in question_text & context_passage
        for q in qs:
            qt = q.get("question_text") or ""
            if "images/" in qt:
                new_qt, q_img = _clean_inline_images(qt, img_lookup, stats)
                q["question_text"] = new_qt
                if q_img and not q.get("image_url"):
                    q["image_url"] = q_img
            cp = q.get("context_passage")
            if cp and "images/" in cp:
                new_cp, cp_img = _clean_inline_images(cp, img_lookup, stats)
                q["context_passage"] = new_cp or None
                if cp_img and not q.get("image_url"):
                    q["image_url"] = cp_img

        # 2. Propagate context_passage to adjacent sibling questions in Part 6/7
        for num, q in by_num.items():
            if 131 <= num <= 200 and not (q.get("context_passage") or "").strip():
                for adj in range(max(131, num - 4), min(201, num + 5)):
                    if adj == num or adj not in by_num:
                        continue
                    cp = (by_num[adj].get("context_passage") or "").strip()
                    if not cp:
                        continue
                    rng = _RANGE_RE.search(cp[:160])
                    if rng and int(rng.group(1)) <= num <= int(rng.group(2)):
                        q["context_passage"] = cp
                        if by_num[adj].get("image_url") and not q.get("image_url"):
                            q["image_url"] = by_num[adj]["image_url"]
                        stats.passages_propagated += 1
                        break

        # 3. Map Part 1 (Q1-Q6) & Part 3/4 graphic images from Listening MD
        md_path = _find_listening_md(markdown_dir, year, test_num)
        p1_keys, p34_keys = _extract_listening_images(md_path, img_lookup)
        if len(p1_keys) == 6:
            for idx, key in enumerate(p1_keys, start=1):
                if idx in by_num and not by_num[idx].get("image_url"):
                    by_num[idx]["image_url"] = key
                    stats.part1_images_mapped += 1

        # Group consecutive "Look at the graphic" questions in Part 3/4 (32..100)
        graphic_groups: list[list[int]] = []
        for num in range(32, 101):
            q = by_num.get(num)
            if q and "graphic" in (q.get("question_text") or "").lower():
                if not graphic_groups or num - graphic_groups[-1][-1] > 3:
                    graphic_groups.append([num])
                else:
                    graphic_groups[-1].append(num)
        if p34_keys and len(graphic_groups) == len(p34_keys):
            for grp, key in zip(graphic_groups, p34_keys):
                for num in grp:
                    if not by_num[num].get("image_url"):
                        by_num[num]["image_url"] = key
                        stats.graphic_images_mapped += 1

        # 4. Attach audio_url for Listening (1..100)
        audio_info = audio_lookup.get((year, test_num))
        if audio_info:
            audio_key = audio_info[0]
            for num in range(1, 101):
                if num in by_num and not by_num[num].get("audio_url"):
                    by_num[num]["audio_url"] = audio_key
                    stats.audio_urls_set += 1

        json_path.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
        stats.files_processed += 1

    return stats


def audit_extracted_dataset(staging_dir: Path = DEFAULT_STAGING_DIR) -> AuditReport:
    """Run strict quality validation across all extracted TOEIC JSON files."""
    extracted_dir = staging_dir / "extracted"
    manifest = json.loads((staging_dir / "manifest.json").read_text(encoding="utf-8"))
    img_by_key = {
        _storage_image_key(e.get("year"), Path(e["output_path"])): Path(e["output_path"])
        for e in manifest.get("images", [])
    }
    audio_lookup = build_audio_lookup(staging_dir)
    audio_by_key = {k: Path(v) for k, v in audio_lookup.values()}

    report = AuditReport()
    for json_path in sorted(extracted_dir.glob("ets*_test*.json")):
        report.files_checked += 1
        data = json.loads(json_path.read_text(encoding="utf-8"))
        qs = data.get("questions", [])
        f_issues: Counter[str] = Counter()

        nums = {q.get("question_number") for q in qs}
        miss = set(range(1, 201)) - nums
        if miss:
            f_issues["missing_questions"] += len(miss)
            report.missing_questions += len(miss)

        for q in qs:
            report.total_questions += 1
            num = q["question_number"]
            qt = q.get("question_text") or ""
            cp = q.get("context_passage") or ""
            ex = q.get("explanation") or ""
            opts = q.get("options") or []
            ans = q.get("correct_answer") or ""

            if ans not in {"A", "B", "C", "D"}:
                f_issues["bad_answers"] += 1
                report.bad_answers += 1
            if len(opts) not in (3, 4) or any(not (o.get("text") or "").strip() for o in opts):
                f_issues["bad_options"] += 1
                report.bad_options += 1
            if not qt.strip():
                f_issues["empty_questions"] += 1
                report.empty_questions += 1
            if _IMG_REF_RE.search(cp) or _IMG_REF_RE.search(qt):
                f_issues["broken_img_refs"] += 1
                report.broken_img_refs += 1
            if 131 <= num <= 200 and not cp.strip():
                f_issues["part67_no_passage"] += 1
                report.part67_no_passage += 1

            blob = f"{qt}\n{cp}\n{ex}".lower()
            if any(marker in blob for marker in _SUMMARY_MARKERS):
                f_issues["summary_or_missing_ctx"] += 1
                report.summary_or_missing_ctx += 1

            if 32 <= num <= 100 and (
                "(audio)" in qt.lower()
                or all("(audio)" in (o.get("text") or "").lower() for o in opts)
            ):
                f_issues["part34_audio_placeholder"] += 1
                report.part34_audio_placeholder += 1

            if len(ex.strip()) < 20:
                f_issues["short_explanations"] += 1
                report.short_explanations += 1

            if 1 <= num <= 6:
                img_key = q.get("image_url")
                if not img_key or img_key not in img_by_key or not img_by_key[img_key].exists():
                    f_issues["part1_missing_image"] += 1
                    report.part1_missing_image += 1

            if 1 <= num <= 100:
                aud_key = q.get("audio_url")
                if not aud_key or aud_key not in audio_by_key or not audio_by_key[aud_key].exists():
                    f_issues["listening_missing_audio"] += 1
                    report.listening_missing_audio += 1

        if f_issues:
            report.issues_by_file[json_path.name] = dict(f_issues)

    return report


def main() -> int:
    """CLI entrypoint."""
    parser = argparse.ArgumentParser(description="Repair & audit extracted TOEIC JSONs (0 token).")
    parser.add_argument("--staging-dir", type=Path, default=DEFAULT_STAGING_DIR)
    parser.add_argument("--markdown-dir", type=Path, default=DEFAULT_MARKDOWN_DIR)
    parser.add_argument("--audit-only", action="store_true")
    args = parser.parse_args()

    if not args.audit_only:
        stats = repair_dataset(args.staging_dir, args.markdown_dir)
        print("REPAIR:", json.dumps(asdict(stats), indent=2))

    report = audit_extracted_dataset(args.staging_dir)
    print("AUDIT:", json.dumps(asdict(report), indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
