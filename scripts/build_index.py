#!/usr/bin/env python3
"""Regenerate the top-level ``index.json`` for the Caelestia plugin store.

The index is the machine-readable registry consumed by programs that ingest
the store (see ``docs/ingestion-contract.md``). CI runs this after every merge
to ``main`` so the committed index never drifts from the plugin folders.

Usage:
    python scripts/build_index.py
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import validate  # noqa: E402

INDEX_PATH = validate.REPO_ROOT / "index.json"
CODEOWNERS_PATH = validate.REPO_ROOT / "CODEOWNERS"
HANDLE = re.compile(r"[a-z0-9][a-z0-9-]*")


def maintainers():
    """Handles that own the store, read from CODEOWNERS so there is one list to edit."""
    if not CODEOWNERS_PATH.is_file():
        return []
    text = CODEOWNERS_PATH.read_text(encoding="utf-8")
    handles = set()
    for owner in re.findall(r"@([A-Za-z0-9-]+)", text):
        if HANDLE.fullmatch(owner.lower()):
            handles.add(owner.lower())
    return sorted(handles)


def author_handle(meta):
    """The author's GitHub handle, or "" when the manifest only carries a display name."""
    author = meta.get("author")
    if isinstance(author, str):
        candidate = author
    elif isinstance(author, dict):
        url = author.get("url") or ""
        match = re.search(r"github\.com/([A-Za-z0-9-]+)", url)
        candidate = match.group(1) if match else (author.get("name") or "")
    else:
        candidate = ""
    candidate = candidate.strip().lower()
    return candidate if HANDLE.fullmatch(candidate) else ""


def updated(relative_path):
    """Date of the last commit that touched a plugin folder, or "" without git history."""
    try:
        result = subprocess.run(
            ["git", "log", "-1", "--format=%cI", "--", relative_path],
            capture_output=True,
            text=True,
            cwd=validate.REPO_ROOT,
        )
    except OSError:
        return ""
    if result.returncode != 0:
        return ""
    return result.stdout.strip()


def build():
    schema = validate.load_json(validate.SCHEMA_PATH)
    owners = maintainers()
    entries = []
    for plugin_dir in validate.iter_plugin_dirs():
        metadata_path = plugin_dir / "metadata.json"
        if not metadata_path.is_file():
            print(f"error: {plugin_dir.name}: missing metadata.json", file=sys.stderr)
            return 1
        meta = validate.load_json(metadata_path)
        validate.validate(
            instance=meta, schema=schema, format_checker=validate.FormatChecker()
        )
        entry = {"id": meta["id"], "path": f"plugins/{plugin_dir.name}"}
        entry.update(meta)
        entry["official"] = author_handle(meta) in owners
        dated = updated(entry["path"])
        if dated != "":
            entry["updated"] = dated
        entries.append(entry)

    entries.sort(key=lambda entry: entry["id"])
    index = {
        "format": "caelestia-plugin-index",
        "version": 1,
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "maintainers": owners,
        "plugins": entries,
    }
    INDEX_PATH.write_text(
        json.dumps(index, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"wrote {INDEX_PATH} ({len(entries)} plugin(s))")
    return 0


if __name__ == "__main__":
    sys.exit(build())
