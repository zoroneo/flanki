"""Generate neural pronunciation MP3s for ETS vocab cards via edge-tts, upload to
Supabase `flanki_media`, and attach `[sound:toeic/vocab/audio/<slug>.mp3]` to cards.

Usage:
  python -m tool.generate_vocab_audio --dry-run
  python -m tool.generate_vocab_audio
"""

from __future__ import annotations

import argparse
import asyncio
import concurrent.futures
import json
import re
import time
from dataclasses import dataclass
from pathlib import Path

import httpx

from tool.seed_public_vocab import DEFAULT_ASSEMBLED_PATH, validate_assembled_payload
from tool.seed_toeic_supabase import DEFAULT_ENV_PATH, MEDIA_BUCKET, load_env_file

DEFAULT_AUDIO_DIR = Path(r"D:\TOEIC_STAGING\vocab\audio")
DEFAULT_VOICE = "en-US-AriaNeural"
STORAGE_PREFIX = "toeic/vocab/audio"

_BOLD_WORD_RE = re.compile(r"<b>([^<]+)</b>", re.I)
_SOUND_TAG_RE = re.compile(r"\[sound:[^\]]+\]", re.I)
_SLUG_RE = re.compile(r"[^a-z0-9]+")


@dataclass
class AudioGenStats:
    total_cards: int = 0
    unique_words: int = 0
    generated: int = 0
    cached_local: int = 0
    uploaded: int = 0
    failed_upload: int = 0
    total_kb: float = 0.0


def extract_word_from_front(front: str) -> str:
    """Extract the headword from `<b>word</b> ...` in card front HTML."""
    m = _BOLD_WORD_RE.search(front or "")
    if not m:
        return ""
    return m.group(1).strip()


def slugify_word(word: str) -> str:
    """Convert an English headword into a deterministic ASCII filename slug."""
    slug = _SLUG_RE.sub("_", word.lower().strip()).strip("_")
    return slug or "word"


def attach_sound_tag(front: str, storage_key: str) -> str:
    """Attach or replace `[sound:<storage_key>]` cleanly at the end of front HTML."""
    cleaned = _SOUND_TAG_RE.sub("", front).rstrip()
    cleaned = re.sub(r"(?:<br\s*/?>\s*)+$", "", cleaned, flags=re.I).rstrip()
    return f"{cleaned}<br>[sound:{storage_key}]"


async def _synthesize_one(
    word: str,
    out_path: Path,
    voice: str,
    sem: asyncio.Semaphore,
) -> bool:
    """Generate a single MP3 via edge-tts with retries; returns True if newly created."""
    if out_path.exists() and out_path.stat().st_size > 500:
        return False
    import edge_tts

    async with sem:
        last_err: Exception | None = None
        for attempt in range(3):
            try:
                comm = edge_tts.Communicate(word, voice=voice)
                await comm.save(str(out_path))
                if out_path.exists() and out_path.stat().st_size > 500:
                    return True
            except Exception as exc:  # pragma: no cover - network retry
                last_err = exc
                await asyncio.sleep(0.8 * (attempt + 1))
        raise RuntimeError(f"Failed edge-tts for '{word}': {last_err}")


async def generate_all_audio(
    word_to_path: dict[str, Path],
    voice: str = DEFAULT_VOICE,
    concurrency: int = 12,
) -> tuple[int, int]:
    """Generate missing MP3s concurrently; returns (generated_count, cached_count)."""
    sem = asyncio.Semaphore(concurrency)
    tasks = [
        _synthesize_one(word, path, voice, sem) for word, path in word_to_path.items()
    ]
    results = await asyncio.gather(*tasks)
    generated = sum(1 for r in results if r)
    cached = len(results) - generated
    return generated, cached


def upload_audio_files(
    key_to_path: dict[str, Path],
    supa_url: str,
    svc_key: str,
    max_workers: int = 6,
) -> tuple[int, int]:
    """Upload MP3 files to Supabase Storage `flanki_media` with retry."""
    base_url = f"{supa_url.rstrip('/')}/storage/v1/object/{MEDIA_BUCKET}"
    base_headers = {
        "apikey": svc_key,
        "Authorization": f"Bearer {svc_key}",
        "Content-Type": "audio/mpeg",
        "x-upsert": "true",
    }

    def _upload_one(item: tuple[str, Path]) -> bool:
        key, local_path = item
        url = f"{base_url}/{key}"
        payload = local_path.read_bytes()
        with httpx.Client(timeout=30.0) as client:
            for attempt in range(3):
                try:
                    resp = client.post(url, headers=base_headers, content=payload)
                    if resp.status_code in (200, 201):
                        return True
                except (httpx.HTTPError, OSError) as exc:
                    print(f"[warn] upload retry {attempt + 1}/3 for {key}: {exc}")
                time.sleep(0.6 * (attempt + 1))
        return False

    uploaded = 0
    failed = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=max_workers) as pool:
        for ok in pool.map(_upload_one, key_to_path.items()):
            if ok:
                uploaded += 1
            else:
                failed += 1
    return uploaded, failed


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate & upload ETS vocab audio MP3s.")
    parser.add_argument("--assembled", type=Path, default=DEFAULT_ASSEMBLED_PATH)
    parser.add_argument("--audio-dir", type=Path, default=DEFAULT_AUDIO_DIR)
    parser.add_argument("--voice", type=str, default=DEFAULT_VOICE)
    parser.add_argument("--env", type=Path, default=DEFAULT_ENV_PATH)
    parser.add_argument("--skip-upload", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    payload = json.loads(args.assembled.read_text(encoding="utf-8"))
    validate_assembled_payload(payload)
    cards = payload["cards"]
    decks = payload["decks"]

    args.audio_dir.mkdir(parents=True, exist_ok=True)
    word_to_path: dict[str, Path] = {}
    key_to_path: dict[str, Path] = {}

    for c in cards:
        word = extract_word_from_front(c["front"])
        if not word:
            raise ValueError(f"Could not extract headword from card {c['id']}")
        slug = slugify_word(word)
        local_path = args.audio_dir / f"{slug}.mp3"
        storage_key = f"{STORAGE_PREFIX}/{slug}.mp3"
        word_to_path[word] = local_path
        key_to_path[storage_key] = local_path
        c["front"] = attach_sound_tag(c["front"], storage_key)

    for d in decks:
        d["version"] = max(2, int(d.get("version", 1)))

    stats = AudioGenStats(total_cards=len(cards), unique_words=len(word_to_path))
    if args.dry_run:
        print(json.dumps(stats.__dict__, ensure_ascii=False))
        return 0

    gen_cnt, cache_cnt = asyncio.run(generate_all_audio(word_to_path, voice=args.voice))
    stats.generated = gen_cnt
    stats.cached_local = cache_cnt
    stats.total_kb = round(
        sum(p.stat().st_size for p in key_to_path.values() if p.exists()) / 1024.0, 1
    )

    if not args.skip_upload:
        env = load_env_file(args.env)
        supa_url = env.get("SUPABASE_URL", "").strip()
        svc_key = env.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()
        if not supa_url or not svc_key:
            raise RuntimeError("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in .env")
        up, fail = upload_audio_files(key_to_path, supa_url, svc_key)
        stats.uploaded = up
        stats.failed_upload = fail
        if fail > 0:
            raise RuntimeError(f"Upload had {fail} failed audio files.")

    validate_assembled_payload(payload)
    args.assembled.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(json.dumps(stats.__dict__, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
