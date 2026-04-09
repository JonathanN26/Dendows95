#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

require_root "$@"
require_cmd apt-get

export DEBIAN_FRONTEND=noninteractive

log "Installing host dependencies for Dendows95 image builds"
apt-get update
apt-get install -y --no-install-recommends \
  debian-archive-keyring \
  debootstrap \
  gdisk \
  grub-common \
  grub2-common \
  grub-pc-bin \
  mtools \
  ovmf \
  parted \
  qemu-utils \
  rsync \
  squashfs-tools \
  systemd-container

require_cmd grub-install

log "Host dependency installation finished"
