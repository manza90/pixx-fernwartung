#!/usr/bin/env bash
# Wendet die PiXX-Anpassungen auf einen RustDesk-Checkout an.
#
#   patches/apply.sh <Pfad zum RustDesk-Checkout (mit Submodul libs/hbb_common)>
#
# 1. patches/*.diff           -> im RustDesk-Hauptverzeichnis (git apply)
# 2. patches/hbb_common/*.diff -> in libs/hbb_common (Submodul, git apply)
# 3. Icons/Logo aus branding/ an die Stellen, die RustDesk benutzt
# 4. Kontrolle, dass die Anpassungen wirklich drin sind
#
# Bricht bei jedem Fehler ab (ein Patch, der nicht passt, darf nie
# stillschweigend übersprungen werden).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
SRC="${1:?Pfad zum RustDesk-Checkout fehlt}"
SRC="$(cd "$SRC" && pwd)"

echo "== Patches anwenden in $SRC"
shopt -s nullglob
for p in "$HERE"/*.diff; do
  echo "   $(basename "$p")"
  git -C "$SRC" apply --check --whitespace=nowarn "$p"
  git -C "$SRC" apply --whitespace=nowarn "$p"
done
for p in "$HERE"/hbb_common/*.diff; do
  echo "   hbb_common/$(basename "$p")"
  git -C "$SRC/libs/hbb_common" apply --check --whitespace=nowarn "$p"
  git -C "$SRC/libs/hbb_common" apply --whitespace=nowarn "$p"
done

echo "== Branding kopieren"
B="$REPO/branding"
install -m 0644 "$B/icon.ico" "$SRC/res/icon.ico"
install -m 0644 "$B/icon.ico" "$SRC/res/tray-icon.ico"
install -m 0644 "$B/icon.ico" "$SRC/flutter/windows/runner/resources/app_icon.ico"
install -m 0644 "$B/icon.png" "$SRC/res/icon.png"
install -m 0644 "$B/icon.png" "$SRC/flutter/assets/icon.png"
install -m 0644 "$B/logo.png" "$SRC/flutter/assets/logo.png"

echo "== Kontrolle"
check() { # Datei Muster
  if ! grep -qF -- "$2" "$SRC/$1"; then
    echo "FEHLT in $1: $2" >&2
    exit 1
  fi
}
check libs/hbb_common/src/config.rs 'option_env!("RENDEZVOUS_SERVER")'
check libs/hbb_common/src/config.rs 'option_env!("RS_PUB_KEY")'
check libs/hbb_common/src/config.rs 'option_env!("PIXX_APP_NAME")'
check src/common.rs 'fn apply_pixx_settings()'
check src/common.rs 'keine Update-Abfrage bei api.rustdesk.com'
check src/platform/windows.rs 'server settings from the file name are disabled'
check libs/portable/src/main.rs 'fn cleanup_extracted_dir'
check flutter/windows/runner/Runner.rc '"ProductName", "PiXX Fernwartung"'
check flutter/lib/common.dart 'Color(0xFFE5241D)'
check flutter/lib/desktop/pages/desktop_home_page.dart 'Nennen Sie uns ID und Kennwort'
echo "== fertig"
