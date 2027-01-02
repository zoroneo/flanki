import unittest

from tool.generate_grammar_example_audio import (
    STORAGE_PREFIX,
    attach_audio_urls_to_unit,
    storage_key_for_example,
    strip_example_html,
)


class GenerateGrammarExampleAudioTests(unittest.TestCase):
    def test_strip_example_html_cleans_tags_and_quotes(self) -> None:
        self.assertEqual(
            strip_example_html('  "She <b>watched</b> TV yesterday."  '),
            "She watched TV yesterday.",
        )

    def test_storage_key_is_deterministic_and_case_insensitive(self) -> None:
        k1 = storage_key_for_example("She watched TV yesterday.")
        k2 = storage_key_for_example("she watched tv yesterday.")
        self.assertEqual(k1, k2)
        self.assertTrue(k1.startswith(f"{STORAGE_PREFIX}/"))
        self.assertTrue(k1.endswith(".mp3"))

    def test_attach_audio_urls_is_idempotent(self) -> None:
        unit = {
            "microLessons": [{"id": "ml1", "example": "<b>She went home.</b>"}],
            "contrastMatrix": {
                "left": {"example": "She went home."},
                "right": {"example": "He goes home."},
                "pairs": [
                    {
                        "label": "a vs b",
                        "left": {"example": "She went home."},
                        "right": {"example": "He goes home."},
                    }
                ],
            },
        }
        first = attach_audio_urls_to_unit(unit)
        second = attach_audio_urls_to_unit(unit)
        self.assertEqual(first, 5)
        self.assertEqual(second, 0)
        self.assertEqual(
            unit["microLessons"][0]["exampleAudioUrl"],
            unit["contrastMatrix"]["left"]["exampleAudioUrl"],
        )


if __name__ == "__main__":
    unittest.main()
