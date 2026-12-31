/// scr_settings — persistent game settings (audio volumes, accessibility)
// Settings are NOT run state (PRD 4.4 saves are level-end only), so they live
// in their own small file: game_save_id + "settings.json", written on exit
// from the settings screen. Values are clamped to a 0.05 grid on load and on
// set so hand-edited files can't produce odd numbers.
//
// global.settings fields:
//   master     0..1 — multiplies every bus (applied in scr_audio)
//   music      0..1 — multiplies the music bus
//   sfx        0..1 — multiplies the SFX bus
//   screenshake  bool — PRD 12: toggleable screenshake. No shake system
//               exists yet; the preference is stored and will be read by it.

#macro SETTINGS_VOL_STEP 0.05

function scr_settings_load() {
    if (variable_global_exists("settings")) exit;   // already loaded this run
    global.settings = {
        master     : 1,
        music      : 1,
        sfx        : 1,
        screenshake: true
    };
    var _path = game_save_id + "settings.json";
    if (file_exists(_path)) {
        var _raw = "";
        var _fh = file_text_open_read(_path);
        while (!file_text_eof(_fh)) _raw += file_text_readln(_fh);
        file_text_close(_fh);
        if (string_length(_raw) > 0) {
            var _data = json_parse(_raw);
            if (is_struct(_data)) scr_settings_merge(_data);
        }
    }
    scr_music_refresh_gain();
}

function scr_settings_merge(_data) {
    if (variable_struct_exists(_data, "master"))
        global.settings.master = scr_settings_clamp_vol(_data.master);
    if (variable_struct_exists(_data, "music"))
        global.settings.music = scr_settings_clamp_vol(_data.music);
    if (variable_struct_exists(_data, "sfx"))
        global.settings.sfx = scr_settings_clamp_vol(_data.sfx);
    if (variable_struct_exists(_data, "screenshake"))
        global.settings.screenshake = (_data.screenshake == true);
}

function scr_settings_clamp_vol(_v) {
    if (!is_real(_v)) return 1;
    return clamp(round(_v / SETTINGS_VOL_STEP) * SETTINGS_VOL_STEP, 0, 1);
}

function scr_settings_set_volume(_bus, _v) {
    global.settings[$ _bus] = scr_settings_clamp_vol(_v);
    scr_music_refresh_gain();   // music reacts live; SFX at next play call
}

function scr_settings_save() {
    var _fh = file_text_open_write(game_save_id + "settings.json");
    file_text_write_string(_fh, json_stringify(global.settings));
    file_text_close(_fh);
}
