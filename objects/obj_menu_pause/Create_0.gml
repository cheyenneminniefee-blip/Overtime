/// obj_menu_pause — in-game pause (Esc / pad Start)
// Created on demand by obj_player the frame global.inp_ui_pause_pressed
// fires. While it exists, the whole room is frozen: every other instance is
// deactivated, and the last rendered frame is captured into a surface and
// shown behind the panel (deactivated instances stop drawing, so without the
// capture the world would visually empty out).
//
// IMPORTANT: the freeze (capture + instance_deactivate_all) happens in the
// FIRST STEP, not here in Create. This instance is created mid-step by the
// player; in the Create event it is not yet fully registered in the room's
// active-instance list, so instance_deactivate_all(true)'s "keep me" flag
// can miss it — the menu would deactivate itself and the game would freeze
// with no popup. See Step_0.
//
// IMPORTANT: this object never changes rooms while paused. rm_generated
// regenerates the whole level on re-entry, so "Settings" from the pause menu
// is an inline overlay (same rows as the settings screen), not a room swap.
// Settings are saved when leaving the overlay or on QUIT.

menu_items = [
    { label : "RESUME",   action : "resume" },
    { label : "SETTINGS", action : "settings" },
    { label : "QUIT",     action : "quit" },
];
menu_index = 0;
anim_tick  = 0;
sub_state  = "main";   // "main" | "settings"

// settings-overlay navigation (same rows as obj_menu_settings)
set_row_index = 0;
set_repeat    = 0;

// --- layout (640 x 360 UI space) ---
btn_y0 = 158;
btn_gap = 32;

pause_surf = -1;   // filled from the player's capture on the first Step
frozen     = false;

// Ask the player's Draw GUI event to capture the completed frame THIS frame
// (objects/obj_player/Draw_64.gml). The capture used to happen here in the
// freeze step, but surface_set_target() outside a draw event corrupts the
// render-target state: the room pass recovers, but the Draw GUI pass — the
// last pass of the frame — inherits the stale target, so the whole menu drew
// into an invisible buffer (the diagnostics proved the event ran with sane
// values while nothing appeared on screen).
global.pause_surf             = -1;
global.pause_capture_request = true;

// One-shot Draw GUI diagnostic: if the console shows "[pause] frozen" but
// never "[pause] Draw GUI running", the Draw GUI event is not attached or
// not executing in the running build (check the object's event list in the
// IDE / clear the asset cache).
dbg_draw_logged = false;
