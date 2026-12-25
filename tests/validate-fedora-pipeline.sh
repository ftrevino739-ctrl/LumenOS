#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

bash -n scripts/build-iso.sh
grep -q 'FEDORA_RELEASE:-45' scripts/build-iso.sh
grep -q 'fedora-live-kde.ks' scripts/build-iso.sh
grep -q 'ID=lumenos' image/lumen-live.ks
grep -q 'LUMENOS_' scripts/build-iso.sh

if grep -qiE 'kubuntu|cdimage\\.ubuntu\\.com|ubuntu-(desktop|base)' scripts/build-iso.sh image/lumen-live.ks .github/workflows/build-iso.yml; then
  echo "Active Fedora image pipeline still references Ubuntu/Kubuntu." >&2
  exit 1
fi

cargo fmt --manifest-path tools/lumen-build/Cargo.toml -- --check
cargo test --manifest-path tools/lumen-build/Cargo.toml
echo "Fedora image pipeline static validation passed."
