"""Unit tests for tool/repair_toeic_data.py."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from recover_passages_local import _sort_ocr_lines, extract_passage_blocks
from repair_toeic_data import audit_extracted_dataset, repair_dataset


class TestRepairToeicData(unittest.TestCase):
    """Tests for zero-token image/audio mapping, passage propagation, and audit."""

    def test_repair_and_audit_end_to_end(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            staging = root / "staging"
            extracted = staging / "extracted"
            img_dir = staging / "media" / "images" / "ets2024"
            aud_dir = staging / "media" / "audio" / "ets2024"
            md_dir = root / "md" / "ETS 2024" / "EBOOK 2024" / "EBOOK (LISTENING)"
            for d in (extracted, img_dir, aud_dir, md_dir):
                d.mkdir(parents=True, exist_ok=True)

            # Create fake WebP & MP3 files
            kept_imgs = []
            manifest_images = []
            for idx in range(7):
                name = f"img_{idx}.png"
                webp = img_dir / f"img_{idx}.webp"
                webp.write_bytes(b"webp")
                kept_imgs.append(name)
                manifest_images.append({
                    "source_rel_path": f"ETS 2024/EBOOK (LISTENING)/images/{name}",
                    "year": "2024",
                    "output_path": str(webp),
                })

            mp3 = aud_dir / "test_01.mp3"
            mp3.write_bytes(b"mp3")
            (staging / "manifest.json").write_text(
                json.dumps({"images": manifest_images}), encoding="utf-8"
            )

            # Listening MD with 1 Directions photo + 6 Part 1 photos
            md_lines = ["## PART 1", "Directions: Example", f"![Image](images/{kept_imgs[0]})"]
            for i in range(1, 7):
                md_lines.append(f"{i}.\n![Image](images/{kept_imgs[i]})")
            md_lines.append("## PART 2\n7. Mark your answer.")
            (md_dir / "LISTENING TEST 1.md").write_text("\n".join(md_lines), encoding="utf-8")

            # Build minimal 200-question JSON with 1 broken ref, 1 watermark ref, 1 sibling gap
            questions = []
            for n in range(1, 201):
                q = {
                    "id": f"q{n}",
                    "exam_id": "ets2024_test01",
                    "section_id": "sec_lc" if n <= 100 else "sec_rc",
                    "question_number": n,
                    "question_text": f"Question {n}",
                    "context_passage": None,
                    "audio_url": None,
                    "options": [{"id": c, "text": f"Opt {c}"} for c in (["A", "B", "C"] if 7 <= n <= 31 else ["A", "B", "C", "D"])],
                    "correct_answer": "A",
                    "explanation": "Detailed bilingual explanation for testing.",
                    "points": 5,
                }
                if n == 151:
                    q["context_passage"] = (
                        f"Questions 151-152 refer to notice.\n"
                        f"![Image](images/{kept_imgs[0]})\n"
                        "![Image](images/watermark_filtered.png)"
                    )
                elif n in range(131, 201) and n != 152:
                    q["context_passage"] = f"Passage for question {n}"
                questions.append(q)

            (extracted / "ets2024_test01.json").write_text(
                json.dumps({"paper": {"id": "ets2024_test01"}, "sections": [], "questions": questions}),
                encoding="utf-8",
            )

            stats = repair_dataset(staging, root / "md")
            self.assertEqual(stats.img_refs_mapped, 1)
            self.assertEqual(stats.img_refs_stripped, 1)
            self.assertEqual(stats.passages_propagated, 1)
            self.assertEqual(stats.part1_images_mapped, 6)
            self.assertEqual(stats.audio_urls_set, 100)

            report = audit_extracted_dataset(staging)
            self.assertEqual(report.broken_img_refs, 0)
            self.assertEqual(report.part67_no_passage, 0)
            self.assertEqual(report.part1_missing_image, 0)
            self.assertEqual(report.listening_missing_audio, 0)

    def test_extract_passage_blocks_and_sort_columns(self) -> None:
        raw = [
            ([[10, 10], [200, 10], [200, 30], [10, 30]], "Questions 176-180 refer to the following notice.", 0.99),
            ([[10, 50], [200, 50], [200, 70], [10, 70]], "Left column paragraph line one.", 0.99),
            ([[350, 50], [550, 50], [550, 70], [350, 70]], "Right column line.", 0.99),
            ([[10, 100], [200, 100], [200, 120], [10, 120]], "176. What is the notice about?", 0.99),
        ]
        lines = _sort_ocr_lines(raw, page_width=600.0)
        self.assertLess(lines.index("Left column paragraph line one."), lines.index("Right column line."))
        blocks = extract_passage_blocks("\n".join(lines) + "\n" + ("More passage detail. " * 4))
        # Ensure header up to 176. is captured
        text = "Questions 176-180 refer to the following notice.\n" + ("Notice body sentence. " * 6) + "\n176. What is it?"
        blocks = extract_passage_blocks(text)
        self.assertIn((176, 180), blocks)
        self.assertNotIn("176. What is it?", blocks[(176, 180)])


if __name__ == "__main__":
    unittest.main()
