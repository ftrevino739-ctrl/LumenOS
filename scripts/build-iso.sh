#!/usr/bin/env bash
set -Eeuo pipefail

# Fedora 45 live KDE compose. Ubuntu/Kubuntu source ISOs are deliberately unsupported.
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
FEDORA_RELEASE="${FEDORA_RELEASE:-45}"
ARCH="${ARCH:-x86_64}"
WORK="${WORK_DIR:-$ROOT/.work/fedora-iso}"
OUTPUT="${OUTPUT_ISO:-$ROOT/LumenOS-${FEDORA_RELEASE}-${ARCH}.iso}"
BOOT_ISO_URL="${BOOT_ISO_URL:-https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_RELEASE}/Everything/${ARCH}/os/images/boot.iso}"
BOOT_ISO="$WORK/boot.iso"
RESULT="$WORK/result"
KICKSTARTS="$WORK/fedora-kickstarts"
KICKSTARTS_REPO="${KICKSTARTS_REPO:-https://forge.fedoraproject.org/releng/spin-kickstarts.git}"
RPM_OUTPUT="$WORK/rpm-output"
LOCAL_REPO="$WORK/local-repo"

fail() { echo "ERROR: $*" >&2; exit 1; }
[[ "$FEDORA_RELEASE" == "45" ]] || fail "Only Fedora 45 is pinned in this prototype."
[[ "$ARCH" == "x86_64" ]] || fail "Only x86_64 is supported."
for cmd in curl git ksflatten livemedia-creator xorriso sha256sum cmake cpack createrepo_c; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Missing build dependency: $cmd"
done
[[ $EUID -eq 0 ]] || fail "Run inside the isolated Fedora build container as root."
[[ -f "$ROOT/image/lumen-live.ks" ]] || fail "Missing image/lumen-live.ks"

# Validate the release-specific upstream source before spending time building the desktop RPM.
echo "Fetching the Fedora $FEDORA_RELEASE official KDE live kickstart..."
if [[ ! -d "$KICKSTARTS/.git" ]]; then
  git ls-remote --exit-code --heads "$KICKSTARTS_REPO" "refs/heads/f${FEDORA_RELEASE}" >/dev/null \
    || fail "Fedora kickstart branch f${FEDORA_RELEASE} is unavailable at $KICKSTARTS_REPO."
  git clone --depth 1 --branch "f${FEDORA_RELEASE}" "$KICKSTARTS_REPO" "$KICKSTARTS"
fi
FEDORA_KDE_KS="$KICKSTARTS/fedora-live-kde.ks"
[[ -f "$FEDORA_KDE_KS" ]] || fail "Official Fedora KDE kickstart not found for release $FEDORA_RELEASE."
mkdir -p "$WORK" "$RESULT" "$RPM_OUTPUT" "$LOCAL_REPO"
[[ ! -e "$OUTPUT" ]] || fail "Refusing to overwrite existing output: $OUTPUT"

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

sed "s|FEDORA_KDE_KICKSTART|$FEDORA_KDE_KS|" "$ROOT/image/lumen-live.ks" > "$WORK/lumen-compose.ks"
ksflatten --config "$WORK/lumen-compose.ks" --output "$WORK/lumen-flat.ks"

# Make the freshly-built Lumen RPM available to Anaconda's package transaction.
sed -i "/^%packages/i repo --name=lumenos-local --baseurl=file://$LOCAL_REPO --cost=1" "$WORK/lumen-flat.ks"
sed -i "/^%packages/a lumen-desktop" "$WORK/lumen-flat.ks"
grep -q '^repo --name=lumenos-local ' "$WORK/lumen-flat.ks" || fail "Local Lumen RPM repository was not added to Kickstart."
grep -q '^lumen-desktop$' "$WORK/lumen-flat.ks" || fail "Lumen Desktop package was not added to Kickstart."

echo "Downloading Fedora $FEDORA_RELEASE Everything boot media..."
curl --fail --location --retry 5 --retry-all-errors "$BOOT_ISO_URL" --output "$BOOT_ISO"
[[ -s "$BOOT_ISO" ]] || fail "Fedora boot ISO download is empty."
sha256sum "$BOOT_ISO" | tee "$BOOT_ISO.sha256"

echo "Composing LumenOS KDE live media with the Lumen Desktop RPM included..."
livemedia-creator \
  --make-iso --no-virt --iso="$BOOT_ISO" --ks="$WORK/lumen-flat.ks" \
  --resultdir="$RESULT" --project="LumenOS" --releasever="$FEDORA_RELEASE" \
  --volid="LUMENOS_${FEDORA_RELEASE}" --iso-only \
  --iso-name="$(basename "$OUTPUT")"

BUILT_ISO="$(find "$RESULT" -maxdepth 4 -type f -name '*.iso' -print -quit)"
[[ -n "$BUILT_ISO" && -s "$BUILT_ISO" ]] || fail "livemedia-creator did not produce an ISO."
install -D -m 0644 "$BUILT_ISO" "$OUTPUT"
xorriso -indev "$OUTPUT" -report_el_torito plain >/dev/null
xorriso -indev "$OUTPUT" -pvd_info 2>&1 | tee "$OUTPUT.volume.txt"
grep -qi 'LUMENOS' "$OUTPUT.volume.txt" || fail "ISO volume label is not LUMENOS."
sha256sum "$OUTPUT" | tee "$OUTPUT.sha256"

echo "Created $OUTPUT"
echo "The ISO includes a Lumen Desktop RPM. It is a Fedora-derived preview, not yet a from-scratch Lumen base."
