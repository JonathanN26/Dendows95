#!/usr/bin/env bash
set -euo pipefail

die() {
  printf '[dendows95][error] %s\n' "$*" >&2
  exit 1
}

require_symlink_target() {
  local path="$1"
  local expected="$2"
  local actual

  if [[ ! -L "$path" ]]; then
    die "Expected symlink: $path"
  fi

  actual="$(readlink "$path")"
  if [[ "$actual" != "$expected" ]]; then
    die "Unexpected symlink target for $path: $actual (expected $expected)"
  fi
}

require_owner_mode() {
  local path="$1"
  local expected_owner="$2"
  local expected_group="$3"
  local expected_mode="$4"
  local actual

  actual="$(stat -c '%U:%G %a' "$path")"
  if [[ "$actual" != "$expected_owner:$expected_group $expected_mode" ]]; then
    die "Unexpected ownership or mode for $path: $actual (expected $expected_owner:$expected_group $expected_mode)"
  fi
}

require_file_contains() {
  local path="$1"
  local pattern="$2"
  if ! grep -Fqx "$pattern" "$path"; then
    die "Missing expected line in $path: $pattern"
  fi
}

require_symlink_target /etc/systemd/system/default.target /lib/systemd/system/graphical.target
require_symlink_target /etc/systemd/system/display-manager.service /lib/systemd/system/lightdm.service
require_symlink_target /etc/systemd/system/graphical.target.wants/lightdm.service /lib/systemd/system/lightdm.service

require_owner_mode /etc/sudoers.d root root 755
require_owner_mode /etc/sudoers.d/dendows95 root root 440
require_owner_mode /tmp root root 1777
require_owner_mode /var/tmp root root 1777
require_owner_mode /var/log/lightdm root root 755
require_owner_mode /var/cache/lightdm root root 755
require_owner_mode /var/lib/lightdm lightdm lightdm 755
require_owner_mode /var/lib/lightdm/data lightdm lightdm 755

if ! getent passwd dendo >/dev/null 2>&1; then
  die 'Missing dendo user'
fi

require_owner_mode /home/dendo dendo dendo 755

if [[ "$(dpkg-query -W -f='${Status}' accountsservice 2>/dev/null || true)" != 'install ok installed' ]]; then
  die 'accountsservice package is not installed'
fi

if [[ ! -f /usr/share/dbus-1/system-services/org.freedesktop.Accounts.service ]] && [[ ! -f /lib/systemd/system/accounts-daemon.service ]]; then
  die 'accountsservice activation/service files are missing'
fi

if [[ -e /var/lib/dendows95/disable-gui ]]; then
  die 'GUI lock file should not exist in the built image'
fi

require_file_contains /etc/lightdm/lightdm.conf.d/20-dendows95.conf 'autologin-user=dendo'
require_file_contains /etc/lightdm/lightdm.conf.d/20-dendows95.conf 'autologin-session=dendows95'
require_file_contains /etc/lightdm/lightdm.conf.d/20-dendows95.conf 'user-session=dendows95'
require_file_contains /etc/fstab 'LABEL=dendows95-root / ext4 defaults,errors=remount-ro 0 1'

if [[ ! -x /usr/local/bin/dendo-session ]]; then
  die 'Missing executable session launcher: /usr/local/bin/dendo-session'
fi

printf '[dendows95] Root filesystem validation passed\n'
