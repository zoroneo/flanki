"""Deterministic Exam Question -> Grammar Unit / Micro-Lesson backfill tool.

Classifies TOEIC exam questions in Supabase `public.exam_questions` into validated
`(grammar_unit_id, grammar_lesson_id)` pairs from `assets/data/grammar/*.json`:
  - Part 1 (1-6):   always `unit-15-listening-part-1` + best micro-lesson
  - Part 2 (7-31):  always `unit-16-listening-part-2` + best micro-lesson
  - Part 5 (101-130) & Part 6 (131-146): weighted bilingual (VI + EN) grammar rules
    with a pure-vocabulary guard (leaves unrelated vocab-choice questions null)
  - Part 3, 4, 7 (32-100, 147-200): high-threshold check — only tags when the
    explanation explicitly names a concrete grammar structure; else `(None, None)`

Usage:
  python -m tool.backfill_exam_grammar_links --dry-run
  python -m tool.backfill_exam_grammar_links --apply
"""

from __future__ import annotations

import argparse
import json
import os
import re
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx

DEFAULT_GRAMMAR_DIR = Path("assets/data/grammar")
DEFAULT_ENV_PATH = Path(".env")


@dataclass(frozen=True)
class GrammarCatalog:
    """Validated map of unit_id -> ordered list of microLesson dicts."""

    units: dict[str, dict[str, Any]]
    lessons_by_unit: dict[str, list[dict[str, Any]]]

    def is_valid_link(self, unit_id: str | None, lesson_id: str | None) -> bool:
        if not unit_id:
            return False
        lessons = self.lessons_by_unit.get(unit_id)
        if not lessons:
            return False
        if lesson_id is None:
            return True
        return any(l.get("id") == lesson_id for l in lessons)

    def first_lesson_id(self, unit_id: str) -> str | None:
        lessons = self.lessons_by_unit.get(unit_id) or []
        return lessons[0]["id"] if lessons else None


def load_env_file(env_path: Path) -> dict[str, str]:
    """Parse KEY=VALUE pairs from a .env file without mutating os.environ."""
    values: dict[str, str] = {}
    if not env_path.exists():
        return values
    for raw in env_path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        values[k.strip()] = v.strip().strip('"').strip("'")
    return values


def load_grammar_catalog(grammar_dir: Path = DEFAULT_GRAMMAR_DIR) -> GrammarCatalog:
    """Load all grammar units and their microLessons from JSON assets."""
    units: dict[str, dict[str, Any]] = {}
    lessons_by_unit: dict[str, list[dict[str, Any]]] = {}
    for path in sorted(grammar_dir.glob("*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        uid = data["unitId"]
        units[uid] = data
        lessons_by_unit[uid] = list(data.get("microLessons") or [])
    return GrammarCatalog(units=units, lessons_by_unit=lessons_by_unit)


def _norm(text: str | None) -> str:
    return re.sub(r"\s+", " ", (text or "").strip().lower())


def _tokenize(text: str) -> set[str]:
    return {t for t in re.findall(r"[a-zà-ỹ0-9]+", _norm(text)) if len(t) >= 3}


def _part_for_question(question_number: int) -> int:
    if 1 <= question_number <= 6:
        return 1
    if 7 <= question_number <= 31:
        return 2
    if 32 <= question_number <= 70:
        return 3
    if 71 <= question_number <= 100:
        return 4
    if 101 <= question_number <= 130:
        return 5
    if 131 <= question_number <= 146:
        return 6
    if 147 <= question_number <= 200:
        return 7
    return 0


def _pick_best_lesson(
    unit_id: str,
    text_blob: str,
    catalog: GrammarCatalog,
    lesson_hints: list[tuple[re.Pattern[str], int]] | None = None,
) -> str | None:
    lessons = catalog.lessons_by_unit.get(unit_id) or []
    if not lessons:
        return None
    norm_text = _norm(text_blob)
    if lesson_hints:
        for pat, idx in lesson_hints:
            if idx < len(lessons) and pat.search(norm_text):
                return lessons[idx]["id"]

    query_tokens = _tokenize(norm_text)
    best_id = lessons[0]["id"]
    best_score = -1
    for lesson in lessons:
        lesson_text = " ".join(
            str(lesson.get(k) or "") for k in ("title", "summary", "tip", "example")
        )
        overlap = len(query_tokens & _tokenize(lesson_text))
        if overlap > best_score:
            best_score = overlap
            best_id = lesson["id"]
    return best_id


# (unit_id, priority_boost, regex_pattern)
_GRAMMAR_RULES: list[tuple[str, int, re.Pattern[str]]] = [
    # High-specificity structural rules first
    (
        "unit-23-subjunctive-mood",
        5,
        re.compile(
            r"thể giả định|giả định mệnh lệnh|subjunctive|\b(insist|recommend|suggest|require|demand|request|propose)\s+that\b",
            re.I,
        ),
    ),
    (
        "unit-22-causative-verbs",
        5,
        re.compile(
            r"thể cầu khiến|câu cầu khiến|causative|\b(have|has|had|get|got|make|made|let)\s+[\w\s]{1,20}\s+(done|repaired|checked|reviewed|cleaned|sent|updated)\b",
            re.I,
        ),
    ),
    (
        "unit-24-inversion-and-cleft",
        5,
        re.compile(
            r"đảo ngữ phủ định|câu chẻ|cleft sentence|negative inversion|\b(not only|rarely|seldom|hardly|scarcely|no sooner|never before)\b",
            re.I,
        ),
    ),
    (
        "unit-14-conditionals-and-inversion",
        5,
        re.compile(
            r"câu điều kiện|đảo ngữ điều kiện|đảo ngữ loại|conditional\s+(clause|sentence|type)|if\s+clause|\bshould you\b|\bwere\s+(it|he|she|we|they|i)\s+to\b|\bhad\s+(it|he|she|we|they|i)\s+\w+ed\b",
            re.I,
        ),
    ),
    (
        "unit-20-questions-and-tags",
        5,
        re.compile(
            r"câu hỏi đuôi|tag question|câu hỏi gián tiếp|indirect question",
            re.I,
        ),
    ),
    (
        "unit-21-parallel-structure",
        5,
        re.compile(
            r"cấu trúc song song|song hành|parallel structure|parallelism|\b(both\s+.+\s+and|either\s+.+\s+or|neither\s+.+\s+nor|not only\s+.+\s+but also)\b",
            re.I,
        ),
    ),
    (
        "unit-19-noun-clauses",
        4,
        re.compile(
            r"mệnh đề danh ngữ|noun clause",
            re.I,
        ),
    ),
    (
        "unit-06-relative-clauses",
        5,
        re.compile(
            r"mệnh đề quan hệ|đại từ quan hệ|rút gọn mệnh đề quan hệ|relative clause|relative pronoun|reduced relative|\b(who|whom|whose|which|that)\b\s+(is|are|was|were|has|have)",
            re.I,
        ),
    ),
    (
        "unit-02-passive-voice",
        4,
        re.compile(
            r"câu bị động|thể bị động|dạng bị động|passive voice|passive form|bị động với|\bpassive\b",
            re.I,
        ),
    ),
    (
        "unit-08-subject-verb-agreement",
        4,
        re.compile(
            r"hòa hợp chủ[\s\-–]+vị|hòa hợp chủ ngữ|sự hòa hợp|subject[\s\-]verb agreement|\bsva\b|chủ ngữ số ít|chủ ngữ số nhiều|động từ chia số ít|động từ chia số nhiều",
            re.I,
        ),
    ),
    (
        "unit-17-modal-verbs-and-perfect",
        4,
        re.compile(
            r"động từ khuyết thiếu|modal verb|modal perfect|\b(must|should|could|would|might|may)\s+have\s+\w+",
            re.I,
        ),
    ),
    (
        "unit-07-gerunds-and-infinitives",
        4,
        re.compile(
            r"danh động từ|động từ nguyên mẫu|to[\s\-]infinitive|gerund|bare infinitive|v[\-\s]?ing\s+sau|to\s*\+\s*v0|to\s*\+\s*v[\-\s]?bare",
            re.I,
        ),
    ),
    (
        "unit-04-personal-reflexive-pronouns",
        5,
        re.compile(
            r"tính từ sở hữu|đại từ sở hữu|đại từ phản thân|đại từ nhân xưng|đại từ tân ngữ|possessive adjective|possessive pronoun|reflexive pronoun|personal pronoun|object pronoun|subject pronoun",
            re.I,
        ),
    ),
    (
        "unit-05-quantifiers-and-determiners",
        4,
        re.compile(
            r"lượng từ|từ hạn định|quantifier|determiner|\b(another|other|others|each|every|several|many|much|few|little|plenty of|a number of|the number of)\b",
            re.I,
        ),
    ),
    (
        "unit-18-articles",
        4,
        re.compile(
            r"mạo từ|definite article|indefinite article|\barticles?\b",
            re.I,
        ),
    ),
    (
        "unit-11-word-form-adverbs-comparisons",
        4,
        re.compile(
            r"so sánh hơn|so sánh nhất|so sánh bằng|comparative|superlative|\btrạng từ\b|\badverb\b|\bbổ nghĩa cho động từ\b|\bbổ nghĩa cho tính từ\b",
            re.I,
        ),
    ),
    (
        "unit-09-word-form-nouns",
        4,
        re.compile(
            r"\bdanh từ\b.*?(sau mạo từ|sau tính từ|sau giới từ|làm chủ ngữ|làm tân ngữ|vị trí)|cần một danh từ|cần danh từ|cần 1 danh từ|needs? a noun|noun form|noun position",
            re.I,
        ),
    ),
    (
        "unit-10-word-form-verbs-adjectives",
        4,
        re.compile(
            r"\btính từ\b.*?(bổ nghĩa cho danh từ|trước danh từ|sau to[\-\s]?be|linking verb)|cần một tính từ|cần tính từ|cần 1 tính từ|needs? an adjective|adjective form|động từ nguyên thể|động từ chính",
            re.I,
        ),
    ),
    (
        "unit-03-nouns-and-demonstratives",
        3,
        re.compile(
            r"danh từ đếm được|danh từ không đếm được|đại từ chỉ định|countable noun|uncountable noun|demonstrative|\b(this|that|these|those)\b",
            re.I,
        ),
    ),
    (
        "unit-13-conjunctions-and-connectors",
        4,
        re.compile(
            r"liên từ|trạng từ liên kết|từ nối|conjunction|connector|conjunctive adverb|\b(although|though|even though|because|since|while|whereas|unless|until|however|therefore|moreover|furthermore|nevertheless|despite|in spite of)\b",
            re.I,
        ),
    ),
    (
        "unit-12-prepositions",
        4,
        re.compile(
            r"\bgiới từ\b|\bpreposition\b|cụm giới từ|prepositional phrase|đi với giới từ",
            re.I,
        ),
    ),
    (
        "unit-01-tenses",
        4,
        re.compile(
            r"quá khứ đơn|hiện tại hoàn thành|hiện tại đơn|hiện tại tiếp diễn|quá khứ tiếp diễn|quá khứ hoàn thành|tương lai đơn|tương lai hoàn thành|past simple|present perfect|present simple|present continuous|past continuous|past perfect|future simple|future perfect|thì của động từ|mệnh đề thời gian|verb tense",
            re.I,
        ),
    ),
    (
        "unit-25-participles-phrasal-collocations",
        3,
        re.compile(
            r"hiện tại phân từ|quá khứ phân từ|cụm động từ|phrasal verb|collocation|participle",
            re.I,
        ),
    ),
]

# Stricter rule set for Part 3, 4, 7 (require explicit Vietnamese/English grammar term in explanation)
_STRICT_COMPREHENSION_RULES: list[tuple[str, re.Pattern[str]]] = [
    ("unit-06-relative-clauses", re.compile(r"mệnh đề quan hệ|relative clause|rút gọn mệnh đề quan hệ", re.I)),
    ("unit-02-passive-voice", re.compile(r"câu bị động|thể bị động|passive voice", re.I)),
    ("unit-14-conditionals-and-inversion", re.compile(r"câu điều kiện|đảo ngữ điều kiện|conditional sentence", re.I)),
    ("unit-24-inversion-and-cleft", re.compile(r"đảo ngữ phủ định|câu chẻ|cleft sentence", re.I)),
    ("unit-23-subjunctive-mood", re.compile(r"thể giả định|subjunctive mood", re.I)),
    ("unit-22-causative-verbs", re.compile(r"thể cầu khiến|causative verb", re.I)),
    ("unit-21-parallel-structure", re.compile(r"cấu trúc song song|parallel structure", re.I)),
    ("unit-20-questions-and-tags", re.compile(r"câu hỏi đuôi|tag question", re.I)),
    ("unit-01-tenses", re.compile(r"thì (quá khứ hoàn thành|hiện tại hoàn thành|quá khứ đơn|tương lai hoàn thành)|(past|present|future) perfect tense", re.I)),
    ("unit-17-modal-verbs-and-perfect", re.compile(r"động từ khuyết thiếu|modal perfect", re.I)),
]

_PURE_VOCAB_SIGNAL = re.compile(
    r"theo ngữ cảnh|xét về nghĩa|nghĩa phù hợp|từ vựng|in context|vocabulary|based on meaning",
    re.I,
)

_STRONG_GRAMMAR_SIGNAL = re.compile(
    r"tính từ sở hữu|đại từ|mệnh đề quan hệ|câu bị động|thể bị động|hòa hợp|danh từ|tính từ|trạng từ|liên từ|giới từ|thì (quá khứ|hiện tại|tương lai)|câu điều kiện|đảo ngữ|lượng từ|từ hạn định|so sánh|danh động từ|nguyên mẫu|phân từ|mạo từ|cầu khiến|giả định|song song|câu hỏi đuôi|khuyết thiếu|relative clause|passive voice|pronoun|possessive|adverb|adjective|preposition|conjunction|tense|conditional|gerund|infinitive|participle|quantifier|determiner|comparative|superlative|subjunctive|causative|parallel",
    re.I,
)

_PART1_HINTS = [
    (re.compile(r"đang xảy ra|hiện tại tiếp diễn|being\s+\w+ed|is\s+\w+ing|are\s+\w+ing", re.I), 0),
    (re.compile(r"trạng thái|vị trí|positioned|placed|stacked|mounted|hanging|parked", re.I), 1),
]

_PART2_HINTS = [
    (re.compile(r"lặp từ|đồng âm|similar sound|same word|repeat", re.I), 0),
    (re.compile(r"who|when|where|why|how|which|what", re.I), 1),
    (re.compile(r"bẫy|trap|distractor", re.I), 3),
]


def _options_share_stem(options: list[dict[str, Any]]) -> bool:
    texts = [
        re.sub(r"[^a-z]", "", str(o.get("text") or "").lower())
        for o in options
        if isinstance(o, dict)
    ]
    texts = [t for t in texts if len(t) >= 4]
    if len(texts) < 3:
        return False
    first = texts[0]
    for prefix_len in (5, 4):
        if len(first) < prefix_len:
            continue
        pref = first[:prefix_len]
        if sum(1 for t in texts if t.startswith(pref)) >= 3:
            return True
    return False


def classify_exam_question(
    question_number: int,
    question_text: str,
    options: list[dict[str, Any]],
    explanation: str,
    catalog: GrammarCatalog,
) -> tuple[str | None, str | None]:
    """Return a validated `(grammar_unit_id, grammar_lesson_id)` pair or `(None, None)`."""
    part = _part_for_question(question_number)
    exp = explanation or ""
    blob = f"{exp}\n{question_text or ''}"

    if part == 1:
        uid = "unit-15-listening-part-1"
        if uid not in catalog.units:
            return (None, None)
        lid = _pick_best_lesson(uid, blob, catalog, _PART1_HINTS)
        return (uid, lid)

    if part == 2:
        uid = "unit-16-listening-part-2"
        if uid not in catalog.units:
            return (None, None)
        lid = _pick_best_lesson(uid, blob, catalog, _PART2_HINTS)
        return (uid, lid)

    if part in (3, 4, 7):
        for uid, pat in _STRICT_COMPREHENSION_RULES:
            if uid in catalog.units and pat.search(exp):
                return (uid, _pick_best_lesson(uid, exp, catalog))
        return (None, None)

    if part not in (5, 6):
        return (None, None)

    # Pure vocabulary guard for Part 5/6
    has_strong_grammar = bool(_STRONG_GRAMMAR_SIGNAL.search(exp))
    if _PURE_VOCAB_SIGNAL.search(exp) and not has_strong_grammar and not _options_share_stem(options):
        return (None, None)

    # Weighted rule scoring over explanation (priority) + prompt
    scores: Counter[str] = Counter()
    for uid, weight, pat in _GRAMMAR_RULES:
        if uid not in catalog.units:
            continue
        exp_hits = len(pat.findall(exp))
        if exp_hits:
            scores[uid] += weight * min(exp_hits, 3)

    if not scores:
        # Word-form fallback when options share a stem
        if _options_share_stem(options):
            uid = "unit-09-word-form-nouns"
            if uid in catalog.units:
                return (uid, _pick_best_lesson(uid, blob, catalog))
        return (None, None)

    best_uid = scores.most_common(1)[0][0]
    best_lid = _pick_best_lesson(best_uid, exp, catalog)
    return (best_uid, best_lid)


def _fetch_all_questions(base_url: str, service_key: str) -> list[dict[str, Any]]:
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
    }
    rows: list[dict[str, Any]] = []
    offset = 0
    page_size = 1000
    with httpx.Client(timeout=60.0) as client:
        while True:
            resp = client.get(
                f"{base_url}/rest/v1/exam_questions",
                headers=headers,
                params={
                    "select": "id,exam_id,question_number,question_text,options_json,explanation,grammar_unit_id,grammar_lesson_id",
                    "order": "id.asc",
                    "limit": str(page_size),
                    "offset": str(offset),
                },
            )
            resp.raise_for_status()
            batch = resp.json()
            if not batch:
                break
            rows.extend(batch)
            if len(batch) < page_size:
                break
            offset += page_size
    return rows


def _apply_updates(
    base_url: str,
    service_key: str,
    updates: list[tuple[str, str, str | None, str | None]],
) -> set[str]:
    """PATCH grouped `(unit_id, lesson_id)` updates by ID batch and bump exam_papers.version."""
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
        "Prefer": "return=minimal",
    }
    by_target: dict[tuple[str | None, str | None], list[str]] = {}
    touched_exams: set[str] = set()
    for qid, exam_id, uid, lid in updates:
        by_target.setdefault((uid, lid), []).append(qid)
        touched_exams.add(exam_id)

    with httpx.Client(timeout=60.0) as client:
        for (uid, lid), qids in by_target.items():
            for i in range(0, len(qids), 100):
                chunk = qids[i : i + 100]
                in_expr = f"in.({','.join(chunk)})"
                resp = client.patch(
                    f"{base_url}/rest/v1/exam_questions",
                    headers=headers,
                    params={"id": in_expr},
                    json={"grammar_unit_id": uid, "grammar_lesson_id": lid},
                )
                resp.raise_for_status()

        # Bump version for all touched exam_papers so clients auto-refresh
        if touched_exams:
            p_resp = client.get(
                f"{base_url}/rest/v1/exam_papers",
                headers=headers,
                params={"select": "id,version"},
            )
            p_resp.raise_for_status()
            for paper in p_resp.json():
                if paper["id"] in touched_exams:
                    new_ver = int(paper.get("version") or 1) + 1
                    u_resp = client.patch(
                        f"{base_url}/rest/v1/exam_papers",
                        headers=headers,
                        params={"id": f"eq.{paper['id']}"},
                        json={"version": new_ver},
                    )
                    u_resp.raise_for_status()
    return touched_exams


def main() -> int:
    parser = argparse.ArgumentParser(description="Backfill exam_questions grammar links.")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--dry-run", action="store_true", help="Compute stats only.")
    mode.add_argument("--apply", action="store_true", help="Write links and bump versions.")
    args = parser.parse_args()

    env = {**load_env_file(DEFAULT_ENV_PATH), **os.environ}
    url = env.get("SUPABASE_URL", "").rstrip("/")
    key = env.get("SUPABASE_SERVICE_ROLE_KEY", "")
    if not url or not key:
        print("MISSING_ENV: SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY not found.")
        return 2

    catalog = load_grammar_catalog()
    rows = _fetch_all_questions(url, key)

    part_total: Counter[int] = Counter()
    part_tagged: Counter[int] = Counter()
    unit_counts: Counter[str] = Counter()
    updates: list[tuple[str, str, str | None, str | None]] = []

    for r in rows:
        qnum = int(r.get("question_number") or 0)
        part = _part_for_question(qnum)
        part_total[part] += 1
        opts = r.get("options_json") or []
        if isinstance(opts, str):
            try:
                opts = json.loads(opts)
            except json.JSONDecodeError:
                opts = []
        uid, lid = classify_exam_question(
            question_number=qnum,
            question_text=r.get("question_text") or "",
            options=opts,
            explanation=r.get("explanation") or "",
            catalog=catalog,
        )
        if uid is not None:
            if not catalog.is_valid_link(uid, lid):
                raise ValueError(f"Invalid link: {uid} / {lid}")
            part_tagged[part] += 1
            unit_counts[uid] += 1
        if uid != r.get("grammar_unit_id") or lid != r.get("grammar_lesson_id"):
            updates.append((r["id"], r["exam_id"], uid, lid))

    summary = {
        "total_questions": len(rows),
        "tagged_questions": sum(part_tagged.values()),
        "changed_rows": len(updates),
        "by_part": {
            f"part_{p}": {"tagged": part_tagged[p], "total": part_total[p]}
            for p in sorted(part_total)
        },
        "top_units": dict(unit_counts.most_common(25)),
    }

    if args.apply and updates:
        bumped = _apply_updates(url, key, updates)
        summary["bumped_exam_papers"] = len(bumped)
    else:
        summary["bumped_exam_papers"] = 0

    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
