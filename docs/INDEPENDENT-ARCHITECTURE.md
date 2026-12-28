# LumenOS — Independent Distribution Architecture

**Status:** design baseline; implementation has not yet produced a bootable independent system.

## Product direction

LumenOS is intended to become an independently buildable and maintainable x86_64 Linux distribution. The existing Kubuntu remix is a prototype and visual reference, not the technical foundation of the final system.

Preserve the existing Liquid Glass identity:
- Near-black surfaces and backgrounds.
- Restrained warm-gold accents and edge highlights.
- Translucency and blur only where they preserve readability.
- Rounded geometry, consistent spacing, clear typography and accessible contrast.
- KDE Plasma 6 and Qt 6/QML as the initial desktop target.

## System layers

1. **Build host and cross-toolchain** — reproducible build environment, pinned source versions, checksums and build manifests.
2. **Lumen base system** — target triplet x86_64, Linux kernel, libc, compiler runtime, shell, core utilities, init/service manager, userspace and essential system libraries.
3. **Hardware enablement** — UEFI boot, AMDGPU kernel support, Mesa, firmware, networking, audio, Bluetooth, storage and power management.
4. **Native package system** — select one mature package format and resolver before shipping. Initial evaluation favors RPM/libdnf5 because it provides a mature dependency model; this is a decision gate, not an implemented choice. Do not invent a package format in the bootstrap phase.
5. **Desktop platform** — Wayland, Mesa, Qt 6, KDE Frameworks and Plasma 6, followed by Lumen theme and companion applications.
6. **Application compatibility** — Flatpak/Flathub as the primary cross-distribution GUI app path; AppImage as an additional option; Distrobox/Podman for selected distro-specific tools. Do not promise direct installation of arbitrary .deb packages.
7. **Distribution services** — signed repositories, metadata, update policy, release channels, package signing keys and security response.
8. **Installer and image pipeline** — reproducible root filesystem, UEFI/GPT live image, Calamares evaluation, safe manual partitioning and install tests.

## Bootstrap strategy

Use Linux From Scratch (LFS) and Beyond Linux From Scratch (BLFS) as engineering references, not as a binary distribution base. Build in stages:
- Establish a pinned source manifest and isolated build environment.
- Build a temporary cross-toolchain.
- Build a minimal target root filesystem and make it self-hosting.
- Add kernel, init, bootloader and basic userspace.
- Prove boot in QEMU before introducing a graphical stack.
- Add graphics stack and KDE only after the base is reproducible.
- Integrate the existing Lumen desktop assets after Plasma is stable.

The first milestone is a minimal bootable system, not a desktop ISO.

## Explicit non-goals for the first milestone

- Writing a new kernel.
- Creating a novel package format or dependency solver.
- Replacing systemd before a working baseline exists.
- Installing onto a developer's physical disk.
- Claiming arbitrary Debian or Fedora binary compatibility.

## Repository boundaries

- `desktop/` and `config/`: preserve and evolve the existing Lumen UI and Liquid Glass assets.
- `toolchain/`: pinned toolchain definitions and build helpers.
- `system/`: base-system manifests and root filesystem assembly.
- `kernel/`: kernel configuration, patches and build scripts.
- `packages/`: native package recipes and repository metadata tooling.
- `installer/`: installer configuration and install-time scripts.
- `image/`: live image and ISO assembly.
- `tests/`: QEMU boot and system acceptance tests.
- `docs/`: architecture, compatibility, release and safety decisions.

No directory placeholder is a claim that its subsystem already works.


## Fedora preview implementation

The first transition image is composed with Fedora's maintained KIWI image descriptions using the `KDE-Desktop-Live` profile. The legacy `config/packages/base.txt` is explicitly deprecated and must not be used for Fedora builds; the Fedora package target list is `config/packages/fedora45.txt`. The build creates a local RPM-MD repository and adds the native `lumen-desktop` RPM to the image. The Lumen KDE color scheme uses near-black surfaces and restrained warm gold accents. Full theme activation and live-session validation remain separate acceptance gates.
