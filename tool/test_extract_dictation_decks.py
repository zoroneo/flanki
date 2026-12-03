"""Unit tests for `tool/extract_dictation_decks.py`."""

from __future__ import annotations

import unittest

from tool.extract_dictation_decks import build_hint, match_cloze_line_to_transcript


class ExtractDictationDecksTests(unittest.TestCase):
    def test_build_hint_masks_characters_cleanly(self) -> None:
        self.assertEqual(build_hint("invoice"), "i _ _ _ _ _ _ (7 chữ cái)")

    def test_match_cloze_line_to_transcript_extracts_exact_word(self) -> None:
        cloze = "W-Am Can you come to my jazz ........... at the theater tonight?"
        transcript = "Number 8. Can you come to my jazz concert at the theater tonight? Yes, I would love to."
        res = match_cloze_line_to_transcript(cloze, transcript)
        self.assertIsNotNone(res)
        expected, front_sent, full_sent = res  # type: ignore[misc]
        self.assertEqual(expected, "concert")
        self.assertIn("<u>______</u>", front_sent)
        self.assertIn("<b>concert</b>", full_sent)

    def test_match_rejects_short_context_lines(self) -> None:
        self.assertIsNone(match_cloze_line_to_transcript("To .... it.", "To fix it."))


if __name__ == "__main__":
    unittest.main()
