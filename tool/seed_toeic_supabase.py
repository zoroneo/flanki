"""Upload referenced TOEIC media to Supabase `flanki_media` and seed Postgres.

Supports `--exams ets2024_test01` (pilot) or `--all` (all 30 tests), `--dry-run`,
`--skip-media`, and `--skip-db`. Reads credentials from `.env` or environment
variables (`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_CONNECTION_STRING`).
"""

from __future__ import annotations

import argparse
import concurrent.futures
import json
import os
import re
from dataclasses import asdict, dataclass
from pathlib import Path

import httpx

DEFAULT_STAGING_DIR = Path(r"D:\TOEIC_STAGING")
DEFAULT_ENV_PATH = Path(".env")
MEDIA_BUCKET = "flanki_media"

_MD_IMG_RE = re.compile(r"!\[[^\]]*\]\((toeic/[^)]+\.(?:webp|png|jpg|jpeg|gif))\)", re.I)


@dataclass
class SeedStats:
    """Summary metrics for Supabase media upload and Postgres seeding."""

    exams_selected: int = 0
    media_referenced: int = 0
    media_uploaded: int = 0
    media_failed: int = 0
    papers_upserted: int = 0
    sections_upserted: int = 0
    questions_upserted: int = 0


def load_env_file(env_path: Path) -> dict[str, str]:
    """Parse KEY=VALUE pairs from a .env file without mutating os.environ."""
    values: dict[str, str] = {}
    if not env_path.exists():
        return values
    for raw in env_path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        values[k.strip()] = v.strip().strip('"').strip("'")
    return values


def build_local_media_index(staging_dir: Path) -> dict[str, Path]:
    """Map storage key (`toeic/ets.../images/...webp` or `.../audio/...mp3`) -> local Path."""
    index: dict[str, Path] = {}
    manifest = json.loads((staging_dir / "manifest.json").read_text(encoding="utf-8"))
    for entry in manifest.get("images", []):
        yr = f"ets{entry['year']}" if entry.get("year") else "basic"
        webp_path = Path(entry["output_path"])
        key = f"toeic/{yr}/images/{webp_path.name}"
        index[key] = webp_path

    audio_manifest = staging_dir / "audio_manifest.json"
    if audio_manifest.exists():
        for rec in json.loads(audio_manifest.read_text(encoding="utf-8")):
            yr = rec.get("year")
            t_num = rec.get("test_num")
            out_p = rec.get("output_path")
            if yr in {"2023", "2024", "2025"} and t_num is not None and out_p:
                key = f"toeic/ets{yr}/audio/test_{int(t_num):02d}.mp3"
                index[key] = Path(out_p)
    return index


def collect_referenced_media_keys(exam_dtos: list[dict]) -> set[str]:
    """Extract all unique storage keys referenced by the selected exams."""
    keys: set[str] = set()
    for dto in exam_dtos:
        for q in dto.get("questions", []):
            for field in (q.get("audio_url"), q.get("image_url")):
                if field and str(field).strip():
                    keys.add(str(field).split("#", 1)[0].strip())
            for txt in (q.get("question_text") or "", q.get("context_passage") or ""):
                for m in _MD_IMG_RE.finditer(txt):
                    keys.add(m.group(1).strip())
    return keys


def normalize_exam_dto_for_db(dto: dict) -> tuple[dict, list[dict], list[dict]]:
    """Ensure section IDs are globally unique per exam_id and return (paper, sections, questions)."""
    paper = dict(dto["paper"])
    exam_id = paper["id"]

    sections: list[dict] = []
    for sec in dto.get("sections", []):
        s = dict(sec)
        sec_type = s.get("section_type", "general")
        suffix = "lc" if sec_type == "listening" else ("rc" if sec_type == "reading" else s["id"])
        s["id"] = f"{exam_id}_{suffix}"
        s["exam_id"] = exam_id
        sections.append(s)

    questions: list[dict] = []
    for q_raw in dto.get("questions", []):
        q = dict(q_raw)
        num = int(q["question_number"])
        q["exam_id"] = exam_id
        q["section_id"] = f"{exam_id}_{'lc' if num <= 100 else 'rc'}"
        questions.append(q)

    return paper, sections, questions


def _content_type_for(path: Path) -> str:
    ext = path.suffix.lower()
    if ext == ".webp":
        return "image/webp"
    if ext == ".mp3":
        return "audio/mpeg"
    if ext == ".png":
        return "image/png"
    return "application/octet-stream"


def upload_media_files(
    keys: list[str],
    media_index: dict[str, Path],
    supabase_url: str,
    service_key: str,
    dry_run: bool = False,
) -> tuple[int, int]:
    """Upload media files to Supabase Storage bucket `flanki_media`."""
    if dry_run:
        found = sum(1 for k in keys if k in media_index and media_index[k].exists())
        return found, len(keys) - found

    base = supabase_url.rstrip("/")
    headers_base = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "x-upsert": "true",
    }
    uploaded = 0
    failed = 0

    def _upload_one(key: str) -> bool:
        local_path = media_index.get(key)
        if local_path is None or not local_path.exists():
            return False
        url = f"{base}/storage/v1/object/{MEDIA_BUCKET}/{key}"
        headers = {**headers_base, "Content-Type": _content_type_for(local_path)}
        with httpx.Client(timeout=120.0) as client:
            resp = client.post(url, headers=headers, content=local_path.read_bytes())
            return resp.status_code in (200, 201)

    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        for ok in pool.map(_upload_one, keys):
            if ok:
                uploaded += 1
            else:
                failed += 1
    return uploaded, failed


def seed_postgres(
    exam_dtos: list[dict],
    supabase_url: str,
    service_key: str,
    dry_run: bool = False,
) -> tuple[int, int, int]:
    """Upsert papers, sections, and questions into Supabase via PostgREST."""
    papers_rows = []
    sections_rows = []
    questions_rows = []

    for dto in exam_dtos:
        paper, secs, qs = normalize_exam_dto_for_db(dto)
        papers_rows.append({
            "id": paper["id"],
            "title": paper["title"],
            "description": paper.get("description", ""),
            "category": paper.get("category", "TOEIC"),
            "level": paper.get("level", "750+"),
            "duration_minutes": int(paper.get("duration_minutes", 120)),
            "total_questions": int(paper.get("total_questions", len(qs))),
            "passing_score": int(paper.get("passing_score", 60)),
            "icon_name": paper.get("icon_name", "award"),
            "version": int(paper.get("version", 1)),
            "is_published": bool(paper.get("is_published", True)),
        })
        for s in secs:
            sections_rows.append({
                "id": s["id"],
                "exam_id": s["exam_id"],
                "title": s["title"],
                "section_type": s.get("section_type", "general"),
                "order_index": int(s.get("order_index", 0)),
                "instruction": s.get("instruction", ""),
            })
        for q in qs:
            questions_rows.append({
                "id": q["id"],
                "exam_id": q["exam_id"],
                "section_id": q["section_id"],
                "question_number": int(q["question_number"]),
                "question_text": q["question_text"],
                "context_passage": q.get("context_passage"),
                "audio_url": q.get("audio_url"),
                "image_url": q.get("image_url"),
                "options_json": q["options"],
                "correct_answer": q["correct_answer"],
                "explanation": q.get("explanation", ""),
                "points": int(q.get("points", 5)),
            })

    if dry_run:
        return len(papers_rows), len(sections_rows), len(questions_rows)

    base = supabase_url.rstrip("/")
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
        "Prefer": "resolution=merge-duplicates",
    }

    def _upsert(table: str, rows: list[dict], chunk_size: int = 200) -> None:
        url = f"{base}/rest/v1/{table}"
        with httpx.Client(timeout=60.0) as client:
            for i in range(0, len(rows), chunk_size):
                resp = client.post(url, headers=headers, json=rows[i : i + chunk_size])
                if resp.status_code not in (200, 201, 204):
                    raise RuntimeError(f"PostgREST {table} failed ({resp.status_code}): {resp.text[:300]}")

    _upsert("exam_papers", papers_rows)
    _upsert("exam_sections", sections_rows)
    _upsert("exam_questions", questions_rows)
    return len(papers_rows), len(sections_rows), len(questions_rows)


def run_seed(
    staging_dir: Path,
    exam_ids: list[str] | None,
    env_path: Path = DEFAULT_ENV_PATH,
    dry_run: bool = False,
    skip_media: bool = False,
    skip_db: bool = False,
) -> SeedStats:
    """Load selected exam JSONs, upload referenced media, and upsert Postgres rows."""
    extracted_dir = staging_dir / "extracted"
    files = (
        [extracted_dir / f"{eid}.json" for eid in exam_ids]
        if exam_ids
        else sorted(extracted_dir.glob("ets*_test*.json"))
    )
    dtos = [json.loads(f.read_text(encoding="utf-8")) for f in files if f.exists()]
    media_keys = sorted(collect_referenced_media_keys(dtos))

    env_vals = {**load_env_file(env_path), **os.environ}
    stats = SeedStats(exams_selected=len(dtos), media_referenced=len(media_keys))

    if not skip_media and media_keys:
        media_index = build_local_media_index(staging_dir)
        supa_url = env_vals.get("SUPABASE_URL", "")
        svc_key = env_vals.get("SUPABASE_SERVICE_ROLE_KEY", "")
        if not dry_run and (not supa_url or not svc_key):
            raise RuntimeError("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY")
        up, fail = upload_media_files(media_keys, media_index, supa_url, svc_key, dry_run=dry_run)
        stats.media_uploaded = up
        stats.media_failed = fail

    if not skip_db and dtos:
        supa_url = env_vals.get("SUPABASE_URL", "")
        svc_key = env_vals.get("SUPABASE_SERVICE_ROLE_KEY", "")
        if not dry_run and (not supa_url or not svc_key):
            raise RuntimeError("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY")
        p_cnt, s_cnt, q_cnt = seed_postgres(dtos, supa_url, svc_key, dry_run=dry_run)
        stats.papers_upserted = p_cnt
        stats.sections_upserted = s_cnt
        stats.questions_upserted = q_cnt

    return stats


def main() -> int:
    """CLI entrypoint."""
    parser = argparse.ArgumentParser(description="Upload TOEIC media & seed Supabase.")
    parser.add_argument("--staging-dir", type=Path, default=DEFAULT_STAGING_DIR)
    parser.add_argument("--env-file", type=Path, default=DEFAULT_ENV_PATH)
    parser.add_argument("--exams", nargs="*", help="Exam IDs (e.g. ets2024_test01)")
    parser.add_argument("--all", action="store_true", help="Seed all 30 exams")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--skip-media", action="store_true")
    parser.add_argument("--skip-db", action="store_true")
    args = parser.parse_args()

    exam_ids = None if args.all else (args.exams or ["ets2024_test01"])
    stats = run_seed(
        staging_dir=args.staging_dir,
        exam_ids=exam_ids,
        env_path=args.env_file,
        dry_run=args.dry_run,
        skip_media=args.skip_media,
        skip_db=args.skip_db,
    )
    print(json.dumps(asdict(stats), indent=2))
    return 1 if stats.media_failed > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
