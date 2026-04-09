# Build Guide

## Primary host: Windows
Dendows 95 now ships with Windows-native entrypoints. You start the build from `cmd.exe` or PowerShell, and the project uses WSL internally to run the Linux image-building steps as WSL root. That removes the need for you to manually run `sudo` on the command line.

## Windows requirements
- Windows 11 or a recent Windows 10 build with WSL enabled
- one installed WSL distro such as Ubuntu or Debian
- x86_64 CPU
- internet access for the first build so WSL can install Debian packages and bootstrap the guest filesystem
- at least 20 GB of free disk space during image creation

## Windows quick start
From the project root in PowerShell:

```powershell
.\Install-Dendows95-HostDeps.cmd
.\Build-Dendows95.cmd
```

Or call the PowerShell scripts directly:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-host-deps.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\build-vmware.ps1
```

Default output:
- `dist\Dendows95-disk1.vmdk`
- `dist\Dendows95.ovf`
- `dist\Dendows95.mf`
- `dist\Dendows95.ova`
- `dist\SHA256SUMS`

## Windows script behavior
- `Install-Dendows95-HostDeps.cmd` calls `scripts\install-host-deps.ps1`
- `Build-Dendows95.cmd` calls `scripts\build-vmware.ps1`
- the PowerShell wrappers choose a WSL distro, convert the project path to a WSL path, then invoke the Linux build scripts as WSL root with `wsl.exe -u root`
- the rootfs and raw-image build work happens in WSL-native storage under `/var/tmp/dendows95-build/...` by default
- finished artifacts are synchronized back to your Windows `dist\` folder
- the Linux implementation remains in `scripts/*.sh`, but Windows is now the primary operator entrypoint

## PowerShell parameters
`build-vmware.ps1` accepts these parameters:
- `-Distro`: explicit WSL distro name
- `-Release`: Debian release codename. Default: `bookworm`
- `-Arch`: target architecture. Default: `amd64`
- `-Mirror`: Debian mirror. Default: `http://deb.debian.org/debian`
- `-VmName`: artifact base name. Default: `Dendows95`
- `-Hostname`: guest hostname. Default: `dendows95`
- `-BuildDir`: optional WSL-native build directory override. Example: `/var/tmp/d95-build`
- `-DiskSizeGb`: raw disk size. Default: `16`
- `-MemoryMb`: OVF memory declaration. Default: `2048`
- `-CpuCount`: OVF CPU declaration. Default: `2`

Example:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-vmware.ps1 -Distro Ubuntu -DiskSizeGb 10 -MemoryMb 1024 -CpuCount 1
```

## Linux path
If you want to run the build entirely inside Linux, the original path still works:

```bash
cd Dendows95
sudo ./scripts/install-host-deps.sh
sudo ./scripts/build-vmware.sh
```

## Build stages
1. Create a raw disk image and a single BIOS bootable partition.
2. Format the root partition as `ext4`.
3. Bootstrap Debian with `debootstrap`.
4. Apply the Dendows 95 overlay.
5. Chroot into the rootfs and install the desktop, drivers, and bundled applications.
6. Install GRUB to the raw disk.
7. Convert the raw disk to a stream-optimized VMDK.
8. Validate the configured root filesystem before packaging.
9. Generate the OVF, OVA archive, and checksums.

## Notes on reliability
- The guest is configured for offline-first operation and ships without internet-facing apps.
- The session runs as the unprivileged `dendo` user.
- The build now fails hard if the guest boots to the wrong target, LightDM is not wired correctly, or the sudoers ownership is incorrect.

## Recovery inside the guest
If the graphical shell does not come up, boot to the console and run:

```bash
sudo /usr/local/lib/dendows95/report-gui-status
sudo /usr/local/lib/dendows95/enable-gui-mode
sudo /usr/local/lib/dendows95/power-action reboot
```
