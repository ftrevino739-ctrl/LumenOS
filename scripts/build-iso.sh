#!/usr/bin/env bash
set -Eeuo pipefail

# LumenOS Fedora 45 compose entry point. No Ubuntu/Kubuntu input is accepted.
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
FEDORA_RELEASE="${FEDORA_RELEASE:-45}"
ARCH="${ARCH:-x86_64}"
WORK="${WORK_DIR:-$ROOT/.work/fedora-iso}"
OUTPUT="${OUTPUT_ISO:-$ROOT/LumenOS-${FEDORA_RELEASE}-${ARCH}.iso}"
BOOT_ISO_URL="${BOOT_ISO_URL:-https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_RELEASE}/Everything/${ARCH}/os/images/boot.iso}"
BOOT_ISO="$WORK/boot.iso"
RESULT="$WORK/result"

fail() { echo "ERROR: $*" >&2; exit 1; }
[[ "$FEDORA_RELEASE" == "45" ]] || fail "Only Fedora 45 is currently pinned; release changes require review."
[[ "$ARCH" == "x86_64" ]] || fail "Only x86_64 is currently supported."
for cmd in curl livemedia-creator xorriso sha256sum; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Missing build dependency: $cmd"
done
[[ $EUID -eq 0 ]] || fail "Run inside the isolated Fedora build container as root."
[[ -f "$ROOT/image/lumen-live.ks" ]] || fail "Missing image/lumen-live.ks"
mkdir -p "$WORK" "$RESULT"
[[ ! -e "$OUTPUT" ]] || fail "Refusing to overwrite existing output: $OUTPUT"

echo "Downloading Fedora $FEDORA_RELEASE Everything boot media..."
curl --fail --location --retry 5 --retry-all-errors "$BOOT_ISO_URL" --output "$BOOT_ISO"
[[ -s "$BOOT_ISO" ]] || fail "Fedora boot ISO download is empty."
sha256sum "$BOOT_ISO" | tee "$BOOT_ISO.sha256"

echo "Composing LumenOS with Fedora livemedia-creator and Kickstart..."
livemedia-creator \
  --make-iso --no-virt --iso="$BOOT_ISO" --ks="$ROOT/image/lumen-live.ks" \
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
echo "This is a Fedora-derived LumenOS preview, not yet the from-scratch Lumen base."
