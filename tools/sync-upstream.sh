#!/usr/bin/env bash
# Prüft, ob die PiXX-Patches auf eine (neue) RustDesk-Version passen, und
# zeigt die Bauangaben des Upstream-Workflows, die in
# .github/workflows/build-windows.yml übernommen werden müssen.
#
#   tools/sync-upstream.sh <neuer Tag, z. B. 1.5.6> [Arbeitsordner]
#
# Ändert nichts am Repository außer – wenn alle Patches passen und
# --write angegeben ist – RUSTDESK_TAG/VERSION im Workflow.
# Ausführliche Anleitung: tools/sync-upstream.md
set -euo pipefail

TAG="${1:?Tag fehlt, z. B. 1.5.6}"
WORK="${2:-$(mktemp -d)}"
WRITE="${WRITE:-0}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WF="$REPO/.github/workflows/build-windows.yml"
SRC="$WORK/rustdesk-$TAG"

echo "== RustDesk $TAG nach $SRC holen"
if [ ! -d "$SRC/.git" ]; then
  git clone --depth 1 --branch "$TAG" https://github.com/rustdesk/rustdesk.git "$SRC"
  git -C "$SRC" submodule update --init --depth 1 libs/hbb_common
fi

echo "== Patches prüfen (git apply --check)"
fail=0
for p in "$REPO"/patches/*.diff; do
  if git -C "$SRC" apply --check "$p" 2>/dev/null; then
    echo "   passt:      $(basename "$p")"
  else
    echo "   PASST NICHT: $(basename "$p")"; fail=1
  fi
done
for p in "$REPO"/patches/hbb_common/*.diff; do
  if git -C "$SRC/libs/hbb_common" apply --check "$p" 2>/dev/null; then
    echo "   passt:      hbb_common/$(basename "$p")"
  else
    echo "   PASST NICHT: hbb_common/$(basename "$p")"; fail=1
  fi
done

echo
echo "== Bauangaben in upstream flutter-build.yml / bridge.yml ($TAG)"
UP="$SRC/.github/workflows"
grep -nE '^\s+(SCITER_RUST_VERSION|RUST_VERSION|LLVM_VERSION|FLUTTER_VERSION|VCPKG_COMMIT_ID|VERSION):' "$UP/flutter-build.yml" || true
grep -nE '^\s+(CARGO_EXPAND_VERSION|FLUTTER_RUST_BRIDGE_VERSION|RUST_VERSION):|flutter-version: "' "$UP/bridge.yml" || true
echo "-- Job build-for-windows-flutter: gepinnte Actions und Prüfsummen (mit build-windows.yml vergleichen):"
awk '/^  build-for-windows-flutter:/{on=1;next} on && /^  [A-Za-z0-9_-]+:$/{on=0} on' "$UP/flutter-build.yml" \
  | grep -nE 'uses: [^.]|Get-FileHash|-ne .[0-9a-f]{64}.|checksum_[a-z]+ = ' || true
grep -nE 'git checkout [0-9a-f]{40}' "$UP/third-party-RustDeskTempTopMostWindow.yml" || true
echo
echo "-- derzeit in build-windows.yml:"
grep -nE '^\s+(RUSTDESK_TAG|SCITER_RUST_VERSION|LLVM_VERSION|FLUTTER_VERSION|VCPKG_COMMIT_ID|VERSION|BRIDGE_FLUTTER_VERSION|BRIDGE_RUST_VERSION|CARGO_EXPAND_VERSION|FLUTTER_RUST_BRIDGE_VERSION):' "$WF"

if [ "$fail" != 0 ]; then
  echo
  echo "Mindestens ein Patch passt nicht. Anleitung: tools/sync-upstream.md (Abschnitt „Patch neu erzeugen“)."
  exit 1
fi

if [ "$WRITE" = 1 ]; then
  sed -i -E "s/^(  RUSTDESK_TAG: )\"[^\"]*\"/\1\"$TAG\"/; s/^(  VERSION: )\"[^\"]*\"/\1\"$TAG\"/" "$WF"
  echo "RUSTDESK_TAG und VERSION in build-windows.yml auf $TAG gesetzt. Übrige Angaben von Hand abgleichen."
else
  echo
  echo "Alle Patches passen. Mit WRITE=1 werden RUSTDESK_TAG/VERSION im Workflow gesetzt."
fi
