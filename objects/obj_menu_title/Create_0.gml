/// obj_menu_title — title screen (homepage)
// Owns the whole title screen: background, logo, the Start / Settings / Quit
// menu, and full keyboard + gamepad navigation (AC42 pattern: selection is a
// visible focus state, never a hover-only read).
//
// Everything is authored in 640 x 360 UI space and multiplied by
// scr_ui_scale() at draw time, so the room only needs a standard camera.
//
// Inputs come exclusively from the scr_input UI flags (scr_input_tick is
// called here because obj_player does not exist in this room).

// --- menu state ---
menu_items = [
    { label : "START",    action : "start" },
    { label : "SETTINGS", action : "settings" },
    { label : "QUIT",     action : "quit" },
];
menu_index = 0;
anim_tick  = 0;

// "Settings" is a stub until the settings screen is built (next task).
settings_msg_timer = 0;

// Music: same-track guard in scr_music_play makes this safe — starting a
// level later re-requests the same track and it simply keeps playing.
scr_music_play(mus_Desert_Surface, 0.7);
