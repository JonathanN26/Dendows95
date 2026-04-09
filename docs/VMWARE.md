# VMware Guide

## Primary import path: OVA
1. Open VMware Workstation or VMware Player.
2. Choose `File` -> `Open` and select `dist/Dendows95.ova`.
3. Import the appliance.
4. Confirm the VM uses BIOS firmware and an IDE-backed primary disk.
5. Power on the VM.

## Alternate import path: attach the VMDK
1. Create a new custom virtual machine.
2. Choose `Linux` and a generic `Debian 12/64-bit` style guest profile if available.
3. Use BIOS firmware, not UEFI.
4. Attach `dist/Dendows95-disk1.vmdk` as the primary disk.
5. Configure memory, CPU, display, and audio according to [HARDWARE](HARDWARE.md).
6. Power on the VM.

## Recommended VMware settings
- firmware: BIOS
- disk controller: IDE for direct compatibility with the packaged OVF/VMDK
- memory: 2 GB recommended, 1 GB minimum
- vCPUs: 2 recommended, 1 minimum
- video memory: 128 MB
- display resolution target: `1280x1024`
- sound card: enabled
- network adapter: NAT or bridged, though the appliance is offline-first in v1

## First boot behavior
- The system boots straight into the `dendo` desktop session.
- The shell is built from `IceWM` and `pcmanfm --desktop`.
- Desktop icons expose `Dendo My Computer`, `Dendo Recycle Bin`, `Dendo Explorer`, `Dendo Run`, `Dendo Control Panel`, and shutdown.

## Shutdown and restart
Use `Shut Down Dendows` from the desktop or start menu. The wrapper delegates to a restricted root helper rather than granting a broad shell privilege.

## Snapshot and reset workflow
- Take a clean snapshot immediately after the first successful boot.
- Use additional snapshots before modifying apps, settings, or the shell.
- If you want to discard guest-side changes entirely, revert to your clean VMware snapshot.

## Troubleshooting
- Black screen after boot:
  - switch to `Ctrl+Alt+F1`
  - collect status with `sudo /usr/local/lib/dendows95/report-gui-status`
  - if needed, re-enable GUI mode with `/usr/local/lib/dendows95/enable-gui-mode`
- No audio:
  - verify the VMware virtual sound card is enabled
  - open `Dendo Volume Control` and inspect ALSA levels
- `Dendo CD Player` reports no media:
  - attach an ISO or virtual optical device to the VM first
