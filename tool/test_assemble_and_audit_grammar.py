"""Unit tests for tool/assemble_and_audit_grammar.py."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from tool.assemble_and_audit_grammar import (
    audit_units,
    ensure_underlined_example,
    sanitize_html,
)


class AssembleAndAuditGrammarTests(unittest.TestCase):
    """Tests for HTML sanitization and unit audit invariants."""

    def test_sanitize_html_removes_nested_bold_nbsp_and_inline_color(self) -> None:
        raw = '<b><b><b>Hello</b></b></b>&nbsp;<span style="color: #22c55e;">world</span>'
        cleaned = sanitize_html(raw)
        self.assertEqual(cleaned, "<b>Hello</b> <b>world</b>")

    def test_ensure_underlined_example_wraps_when_missing(self) -> None:
        self.assertEqual(ensure_underlined_example("plain text"), "<u>plain text</u>")
        self.assertEqual(ensure_underlined_example("has <u>tag</u>"), "has <u>tag</u>")

    def test_audit_units_catches_unfilled_blanks_and_invalid_option(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            u_path = Path(tmp) / "unit_01.json"
            u_path.write_text(
                json.dumps({
                    "unitId": "unit-01",
                    "title": "Test",
                    "category": "tenses",
                    "level": 1,
                    "kind": "lesson",
                    "coreConcept": "S + ______",
                    "formulas": {},
                    "commonTraps": [],
                    "exercises": [
                        {
                            "id": "ex_01",
                            "type": "choice",
                            "options": ["a", "b", "c", "d"],
                            "correctAnswer": "z",
                        }
                    ],
                }),
                encoding="utf-8",
            )
            errs = audit_units(units_dir=Path(tmp), check_catalog=False)
            self.assertTrue(any("unfilled blanks" in e for e in errs))
            self.assertTrue(any("not in options" in e for e in errs))

    def test_audit_units_validates_contrast_matrix_pairs(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            u_path = Path(tmp) / "unit_01.json"
            u_path.write_text(
                json.dumps({
                    "unitId": "unit-01",
                    "title": "Test",
                    "category": "tenses",
                    "level": 1,
                    "kind": "lesson",
                    "coreConcept": "<b>1. Core</b>",
                    "contrastMatrix": {
                        "left": {"title": "A", "subtitle": "", "nature": "N", "example": "E", "meaning": "M"},
                        "right": {"title": "B", "subtitle": "", "nature": "N", "example": "E", "meaning": "M"},
                        "pairs": [
                            {
                                "label": "",
                                "left": {"title": "A", "subtitle": "", "nature": "____", "example": "E", "meaning": "M"},
                                "right": {"title": "B", "subtitle": "", "nature": "N", "example": "E", "meaning": "M"},
                            }
                        ],
                    },
                    "formulas": {},
                    "commonTraps": [],
                    "exercises": [
                        {
                            "id": "ex_01",
                            "type": "choice",
                            "options": ["a", "b", "c"],
                            "correctAnswer": "a",
                        }
                    ],
                }),
                encoding="utf-8",
            )
            errs = audit_units(units_dir=Path(tmp), check_catalog=False)
            self.assertTrue(any("missing label" in e for e in errs))
            self.assertTrue(any("left.nature empty or unfilled" in e for e in errs))


if __name__ == "__main__":
    unittest.main()
