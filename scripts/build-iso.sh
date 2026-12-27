#!/usr/bin/env bash
set -Eeuo pipefail

# Fedora 45 KDE Live image composed with Fedora's current KIWI descriptions.
# The former spin-kickstarts/Lorax path is historical and is intentionally not used.
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
FEDORA_RELEASE="${FEDORA_RELEASE:-45}"
ARCH="${ARCH:-x86_64}"
WORK="${WORK_DIR:-$ROOT/.work/fedora-iso}"
OUTPUT="${OUTPUT_ISO:-$ROOT/LumenOS-${FEDORA_RELEASE}-${ARCH}.iso}"
KIWI_REPO="${KIWI_REPO:-https://forge.fedoraproject.org/releng/kiwi-descriptions.git}"
KIWI_SRC="$WORK/kiwi-descriptions"
KIWI_FILE="$WORK/Fedora.kiwi"
RESULT="$WORK/result"
RPM_OUTPUT="$WORK/rpm-output"
LOCAL_REPO="$WORK/local-repo"

fail() { echo "ERROR: $*" >&2; exit 1; }
[[ "$FEDORA_RELEASE" == "45" ]] || fail "Only Fedora 45 is pinned in this prototype."
[[ "$ARCH" == "x86_64" ]] || fail "Only x86_64 is supported."
for cmd in git kiwi-ng xorriso sha256sum cmake cpack createrepo_c rpm; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Missing build dependency: $cmd"
done
[[ $EUID -eq 0 ]] || fail "Run inside the isolated Fedora build container as root."
[[ ! -e "$OUTPUT" ]] || fail "Refusing to overwrite existing output: $OUTPUT"
mkdir -p "$WORK" "$RESULT" "$RPM_OUTPUT" "$LOCAL_REPO"

# Resolve the current Fedora image-definition branch before doing expensive work.
echo "Checking Fedora KIWI descriptions branch f${FEDORA_RELEASE}..."
git ls-remote --exit-code --heads "$KIWI_REPO" "refs/heads/f${FEDORA_RELEASE}" >/dev/null \
  || fail "Fedora KIWI descriptions branch f${FEDORA_RELEASE} is unavailable at $KIWI_REPO."
if [[ ! -d "$KIWI_SRC/.git" ]]; then
  git clone --depth 1 --branch "f${FEDORA_RELEASE}" "$KIWI_REPO" "$KIWI_SRC"
else
  git -C "$KIWI_SRC" fetch --depth 1 origin "f${FEDORA_RELEASE}"
  git -C "$KIWI_SRC" checkout -B "f${FEDORA_RELEASE}" FETCH_HEAD
fi
[[ -x "$KIWI_SRC/kiwi-build" ]] || fail "Fedora KIWI build wrapper is missing."
[[ -f "$KIWI_SRC/Fedora.kiwi" ]] || fail "Fedora.kiwi description is missing."
grep -q 'KDE-Desktop-Live' "$KIWI_SRC/VARIANTS.md" || fail "Fedora KDE Live profile is not declared by the upstream descriptions."

# Build Lumen's own desktop RPM and publish it to a local RPM-MD repository.
echo "Building Lumen Desktop as a native Fedora RPM..."
cmake -S "$ROOT/desktop" -B "$WORK/desktop-build" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build "$WORK/desktop-build" --parallel
cpack --config "$WORK/desktop-build/CPackConfig.cmake" -G RPM -B "$RPM_OUTPUT"
RPM_PACKAGE="$(find "$RPM_OUTPUT" -maxdepth 1 -type f -name '*.rpm' -print -quit)"
[[ -n "$RPM_PACKAGE" && -s "$RPM_PACKAGE" ]] || fail "CMake/CPack did not produce the Lumen Desktop RPM."
rpm -qp --info "$RPM_PACKAGE"
install -m 0644 "$RPM_PACKAGE" "$LOCAL_REPO/"
createrepo_c "$LOCAL_REPO"

# Keep the official Fedora package graph and profiles, but give the composed image
# a LumenOS product identity. The local repo is added only for this image build.
cp "$KIWI_SRC/Fedora.kiwi" "$KIWI_FILE"
if ! sed -i -E 's/(<image[^>]*name=")[^"]+(")/\\1LumenOS\\2/' "$KIWI_FILE"; then
  fail "Could not set the KIWI image name."
fi
grep -q 'name="LumenOS"' "$KIWI_FILE" || fail "KIWI image identity was not changed to LumenOS."

echo "Composing Fedora ${FEDORA_RELEASE} KDE Live as LumenOS..."
"$KIWI_SRC/kiwi-build" \
  --kiwi-description-dir="$KIWI_SRC" \
  --kiwi-file="$KIWI_FILE" \
  --image-type=iso \
  --image-profile=KDE-Desktop-Live \
  --image-release="$FEDORA_RELEASE" \
  --output-dir="$RESULT" -- \
  --add-repo="file://$LOCAL_REPO,rpm-md,lumenos-local" \
  --add-package=lumen-desktop

BUILT_ISO="$(find "$RESULT" -maxdepth 6 -type f -name '*.iso' -print -quit)"
[[ -n "$BUILT_ISO" && -s "$BUILT_ISO" ]] || fail "Fedora KIWI did not produce a bootable ISO."
install -D -m 0644 "$BUILT_ISO" "$OUTPUT"
xorriso -indev "$OUTPUT" -report_el_torito plain > "$OUTPUT.boot.txt"
xorriso -indev "$OUTPUT" -pvd_info 2>&1 | tee "$OUTPUT.volume.txt"
grep -qi 'LUMENOS' "$OUTPUT.volume.txt" || fail "ISO volume label does not identify LumenOS."
sha256sum "$OUTPUT" | tee "$OUTPUT.sha256"

echo "Created $OUTPUT"
echo "This is a Fedora-derived LumenOS preview, not yet a from-scratch independent base."
