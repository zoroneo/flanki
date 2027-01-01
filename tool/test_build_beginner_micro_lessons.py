import unittest

from tool.audit_grammar_pedagogy import audit_unit
from tool.build_beginner_micro_lessons import expand_acronyms, transform_unit


class BuildBeginnerMicroLessonsTests(unittest.TestCase):
    def _sample_unit(self) -> dict:
        exercises = [
            {
                "id": f"ex_{i}",
                "type": "choice",
                "difficulty": "recognition",
                "prompt": f"The manager ___ the sales report yesterday morning ({i}).",
                "options": ["finished", "finishes", "will finish", "finishing"],
                "correctAnswer": "finished",
                "explanation": {
                    "translation": "Quản lý đã hoàn thành báo cáo bán hàng sáng qua.",
                    "keySignal": "yesterday morning (sáng qua)",
                    "rule": "Dùng QKĐ cho hành động đã kết thúc rõ mốc thời gian.",
                    "whyCorrect": "yesterday → động từ quá khứ finished.",
                    "distractorBreakdown": {
                        "finishes": "Sai thì hiện tại.",
                        "will finish": "Sai thì tương lai.",
                        "finishing": "Thiếu trợ động từ.",
                    },
                },
            }
            for i in range(1, 16)
        ]
        return {
            "unitId": "unit-test-sample",
            "title": "Unit 99: Thử nghiệm (Sample)",
            "category": "tenses",
            "level": 1,
            "kind": "lesson",
            "coreConcept": (
                "<b>1. Nhóm thì Hiện tại</b><br/>Dùng cho thói quen và sự thật hiển nhiên.<br/>"
                "<b>2. Nhóm thì Quá khứ</b><br/>Phân biệt QKĐ và HTHT.<br/>"
                "<b>3. Nhóm thì Tương lai</b><br/>Dùng cho hành động sắp xảy ra."
            ),
            "contrastMatrix": {
                "left": {"title": "Quá khứ đơn", "nature": "Mốc rõ", "example": "She watched TV yesterday.", "meaning": "Cô ấy đã xem TV hôm qua."},
                "right": {"title": "Hiện tại hoàn thành", "nature": "Kéo dài", "example": "We have expanded our market.", "meaning": "Chúng tôi đã mở rộng thị trường."},
            },
            "formulas": {"qk_don": "S + V2/ed", "ht_ht": "S + have/has + V3"},
            "commonTraps": [
                {"title": "Bẫy QKĐ", "description": "Không dùng HTHT với yesterday."},
                {"title": "Bẫy SVA", "description": "Chú ý chủ ngữ số ít."},
            ],
            "exercises": exercises,
        }

    def test_expand_acronyms_longest_first(self) -> None:
        self.assertEqual(
            expand_acronyms("QKĐ vs HTHT vs QKHTTD vs SVA"),
            "Quá khứ đơn vs Hiện tại hoàn thành vs Quá khứ hoàn thành tiếp diễn vs Hòa hợp chủ ngữ – động từ",
        )

    def test_transform_unit_creates_clean_3_to_6_steps_and_is_idempotent(self) -> None:
        raw = self._sample_unit()
        once = transform_unit(raw)
        twice = transform_unit(once)
        self.assertEqual(once, twice)

        # Preserves all 15 original exercises
        orig_ids = {e["id"] for e in raw["exercises"]}
        after_ids = {e["id"] for e in once["exercises"]}
        self.assertTrue(orig_ids.issubset(after_ids))
        self.assertTrue(3 <= len(once["microLessons"]) <= 6)

        report = audit_unit(once)
        self.assertEqual(report["acronym_hit_count"], 0)
        self.assertEqual(report["duplicate_title_count"], 0)
        self.assertEqual(report["raw_title_count"], 0)
        self.assertEqual(report["duplicate_warmup_count"], 0)
        self.assertEqual(report["bare_letter_warmup_count"], 0)
        self.assertGreaterEqual(report["total"], 98.0)


if __name__ == "__main__":
    unittest.main()
