import json
import unittest
from pathlib import Path

from tool.audit_grammar_pedagogy import find_acronyms
from tool.condense_grammar_theory import (
    BASE_KEYS,
    CORE_CONCEPT_MAPS,
    FORMULA_OVERRIDES,
    MAX_CORE_CONCEPT_CHARS,
    MAX_EXTRA_GUIDE_CHARS,
    MAX_FORMULA_CHARS,
    MICRO_LESSON_TITLE_OVERRIDES,
    _strip_html,
    condense_formula,
    condense_unit,
)


class CondenseGrammarTheoryTests(unittest.TestCase):
    def test_unit_17_25_formula_overrides_use_code_tags_and_fit_limit(self) -> None:
        total = sum(len(v) for v in FORMULA_OVERRIDES.values())
        self.assertEqual(total, 36)
        for uid, fms in FORMULA_OVERRIDES.items():
            for key, val in fms.items():
                self.assertIn("<code>", val, f"{uid}.{key} missing <code>")
                plain = _strip_html(val)
                self.assertLessEqual(
                    len(plain),
                    MAX_FORMULA_CHARS,
                    f"{uid}.{key} too long: {len(plain)}",
                )
                self.assertEqual(
                    find_acronyms(val),
                    [],
                    f"{uid}.{key} has acronyms: {find_acronyms(val)}",
                )

    def test_micro_lesson_title_overrides_are_specific_and_unique(self) -> None:
        self.assertEqual(len(MICRO_LESSON_TITLE_OVERRIDES), 26)
        banned = (
            "– Cơ bản",
            "– Nhận diện dấu hiệu",
            "– Bẫy thường gặp",
            "– Ứng dụng câu dài",
            "– Tổng hợp nhanh",
        )
        for mid, title in MICRO_LESSON_TITLE_OVERRIDES.items():
            for suf in banned:
                self.assertFalse(title.endswith(suf), f"{mid} keeps generic suffix {suf}")
            self.assertEqual(find_acronyms(title), [], f"{mid} has acronyms: {title}")

    def test_all_25_core_maps_respect_cap_html_and_no_acronyms(self) -> None:
        self.assertEqual(len(CORE_CONCEPT_MAPS), 25)
        for uid, text in CORE_CONCEPT_MAPS.items():
            plain = _strip_html(text)
            self.assertLessEqual(
                len(plain),
                MAX_CORE_CONCEPT_CHARS,
                f"{uid} coreConcept too long: {len(plain)}",
            )
            self.assertTrue("<b>" in text and "<br/>" in text, f"{uid} missing HTML tags")
            self.assertEqual(find_acronyms(text), [], f"{uid} has acronyms: {find_acronyms(text)}")

    def test_condense_formula_keeps_core_syntax_under_limit(self) -> None:
        raw = "S + will + V0 (dùng cho dự đoán tương lai) | VD: She will finish the report tomorrow morning before the client meeting arrives."
        short = condense_formula(raw, MAX_FORMULA_CHARS)
        self.assertLessEqual(len(_strip_html(short)), MAX_FORMULA_CHARS)
        self.assertIn("S + will + V0", short)
        # Idempotent
        self.assertEqual(condense_formula(short, MAX_FORMULA_CHARS), short)

    def test_condense_unit_is_idempotent_and_preserves_exercises(self) -> None:
        sample = json.loads(Path("assets/data/grammar/unit_01.json").read_text(encoding="utf-8"))
        once = condense_unit(sample)
        twice = condense_unit(once)
        self.assertEqual(once, twice)
        self.assertEqual(len(once["exercises"]), len(sample["exercises"]))
        self.assertEqual(len(once["microLessons"]), len(sample["microLessons"]))
        self.assertLessEqual(len(_strip_html(once["coreConcept"])), MAX_CORE_CONCEPT_CHARS)
        for k, v in once["formulas"].items():
            self.assertLessEqual(len(_strip_html(v)), MAX_FORMULA_CHARS, f"formula {k} too long")
        for k, v in once.items():
            if k not in BASE_KEYS and isinstance(v, str):
                self.assertLessEqual(len(_strip_html(v)), MAX_EXTRA_GUIDE_CHARS, f"guide {k} too long")


if __name__ == "__main__":
    unittest.main()
