# Release Guide

Use GitHub for the source repository and GitHub Releases for appliance distribution.

## Recommended release assets
- `Dendows95.ova`
- `SHA256SUMS`
- optional fallback assets:
  - `Dendows95.ovf`
  - `Dendows95-disk1.vmdk`

Do not commit VM artifacts into the git repository. Keep them in `dist/` locally and upload them to a tagged GitHub Release.

## Release checklist
1. Confirm the working tree is in the state you intend to ship.
2. Run `.\Build-Dendows95.cmd` on Windows or `sudo ./scripts/build-vmware.sh` on Linux.
3. Confirm `dist/` contains:
   - `Dendows95.ova`
   - `Dendows95.ovf`
   - `Dendows95-disk1.vmdk`
   - `SHA256SUMS`
4. Import the newly built `Dendows95.ova` into VMware.
5. Verify first boot reaches the graphical desktop without manual repair.
6. Reboot the VM once and confirm it returns to the graphical desktop again.
7. Test the basic appliance flow:
   - desktop icons render
   - Dendo Explorer opens
   - Shut Down Dendows dialog works
   - sound path works if enabled in VMware
8. Verify checksums locally:
   - Windows: `Get-FileHash .\dist\Dendows95.ova -Algorithm SHA256`
   - Linux: `sha256sum dist/Dendows95.ova`
9. Create or update a git tag such as `v0.1.0`.
10. Create a GitHub Release from that tag.
11. Upload the release assets.
12. Paste the release notes and publish.

## Release notes template
```md
## Dendows95 vX.Y.Z

### Highlights
- Short summary of what changed
- Short summary of what changed

### Download
- `Dendows95.ova`: import directly into VMware Workstation / Player
- `SHA256SUMS`: checksums for release verification

### Requirements
- VMware Workstation or VMware Player
- BIOS boot mode
- Recommended: 2 GB RAM, 2 vCPU

### Import
1. Download `Dendows95.ova`
2. In VMware, use `File -> Open`
3. Select the OVA and import it
4. Boot the VM

### Known issues
- Add any known limitations here

### Checksums
- Refer to `SHA256SUMS`
```

## Repository structure for distribution
- source code and docs live in the repository
- appliance binaries live in GitHub Releases
- `dist/.gitkeep` is the only tracked file in `dist/`

## Optional mirrors
If release downloads become too large or too frequent for your preferred hosting workflow:
- keep GitHub Releases as the canonical release page
- mirror the `.ova` on a large-file host or archive
- keep `SHA256SUMS` identical across all mirrors

