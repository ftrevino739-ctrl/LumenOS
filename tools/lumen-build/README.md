# lumen-build

Rust command-line entry point for LumenOS build and image validation workflows.

The operating system is **not being rewritten entirely in Rust**: Linux kernel, KDE Plasma, Qt and much of the Linux userspace have established C/C++ interfaces. Rust is used where it adds value: build orchestration, image validation, system utilities and future Lumen-native tools.

Commands:

- `cargo run -- check` — verify image-compose dependencies.
- `cargo run -- compose-fedora [output.iso]` — invoke the Fedora 45 Kickstart compose.
- `cargo run -- verify path/to/image.iso` — inspect boot entries and print the SHA-256 digest.

The Fedora compose currently creates a Fedora-derived preview. It does not yet build the independent Lumen toolchain/root filesystem.
