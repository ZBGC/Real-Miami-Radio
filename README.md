# Real Miami Radio (v1.0.0)

**Real-world Miami radio stations right on GTA VI's native radio wheel — built for VISE 0.9.5+ / VODKA (no ViceHook required).**

![Real Miami Radio Wheel Stations](docs/radio_preview.png)

## Features
- **5 Iconic Miami Radio Stations** registered directly on the native GTA VI radio wheel via `vise.gameui.radio.station_add` + `vise.gameui.radio.tile_set`:
  - **Power 96** (`96.5 FM`) — Miami Hip-Hop, Bass & Throwbacks *(official logo tile)*
  - **Y100 Miami** (`100.7 FM`) — Top 40 & Pop Hits *(official logo tile)*
  - **99 JAMZ** (`99.1 FM`) — Miami Hip-Hop & R&B *(official logo tile)*
  - **El Zol 106.7** (`106.7 FM`) — Reggaetón, Salsa & Latin Urban *(official logo tile)*
  - **Miami Vice 80s FM** (`88.4 FM`) — 1980s Synthwave & Classic Miami Vice Hits *(custom Outrun neon tile)*
- **Drop-In Custom Music Folders**: Drop your own `.wav` tracks (or `.mp3`/`.ogg`/`.flac` if `ffmpeg` is installed) into `scripts\real_miami_radio\stations\<station>\` and double-click **`Sync-Tracks.bat`** — no manual Lua editing required!
- **Built-in Royalty-Free FM Station-ID Bumpers**: Every station ships with a crisp synthesized FM station-ID jingle (`station_id.wav`) so you can test playback out of the box.
- **Zero Text-Override & Zero `picture_bind` Impact**: Uses `0` text-label slots and `0` `picture_bind` slots — 100% compatible with the entire **Real Florida Overhaul** suite (`Real-South-Florida`, `Real-Miami-Signage`, `Real-Apps-VI`, `Real-Brands-VI`).

## Installation (1-Click)
1. Extract the release zip anywhere.
2. Double-click **`Install.bat`** (auto-detects your VODKA / VISE runner folder).
3. Launch GTA VI through VODKA, hop into a car, and open the radio wheel!

## Adding Your Own Songs
1. Open `<VODKA>\scripts\real_miami_radio\stations\` and pick any station folder:
   - `power_96\`
   - `y100_miami\`
   - `99_jamz\`
   - `el_zol_1067\`
   - `miami_vice_80s\`
2. Drop `.wav` tracks (16-bit 44.1 kHz stereo recommended) into the folder. *(If you have `ffmpeg` installed, `.mp3`, `.ogg`, `.flac`, and `.m4a` files are automatically converted to `.wav`!)*
3. Double-click **`Sync-Tracks.bat`** to refresh `scripts\lib\real_miami_radio_tracks.luau`.

## Configuration
Edit `<VODKA>\scripts\lib\real_miami_radio_config.luau` to toggle individual stations on/off, toggle shuffle, or turn station-ID bumpers on/off.

## Uninstall
Double-click **`Uninstall.bat`**.

## Part of the Real Miami Suite
- **[Real Florida Overhaul (All-in-One Pack)](https://github.com/ZBGC/Real-Florida-Overhaul)**
- **[Real South Florida](https://github.com/ZBGC/Real-South-Florida)** — 312 real place/road names (10 languages) + 10 custom map blips
- **[Real Miami Signs](https://github.com/ZBGC/Real-Miami-Signage)** — 98 native `.dgtex` Miami signs, Florida plates, police seals & Metrorail
- **[Real Apps VI](https://github.com/ZBGC/Real-Apps-VI)** — Full real-world smartphone rebrand (10 languages + 48 `.dgtex` icons/wallpapers)
- **[Real Brands VI](https://github.com/ZBGC/Real-Brands-VI)** — 282 real car makes/models & firearms + 109 `.dgtex` badges, gauges, ammo & Miami sports jerseys

## License
MIT License — see [LICENSE](LICENSE).
