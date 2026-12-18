# Auf eine neue RustDesk-Version aktualisieren

PiXX Fernwartung enthält keinen kopierten RustDesk-Quellcode. Der Bau holt
den Upstream-Tag (`RUSTDESK_TAG` in `.github/workflows/build-windows.yml`)
und wendet die kleinen Änderungen aus `patches/` an. Ein Update heißt also:
prüfen, ob die Patches noch passen, die Bauangaben übernehmen, einen neuen
Tag setzen.

## 1. Prüfen

```bash
tools/sync-upstream.sh 1.5.6            # Tag der neuen RustDesk-Version
```

Das Skript klont den Tag (mit Submodul `libs/hbb_common`), prüft jeden Patch
mit `git apply --check` und zeigt die Versionsangaben aus den
Upstream-Workflows (Flutter, Rust, LLVM, vcpkg-Commit, flutter_rust_bridge,
gepinnte Actions, Prüfsummen der Downloads) neben denen in unserem Workflow.

Wenn alles passt:

```bash
WRITE=1 tools/sync-upstream.sh 1.5.6
```

setzt `RUSTDESK_TAG` und `VERSION`. Alle **anderen** abweichenden Angaben
(z. B. `FLUTTER_VERSION`, `VCPKG_COMMIT_ID`, SHA-256 der Engine bzw. der
Treiber-Archive, Commit von RustDeskTempTopMostWindow, Action-Pins) von Hand
in `build-windows.yml` übernehmen. Dabei die Schritte von
`build-for-windows-flutter` (x86_64) in upstream `flutter-build.yml` mit
unseren vergleichen – neue Schritte dort (z. B. zusätzliche Patches für
Flutter) müssen auch bei uns rein.

## 2. Patch neu erzeugen (wenn einer nicht mehr passt)

```bash
SRC=/tmp/rd-1.5.6/rustdesk-1.5.6           # vom Skript angelegt
cd "$SRC"
git apply --reject ../../pfad/zu/pixx-fernwartung/patches/0001-….diff   # Reste als *.rej
# Konflikte von Hand einarbeiten, *.rej löschen, dann:
git diff -- src/common.rs > …/pixx-fernwartung/patches/0001-feste-voreinstellungen-und-kein-update-check.diff
```

Für `libs/hbb_common` dasselbe innerhalb des Submoduls
(`git -C libs/hbb_common diff > …/patches/hbb_common/0001-….diff`).
Welche Datei zu welchem Patch gehört, steht in der README (Tabelle
„Geänderte Upstream-Stellen“). Danach den ganzen Satz in einem frischen
Checkout mit `patches/apply.sh <checkout>` prüfen – das Skript kontrolliert
am Ende auch, dass die Änderungen wirklich drin sind.

Besonders prüfen:

* `src/common.rs`: gibt es `load_custom_client()`, `do_check_software_update()`
  und `PORTABLE_APPNAME_RUNTIME_ENV_KEY` noch? Neue Aufrufe an
  `rustdesk.com`? (`grep -rn "rustdesk\.com" src libs/hbb_common/src flutter/lib`)
* `libs/hbb_common/src/config.rs`: heißen `RENDEZVOUS_SERVERS`, `RS_PUB_KEY`,
  `APP_NAME` noch so?
* `libs/portable/src/main.rs`: Ablauf in `main()` und `execute()`.
* neue Optionen in `libs/base/src/config/keys.rs` (`hide-…`, `disable-…`),
  die man für ein „nur eingehend“-Programm zusätzlich setzen sollte.

## 3. Veröffentlichen

Commit auf `main`, dann Tag `v<RustDesk-Version>-<laufende Nummer>`, z. B.
`v1.5.6-1` (siehe README, „Version veröffentlichen“).
