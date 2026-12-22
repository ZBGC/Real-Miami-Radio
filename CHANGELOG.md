# Changelog

## v1.0.0
- Initial standalone release of **Real Miami Radio** for VISE 0.9.5+ / VODKA.
- Registers 5 iconic Miami radio stations onto GTA VI's native radio wheel (`Power 96`, `Y100 Miami`, `99 JAMZ`, `El Zol 106.7`, `Miami Vice 80s FM`) with crisp 256×256 station tiles built from official station logos.
- Added `vise.audio` drop-in track player with shuffle, station-ID FM synth bumpers, and automatic `Sync-Tracks.bat` playlist builder (supports `.wav` + optional auto-convert from `.mp3`/`.ogg`/`.flac` via `ffmpeg`).
- Clean `vise.on_unload` teardown (`station_remove`, `picture_release`, `audio.stop`).
