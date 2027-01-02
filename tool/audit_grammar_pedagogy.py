"""Deterministic 5-axis beginner (<450) pedagogy auditor for Flanki grammar units.

Rubric (20 pts per axis, 100 pts total):
  1. Cognitive Load: 3-6 focused microLessons, 3-6 exercises per lesson, summary <= 380 chars,
     all exerciseIds resolve cleanly with no duplicates across lessons.
  2. Beginner Clarity: 0 unexplained grammar acronyms, 0 duplicate lesson titles,
     0 raw English / camelCase formula keys as titles, example + breakdown + tip per lesson.
  3. Scaffolding: every lesson starts with 1-2 easy 2-option warmups before 3-4 option TOEIC items,
     0 duplicate warmup prompts matching original exercises, 0 bare-letter options without media.
  4. Active Recall & Feedback: 5-field structured explanation on every exercise.
  5. TOEIC Transfer: commonTraps >= 2, formulas >= 2, realistic exercises.

Usage:
  python -m tool.audit_grammar_pedagogy
  python -m tool.audit_grammar_pedagogy --json-out report.json
"""

from __future__ import annotations

import argparse
import html
import json
import re
from pathlib import Path
from typing import Any

DEFAULT_GRAMMAR_DIR = Path("assets/data/grammar")
MAX_CORE_CONCEPT_CHARS = 380
MAX_FORMULA_CHARS = 140
MAX_EXTRA_GUIDE_CHARS = 650
_BASE_UNIT_KEYS = frozenset(
    {
        "unitId",
        "title",
        "category",
        "level",
        "kind",
        "coreConcept",
        "formulas",
        "commonTraps",
        "microLessons",
        "exercises",
    }
)

ACRONYM_LIST: tuple[str, ...] = (
    "HTHTTD",
    "QKHTTD",
    "TLHTTD",
    "HTTD",
    "HTHT",
    "QKTD",
    "QKHT",
    "TLTD",
    "TLHT",
    "QKĐ",
    "HTĐ",
    "TLĐ",
    "SVA",
)

_ACRONYM_RE = re.compile(
    r"(?<![A-Za-zÀ-ỹ0-9_])(" + "|".join(re.escape(a) for a in ACRONYM_LIST) + r")(?![A-Za-zÀ-ỹ0-9_])"
)
_CAMEL_MERGE_RE = re.compile(r"[a-z]\d+[a-z]|[A-Za-z]+\d+[a-z]|[a-z][A-Z]")
_VI_DIACRITIC_RE = re.compile(
    r"[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ"
    r"ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ]"
)
_BARE_LETTER_OPT_RE = re.compile(r"^[A-D]$", re.I)

REQUIRED_EXPLANATION_KEYS: tuple[str, ...] = (
    "translation",
    "keySignal",
    "rule",
    "whyCorrect",
    "distractorBreakdown",
)


def _strip_html(text: str) -> str:
    clean = html.unescape(re.sub(r"<[^>]+>", " ", text or ""))
    return re.sub(r"\s+", " ", clean).strip()


def _normalize_prompt(text: str) -> str:
    # Strip warmup intro before <br/> when checking for copied original prompts
    raw = text or ""
    if "<br" in raw.lower():
        parts = re.split(r"<br\s*/?>", raw, maxsplit=1, flags=re.I)
        if len(parts) == 2 and "khởi động" in parts[0].lower():
            raw = parts[1]
    clean = _strip_html(raw).lower()
    clean = re.sub(r"[^a-z0-9à-ỹ\s]", " ", clean)
    return re.sub(r"\s+", " ", clean).strip()


def find_acronyms(text: str) -> list[str]:
    """Return unique unexplained grammar acronyms detected in text."""
    clean = _strip_html(text)
    seen: list[str] = []
    for m in _ACRONYM_RE.finditer(clean):
        tok = m.group(1)
        if tok not in seen:
            seen.append(tok)
    return seen


def is_raw_english_title(title: str) -> bool:
    """Detect camelCase/merged formula keys or pure-ASCII English titles lacking Vietnamese."""
    t = (title or "").strip()
    if not t:
        return True
    if _CAMEL_MERGE_RE.search(t):
        return True
    if "_" in t:
        return True
    # Pure ASCII titles without Vietnamese diacritics are likely raw English keys
    if not _VI_DIACRITIC_RE.search(t):
        return True
    return False


def _collect_text_blobs_for_clarity(unit: dict[str, Any]) -> list[tuple[str, str]]:
    blobs: list[tuple[str, str]] = []
    blobs.append(("coreConcept", str(unit.get("coreConcept") or "")))
    for idx, ml in enumerate(unit.get("microLessons") or []):
        if isinstance(ml, dict):
            for k in ("title", "summary", "example", "exampleBreakdown", "tip"):
                if ml.get(k):
                    blobs.append((f"microLessons[{idx}].{k}", str(ml[k])))
    return blobs


def audit_unit(unit: dict[str, Any]) -> dict[str, Any]:
    """Score a single GrammarUnit dict on the strict 5-axis 100-point rubric."""
    unit_id = str(unit.get("unitId") or "")
    exercises = list(unit.get("exercises") or [])
    ex_by_id = {str(e.get("id")): e for e in exercises if isinstance(e, dict) and e.get("id")}
    micro_lessons = [ml for ml in (unit.get("microLessons") or []) if isinstance(ml, dict)]
    findings: list[str] = []

    # 1. Cognitive Load (0-20)
    if not micro_lessons:
        cog_score = 4.0 if len(exercises) <= 20 else 2.0
        findings.append(f"missing microLessons (monolithic {len(exercises)} exercises)")
    else:
        n_ml = len(micro_lessons)
        sized_ok = 0
        summary_ok = 0
        valid_refs = 0
        total_refs = 0
        seen_ex_ids: set[str] = set()
        dup_ex_ids = 0
        for idx, ml in enumerate(micro_lessons):
            ids = [str(eid) for eid in (ml.get("exerciseIds") or [])]
            total_refs += len(ids)
            for eid in ids:
                if eid in ex_by_id:
                    valid_refs += 1
                if eid in seen_ex_ids:
                    dup_ex_ids += 1
                seen_ex_ids.add(eid)
            if 3 <= len(ids) <= 6:
                sized_ok += 1
            else:
                findings.append(f"microLessons[{idx}] size={len(ids)} outside 3..6")
            summary = str(ml.get("summary") or "").strip()
            if 10 <= len(summary) <= 380:
                summary_ok += 1
            else:
                findings.append(f"microLessons[{idx}] summary length={len(summary)} outside 10..380")

        count_cap_score = 6.0 if (3 <= n_ml <= 6) else (3.0 if n_ml <= 8 else 0.0)
        if not (3 <= n_ml <= 6):
            findings.append(f"microLessons count={n_ml} outside 3..6 cap")
        if dup_ex_ids > 0:
            findings.append(f"duplicate exerciseIds across microLessons: {dup_ex_ids}")
        ref_ratio = (valid_refs / total_refs) if total_refs else 0.0
        if ref_ratio < 1.0:
            findings.append(f"unresolved exerciseIds ratio={ref_ratio:.2f}")
        dup_penalty = min(4.0, dup_ex_ids * 1.0)
        cog_score = max(
            0.0,
            count_cap_score
            + 6.0 * (sized_ok / n_ml)
            + 4.0 * (summary_ok / n_ml)
            + 4.0 * ref_ratio
            - dup_penalty,
        )

    # Theory length gates (anti-wall-of-text)
    core_concept_len = len(_strip_html(str(unit.get("coreConcept") or "")))
    formulas_map = unit.get("formulas") if isinstance(unit.get("formulas"), dict) else {}
    long_formulas = sum(
        1 for v in formulas_map.values() if len(_strip_html(str(v))) > MAX_FORMULA_CHARS
    )
    long_extra_guides = sum(
        1
        for k, v in unit.items()
        if k not in _BASE_UNIT_KEYS
        and isinstance(v, str)
        and len(_strip_html(v)) > MAX_EXTRA_GUIDE_CHARS
    )
    length_penalty = 0.0
    if core_concept_len > MAX_CORE_CONCEPT_CHARS:
        length_penalty += 2.0
        findings.append(
            f"coreConcept length={core_concept_len} (>{MAX_CORE_CONCEPT_CHARS})"
        )
    if long_formulas > 0:
        length_penalty += min(3.0, long_formulas * 0.5)
        findings.append(f"formulas exceeding {MAX_FORMULA_CHARS} chars: {long_formulas}")
    if long_extra_guides > 0:
        length_penalty += min(3.0, long_extra_guides * 1.0)
        findings.append(
            f"extraGuides exceeding {MAX_EXTRA_GUIDE_CHARS} chars: {long_extra_guides}"
        )
    cog_score = max(0.0, cog_score - length_penalty)

    # 2. Beginner Clarity (0-20)
    html_entity_prompt_count = 0
    _entity_re = re.compile(r"&#x27;|&amp;|&quot;", re.I)
    for e in exercises:
        if _entity_re.search(str(e.get("prompt") or "")):
            html_entity_prompt_count += 1
    if html_entity_prompt_count > 0:
        findings.append(f"HTML entity double-escapes in prompts: {html_entity_prompt_count}")
    entity_penalty = min(6.0, html_entity_prompt_count * 1.5)

    acronym_hits: list[str] = []
    for path, text in _collect_text_blobs_for_clarity(unit):
        for h in find_acronyms(text):
            acronym_hits.append(f"{path}:{h}")
    if acronym_hits:
        findings.append(f"unexplained acronyms ({len(acronym_hits)}): {', '.join(acronym_hits[:6])}")
    acronym_penalty = min(8.0, len(acronym_hits) * 2.0)

    dup_title_count = 0
    raw_title_count = 0
    if not micro_lessons:
        ml_clarity = 4.0
    else:
        titles = [str(ml.get("title") or "").strip() for ml in micro_lessons]
        dup_title_count = len(titles) - len(set(titles))
        if dup_title_count > 0:
            findings.append(f"duplicate microLesson titles: {dup_title_count}")
        raw_titles = [t for t in titles if is_raw_english_title(t)]
        raw_title_count = len(raw_titles)
        if raw_title_count > 0:
            findings.append(f"raw English/key titles ({raw_title_count}): {', '.join(raw_titles[:4])}")
        complete_guides = 0
        for idx, ml in enumerate(micro_lessons):
            has_ex = bool(str(ml.get("example") or "").strip())
            has_bd = bool(str(ml.get("exampleBreakdown") or "").strip())
            has_tip = bool(str(ml.get("tip") or "").strip())
            if has_ex and has_bd and has_tip:
                complete_guides += 1
            else:
                findings.append(f"microLessons[{idx}] missing example/exampleBreakdown/tip")
        ml_clarity = 8.0 * (complete_guides / len(micro_lessons))
    title_penalty = min(6.0, dup_title_count * 2.0) + min(6.0, raw_title_count * 2.0)
    clarity_score = max(0.0, (12.0 - acronym_penalty - title_penalty - entity_penalty) + ml_clarity)

    # 3. Scaffolding & Progression (0-20)
    dup_warmup_count = 0
    bare_letter_warmup_count = 0
    conceptual_template_warmup_count = 0
    warmup_answer_leak_count = 0
    if not micro_lessons:
        scaf_score = 4.0
        findings.append("no microLessons for 2-tier warmup -> TOEIC progression")
    else:
        orig_prompts = {
            _normalize_prompt(str(e.get("prompt") or ""))
            for e in exercises
            if len(e.get("options") or []) >= 3 and _normalize_prompt(str(e.get("prompt") or ""))
        }
        warmup_ok = 0
        toeic_ok = 0
        order_ok = 0
        for idx, ml in enumerate(micro_lessons):
            resolved = [ex_by_id[str(eid)] for eid in (ml.get("exerciseIds") or []) if str(eid) in ex_by_id]
            option_counts = [len(e.get("options") or []) for e in resolved]
            n_warm = sum(1 for c in option_counts if c == 2)
            n_toeic = sum(1 for c in option_counts if c >= 3)
            if 1 <= n_warm <= 2:
                warmup_ok += 1
            else:
                findings.append(f"microLessons[{idx}] has {n_warm} 2-option warmups (expected 1..2)")
            if n_toeic >= 2:
                toeic_ok += 1
            else:
                findings.append(f"microLessons[{idx}] has {n_toeic} TOEIC 3-4 option items (expected >=2)")
            seen_toeic = False
            in_order = bool(resolved)
            for e in resolved:
                opts = [str(o).strip() for o in (e.get("options") or [])]
                c = len(opts)
                if c >= 3:
                    seen_toeic = True
                elif c == 2:
                    if seen_toeic:
                        in_order = False
                    raw_p = str(e.get("prompt") or "")
                    if "nhận diện nhanh chủ điểm" in raw_p.lower():
                        conceptual_template_warmup_count += 1
                        findings.append(
                            f"microLessons[{idx}] warmup {e.get('id')} uses banned conceptual template"
                        )
                    ca = str(e.get("correctAnswer") or "").strip()
                    if len(ca) >= 3:
                        prompt_no_tags = _strip_html(raw_p)
                        leak_re = re.compile(rf"(?<![A-Za-z0-9_]){re.escape(ca)}(?![A-Za-z0-9_])", re.I)
                        if leak_re.search(prompt_no_tags):
                            warmup_answer_leak_count += 1
                            findings.append(
                                f"microLessons[{idx}] warmup {e.get('id')} leaks answer '{ca}' in prompt"
                            )
                    norm_w = _normalize_prompt(raw_p)
                    if norm_w and len(norm_w) >= 12 and norm_w in orig_prompts:
                        dup_warmup_count += 1
                        findings.append(f"microLessons[{idx}] warmup {e.get('id')} duplicates original prompt")
                    has_media = bool(str(e.get("audioUrl") or "").strip() or str(e.get("imageUrl") or "").strip())
                    if not has_media and opts and all(_BARE_LETTER_OPT_RE.match(o) for o in opts):
                        bare_letter_warmup_count += 1
                        findings.append(f"microLessons[{idx}] warmup {e.get('id')} has bare-letter options without media")
            if in_order:
                order_ok += 1
            else:
                findings.append(f"microLessons[{idx}] warmup appears after TOEIC item")
        n_ml = len(micro_lessons)
        scaf_penalty = (
            min(8.0, dup_warmup_count * 2.0)
            + min(8.0, bare_letter_warmup_count * 3.0)
            + min(8.0, conceptual_template_warmup_count * 2.0)
            + min(8.0, warmup_answer_leak_count * 2.0)
        )
        scaf_score = max(
            0.0,
            8.0 * (warmup_ok / n_ml) + 7.0 * (toeic_ok / n_ml) + 5.0 * (order_ok / n_ml) - scaf_penalty,
        )

    # 4. Active Recall & Feedback (0-20)
    if not exercises:
        recall_score = 0.0
        findings.append("no exercises")
    else:
        complete_expl = 0
        for e in exercises:
            expl = e.get("explanation")
            if isinstance(expl, dict) and all(expl.get(k) for k in REQUIRED_EXPLANATION_KEYS):
                complete_expl += 1
        recall_score = 20.0 * (complete_expl / len(exercises))
        if complete_expl < len(exercises):
            findings.append(
                f"incomplete 5-field explanation: {len(exercises) - complete_expl}/{len(exercises)}"
            )

    # 5. TOEIC Transfer (0-20)
    traps_count = len(unit.get("commonTraps") or [])
    formulas = unit.get("formulas") or {}
    formulas_count = len(formulas) if isinstance(formulas, (dict, list)) else 0
    toeic_items = sum(1 for e in exercises if len(e.get("options") or []) >= 3)

    transfer_score = (
        (8.0 if traps_count >= 2 else (4.0 if traps_count == 1 else 0.0))
        + (8.0 if formulas_count >= 2 else (4.0 if formulas_count == 1 else 0.0))
        + (4.0 if toeic_items >= 10 else (2.0 if toeic_items > 0 else 0.0))
    )
    if traps_count < 2:
        findings.append(f"commonTraps count={traps_count} (<2)")
    if formulas_count < 2:
        findings.append(f"formulas count={formulas_count} (<2)")

    axes = {
        "cognitive_load": round(cog_score, 2),
        "beginner_clarity": round(clarity_score, 2),
        "scaffolding": round(scaf_score, 2),
        "active_recall": round(recall_score, 2),
        "toeic_transfer": round(transfer_score, 2),
    }
    total = round(sum(axes.values()), 2)
    return {
        "unitId": unit_id,
        "title": str(unit.get("title") or ""),
        "exercise_count": len(exercises),
        "micro_lesson_count": len(micro_lessons),
        "acronym_hit_count": len(acronym_hits),
        "duplicate_title_count": dup_title_count,
        "raw_title_count": raw_title_count,
        "duplicate_warmup_count": dup_warmup_count,
        "bare_letter_warmup_count": bare_letter_warmup_count,
        "html_entity_prompt_count": html_entity_prompt_count,
        "conceptual_template_warmup_count": conceptual_template_warmup_count,
        "warmup_answer_leak_count": warmup_answer_leak_count,
        "core_concept_len": core_concept_len,
        "long_formulas": long_formulas,
        "long_extra_guides": long_extra_guides,
        "axes": axes,
        "total": total,
        "findings": findings,
    }


def audit_directory(grammar_dir: Path = DEFAULT_GRAMMAR_DIR) -> dict[str, Any]:
    """Audit all `unit_*.json` files in grammar_dir and return summary report."""
    files = sorted(grammar_dir.glob("unit_*.json"))
    units: list[dict[str, Any]] = []
    for path in files:
        data = json.loads(path.read_text(encoding="utf-8"))
        units.append(audit_unit(data))

    n = len(units)
    avg_total = round(sum(u["total"] for u in units) / n, 2) if n else 0.0
    avg_axes = {}
    for axis in ("cognitive_load", "beginner_clarity", "scaffolding", "active_recall", "toeic_transfer"):
        avg_axes[axis] = round(sum(u["axes"][axis] for u in units) / n, 2) if n else 0.0

    return {
        "unit_count": n,
        "units_with_micro_lessons": sum(1 for u in units if u["micro_lesson_count"] > 0),
        "units_in_3_6_cap": sum(1 for u in units if 3 <= u["micro_lesson_count"] <= 6),
        "total_exercises": sum(u["exercise_count"] for u in units),
        "total_acronym_hits": sum(u["acronym_hit_count"] for u in units),
        "total_duplicate_titles": sum(u["duplicate_title_count"] for u in units),
        "total_raw_titles": sum(u["raw_title_count"] for u in units),
        "total_duplicate_warmups": sum(u["duplicate_warmup_count"] for u in units),
        "total_bare_letter_warmups": sum(u["bare_letter_warmup_count"] for u in units),
        "total_html_entity_prompts": sum(u["html_entity_prompt_count"] for u in units),
        "total_conceptual_template_warmups": sum(u["conceptual_template_warmup_count"] for u in units),
        "total_warmup_answer_leaks": sum(u["warmup_answer_leak_count"] for u in units),
        "total_bloated_core": sum(
            1 for u in units if u["core_concept_len"] > MAX_CORE_CONCEPT_CHARS
        ),
        "total_long_formulas": sum(u["long_formulas"] for u in units),
        "total_long_extra_guides": sum(u["long_extra_guides"] for u in units),
        "average_total": avg_total,
        "average_axes": avg_axes,
        "min_unit_score": min((u["total"] for u in units), default=0.0),
        "max_unit_score": max((u["total"] for u in units), default=0.0),
        "units": units,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit grammar units for beginner (<450) pedagogy.")
    parser.add_argument("--grammar-dir", type=Path, default=DEFAULT_GRAMMAR_DIR)
    parser.add_argument("--json-out", type=Path, default=None)
    args = parser.parse_args()

    report = audit_directory(args.grammar_dir)
    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")

    print(
        f"Units: {report['unit_count']} | In 3-6 cap: {report['units_in_3_6_cap']}/{report['unit_count']} | "
        f"Exercises: {report['total_exercises']} | Acronym: {report['total_acronym_hits']} | "
        f"DupTitles: {report['total_duplicate_titles']} | RawTitles: {report['total_raw_titles']} | "
        f"DupWarmups: {report['total_duplicate_warmups']} | BareLetter: {report['total_bare_letter_warmups']} | "
        f"Entities: {report['total_html_entity_prompts']} | TemplateW: {report['total_conceptual_template_warmups']} | "
        f"Leaks: {report['total_warmup_answer_leaks']} | "
        f"BloatedCore: {report['total_bloated_core']} | LongFormulas: {report['total_long_formulas']} | "
        f"LongGuides: {report['total_long_extra_guides']}"
    )
    print(
        f"Average: {report['average_total']:.2f}/100 (min {report['min_unit_score']:.2f}, max {report['max_unit_score']:.2f}) | "
        f"Axes: {report['average_axes']}"
    )
    for u in report["units"]:
        a = u["axes"]
        print(
            f"  {u['unitId']:<34} {u['total']:5.1f} "
            f"[cog={a['cognitive_load']:4.1f} clr={a['beginner_clarity']:4.1f} "
            f"scf={a['scaffolding']:4.1f} rec={a['active_recall']:4.1f} trn={a['toeic_transfer']:4.1f}] "
            f"ml={u['micro_lesson_count']:2d} ex={u['exercise_count']:3d} "
            f"dupT={u['duplicate_title_count']} rawT={u['raw_title_count']} "
            f"dupW={u['duplicate_warmup_count']} bare={u['bare_letter_warmup_count']}"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
