#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

require_root "$@"
require_cmd awk basename blkid chroot cp date debootstrap grub-install install losetup mkfs.ext4 mount mountpoint qemu-img rsync sfdisk sha256sum stat tar truncate umount

RELEASE="${RELEASE:-bookworm}"
ARCH="${ARCH:-amd64}"
MIRROR="${MIRROR:-http://deb.debian.org/debian}"
VM_NAME="${VM_NAME:-Dendows95}"
HOSTNAME_VALUE="${HOSTNAME:-dendows95}"
DISK_SIZE_GB="${DISK_SIZE_GB:-16}"
MEMORY_MB="${MEMORY_MB:-2048}"
CPU_COUNT="${CPU_COUNT:-2}"
BUILD_DIR="${BUILD_DIR:-$PROJECT_ROOT/build}"
ROOTFS_DIR="$BUILD_DIR/rootfs"
STAGING_DIR="$BUILD_DIR/staging"
DIST_DIR="${DIST_DIR:-$PROJECT_ROOT/dist}"
RAW_IMAGE="$STAGING_DIR/${VM_NAME}.raw"
VMDK_IMAGE="$DIST_DIR/${VM_NAME}-disk1.vmdk"
OVF_FILE="$DIST_DIR/${VM_NAME}.ovf"
OVA_FILE="$DIST_DIR/${VM_NAME}.ova"

LOOPDEV=""

cleanup() {
  set +e
  for target in dev/pts dev proc sys; do
    if mountpoint -q "$ROOTFS_DIR/$target"; then
      umount -lf "$ROOTFS_DIR/$target"
    fi
  done
  if mountpoint -q "$ROOTFS_DIR"; then
    umount -lf "$ROOTFS_DIR"
  fi
  if [[ -n "$LOOPDEV" ]]; then
    losetup -d "$LOOPDEV" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

log "Preparing workspace"
rm -rf "$ROOTFS_DIR" "$STAGING_DIR"
mkdir -p "$ROOTFS_DIR" "$STAGING_DIR" "$DIST_DIR"
rm -f "$VMDK_IMAGE" "$OVF_FILE" "$DIST_DIR/${VM_NAME}.mf" "$OVA_FILE" "$DIST_DIR/SHA256SUMS"

log "Creating ${DISK_SIZE_GB}GB raw disk image"
truncate -s "${DISK_SIZE_GB}G" "$RAW_IMAGE"
printf ',,L,*\n' | sfdisk "$RAW_IMAGE" >/dev/null
LOOPDEV="$(losetup --find --show --partscan "$RAW_IMAGE")"
ROOT_PART="${LOOPDEV}p1"
if command -v partprobe >/dev/null 2>&1; then
  partprobe "$LOOPDEV" || true
fi
mkfs.ext4 -F -L dendows95-root "$ROOT_PART" >/dev/null
mount "$ROOT_PART" "$ROOTFS_DIR"

log "Bootstrapping Debian $RELEASE ($ARCH)"
debootstrap --arch="$ARCH" --components=main,contrib,non-free-firmware "$RELEASE" "$ROOTFS_DIR" "$MIRROR"

log "Applying Dendows95 overlay"
rsync -a --chown=root:root "$PROJECT_ROOT/overlay/" "$ROOTFS_DIR/"
install -m 0755 "$SCRIPT_DIR/configure-rootfs.sh" "$ROOTFS_DIR/tmp/configure-rootfs.sh"
install -m 0755 "$SCRIPT_DIR/validate-rootfs.sh" "$ROOTFS_DIR/tmp/validate-rootfs.sh"

mount --bind /dev "$ROOTFS_DIR/dev"
mount --bind /dev/pts "$ROOTFS_DIR/dev/pts"
mount -t proc proc "$ROOTFS_DIR/proc"
mount -t sysfs sys "$ROOTFS_DIR/sys"

log "Installing packages and configuring root filesystem"
chroot "$ROOTFS_DIR" env \
  DEBIAN_FRONTEND=noninteractive \
  HOSTNAME="$HOSTNAME_VALUE" \
  bash /tmp/configure-rootfs.sh
rm -f "$ROOTFS_DIR/tmp/configure-rootfs.sh"

log "Validating root filesystem"
chroot "$ROOTFS_DIR" bash /tmp/validate-rootfs.sh
rm -f "$ROOTFS_DIR/tmp/validate-rootfs.sh"

echo "$HOSTNAME_VALUE" > "$ROOTFS_DIR/etc/hostname"

log "Installing GRUB bootloader"
grub-install --target=i386-pc --boot-directory="$ROOTFS_DIR/boot" "$LOOPDEV"
chroot "$ROOTFS_DIR" update-grub

log "Finalizing raw image"
for target in dev/pts dev proc sys; do
  umount -lf "$ROOTFS_DIR/$target"
done
umount -lf "$ROOTFS_DIR"
losetup -d "$LOOPDEV"
LOOPDEV=""

log "Converting raw image to streamOptimized VMDK"
qemu-img convert -f raw -O vmdk -o adapter_type=ide,subformat=streamOptimized,compat6 "$RAW_IMAGE" "$VMDK_IMAGE"

DISK_CAPACITY_MB="$(( DISK_SIZE_GB * 1024 ))"
log "Generating OVF descriptor"
"$SCRIPT_DIR/make-ovf.sh" "$VM_NAME" "$OVF_FILE" "$VMDK_IMAGE" "$DISK_CAPACITY_MB" "$MEMORY_MB" "$CPU_COUNT" "Debian GNU/Linux ($RELEASE)"

log "Writing OVA bundle"
(
  cd "$DIST_DIR"
  tar --format=ustar -cvf "$(basename "$OVA_FILE")" "$(basename "$OVF_FILE")" "$(basename "$VMDK_IMAGE")" >/dev/null
  sha256sum "$(basename "$VMDK_IMAGE")" "$(basename "$OVF_FILE")" "$(basename "$OVA_FILE")" > SHA256SUMS
)

log "Dendows95 appliance artifacts written to $DIST_DIR"
