"""Unit tests for tool/prepare_grammar_course.py."""

from __future__ import annotations

import unittest

from tool.prepare_grammar_course import (
    normalize_question_options,
    parse_part1_questions_from_pages,
)


class PrepareGrammarCourseTests(unittest.TestCase):
    """Tests for question block splitting and option normalization."""

    def test_normalize_question_options_extracts_prompt_and_four_options(self) -> None:
        raw = (
            "Since the computer ____ it has made considerable changes. "
            "A. invented B. was invented C. is invented D. has invented"
        )
        parsed = normalize_question_options(raw)
        self.assertIsNotNone(parsed)
        prompt, options = parsed  # type: ignore[misc]
        self.assertEqual(
            prompt, "Since the computer ____ it has made considerable changes."
        )
        self.assertEqual(
            options, ["invented", "was invented", "is invented", "has invented"]
        )

    def test_normalize_question_options_handles_lowercase_markers(self) -> None:
        raw = (
            "All tenants were notified _____ the outage. "
            "a. since b. unless c. from d. regarding"
        )
        parsed = normalize_question_options(raw)
        self.assertIsNotNone(parsed)
        _, options = parsed  # type: ignore[misc]
        self.assertEqual(options, ["since", "unless", "from", "regarding"])

    def test_parse_part1_questions_from_pages_ignores_headers_and_splits_multiline(
        self,
    ) -> None:
        pages = [
            [
                "ANH NGỮ MS THANH – BÀI TẬP LÀM THÊM",
                "PART 1:",
                "BÀI TẬP",
                "Question 1. The report ____ by Friday.",
                "A. submits B. will be submitted",
                "C. submitted D. submitting",
                "2. Customers _______ online receive a discount.",
                "A. who B. whom C. whose D. which",
                "3. Paid _____ the end of the month.",
                "a so",
                "b. onto",
                "c. at",
                "d. by",
            ]
        ]
        qs = parse_part1_questions_from_pages(pages)
        self.assertEqual(sorted(qs.keys()), [1, 2, 3])
        self.assertEqual(qs[1][0], "The report ____ by Friday.")
        self.assertEqual(qs[1][1][1], "will be submitted")
        self.assertEqual(qs[2][1], ["who", "whom", "whose", "which"])
        self.assertEqual(qs[3][1], ["so", "onto", "at", "by"])


if __name__ == "__main__":
    unittest.main()
