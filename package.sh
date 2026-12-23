#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-v1.0.1}"
OUT_DIR="$ROOT_DIR/dist"
ZIP_NAME="Need-for-Speed-Underground-PortMaster-${VERSION}-R36S-ArchR.zip"

# Safety check: refuse to package if copyrighted game data is present in gamedata/
NON_GITKEEP=$(find "$ROOT_DIR/portmaster/nfsug1/gamedata" -mindepth 1 ! -name '.gitkeep' | head -n 1 || true)
if [ -n "$NON_GITKEEP" ]; then
  echo "ERROR: portmaster/nfsug1/gamedata is not empty ($NON_GITKEEP). Refusing to package game files!" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR/$ZIP_NAME" "$OUT_DIR/$ZIP_NAME.sha256"

(
  cd "$ROOT_DIR/portmaster"
  zip -r -9 "$OUT_DIR/$ZIP_NAME" \
    "Need for Speed Underground.sh" \
    "Need for Speed Underground.png" \
    "nfsug1" \
    -x "nfsug1/gamedata/*" \
    -x "nfsug1/gles_programs.bin" \
    -x "nfsug1/registry.txt" \
    -x "nfsug1/*.log" \
    -x "nfsug1/log*.txt" \
    -x "nfsug1/.run.lock" \
    -x "nfsug1/.swapfile" \
    -x "nfsug1/bench_frames.csv"
)

(
  cd "$OUT_DIR"
  sha256sum "$ZIP_NAME" > "${ZIP_NAME}.sha256"
  cat "${ZIP_NAME}.sha256"
  ls -lh "$ZIP_NAME"
)
