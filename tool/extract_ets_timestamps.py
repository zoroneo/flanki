"""Extract per-question `#t=<start>,<end>` audio timestamps for ETS TOEIC exams
using local `faster-whisper` (`tiny.en`, int8 CPU) with monotonic anchor matching
and linear interpolation fallback. Zero extra Storage MB required.

Usage:
  python -m tool.extract_ets_timestamps --exams ets2024_test01
  python -m tool.extract_ets_timestamps --all
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import time
from pathlib import Path
from typing import Any

import numpy as np

from tool.seed_toeic_supabase import DEFAULT_STAGING_DIR, build_local_media_index

DEFAULT_TIMESTAMPS_DIR = DEFAULT_STAGING_DIR / "timestamps"
DEFAULT_WHISPER_MODEL = "tiny.en"

_ONES = {
    "zero": 0, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
    "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
    "eleven": 11, "twelve": 12, "thirteen": 13, "fourteen": 14, "fifteen": 15,
    "sixteen": 16, "seventeen": 17, "eighteen": 18, "nineteen": 19,
}
_TENS = {
    "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50,
    "sixty": 60, "seventy": 70, "eighty": 80, "ninety": 90,
}

_NUMBER_RE = re.compile(
    r"\bnumber\s+([a-z0-9-]+(?:\s+[a-z0-9-]+)?)\b", re.I
)
_GROUP_RE = re.compile(
    r"(?:\bquestions?\s+)?(\d{2,3}|[a-z]+(?:[-\s][a-z]+)?)\s*(?:through|thru|to|[-–])\s*(\d{2,3}|[a-z]+(?:[-\s][a-z]+)?)\s+refer\s+to\b|\bquestions?\s+(\d{2,3}|[a-z]+(?:[-\s][a-z]+)?)\s*(?:through|thru|to|[-–])\s*(\d{2,3}|[a-z]+(?:[-\s][a-z]+)?)\b",
    re.I,
)

# Standard TOEIC Listening anchors: Q1..Q31 individual, Q32..Q100 in 3-question groups
EXPECTED_ANCHOR_STARTS: tuple[int, ...] = tuple(range(1, 32)) + tuple(range(32, 101, 3))


def parse_spoken_int(raw: str) -> int | None:
    """Parse English spoken integers ('32', 'thirty-two', 'thirty two') in 1..100."""
    s = raw.strip().lower().replace("-", " ")
    if not s:
        return None
    m = re.match(r"^(\d{1,3})\b", s)
    if m:
        val = int(m.group(1))
        return val if 1 <= val <= 100 else None

    parts = [p for p in s.split() if p != "and"]
    if not parts:
        return None
    if parts[0] in _ONES:
        return _ONES[parts[0]]
    if parts[0] in _TENS:
        val = _TENS[parts[0]]
        if len(parts) > 1 and parts[1] in _ONES and _ONES[parts[1]] < 10:
            val += _ONES[parts[1]]
        return val if 1 <= val <= 100 else None
    if parts[0] == "one" and len(parts) > 1 and parts[1] == "hundred":
        return 100
    return None


def strip_fragment(url: str) -> str:
    return url.split("#", 1)[0].strip()


def extract_question_ranges(
    segments: list[dict[str, Any]],
    total_duration_sec: float,
) -> tuple[dict[int, tuple[int, int]], dict[str, Any]]:
    """Match monotonic TOEIC Listening anchors and interpolate any missed slots.

    Returns `(ranges_by_qnum, metrics)` where every question 1..100 gets `(start, end)`.
    """
    dur = max(100, int(round(total_duration_sec)))
    raw_hits: list[tuple[int, float]] = []

    for seg in segments:
        txt = str(seg.get("text") or "")
        start_t = float(seg.get("start") or 0.0)
        for m in _NUMBER_RE.finditer(txt):
            q = parse_spoken_int(m.group(1))
            if q is not None and 1 <= q <= 100:
                raw_hits.append((q, start_t))
        for m in _GROUP_RE.finditer(txt):
            g1 = m.group(1) or m.group(3) or ""
            g2 = m.group(2) or m.group(4) or ""
            q_start = parse_spoken_int(g1)
            q_end = parse_spoken_int(g2)
            if (
                q_start is not None
                and q_end is not None
                and 32 <= q_start <= 98
                and q_end == q_start + 2
                and (q_start - 32) % 3 == 0
            ):
                raw_hits.append((q_start, start_t))

    # Deduplicate hits for the same anchor within 3s, keep earliest
    expected = EXPECTED_ANCHOR_STARTS
    expected_idx = {q: i for i, q in enumerate(expected)}
    valid_hits: list[tuple[int, int, float]] = []
    for q_hit, t_hit in raw_hits:
        idx = expected_idx.get(q_hit)
        if idx is None:
            continue
        if valid_hits and valid_hits[-1][0] == idx and (t_hit - valid_hits[-1][2]) < 3.0:
            continue
        valid_hits.append((idx, q_hit, t_hit))

    # DP Longest Increasing Subsequence over expected anchor indices with >= 4s spacing
    n = len(valid_hits)
    dp_len = [1] * n
    dp_prev = [-1] * n
    best_i = -1
    best_len = 0

    for i in range(n):
        idx_i, _, t_i = valid_hits[i]
        for j in range(i):
            idx_j, _, t_j = valid_hits[j]
            if idx_j < idx_i and (t_i - t_j) >= 4.0 * (idx_i - idx_j):
                if dp_len[j] + 1 > dp_len[i]:
                    dp_len[i] = dp_len[j] + 1
                    dp_prev[i] = j
        if dp_len[i] > best_len:
            best_len = dp_len[i]
            best_i = i

    anchor_times: dict[int, float] = {}
    cur = best_i
    while cur != -1:
        _, q_hit, t_hit = valid_hits[cur]
        anchor_times[q_hit] = max(0.0, t_hit - 1.0)
        cur = dp_prev[cur]

    matched_count = len(anchor_times)

    # Interpolate missing anchor starts linearly
    if 1 not in anchor_times:
        anchor_times[1] = 0.0
    known_indices = [i for i, q in enumerate(expected) if q in anchor_times]

    filled_anchors: dict[int, int] = {}
    for pos_i, q in enumerate(expected):
        if q in anchor_times:
            filled_anchors[q] = int(round(anchor_times[q]))
            continue
        prev_i = max((k for k in known_indices if k < pos_i), default=0)
        next_i = next((k for k in known_indices if k > pos_i), None)
        t_prev = anchor_times[expected[prev_i]]
        if next_i is None:
            # Extrapolate toward end of audio
            span_slots = max(1, len(expected) - prev_i)
            est = t_prev + (dur - t_prev) * ((pos_i - prev_i) / span_slots)
        else:
            t_next = anchor_times[expected[next_i]]
            est = t_prev + (t_next - t_prev) * ((pos_i - prev_i) / (next_i - prev_i))
        filled_anchors[q] = max(0, min(dur - 1, int(round(est))))

    # Build monotonic (start, end) per anchor group, then assign to Q1..Q100
    ranges: dict[int, tuple[int, int]] = {}
    for idx, q in enumerate(expected):
        s_sec = filled_anchors[q]
        if idx + 1 < len(expected):
            next_s = filled_anchors[expected[idx + 1]]
            e_sec = max(s_sec + 2, min(dur, next_s + 1))
        else:
            e_sec = dur
        if q <= 31:
            ranges[q] = (s_sec, e_sec)
        else:
            for offset in range(3):
                ranges[q + offset] = (s_sec, e_sec)

    metrics = {
        "matched_anchors": matched_count,
        "total_anchors": len(expected),
        "match_ratio": round(matched_count / len(expected), 3),
        "duration_sec": dur,
    }
    return ranges, metrics


def transcribe_mp3_cached(
    mp3_path: Path,
    cache_path: Path,
    model: Any | None = None,
    model_name: str = DEFAULT_WHISPER_MODEL,
    force: bool = False,
) -> tuple[list[dict[str, Any]], float, Any]:
    """Run faster-whisper with local JSON segment caching."""
    if cache_path.exists() and not force:
        cached = json.loads(cache_path.read_text(encoding="utf-8"))
        return cached["segments"], float(cached["duration_sec"]), model

    if model is None:
        from faster_whisper import WhisperModel

        model = WhisperModel(model_name, device="cpu", compute_type="int8")

    # Decode MP3 via ffmpeg to 16kHz mono float32 PCM (avoids PyAV metadata_errors incompatibility)
    proc = subprocess.run(
        [
            "ffmpeg", "-nostdin", "-threads", "0", "-i", str(mp3_path),
            "-f", "f32le", "-ac", "1", "-acodec", "pcm_f32le", "-ar", "16000", "-",
        ],
        capture_output=True,
        check=True,
        timeout=180,
    )
    audio_np = np.frombuffer(proc.stdout, dtype=np.float32)
    segs_iter, info = model.transcribe(
        audio_np,
        language="en",
        vad_filter=True,
        beam_size=1,
    )
    segments = [
        {"start": round(s.start, 2), "end": round(s.end, 2), "text": s.text.strip()}
        for s in segs_iter
    ]
    duration_sec = float(getattr(info, "duration", 0.0) or (segments[-1]["end"] if segments else 2700.0))
    cache_path.parent.mkdir(parents=True, exist_ok=True)
    cache_path.write_text(
        json.dumps(
            {"duration_sec": round(duration_sec, 2), "segments": segments},
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )
    return segments, duration_sec, model


def apply_timestamps_to_exam(
    exam_path: Path,
    ranges: dict[int, tuple[int, int]],
) -> int:
    """Attach `#t=<start>,<end>` to Q1..Q100 `audio_url` in an extracted exam JSON."""
    dto = json.loads(exam_path.read_text(encoding="utf-8"))
    updated = 0
    for q in dto.get("questions", []):
        qnum = int(q.get("question_number", 0))
        if 1 <= qnum <= 100 and q.get("audio_url"):
            base = strip_fragment(str(q["audio_url"]))
            s_sec, e_sec = ranges[qnum]
            q["audio_url"] = f"{base}#t={s_sec},{e_sec}"
            updated += 1
    exam_path.write_text(json.dumps(dto, ensure_ascii=False, indent=2), encoding="utf-8")
    return updated


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract TOEIC audio timestamps with faster-whisper.")
    parser.add_argument("--staging-dir", type=Path, default=DEFAULT_STAGING_DIR)
    parser.add_argument("--exams", nargs="*", default=None)
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--model", type=str, default=DEFAULT_WHISPER_MODEL)
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    extracted_dir = args.staging_dir / "extracted"
    all_files = sorted(extracted_dir.glob("*.json"))
    if not args.all and args.exams:
        wanted = set(args.exams)
        exam_files = [f for f in all_files if f.stem in wanted]
    elif args.all:
        exam_files = all_files
    else:
        raise SystemExit("Specify --exams <id...> or --all")

    media_index = build_local_media_index(args.staging_dir)
    cache_dir = args.staging_dir / "timestamps" / "whisper_cache"
    summary: list[dict[str, Any]] = []
    model = None
    t0 = time.time()

    for ef in exam_files:
        dto = json.loads(ef.read_text(encoding="utf-8"))
        first_audio = next(
            (strip_fragment(q["audio_url"]) for q in dto.get("questions", []) if q.get("audio_url")),
            None,
        )
        if not first_audio or first_audio not in media_index:
            raise FileNotFoundError(f"Audio file not found in manifest for {ef.stem}: {first_audio}")
        mp3_path = media_index[first_audio]
        cache_path = cache_dir / f"{ef.stem}.json"

        t_exam = time.time()
        segments, dur_sec, model = transcribe_mp3_cached(
            mp3_path, cache_path, model=model, model_name=args.model, force=args.force
        )
        ranges, metrics = extract_question_ranges(segments, dur_sec)
        updated = apply_timestamps_to_exam(ef, ranges)
        rec = {
            "exam_id": ef.stem,
            "updated_q": updated,
            "elapsed_sec": round(time.time() - t_exam, 1),
            **metrics,
        }
        summary.append(rec)
        print(json.dumps(rec, ensure_ascii=False), flush=True)

    summary_path = args.staging_dir / "timestamps" / "summary.json"
    summary_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.write_text(
        json.dumps({"total_elapsed_sec": round(time.time() - t0, 1), "exams": summary}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
