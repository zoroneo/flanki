"""Unit tests for `tool/extract_ets_vocab.py`."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from tool.extract_ets_vocab import extract_vocab_candidates, simple_lemma


class ExtractEtsVocabTests(unittest.TestCase):
    def test_simple_lemma_folds_regular_inflections(self) -> None:
        vocab = {"invoice", "submit", "apply", "schedule"}
        self.assertEqual(simple_lemma("invoices", vocab), "invoice")
        self.assertEqual(simple_lemma("submitted", vocab), "submit")
        self.assertEqual(simple_lemma("applying", vocab), "apply")
        self.assertEqual(simple_lemma("scheduling", vocab), "schedule")

    def test_extract_vocab_candidates_fills_part5_blank_and_filters_proper_nouns(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            for i in range(2):
                exam = {
                    "paper": {"id": f"ets2024_test0{i+1}"},
                    "questions": [
                        {
                            "question_number": 101,
                            "question_text": (
                                "Please submit the ------- to the accounting department before Friday."
                            ),
                            "context_passage": "",
                            "options": [
                                {"id": "A", "text": "invoice"},
                                {"id": "B", "text": "invoicing"},
                            ],
                            "correct_answer": "A",
                        },
                        {
                            "question_number": 147,
                            "question_text": "What is the purpose of the memo?",
                            "context_passage": (
                                "All employees must attend the mandatory safety orientation "
                                "with Jonathan next week."
                            ),
                            "options": [],
                            "correct_answer": "A",
                        },
                    ],
                }
                (tmp_path / f"test_{i+1}.json").write_text(
                    json.dumps(exam), encoding="utf-8"
                )

            result = extract_vocab_candidates(tmp_path, target_total=50)
            words = {c["word"]: c for c in result["candidates"]}
            self.assertIn("invoice", words)
            self.assertIn("mandatory", words)
            self.assertNotIn("jonathan", words)
            self.assertIn("invoice", words["invoice"]["example_en"].lower())
            self.assertNotIn("-------", words["invoice"]["example_en"])


if __name__ == "__main__":
    unittest.main()
