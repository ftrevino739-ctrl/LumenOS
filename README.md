# LumenOS

**Fedora-based Linux distribution project with KDE Plasma 6 and a restrained black-and-gold Liquid Glass identity.**

LumenOS is moving away from its original Kubuntu remaster. The active preview builder now targets Fedora's maintained KIWI image definitions and its official `KDE-Desktop-Live` profile. No Ubuntu or Kubuntu ISO is used as the source image.

> **Current scope:** this is a Fedora-derived LumenOS preview, not an independent Linux base. The native Lumen desktop RPM and the image-composition pipeline are being integrated. A separately maintained base system, repositories, signing policy and installer are later milestones. Do not install an unverified image on physical hardware.

## Product direction

- KDE Plasma 6 and Qt 6/QML.
- Near-black surfaces, restrained warm-gold accents and readable translucency.
- Fedora kernel, AMDGPU/Mesa, networking and audio stack during the preview phase.
- Flatpak as the preferred GUI application delivery route.
- x86_64 UEFI as the initial target.

## Fedora 45 preview image

The builder:

1. Clones Fedora's official `releng/kiwi-descriptions` repository at the `f45` branch.
2. Uses the `KDE-Desktop-Live` profile from `Fedora.kiwi`.
3. Builds the Lumen desktop as an RPM and creates a local RPM-MD repository.
4. Adds that repository and `lumen-desktop` to the KIWI image build.
5. Renames the KIWI image to LumenOS, checks the El Torito boot catalog and volume ID, and writes a SHA-256 checksum.

The build is not considered complete until the generated ISO passes the CI checks and boots in a disposable UEFI QEMU virtual machine. A successful ISO compose alone does not prove the Plasma live session is working.

### Build locally on Fedora 45

Use a disposable Fedora 45 build environment:

```bash
sudo dnf install kiwi kiwi-systemdeps kiwi-systemdeps-iso-media distribution-gpg-keys \
  xorriso squashfs-tools qemu-img python3 rust cargo git cmake gcc-c++ \
  qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtquickcontrols2-devel \
  rpm-build createrepo_c
```

Then run:

```bash
cargo run --manifest-path tools/lumen-build/Cargo.toml -- check
sudo bash scripts/build-iso.sh
cargo run --manifest-path tools/lumen-build/Cargo.toml -- verify LumenOS-45-x86_64.iso
```

The release and architecture are pinned to Fedora 45 and x86_64. Review the official Fedora KIWI branch before changing the release pin.

## Rust in LumenOS

Rust is preferred for new Lumen-owned orchestration tools, image verification, diagnostics and future system utilities where it is a good fit. The Linux kernel remains upstream Linux; KDE Plasma and Qt remain on their mature C++/Qt stack. Rust is a tool for the Lumen layer, not a reason to rewrite working upstream components.

## Repository map

- `desktop/` — Qt Quick desktop companion and Liquid Glass assets.
- `config/` — Plasma colors, theme, wallpaper and icons.
- `scripts/build-iso.sh` — Fedora KIWI compose entry point.
- `tools/lumen-build/` — Rust build/check/verification CLI.
- `config/packages/fedora45.txt` — Fedora package target list.
- `toolchain/`, `system/`, `kernel/`, `packages/`, `installer/` — planned independent-base work.

## Validation gates

1. CI builds the Fedora 45 ISO and verifies its boot metadata and checksum.
2. QEMU boots the ISO through UEFI.
3. The live KDE session starts and the Lumen desktop package is present.
4. Lumen identity, theme, network, graphics and audio are checked.
5. A disposable virtual disk install, reboot, update and recovery test pass before the image is called installable.

All migration work remains on `rewrite/independent-linux-foundation` until reviewed. No early validation step writes to a developer's physical disk.

## License

MIT. See [LICENSE](LICENSE).
