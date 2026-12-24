#!/usr/bin/env python3
"""Exports the Godot game as an offline web app: python3 tools/build_web.py [output folder]"""

import gzip
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_MEGABYTES = 20


def godot(*arguments):
    subprocess.run(["godot", "--headless", "--path", ROOT / "project", *arguments], check=True)


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else ROOT / "dist").resolve()
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)

    godot("--import")
    godot("--export-release", "Web", out / "index.html")
    # The export can report success without writing the game, for example when its templates are missing.
    for name in ("index.html", "index.pck", "index.wasm"):
        if not (out / name).exists():
            sys.exit(f"The export did not write {name}")

    engine = out / "index.wasm"
    (out / "index.wasm.gz").write_bytes(gzip.compress(engine.read_bytes(), 9, mtime=0))
    engine.unlink()

    shutil.copytree(ROOT / "web_template/icons", out / "icons")
    shutil.copy(ROOT / "web_template/manifest.webmanifest", out)
    shutil.copy(ROOT / "project/assets/fonts/jersey-10-license.txt", out)

    files = sorted(path for path in out.rglob("*") if path.is_file())
    version = hashlib.sha256()
    names = []
    for path in files:
        name = path.relative_to(out).as_posix()
        version.update(name.encode() + path.read_bytes())
        names.append("./" if name == "index.html" else f"./{name}")
    worker = (ROOT / "web_template/sw.js").read_text()
    worker = worker.replace("__VERSION__", version.hexdigest()[:10]).replace("__FILES__", json.dumps(names, indent=2))
    (out / "sw.js").write_text(worker)

    # The game used to live one folder down. Whoever saved that address is sent here.
    shutil.copytree(ROOT / "web_template/familiars", out / "familiars")
    # Without this page, Cloudflare answers every wrong address with the game's own page.
    shutil.copy(ROOT / "web_template/404.html", out)

    megabytes = sum(path.stat().st_size for path in out.rglob("*") if path.is_file()) / 1e6
    print(f"Built {out}: {megabytes:.1f} MB, version {version.hexdigest()[:10]}")
    if megabytes > MAX_MEGABYTES:
        sys.exit(f"That is over the {MAX_MEGABYTES} MB limit")


main()
