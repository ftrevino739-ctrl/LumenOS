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

fail() { echo "ERROR: $*" >&2; exit 1; }
[[ "$FEDORA_RELEASE" == "45" ]] || fail "Only Fedora 45 is pinned in this prototype."
[[ "$ARCH" == "x86_64" ]] || fail "Only x86_64 is supported."
for cmd in curl git ksflatten livemedia-creator xorriso sha256sum; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Missing build dependency: $cmd"
done
[[ $EUID -eq 0 ]] || fail "Run inside the isolated Fedora build container as root."
[[ -f "$ROOT/image/lumen-live.ks" ]] || fail "Missing image/lumen-live.ks"
mkdir -p "$WORK" "$RESULT"
[[ ! -e "$OUTPUT" ]] || fail "Refusing to overwrite existing output: $OUTPUT"

echo "Fetching the Fedora $FEDORA_RELEASE official KDE live kickstart..."
if [[ ! -d "$KICKSTARTS/.git" ]]; then
  git clone --depth 1 --branch "f${FEDORA_RELEASE}" https://pagure.io/fedora-kickstarts.git "$KICKSTARTS"
fi
FEDORA_KDE_KS="$KICKSTARTS/fedora-live-kde.ks"
[[ -f "$FEDORA_KDE_KS" ]] || fail "Official Fedora KDE kickstart not found for release $FEDORA_RELEASE."
sed "s|FEDORA_KDE_KICKSTART|$FEDORA_KDE_KS|" "$ROOT/image/lumen-live.ks" > "$WORK/lumen-compose.ks"
ksflatten --config "$WORK/lumen-compose.ks" --output "$WORK/lumen-flat.ks"

echo "Downloading Fedora $FEDORA_RELEASE Everything boot media..."
curl --fail --location --retry 5 --retry-all-errors "$BOOT_ISO_URL" --output "$BOOT_ISO"
[[ -s "$BOOT_ISO" ]] || fail "Fedora boot ISO download is empty."
sha256sum "$BOOT_ISO" | tee "$BOOT_ISO.sha256"

echo "Composing LumenOS KDE live media with livemedia-creator..."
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
echo "This is a Fedora-derived LumenOS preview; the from-scratch base is not built yet."
