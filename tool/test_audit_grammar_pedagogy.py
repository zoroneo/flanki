import unittest

from tool.audit_grammar_pedagogy import audit_unit, find_acronyms, is_raw_english_title


class AuditGrammarPedagogyTests(unittest.TestCase):
    def _complete_explanation(self) -> dict:
        return {
            "translation": "Dịch câu",
            "keySignal": "Dấu hiệu",
            "rule": "Quy tắc",
            "whyCorrect": "Lý do đúng",
            "distractorBreakdown": {"A": "Sai", "B": "Đúng"},
        }

    def test_find_acronyms_detects_vietnamese_and_english_tokens(self) -> None:
        hits = find_acronyms("So sánh QKĐ vs HTHT và quy tắc SVA (không bắt QKHTTD2)")
        self.assertEqual(hits, ["QKĐ", "HTHT", "SVA"])

    def test_is_raw_english_title_flags_keys_and_ascii(self) -> None:
        self.assertTrue(is_raw_english_title("Part1action vs state"))
        self.assertTrue(is_raw_english_title("Present simple form"))
        self.assertTrue(is_raw_english_title("passive_simple"))
        self.assertFalse(is_raw_english_title("Hiện tại đơn"))
        self.assertFalse(is_raw_english_title("Quá khứ đơn và mốc thời gian"))

    def test_strict_audit_catches_dup_titles_raw_titles_dup_warmups_and_bare_letters(self) -> None:
        exercises = [
            {
                "id": "w1",
                "options": ["C", "A"],
                "prompt": "Khởi động nhanh:<br/>She worked yesterday.",
                "explanation": self._complete_explanation(),
            },
            {
                "id": "q1",
                "options": ["A", "B", "C", "D"],
                "prompt": "She worked yesterday.",
                "explanation": self._complete_explanation(),
            },
            {
                "id": "q2",
                "options": ["A", "B", "C", "D"],
                "prompt": "He arrived early.",
                "explanation": self._complete_explanation(),
            },
        ]
        unit = {
            "unitId": "u-bad",
            "title": "Bad Unit",
            "coreConcept": "Dùng quá khứ đơn.",
            "formulas": {"f1": "S + V2", "f2": "S + V1"},
            "commonTraps": [{"title": "t1"}, {"title": "t2"}],
            "microLessons": [
                {
                    "id": "ml1",
                    "title": "Part1action vs state",
                    "summary": "Tóm tắt ngắn gọn cho chặng một.",
                    "example": "She went home.",
                    "exampleBreakdown": "She + went.",
                    "tip": "Mẹo nhớ.",
                    "exerciseIds": ["w1", "q1", "q2"],
                },
                {
                    "id": "ml2",
                    "title": "Part1action vs state",
                    "summary": "Tóm tắt ngắn gọn cho chặng hai.",
                    "example": "He went home.",
                    "exampleBreakdown": "He + went.",
                    "tip": "Mẹo nhớ.",
                    "exerciseIds": ["w1", "q1", "q2"],
                },
            ],
            "exercises": exercises,
        }
        res = audit_unit(unit)
        self.assertEqual(res["duplicate_title_count"], 1)
        self.assertEqual(res["raw_title_count"], 2)
        self.assertGreaterEqual(res["duplicate_warmup_count"], 1)
        self.assertGreaterEqual(res["bare_letter_warmup_count"], 1)
        self.assertLess(res["total"], 80.0)

    def test_clean_3_step_unit_scores_high(self) -> None:
        exercises = []
        lessons = []
        titles = ["Hiện tại đơn", "Quá khứ đơn", "Hiện tại hoàn thành"]
        for i, title in enumerate(titles, start=1):
            wid = f"w{i}"
            qids = [f"q{i}_1", f"q{i}_2", f"q{i}_3"]
            exercises.append(
                {
                    "id": wid,
                    "options": ["went", "goes"],
                    "prompt": f"Ví dụ ngắn khác hẳn câu thi {i}: She ___ home.",
                    "explanation": self._complete_explanation(),
                }
            )
            for j, qid in enumerate(qids, start=1):
                exercises.append(
                    {
                        "id": qid,
                        "options": ["A", "B", "C", "D"],
                        "prompt": f"TOEIC question {i}-{j} about office report.",
                        "explanation": self._complete_explanation(),
                    }
                )
            lessons.append(
                {
                    "id": f"ml-{i}",
                    "title": title,
                    "summary": f"Tóm tắt ngắn gọn dễ hiểu cho chủ điểm {title}.",
                    "example": "She worked yesterday.",
                    "exampleBreakdown": "She (cô ấy) + worked (đã làm) + yesterday (hôm qua).",
                    "tip": "Nhìn mốc thời gian trước khi chọn.",
                    "exerciseIds": [wid] + qids,
                }
            )
        unit = {
            "unitId": "u-good",
            "title": "Good Unit",
            "coreConcept": "Dùng Quá khứ đơn và Hiện tại hoàn thành.",
            "formulas": {"f1": "S + V2", "f2": "S + have + V3"},
            "commonTraps": [{"title": "t1"}, {"title": "t2"}],
            "microLessons": lessons,
            "exercises": exercises,
        }
        res = audit_unit(unit)
        self.assertEqual(res["total"], 98.0)  # 9 TOEIC items (<10) -> 18/20 transfer
        self.assertEqual(res["duplicate_title_count"], 0)
        self.assertEqual(res["raw_title_count"], 0)
        self.assertEqual(res["duplicate_warmup_count"], 0)
        self.assertEqual(res["bare_letter_warmup_count"], 0)

    def test_length_gates_flag_bloated_core_formulas_and_guides(self) -> None:
        unit = {
            "unitId": "u-bloat",
            "title": "Bloated Unit",
            "coreConcept": "A" * 400,
            "formulas": {"f1": "B" * 160, "f2": "S + V1"},
            "commonTraps": [{"title": "t1"}, {"title": "t2"}],
            "extraGuideSample": "C" * 700,
            "microLessons": [],
            "exercises": [],
        }
        res = audit_unit(unit)
        self.assertGreater(res["core_concept_len"], 380)
        self.assertEqual(res["long_formulas"], 1)
        self.assertEqual(res["long_extra_guides"], 1)
        self.assertTrue(any("coreConcept length=" in f for f in res["findings"]))
        self.assertTrue(any("formulas exceeding" in f for f in res["findings"]))
        self.assertTrue(any("extraGuides exceeding" in f for f in res["findings"]))

    def test_warmup_quality_gates_flag_entities_templates_and_leaks(self) -> None:
        unit = {
            "unitId": "u-warmup-bad",
            "title": "Warmup Bad",
            "coreConcept": "Giải thích ngắn.",
            "formulas": {"f1": "S + V1", "f2": "S + V2"},
            "commonTraps": [{"title": "t1"}, {"title": "t2"}],
            "microLessons": [
                {
                    "id": "ml1",
                    "title": "Mạo từ & Lượng từ",
                    "summary": "Tóm tắt ngắn gọn cho chặng một.",
                    "example": "She bought an apple.",
                    "exampleBreakdown": "She + bought + an apple.",
                    "tip": "Mẹo nhớ.",
                    "exerciseIds": ["w1", "q1", "q2"],
                },
                {
                    "id": "ml2",
                    "title": "Danh từ số nhiều",
                    "summary": "Tóm tắt ngắn gọn cho chặng hai.",
                    "example": "Two books are here.",
                    "exampleBreakdown": "Two + books.",
                    "tip": "Mẹo nhớ.",
                    "exerciseIds": ["w2", "q3", "q4"],
                },
                {
                    "id": "ml3",
                    "title": "Động từ nguyên mẫu",
                    "summary": "Tóm tắt ngắn gọn cho chặng ba.",
                    "example": "He wants to leave.",
                    "exampleBreakdown": "wants + to leave.",
                    "tip": "Mẹo nhớ.",
                    "exerciseIds": ["w3", "q5", "q6"],
                },
            ],
            "exercises": [
                {
                    "id": "w1",
                    "options": ["submitted", "submit"],
                    "prompt": "Nhận diện nhanh chủ điểm <b>A</b>: I&#x27;ll use submitted tomorrow.",
                    "correctAnswer": "submitted",
                    "explanation": self._complete_explanation(),
                },
                {
                    "id": "w2",
                    "options": ["books", "book"],
                    "prompt": "Khởi động: Two ______ are here.",
                    "correctAnswer": "books",
                    "explanation": self._complete_explanation(),
                },
                {
                    "id": "w3",
                    "options": ["leave", "leaving"],
                    "prompt": "Khởi động: He wants to ______ early.",
                    "correctAnswer": "leave",
                    "explanation": self._complete_explanation(),
                },
                *[
                    {
                        "id": f"q{i}",
                        "options": ["A", "B", "C", "D"],
                        "prompt": f"TOEIC sentence {i}.",
                        "correctAnswer": "A",
                        "explanation": self._complete_explanation(),
                    }
                    for i in range(1, 7)
                ],
            ],
        }
        res = audit_unit(unit)
        self.assertEqual(res["html_entity_prompt_count"], 1)
        self.assertEqual(res["conceptual_template_warmup_count"], 1)
        self.assertEqual(res["warmup_answer_leak_count"], 1)


if __name__ == "__main__":
    unittest.main()
