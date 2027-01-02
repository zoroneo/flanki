"""Generate neural MP3 audio for Grammar example sentences via edge-tts,
upload to Supabase `flanki_media`, and attach `exampleAudioUrl` in 25 unit JSONs.

Usage:
  python -m tool.generate_grammar_example_audio --dry-run
  python -m tool.generate_grammar_example_audio --apply
"""

from __future__ import annotations

import argparse
import asyncio
import concurrent.futures
import hashlib
import html
import json
import re
from pathlib import Path
from typing import Any

import httpx

from tool.seed_toeic_supabase import DEFAULT_ENV_PATH, MEDIA_BUCKET, load_env_file

DEFAULT_GRAMMAR_DIR = Path("assets/data/grammar")
DEFAULT_AUDIO_DIR = Path(r"D:\TOEIC_STAGING\grammar\examples")
DEFAULT_VOICE = "en-US-AriaNeural"
STORAGE_PREFIX = "toeic/grammar/examples"


def strip_example_html(text: str) -> str:
    """Strip HTML tags and normalize whitespace for clean TTS speech."""
    clean = html.unescape(re.sub(r"<[^>]+>", " ", text or ""))
    clean = re.sub(r"\s+", " ", clean).strip().strip('"\' ')
    return clean


def storage_key_for_example(clean_text: str) -> str:
    """Deterministic content-addressed key so duplicate examples share 1 MP3."""
    digest = hashlib.sha1(clean_text.lower().encode("utf-8")).hexdigest()[:12]
    return f"{STORAGE_PREFIX}/{digest}.mp3"


def collect_unique_examples(grammar_dir: Path = DEFAULT_GRAMMAR_DIR) -> dict[str, str]:
    """Return `{storage_key: clean_english_text}` for all unique examples."""
    found: dict[str, str] = {}
    for path in sorted(grammar_dir.glob("unit_*.json")):
        unit = json.loads(path.read_text(encoding="utf-8"))
        for ml in unit.get("microLessons") or []:
            if isinstance(ml, dict) and ml.get("example"):
                txt = strip_example_html(str(ml["example"]))
                if txt:
                    found[storage_key_for_example(txt)] = txt
        cm = unit.get("contrastMatrix") or {}
        if isinstance(cm, dict):
            for side in ("left", "right"):
                s = cm.get(side)
                if isinstance(s, dict) and s.get("example"):
                    txt = strip_example_html(str(s["example"]))
                    if txt:
                        found[storage_key_for_example(txt)] = txt
            for pair in cm.get("pairs") or []:
                if not isinstance(pair, dict):
                    continue
                for side in ("left", "right"):
                    s = pair.get(side)
                    if isinstance(s, dict) and s.get("example"):
                        txt = strip_example_html(str(s["example"]))
                        if txt:
                            found[storage_key_for_example(txt)] = txt
    return found


def attach_audio_urls_to_unit(unit: dict[str, Any]) -> int:
    """Attach `exampleAudioUrl` to microLessons and contrastMatrix aspects.

    Returns the number of fields newly added or updated.
    """
    changed = 0
    for ml in unit.get("microLessons") or []:
        if isinstance(ml, dict) and ml.get("example"):
            txt = strip_example_html(str(ml["example"]))
            if txt:
                key = storage_key_for_example(txt)
                if ml.get("exampleAudioUrl") != key:
                    ml["exampleAudioUrl"] = key
                    changed += 1
    cm = unit.get("contrastMatrix") or {}
    if isinstance(cm, dict):
        for side in ("left", "right"):
            s = cm.get(side)
            if isinstance(s, dict) and s.get("example"):
                txt = strip_example_html(str(s["example"]))
                if txt:
                    key = storage_key_for_example(txt)
                    if s.get("exampleAudioUrl") != key:
                        s["exampleAudioUrl"] = key
                        changed += 1
        for pair in cm.get("pairs") or []:
            if not isinstance(pair, dict):
                continue
            for side in ("left", "right"):
                s = pair.get(side)
                if isinstance(s, dict) and s.get("example"):
                    txt = strip_example_html(str(s["example"]))
                    if txt:
                        key = storage_key_for_example(txt)
                        if s.get("exampleAudioUrl") != key:
                            s["exampleAudioUrl"] = key
                            changed += 1
    return changed


async def _synthesize_all(
    items: list[tuple[str, str]],
    audio_dir: Path,
    voice: str,
) -> tuple[int, int]:
    import edge_tts

    audio_dir.mkdir(parents=True, exist_ok=True)
    sem = asyncio.Semaphore(6)
    generated = 0
    cached = 0

    async def _one(key: str, text: str) -> None:
        nonlocal generated, cached
        fname = key.rsplit("/", 1)[-1]
        out_path = audio_dir / fname
        if out_path.exists() and out_path.stat().st_size > 256:
            cached += 1
            return
        async with sem:
            comm = edge_tts.Communicate(text, voice)
            await comm.save(str(out_path))
            generated += 1

    await asyncio.gather(*(_one(k, t) for k, t in items))
    return generated, cached


def _upload_all(
    keys: list[str],
    audio_dir: Path,
    supabase_url: str,
    service_key: str,
) -> tuple[int, int]:
    base = supabase_url.rstrip("/")
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "x-upsert": "true",
        "Content-Type": "audio/mpeg",
    }
    uploaded = 0
    failed = 0

    def _upload_one(key: str) -> bool:
        fname = key.rsplit("/", 1)[-1]
        local = audio_dir / fname
        if not local.exists():
            return False
        url = f"{base}/storage/v1/object/{MEDIA_BUCKET}/{key}"
        with httpx.Client(timeout=60.0) as client:
            resp = client.post(url, headers=headers, content=local.read_bytes())
            return resp.status_code in (200, 201)

    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        for ok in pool.map(_upload_one, keys):
            if ok:
                uploaded += 1
            else:
                failed += 1
    return uploaded, failed


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate & upload grammar example MP3s.")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--dry-run", action="store_true")
    mode.add_argument("--apply", action="store_true")
    parser.add_argument("--grammar-dir", type=Path, default=DEFAULT_GRAMMAR_DIR)
    parser.add_argument("--audio-dir", type=Path, default=DEFAULT_AUDIO_DIR)
    parser.add_argument("--voice", default=DEFAULT_VOICE)
    args = parser.parse_args()

    unique_map = collect_unique_examples(args.grammar_dir)
    if args.dry_run:
        print(json.dumps({"unique_examples": len(unique_map), "mode": "dry-run"}, indent=2))
        return 0

    env = load_env_file(DEFAULT_ENV_PATH)
    url = env.get("SUPABASE_URL", "").rstrip("/")
    key = env.get("SUPABASE_SERVICE_ROLE_KEY", "")
    if not url or not key:
        print("MISSING_ENV: SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY")
        return 2

    items = sorted(unique_map.items())
    generated, cached = asyncio.run(_synthesize_all(items, args.audio_dir, args.voice))
    uploaded, failed = _upload_all([k for k, _ in items], args.audio_dir, url, key)

    attached = 0
    for path in sorted(args.grammar_dir.glob("unit_*.json")):
        unit = json.loads(path.read_text(encoding="utf-8"))
        delta = attach_audio_urls_to_unit(unit)
        if delta > 0:
            path.write_text(json.dumps(unit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            attached += delta

    print(
        json.dumps(
            {
                "unique_examples": len(items),
                "generated": generated,
                "cached_local": cached,
                "uploaded": uploaded,
                "failed_upload": failed,
                "json_fields_attached": attached,
            },
            indent=2,
        )
    )
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
