"""Extract TOEIC vocabulary candidates from extracted ETS JSONs (0-token).

Reads `D:\\TOEIC_STAGING\\extracted\\*.json`, normalizes tokens, filters out
stopwords / ultra-basic A1 words / mid-sentence proper nouns, ranks by document
frequency across 30 exams, picks a clean TOEIC example sentence, and splits into
3 bands (`500+`, `650+`, `800+`) for LLM enrichment.
"""

from __future__ import annotations

import argparse
import glob
import json
import re
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

DEFAULT_EXTRACTED_DIR = Path(r"D:\TOEIC_STAGING\extracted")
DEFAULT_OUTPUT_PATH = Path(r"D:\TOEIC_STAGING\vocab\raw_candidates.json")

_TOKEN_RE = re.compile(r"\b[A-Za-z]{3,20}\b")
_SENT_SPLIT_RE = re.compile(r"(?<=[.!?])\s+")
_BLANK_RE = re.compile(r"-{3,}|_{3,}")
_MD_IMG_RE = re.compile(r"!\[[^\]]*\]\([^)]+\)")
_MD_LINK_RE = re.compile(r"\[([^\]]+)\]\([^)]+\)")

STOPWORDS_AND_A1 = frozenset(
    {
        # Function words, pronouns, auxiliaries, determiners
        "the", "and", "for", "that", "this", "with", "from", "have", "has", "had",
        "was", "were", "are", "been", "being", "will", "would", "could", "should",
        "can", "may", "might", "must", "shall", "not", "but", "you", "your",
        "yours", "they", "their", "theirs", "them", "she", "her", "hers", "him",
        "his", "its", "our", "ours", "who", "whom", "whose", "which", "what",
        "where", "when", "why", "how", "all", "any", "both", "each", "few",
        "more", "most", "other", "another", "some", "such", "than", "too", "very",
        "just", "only", "also", "even", "still", "already", "yet", "ever", "never",
        "always", "often", "sometimes", "usually", "here", "there", "then", "now",
        "about", "above", "across", "after", "against", "along", "among", "around",
        "before", "behind", "below", "beneath", "beside", "between", "beyond",
        "during", "except", "inside", "into", "near", "off", "onto", "out",
        "outside", "over", "past", "since", "through", "throughout", "toward",
        "towards", "under", "until", "upon", "within", "without", "because",
        "although", "though", "while", "whereas", "unless", "whether", "either",
        "neither", "nor", "once", "twice", "well", "much", "many", "several",
        # Ultra-basic A1 verbs/nouns/adjectives & TOEIC boilerplate
        "make", "made", "take", "took", "taken", "give", "gave", "given", "get",
        "got", "gotten", "go", "went", "gone", "come", "came", "see", "saw",
        "seen", "know", "knew", "known", "think", "thought", "say", "said",
        "tell", "told", "ask", "asked", "use", "used", "using", "find", "found",
        "want", "wanted", "need", "needed", "look", "looked", "looking", "seem",
        "help", "helped", "show", "shown", "try", "tried", "call", "called",
        "keep", "kept", "let", "put", "set", "run", "ran", "move", "moved",
        "live", "lived", "believe", "bring", "brought", "happen", "write",
        "wrote", "written", "sit", "sat", "stand", "stood", "lose", "lost",
        "pay", "paid", "meet", "met", "wait", "waited", "send", "sent", "read",
        "learn", "change", "follow", "stop", "create", "speak", "spoke", "read",
        "allow", "add", "spend", "spent", "grow", "open", "walk", "win", "buy",
        "bought", "wait", "serve", "die", "stay", "fall", "cut", "reach", "kill",
        "remain", "suggest", "raise", "pass", "sell", "sold", "decide", "return",
        "explain", "hope", "develop", "carry", "break", "receive", "agree",
        "good", "better", "best", "bad", "worse", "worst", "new", "old", "young",
        "big", "small", "large", "long", "short", "high", "low", "early", "late",
        "right", "wrong", "true", "false", "same", "different", "next", "last",
        "first", "second", "third", "one", "two", "three", "four", "five", "six",
        "seven", "eight", "nine", "ten", "hundred", "thousand", "million",
        "man", "men", "woman", "women", "person", "people", "child", "children",
        "boy", "girl", "friend", "family", "home", "house", "room", "door",
        "window", "table", "chair", "bed", "car", "bus", "train", "road",
        "street", "city", "town", "country", "world", "water", "food", "coffee",
        "tea", "book", "paper", "page", "word", "name", "number", "part", "way",
        "day", "days", "week", "weeks", "month", "months", "year", "years",
        "time", "times", "morning", "afternoon", "evening", "night", "today",
        "tomorrow", "yesterday", "monday", "tuesday", "wednesday", "thursday",
        "friday", "saturday", "sunday", "january", "february", "march", "april",
        "june", "july", "august", "september", "october", "november", "december",
        "work", "job", "place", "thing", "things", "lot", "lots", "kind",
        "hand", "eye", "eyes", "head", "face", "line", "side", "end", "point",
        "question", "answer", "picture", "marked", "test", "sheet", "speaker",
        "speakers", "likely", "indicated", "mentioned", "following", "statement",
        "according", "passage", "article", "email", "letter", "notice", "memo",
        "audio", "please", "thank", "thanks", "hello", "dear", "sincerely",
        "regards", "mrs", "miss", "sir", "madam", "com", "www", "org", "http",
        "https", "etc", "inc", "ltd", "corp", "llc",
    }
)

BOILERPLATE_PREFIXES = (
    "look at the picture",
    "mark your answer",
    "directions:",
    "questions ",
    "question ",
)


def simple_lemma(word: str, vocab_set: set[str] | None = None) -> str:
    """Fold basic regular inflections (-ies, -es, -s, -ied, -ed, -ing) when base exists."""
    w = word.lower()
    if len(w) <= 3:
        return w
    candidates: list[str] = []
    if w.endswith("ies") and len(w) > 4:
        candidates.append(w[:-3] + "y")
    if w.endswith("es") and len(w) > 4:
        candidates.append(w[:-2])
        candidates.append(w[:-1])
    if w.endswith("s") and not w.endswith(("ss", "us", "is")) and len(w) > 3:
        candidates.append(w[:-1])
    if w.endswith("ied") and len(w) > 4:
        candidates.append(w[:-3] + "y")
    if w.endswith("ed") and len(w) > 4:
        base = w[:-2]
        candidates.append(base)
        candidates.append(w[:-1])
        if len(base) >= 2 and base[-1] == base[-2]:
            candidates.append(base[:-1])
    if w.endswith("ing") and len(w) > 5:
        base = w[:-3]
        candidates.append(base)
        candidates.append(base + "e")
        if len(base) >= 2 and base[-1] == base[-2]:
            candidates.append(base[:-1])

    if vocab_set is not None:
        for c in candidates:
            if c in vocab_set and c not in STOPWORDS_AND_A1:
                return c
    return w


def _clean_text_block(text: str) -> str:
    if not text:
        return ""
    t = _MD_IMG_RE.sub(" ", text)
    t = _MD_LINK_RE.sub(r"\1", t)
    t = t.replace("|", " ").replace("---", " ").replace("*", " ")
    t = re.sub(r"\s+", " ", t).strip()
    return t


def _fill_blank_if_part5(q: dict[str, Any]) -> str:
    qtext = (q.get("question_text") or "").strip()
    if not qtext:
        return ""
    if _BLANK_RE.search(qtext):
        ans_id = (q.get("correct_answer") or "").strip().upper()
        for opt in q.get("options") or []:
            if str(opt.get("id", "")).strip().upper() == ans_id:
                ans_text = str(opt.get("text", "")).strip()
                if ans_text and ans_text != "(Audio)":
                    return _BLANK_RE.sub(ans_text, qtext, count=1)
    return qtext


def _extract_sentences_from_question(q: dict[str, Any]) -> list[str]:
    sentences: list[str] = []
    qtext = _fill_blank_if_part5(q)
    low_q = qtext.lower()
    if qtext and not low_q.startswith(BOILERPLATE_PREFIXES):
        sentences.extend(_SENT_SPLIT_RE.split(_clean_text_block(qtext)))

    passage = _clean_text_block(q.get("context_passage") or "")
    if passage:
        sentences.extend(_SENT_SPLIT_RE.split(passage))

    for opt in q.get("options") or []:
        ot = str(opt.get("text", "")).strip()
        if ot and ot != "(Audio)" and " " in ot:
            sentences.append(_clean_text_block(ot))

    out: list[str] = []
    for s in sentences:
        s_clean = s.strip()
        if 35 <= len(s_clean) <= 140 and not _BLANK_RE.search(s_clean):
            # Require at least 5 words and mostly ASCII letters/punctuation
            if len(s_clean.split()) >= 6 and sum(c.isalpha() for c in s_clean) >= 20:
                out.append(s_clean)
    return out


def extract_vocab_candidates(
    extracted_dir: Path = DEFAULT_EXTRACTED_DIR,
    target_total: int = 1350,
) -> dict[str, Any]:
    """Scan all ETS exam JSONs and return ranked candidates in 3 TOEIC bands."""
    files = sorted(glob.glob(str(extracted_dir / "*.json")))
    if not files:
        raise FileNotFoundError(f"No JSON files found in {extracted_dir}")

    raw_counts: Counter[str] = Counter()
    mid_cap_counts: Counter[str] = Counter()
    lower_counts: Counter[str] = Counter()
    doc_tokens: list[set[str]] = []
    raw_doc_freq: Counter[str] = Counter()
    best_sentence: dict[str, str] = {}

    for fp in files:
        data = json.loads(Path(fp).read_text(encoding="utf-8"))
        seen_in_doc: set[str] = set()
        seen_sentences: set[str] = set()
        for q in data.get("questions", []):
            sents = _extract_sentences_from_question(q)
            for sent in sents:
                if sent in seen_sentences:
                    continue
                seen_sentences.add(sent)
                for idx, m in enumerate(_TOKEN_RE.finditer(sent)):
                    tok = m.group(0)
                    low = tok.lower()
                    if low in STOPWORDS_AND_A1:
                        continue
                    raw_counts[low] += 1
                    seen_in_doc.add(low)
                    if idx > 0 and tok[0].isupper() and tok[1:].islower():
                        mid_cap_counts[low] += 1
                    elif tok.islower():
                        lower_counts[low] += 1
                    if low not in best_sentence or (
                        55 <= len(sent) <= 115 and not (55 <= len(best_sentence[low]) <= 115)
                    ):
                        best_sentence[low] = sent
        doc_tokens.append(seen_in_doc)
        for w in seen_in_doc:
            raw_doc_freq[w] += 1

    # Build base vocabulary (filter mid-sentence proper nouns)
    base_vocab = {
        w
        for w, cnt in raw_counts.items()
        if cnt >= 2 and not (mid_cap_counts[w] > lower_counts[w] * 2 and lower_counts[w] < 2)
    }

    # Fold inflections into base lemmas
    lemma_doc_freq: Counter[str] = Counter()
    lemma_total_freq: Counter[str] = Counter()
    lemma_sentence: dict[str, str] = {}

    for doc_set in doc_tokens:
        lemmas_in_doc = {
            simple_lemma(w, base_vocab) for w in doc_set if w in base_vocab
        }
        for lm in lemmas_in_doc:
            if lm not in STOPWORDS_AND_A1:
                lemma_doc_freq[lm] += 1

    for w, cnt in raw_counts.items():
        if w not in base_vocab:
            continue
        lm = simple_lemma(w, base_vocab)
        if lm in STOPWORDS_AND_A1:
            continue
        lemma_total_freq[lm] += cnt
        if lm not in lemma_sentence and w in best_sentence:
            lemma_sentence[lm] = best_sentence[w]

    ranked = sorted(
        (
            {
                "word": lm,
                "doc_freq": lemma_doc_freq[lm],
                "total_freq": lemma_total_freq[lm],
                "example_en": lemma_sentence.get(lm, ""),
            }
            for lm in lemma_doc_freq
            if lemma_doc_freq[lm] >= 2 and lemma_sentence.get(lm)
        ),
        key=lambda x: (-x["doc_freq"], -x["total_freq"], x["word"]),
    )

    selected = ranked[:target_total]
    per_band = max(1, len(selected) // 3)
    band_500 = selected[:per_band]
    band_650 = selected[per_band : per_band * 2]
    band_800 = selected[per_band * 2 :]

    for item in band_500:
        item["band"] = "500+"
    for item in band_650:
        item["band"] = "650+"
    for item in band_800:
        item["band"] = "800+"

    return {
        "source_exam_count": len(files),
        "total_unique_lemmas": len(ranked),
        "selected_count": len(selected),
        "band_counts": {
            "500+": len(band_500),
            "650+": len(band_650),
            "800+": len(band_800),
        },
        "candidates": selected,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract TOEIC vocab candidates from ETS JSONs.")
    parser.add_argument("--extracted-dir", type=Path, default=DEFAULT_EXTRACTED_DIR)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT_PATH)
    parser.add_argument("--target", type=int, default=1350)
    args = parser.parse_args()

    result = extract_vocab_candidates(args.extracted_dir, target_total=args.target)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(
        json.dumps(
            {
                "source_exam_count": result["source_exam_count"],
                "total_unique_lemmas": result["total_unique_lemmas"],
                "selected_count": result["selected_count"],
                "band_counts": result["band_counts"],
                "output": str(args.output),
            },
            ensure_ascii=False,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
