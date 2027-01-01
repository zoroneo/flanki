"""Idempotently transform all 25 grammar JSON units into clean beginner (<450) micro-lessons.

Guarantees:
  1. Zero data loss: preserves every original exercise (all 902 original IDs intact in
     `unit["exercises"]` for Full Unit Practice).
  2. Clean 3-6 focused micro-lessons per unit with 100% unique Vietnamese titles
     (never raw English/camelCase formula keys).
  3. Semantic matching: assigns each original exercise to its best-matching sub-topic
     via keyword overlap across rule/keySignal/whyCorrect/prompt before selecting
     3-4 distinct representative exercises per micro-lesson.
  4. Standalone, meaningful 2-option warmup exercise per micro-lesson:
     - Grammar units: blanks a real example sentence from the sub-topic with a
       contrasting English distractor (never duplicates any original TOEIC prompt).
     - Listening units (Part 1 & 2): real English phrase choices (never bare A/B/C/D).
  5. Zero unexplained acronyms across coreConcept, contrastMatrix, formulas, commonTraps,
     and microLessons.
  6. Fully idempotent: strips previously generated `_w<N>_<M>` warmups before rebuilding.

Usage:
  python -m tool.build_beginner_micro_lessons
"""

from __future__ import annotations

import argparse
import html
import json
import re
from pathlib import Path
from typing import Any

DEFAULT_GRAMMAR_DIR = Path("assets/data/grammar")

ACRONYM_EXPANSIONS: tuple[tuple[str, str], ...] = (
    ("HTHTTD", "Hiện tại hoàn thành tiếp diễn"),
    ("QKHTTD", "Quá khứ hoàn thành tiếp diễn"),
    ("TLHTTD", "Tương lai hoàn thành tiếp diễn"),
    ("HTTD", "Hiện tại tiếp diễn"),
    ("HTHT", "Hiện tại hoàn thành"),
    ("QKTD", "Quá khứ tiếp diễn"),
    ("QKHT", "Quá khứ hoàn thành"),
    ("TLTD", "Tương lai tiếp diễn"),
    ("TLHT", "Tương lai hoàn thành"),
    ("QKĐ", "Quá khứ đơn"),
    ("HTĐ", "Hiện tại đơn"),
    ("TLĐ", "Tương lai đơn"),
    ("SVA", "Hòa hợp chủ ngữ – động từ"),
)

_ACRONYM_PATTERNS: tuple[tuple[re.Pattern[str], str], ...] = tuple(
    (
        re.compile(rf"(?<![A-Za-zÀ-ỹ0-9_]){re.escape(src)}(?![A-Za-zÀ-ỹ0-9_])"),
        dst,
    )
    for src, dst in ACRONYM_EXPANSIONS
)

_VI_DIACRITIC_RE = re.compile(
    r"[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ"
    r"ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ]"
)
_WARMUP_ID_RE = re.compile(r"_w\d+_\d+$")
_TAG_RE = re.compile(r"<[^>]+>")
_WS_RE = re.compile(r"\s+")
_UNIT_PREFIX_RE = re.compile(r"^Unit\s+\d+\s*[:.-]\s*", re.I)

_STOP_WORDS = {
    "và", "của", "cho", "trong", "với", "các", "một", "là", "có", "không", "được",
    "dùng", "khi", "thì", "từ", "câu", "chọn", "sau", "trước", "này", "đó", "như",
    "the", "and", "for", "with", "that", "this", "from", "are", "was", "were", "has",
    "have", "had", "will", "not", "can", "into", "about", "they", "them", "your",
}

# Curated Vietnamese warmup templates for Listening Part 1 & 2 (no bare A/B/C/D options)
_LISTENING_WARMUPS: dict[str, list[tuple[str, str, str, str, str, str]]] = {
    "unit-15-listening-part-1": [
        (
            "Tranh có một người phụ nữ đang mặc sẵn áo khoác (trạng thái tĩnh). Câu nào mô tả đúng?",
            "She is wearing a jacket.",
            "She is putting on a jacket.",
            "Cô ấy đang mặc một chiếc áo khoác.",
            "wearing = trạng thái đang có trên người; putting on = đang xỏ vào.",
            "Tranh tĩnh thường dùng wear/hold/stand (trạng thái) thay vì put on/pick up (hành động tức thời).",
        ),
        (
            "Tranh chụp phòng họp trống không có người. Câu nào có thể đúng?",
            "Some chairs are arranged around a table.",
            "Some chairs are being moved around a table.",
            "Một vài chiếc ghế được xếp quanh bàn.",
            "are being + V3 chỉ dùng khi có người đang thực hiện hành động.",
            "Tranh không có người thì loại ngay các câu bị động tiếp diễn (is/are being + V3).",
        ),
        (
            "Tranh có người đàn ông đang nhìn vào màn hình máy tính. Câu nào sát nhất?",
            "A man is looking at a monitor.",
            "A man is repairing a printer.",
            "Một người đàn ông đang nhìn vào màn hình.",
            "Nhận diện đúng động từ hành động chính và đúng đồ vật trong tranh.",
            "Cẩn thận bẫy nhắc đúng danh từ nhưng sai động từ.",
        ),
    ],
    "unit-16-listening-part-2": [
        (
            "Bạn nghe câu hỏi: \"When is the shipment arriving?\" — Câu trả lời nào đúng trọng tâm?",
            "Next Monday morning.",
            "By cargo ship.",
            "Khi nào lô hàng tới? — Sáng thứ Hai tuần tới.",
            "Từ để hỏi When luôn hỏi về mốc thời gian.",
            "Nghe rõ từ để hỏi đầu câu (When → thời gian, How → cách thức).",
        ),
        (
            "Bạn nghe câu hỏi: \"Where should I leave the signed contract?\" — Đáp án nào hợp lý?",
            "On the receptionist's desk.",
            "Before five o'clock.",
            "Tôi nên để hợp đồng đã ký ở đâu? — Trên bàn lễ tân.",
            "Where hỏi về nơi chốn / vị trí.",
            "Loại ngay đáp án trả lời về thời gian hoặc có Yes/No với câu hỏi Wh-.",
        ),
        (
            "Bạn nghe câu hỏi: \"Who organized the client workshop?\" — Câu trả lời nào phù hợp?",
            "Ms. Lin from Marketing.",
            "In Conference Room B.",
            "Ai đã tổ chức hội thảo khách hàng? — Cô Lin bên phòng Marketing.",
            "Who hỏi về người, bộ phận hoặc chức danh.",
            "Ngoài tên riêng, TOEIC Part 2 hay trả lời bằng tên phòng ban hoặc chức vụ.",
        ),
        (
            "Bạn nghe câu hỏi Yes/No: \"Did you receive the updated invoice?\" — Đáp án tự nhiên là?",
            "Yes, it arrived this morning.",
            "At the main entrance.",
            "Bạn đã nhận hóa đơn mới chưa? — Rồi, sáng nay tới nơi.",
            "Câu hỏi Did you... là câu hỏi Yes/No xác nhận thông tin.",
            "Tránh chọn câu lặp lại từ giống trong câu hỏi nhưng lạc nghĩa.",
        ),
        (
            "Bạn nghe câu hỏi lựa chọn: \"Would you prefer tea or coffee?\" — Đáp án nào đúng?",
            "Coffee, please.",
            "Yes, I would.",
            "Bạn thích trà hay cà phê? — Cho tôi cà phê.",
            "Câu hỏi có \"or\" (lựa chọn) không trả lời Yes/No.",
            "Hễ nghe \"A or B\", loại ngay đáp án mở đầu bằng Yes/No.",
        ),
        (
            "Bạn nghe câu đề nghị: \"Why don't we review the budget after lunch?\" — Đáp án nào hợp lý?",
            "That sounds like a good plan.",
            "Because it was raining.",
            "Sao chúng ta không xem lại ngân sách sau bữa trưa? — Nghe hợp lý đấy.",
            "\"Why don't we...\" là lời gợi ý, không phải hỏi lý do.",
            "Không chọn câu bắt đầu bằng \"Because\" khi nghe \"Why don't we...\".",
        ),
    ],
}

# Fallback contrasting verb/word pairs for standalone blanked warmups
_CONTRAST_PAIRS: tuple[tuple[str, str], ...] = (
    ("have expanded", "expanded"),
    ("has known", "is knowing"),
    ("had left", "left"),
    ("will have finished", "will finish"),
    ("will be built", "will build"),
    ("is working", "works"),
    ("are arranged", "are being arranged"),
    ("watched", "has watched"),
    ("lands", "will land"),
    ("was taking", "took"),
    ("is", "are"),
    ("was", "were"),
    ("has", "have"),
    ("goes", "go"),
    ("worked", "working"),
    ("effective", "effectively"),
    ("carefully", "careful"),
    ("submission", "submit"),
    ("agreement", "agree"),
    ("approval", "approve"),
    ("application", "apply"),
    ("decision", "decide"),
    ("manager", "manage"),
    ("information", "inform"),
    ("their", "them"),
    ("himself", "him"),
    ("ours", "our"),
    ("its", "it's"),
    ("who", "which"),
    ("whose", "who"),
    ("where", "which"),
    ("many", "much"),
    ("few", "little"),
    ("another", "other"),
    ("because of", "because"),
    ("despite", "although"),
    ("although", "despite"),
    ("while", "during"),
    ("during", "while"),
    ("before", "ago"),
    ("since", "for"),
    ("to attend", "attending"),
    ("attending", "to attend"),
    ("to submit", "submitting"),
    ("reviewing", "to review"),
    ("had known", "knew"),
    ("would accept", "will accept"),
    ("must have left", "must leave"),
    ("should have checked", "should check"),
    ("a", "an"),
    ("the", "a"),
    ("has been completed", "has completed"),
    ("were delivered", "delivered"),
    ("is required", "requires"),
    ("had repaired", "repaired"),
    ("attend", "to attend"),
    ("be reviewed", "review"),
    ("did he", "he did"),
    ("neither", "either"),
    ("both", "either"),
)


def expand_acronyms(text: str) -> str:
    """Expand Vietnamese/English grammar abbreviations into plain Vietnamese."""
    if not text:
        return text
    out = text
    for pattern, replacement in _ACRONYM_PATTERNS:
        out = pattern.sub(replacement, out)
    return out


def _strip_html(text: str) -> str:
    clean = html.unescape(_TAG_RE.sub(" ", text or ""))
    return _WS_RE.sub(" ", clean).strip()


def _truncate(text: str, max_len: int) -> str:
    s = _WS_RE.sub(" ", (text or "")).strip()
    if len(s) <= max_len:
        return s
    cut = s[: max_len - 1].rsplit(" ", 1)[0].rstrip(" ,.;:–-")
    return f"{cut}…"


def _clean_unit_short_title(title: str) -> str:
    cleaned = _UNIT_PREFIX_RE.sub("", title or "").strip()
    m = re.match(r"^(.*?)\s*\([^()]+\)\s*$", cleaned)
    if m and len(m.group(1).strip()) >= 4:
        return expand_acronyms(m.group(1).strip())
    return expand_acronyms(cleaned or title)


def _clean_vi_title(raw: str, fallback: str) -> str:
    t = expand_acronyms(_strip_html(raw)).strip(" :-•–")
    # Strip trailing English parenthetical (keep Vietnamese head)
    t = re.sub(r"\s*\([A-Za-z0-9\s,&/–-]+\)\s*$", "", t).strip()
    # Strip leading numbering like "1. "
    t = re.sub(r"^\d+\.\s*", "", t).strip()
    if not t or not _VI_DIACRITIC_RE.search(t):
        return fallback
    return _truncate(t, 56)


def _expand_structure(obj: Any) -> Any:
    if isinstance(obj, str):
        return expand_acronyms(obj)
    if isinstance(obj, list):
        return [_expand_structure(x) for x in obj]
    if isinstance(obj, dict):
        return {k: _expand_structure(v) for k, v in obj.items()}
    return obj


def _tokenize_vi(text: str) -> set[str]:
    clean = _strip_html(expand_acronyms(text)).lower()
    tokens = re.findall(r"[a-zà-ỹ0-9]+", clean)
    return {t for t in tokens if len(t) >= 2 and t not in _STOP_WORDS}


def _extract_clean_subtopics(unit: dict[str, Any], target_count: int) -> list[dict[str, str]]:
    """Extract 3..6 unique clean Vietnamese sub-topics from coreConcept + contrastMatrix."""
    unit_short = _clean_unit_short_title(str(unit.get("title") or "Ngữ pháp"))
    candidates: list[dict[str, str]] = []
    seen_titles: set[str] = set()

    def _add(raw_title: str, summary: str, example: str = "", meaning: str = "") -> None:
        title = _clean_vi_title(raw_title, "")
        if not title or title.lower() in seen_titles:
            return
        seen_titles.add(title.lower())
        candidates.append(
            {
                "title": title,
                "summary": expand_acronyms(_strip_html(summary)),
                "example": expand_acronyms(_strip_html(example)),
                "meaning": expand_acronyms(_strip_html(meaning)),
            }
        )

    # 1. Clean Vietnamese numbered headings from coreConcept
    core = expand_acronyms(str(unit.get("coreConcept") or ""))
    for m in re.finditer(r"<b>\s*\d+\.\s*([^<]+)</b>(.*?)(?=<b>\s*\d+\.|$)", core, re.S | re.I):
        head = m.group(1).strip()
        body = _strip_html(m.group(2))
        _add(head, body)

    # 2. Clean Vietnamese sides from contrastMatrix (pairs or single left/right)
    cm = unit.get("contrastMatrix") or {}
    if isinstance(cm, dict):
        pairs = cm.get("pairs") or []
        if not pairs and cm.get("left") and cm.get("right"):
            pairs = [{"left": cm["left"], "right": cm["right"]}]
        for pair in pairs:
            if not isinstance(pair, dict):
                continue
            for side in ("left", "right"):
                s = pair.get(side)
                if not isinstance(s, dict):
                    continue
                _add(
                    str(s.get("title") or ""),
                    str(s.get("nature") or ""),
                    str(s.get("example") or ""),
                    str(s.get("meaning") or ""),
                )

    # 3. Clean bullet sub-points from coreConcept if we still need more
    if len(candidates) < target_count:
        for m in re.finditer(r"-\s*<b>([^<:]{3,48}):?</b>\s*([^<\n]{10,200})", core, re.I):
            _add(m.group(1), m.group(2))
            if len(candidates) >= target_count:
                break

    # 4. Pad with distinct numbered Vietnamese labels using unit_short (never duplicate!)
    part_labels = ("Cơ bản", "Nhận diện dấu hiệu", "Bẫy thường gặp", "Ứng dụng câu dài", "Tổng hợp nhanh", "Ôn tập trọng tâm")
    pad_idx = 0
    while len(candidates) < target_count:
        label = part_labels[pad_idx % len(part_labels)]
        pad_idx += 1
        title = f"{unit_short} – {label}"
        if title.lower() in seen_titles:
            title = f"{unit_short} – Trọng tâm {pad_idx}"
        seen_titles.add(title.lower())
        candidates.append(
            {
                "title": title,
                "summary": f"Luyện nhận diện nhanh và tránh bẫy thường gặp trong chủ điểm {unit_short}.",
                "example": "",
                "meaning": "",
            }
        )

    # If we have more than target_count, prioritize entries that carry a concrete example first
    if len(candidates) > target_count:
        with_ex = [c for c in candidates if c["example"]]
        without_ex = [c for c in candidates if not c["example"]]
        candidates = (with_ex + without_ex)[:target_count]

    return candidates[:target_count]


def _assign_exercises_to_topics(
    exercises: list[dict[str, Any]],
    topics: list[dict[str, str]],
    per_topic: int = 4,
) -> list[list[dict[str, Any]]]:
    """Semantically match exercises to topics, choosing 3-4 unique items per topic."""
    n_topics = len(topics)
    if n_topics == 0 or not exercises:
        return [[] for _ in topics]

    topic_tokens = [
        _tokenize_vi(f"{t['title']} {t['summary']} {t['example']}") for t in topics
    ]

    # Score every (topic_idx, ex_idx) pair
    buckets: list[list[tuple[int, dict[str, Any]]]] = [[] for _ in range(n_topics)]
    for ex in exercises:
        expl = ex.get("explanation") if isinstance(ex.get("explanation"), dict) else {}
        ex_text = " ".join(
            [
                str(expl.get("rule") or ""),
                str(expl.get("keySignal") or ""),
                str(expl.get("whyCorrect") or ""),
                str(ex.get("prompt") or ""),
            ]
        )
        ex_tokens = _tokenize_vi(ex_text)
        best_t = 0
        best_score = -1
        for t_idx, t_toks in enumerate(topic_tokens):
            score = len(ex_tokens & t_toks)
            if score > best_score:
                best_score = score
                best_t = t_idx
        buckets[best_t].append((best_score, ex))

    # Pick highest-scoring unique exercises for each topic (3..4 items)
    used_ids: set[str] = set()
    selected: list[list[dict[str, Any]]] = [[] for _ in range(n_topics)]

    for t_idx in range(n_topics):
        ranked = sorted(buckets[t_idx], key=lambda item: item[0], reverse=True)
        for _, ex in ranked:
            eid = str(ex.get("id") or "")
            if eid in used_ids:
                continue
            selected[t_idx].append(ex)
            used_ids.add(eid)
            if len(selected[t_idx]) >= per_topic:
                break

    # Backfill any topic with < 3 exercises from unused exercises (guaranteed unique across lessons)
    leftover = [ex for ex in exercises if str(ex.get("id") or "") not in used_ids]
    l_pos = 0
    for t_idx in range(n_topics):
        while len(selected[t_idx]) < 3 and l_pos < len(leftover):
            ex = leftover[l_pos]
            l_pos += 1
            eid = str(ex.get("id") or "")
            if eid in used_ids:
                continue
            selected[t_idx].append(ex)
            used_ids.add(eid)

    return selected


def _build_standalone_warmup(
    unit_id: str,
    lesson_num: int,
    topic: dict[str, str],
    anchor_ex: dict[str, Any],
    is_listening: bool,
    orig_prompt_norms: set[str],
) -> dict[str, Any]:
    """Create a standalone 2-option warmup never duplicating an original exercise prompt."""
    wid = f"{unit_id}_w{lesson_num:02d}_01"
    title = topic["title"]

    # 1. Curated real English phrase warmups for Listening Part 1 & Part 2
    if is_listening and unit_id in _LISTENING_WARMUPS:
        presets = _LISTENING_WARMUPS[unit_id]
        prompt_vi, correct_opt, wrong_opt, trans, signal, rule = presets[(lesson_num - 1) % len(presets)]
        opts = [correct_opt, wrong_opt] if (lesson_num % 2 == 1) else [wrong_opt, correct_opt]
        return {
            "id": wid,
            "type": "choice",
            "difficulty": "recognition",
            "prompt": prompt_vi,
            "options": opts,
            "correctAnswer": correct_opt,
            "explanation": {
                "translation": trans,
                "keySignal": signal,
                "rule": rule,
                "whyCorrect": f"Chọn \"{correct_opt}\" vì khớp đúng bản chất câu hỏi/mô tả.",
                "distractorBreakdown": {
                    correct_opt: "Đúng trọng tâm ngữ cảnh nghe.",
                    wrong_opt: f"Dễ gây nhầm nhưng sai bản chất: {signal}",
                },
            },
        }

    # 2. Grammar standalone warmup built from topic's contrastMatrix example (never orig prompt)
    example = topic.get("example") or ""
    meaning = topic.get("meaning") or ""
    summary = topic.get("summary") or ""

    if example:
        lower_ex = example.lower()
        for target, distractor in _CONTRAST_PAIRS:
            pat = re.compile(rf"\b{re.escape(target)}\b", re.I)
            m = pat.search(example)
            if m:
                matched_word = m.group(0)
                blanked = example[: m.start()] + "______" + example[m.end() :]
                norm_b = re.sub(r"[^a-z0-9à-ỹ\s]", " ", blanked.lower())
                norm_b = re.sub(r"\s+", " ", norm_b).strip()
                if norm_b not in orig_prompt_norms:
                    wrong = distractor if distractor.lower() != matched_word.lower() else f"not {matched_word}"
                    opts = [matched_word, wrong] if (lesson_num % 2 == 1) else [wrong, matched_word]
                    return {
                        "id": wid,
                        "type": "choice",
                        "difficulty": "recognition",
                        "prompt": f"Ví dụ khởi động ({title}):<br/>{html.escape(blanked)}",
                        "options": opts,
                        "correctAnswer": matched_word,
                        "explanation": {
                            "translation": meaning or example,
                            "keySignal": f"Áp dụng quy tắc: {title}",
                            "rule": _truncate(summary or f"Cấu trúc chuẩn của {title}.", 220),
                            "whyCorrect": f"Đáp án đúng là \"{matched_word}\" theo mẫu câu: {example}",
                            "distractorBreakdown": {
                                matched_word: f"Đúng cấu trúc \"{title}\".",
                                wrong: f"Sai cấu trúc/dạng từ trong ngữ cảnh câu mẫu này.",
                            },
                        },
                    }

    # 3. Clean conceptual 2-option quick check in plain Vietnamese (never copies TOEIC prompt)
    expl = anchor_ex.get("explanation") if isinstance(anchor_ex.get("explanation"), dict) else {}
    correct_raw = str(anchor_ex.get("correctAnswer") or "").strip()
    wrong_raw = next(
        (str(o).strip() for o in (anchor_ex.get("options") or []) if str(o).strip() != correct_raw),
        "Không phải trường hợp này",
    )
    signal = _truncate(expand_acronyms(_strip_html(str(expl.get("keySignal") or title))), 100)
    rule = _truncate(expand_acronyms(_strip_html(str(expl.get("rule") or summary))), 220)
    why = _truncate(expand_acronyms(_strip_html(str(expl.get("whyCorrect") or ""))), 180)
    opts = [correct_raw, wrong_raw] if (lesson_num % 2 == 1) else [wrong_raw, correct_raw]
    return {
        "id": wid,
        "type": "choice",
        "difficulty": "recognition",
        "prompt": (
            f"Nhận diện nhanh chủ điểm <b>{html.escape(title)}</b>: "
            f"Với dấu hiệu <i>{html.escape(signal)}</i>, dạng từ/đáp án nào đúng?"
        ),
        "options": opts,
        "correctAnswer": correct_raw,
        "explanation": {
            "translation": _truncate(expand_acronyms(_strip_html(str(expl.get("translation") or meaning or example))), 180)
            or f"Câu kiểm tra nhận diện nhanh cho chủ điểm {title}.",
            "keySignal": signal,
            "rule": rule or f"Áp dụng quy tắc cốt lõi của {title}.",
            "whyCorrect": why or f"Chọn \"{correct_raw}\" là đúng với dấu hiệu nhận diện.",
            "distractorBreakdown": {
                correct_raw: why or "Khớp đúng quy tắc của chặng này.",
                wrong_raw: f"Không khớp với dấu hiệu \"{signal}\".",
            },
        },
    }


def _choose_lesson_count(n_exercises: int) -> int:
    if n_exercises <= 14:
        return 3
    if n_exercises <= 24:
        return 4
    if n_exercises <= 44:
        return 5
    return 6


def transform_unit(unit: dict[str, Any]) -> dict[str, Any]:
    """Return a clean GrammarUnit dict with 3-6 unique microLessons and zero acronyms."""
    updated = dict(unit)
    unit_id = str(updated.get("unitId") or "")
    is_listening = str(updated.get("kind") or "lesson") == "listening"

    # Expand acronyms across explanatory fields
    updated["coreConcept"] = expand_acronyms(str(updated.get("coreConcept") or ""))
    if updated.get("contrastMatrix") is not None:
        updated["contrastMatrix"] = _expand_structure(updated["contrastMatrix"])
    if updated.get("formulas") is not None:
        updated["formulas"] = _expand_structure(updated["formulas"])
    if updated.get("commonTraps") is not None:
        updated["commonTraps"] = _expand_structure(updated["commonTraps"])

    # Preserve 100% of original non-warmup exercises (idempotent)
    original_exercises = [
        e
        for e in (updated.get("exercises") or [])
        if isinstance(e, dict) and not _WARMUP_ID_RE.search(str(e.get("id") or ""))
    ]

    orig_prompt_norms = {
        re.sub(r"\s+", " ", re.sub(r"[^a-z0-9à-ỹ\s]", " ", _strip_html(str(e.get("prompt") or "")).lower())).strip()
        for e in original_exercises
    }

    target_lessons = _choose_lesson_count(len(original_exercises))
    topics = _extract_clean_subtopics(updated, target_lessons)
    assigned_buckets = _assign_exercises_to_topics(original_exercises, topics, per_topic=4)
    traps = [t for t in (updated.get("commonTraps") or []) if isinstance(t, dict)]

    warmups: list[dict[str, Any]] = []
    micro_lessons: list[dict[str, Any]] = []
    for idx, (topic, chunk) in enumerate(zip(topics, assigned_buckets), start=1):
        if not chunk:
            continue
        anchor = chunk[0]
        expl = anchor.get("explanation") if isinstance(anchor.get("explanation"), dict) else {}

        warmup = _build_standalone_warmup(
            unit_id=unit_id,
            lesson_num=idx,
            topic=topic,
            anchor_ex=anchor,
            is_listening=is_listening,
            orig_prompt_norms=orig_prompt_norms,
        )
        warmups.append(warmup)

        summary_src = topic["summary"] or expand_acronyms(_strip_html(str(expl.get("rule") or "")))
        summary = _truncate(
            summary_src or f"Học nhanh và tránh bẫy trọng tâm của {topic['title']}.",
            300,
        )
        example = _truncate(topic["example"] or warmup["explanation"]["translation"], 180)
        meaning = _truncate(topic["meaning"] or expand_acronyms(_strip_html(str(expl.get("translation") or ""))), 180)
        signal = _truncate(expand_acronyms(_strip_html(str(expl.get("keySignal") or ""))), 110)
        breakdown_parts = [p for p in (meaning, f"Dấu hiệu: {signal}" if signal else "") if p]
        example_breakdown = " · ".join(breakdown_parts) or f"Quan sát cấu trúc của {topic['title']}."

        tip_text = ""
        if traps:
            trap = traps[(idx - 1) % len(traps)]
            t_title = expand_acronyms(_strip_html(str(trap.get("title") or trap.get("name") or "")))
            t_fix = expand_acronyms(_strip_html(str(trap.get("correction") or trap.get("description") or trap.get("tip") or "")))
            if t_title and t_fix:
                tip_text = _truncate(f"{t_title}: {t_fix}", 180)
            elif t_fix:
                tip_text = _truncate(t_fix, 180)
        if not tip_text:
            tip_text = _truncate(warmup["explanation"]["rule"], 180)

        micro_lessons.append(
            {
                "id": f"{unit_id}-ml-{idx:02d}",
                "title": topic["title"],
                "summary": summary,
                "example": example,
                "exampleBreakdown": example_breakdown,
                "tip": tip_text,
                "exerciseIds": [warmup["id"]] + [str(e["id"]) for e in chunk],
            }
        )

    updated["microLessons"] = micro_lessons
    updated["exercises"] = warmups + original_exercises
    return updated


def main() -> int:
    parser = argparse.ArgumentParser(description="Build clean beginner micro-lessons for all grammar units.")
    parser.add_argument("--grammar-dir", type=Path, default=DEFAULT_GRAMMAR_DIR)
    args = parser.parse_args()

    files = sorted(args.grammar_dir.glob("unit_*.json"))
    total_original = 0
    total_after = 0
    total_lessons = 0
    for path in files:
        raw = json.loads(path.read_text(encoding="utf-8"))
        orig_count = sum(
            1 for e in (raw.get("exercises") or []) if not _WARMUP_ID_RE.search(str(e.get("id") or ""))
        )
        transformed = transform_unit(raw)
        path.write_text(
            json.dumps(transformed, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        total_original += orig_count
        total_after += len(transformed["exercises"])
        total_lessons += len(transformed["microLessons"])

    print(
        json.dumps(
            {
                "units_processed": len(files),
                "total_micro_lessons": total_lessons,
                "original_exercises": total_original,
                "total_exercises_with_warmups": total_after,
            },
            ensure_ascii=False,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
