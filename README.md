# PiXX Fernwartung

Fernwartungsprogramm für Kunden von **PiXX Media** (Manuel Zagler, Aschau am
Inn, Telefon 08636 2398990). Es verbindet sich ausschließlich mit dem
eigenen Fernwartungsserver `fernwartung.pixx-media.de` (RustDesk-Server
`hbbs`/`hbbr`, eingerichtet über das Panel NextHost).

PiXX Fernwartung ist eine **angepasste Fassung von
[RustDesk](https://github.com/rustdesk/rustdesk)**. Dieses Repository enthält
keinen kopierten RustDesk-Quellcode, sondern nur

* kleine, nachvollziehbare Änderungen (`patches/`),
* Logo und Icons (`branding/`),
* den Bau auf GitHub Actions (`.github/`),
* Werkzeuge (`tools/`).

Der Bau holt den RustDesk-Tag (zurzeit **1.5.5**), wendet die Patches an,
baut, signiert und veröffentlicht.

## Die Programme (Windows x64)

| Datei | Zweck |
|---|---|
| `PiXX-Fernwartung.exe` | **Schnellhilfe** – nur starten, keine Installation. Zeigt ID und Einmalkennwort; nur eingehende Verbindungen; keine Einstellungen. Nach dem Beenden wird das entpackte Programm wieder entfernt (siehe Grenzen). |
| `PiXX-Fernwartung-Setup.exe` | **Dauerhafte Installation** – Programm + Dienst, Startmenü, Deinstallation über „Apps“. Unbeaufsichtigter Zugriff mit einem festen Kennwort, das der Kunde selbst setzt. Nur eingehend, Server fest. |
| `PiXX-Fernwartung-Setup.msi` | dieselbe Installation als MSI (Verteilung per GPO/Intune, `msiexec /i PiXX-Fernwartung-Setup.msi /qn`). |
| `SHA256SUMS` | SHA-256 aller Dateien. |

Feste Download-Adressen (immer die neueste Fassung):

```
https://github.com/manza90/pixx-fernwartung/releases/latest/download/PiXX-Fernwartung.exe
https://github.com/manza90/pixx-fernwartung/releases/latest/download/PiXX-Fernwartung-Setup.exe
https://github.com/manza90/pixx-fernwartung/releases/latest/download/PiXX-Fernwartung-Setup.msi
https://github.com/manza90/pixx-fernwartung/releases/latest/download/SHA256SUMS
```

NextHost (Fernwartungsserver → Kundenprogramme → „Eigene Programme“) lädt
diese Dateien, prüft sie gegen `SHA256SUMS` und bietet sie auf der
Download-Seite `https://fernwartung.pixx-media.de/` als
„Fernwartung starten (ohne Installation)“ (`/download/windows`) und
„Dauerhaft installieren“ (`/download/windows-setup`) an.

`PiXX-Fernwartung.exe` und `PiXX-Fernwartung-Setup.exe` sind dieselbe
Datei; der Dateiname entscheidet (Name endet auf `-Setup.exe` → Installation
startet). **Dateien deshalb nicht umbenennen.**

### Verhalten im Einzelnen

| | Schnellhilfe | Setup / installiert |
|---|---|---|
| Verbindungsart | nur eingehend | nur eingehend |
| Kennwort | nur Einmalkennwort | Einmalkennwort und/oder festes Kennwort (Kunde setzt es unter Einstellungen → Sicherheit) |
| Einstellungen | gesperrt | sichtbar, aber ohne Server-, Netzwerk-, Proxy- und WebSocket-Bereich |
| Installation | gesperrt | ja (Dienst für unbeaufsichtigten Zugriff) |
| ID ändern | gesperrt | gesperrt |
| Adressbuch, Konto, Anmeldung | aus | aus |
| Direkter IP-Zugriff, LAN-Suche | aus | aus |
| Update-Prüfung | aus | aus |
| Server/Schlüssel | fest eingebaut, nicht änderbar (auch nicht per `--config`, `custom.txt` oder Dateinamen) | ebenso |

Technischer Programmname (Ordner, Dienst, Registry): `PiXX-Fernwartung`
(mit Bindestrich – RustDesk setzt den Namen ungequotet in `sc`- und
`taskkill`-Befehle ein, ein Leerzeichen würde dort brechen). Angezeigter
Produktname in Datei-Eigenschaften und MSI-Hersteller: „PiXX Fernwartung“ /
„PiXX Media“. Der Fenstertitel ist der technische Name `PiXX-Fernwartung`.

## Lizenz, Herkunft, Marken

* RustDesk © Purslane Tech Pte. Ltd. und die RustDesk-Mitwirkenden, lizenziert
  unter der **GNU Affero General Public License v3.0** (AGPL-3.0).
* PiXX Fernwartung (Patches, Bauskripte, Branding) steht ebenfalls unter der
  **AGPL-3.0** – Volltext in [`LICENSE`](LICENSE), Hinweise in
  [`NOTICE`](NOTICE).
* Den vollständigen, entsprechenden Quellcode jeder veröffentlichten Fassung
  bilden: RustDesk beim Tag `RUSTDESK_TAG` (siehe Workflow) + dieses
  Repository beim Release-Tag. Das Repository ist öffentlich; damit ist die
  Quellcode-Pflicht der AGPL (§ 6) für die verteilten Programme erfüllt.
* „RustDesk“ ist Name und Kennzeichen von Purslane Tech Pte. Ltd. Er wird hier
  nur zur Herkunftsangabe benutzt. Das Programm heißt **PiXX Fernwartung**; es
  ist kein Produkt von RustDesk und wird von dort weder unterstützt noch
  empfohlen. Im Programm bleibt der Hinweis „Powered by RustDesk“ sichtbar.
* Das PiXX-Media-Logo (`branding/`) ist Eigentum von PiXX Media und nicht Teil
  der AGPL-Freigabe für andere Zwecke als die Weitergabe dieses Programms.

## Geänderte Upstream-Stellen

Alle Änderungen sind Diffs gegen RustDesk 1.5.5, angewendet von
`patches/apply.sh` (bricht ab, wenn ein Patch nicht passt, und prüft danach,
dass die Änderungen drin sind).

| Patch | Datei(en) | Änderung | Grund |
|---|---|---|---|
| `hbb_common/0001-server-schluessel-name-zur-bauzeit.diff` | `libs/hbb_common/src/config.rs` | `RENDEZVOUS_SERVERS` aus `option_env!("RENDEZVOUS_SERVER")`, `RS_PUB_KEY` aus `option_env!("RS_PUB_KEY")`, Vorgabe von `APP_NAME` aus `option_env!("PIXX_APP_NAME")` | Server und Schlüssel zur Bauzeit einbauen, Schlüssel nie im Repo; Programmname gilt schon, bevor Konfigurationspfade entstehen |
| `0001-feste-voreinstellungen-und-kein-update-check.diff` | `src/common.rs` | neue `apply_pixx_settings()`/`pixx_variant()`, aufgerufen vor und nach `load_custom_client()`; `do_check_software_update()` kehrt sofort zurück | setzt die festen Einstellungen (Tabelle oben) über die vorhandenen Mechanismen `HARD_SETTINGS` (`conn-type=incoming`, `disable-settings`, `disable-installation`, `disable-ab`, `disable-account`, `disable-tcp-listen`), `OVERWRITE_SETTINGS` (`custom-rendezvous-server`, `relay-server`, `key`, `api-server`, `allow-auto-update=N`, `enable-lan-discovery=N`, `direct-server=N`, Schnellhilfe: `verification-method=use-temporary-password`), `OVERWRITE_LOCAL_SETTINGS` (`enable-check-update=N`), `BUILTIN_SETTINGS` (`hide-server-settings`, `hide-network-settings`, `hide-proxy-settings`, `hide-websocket-settings`, `disable-change-id`, `register-device=N`, Schnellhilfe: `disable-change-permanent-password`). Variante: installiertes Programm → installiert; Starter heißt `…Setup.exe`/`…install.exe` oder `--install` → Setup; sonst Schnellhilfe |
| `0002-server-nicht-aus-dateinamen.diff` | `src/platform/windows.rs` | `get_license_from_exe_name()` liefert für dieses Programm immer „nicht vorhanden“ | RustDesk liest sonst Server/Schlüssel aus einem Dateinamen wie `…-host=x,key=y.exe` – damit könnte jemand das Programm auf einen fremden Server umbiegen |
| `0003-portable-starter-setup-und-aufraeumen.diff` | `libs/portable/src/main.rs`, `libs/portable/Cargo.toml` | Name `…setup.exe` startet wie `…install.exe` die Installation; Schnellhilfe wartet auf das Programmende und entfernt danach das Entpackverzeichnis `%LOCALAPPDATA%\pixx-fernwartung` (Sperrdatei gegen Wettläufe mit einem neuen Start, Umbenennen-dann-Löschen, höchstens 10 Minuten Versuche); Datei-Eigenschaften „PiXX Fernwartung“ | Setup.exe ohne zweiten Bau; „nichts zurücklassen“ |
| `0004-windows-ressourcen-produktname.diff` | `Cargo.toml`, `flutter/windows/runner/Runner.rc` | Produktname, Hersteller, Copyright (RustDesk-Hinweis bleibt) | Windows-Eigenschaften der Programmdateien |
| `0005-flutter-farben-und-hinweis.diff` | `flutter/lib/common.dart`, `flutter/lib/desktop/pages/desktop_home_page.dart` | Akzentfarbe PiXX-Rot `#e5241d` (dunkel `#b5170f`), Hinweis „Nennen Sie uns ID und Kennwort – PiXX Media, 08636 2398990“ im Hauptfenster | Design PiXX Media |

Zusätzlich kopiert `apply.sh` aus `branding/`: `res/icon.ico`,
`res/tray-icon.ico`, `flutter/windows/runner/resources/app_icon.ico`,
`res/icon.png`, `flutter/assets/icon.png`, `flutter/assets/logo.png`
(Logo im Hauptfenster). Der Workflow ersetzt nach `preprocess.py` die
MSI-Lizenzseite durch `branding/msi/License.rtf` (AGPL-Hinweis mit Quellen)
und ruft `res/msi/preprocess.py` mit `--app-name PiXX-Fernwartung -m "PiXX
Media" --conn-type incoming` auf (upstream vorgesehene Schalter für eigene
Programme).

### Verbindungen zu rustdesk.com und anderen fremden Diensten

Geprüft im Quellcode von 1.5.5 (`grep -rn "rustdesk\.com" src libs flutter/lib`):

| Aufruf | Wo | Zustand in PiXX Fernwartung |
|---|---|---|
| Update-Prüfung `POST https://api.rustdesk.com/version/latest` (mit Geräte-Fingerabdruck, OS, Architektur) | `hbb_common::version_check_request`, `src/common.rs` `do_check_software_update`, aufgerufen von UI, `src/updater.rs` (Auto-Update), manueller Update-Prüfung | **aus**: Patch 0001 (sofortiger Rücksprung) + `enable-check-update=N`, `allow-auto-update=N` |
| Update-Download von `github.com/rustdesk/rustdesk/releases` | `src/updater.rs` | **aus** (folgt nur auf eine Update-Prüfung) |
| Standard-ID-Server `rs-ny.rustdesk.com` mit RustDesk-Schlüssel | `libs/hbb_common/src/config.rs` | **ersetzt** durch eigenen Server/Schlüssel (hbb_common-Patch) |
| API/Konsole `https://admin.rustdesk.com` (Heartbeat, Systeminfo, Anmeldung, Adressbuch) | `src/common.rs` `get_api_server_`, `src/hbbs_http/*` | **aus**: `register-device=N` → API-Adresse leer → kein Heartbeat/Sysinfo; Konto und Adressbuch per `disable-account`/`disable-ab` aus |
| Server/Schlüssel aus dem Dateinamen | `src/custom_server.rs` | **aus** (Patch 0002) |
| WebRTC-STUN-Server (Cloudflare, Google, antisip, Nextcloud) | `libs/hbb_common/src/webrtc.rs` | nicht benutzt: WebRTC ist bei nicht-öffentlichem Server standardmäßig aus (`get_local_option`) |
| Links „Powered by RustDesk“, Über-Seite, Datenschutz-Link der Installationsseite, Doku-Links | `flutter/lib/...` | nur beim Anklicken; bleiben als Herkunftsangabe |
| Downloads **beim Bau** (nur GitHub Actions): Flutter-Engine `rustdesk/engine`, `usbmmidd_v2`, Druckertreiber, `RustDeskTempTopMostWindow` | Workflow | wie upstream, mit festen SHA-256 bzw. Commit |

## Einrichtung (einmalig, im GitHub-Repository)

Einstellungen → *Secrets and variables* → *Actions*.

### Server

**Ohne Einrichtung:** Hostname, Relais und öffentlicher Schlüssel stehen in
[`server.env`](server.env) (öffentliche Angaben, nicht geheim). Der Bau nimmt
sie, solange weder Secret noch Variablen gesetzt sind. Wird der
Serverschlüssel in NextHost neu erzeugt, `RS_PUB_KEY` dort anpassen und eine
neue Version taggen.

Optional (Vorrang vor `server.env`):

| Art | Name | Wert |
|---|---|---|
| Secret | `RS_PUB_KEY` | öffentlicher Schlüssel des Fernwartungsservers (Inhalt von `id_ed25519.pub`, 44 Zeichen). In NextHost: Server → Fernwartungsserver → „Öffentlicher Schlüssel“ kopieren. |
| Variable | `RENDEZVOUS_SERVER` | `fernwartung.pixx-media.de` (Vorgabe, wenn leer) – ggf. mit `:Port` |
| Variable | `RELAY_SERVER` | leer lassen (der Server nennt sein Relais selbst) oder z. B. `fernwartung.pixx-media.de` |

Der Schlüssel ist öffentlich (nicht geheim) – er steht als Secret, damit er
nicht im Repository liegt und nur an einer Stelle gepflegt wird. **Wird der
Serverschlüssel in NextHost neu erzeugt, muss `RS_PUB_KEY` angepasst und eine
neue Version gebaut werden** – alte Programme verbinden sich dann nicht mehr.

### Signatur (Variable `SIGN_PROVIDER`)

Signiert wird in einem eigenen Schritt nach dem Bau
(`.github/actions/sign`): erst alle selbst gebauten `.exe`/`.dll` im
Programmordner (vor dem Packen; ausgenommen die fertig signierten Treiber
unter `drivers\` und `usbmmidd_v2\`), dann die drei ausgelieferten Dateien.
Immer SHA-256 mit RFC-3161-Zeitstempel; danach `signtool verify /pa` und
Prüfung, dass ein Zeitstempel vorhanden ist – sonst bricht der Bau ab.

| `SIGN_PROVIDER` | Anbieter |
|---|---|
| leer oder `selfsigned` | **Vorgabe (erster Schritt):** selbstsigniertes Zertifikat „PiXX Media“ (`signtool`), siehe unten |
| `azure` | **Ziel:** Azure Trusted Signing / Artifact Signing (`azure/trusted-signing-action`) |
| `sslcom` | SSL.com eSigner (Cloud-Schlüssel, `sslcom/esigner-codesign`) |
| `pfx` | klassisches Zertifikat als PFX-Datei (`signtool`) |
| `none` | **unsigniert** – der Bau läuft, der Release-Text trägt eine deutliche Warnung. So nicht an Kunden geben. |

**Selbstsigniert (Vorgabe, solange nichts anderes gesetzt ist)**

> **Wichtig:** Eine selbstsignierte Signatur macht die Programme für Kunden
> **nicht** vertrauenswürdig. Windows zeigt weiterhin „Unbekannter
> Herausgeber“ und die SmartScreen-Warnung („Der Computer wurde durch Windows
> geschützt“). Nur auf Rechnern, auf denen das öffentliche Zertifikat
> `PiXX-Media-Codesignatur.cer` als vertrauenswürdig importiert wurde,
> erscheint „PiXX Media“ als Herausgeber. Das ist **nur für eigene Rechner**
> sinnvoll (Test, eigene Arbeitsplätze) – Kunden sollen kein Stammzertifikat
> importieren. Für Kunden: Azure (unten).

- Zertifikat: `CN=PiXX Media, O=PiXX Media, L=Aschau am Inn, C=DE`,
  erweiterte Schlüsselverwendung Codesignatur, RSA 3072, SHA-256, 5 Jahre;
  Signatur mit `signtool` und RFC-3161-Zeitstempel (`SIGN_TIMESTAMP_URL`,
  Vorgabe `http://timestamp.digicert.com`).
- **Ohne Secrets** erzeugt jeder Bau ein neues Zertifikat
  (`New-SelfSignedCertificate`). Jede Version hat dann ein anderes
  Zertifikat; ein einmal importiertes `.cer` gilt nur für diesen Bau.
- **Dauerhaft dasselbe Zertifikat** (empfohlen, wenn eigene Rechner ihm
  trauen sollen): einmalig auf einem Windows-Rechner
  `pwsh -File tools/make-selfsigned-cert.ps1 -OutDir C:\Tresor\pixx`
  ausführen und die Secrets `SELFSIGNED_PFX_BASE64` (Inhalt der
  `.pfx.b64`-Datei) und `SELFSIGNED_PFX_PASSWORD` setzen. Die `.pfx` gehört
  nie ins Repository.
- Das öffentliche Zertifikat liegt jedem Release als
  `PiXX-Media-Codesignatur.cer` bei (auch in `SHA256SUMS`). Import auf einem
  eigenen Rechner (als Administrator):

  ```powershell
  Import-Certificate -FilePath .\PiXX-Media-Codesignatur.cer -CertStoreLocation Cert:\LocalMachine\Root
  Import-Certificate -FilePath .\PiXX-Media-Codesignatur.cer -CertStoreLocation Cert:\LocalMachine\TrustedPublisher
  ```

  Wieder entfernen: `certlm.msc` → beide Speicher → „PiXX Media“ löschen.

**Umstieg auf Azure:** nur die Variable `SIGN_PROVIDER=azure` und die
Azure-Secrets/-Variablen (Schritte unten) setzen und neu bauen – am Workflow
ist nichts zu ändern. Die Selbstsignatur-Secrets können danach gelöscht
werden; das `.cer` entfällt im Release automatisch.

**Azure Trusted Signing** (für Unternehmen mit Sitz in u. a. der EU; Stand der
Anbieter-Bedingungen vor Abschluss prüfen):

1. Im Azure-Portal ein Konto „Trusted Signing“ (Artifact Signing) anlegen,
   Region merken (z. B. West Europe → Endpoint `https://weu.codesigning.azure.net/`).
2. Identitätsprüfung (Identity validation, „Public Trust“) für PiXX Media
   beantragen und abwarten.
3. Zertifikatprofil „Public Trust“ anlegen (Name z. B. `pixx-public`).
4. App-Registrierung (Entra ID) anlegen, Client-Secret erzeugen; der App auf
   dem Signing-Konto die Rolle **„Trusted Signing Certificate Profile
   Signer“** geben.
5. In GitHub: Secrets `AZURE_TENANT_ID`, `AZURE_CLIENT_ID`,
   `AZURE_CLIENT_SECRET`; Variablen `AZURE_SIGNING_ENDPOINT` (Endpoint aus 1.),
   `AZURE_SIGNING_ACCOUNT` (Kontoname), `AZURE_SIGNING_PROFILE`
   (Profilname), `SIGN_PROVIDER=azure`.

**SSL.com eSigner** (OV/EV-Code-Signing in der Cloud):

1. Code-Signing-Zertifikat (OV oder EV) bei SSL.com kaufen und validieren
   lassen; bei der Ausstellung „eSigner“ (Cloud) wählen.
2. Im SSL.com-Konto: Zertifikat → *Credential ID* notieren; unter
   *eSigner* den **TOTP-Schlüssel** (QR-Code „Secret“, Base32) für die
   automatische Signatur anzeigen und sicher ablegen.
3. In GitHub: Secrets `ES_USERNAME`, `ES_PASSWORD`, `ES_CREDENTIAL_ID`,
   `ES_TOTP_SECRET`; Variable `SIGN_PROVIDER=sslcom`.
   Hinweis: Jede signierte Datei zählt als eine Signatur im eSigner-Kontingent
   (pro Bau rund 20–30 Dateien: innere exe/dll + 3 ausgelieferte).

**PFX** (nur für klassische Zertifikate, deren Schlüssel exportierbar ist –
neue öffentlich vertraute Code-Signing-Zertifikate gibt es seit Juni 2023 nur
noch auf Hardware/Cloud, dann `azure` oder `sslcom` nehmen):

1. `base64 -w0 zertifikat.pfx` (Windows: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("zertifikat.pfx"))`).
2. Secrets `SIGN_PFX_BASE64`, `SIGN_PFX_PASSWORD`; Variable `SIGN_PROVIDER=pfx`;
   optional Variable `SIGN_TIMESTAMP_URL` (Vorgabe `http://timestamp.digicert.com`).

## Version veröffentlichen

**Automatisch:** Jeder Push auf `main`, der `patches/`, `branding/`,
`server.env` oder `.github/` ändert, baut und veröffentlicht ein Release
`v<RustDesk-Version>-<Laufnummer>` (z. B. `v1.5.5-3`).

Von Hand mit eigenem Tag:

1. Änderungen auf `main` committen.
2. Tag setzen und pushen – Schema `v<RustDesk-Version>-<Nummer>`:

   ```bash
   git tag v1.5.5-1
   git push origin v1.5.5-1
   ```

3. Der Workflow „Windows bauen“ läuft (ca. 1,5–3 Stunden, vcpkg/ffmpeg ohne
   Cache), signiert und legt das Release mit den vier Dateien an
   (bei Selbstsignatur zusätzlich `PiXX-Media-Codesignatur.cer`). Es wird als
   „Latest“ geführt, damit `…/releases/latest/download/<Name>` darauf zeigt.
4. In NextHost unter Kundenprogramme „Eigene Programme laden“ anstoßen (der
   Abgleich holt neue Fassungen nicht von selbst).

Manuell: *Actions → Windows bauen → Run workflow*; ohne Angabe nur
Build-Artefakte (zum Ausprobieren), mit `release_tag` als Release.

## Icons

`branding/icon.ico` (16–256 px), `icon.png`, `logo.png` entstehen mit

```bash
pip install pillow
python3 tools/make-icons.py
```

aus dem PiXX-Media-Logo (`branding/icon.svg` = `favicon.svg`,
`branding/logo.svg` der Website pixx-media.de; Farben `#e5241d`, `#818181`,
Schwarz, Weiß). Die erzeugten Dateien sind eingecheckt.

## Auf eine neue RustDesk-Version gehen

Siehe [`tools/sync-upstream.md`](tools/sync-upstream.md) –
kurz: `tools/sync-upstream.sh <tag>` prüft die Patches und zeigt die
Bauangaben des neuen Upstream-Workflows.

## Grenzen

* **Nur Windows x64.** ARM64-Windows (upstream: eigener Runner, Flutter 3.44)
  ist nicht eingerichtet.
* **macOS** braucht eine Apple-Developer-ID (Developer ID Application),
  Signatur mit Hardened Runtime und **Notarisierung** bei Apple, sonst startet
  das Programm auf aktuellen Macs nicht. Vorbereitet ist nur der Weg: die
  Patches gelten plattformunabhängig (Server, Schlüssel, nur eingehend); ein
  Job nach Vorbild `build-for-macOS` in upstream `flutter-build.yml` mit
  Secrets `MACOS_P12_BASE64`, `MACOS_P12_PASSWORD`, `APPLE_ID`,
  `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` ist ein späterer Schritt. Gebaut wird
  macOS hier nicht.
* **Schnellhilfe „nichts zurücklassen“:** entfernt wird das entpackte
  Programm (`%LOCALAPPDATA%\pixx-fernwartung`). Es bleiben die kleine
  Konfiguration unter `%APPDATA%\PiXX-Fernwartung\` (ID und Schlüsselpaar des
  Geräts, **kein** Kennwort) und Protokolle – sie werden bewusst nicht
  gelöscht, weil dieselben Pfade auch eine Installation auf demselben Rechner
  benutzt. Läuft nach dem Schließen noch ein erhöhter Teil (z. B. nach
  „Als Administrator ausführen“), wird bis zu 10 Minuten gewartet und dann
  aufgegeben; der Rest wird beim nächsten Start mit aufgeräumt.
* Die Schnellhilfe fordert keine Administratorrechte an. Fenster mit
  erhöhten Rechten (UAC) sieht der Techniker erst, wenn der Kunde im
  Verbindungsfenster die Erhöhung zulässt (RustDesk-Standard).
* Der Bau wurde vor der ersten Veröffentlichung noch nie auf GitHub
  ausgeführt; der erste Lauf kann Nacharbeit brauchen (am ehesten bei
  Bridge, MSI und Signatur).
