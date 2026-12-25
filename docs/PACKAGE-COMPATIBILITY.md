# LumenOS Package and Application Compatibility

**Status:** policy proposal pending native package-system selection.

## Native packages

LumenOS must select one native package format, package manager and dependency resolver. The initial candidates include RPM with libdnf5 and other mature systems. The choice must account for dependency solving, signing, repository metadata, rollback/recovery, security maintenance and build tooling.

A custom graphical store may be developed later, but it must call the supported native package APIs. LumenOS will not create a new binary package format during the bootstrap phase.

## Debian and Fedora packages

- A `.deb` is not directly installable as a native package on a non-Debian LumenOS base.
- An `.rpm` is not automatically compatible merely because LumenOS might choose RPM. Package dependencies, ABI versions, filesystem paths, scripts and build assumptions still matter.
- Conversion tools do not guarantee correct dependencies or runtime behavior.
- Distrobox/Podman can provide a matching Ubuntu/Debian or Fedora userspace for selected command-line and GUI applications, with integration tested per app.

## Universal and containerized applications

1. **Flatpak/Flathub:** preferred path for desktop applications where an actively maintained Flatpak exists.
2. **AppImage:** optional portable format; runtime libraries, FUSE and desktop integration may vary.
3. **Distrobox/Podman:** compatibility environment for applications tied to another distribution's package ecosystem.
4. **Native Lumen packages:** preferred for core OS components, drivers, services and tightly integrated system utilities.

## Security and support expectations

- Verify signatures and checksums for native repositories and release artifacts.
- Review Flatpak permissions and document sandbox exceptions.
- Do not execute arbitrary package scripts as root without an explicit trusted installation path.
- Publish supported architectures, runtime requirements and known limitations.
- Compatibility claims must be tested per application and release; no blanket promise that all Linux packages work.

## Open decision

Before Stage 4, record the selected native package format, repository layout, signing approach, ABI policy and update/rollback model in a separate decision record.
