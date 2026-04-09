# Dendows 95

Dendows 95 is a VMware-first retro desktop appliance that recreates the interaction model and visual cadence of a Windows 95-era operating system on top of a minimal Debian Linux base.

The project is designed around three priorities:
- reliability over novelty
- low resource usage
- deterministic packaging for VMware and similar hypervisors

## What ships
- a scripted image build pipeline in `scripts/`
- a root filesystem overlay in `overlay/`
- VMware packaging and operator documentation in `docs/`
- local artifact output in `dist/`

## Core stack
- Debian stable base image created with `debootstrap`
- BIOS boot with GRUB
- `LightDM` autologin into a custom `Dendows 95` session
- `IceWM` plus `pcmanfm --desktop` for a lightweight shell
- branded `Dendo*` launchers wrapping stable Linux applications

## Quick start on Windows
1. Install WSL with an Ubuntu or Debian distro if you do not already have one.
2. Run `.\Install-Dendows95-HostDeps.cmd` from Windows.
3. Run `.\Build-Dendows95.cmd` from Windows.
4. Import `dist\Dendows95.ova` into VMware or attach `dist\Dendows95-disk1.vmdk` to a new VM.

The Windows wrapper builds the Linux root filesystem inside WSL-native storage and then copies the finished artifacts back into `dist\`.

## Download and install
For other users, the intended distribution path is:
1. download `Dendows95.ova` from a GitHub Release
2. optionally verify it with `SHA256SUMS`
3. import it into VMware Workstation or Player
4. boot the VM

Recommended VM profile:
- BIOS firmware
- 2 GB RAM
- 2 vCPU
- audio enabled

If OVA import is not available, attach `Dendows95-disk1.vmdk` to a new VMware VM as the primary IDE disk.

## Sharing Dendows95
Use the repository for source code and GitHub Releases for appliance binaries.

Recommended release assets:
- `Dendows95.ova`
- `SHA256SUMS`
- optional fallback assets:
  - `Dendows95.ovf`
  - `Dendows95-disk1.vmdk`

Do not commit built VM artifacts into git. Keep `dist/` local and publish the final appliance files as release assets instead.

## Alternate Linux path
- `sudo ./scripts/install-host-deps.sh`
- `sudo ./scripts/build-vmware.sh`

## Documentation
- [BUILD](docs/BUILD.md)
- [VMWARE](docs/VMWARE.md)
- [HARDWARE](docs/HARDWARE.md)
- [APPS](docs/APPS.md)
- [RELEASE](docs/RELEASE.md)
