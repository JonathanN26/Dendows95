#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="${SRC_DIR:?SRC_DIR is required}"
DEST_DIR="${DEST_DIR:?DEST_DIR is required}"

if [[ ! -d "$SRC_DIR" ]]; then
  printf '[dendows95][error] Missing artifact directory: %s\n' "$SRC_DIR" >&2
  exit 1
fi

install -d -m 0755 "$DEST_DIR"
rsync -a "$SRC_DIR/" "$DEST_DIR/"
