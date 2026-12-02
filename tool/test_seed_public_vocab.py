"""Unit tests for `tool/seed_public_vocab.py`."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from tool.seed_public_vocab import assemble_vocab_decks, validate_assembled_payload


class SeedPublicVocabTests(unittest.TestCase):
    def test_assemble_vocab_decks_deduplicates_and_formats_cards(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            batch_dir = Path(tmp)
            items = [
                {
                    "word": "invoice",
                    "band": "500+",
                    "keep": True,
                    "pos": "n.",
                    "ipa": "/ˈɪnvɔɪs/",
                    "vi_meaning": "hóa đơn",
                    "collocations": "submit an invoice",
                    "example_en": "Please submit the <b>invoice</b> by Friday.",
                    "example_vi": "Vui lòng nộp hóa đơn trước thứ Sáu.",
                },
                {
                    "word": "invoice",
                    "band": "500+",
                    "keep": True,
                    "pos": "n.",
                    "ipa": "/ˈɪnvɔɪs/",
                    "vi_meaning": "hóa đơn",
                    "collocations": "submit an invoice",
                    "example_en": "Duplicate should be skipped.",
                    "example_vi": "Bản trùng bị bỏ qua.",
                },
                {
                    "word": "does",
                    "band": "500+",
                    "keep": False,
                    "pos": "v.",
                    "ipa": "/dʌz/",
                    "vi_meaning": "làm",
                    "collocations": "",
                    "example_en": "Does he work here?",
                    "example_vi": "Anh ấy làm ở đây à?",
                },
                {
                    "word": "reimburse",
                    "band": "800+",
                    "keep": True,
                    "pos": "v.",
                    "ipa": "/ˌriːɪmˈbɜːrs/",
                    "vi_meaning": "hoàn trả chi phí",
                    "collocations": "reimburse travel expenses",
                    "example_en": "The firm will <b>reimburse</b> travel costs.",
                    "example_vi": "Công ty sẽ hoàn trả chi phí đi lại.",
                },
            ]
            (batch_dir / "batch_00.json").write_text(
                json.dumps(items, ensure_ascii=False), encoding="utf-8"
            )
            payload = assemble_vocab_decks(batch_dir, max_per_band=10, decks_per_band=1)
            validate_assembled_payload(payload)
            self.assertEqual(len(payload["decks"]), 2)
            self.assertEqual(len(payload["cards"]), 2)
            self.assertEqual(payload["decks"][0]["title"], "ETS TOEIC Vocab::Core 500+ - Phần 1")
            self.assertIn("<b>invoice</b>", payload["cards"][0]["front"])
            self.assertIn("<b>hóa đơn</b>", payload["cards"][0]["back"])
            self.assertEqual(payload["cards"][0]["tags"], "ets-toeic,band-500,n")


if __name__ == "__main__":
    unittest.main()
