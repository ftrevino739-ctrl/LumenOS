# Decision 0002: Fedora upstream and Rust-owned tooling

**Status:** accepted for the preview phase; revisit after the first installable prototype.

## Fedora as the upstream foundation

The Kubuntu-based remaster is no longer the active ISO direction. LumenOS will use Fedora KDE as its initial upstream foundation because it gives the project a coherent RPM/DNF ecosystem, the maintained KDE Desktop Live profile, and Fedora's current KIWI image-composition workflow.

This is a practical starting point, not a claim that a Fedora respin is already an independent distribution. The first preview remains Fedora-derived. LumenOS becomes more independent as it owns its release engineering, package recipes, repositories, signing keys, defaults, kernel configuration, desktop integration and update policy.

We will keep the Fedora base lean by starting from the official KDE Desktop Live KIWI profile and removing optional applications/services deliberately. Fedora is not automatically lighter than Kubuntu; actual idle RAM, image size and boot performance must be measured in QEMU.

## Native package system

Use RPM packages and DNF5/libdnf5 as the initial native package ecosystem. This matches the selected Fedora upstream and avoids inventing a package manager during bootstrap. LumenOS will build and publish its own signed RPM repository when the base and update policy are ready.

Flatpak remains the preferred path for end-user GUI applications. Distrobox/Podman can provide compatibility environments for selected Debian or other RPM-based tools.

## Rust policy

Rust is the preferred language for new LumenOS-owned components where it is technically appropriate:
- Build orchestration and image verification.
- System diagnostics and configuration utilities.
- Future package/store frontends and helper services.
- Security-sensitive parsers and service components where mature Rust crates exist and maintenance is sustainable.

Do not rewrite upstream components just to maximize Rust usage:
- Linux kernel remains upstream Linux (predominantly C).
- KDE Plasma, KDE Frameworks and Qt remain their supported C++/Qt stack.
- Mesa, drivers, firmware and other mature system components remain upstream.
- Shell/Python are acceptable for build glue where they are simpler and already required by Fedora tooling.

The Rust CLI in `tools/lumen-build` is the first concrete Rust-owned project tool. Its environment check now targets KIWI NG rather than the retired Lorax/Kickstart path. It does not constitute a Rust kernel or Rust-only operating system.

## Exit criteria for the Fedora preview phase

- CI builds an ISO without downloading or modifying a Kubuntu/Ubuntu image.
- ISO volume ID and installed/live OS identity report LumenOS.
- ISO boots in UEFI QEMU and starts a KDE Plasma session.
- Network, audio, graphics and live session can be tested.
- Build logs, checksums and upstream Fedora release pins are retained.
- No physical disk is used during early validation.
