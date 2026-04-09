#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[dendows95] %s\n' "$*"
}

warn() {
  printf '[dendows95][warn] %s\n' "$*" >&2
}

die() {
  printf '[dendows95][error] %s\n' "$*" >&2
  exit 1
}

require_cmd() {
  local cmd
  for cmd in "$@"; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing required command: $cmd"
  done
}

require_root() {
  if (( EUID != 0 )); then
    exec sudo --preserve-env=RELEASE,ARCH,MIRROR,HOSTNAME,VM_NAME,DISK_SIZE_GB,MEMORY_MB,CPU_COUNT,BUILD_DIR,DIST_DIR "$0" "$@"
  fi
}
