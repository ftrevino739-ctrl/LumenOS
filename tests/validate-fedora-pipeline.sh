#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

bash -n scripts/build-iso.sh
grep -q 'FEDORA_RELEASE:-45' scripts/build-iso.sh
grep -q 'kiwi-descriptions.git' scripts/build-iso.sh
grep -q 'KDE-Desktop-Live' scripts/build-iso.sh
grep -q 'kiwi-ng --type iso' scripts/build-iso.sh
grep -q 'system build' scripts/build-iso.sh
grep -q -- '--add-package lumen-desktop' scripts/build-iso.sh
grep -q -- '--add-repo "file://' scripts/build-iso.sh
grep -q -- '--set-type-attr volid=LUMENOS' scripts/build-iso.sh
grep -q 'name="LumenOS"' scripts/build-iso.sh
grep -q 'CPACK_RPM_PACKAGE_REQUIRES' desktop/CMakeLists.txt
grep -q 'lumen-desktop' config/packages/fedora45.txt
grep -q 'Lumen.colors' desktop/CMakeLists.txt
grep -q 'createrepo_c' scripts/build-iso.sh
grep -q 'verify-rpm' tools/lumen-build/src/main.rs

# The active ISO pipeline must use Fedora's current KIWI workflow, not retired kickstarts.
if grep -Eqi 'fedora-live-kde\.ks|fedora-kickstarts|livemedia-creator|pagure\.io/fedora-kickstarts' scripts/build-iso.sh .github/workflows/build-iso.yml; then
  echo "The active Fedora image pipeline still references retired Kickstart/Lorax composition." >&2
  exit 1
fi
if grep -Eqi 'https?://[^ ]*(kubuntu|ubuntu)[^ ]*|kubuntu-[^ ]*\.iso|ubuntu-[^ ]*\.iso' scripts/build-iso.sh .github/workflows/build-iso.yml; then
  echo "Active Fedora image pipeline points to an Ubuntu/Kubuntu source." >&2
  exit 1
fi

cargo fmt --manifest-path tools/lumen-build/Cargo.toml -- --check
cargo test --manifest-path tools/lumen-build/Cargo.toml
echo "Fedora KIWI pipeline static validation passed."
