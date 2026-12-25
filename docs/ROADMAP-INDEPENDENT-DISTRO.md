# LumenOS Independent Distribution Roadmap

This roadmap separates design decisions from verified implementation. A stage is complete only when its acceptance checks pass and the evidence is recorded.

## Stage 0 — Protect and prepare

- Keep the current Kubuntu-based desktop prototype intact.
- Work on `rewrite/independent-linux-foundation`; do not replace `main` during the transition.
- Pin source versions, licenses, checksums and build inputs.
- Add CI linting and documentation checks.

**Exit criteria:** architecture and package strategy reviewed; reproducible build environment documented.

## Stage 1 — Minimal independent base

- Create a cross-toolchain following LFS principles.
- Build binutils, GCC, target libc and essential runtime components.
- Assemble a minimal root filesystem with shell, core utilities, init/service manager and device management.
- Define ownership, filesystem layout, users/groups and configuration defaults.

**Exit criteria:** root filesystem builds from declared sources and can compile a small test program for the target.

## Stage 2 — Kernel and boot

- Select and pin an upstream Linux kernel release.
- Maintain an explicit x86_64 kernel configuration.
- Enable UEFI, GPT, common storage, networking and AMDGPU support as appropriate.
- Integrate firmware as separately tracked, license-reviewed inputs.
- Build an EFI boot path and initramfs.

**Exit criteria:** QEMU boots the minimal system to a login or emergency shell; logs and kernel config are retained as CI artifacts.

## Stage 3 — Base services and updates

- Add network configuration, DNS, time synchronization, logging and user/session management.
- Evaluate systemd as the initial service manager.
- Define security updates, signing keys, repository metadata and rollback/recovery policy.

**Exit criteria:** clean boot, network connectivity, service restart and repeatable update test in an expendable VM.

## Stage 4 — Native packaging

- Compare RPM/libdnf5 and other mature package systems against the bootstrap requirements.
- Choose one native package format and resolver; document ABI policy and package naming.
- Build signed repository metadata and a minimal package set.

**Exit criteria:** install, upgrade, remove and verify a package in a clean VM; dependency failures are handled safely.

## Stage 5 — Graphics and Plasma

- Bring up kernel graphics, firmware and Mesa.
- Add Wayland, Qt 6, KDE Frameworks and Plasma 6.
- Tune memory use for modest systems; keep optional services lean.
- Integrate the Lumen Liquid Glass black-and-gold theme, wallpaper, icons and desktop companion.

**Exit criteria:** Plasma session starts in QEMU, core settings work, and visual regression screenshots are reviewed.

## Stage 6 — Applications and store

- Enable Flatpak with Flathub as the primary universal application channel.
- Evaluate AppImage support and Distrobox/Podman integration.
- Build a Lumen-branded software center only after the underlying package operations are reliable.

**Exit criteria:** install, launch, update and remove representative apps; permissions and sandbox behavior are documented.

## Stage 7 — Installer and ISO

- Build a live root filesystem and UEFI/GPT ISO.
- Evaluate Calamares and create safe manual partitioning defaults.
- Detect existing EFI System Partitions without formatting them by default.
- Clearly distinguish install alongside, manual partitioning and destructive erase options.

**Exit criteria:** install to a disposable QEMU disk, reboot, update and recover from a failed install test. No physical-disk test before this gate.

## Stage 8 — Hardware validation and preview

- Test AMD integrated graphics, audio, Wi-Fi/Ethernet, suspend/resume and display scaling.
- Measure idle RAM and boot time.
- Publish checksums, SBOM/source manifests, known issues and recovery instructions.

**Exit criteria:** repeatable VM acceptance suite and documented hardware test matrix.

## Resource constraints

The developer PC has approximately 8 GB RAM and a 4-core/8-thread Ryzen CPU with AMD integrated graphics. Large builds should run in CI or incrementally; do not require a local full rebuild. QEMU tests must use conservative memory and disk allocations.

## Release rule

No image is called installable or stable until the complete install, reboot, network, update and recovery acceptance path passes. Never use the developer's Windows/Mint/Fedora disks as an early test target.
