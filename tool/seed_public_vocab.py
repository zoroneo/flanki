"""Assemble enriched TOEIC vocab batches and seed `public_decks` & `public_cards` to Supabase.

Usage:
  python -m tool.seed_public_vocab --assemble-only
  python -m tool.seed_public_vocab --dry-run
  python -m tool.seed_public_vocab
"""

from __future__ import annotations

import argparse
import glob
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx

from tool.seed_toeic_supabase import load_env_file

DEFAULT_BATCH_DIR = Path(r"D:\TOEIC_STAGING\vocab\enriched_batches")
DEFAULT_ASSEMBLED_PATH = Path(r"D:\TOEIC_STAGING\vocab\enriched_vocab_decks.json")
DEFAULT_ENV_PATH = Path(".env")

BAND_CONFIG: tuple[tuple[str, str, str], ...] = (
    ("500+", "ets_vocab_500", "Core 500+"),
    ("650+", "ets_vocab_650", "Intermediate 650+"),
    ("800+", "ets_vocab_800", "Advanced 800+"),
)

BAND_DESCRIPTIONS: dict[str, str] = {
    "500+": "Từ vựng nền tảng xuất hiện dày đặc trong 30 đề ETS (Part 1–5).",
    "650+": "Từ vựng trung cấp thường gặp trong hội thoại & đọc hiểu ETS (Part 3–6–7).",
    "800+": "Từ vựng thương mại & paraphrase nâng cao mục tiêu 800+ TOEIC.",
}


@dataclass
class VocabSeedStats:
    decks_count: int = 0
    cards_count: int = 0
    decks_upserted: int = 0
    cards_upserted: int = 0


def format_card_front(item: dict[str, Any]) -> str:
    word = str(item["word"]).strip()
    pos = str(item["pos"]).strip()
    ipa = str(item["ipa"]).strip()
    example_en = str(item["example_en"]).strip()
    return f"<b>{word}</b> <i>({pos})</i><br><small>{ipa}</small><br><br>{example_en}"


def format_card_back(item: dict[str, Any]) -> str:
    vi_meaning = str(item["vi_meaning"]).strip()
    example_vi = str(item["example_vi"]).strip()
    collocations = str(item.get("collocations") or "").strip()
    if collocations:
        return (
            f"<b>{vi_meaning}</b><br><br>"
            f"<i>{example_vi}</i><br><br>"
            f"<small>Cụm từ: {collocations}</small>"
        )
    return f"<b>{vi_meaning}</b><br><br><i>{example_vi}</i>"


def assemble_vocab_decks(
    batch_dir: Path = DEFAULT_BATCH_DIR,
    max_per_band: int = 400,
    decks_per_band: int = 4,
) -> dict[str, Any]:
    """Merge enriched batch files into 12 deduplicated, audited public decks."""
    batch_files = sorted(glob.glob(str(batch_dir / "batch_*.json")))
    if not batch_files:
        raise FileNotFoundError(f"No batch_*.json files found in {batch_dir}")

    seen_words: set[str] = set()
    by_band: dict[str, list[dict[str, Any]]] = {"500+": [], "650+": [], "800+": []}

    for bf in batch_files:
        items = json.loads(Path(bf).read_text(encoding="utf-8"))
        for raw in items:
            if not raw.get("keep", True):
                continue
            word = str(raw.get("word") or "").strip()
            band = str(raw.get("band") or "").strip()
            if not word or band not in by_band:
                continue
            key = word.lower()
            if key in seen_words:
                continue
            if not all(
                str(raw.get(k) or "").strip()
                for k in ("pos", "ipa", "vi_meaning", "example_en", "example_vi")
            ):
                continue
            seen_words.add(key)
            by_band[band].append(raw)

    decks: list[dict[str, Any]] = []
    cards: list[dict[str, Any]] = []
    deck_order = 0

    for band, id_prefix, band_label in BAND_CONFIG:
        band_items = by_band[band][:max_per_band]
        if not band_items:
            continue
        chunk_size = max(1, (len(band_items) + decks_per_band - 1) // decks_per_band)
        for part_idx in range(decks_per_band):
            chunk = band_items[part_idx * chunk_size : (part_idx + 1) * chunk_size]
            if not chunk:
                continue
            deck_order += 1
            deck_id = f"{id_prefix}_{part_idx + 1:02d}"
            deck_title = f"ETS TOEIC Vocab::{band_label} - Phần {part_idx + 1}"
            decks.append(
                {
                    "id": deck_id,
                    "title": deck_title,
                    "description": BAND_DESCRIPTIONS[band],
                    "category": "toeic_vocab",
                    "band": band,
                    "order_index": deck_order,
                    "card_count": len(chunk),
                    "version": 1,
                    "is_published": True,
                }
            )
            band_tag = band.replace("+", "")
            for card_idx, item in enumerate(chunk, start=1):
                pos_clean = str(item["pos"]).strip().rstrip(".")
                cards.append(
                    {
                        "id": f"{deck_id}_c{card_idx:03d}",
                        "deck_id": deck_id,
                        "order_index": card_idx,
                        "front": format_card_front(item),
                        "back": format_card_back(item),
                        "hint": f"{item['ipa'].strip()} · {item['pos'].strip()}",
                        "tags": f"ets-toeic,band-{band_tag},{pos_clean}",
                    }
                )

    return {"decks": decks, "cards": cards}


def validate_assembled_payload(payload: dict[str, Any]) -> None:
    """Validate structural integrity before seeding to Supabase."""
    decks = payload.get("decks", [])
    cards = payload.get("cards", [])
    if not decks or not cards:
        raise ValueError("Assembled vocab payload has empty decks or cards.")
    deck_ids = [d["id"] for d in decks]
    if len(deck_ids) != len(set(deck_ids)):
        raise ValueError("Duplicate deck IDs detected.")
    card_ids = [c["id"] for c in cards]
    if len(card_ids) != len(set(card_ids)):
        raise ValueError("Duplicate card IDs detected.")

    cards_by_deck: dict[str, int] = {}
    for c in cards:
        if not c.get("front", "").strip() or not c.get("back", "").strip():
            raise ValueError(f"Card {c.get('id')} has empty front/back.")
        cards_by_deck[c["deck_id"]] = cards_by_deck.get(c["deck_id"], 0) + 1

    for d in decks:
        actual = cards_by_deck.get(d["id"], 0)
        if actual != d["card_count"]:
            raise ValueError(
                f"Deck {d['id']} card_count mismatch: expected {d['card_count']}, got {actual}"
            )


def _postgrest_upsert(
    client: httpx.Client,
    supa_url: str,
    svc_key: str,
    table: str,
    rows: list[dict[str, Any]],
    batch_size: int = 200,
) -> int:
    if not rows:
        return 0
    headers = {
        "apikey": svc_key,
        "Authorization": f"Bearer {svc_key}",
        "Content-Type": "application/json",
        "Prefer": "resolution=merge-duplicates,return=minimal",
    }
    url = f"{supa_url.rstrip('/')}/rest/v1/{table}"
    total = 0
    for i in range(0, len(rows), batch_size):
        chunk = rows[i : i + batch_size]
        resp = client.post(url, headers=headers, json=chunk)
        if resp.status_code not in (200, 201, 204):
            raise RuntimeError(f"Upsert {table} failed ({resp.status_code}): {resp.text[:300]}")
        total += len(chunk)
    return total


def run_seed(
    assembled_path: Path = DEFAULT_ASSEMBLED_PATH,
    env_path: Path = DEFAULT_ENV_PATH,
    dry_run: bool = False,
) -> VocabSeedStats:
    payload = json.loads(assembled_path.read_text(encoding="utf-8"))
    validate_assembled_payload(payload)
    decks = payload["decks"]
    cards = payload["cards"]

    stats = VocabSeedStats(decks_count=len(decks), cards_count=len(cards))
    if dry_run:
        stats.decks_upserted = len(decks)
        stats.cards_upserted = len(cards)
        return stats

    env = load_env_file(env_path)
    supa_url = env.get("SUPABASE_URL", "").strip()
    svc_key = env.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()
    if not supa_url or not svc_key:
        raise RuntimeError("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in .env")

    with httpx.Client(timeout=30.0) as client:
        stats.decks_upserted = _postgrest_upsert(client, supa_url, svc_key, "public_decks", decks)
        stats.cards_upserted = _postgrest_upsert(client, supa_url, svc_key, "public_cards", cards)
    return stats


def main() -> int:
    parser = argparse.ArgumentParser(description="Assemble & seed ETS public vocab decks.")
    parser.add_argument("--batch-dir", type=Path, default=DEFAULT_BATCH_DIR)
    parser.add_argument("--assembled", type=Path, default=DEFAULT_ASSEMBLED_PATH)
    parser.add_argument("--assemble-only", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--env", type=Path, default=DEFAULT_ENV_PATH)
    args = parser.parse_args()

    if args.assemble_only or not args.assembled.exists():
        payload = assemble_vocab_decks(args.batch_dir)
        validate_assembled_payload(payload)
        args.assembled.parent.mkdir(parents=True, exist_ok=True)
        args.assembled.write_text(
            json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        print(
            json.dumps(
                {
                    "assembled": str(args.assembled),
                    "decks": len(payload["decks"]),
                    "cards": len(payload["cards"]),
                },
                ensure_ascii=False,
            )
        )
        if args.assemble_only:
            return 0

    stats = run_seed(args.assembled, args.env, dry_run=args.dry_run)
    print(json.dumps(stats.__dict__, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
