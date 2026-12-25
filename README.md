# LumenOS

**A Fedora-based Linux distribution project with a KDE Plasma 6 desktop and a Liquid Glass identity.**

LumenOS is transitioning away from its original Kubuntu remaster. The current image pipeline is being rebuilt around Fedora's maintained KDE live kickstart and Fedora's Lorax `livemedia-creator`. This removes the Kubuntu/Ubuntu image as the source of the new preview.

> **Important status:** the Fedora-based compose pipeline and Kickstart are under active development. The preview is a Fedora-derived distribution build, not yet a fully independent Linux base. A from-scratch Lumen toolchain, root filesystem, package repositories and installer are future milestones. Do not install an unverified image on a physical disk.

## Product identity

- KDE Plasma 6 and Qt 6/QML.
- Liquid Glass surfaces: near-black backgrounds, restrained warm-gold accents, subtle translucency and readable contrast.
- AMDGPU + Mesa support through the Fedora kernel/userspace stack.
- Flatpak as the preferred GUI app delivery route.
- x86_64 UEFI as the first target.

The existing desktop and theme assets under `desktop/` and `config/` are being preserved and will be packaged for the Fedora base after the image compose is validated.

## Fedora-based ISO

The new build uses:

- Fedora 45 Everything boot media.
- Fedora's official KDE live Kickstart from the matching `f45` branch.
- Lorax `livemedia-creator` to compose a new LumenOS image.
- A LumenOS release identity and volume label in the generated image.
- SHA-256 output and an El Torito boot-image inspection.

The old Kubuntu remaster pipeline is no longer the intended ISO builder. The current compose is still a Fedora-derived preview: using Fedora packages and Fedora's kernel/userspace means LumenOS has not yet become an independently maintained base.

### Build in CI

Open the repository's GitHub Actions and run **Build LumenOS Fedora preview ISO** on the migration branch. A successful run publishes:

- `LumenOS-45-x86_64.iso`
- `LumenOS-45-x86_64.iso.sha256`
- ISO volume/boot metadata

Builds run in an isolated Fedora 45 Podman container on GitHub-hosted infrastructure. No commands in this workflow repartition or write to a developer's physical disks.

### Build locally on Fedora 45

Install the build dependencies in a disposable Fedora 45 build environment:

```bash
sudo dnf install lorax lorax-lmc-novirt pykickstart anaconda-tui livecd-tools \
  xorriso squashfs-tools qemu-img qemu-system-x86-core python3 rust cargo curl git
```

Then run:

```bash
cargo run --manifest-path tools/lumen-build/Cargo.toml -- check
sudo bash scripts/build-iso.sh
cargo run --manifest-path tools/lumen-build/Cargo.toml -- verify LumenOS-45-x86_64.iso
```

The compose script is pinned to Fedora 45 and x86_64. Review the upstream Fedora release and kickstart branch before changing either pin.

## Rust in LumenOS

Rust is the preferred language for new LumenOS-owned orchestration tools, system utilities, image validation and future package/store frontends where it is a good fit.

The entire OS cannot realistically or usefully be rewritten in Rust:
- The Linux kernel is upstream Linux (mostly C).
- KDE Plasma and Qt are established C++/Qt technologies.
- Drivers, Mesa, firmware and many core Linux interfaces already use mature C/C++ ecosystems.

The plan is to build a Rust-native Lumen tool layer around these stable foundations, not replace working upstream components without a technical reason.

## Repository map

- `desktop/` — Qt Quick desktop companion.
- `config/` — Liquid Glass Plasma theme, colors, wallpaper and icons.
- `image/lumen-live.ks` — LumenOS customization layered on Fedora's official KDE live Kickstart.
- `scripts/build-iso.sh` — Fedora 45 ISO compose entry point; no Kubuntu input.
- `tools/lumen-build/` — Rust CLI for build checks, compose orchestration and ISO verification.
- `toolchain/`, `system/`, `kernel/`, `packages/`, `installer/` — future independent-base workspaces.
- `docs/` — architecture, roadmap, compatibility and safety decisions.

## Migration roadmap

1. Build and validate the Fedora 45 preview ISO in CI.
2. Boot it in a disposable UEFI QEMU VM and verify that its OS identity, KDE session, network and boot path are LumenOS-branded.
3. Package the existing black-and-gold Liquid Glass assets for Fedora.
4. Define Lumen-owned RPM packaging, repositories, signing and update policy.
5. Replace more upstream defaults with Lumen-maintained components gradually.
6. Decide whether and when to bootstrap a fully independent root filesystem from pinned sources.

## Safety and release policy

- Keep migration work on `rewrite/independent-linux-foundation`; do not replace `main` before review.
- Test all early images in disposable QEMU virtual machines.
- Never choose a destructive install or partitioning path on a computer with important data.
- An image is not considered installable until UEFI boot, installation to a disposable virtual disk, reboot, networking, updates and recovery tests pass.
- Publish checksums and build logs with every preview.

## License

MIT. See [LICENSE](LICENSE).
