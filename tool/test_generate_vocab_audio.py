"""Unit tests for `tool/generate_vocab_audio.py`."""

from __future__ import annotations

import unittest

from tool.generate_vocab_audio import (
    attach_sound_tag,
    extract_word_from_front,
    slugify_word,
)


class GenerateVocabAudioTests(unittest.TestCase):
    def test_extract_word_and_slugify(self) -> None:
        front = "<b>reimburse</b> <i>(v.)</i><br><small>/ˌriːɪmˈbɜːrs/</small><br><br>Example."
        word = extract_word_from_front(front)
        self.assertEqual(word, "reimburse")
        self.assertEqual(slugify_word("In-depth Review!"), "in_depth_review")

    def test_attach_sound_tag_is_idempotent(self) -> None:
        front = "<b>invoice</b> <i>(n.)</i><br><small>/ˈɪnvɔɪs/</small>"
        first = attach_sound_tag(front, "toeic/vocab/audio/invoice.mp3")
        self.assertEqual(
            first,
            "<b>invoice</b> <i>(n.)</i><br><small>/ˈɪnvɔɪs/</small><br>[sound:toeic/vocab/audio/invoice.mp3]",
        )
        second = attach_sound_tag(first, "toeic/vocab/audio/invoice.mp3")
        self.assertEqual(first, second)


if __name__ == "__main__":
    unittest.main()
