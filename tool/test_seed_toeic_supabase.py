"""Unit tests for tool/seed_toeic_supabase.py."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from seed_toeic_supabase import (
    build_local_media_index,
    collect_referenced_media_keys,
    normalize_exam_dto_for_db,
)


class TestSeedToeicSupabase(unittest.TestCase):
    """Tests for media key extraction, index lookup, and unique section ID normalization."""

    def test_collect_and_normalize(self) -> None:
        dto = {
            "paper": {"id": "ets2024_test01", "title": "Test 1"},
            "sections": [
                {"id": "sec_toeic_lc", "exam_id": "ets2024_test01", "title": "LC", "section_type": "listening"},
                {"id": "sec_toeic_rc", "exam_id": "ets2024_test01", "title": "RC", "section_type": "reading"},
            ],
            "questions": [
                {
                    "id": "q1",
                    "question_number": 1,
                    "question_text": "Q1",
                    "audio_url": "toeic/ets2024/audio/test_01.mp3",
                    "image_url": "toeic/ets2024/images/p1.webp",
                    "options": [],
                    "correct_answer": "A",
                },
                {
                    "id": "q151",
                    "question_number": 151,
                    "question_text": "Q151",
                    "context_passage": "See ![Image](toeic/ets2024/images/chart.webp)",
                    "options": [],
                    "correct_answer": "B",
                },
            ],
        }
        keys = collect_referenced_media_keys([dto])
        self.assertEqual(
            keys,
            {
                "toeic/ets2024/audio/test_01.mp3",
                "toeic/ets2024/images/p1.webp",
                "toeic/ets2024/images/chart.webp",
            },
        )
        _, secs, qs = normalize_exam_dto_for_db(dto)
        self.assertEqual([s["id"] for s in secs], ["ets2024_test01_lc", "ets2024_test01_rc"])
        self.assertEqual([q["section_id"] for q in qs], ["ets2024_test01_lc", "ets2024_test01_rc"])

    def test_build_local_media_index(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            stg = Path(tmp)
            (stg / "manifest.json").write_text(
                json.dumps({
                    "images": [
                        {"source_rel_path": "a.png", "year": "2024", "output_path": str(stg / "a.webp")}
                    ]
                }),
                encoding="utf-8",
            )
            (stg / "audio_manifest.json").write_text(
                json.dumps([
                    {"year": "2024", "test_num": 1, "output_path": str(stg / "t1.mp3")}
                ]),
                encoding="utf-8",
            )
            idx = build_local_media_index(stg)
            self.assertIn("toeic/ets2024/images/a.webp", idx)
            self.assertIn("toeic/ets2024/audio/test_01.mp3", idx)


if __name__ == "__main__":
    unittest.main()
