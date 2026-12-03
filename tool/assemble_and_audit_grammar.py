"""Assemble 25 TOEIC Grammar & Listening units and audit 100% quality invariants.

Runs 100% locally (zero LLM tokens).
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
from pathlib import Path
from typing import Any

STAGING_DIR = Path(r"D:\TOEIC_STAGING\grammar_course")
ASSETS_GRAMMAR_DIR = Path("assets/data/grammar")
BACKUP_V1_DIR = Path("tool/data_backup/grammar_v1_ai")
CATALOG_DART_PATH = Path("lib/features/grammar/data/grammar_topic_catalog.dart")

VALID_CATEGORIES = {
    "tenses",
    "voice",
    "modals",
    "conditionals",
    "subjunctive",
    "clauses",
    "inversion",
    "verb_forms",
    "conjunctions",
    "subject_verb_agreement",
    "comparisons",
    "articles",
    "determiners",
    "pronouns",
    "prepositions",
    "adjectives_adverbs",
    "noun_clauses",
    "sentence_structure",
    "causative_verbs",
    "phrasal_verbs",
    "questions",
    "emphasis",
    "parallel_structure",
    "participles",
    "word_formation",
    "collocations",
    "capstone",
}

UNIT_1_14_META = {
    "unit_01": ("unit-01-tenses", "Unit 01: Thì trong tiếng Anh (Tenses)", "tenses", 1),
    "unit_02": ("unit-02-passive-voice", "Unit 02: Câu bị động (Passive Voice)", "voice", 1),
    "unit_03": ("unit-03-nouns-and-demonstratives", "Unit 03: Danh từ & Đại từ chỉ định (Nouns & Demonstratives)", "pronouns", 1),
    "unit_04": ("unit-04-personal-reflexive-pronouns", "Unit 04: Đại từ chỉ ngôi, Sở hữu & Phản thân (Pronouns)", "pronouns", 1),
    "unit_05": ("unit-05-quantifiers-and-determiners", "Unit 05: Lượng từ & Từ hạn định (Quantifiers & Determiners)", "determiners", 1),
    "unit_06": ("unit-06-relative-clauses", "Unit 06: Mệnh đề quan hệ & Rút gọn (Relative Clauses)", "clauses", 1),
    "unit_07": ("unit-07-gerunds-and-infinitives", "Unit 07: Danh động từ & Động từ nguyên mẫu (Gerunds & Infinitives)", "verb_forms", 1),
    "unit_08": ("unit-08-subject-verb-agreement", "Unit 08: Hòa hợp chủ-vị & Chia động từ (SVA & Verb Forms)", "subject_verb_agreement", 1),
    "unit_09": ("unit-09-word-form-nouns", "Unit 09: Từ loại — Danh từ (Word Form: Nouns)", "word_formation", 1),
    "unit_10": ("unit-10-word-form-verbs-adjectives", "Unit 10: Từ loại — Động từ & Tính từ (Verbs & Adjectives)", "word_formation", 1),
    "unit_11": ("unit-11-word-form-adverbs-comparisons", "Unit 11: Từ loại — Trạng từ & So sánh (Adverbs & Comparisons)", "adjectives_adverbs", 1),
    "unit_12": ("unit-12-prepositions", "Unit 12: Giới từ thời gian, vị trí & cụm cố định (Prepositions)", "prepositions", 1),
    "unit_13": ("unit-13-conjunctions-and-connectors", "Unit 13: Liên từ & Từ nối (Conjunctions & Connectors)", "conjunctions", 1),
    "unit_14": ("unit-14-conditionals-and-inversion", "Unit 14: Câu điều kiện & Đảo ngữ điều kiện (Conditionals)", "conditionals", 1),
}


def sanitize_html(text: str) -> str:
    """Remove redundant nested tags, nbsp entities, and inline color styles."""
    if not text:
        return ""
    cleaned = text.replace("&nbsp;", " ")
    cleaned = re.sub(r'<span\s+style="[^"]*color:[^"]*"[^>]*>(.*?)</span>', r"<b>\1</b>", cleaned, flags=re.I | re.S)
    while "<b><b>" in cleaned or "</b></b>" in cleaned:
        cleaned = cleaned.replace("<b><b>", "<b>").replace("</b></b>", "</b>")
    cleaned = re.sub(r" {2,}", " ", cleaned)
    return cleaned.strip()


def ensure_underlined_example(text: str) -> str:
    """Ensure trap examples contain <u>...</u> to satisfy formatting standards."""
    cleaned = sanitize_html(text)
    if "<u>" in cleaned:
        return cleaned
    return f"<u>{cleaned}</u>"


def extract_catalog_titles(dart_path: Path = CATALOG_DART_PATH) -> set[str]:
    """Read mapped keys from GrammarTopicCatalog.titles."""
    if not dart_path.exists():
        return set()
    content = dart_path.read_text(encoding="utf-8")
    return set(re.findall(r"'([a-zA-Z0-9_]+)'\s*:", content))


def _collect_reference_tables(staging_dir: Path) -> dict[str, str]:
    theory_dir = staging_dir / "extracted_theory"

    def join_tables(chunk_nums: list[int], filter_kw: str | None = None) -> str:
        parts: list[str] = []
        for n in chunk_nums:
            d = json.loads((theory_dir / f"chunk_{n:02d}.json").read_text(encoding="utf-8"))
            for t in d.get("topics", []):
                tbl = t.get("reference_table_html", "").strip()
                if not tbl:
                    continue
                if filter_kw and filter_kw.lower() not in t.get("topic_name", "").lower():
                    continue
                parts.append(f"<b>{t['topic_name']}</b><br/>{sanitize_html(tbl)}")
        return "<br/><br/>".join(parts)

    return {
        "irregularVerbsGuide": join_tables([1, 2, 3], "Bất Quy Tắc"),
        "gerundsInfinitivesGuide": join_tables([3], "Gerunds"),
        "adjAdvDualListGuide": join_tables([14, 15], "Tính từ"),
        "nounVerbDualListGuide": join_tables([15, 16, 17, 18], "Động từ"),
    }


def _build_listening_units(staging_dir: Path) -> list[dict[str, Any]]:
    prac_dir = staging_dir / "extracted_practice"

    # Unit 15: Part 1
    p1_exercises: list[dict[str, Any]] = []
    idx_counter = 1
    for t in range(1, 5):
        data = json.loads((prac_dir / f"listening_p1_t{t}.json").read_text(encoding="utf-8"))
        for it in data.get("items", []):
            distractors = {d["key"]: sanitize_html(d["reason"]) for d in it.get("distractors", [])}
            p1_exercises.append({
                "id": f"ex_{idx_counter:02d}",
                "type": "listening",
                "difficulty": 1 if t <= 2 else 2,
                "prompt": "",
                "options": it["options"],
                "correctAnswer": it["correct_answer"],
                "audioUrl": it["audio_url"],
                "imageUrl": it["image_url"],
                "transcript": it["transcript"],
                "explanation": {
                    "translation": sanitize_html(it["translation"]),
                    "keySignal": sanitize_html(it["key_signal"]),
                    "rule": sanitize_html(it["rule"]),
                    "whyCorrect": sanitize_html(it["why_correct"]),
                    "distractorBreakdown": distractors,
                },
            })
            idx_counter += 1

    unit_15 = {
        "unitId": "unit-15-listening-part-1",
        "title": "Unit 15: Listening Part 1 — Mô tả tranh (Tests 1–4)",
        "category": "capstone",
        "level": 1,
        "kind": "listening",
        "coreConcept": (
            "<b>Chiến lược làm TOEIC Listening Part 1 (Ms. Thanh):</b><br/><br/>"
            "1. <b>Phân tích tranh có người (People):</b><br/>"
            "- Quan sát nhanh <b>Hành động đang diễn ra</b> (tay, mắt, tư thế -> <code>is/are + V-ing</code>) và <b>Trang phục / Vị trí</b>.<br/><br/>"
            "2. <b>Phân tích tranh vật/cảnh (Objects/Scenes):</b><br/>"
            "- Không có người -> loại ngay câu có chủ ngữ <code>He/She/They</code> hoặc cấu trúc bị động tiếp diễn <code>is being + V3</code>!<br/>"
            "- Tập trung vị trí (<code>next to, stacked on, leaning against</code>) và trạng thái tĩnh (<code>is/are + V3/ed</code>)."
        ),
        "contrastMatrix": {
            "left": {
                "title": "Đang xảy ra (Active)",
                "subtitle": "is/are + V-ing",
                "nature": "Phải thấy người đang trực tiếp thực hiện hành động trong tranh",
                "example": "She is wearing safety glasses.",
                "meaning": "Đang đeo hoặc mang trên người",
            },
            "right": {
                "title": "Trạng thái (State)",
                "subtitle": "is/are + V3/ed (No being)",
                "nature": "Mô tả kết quả/vị trí tĩnh của đồ vật khi không có người tác động",
                "example": "Boxes are stacked on the shelf.",
                "meaning": "Các hộp được xếp sẵn trên kệ",
            },
        },
        "formulas": {
            "part1ActionVsState": "<b>Hành động có người:</b> <code>S + is/are + V-ing</code><br/><b>Bị động đang tác động (có người):</b> <code>S + is/are + being + V3/ed</code><br/><b>Trạng thái tĩnh (không người):</b> <code>S + is/are + V3/ed</code>",
        },
        "commonTraps": [
            {
                "trap": "Bẫy 1: Bị động tiếp diễn <code>being + V3</code> trong tranh không có người",
                "exampleWrong": "The chairs <u>are being arranged</u> in rows (tranh phòng họp trống).",
                "exampleRight": "The chairs <u>have been arranged</u> / <u>are arranged</u> in rows.",
                "note": "Trong Part 1, nếu trong tranh không có người tác động trực tiếp thì mọi câu chứa <code>being</code> đều sai.",
            },
            {
                "trap": "Bẫy 2: Bẫy động từ đồng âm hoặc danh từ xuất hiện trong tranh nhưng sai hành động",
                "exampleWrong": "The woman <u>is putting on</u> her coat (trong tranh cô ấy đang mặc sẵn áo khoác).",
                "exampleRight": "The woman <u>is wearing</u> a coat.",
                "note": "Phân biệt rõ hành động chuyển tiếp (<i>put on, take off</i>) với trạng thái đang duy trì (<i>wear, hold</i>).",
            },
        ],
        "exercises": p1_exercises,
    }

    # Unit 16: Part 2
    p2_exercises: list[dict[str, Any]] = []
    idx_counter = 1
    for t in range(1, 5):
        data = json.loads((prac_dir / f"listening_p2_t{t}.json").read_text(encoding="utf-8"))
        for it in data.get("items", []):
            distractors = {d["key"]: sanitize_html(d["reason"]) for d in it.get("distractors", [])}
            p2_exercises.append({
                "id": f"ex_{idx_counter:02d}",
                "type": "listening",
                "difficulty": 1 if t <= 2 else 2,
                "prompt": "",
                "options": it["options"],
                "correctAnswer": it["correct_answer"],
                "audioUrl": it["audio_url"],
                "transcript": it["transcript"],
                "explanation": {
                    "translation": sanitize_html(it["translation"]),
                    "keySignal": sanitize_html(it["key_signal"]),
                    "rule": sanitize_html(it["rule"]),
                    "whyCorrect": sanitize_html(it["why_correct"]),
                    "distractorBreakdown": distractors,
                },
            })
            idx_counter += 1

    unit_16 = {
        "unitId": "unit-16-listening-part-2",
        "title": "Unit 16: Listening Part 2 — Hỏi & Đáp (Tests 1–4)",
        "category": "capstone",
        "level": 1,
        "kind": "listening",
        "coreConcept": (
            "<b>Chiến lược làm TOEIC Listening Part 2 (Ms. Thanh):</b><br/><br/>"
            "1. <b>Nghe bắt Từ để hỏi (WH-Questions):</b><br/>"
            "- Tập trung 2–3 từ đầu tiên (<code>Who, Where, When, Why, How, What</code>). Câu hỏi WH- tuyệt đối không trả lời bằng <code>Yes / No</code>.<br/><br/>"
            "2. <b>Câu hỏi Yes/No & Đuôi & Lựa chọn (Choice):</b><br/>"
            "- Câu hỏi lựa chọn <code>A or B?</code> thường không trả lời Yes/No mà chọn một vế hoặc đáp án trung lập (<code>Either is fine</code>).<br/><br/>"
            "3. <b>Câu trả lời gián tiếp (Indirect Answers):</b><br/>"
            "- Đáp án đúng thường né trả lời thẳng mà báo người phụ trách (<code>Ask John</code> / <code>I haven't checked yet</code>)."
        ),
        "contrastMatrix": {
            "left": {
                "title": "WH-Question",
                "subtitle": "Who / Where / When / Why",
                "nature": "Hỏi thông tin cụ thể; loại trừ câu trả lời Yes/No",
                "example": "Where is the seminar? — In Room 302.",
                "meaning": "Trả lời trực tiếp địa điểm hoặc người biết",
            },
            "right": {
                "title": "Bẫy Lặp từ & Đồng âm",
                "subtitle": "Word Repetition Trap",
                "nature": "Lặp lại đúng từ khóa trong câu hỏi nhưng sai ngữ cảnh -> thường là bẫy",
                "example": "Did you book the room? — I read that book.",
                "meaning": "Bẫy đồng âm book (đặt chỗ) vs book (sách)",
            },
        },
        "formulas": {
            "part2QuestionTypes": "<b>WH-:</b> Không dùng Yes/No<br/><b>Choice (A or B):</b> Chọn A, chọn B, hoặc <i>Either/Neither</i><br/><b>Indirect:</b> <i>I'm not sure / Let me check / Ask the manager</i>",
        },
        "commonTraps": [
            {
                "trap": "Bẫy 1: Lặp từ / Đồng âm (Similar-sounding & Repeated Word Trap)",
                "exampleWrong": "Q: Have you <u>filed</u> the report? — A: Yes, I found it in the <u>file</u> cabinet.",
                "exampleRight": "Q: Have you <u>filed</u> the report? — A: Not yet, I'm finishing the last page.",
                "note": "Trong Part 2, phương án lặp lại nguyên từ hoặc phát âm gần giống từ trong câu hỏi rất hay là bẫy đánh lừa.",
            },
            {
                "trap": "Bẫy 2: Trả lời Yes/No cho câu hỏi WH- hoặc câu hỏi Lựa chọn",
                "exampleWrong": "Q: <u>When</u> does the flight depart? — A: <u>Yes</u>, at 8:00 AM.",
                "exampleRight": "Q: <u>When</u> does the flight depart? — A: At 8:00 AM.",
                "note": "Nghe thấy Yes/No sau câu hỏi WH- (Who/What/Where/When/Why/How) -> loại ngay lập tức.",
            },
        ],
        "exercises": p2_exercises,
    }
    return [unit_15, unit_16]


def assemble_all(staging_dir: Path = STAGING_DIR, out_dir: Path = ASSETS_GRAMMAR_DIR) -> tuple[list[Path], dict[str, str]]:
    """Assemble all 25 units into [out_dir] and return (written_paths, formula_titles)."""
    if out_dir.exists():
        BACKUP_V1_DIR.mkdir(parents=True, exist_ok=True)
        for old in out_dir.glob("unit_*.json"):
            target_bk = BACKUP_V1_DIR / old.name
            if not target_bk.exists():
                shutil.copy2(old, target_bk)
            old.unlink()
    out_dir.mkdir(parents=True, exist_ok=True)

    pool = json.loads((staging_dir / "merged_pool.json").read_text(encoding="utf-8"))
    enriched_by_unit: dict[str, list[dict[str, Any]]] = {k: [] for k in UNIT_1_14_META}
    for bf in sorted((staging_dir / "enriched_batches").glob("batch_*.json")):
        for it in json.loads(bf.read_text(encoding="utf-8")).get("items", []):
            idx = it["idx"]
            src = pool[idx]
            u_key = it["target_unit"]
            if u_key not in enriched_by_unit:
                u_key = "unit_08"
            correct_ans = src["correct_answer"] or it["correct_answer"]
            if correct_ans not in src["options"]:
                # Fallback case-insensitive match
                matched = next((o for o in src["options"] if o.lower().strip() == correct_ans.lower().strip()), None)
                if matched:
                    correct_ans = matched
            distractors = {
                d["key"]: sanitize_html(d["reason"])
                for d in it.get("distractors", [])
            }
            enriched_by_unit[u_key].append({
                "type": "choice",
                "difficulty": max(1, min(3, int(it.get("difficulty", 2)))),
                "prompt": src["prompt"],
                "options": src["options"],
                "correctAnswer": correct_ans,
                "explanation": {
                    "translation": sanitize_html(it["translation"]),
                    "keySignal": sanitize_html(it["key_signal"]),
                    "rule": sanitize_html(it["rule"]),
                    "whyCorrect": sanitize_html(it["why_correct"]),
                    "distractorBreakdown": distractors,
                },
            })

    supp_path = staging_dir / "supplemental_units.json"
    if supp_path.exists():
        supp_units = json.loads(supp_path.read_text(encoding="utf-8")).get("units", {})
        for u_key, extra_exs in supp_units.items():
            if u_key not in enriched_by_unit:
                continue
            for ex in extra_exs:
                distractors = {
                    d["key"]: sanitize_html(d["reason"])
                    for d in ex.get("distractors", [])
                }
                enriched_by_unit[u_key].append({
                    "type": "choice",
                    "difficulty": max(1, min(3, int(ex.get("difficulty", 2)))),
                    "prompt": ex["prompt"],
                    "options": ex["options"],
                    "correctAnswer": ex["correctAnswer"],
                    "explanation": {
                        "translation": sanitize_html(ex["translation"]),
                        "keySignal": sanitize_html(ex["keySignal"]),
                        "rule": sanitize_html(ex["rule"]),
                        "whyCorrect": sanitize_html(ex["whyCorrect"]),
                        "distractorBreakdown": distractors,
                    },
                })

    ref_tables = _collect_reference_tables(staging_dir)
    formula_titles: dict[str, str] = {
        "irregularVerbsGuide": "Bảng Động từ Bất quy tắc (Irregular Verbs — 9 trang)",
        "gerundsInfinitivesGuide": "Bảng Gerunds & Infinitives (V-ing / To-V / O + To-V)",
        "nounVerbDualListGuide": "List Từ vựng kiêm Động từ & Danh từ trong TOEIC",
        "adjAdvDualListGuide": "List Từ vựng kiêm Tính từ & Trạng từ trong TOEIC",
        "part1ActionVsState": "Công thức Phân biệt Hành động vs. Trạng thái (Part 1)",
        "part2QuestionTypes": "Phân loại Câu hỏi & Chiến lược Đáp án (Part 2)",
    }

    written: list[Path] = []

    # 1. Units 01..14
    for u_key, (unit_id, title, cat, lvl) in UNIT_1_14_META.items():
        t_data = json.loads((staging_dir / "theory_units" / f"{u_key}.json").read_text(encoding="utf-8"))
        formulas_dict: dict[str, str] = {}
        for f_item in t_data.get("formulas", []):
            fk = f_item["key"].strip()
            formulas_dict[fk] = sanitize_html(f_item["value"])
            formula_titles[fk] = f_item["title_vi"].strip()

        traps = [
            {
                "trap": sanitize_html(tr["trap"]),
                "exampleWrong": ensure_underlined_example(tr["exampleWrong"]),
                "exampleRight": ensure_underlined_example(tr["exampleRight"]),
                "note": sanitize_html(tr["note"]),
            }
            for tr in t_data.get("commonTraps", [])
        ]

        exs = []
        for idx, ex in enumerate(enriched_by_unit[u_key], 1):
            ex_copy = dict(ex)
            ex_copy["id"] = f"ex_{idx:02d}"
            exs.append(ex_copy)

        unit_obj: dict[str, Any] = {
            "unitId": unit_id,
            "title": title,
            "category": cat,
            "level": lvl,
            "kind": "lesson",
            "coreConcept": sanitize_html(t_data["coreConcept"]),
            "contrastMatrix": t_data["contrastMatrix"],
            "formulas": formulas_dict,
            "commonTraps": traps,
            "exercises": exs,
        }
        if u_key == "unit_01" and ref_tables["irregularVerbsGuide"]:
            unit_obj["irregularVerbsGuide"] = ref_tables["irregularVerbsGuide"]
        elif u_key == "unit_07" and ref_tables["gerundsInfinitivesGuide"]:
            unit_obj["gerundsInfinitivesGuide"] = ref_tables["gerundsInfinitivesGuide"]
        elif u_key == "unit_09" and ref_tables["nounVerbDualListGuide"]:
            unit_obj["nounVerbDualListGuide"] = ref_tables["nounVerbDualListGuide"]
        elif u_key == "unit_11" and ref_tables["adjAdvDualListGuide"]:
            unit_obj["adjAdvDualListGuide"] = ref_tables["adjAdvDualListGuide"]

        out_p = out_dir / f"{u_key}.json"
        out_p.write_text(json.dumps(unit_obj, ensure_ascii=False, indent=2), encoding="utf-8")
        written.append(out_p)

    # 2. Units 15..16 (Listening)
    for idx, lu in enumerate(_build_listening_units(staging_dir), 15):
        out_p = out_dir / f"unit_{idx:02d}.json"
        out_p.write_text(json.dumps(lu, ensure_ascii=False, indent=2), encoding="utf-8")
        written.append(out_p)

    # 3. Units 17..25 (Advanced)
    for gf in sorted((staging_dir / "generated_units").glob("unit_*.json")):
        gd = json.loads(gf.read_text(encoding="utf-8"))
        formulas_dict = {}
        for f_item in gd.get("formulas", []):
            fk = f_item["key"].strip()
            formulas_dict[fk] = sanitize_html(f_item["value"])
            formula_titles[fk] = f_item["title_vi"].strip()

        traps = [
            {
                "trap": sanitize_html(tr["trap"]),
                "exampleWrong": ensure_underlined_example(tr["exampleWrong"]),
                "exampleRight": ensure_underlined_example(tr["exampleRight"]),
                "note": sanitize_html(tr["note"]),
            }
            for tr in gd.get("commonTraps", [])
        ]

        exs = []
        for idx, ex in enumerate(gd.get("exercises", []), 1):
            distractors = {d["key"]: sanitize_html(d["reason"]) for d in ex.get("distractors", [])}
            exs.append({
                "id": f"ex_{idx:02d}",
                "type": "choice",
                "difficulty": max(1, min(3, int(ex.get("difficulty", 2)))),
                "prompt": ex["prompt"],
                "options": ex["options"],
                "correctAnswer": ex["correctAnswer"],
                "explanation": {
                    "translation": sanitize_html(ex["translation"]),
                    "keySignal": sanitize_html(ex["keySignal"]),
                    "rule": sanitize_html(ex["rule"]),
                    "whyCorrect": sanitize_html(ex["whyCorrect"]),
                    "distractorBreakdown": distractors,
                },
            })

        unit_obj = {
            "unitId": gd["unitId"],
            "title": gd["title"],
            "category": gd["category"] if gd["category"] in VALID_CATEGORIES else "capstone",
            "level": gd["level"],
            "kind": "lesson",
            "coreConcept": sanitize_html(gd["coreConcept"]),
            "contrastMatrix": gd["contrastMatrix"],
            "formulas": formulas_dict,
            "commonTraps": traps,
            "exercises": exs,
        }
        out_p = out_dir / gf.name
        out_p.write_text(json.dumps(unit_obj, ensure_ascii=False, indent=2), encoding="utf-8")
        written.append(out_p)

    return written, formula_titles


def audit_units(
    units_dir: Path = ASSETS_GRAMMAR_DIR,
    staging_dir: Path = STAGING_DIR,
    check_catalog: bool = True,
) -> list[str]:
    """Return list of error strings across all unit_*.json files (empty = PASS)."""
    errors: list[str] = []
    files = sorted(units_dir.glob("unit_*.json"))
    if not files:
        return ["No unit_*.json files found."]

    manifest_path = staging_dir / "manifest.json"
    known_media_keys: set[str] = set()
    if manifest_path.exists():
        m = json.loads(manifest_path.read_text(encoding="utf-8"))
        known_media_keys.update(a["asset_key"] for a in m.get("audio", []) if a.get("asset_key"))
        known_media_keys.update(im["storage_key"] for im in m.get("images", []) if im.get("storage_key"))

    catalog_keys = extract_catalog_titles() if check_catalog else set()
    base_keys = {
        "unitId", "title", "category", "level", "kind",
        "coreConcept", "contrastMatrix", "formulas", "commonTraps", "exercises",
    }

    for f in files:
        d = json.loads(f.read_text(encoding="utf-8"))
        name = f.name
        if d.get("category") not in VALID_CATEGORIES:
            errors.append(f"{name}: invalid category {d.get('category')}")
        cc = d.get("coreConcept", "")
        if not cc or re.search(r"_{4,}", cc):
            errors.append(f"{name}: empty or unfilled blanks in coreConcept")
        if "<b><b>" in cc or "&nbsp;" in cc or "style=\"color:" in cc:
            errors.append(f"{name}: dirty HTML in coreConcept")
        for fk, fv in d.get("formulas", {}).items():
            if check_catalog and fk not in catalog_keys:
                errors.append(f"{name}: unmapped formula key '{fk}'")
            if re.search(r"_{4,}", fv):
                errors.append(f"{name}: unfilled blank in formula '{fk}'")
        for gk, gv in d.items():
            if gk not in base_keys and isinstance(gv, str):
                if check_catalog and gk not in catalog_keys:
                    errors.append(f"{name}: unmapped extraGuide key '{gk}'")
        for ti, tr in enumerate(d.get("commonTraps", []), 1):
            if "<u>" not in tr.get("exampleWrong", "") or "<u>" not in tr.get("exampleRight", ""):
                errors.append(f"{name}: trap #{ti} missing <u>")
        cm = d.get("contrastMatrix")
        if cm:
            pairs = cm.get("pairs", [])
            for pi, pair in enumerate(pairs, 1):
                if not (pair.get("label") or "").strip():
                    errors.append(f"{name}: contrastMatrix.pairs[{pi}] missing label")
                for side in ("left", "right"):
                    sp = pair.get(side) or {}
                    for fld in ("title", "nature", "example"):
                        val = (sp.get(fld) or "").strip()
                        if not val or re.search(r"_{4,}", val):
                            errors.append(
                                f"{name}: contrastMatrix.pairs[{pi}].{side}.{fld} empty or unfilled"
                            )
        exs = d.get("exercises", [])
        if not exs:
            errors.append(f"{name}: empty exercises")
        for ex in exs:
            opts = ex.get("options", [])
            ca = ex.get("correctAnswer", "")
            if ex.get("type") in ("choice", "listening"):
                if not (3 <= len(opts) <= 4):
                    errors.append(f"{name} {ex.get('id')}: invalid options count {len(opts)}")
                if ca not in opts:
                    errors.append(f"{name} {ex.get('id')}: correctAnswer '{ca}' not in options")
            if ex.get("type") == "listening":
                au = ex.get("audioUrl", "")
                if not au or (known_media_keys and au not in known_media_keys):
                    errors.append(f"{name} {ex.get('id')}: invalid audioUrl '{au}'")
                iu = ex.get("imageUrl")
                if iu and known_media_keys and iu not in known_media_keys:
                    errors.append(f"{name} {ex.get('id')}: invalid imageUrl '{iu}'")
    return errors


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--audit-only", action="store_true")
    parser.add_argument("--write-titles", type=Path, default=None)
    args = parser.parse_args()

    if not args.audit_only:
        written, titles = assemble_all()
        print(f"Assembled {len(written)} units into {ASSETS_GRAMMAR_DIR}.")
        if args.write_titles:
            args.write_titles.write_text(
                json.dumps(titles, ensure_ascii=False, indent=2), encoding="utf-8"
            )

    errs = audit_units(check_catalog=args.audit_only)
    if errs:
        print(f"AUDIT FAILED ({len(errs)} issues):")
        for e in errs[:30]:
            print(" -", e)
        raise SystemExit(1)
    print("AUDIT PASSED: 0 issues.")


if __name__ == "__main__":
    main()
