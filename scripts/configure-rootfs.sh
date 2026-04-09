#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C

GUEST_HOSTNAME="${HOSTNAME:-dendows95}"

pick_package() {
  local pkg
  for pkg in "$@"; do
    if apt-cache show "$pkg" >/dev/null 2>&1; then
      printf '%s\n' "$pkg"
      return 0
    fi
  done
  return 1
}

WRITER_PACKAGE="$(pick_package abiword calligrawords libreoffice-writer)"

BASE_PACKAGES=(
  linux-image-amd64
  systemd-sysv
  grub-pc
  grub-common
  accountsservice
  lightdm
  xorg
  xinit
  icewm
  pcmanfm
  mousepad
  mtpaint
  galculator
  xterm
  mpv
  alsa-utils
  zenity
  gnome-mines
  aisleriot
  x11-apps
  x11-xserver-utils
  xdg-utils
  dbus-x11
  fonts-liberation
  adwaita-icon-theme
  hicolor-icon-theme
  locales
  sudo
  psmisc
  shared-mime-info
  desktop-file-utils
  file
)

apt-get update
apt-get install -y --no-install-recommends "${BASE_PACKAGES[@]}" "$WRITER_PACKAGE"

ln -sf /usr/share/zoneinfo/Etc/UTC /etc/localtime
printf 'Etc/UTC\n' > /etc/timezone

echo 'en_US.UTF-8 UTF-8' > /etc/locale.gen
locale-gen
update-locale LANG=en_US.UTF-8

echo "$GUEST_HOSTNAME" > /etc/hostname
cat > /etc/hosts <<HOSTS
127.0.0.1 localhost
127.0.1.1 $GUEST_HOSTNAME

::1 localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
HOSTS

cat > /etc/fstab <<'FSTAB'
LABEL=dendows95-root / ext4 defaults,errors=remount-ro 0 1
FSTAB

if ! id -u dendo >/dev/null 2>&1; then
  useradd -m -s /bin/bash dendo
fi
passwd -d dendo >/dev/null 2>&1 || true
usermod -aG audio,video,cdrom,plugdev dendo
install -d -m 0755 -o root -g root /var/lib/dendows95
chown -R dendo:dendo /home/dendo
chown root:root /etc/sudoers.d
chown root:root /etc/sudoers.d/dendows95
chmod 0755 /etc/sudoers.d
chmod 0440 /etc/sudoers.d/dendows95
rm -f /var/lib/dendows95/disable-gui

chmod 1777 /tmp /var/tmp
install -d -m 0755 -o root -g root /var/log/lightdm /var/cache/lightdm
install -d -m 0755 -o lightdm -g lightdm /var/lib/lightdm /var/lib/lightdm/data

cat > /usr/share/xsessions/dendows95.desktop <<'SESSION'
[Desktop Entry]
Name=Dendows 95
Comment=Dendows 95 IceWM desktop session
Exec=/usr/local/bin/dendo-session
Type=Application
DesktopNames=Dendows95
SESSION

install -d -m 0755 /etc/systemd/system /etc/systemd/system/graphical.target.wants
ln -snf /lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
ln -snf /lib/systemd/system/lightdm.service /etc/systemd/system/graphical.target.wants/lightdm.service
ln -snf /lib/systemd/system/graphical.target /etc/systemd/system/default.target

truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id
ln -s /etc/machine-id /var/lib/dbus/machine-id

apt-get clean
rm -rf /var/lib/apt/lists/*
