# Hardware Recommendations

## Minimum
- 1 vCPU
- 1 GB RAM
- 10 GB virtual disk
- 1024x768 display
- virtual audio enabled

## Recommended
- 2 vCPU
- 2 GB RAM
- 16 GB virtual disk
- 128 MB video memory
- 1280x1024 display
- virtual audio enabled

## Rationale
- `IceWM`, `pcmanfm`, and the bundled utility stack run comfortably within 1 GB RAM, but 2 GB gives noticeably better headroom for richer apps like the word processor, solitaire, and media playback.
- 16 GB keeps enough free space for user files, recordings, paint documents, and package-level maintenance without pressuring the filesystem.
- The larger video memory setting improves compatibility with VMware display scaling and larger resolutions.

## Secondary hypervisors
The packaged target is VMware, but the VMDK should also be usable in:
- VirtualBox
- QEMU
- other hypervisors that accept stream-optimized VMDK images

When using a non-VMware hypervisor, keep BIOS boot and IDE disk attachment unless you intentionally change the image packaging pipeline.
