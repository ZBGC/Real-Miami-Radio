--!strict
-- Real Miami Radio v1.0.0
-- Adds 5 iconic real-world Miami radio stations onto GTA VI's native radio wheel
-- (Power 96, Y100 Miami, 99 JAMZ, El Zol 106.7, Miami Vice 80s FM) with official station tiles
-- via VISE 0.9.5's vise.gameui.radio.station_add / tile_set + custom drop-in .wav playback!
-- License: MIT

local VERSION = "1.0.0"
local TAG = "[RealMiamiRadio] "

local ok_cfg, Config = pcall(require, "real_miami_radio_config")
if not ok_cfg or type(Config) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/real_miami_radio_config.luau: " .. tostring(Config))
    return
end

local ok_trk, Tracks = pcall(require, "real_miami_radio_tracks")
if not ok_trk or type(Tracks) ~= "table" then
    Tracks = {}
end

type RegisteredStation = {
    slug: string,
    name: string,
    id: number,
    hash: number,
    picture_key: string?,
    track_idx: number,
}

local registered: { RegisteredStation } = {}
local by_hash: { [number]: RegisteredStation } = {}
local init_done = false
local init_retry_timer = 0.0
local init_attempts = 0
local poll_accum = 0.0

local current_station: RegisteredStation? = nil
local active_audio_handle: any = nil

local function stop_audio()
    if active_audio_handle ~= nil then
        local aud = (vise :: any).audio
        if type(aud) == "table" and type(aud.stop) == "function" then
            pcall(aud.stop, active_audio_handle)
        end
        active_audio_handle = nil
    end
end

local function is_audio_playing(): boolean
    if active_audio_handle == nil then
        return false
    end
    local aud = (vise :: any).audio
    if type(aud) == "table" and type(aud.playing) == "function" then
        local ok, res = pcall(aud.playing, active_audio_handle)
        if ok and res == true then
            return true
        end
    end
    return false
end

local function pick_next_track(st: RegisteredStation, first_tune: boolean): string?
    local list = (Tracks :: any)[st.slug]
    if type(list) ~= "table" or #list == 0 then
        return nil
    end
    if #list == 1 then
        return list[1]
    end
    -- Separate station_id bumper from music tracks when the player has added songs
    local music: { string } = {}
    local bumper: string? = nil
    for _, p in ipairs(list) do
        if type(p) == "string" and #p > 0 then
            if string.find(string.lower(p), "station_id%.wav$") then
                bumper = p
            else
                table.insert(music, p)
            end
        end
    end
    if first_tune and (Config :: any).play_station_id_first == true and bumper ~= nil and #music > 0 then
        return bumper
    end
    local pool = if #music > 0 then music else list
    if (Config :: any).shuffle == true and #pool > 1 then
        local next_idx = math.random(1, #pool)
        if next_idx == st.track_idx then
            next_idx = (next_idx % #pool) + 1
        end
        st.track_idx = next_idx
        return pool[next_idx]
    else
        st.track_idx = (st.track_idx % #pool) + 1
        return pool[st.track_idx]
    end
end

local function play_station_track(st: RegisteredStation, first_tune: boolean)
    stop_audio()
    local aud = (vise :: any).audio
    if type(aud) ~= "table" or type(aud.play) ~= "function" then
        return
    end
    local path = pick_next_track(st, first_tune)
    if path == nil then
        return
    end
    local ok, h = pcall(aud.play, path)
    if ok and h ~= nil and h ~= false then
        active_audio_handle = h
    end
end

local function try_register_stations(): boolean
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.available) ~= "function" then
        return false
    end
    if not g.available() then
        return false
    end
    if type(g.radio) ~= "table" or type(g.radio.station_add) ~= "function" then
        vise.log(TAG .. "WARN: vise.gameui.radio.station_add not available on this host")
        return true -- stop retrying
    end

    local stations_cfg = (Config :: any).stations
    if type(stations_cfg) ~= "table" then
        return true
    end

    local added = 0
    local failed = 0
    for _, st in ipairs(stations_cfg) do
        if type(st) == "table" and st.enabled ~= false and type(st.name) == "string" and #st.name > 0 then
            local pic_key: string? = nil
            if type(st.tile) == "string" and #st.tile > 0 and type(g.picture_load) == "function" then
                local ok_p, key, _err_p = pcall(g.picture_load, st.tile, "rmr_tile_" .. tostring(st.slug))
                if ok_p and type(key) == "string" and #key > 0 then
                    pic_key = key
                end
            end

            local ok_add, id, err_add = pcall(g.radio.station_add, st.name, pic_key)
            if ok_add and type(id) == "number" then
                if pic_key ~= nil and type(g.radio.tile_set) == "function" then
                    pcall(g.radio.tile_set, id, pic_key)
                end
                local name_hash = 0
                if type((vise :: any).joaat) == "function" then
                    local ok_h, hv = pcall((vise :: any).joaat, st.name)
                    if ok_h and type(hv) == "number" then
                        name_hash = hv
                    end
                end
                local rec: RegisteredStation = {
                    slug = tostring(st.slug),
                    name = st.name,
                    id = id,
                    hash = name_hash,
                    picture_key = pic_key,
                    track_idx = 0,
                }
                table.insert(registered, rec)
                if name_hash ~= 0 then
                    by_hash[name_hash] = rec
                end
                by_hash[id] = rec
                added += 1
            else
                if pic_key ~= nil and type(g.picture_release) == "function" then
                    pcall(g.picture_release, pic_key)
                end
                failed += 1
                vise.log(string.format("%sWARN: station_add(%s) refused: %s", TAG, st.name, tostring(err_add or id)))
            end
        end
    end

    vise.log(string.format("%sv%s loaded: %d Miami radio station(s) added to native wheel (%d failed)",
        TAG, VERSION, added, failed))
    return true
end

local function poll_radio_playback()
    if #registered == 0 or (Config :: any).play_when_in_vehicle == false then
        return
    end
    local nat = (vise :: any).native
    if type(nat) ~= "table" or type(nat.available) ~= "function" or not nat.available() then
        return
    end

    -- Check if player is currently inside a vehicle
    local ok_ped, ped = pcall(nat.call, "PLAYER::PLAYER_PED_ID", "->h")
    if not ok_ped or ped == nil then
        stop_audio()
        current_station = nil
        return
    end
    local ok_in, in_veh = pcall(nat.call, "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if not ok_in or in_veh ~= true then
        if current_station ~= nil then
            stop_audio()
            current_station = nil
        end
        return
    end

    local ok_st, st_hash = pcall(nat.call, "AUDIO::_GET_PLAYER_RADIO_STATION_HASH", "->u32")
    local matched = if ok_st and type(st_hash) == "number" then by_hash[st_hash] else nil
    if matched == nil then
        if current_station ~= nil then
            stop_audio()
            current_station = nil
        end
        return
    end

    if current_station ~= matched then
        current_station = matched
        play_station_track(matched, true)
    elseif not is_audio_playing() then
        -- Advance to next track when current track finishes (only loop if user added music tracks)
        local list = (Tracks :: any)[matched.slug]
        if type(list) == "table" and #list > 1 then
            play_station_track(matched, false)
        end
    end
end

vise.on_tick(function(dt: number)
    local step = if type(dt) == "number" and dt > 0 and dt < 1 then dt else 0.016
    if not init_done then
        init_retry_timer += step
        if init_attempts == 0 or init_retry_timer >= 0.5 then
            init_retry_timer = 0.0
            init_attempts += 1
            if try_register_stations() or init_attempts >= 60 then
                init_done = true
            end
        end
        return
    end

    poll_accum += step
    local interval = (Config :: any).poll_interval_sec or 0.25
    if poll_accum >= interval then
        poll_accum = 0.0
        poll_radio_playback()
    end
end)

vise.on_unload(function(reason: string)
    stop_audio()
    current_station = nil
    if reason == "shutdown" then
        return
    end
    local g = (vise :: any).gameui
    if type(g) == "table" then
        for _, st in ipairs(registered) do
            if type(g.radio) == "table" and type(g.radio.station_remove) == "function" then
                pcall(g.radio.station_remove, st.id)
            end
            if st.picture_key ~= nil and type(g.picture_release) == "function" then
                pcall(g.picture_release, st.picture_key)
            end
        end
    end
    vise.log(string.format("%sunloaded: removed %d Miami radio station(s)", TAG, #registered))
end)
