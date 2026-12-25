#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

bash -n scripts/build-iso.sh
grep -q 'FEDORA_RELEASE:-45' scripts/build-iso.sh
grep -q 'fedora-live-kde.ks' scripts/build-iso.sh
grep -q 'forge.fedoraproject.org/releng/spin-kickstarts.git' scripts/build-iso.sh
grep -q 'ID=lumenos' image/lumen-live.ks
grep -q 'LUMENOS_' scripts/build-iso.sh
grep -q 'CPACK_RPM_PACKAGE_REQUIRES' desktop/CMakeLists.txt
grep -q 'lumen-desktop' config/packages/fedora45.txt
grep -q 'Lumen.colors' desktop/CMakeLists.txt
grep -q 'createrepo_c' scripts/build-iso.sh
grep -q 'verify-rpm' tools/lumen-build/src/main.rs

# Inspect actual source-image and repository references, not explanatory comments.
if grep -Eqi 'https?://[^ ]*(kubuntu|ubuntu)[^ ]*|kubuntu-[^ ]*\.iso|ubuntu-[^ ]*\.iso' scripts/build-iso.sh image/lumen-live.ks .github/workflows/build-iso.yml; then
  echo "Active Fedora image pipeline points to an Ubuntu/Kubuntu source." >&2
  exit 1
fi

cargo fmt --manifest-path tools/lumen-build/Cargo.toml -- --check
cargo test --manifest-path tools/lumen-build/Cargo.toml
echo "Fedora image pipeline static validation passed."
