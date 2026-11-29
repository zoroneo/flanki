"""Unit tests for tool/prepare_toeic_inputs.py."""

from __future__ import annotations

import csv
import json
import random
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import pypdfium2 as pdfium
from PIL import Image

from prepare_toeic_inputs import (
    PrepConfig,
    SourceItem,
    chunk_pdf_file,
    classify_pdf_type,
    compress_audio,
    matches_scope,
    process_images,
    run_preparation,
)


def _make_png(path: Path, width: int, height: int, noisy: bool = False) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img = Image.new("RGB", (width, height), color=(240, 240, 240))
    if noisy:
        rng = random.Random(42)
        pixels = [(rng.randint(0, 255), rng.randint(0, 255), rng.randint(0, 255)) for _ in range(width * height)]
        img.putdata(pixels)
    img.save(path, format="PNG")


def _make_blank_pdf(path: Path, num_pages: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    doc = pdfium.PdfDocument.new()
    try:
        for _ in range(num_pages):
            doc.new_page(300, 400)
        doc.save(str(path))
    finally:
        doc.close()


class TestPrepareToeicInputs(unittest.TestCase):
    """Tests for PDF chunking, image filtering, audio compression, and manifest generation."""

    def test_classify_and_scope(self) -> None:
        item_listen = SourceItem(
            path=Path("x"),
            rel_path=r"2.KHÓA GIẢI ĐỀ\ETS 2024\EBOOK 2024\EBOOK (LISTENING)\LISTENING TEST 1.pdf",
            kind="pdf",
            source_type=classify_pdf_type(r"ETS 2024\EBOOK (LISTENING)\LISTENING TEST 1.pdf"),
            year="2024",
            test_num=1,
            size_bytes=100,
        )
        item_test2 = SourceItem(
            path=Path("y"),
            rel_path=r"2.KHÓA GIẢI ĐỀ\ETS 2024\EBOOK 2024\EBOOK (LISTENING)\LISTENING TEST 2.pdf",
            kind="pdf",
            source_type="exam_listening",
            year="2024",
            test_num=2,
            size_bytes=100,
        )
        self.assertEqual(item_listen.source_type, "exam_listening")
        self.assertTrue(matches_scope(item_listen, "pilot"))
        self.assertFalse(matches_scope(item_test2, "pilot"))
        self.assertTrue(matches_scope(item_test2, "ets2024"))

    def test_chunk_pdf_split_and_size_guard_fallback(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            pdf_path = root / "src" / "ETS 2024" / "READING TEST 1.pdf"
            _make_blank_pdf(pdf_path, 7)

            item = SourceItem(
                path=pdf_path,
                rel_path="ETS 2024/READING TEST 1.pdf",
                kind="pdf",
                source_type="exam_reading",
                year="2024",
                test_num=1,
                size_bytes=pdf_path.stat().st_size,
            )

            # Normal PDF chunks
            cfg_pdf = PrepConfig(output_dir=root / "out_pdf", chunk_pages=5, max_chunk_mb=8.0)
            chunks = chunk_pdf_file(item, cfg_pdf)
            self.assertEqual(len(chunks), 2)
            self.assertEqual((chunks[0].page_start, chunks[0].page_end), (1, 5))
            self.assertEqual((chunks[1].page_start, chunks[1].page_end), (6, 7))
            self.assertEqual(chunks[0].format, "pdf")
            self.assertTrue(Path(chunks[0].output_paths[0]).exists())

            # Forced size-guard fallback to WebP pages
            cfg_webp = PrepConfig(output_dir=root / "out_webp", chunk_pages=5, max_chunk_mb=0.0001)
            webp_chunks = chunk_pdf_file(item, cfg_webp)
            self.assertEqual(webp_chunks[0].format, "webp_pages")
            self.assertEqual(len(webp_chunks[0].output_paths), 5)
            self.assertTrue(all(Path(p).suffix == ".webp" for p in webp_chunks[0].output_paths))

    def test_process_images_filters_junk_and_converts_valid(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            md_dir = root / "md"
            out_dir = root / "out"

            tiny = md_dir / "ETS 2024" / "EBOOK" / "images" / "tiny.png"
            banner = md_dir / "ETS 2024" / "EBOOK" / "images" / "banner.png"
            logo1 = md_dir / "ETS 2024" / "EBOOK" / "images" / "logo1.png"
            logo2 = md_dir / "ETS 2024" / "EBOOK" / "images" / "logo2.png"
            photo = md_dir / "ETS 2024" / "EBOOK" / "images" / "photo.png"

            _make_png(tiny, 30, 30, noisy=False)
            _make_png(banner, 400, 30, noisy=True)
            _make_png(logo1, 80, 60, noisy=True)
            logo2.parent.mkdir(parents=True, exist_ok=True)
            logo2.write_bytes(logo1.read_bytes())  # Exact duplicate < 25KB
            _make_png(photo, 260, 200, noisy=True)

            items = [
                SourceItem(p, str(p.relative_to(md_dir)), "image", "exam_reading", "2024", 1, p.stat().st_size)
                for p in [tiny, banner, logo1, logo2, photo]
            ]
            cfg = PrepConfig(output_dir=out_dir)
            records = process_images(items, cfg)
            by_name = {Path(r.source_rel_path).name: r for r in records}

            self.assertEqual(by_name["tiny.png"].status, "filtered")
            self.assertEqual(by_name["banner.png"].status, "filtered")
            self.assertEqual(by_name["logo1.png"].reason, "duplicate_logo")
            self.assertEqual(by_name["logo2.png"].reason, "duplicate_logo")
            self.assertEqual(by_name["photo.png"].status, "kept")
            self.assertTrue(Path(by_name["photo.png"].output_path or "").exists())

    def test_compress_audio_with_mock_ffmpeg(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            mp3 = root / "Test_01.mp3"
            mp3.write_bytes(b"fake-mp3")
            item = SourceItem(mp3, "ETS 2024/Test_01.mp3", "audio", "exam_audio", "2024", 1, 8)
            cfg = PrepConfig(output_dir=root / "out")

            def _fake_run(cmd: list[str], **_: object) -> mock.Mock:
                Path(cmd[-1]).write_bytes(b"compressed")
                return mock.Mock(returncode=0)

            with mock.patch("prepare_toeic_inputs.subprocess.run", side_effect=_fake_run):
                res = compress_audio([item], cfg, ffmpeg_bin="ffmpeg")
            self.assertEqual(len(res), 1)
            self.assertEqual(res[0].status, "compressed")
            self.assertTrue(Path(res[0].output_path or "").exists())

    def test_end_to_end_manifest_and_csv(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            src = root / "src"
            md = root / "md"
            out = root / "out"

            _make_blank_pdf(src / "ETS 2024" / "EBOOK 2024" / "EBOOK (READING)" / "READING TEST 1.pdf", 3)
            _make_png(md / "ETS 2024" / "EBOOK (READING)" / "TEST 1" / "images" / "junk.png", 20, 20, noisy=False)
            _make_png(md / "ETS 2024" / "EBOOK (READING)" / "TEST 1" / "images" / "good.png", 240, 180, noisy=True)

            cfg = PrepConfig(
                source_dir=src,
                markdown_dir=md,
                output_dir=out,
                scope="pilot",
                skip_audio=True,
            )
            stats = run_preparation(cfg)
            self.assertEqual(stats.pdfs_total, 1)
            self.assertEqual(stats.chunks_created, 1)
            self.assertEqual(stats.images_kept, 1)
            self.assertEqual(stats.images_filtered, 1)

            manifest = json.loads((out / "manifest.json").read_text(encoding="utf-8"))
            self.assertEqual(len(manifest["chunks"]), 1)
            self.assertEqual(len(manifest["images"]), 1)

            with (out / "reports" / "filtered_images.csv").open(encoding="utf-8") as fh:
                rows = list(csv.reader(fh))
            self.assertEqual(len(rows), 2)


if __name__ == "__main__":
    unittest.main()
