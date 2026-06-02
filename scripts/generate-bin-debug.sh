#!/usr/bin/env sh
set -eu

# Use the installed OpenSCAD binary from PATH.
if ! command -v openscad >/dev/null 2>&1; then
  echo "Error: openscad is not installed or not on PATH." 1>&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

OUTPUT=${1:-test.png}

openscad --hardwarnings \
  --view="axes,scales" \
  --camera="0,7.5,1.7,73.28,0,19.60,163.17" \
  --projection="ortho" \
  -o "$OUTPUT" \
  -D '$overlap=0.01' \
  ./opengrid-bin.scad
