"""Unit tests for `tool/extract_ets_timestamps.py`."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from tool.extract_ets_timestamps import (
    apply_timestamps_to_exam,
    extract_question_ranges,
    parse_spoken_int,
)


class ExtractEtsTimestampsTests(unittest.TestCase):
    def test_parse_spoken_int_supports_digits_and_words(self) -> None:
        self.assertEqual(parse_spoken_int("1"), 1)
        self.assertEqual(parse_spoken_int("thirty-two"), 32)
        self.assertEqual(parse_spoken_int("ninety eight"), 98)
        self.assertIsNone(parse_spoken_int("unknown"))

    def test_extract_question_ranges_interpolates_missing_anchors(self) -> None:
        segments = [
            {"start": 10.0, "end": 12.0, "text": "Number 1. Look at the picture."},
            # Intentionally skip Number 2 to test interpolation
            {"start": 50.0, "end": 52.0, "text": "Number three. Look at the picture."},
            {"start": 600.0, "end": 605.0, "text": "Questions 32 through 34 refer to the following conversation."},
            {"start": 660.0, "end": 665.0, "text": "Questions thirty-five through thirty-seven refer to the following conversation."},
        ]
        ranges, metrics = extract_question_ranges(segments, total_duration_sec=2400.0)
        self.assertEqual(len(ranges), 100)
        self.assertEqual(metrics["matched_anchors"], 4)
        # Q2 should be interpolated strictly between Q1 and Q3
        self.assertLess(ranges[1][0], ranges[2][0])
        self.assertLess(ranges[2][0], ranges[3][0])
        # Group Q32..Q34 share identical start/end
        self.assertEqual(ranges[32], ranges[33])
        self.assertEqual(ranges[33], ranges[34])
        self.assertLess(ranges[32][0], ranges[35][0])

    def test_dp_handles_hyphen_groups_and_ignores_out_of_order_dialogue_number(self) -> None:
        segments = [
            {"start": 100.0, "end": 102.0, "text": "Number 10. Where is the meeting?"},
            {"start": 105.0, "end": 108.0, "text": "In room number 25."},
            {"start": 120.0, "end": 122.0, "text": "Number 11. Who called earlier?"},
            {"start": 1200.0, "end": 1205.0, "text": "Questions 44-46 refer to the following conversation."},
        ]
        ranges, metrics = extract_question_ranges(segments, total_duration_sec=2400.0)
        self.assertEqual(metrics["matched_anchors"], 3)
        self.assertEqual(ranges[44][0], 1199)
        self.assertLess(ranges[10][0], ranges[11][0])

    def test_apply_timestamps_to_exam_is_idempotent(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "ets2024_test01.json"
            p.write_text(
                json.dumps(
                    {
                        "questions": [
                            {"question_number": 1, "audio_url": "toeic/ets2024/audio/test_01.mp3#t=0,5"},
                            {"question_number": 101, "audio_url": None},
                        ]
                    }
                ),
                encoding="utf-8",
            )
            ranges = {i: (i * 10, i * 10 + 9) for i in range(1, 101)}
            cnt = apply_timestamps_to_exam(p, ranges)
            self.assertEqual(cnt, 1)
            out = json.loads(p.read_text(encoding="utf-8"))
            self.assertEqual(out["questions"][0]["audio_url"], "toeic/ets2024/audio/test_01.mp3#t=10,19")
            self.assertIsNone(out["questions"][1]["audio_url"])


if __name__ == "__main__":
    unittest.main()
