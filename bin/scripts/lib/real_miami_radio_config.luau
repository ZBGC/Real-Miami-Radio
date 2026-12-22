--!strict
-- Real Miami Radio v1.0.0 - Station Configuration
-- Toggle any station on/off, adjust playback behavior, or add custom station entries.
-- Drop your own .wav tracks into scripts\real_miami_radio\stations\<slug>\ and double-click
-- Sync-Tracks.bat to register them automatically!

local Config = {}

Config.shuffle = true               -- Shuffle user tracks inside each station folder
Config.play_when_in_vehicle = true  -- Automatically play custom tracks when tuned inside a vehicle
Config.play_station_id_first = true -- Play the station's FM bumper jingle when first tuning in
Config.poll_interval_sec = 0.25     -- How often to check active vehicle/radio state (seconds)

Config.stations = {
    {
        slug = "power_96",
        name = "Power 96",
        freq = "96.5 FM",
        genre = "Miami Hip-Hop & Throwbacks",
        tile = "real_miami_radio/tiles/power_96.png",
        enabled = true,
    },
    {
        slug = "y100_miami",
        name = "Y100 Miami",
        freq = "100.7 FM",
        genre = "Top 40 & Pop Hits",
        tile = "real_miami_radio/tiles/y100_miami.png",
        enabled = true,
    },
    {
        slug = "99_jamz",
        name = "99 JAMZ",
        freq = "99.1 FM",
        genre = "Miami Hip-Hop & R&B",
        tile = "real_miami_radio/tiles/99_jamz.png",
        enabled = true,
    },
    {
        slug = "el_zol_1067",
        name = "El Zol 106.7",
        freq = "106.7 FM",
        genre = "Reggaeton, Salsa & Latin Urban",
        tile = "real_miami_radio/tiles/el_zol_1067.png",
        enabled = true,
    },
    {
        slug = "miami_vice_80s",
        name = "Miami Vice 80s FM",
        freq = "88.4 FM",
        genre = "1980s Synthwave & Classic Hits",
        tile = "real_miami_radio/tiles/miami_vice_80s.png",
        enabled = true,
    },
}

return Config
