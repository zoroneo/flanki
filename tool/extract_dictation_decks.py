"""Extract TOEIC Listening cloze dictation decks from 62 PDFs (0-token) using
official ETS transcripts (with local whisper_cache fallback) and `#t=<start>,<end>`
timestamps already embedded in `D:\\TOEIC_STAGING\\extracted\\*.json`.

Usage:
  python -m tool.extract_dictation_decks
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

import pymupdf

from tool.seed_public_vocab import validate_assembled_payload
from tool.seed_toeic_supabase import DEFAULT_STAGING_DIR

DEFAULT_RAW_BASE = Path(r"D:\TOEIC_MS_THANH_2026\2.KHÓA GIẢI ĐỀ VIDEO 23-24-25\1. TÀI LIỆU ETS 23-24-25")
DEFAULT_MD_BASE = Path(r"D:\TOEIC_MS_THANH_2026_MARKDOWN\2.KHÓA GIẢI ĐỀ VIDEO 23-24-25\1. TÀI LIỆU ETS 23-24-25")
DEFAULT_OUTPUT_PATH = Path(r"D:\TOEIC_STAGING\vocab\dictation_decks.json")

_DOTS_RE = re.compile(r"\.{4,}|_{4,}")
_TEST_NUM_RE = re.compile(r"TEST\s*(\d{1,2})", re.I)
_QNUM_RE = re.compile(r"^\s*(?:Q\s*)?(\d{1,3})\s*[:.]\s*", re.I)
_GROUP_Q_RE = re.compile(r"Questions?\s+(\d{1,3})\s+(?:through|to|-)\s+(\d{1,3})", re.I)
_SPEAKER_PREFIX_RE = re.compile(r"^(?:[MW]-[A-Za-z]{2,3}|Questions?\b|\([ABCD]\))\s*", re.I)
_VALID_WORD_RE = re.compile(r"^[A-Za-z][A-Za-z'-]{1,22}$")
_HEADER_NOISE_RE = re.compile(
    r"(?:Fanpage:|Facebook:|Hotline:|P\s*a\s*g\s*e|Listening\s+Part|BÀI\s+TẬP\s+LISTENING|BIÊN\s+SOẠN|M\s*S\s*T\s*H\s*A\s*N\s*H|Youtube:|Tiktok)",
    re.I,
)


def build_hint(word: str) -> str:
    """Build masked letter hint like `c _ _ _ _ _ (6 chữ cái)`."""
    clean = word.strip()
    if len(clean) <= 1:
        return clean
    masked = clean[0] + " " + " ".join("_" for _ in clean[1:])
    return f"{masked} ({len(clean)} chữ cái)"


def match_cloze_line_to_transcript(line: str, transcript_text: str) -> tuple[str, str, str] | None:
    """Match a PDF cloze line containing `....` against clean transcript text.

    Returns `(expected_word, front_sentence_with_blank, full_sentence_with_bold)` or None.
    """
    cleaned = _SPEAKER_PREFIX_RE.sub("", line).strip()
    cleaned = re.sub(r"\s+", " ", cleaned)
    blanks = list(_DOTS_RE.finditer(cleaned))
    if not blanks or len(blanks) > 3:
        return None

    # Build regex from text segments around blanks; require >= 18 alpha context chars
    context_only = _DOTS_RE.sub(" ", cleaned)
    alpha_chars = sum(c.isalpha() for c in context_only)
    if alpha_chars < 18 or len(context_only.split()) < 4:
        return None

    parts: list[str] = []
    pos = 0
    for m in blanks:
        literal = cleaned[pos : m.start()]
        escaped = re.sub(r"\\\s+", r"\\s+", re.escape(literal))
        parts.append(escaped)
        parts.append(r"([A-Za-z][A-Za-z'-]{1,22})")
        pos = m.end()
    tail = cleaned[pos:]
    parts.append(re.sub(r"\\\s+", r"\\s+", re.escape(tail)))

    pattern = "".join(parts)
    try:
        rx = re.compile(pattern, re.I)
    except re.error:
        return None

    hit = rx.search(transcript_text)
    if not hit:
        return None

    expected = hit.group(1).strip()
    if not _VALID_WORD_RE.match(expected):
        return None

    # Fill secondary blanks (index >= 2) with exact transcript words; blank #1 stays target
    front_buf: list[str] = []
    full_buf: list[str] = []
    pos = 0
    for idx, m in enumerate(blanks):
        seg = cleaned[pos : m.start()]
        front_buf.append(seg)
        full_buf.append(seg)
        word_i = hit.group(idx + 1).strip()
        if not _VALID_WORD_RE.match(word_i):
            return None
        if idx == 0:
            front_buf.append("<u>______</u>")
            full_buf.append(f"<b>{word_i}</b>")
        else:
            front_buf.append(word_i)
            full_buf.append(word_i)
        pos = m.end()
    front_buf.append(cleaned[pos:])
    full_buf.append(cleaned[pos:])

    front_sentence = "".join(front_buf).strip()
    full_sentence = "".join(full_buf).strip()
    return expected, front_sentence, full_sentence


def _load_transcript_by_exam(
    md_base: Path,
    staging_dir: Path,
) -> dict[str, str]:
    """Load clean transcript text per `exam_id` (`ets2023_test01` .. `ets2025_test10`)."""
    by_exam: dict[str, str] = {}

    def _normalize_md(raw: str) -> str:
        t = re.sub(r"!\[[^\]]*\]\([^)]+\)", " ", raw)
        t = re.sub(r"[|#*_`]", " ", t)
        return re.sub(r"\s+", " ", t)

    # 1. ETS 2023 Transcript.md (split by TEST N)
    p23 = md_base / "ETS 2023" / "TRANSCRIPT 2023" / "ETS 2023 Transcript.md"
    if p23.exists():
        txt = p23.read_text(encoding="utf-8")
        chunks = re.split(r"(?=\bTEST\s*(?:10|[1-9])\b)", txt)
        for ch in chunks:
            m = re.match(r"^\s*TEST\s*(10|[1-9])\b", ch)
            if m:
                eid = f"ets2023_test{int(m.group(1)):02d}"
                by_exam[eid] = by_exam.get(eid, "") + " " + _normalize_md(ch)

    # 2. ETS 2024 Transcripts (TEST 1-5 & TEST 6-10)
    for fn in ("LISTENING SCRIPT [TEST 1-5].md", "LISTENING SCRIPT [TEST 6-10].md"):
        p24 = md_base / "ETS 2024" / "TRANSCRIPT 2024" / fn
        if p24.exists():
            txt = p24.read_text(encoding="utf-8")
            chunks = re.split(r"(?=\bTEST\s*(?:10|[1-9])\b)", txt)
            for ch in chunks:
                m = re.match(r"^\s*TEST\s*(10|[1-9])\b", ch)
                if m:
                    eid = f"ets2024_test{int(m.group(1)):02d}"
                    by_exam[eid] = by_exam.get(eid, "") + " " + _normalize_md(ch)

    # 3. ETS 2025 Transcript files
    t25_dir = md_base / "ETS 2025" / "ANSWER KEY (LISTENING - READING)" / "TRANSCRIPT - ANSWER KEY LISTENING"
    if t25_dir.exists():
        for md_file in t25_dir.glob("TEST *.md"):
            m = _TEST_NUM_RE.search(md_file.stem)
            if m:
                eid = f"ets2025_test{int(m.group(1)):02d}"
                by_exam[eid] = _normalize_md(md_file.read_text(encoding="utf-8"))

    # 4. Fallback / supplement from whisper_cache for any missing tests (e.g. ETS 2025 Test 1, 2)
    w_dir = staging_dir / "timestamps" / "whisper_cache"
    if w_dir.exists():
        for wf in w_dir.glob("*.json"):
            eid = wf.stem
            if len(by_exam.get(eid, "")) < 1500:
                segs = json.loads(wf.read_text(encoding="utf-8")).get("segments", [])
                by_exam[eid] = " ".join(s.get("text", "") for s in segs)

    return by_exam


def _load_audio_urls_by_exam(staging_dir: Path) -> dict[str, dict[int, str]]:
    """Map `exam_id -> {question_number: audio_url#t=start,end}`."""
    out: dict[str, dict[int, str]] = {}
    for ef in sorted((staging_dir / "extracted").glob("*.json")):
        dto = json.loads(ef.read_text(encoding="utf-8"))
        qmap: dict[int, str] = {}
        for q in dto.get("questions", []):
            qn = int(q.get("question_number", 0))
            au = q.get("audio_url")
            if 1 <= qn <= 100 and au:
                qmap[qn] = str(au)
        out[ef.stem] = qmap
    return out


def _extract_cloze_entries_from_pdf(
    pdf_path: Path,
    year: str,
    test_num: int,
    default_part: str,
) -> list[dict[str, Any]]:
    """Parse cloze lines with `(qnum, part, text)` from a Ms. Thanh Listening PDF."""
    raw_lines: list[str] = []
    with pymupdf.open(pdf_path) as doc:
        for i, page in enumerate(doc):
            if i == 0 and len(doc) > 1:
                # Skip cover page
                txt0 = page.get_text()
                if "BIÊN SOẠN" in txt0.upper() and not _DOTS_RE.search(txt0):
                    continue
            for ln in page.get_text().splitlines():
                s = ln.strip()
                if s and not _HEADER_NOISE_RE.search(s):
                    raw_lines.append(s)

    entries: list[dict[str, Any]] = []
    cur_part = default_part
    cur_q = 1 if default_part == "1" else (7 if default_part == "2" else 32)
    buf = ""

    def _flush() -> None:
        nonlocal buf
        line = re.sub(r"\s+", " ", buf).strip()
        buf = ""
        if _DOTS_RE.search(line):
            entries.append(
                {
                    "year": year,
                    "test_num": test_num,
                    "part": cur_part,
                    "qnum": cur_q,
                    "line": line,
                }
            )

    for ln in raw_lines:
        mp = re.match(r"^\s*PART\s*([1-4])\b", ln, re.I)
        if mp:
            _flush()
            cur_part = mp.group(1)
            continue
        mg = _GROUP_Q_RE.search(ln)
        if mg:
            _flush()
            cur_q = int(mg.group(1))
            cur_part = "3" if cur_q <= 70 else "4"
            continue
        mq = _QNUM_RE.match(ln)
        if mq:
            qn = int(mq.group(1))
            if 1 <= qn <= 100:
                _flush()
                cur_q = qn
                if qn <= 6:
                    cur_part = "1"
                elif qn <= 31:
                    cur_part = "2"
                elif qn <= 70:
                    cur_part = "3"
                else:
                    cur_part = "4"
                ln = ln[mq.end() :].strip()

        if re.match(r"^(?:\([ABCD]\)|[MW]-[A-Za-z]{2,3}\b)", ln):
            _flush()
            buf = ln
        else:
            buf = f"{buf} {ln}".strip() if buf else ln

        if buf.endswith((".", "?", "!")) and _DOTS_RE.search(buf):
            _flush()

    _flush()
    return entries


def build_dictation_decks(
    raw_base: Path = DEFAULT_RAW_BASE,
    md_base: Path = DEFAULT_MD_BASE,
    staging_dir: Path = DEFAULT_STAGING_DIR,
    max_per_deck: int = 100,
) -> dict[str, Any]:
    """Build `{"decks": [...], "cards": [...]}` from all 62 Listening Cloze PDFs."""
    transcripts = _load_transcript_by_exam(md_base, staging_dir)
    audio_urls = _load_audio_urls_by_exam(staging_dir)

    pdf_sources: list[tuple[str, Path, str]] = [
        ("2023", raw_base / "ETS 2023" / "BÀI TẬP LISTENING [PART 1-2-3-4]", "1"),
        ("2024", raw_base / "ETS 2024" / "FILE ĐỤC LỖ BÀI TẬP LISTENING [ĐIỀN VÀO CHỖ TRỐNG]", "1"),
        ("2025", raw_base / "ETS 2025" / "BÀI TẬP LISTENING (PART 1-2-3-4)", "1"),
    ]

    buckets: dict[str, list[dict[str, Any]]] = {
        "ets_dict_2023_p12": [],
        "ets_dict_2023_p34": [],
        "ets_dict_2024_p12": [],
        "ets_dict_2024_p34": [],
        "ets_dict_2025_all": [],
    }
    seen_keys: set[tuple[str, int, str]] = set()

    for yr, folder, _ in pdf_sources:
        if not folder.exists():
            continue
        for pdf_path in sorted(folder.glob("*.pdf")):
            tm = _TEST_NUM_RE.search(pdf_path.stem)
            if not tm:
                continue
            test_num = int(tm.group(1))
            pm = re.search(r"PART\s*([1-4])", pdf_path.stem, re.I)
            default_part = pm.group(1) if pm else "1"

            eid = f"ets{yr}_test{test_num:02d}"
            t_text = transcripts.get(eid, "")
            a_map = audio_urls.get(eid, {})
            if not t_text or not a_map:
                continue

            entries = _extract_cloze_entries_from_pdf(pdf_path, yr, test_num, default_part)
            for ent in entries:
                qn = ent["qnum"]
                au = a_map.get(qn)
                if not au:
                    continue
                matched = match_cloze_line_to_transcript(ent["line"], t_text)
                if not matched:
                    continue
                expected, front_sent, full_sent = matched
                dedup = (eid, qn, expected.lower())
                if dedup in seen_keys:
                    continue
                seen_keys.add(dedup)

                part = ent["part"]
                if yr == "2025":
                    bucket_id = "ets_dict_2025_all"
                elif part in ("1", "2"):
                    bucket_id = f"ets_dict_{yr}_p12"
                else:
                    bucket_id = f"ets_dict_{yr}_p34"

                buckets[bucket_id].append(
                    {
                        "exam_id": eid,
                        "year": yr,
                        "test_num": test_num,
                        "part": part,
                        "qnum": qn,
                        "audio_url": au,
                        "expected": expected,
                        "front_sent": front_sent,
                        "full_sent": full_sent,
                    }
                )

    deck_specs = [
        ("ets_dict_2023_p12", "ETS Listening Dictation::ETS 2023 - Part 1 & 2", "Nghe chép từ khóa Part 1–2 từ bộ đề ETS 2023 kèm audio chuẩn mốc câu.", 101),
        ("ets_dict_2023_p34", "ETS Listening Dictation::ETS 2023 - Part 3 & 4", "Nghe chép từ khóa hội thoại & bài nói Part 3–4 từ bộ đề ETS 2023.", 102),
        ("ets_dict_2024_p12", "ETS Listening Dictation::ETS 2024 - Part 1 & 2", "Nghe chép từ khóa Part 1–2 từ bộ đề ETS 2024 kèm audio chuẩn mốc câu.", 103),
        ("ets_dict_2024_p34", "ETS Listening Dictation::ETS 2024 - Part 3 & 4", "Nghe chép từ khóa hội thoại & bài nói Part 3–4 từ bộ đề ETS 2024.", 104),
        ("ets_dict_2025_all", "ETS Listening Dictation::ETS 2025 - Part 1–4", "Nghe chép từ khóa Part 1–4 từ bộ đề ETS 2025 kèm audio chuẩn mốc câu.", 105),
    ]

    decks: list[dict[str, Any]] = []
    cards: list[dict[str, Any]] = []

    for deck_id, title, desc, order_idx in deck_specs:
        raw_items = buckets[deck_id]
        if not raw_items:
            continue
        # Sample evenly across tests/parts if larger than max_per_deck
        if len(raw_items) > max_per_deck:
            step = len(raw_items) / max_per_deck
            selected = [raw_items[int(i * step)] for i in range(max_per_deck)]
        else:
            selected = raw_items

        decks.append(
            {
                "id": deck_id,
                "title": title,
                "description": desc,
                "category": "toeic_dictation",
                "band": "Dictation",
                "order_index": order_idx,
                "card_count": len(selected),
                "version": 1,
                "is_published": True,
            }
        )
        for c_idx, it in enumerate(selected, start=1):
            front = (
                f"<b>ETS {it['year']} · Test {it['test_num']:02d} · Part {it['part']} · Q{it['qnum']}</b>"
                f"<br><br>{it['front_sent']}"
                f"<br><br>[sound:{it['audio_url']}]"
                f"<br>[[TYPE_INPUT:{it['expected']}]]"
            )
            back = f"[[TYPE_RESULT:{it['expected']}]]<br><br>{it['full_sent']}"
            cards.append(
                {
                    "id": f"{deck_id}_c{c_idx:03d}",
                    "deck_id": deck_id,
                    "order_index": c_idx,
                    "front": front,
                    "back": back,
                    "hint": build_hint(it["expected"]),
                    "tags": f"ets-dictation,ets{it['year']},part-{it['part']}",
                }
            )

    return {"decks": decks, "cards": cards}


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract TOEIC Listening Dictation cloze decks.")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT_PATH)
    parser.add_argument("--max-per-deck", type=int, default=100)
    args = parser.parse_args()

    payload = build_dictation_decks(max_per_deck=args.max_per_deck)
    validate_assembled_payload(payload)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(
        json.dumps(
            {
                "output": str(args.output),
                "decks": len(payload["decks"]),
                "cards": len(payload["cards"]),
                "per_deck": {d["id"]: d["card_count"] for d in payload["decks"]},
            },
            ensure_ascii=False,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
