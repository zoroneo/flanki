"""Unit tests for deterministic exam -> grammar classification."""

from __future__ import annotations

import unittest

from tool.backfill_exam_grammar_links import (
    classify_exam_question,
    load_grammar_catalog,
)


class TestBackfillExamGrammarLinks(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.catalog = load_grammar_catalog()

    def test_catalog_has_all_25_units_and_118_lessons(self) -> None:
        self.assertEqual(len(self.catalog.units), 25)
        total_lessons = sum(len(v) for v in self.catalog.lessons_by_unit.values())
        self.assertEqual(total_lessons, 118)

    def test_part_1_maps_to_unit_15(self) -> None:
        uid, lid = classify_exam_question(
            1,
            "Part 1 - Question 1",
            [{"id": "A", "text": "(Audio)"}],
            "Một người đang đứng trước tường (being positioned).",
            self.catalog,
        )
        self.assertEqual(uid, "unit-15-listening-part-1")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_2_maps_to_unit_16(self) -> None:
        uid, lid = classify_exam_question(
            10,
            "Mark your answer.",
            [{"id": "A", "text": "(Audio)"}],
            "Bẫy lặp từ trong câu hỏi Who.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-16-listening-part-2")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_5_tense_question(self) -> None:
        uid, lid = classify_exam_question(
            101,
            "When she held her last meeting, Ms. Toba ------- her sales staff.",
            [
                {"id": "A", "text": "encourage"},
                {"id": "B", "text": "is encouraging"},
                {"id": "C", "text": "encouraged"},
                {"id": "D", "text": "was encouraged"},
            ],
            "Mệnh đề thời gian ở thì quá khứ đơn nên mệnh đề chính cần động từ thì quá khứ đơn.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-01-tenses")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_5_possessive_pronoun(self) -> None:
        uid, lid = classify_exam_question(
            103,
            "Mr. Nakamura will discuss ------- ideas.",
            [
                {"id": "A", "text": "his"},
                {"id": "B", "text": "him"},
                {"id": "C", "text": "himself"},
                {"id": "D", "text": "he"},
            ],
            "Cần một tính từ sở hữu đứng trước danh từ ideas.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-04-personal-reflexive-pronouns")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_5_preposition(self) -> None:
        uid, lid = classify_exam_question(
            102,
            "All staff have been informed ------- the proposed partnership.",
            [
                {"id": "A", "text": "for"},
                {"id": "B", "text": "about"},
                {"id": "C", "text": "to"},
                {"id": "D", "text": "at"},
            ],
            "Động từ inform đi với giới từ about.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-12-prepositions")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_5_adverb_word_form(self) -> None:
        uid, lid = classify_exam_question(
            105,
            "Workers will be able to complete their tasks -------.",
            [
                {"id": "A", "text": "safety"},
                {"id": "B", "text": "safe"},
                {"id": "C", "text": "safeness"},
                {"id": "D", "text": "safely"},
            ],
            "Cần một trạng từ để bổ nghĩa cho cụm động từ complete their tasks.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-11-word-form-adverbs-comparisons")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_5_pure_vocab_returns_none(self) -> None:
        uid, lid = classify_exam_question(
            104,
            "The Forestry Commission was created to ------- the state's natural resources.",
            [
                {"id": "A", "text": "allow"},
                {"id": "B", "text": "manage"},
                {"id": "C", "text": "succeed"},
                {"id": "D", "text": "finish"},
            ],
            "Theo ngữ cảnh, Ủy ban Lâm nghiệp được thành lập để quản lý tài nguyên thiên nhiên.",
            self.catalog,
        )
        self.assertIsNone(uid)
        self.assertIsNone(lid)

    def test_part_6_reduced_relative_clause(self) -> None:
        uid, lid = classify_exam_question(
            131,
            "Pat and Kenny's Barbershop, ------- at 3949 Grand Street, has been named best.",
            [
                {"id": "A", "text": "locate"},
                {"id": "B", "text": "located"},
                {"id": "C", "text": "locates"},
                {"id": "D", "text": "location"},
            ],
            "Đây là dạng rút gọn mệnh đề quan hệ bị động: (which is) located at 3949 Grand Street.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-06-relative-clauses")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))

    def test_part_7_comprehension_returns_none(self) -> None:
        uid, lid = classify_exam_question(
            147,
            "What is indicated about Harbis Stationery Store?",
            [{"id": "A", "text": "It provides materials for students."}],
            "The advertisement includes a section titled All school supplies 10% off.",
            self.catalog,
        )
        self.assertIsNone(uid)
        self.assertIsNone(lid)

    def test_part_7_explicit_grammar_rule_is_tagged(self) -> None:
        uid, lid = classify_exam_question(
            152,
            "Which sentence best fits the blank?",
            [{"id": "A", "text": "..."}],
            "Câu cần chọn dùng câu điều kiện loại 2 để diễn tả giả định trái với hiện tại.",
            self.catalog,
        )
        self.assertEqual(uid, "unit-14-conditionals-and-inversion")
        self.assertTrue(self.catalog.is_valid_link(uid, lid))


if __name__ == "__main__":
    unittest.main()
