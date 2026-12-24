#!/usr/bin/env bash
# Installs the pinned Godot and its web export templates on Linux: tools/install_godot.sh <folder>
# The folder keeps everything, so a cached copy only needs linking.
set -euo pipefail

VERSION=4.8
ENGINE_SHA512=3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b
TEMPLATES_SHA512=1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307

folder=${1:?Usage: tools/install_godot.sh <folder>}
release=https://github.com/godotengine/godot/releases/download/$VERSION-stable
templates=${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates

if [ ! -x "$folder/godot" ]; then
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  curl -fsSL --retry 3 -o "$work/engine.zip" "$release/Godot_v$VERSION-stable_linux.x86_64.zip"
  curl -fsSL --retry 3 -o "$work/templates.zip" "$release/Godot_v$VERSION-stable_export_templates.tpz"
  sha512sum --check --quiet <<<"$ENGINE_SHA512  $work/engine.zip
$TEMPLATES_SHA512  $work/templates.zip"
  mkdir -p "$folder/templates"
  # Python unpacks these because the build needs it anyway, and not every build machine has unzip.
  python3 - "$work" "$folder" <<'PYTHON'
import shutil, sys, zipfile
from pathlib import Path

work, folder = map(Path, sys.argv[1:])

def unpack(archive, name, target):
    with archive.open(name) as source, open(target, "wb") as copy:
        shutil.copyfileobj(source, copy)

with zipfile.ZipFile(work / "templates.zip") as archive:
    for name in archive.namelist():
        if name.startswith("templates/web_nothreads_") or name == "templates/version.txt":
            unpack(archive, name, folder / name)
with zipfile.ZipFile(work / "engine.zip") as archive:
    name = next(name for name in archive.namelist() if name.endswith("_linux.x86_64"))
    unpack(archive, name, work / "godot")
PYTHON
  chmod +x "$work/godot"
  mv "$work/godot" "$folder/godot"
fi

mkdir -p "$templates"
ln -sfn "$(realpath "$folder")/templates" "$templates/$VERSION.stable"
"$folder/godot" --version
