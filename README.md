**Sprache / Language:** [Deutsch](#deutsch) · [English](#english)

<a id="deutsch"></a>

# Playtube Legacy (Deutsch)

> **Dieses Repo ist jetzt „Playtube Legacy“.** Das neue Playtube (3.x) kommt aus
> [playtube-onyx](https://github.com/fojadrachi/playtube-onyx) und von https://playtube.fojadrachi.de.
> Installierte Playtube-Versionen bekommen 3.0.0 als letztes Update über GitHub. Playtube Legacy
> (2.19.0) ist der letzte Build dieser App: ohne Updater, mit eigenem Ordner neben Playtube 3, Download
> auf https://playtube.fojadrachi.de. Es wird nicht mehr weiterentwickelt.

Eigenständige Desktop-App für YouTube & YouTube Music unter **Windows** und – seit 2.16.0 – **Linux**.
Seit Version 2.0.0 in **Rust** (Oberfläche mit [Slint](https://slint.dev)); die Seiten zeigt unter
Windows die **Microsoft-Edge-Engine (WebView2)** – damit laufen auch selbst hochgeladene Songs in
YouTube Music –, unter Linux **WebKitGTK**.

- **Zwei Tabs** – YouTube und YouTube Music parallel, Musik spielt im Hintergrund weiter.
- **Playtube-Ansicht** – YouTube Music mit eigener Oberfläche im Spotify-Stil (Startseite, Suche, Bibliothek, Player-Leiste, Warteschlange); Premium bleibt erhalten.
- **Login** – eigenes, dauerhaftes Profil (`%APPDATA%\Playtube`), einmal bei Google anmelden.
- **Discord Rich Presence** – Titel, Kanal/Interpret, Fortschritt und Link-Button im Discord-Profil.
- **Audioausgabe pro Tab** – YouTube und YouTube Music auf verschiedene Geräte (z. B. Sonar-Kanäle).
- **Steuerung vom Handy** – mit Playtube für Android im selben WLAN, wie Spotify Connect.
- **Playtube Jam** – gemeinsam hören wie bei Spotify Jam: Freunde per Link/QR einladen, jeder hört synchron auf dem eigenen Gerät.
- **Fernsteuerung** – lokal per Named Pipe (Linux: Unix-Socket), z. B. über das Stream-Dock-Plugin.
- **System-Tray** – Schließen versteckt nur das Fenster, Play/Pause/Skip und Beenden im Tray-Menü.
- **Sprache** – Deutsch oder Englisch (US), im Einstellungen-Tab umschaltbar.
- **Automatische Updates** über die [GitHub Releases](https://github.com/fojadrachi/Playtube/releases).

## Installation

`Playtube-Legacy-Setup-2.19.0.exe` von https://playtube.fojadrachi.de laden und starten.
Voraussetzung: Windows 10/11 mit WebView2-Runtime (unter Windows 11 vorhanden). Das Setup installiert
pro Benutzer nach `%LOCALAPPDATA%\Programs\Playtube Legacy` (keine Adminrechte, eigene AppId) und lässt
Playtube 3 in Ruhe. Einstellungen und Login liegen weiter in `%APPDATA%\Playtube`.

## Linux

Ab 2.16.0 enthält jedes Release zusätzlich eine Linux-Version (x86_64):

- **`playtube_<Version>_amd64.deb`** für Debian/Ubuntu/Mint (ab Ubuntu 22.04):
  `sudo apt install ./playtube_<Version>_amd64.deb` – zieht WebKitGTK 4.1 und GTK 3 mit, legt Playtube
  ins Startmenü und meldet `playtube://`-Links (Jam-Einladungen) an.
- **`Playtube-<Version>-x86_64.AppImage`** für andere Distributionen: ausführbar machen
  (`chmod +x`) und starten. Das AppImage bringt nur Playtube selbst mit; WebKitGTK 4.1 und GTK 3
  müssen installiert sein (z. B. Fedora `webkit2gtk4.1`, Arch `webkit2gtk-4.1`). Es aktualisiert
  sich selbst wie die Windows-Version.

Unterschiede zu Windows:

- Daten und Login liegen in `~/.config/Playtube` (bzw. `$XDG_CONFIG_HOME/Playtube`).
- Playtube läuft unter X11; in einer Wayland-Sitzung automatisch über XWayland (wry kann die
  Browseransicht nur unter X11 in das Fenster einbetten).
- Tray-Symbol über AppIndicator (`libayatana-appindicator3-1`); unter GNOME braucht es dafür die
  Erweiterung „AppIndicator and KStatusNotifierItem Support“.
- „Mit dem System starten“ legt `~/.config/autostart/playtube.desktop` an (nur beim installierten
  Paket bzw. AppImage).
- Der Playtube-Ton (Discord-Bot im Jam, „Für Discord-Streams“) läuft über `pacat`
  (PulseAudio/PipeWire, Paket `pulseaudio-utils`); „Automatisch“ erkennt Discord im Sprachkanal über
  `pactl`. Eine Audioausgabe pro Tab gibt es unter Linux nicht – nur die Systemausgabe.
- Noch nicht unter Linux: globale Medientasten (folgt über MPRIS). Das .deb aktualisiert sich nicht
  selbst – Playtube zeigt neue Versionen an und öffnet die Release-Seite.

## Updates

Playtube Legacy hat keinen Updater mehr und fragt nichts mehr bei GitHub ab. Bis 2.18.0 holte sich
Playtube Updates über `releases/latest` von GitHub; darüber bekommen diese Versionen Playtube 3.0.0.

## Steuerung vom Handy

1. Im Einstellungen-Tab „Steuerung vom Handy im selben WLAN erlauben“ einschalten und speichern.
   Windows fragt einmal nach der Firewall – für private Netzwerke erlauben.
2. „Handy koppeln“: Playtube zeigt einen 6-stelligen Code (2 Minuten gültig).
3. In der Android-App auf den runden Knopf am rechten Rand tippen, den PC wählen, Code eingeben.

Technik ([src/lan.rs](src/lan.rs)): TCP-Port 47811, Suche per UDP-Broadcast an Port 47812, dasselbe
Zeilenprotokoll wie die Stream-Dock-Steuerung, davor `pair`/`hello` mit Token. Standardmäßig aus;
nur Geräte aus privaten Netzen und nur nach Kopplung; gespeichert wird nur ein SHA-256 des Tokens.

## Playtube-Ansicht (YouTube Music im Spotify-Stil)

Im Tab YouTube Music zeigt Playtube standardmäßig eine eigene Oberfläche: Seitenleiste (Startseite,
Suchen, Bibliothek mit Lieblingssongs und Playlists), Regale mit Karten, Album-/Playlist-Seiten mit
Songliste, Player-Leiste und Warteschlange. Die Daten kommen über dieselbe Schnittstelle, die
music.youtube.com selbst nutzt (InnerTube, [src/ytm.rs](src/ytm.rs)), mit dem Login des Tabs
(Cookies der WebView, `SAPISIDHASH`). Abgespielt wird weiterhin im echten YouTube-Music-Player
– er liegt dabei außerhalb des sichtbaren Bereichs –, deshalb bleiben Premium, eigene Uploads und
Verlauf erhalten. Oberfläche: [ui/music.slint](ui/music.slint), Anbindung: [src/music.rs](src/music.rs).
Die Original-Seite von YouTube Music wird nicht mehr angezeigt – außer zum Anmelden: „Anmelden“
öffnet die Google-Anmeldung im Tab, nach der Weiterleitung zu music.youtube.com (oder über „Fertig“)
geht es automatisch zurück.

## Playtube Jam

Tab **Jam**: Namen eingeben, **Jam starten** oder einen Code/Einladungslink eingeben und
**Beitreten**. Einladen per Link (kopieren) oder QR-Code; Freunde machen mit Playtube am PC,
Playtube für Android oder im Browser mit. Gespielt wird im YouTube-Music-Tab, den Playtube mit dem
Jam synchron hält (Position, Pause, Titelwechsel). Host bzw. alle mit Steuerrecht steuern auch über
den Tab selbst, das Tray, das Stream Dock und das Handy. Songs kommen per Link/Video-ID, als Video
aus dem YouTube-Tab oder – falls am Server freigeschaltet – über die Suche. Einladungslinks
`playtube://sync/<CODE>` öffnen Playtube direkt (das Setup registriert das Protokoll).
Ganze **Playlists und Alben** gehen auch: Playlist-Link ins Feld einfügen. In der Playtube-Ansicht
von YouTube Music erscheint während eines Jams beim Darüberfahren ein **„+ Jam“**-Knopf an jedem
Song, Album und jeder Playlist (auch eigene, private Playlists) und oben auf der Album-/Playlist-Seite.
Sind mehrere Songs in der Warteschlange, läuft der nächste automatisch weiter – der Server kennt die
Länge jedes Songs und schaltet auch dann weiter, wenn gerade niemand zuhört.

Technik: [src/jam.rs](src/jam.rs) (Protokoll, Sync-Logik mit Tests, WebSocket über
tokio-tungstenite/rustls) und [src/jam_ui.rs](src/jam_ui.rs); der Dienst selbst liegt im eigenen
Projekt `playtube-jam` (Cloudflare Worker). Server änderbar über `"jam": {"server": "…"}` in der
`config.json` (Standard `https://sync.fojadrachi.de`).

## Diagnosedaten

Damit Fehler schneller gefunden werden, schickt Playtube **standardmäßig** kurz nach dem Start und
höchstens alle 6 Stunden die neuen Zeilen aus `%APPDATA%\Playtube\logs\playtube.log` (Fehler,
Abstürze, Verbindungsprobleme) mit Version, Windows-Version und einer zufälligen Kennung an den
Playtube-Dienst (`/api/diag` im Projekt `playtube-jam`). Vorher entfernt
[src/diag.rs](src/diag.rs) Cookies, Tokens, E-Mail-Adressen, URL-Parameter, Video-IDs und den
Windows-Benutzernamen; die Debug-Zeilen mit Songtiteln bleiben ganz weg. Abschalten unter
*Einstellungen › Diagnose* (`"diagnostics": {"enabled": false}` in der `config.json`); dort sendet
**Jetzt senden** sofort und zeigt die Kennung der Installation. Gespeichert wird 30 Tage.

## Playtube-Ton (Discord-Streams, Sonar)

WebView2 spielt den Ton nicht in `Playtube.exe`, sondern im Hilfsprozess `msedgewebview2.exe` ab – den
ordnet Windows nicht Playtubes Prozessbaum zu (gemessen: Prozess-Loopback auf Playtube.exe = Stille).
Deshalb hörten Discord-Zuschauer beim Teilen des Fensters nichts, und Sonar zeigte „MSEDGEWEBVIEW2“.
Mit „Tonausgabe: Für Discord-Streams“ (Einstellungen › Audioausgabe; Standard ist „Normal“) greift
[src/js/audio_tap.js](src/js/audio_tap.js) den Ton der Video-Elemente per Web Audio ab (die Edge-Engine
selbst bleibt stumm) und schickt ihn an [src/relay.rs](src/relay.rs), das ihn per WASAPI aus Playtube.exe
auf dem eingestellten Gerät ausgibt (etwa 70 ms Vorlauf).

## Medientasten

Die Medientasten der Tastatur (Play/Pause, Weiter, Zurück, Stopp) steuern Playtube – auch wenn das Fenster im
Hintergrund oder nur im Tray ist. Playtube reagiert nur, wenn gerade ein Video bzw. Song geladen ist, und lässt
die Tasten für andere Programme durch. Im Jam gehen sie an den Jam (wie der Tray). Abschalten unter
*Einstellungen › Allgemein* (`"media_keys": false` in der `config.json`). Code:
[src/media_keys.rs](src/media_keys.rs) (Low-Level-Tastatur-Hook; Chromiums eigene Medientasten-Behandlung ist
abgeschaltet, damit nichts doppelt ankommt).

## Fernsteuerung (Stream Dock)

Named Pipe `\\.\pipe\Playtube.Remote.Playtube` (Linux: Unix-Socket
`$XDG_RUNTIME_DIR/Playtube.Remote.Playtube.sock`), eine JSON-Nachricht pro Zeile, z. B.
`{"id":1,"cmd":"play_pause","target":"auto"}`. Befehle: `status`, `show`, `switch_tab`, `play_pause`,
`play`, `pause`, `next`, `previous`, `seek`, `volume_change`, `set_volume`, `mute_toggle`, `like`,
`dislike`, `shuffle`, `repeat`, `list_playlists`, `play_playlist`, `playlist_cover` (Cover einer Playlist, z. B. für die Stream-Dock-Tasten), `queue` (Warteschlange als Liste), `play_queue_item` (Titel per Index 0–199 abspielen), `sleep_timer` (Minuten, 0 = aus, -1 = Songende), `history` (zuletzt gehörte Songs), `play_video` (Song per Video-ID), `mini_player` (feste Whitelist, siehe
[src/remote.rs](src/remote.rs)). Abschalten: `"remote_control": {"enabled": false}` in `config.json`.

## Entwicklung

```powershell
cargo run                       # Debug-Start
cargo test                      # Unit-Tests (Protokoll, Kopplung, Pipe, TCP, Updater, Skripte)
.\build-release.ps1             # dist\Playtube-Setup-<v>.exe (braucht Inno Setup 6)
```

Linux (Debian/Ubuntu):

```bash
sudo apt install libwebkit2gtk-4.1-dev libgtk-3-dev libayatana-appindicator3-dev libxdo-dev libfontconfig1-dev libxkbcommon-dev
cargo test
./build-linux.sh                # dist/playtube_<v>_amd64.deb und dist/Playtube-<v>-x86_64.AppImage
```

Die Symbole der Oberfläche zeichnet Windows mit „Segoe MDL2 Assets“; unter Linux nimmt Playtube die
eingebettete Schrift `assets/PlaytubeIcons.ttf` (Material Icons, Apache 2.0, gleiche Zeichencodes;
neu bauen mit `assets/linux/make-icon-font.py`).

Mit `PLAYTUBE_DATA_DIR=<Ordner>` nutzt Playtube einen eigenen Datenordner (getrennt von der
installierten App, auch eigene Pipe-Namen) – zum Testen. Diagnose-Log: `<Datenordner>\logs\playtube.log`.

| Datei | Aufgabe |
|---|---|
| `src/main.rs` | Fenster, Tabs, Tray, Einstellungen, Verbindung aller Teile |
| `src/browser.rs` | Browser-Tab: WebView2 bzw. WebKitGTK (Profil, Vollbild, Audio-Ausgabe, Gerätenamen-Freigabe) |
| `src/linux.rs` | Linux: X11 erzwingen, GTK-Ereignisse in der Slint-Schleife abarbeiten |
| `src/scripts.rs`, `src/js/` | JavaScript für Wiedergabestand, Steuerung, Playlists, Audio |
| `src/remote.rs` | Fernsteuerungsprotokoll + Named Pipe bzw. Unix-Socket |
| `src/media_keys.rs` | Medientasten der Tastatur (Tastatur-Hook) |
| `src/lan.rs` | Steuerung vom Handy (Kopplung, TCP, UDP-Suche) |
| `src/discord.rs` | Discord Rich Presence |
| `src/updater.rs` | Updates über GitHub-Releases |
| `src/config.rs`, `src/i18n.rs` | `config.json`, Texte Deutsch/Englisch |
| `ui/app.slint` | Oberfläche |
| `installer/Playtube.iss` | Setup (feste AppId) |

## Eine neue Version veröffentlichen

Keine neuen Versionen mehr. `build-release.ps1` baut `dist\Playtube-Legacy-Setup-<Version>.exe`;
verteilt wird es nur über playtube.fojadrachi.de, nie als GitHub-Release (sonst bekämen alte Playtube-
Versionen Legacy statt Playtube 3). Der Release-Workflow läuft nur noch von Hand.

Playtube ist ein privates Projekt und steht in keiner Verbindung zu Google, YouTube oder Discord.

---

<a id="english"></a>

# Playtube Legacy (English)

> **This repo is now “Playtube Legacy”.** The new Playtube (3.x) comes from
> [playtube-onyx](https://github.com/fojadrachi/playtube-onyx) and https://playtube.fojadrachi.de.
> Installed Playtube versions get 3.0.0 as their last update via GitHub. Playtube Legacy (2.19.0) is the
> final build of this app: no updater, its own folder next to Playtube 3, download at
> https://playtube.fojadrachi.de. It is no longer developed.

A standalone desktop app for YouTube & YouTube Music on **Windows** and – since 2.16.0 – **Linux**.
Since version 2.0.0 written in **Rust** (UI with [Slint](https://slint.dev)); on Windows pages are
rendered by the **Microsoft Edge engine (WebView2)** – so your own uploads in YouTube Music play too –,
on Linux by **WebKitGTK**.

- **Two tabs** – YouTube and YouTube Music side by side, music keeps playing in the background.
- **Login** – its own persistent profile (`%APPDATA%\Playtube`), sign in to Google once.
- **Discord Rich Presence** – title, channel/artist, progress and a link button in your profile.
- **Audio output per tab** – send YouTube and YouTube Music to different devices.
- **Control from your phone** – with Playtube for Android on the same Wi-Fi, like Spotify Connect.
- **Playtube view** – YouTube Music with its own Spotify-like interface (home, search, library, player bar, queue); Premium is kept.
- **Playtube Jam** – listen together like Spotify Jam: invite friends via link/QR, everyone listens in sync on their own device.
- **Remote control** – local named pipe (Linux: Unix socket), e.g. for the Stream Dock plugin.
- **System tray** – closing only hides the window; play/pause/skip and quit in the tray menu.
- **Language** – German or English (US), switchable in the Settings tab.
- **Automatic updates** via [GitHub Releases](https://github.com/fojadrachi/Playtube/releases).

## Installation

Download and run `Playtube-Legacy-Setup-2.19.0.exe` from https://playtube.fojadrachi.de. Requires
Windows 10/11 with the WebView2 runtime (included in Windows 11). It installs per user to
`%LOCALAPPDATA%\Programs\Playtube Legacy` (no admin rights, its own AppId) and leaves Playtube 3 alone.
Settings and login stay in `%APPDATA%\Playtube`.

## Linux

From 2.16.0 on, every release also contains a Linux version (x86_64):

- **`playtube_<version>_amd64.deb`** for Debian/Ubuntu/Mint (Ubuntu 22.04 or newer):
  `sudo apt install ./playtube_<version>_amd64.deb` – pulls in WebKitGTK 4.1 and GTK 3, adds Playtube to
  the app menu and registers `playtube://` links (jam invites).
- **`Playtube-<version>-x86_64.AppImage`** for other distributions: make it executable (`chmod +x`) and
  run it. The AppImage only contains Playtube itself; WebKitGTK 4.1 and GTK 3 must be installed (e.g.
  Fedora `webkit2gtk4.1`, Arch `webkit2gtk-4.1`). It updates itself like the Windows version.

Differences to Windows:

- Data and login live in `~/.config/Playtube` (or `$XDG_CONFIG_HOME/Playtube`).
- Playtube runs on X11; in a Wayland session automatically through XWayland (wry can only embed the
  browser view into the window on X11).
- Tray icon via AppIndicator (`libayatana-appindicator3-1`); GNOME needs the "AppIndicator and
  KStatusNotifierItem Support" extension.
- "Start with the system" creates `~/.config/autostart/playtube.desktop` (installed package or AppImage
  only).
- The Playtube sound (Discord bot in the jam, "For Discord streams") goes through `pacat`
  (PulseAudio/PipeWire, package `pulseaudio-utils`); "Automatic" detects Discord in a voice channel via
  `pactl`. There is no per-tab audio output on Linux – only the system output.
- Not on Linux yet: global media keys (coming via MPRIS). The .deb does not update itself – Playtube
  shows new versions and opens the releases page.

## Updates

Playtube Legacy has no updater and no longer contacts GitHub. Up to 2.18.0 Playtube fetched updates
from GitHub's `releases/latest`; that is how those versions receive Playtube 3.0.0.

## Control from your phone

1. In the Settings tab, turn on “Allow control from a phone on the same Wi-Fi” and save. Windows asks
   once about the firewall – allow it for private networks.
2. “Pair phone”: Playtube shows a 6-digit code (valid for 2 minutes).
3. In the Android app, tap the round button on the right edge, pick the PC and enter the code.

Implementation ([src/lan.rs](src/lan.rs)): TCP port 47811, discovery via UDP broadcast to port 47812,
the same line protocol as the Stream Dock control, preceded by `pair`/`hello` with a token. Off by
default; only private networks and only after pairing; only a SHA-256 of the token is stored.

## Playtube Jam

**Jam** tab: enter your name, **Start jam** or enter a code/invite link and **Join**. Invite via
link (copy) or QR code; friends join with Playtube for PC, Playtube for Android or in the browser.
Playback happens in the YouTube Music tab, which Playtube keeps in sync with the jam. With control
rights, the tab itself, the tray, the Stream Dock and the phone control the jam. `playtube://sync/<CODE>`
links open Playtube directly. Whole **playlists and albums** work too (paste a playlist link). In the
Playtube view of YouTube Music, a **"+ Jam"** button appears on hover on every song, album and
playlist (including your own private playlists) and at the top of album/playlist pages while you are
in a jam. With several songs queued, the next one starts automatically – the server knows each song's
length and advances even when nobody is listening. Code: [src/jam.rs](src/jam.rs), [src/jam_ui.rs](src/jam_ui.rs); the
service lives in the separate `playtube-jam` project.

## Diagnostics

To find bugs faster, Playtube sends the new lines of `%APPDATA%\Playtube\logs\playtube.log`
(errors, crashes, connection problems) with version, Windows version and a random ID to the Playtube
service (`/api/diag` in the `playtube-jam` project) **by default** – shortly after start and at most
every 6 hours. [src/diag.rs](src/diag.rs) strips cookies, tokens, e-mail addresses, URL parameters,
video IDs and the Windows user name first; debug lines with song titles are never sent. Turn it off
under *Settings › Diagnostics* (`"diagnostics": {"enabled": false}` in `config.json`); **Send now**
sends immediately and shows the installation ID. Reports are kept for 30 days.

## Media keys

The keyboard media keys (play/pause, next, previous, stop) control Playtube – also when the window is in the
background or only in the tray. Playtube only reacts while a video or song is loaded and passes the keys on to
other programs. In a jam they go to the jam (like the tray). Turn off under *Settings › General*
(`"media_keys": false` in `config.json`). Code: [src/media_keys.rs](src/media_keys.rs).

## Remote control (Stream Dock)

Named pipe `\\.\pipe\Playtube.Remote.Playtube` (Linux: Unix socket
`$XDG_RUNTIME_DIR/Playtube.Remote.Playtube.sock`), one JSON message per line, e.g.
`{"id":1,"cmd":"play_pause","target":"auto"}`. Commands are a fixed whitelist (including `list_playlists`, `play_playlist`, `playlist_cover`, `queue`, `play_queue_item`, `sleep_timer`, `history`, `play_video`, `mini_player`), see
[src/remote.rs](src/remote.rs). Disable with `"remote_control": {"enabled": false}` in `config.json`.

## Development

```powershell
cargo run                       # debug start
cargo test                      # unit tests
.\build-release.ps1             # dist\Playtube-Setup-<v>.exe (needs Inno Setup 6)
```

Linux (Debian/Ubuntu):

```bash
sudo apt install libwebkit2gtk-4.1-dev libgtk-3-dev libayatana-appindicator3-dev libxdo-dev libfontconfig1-dev libxkbcommon-dev
cargo test
./build-linux.sh                # dist/playtube_<v>_amd64.deb and dist/Playtube-<v>-x86_64.AppImage
```

On Windows the UI symbols use "Segoe MDL2 Assets"; on Linux Playtube uses the embedded font
`assets/PlaytubeIcons.ttf` (Material Icons, Apache 2.0, same code points; rebuild with
`assets/linux/make-icon-font.py`).

`PLAYTUBE_DATA_DIR=<folder>` makes Playtube use its own data folder (and pipe names) for testing.
Diagnostic log: `<data folder>\logs\playtube.log`.

## Publishing a new version

No new versions. `build-release.ps1` builds `dist\Playtube-Legacy-Setup-<version>.exe`; it is only
distributed via playtube.fojadrachi.de, never as a GitHub release (old Playtube versions would otherwise
get Legacy instead of Playtube 3). The release workflow only runs by hand.

Playtube is a private project and not affiliated with Google, YouTube or Discord.
