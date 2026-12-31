/// obj_menu_pause — in-game pause (Esc / pad Start)
// Created on demand by obj_player the frame global.inp_ui_pause_pressed
// fires. While it exists, the whole room is frozen: every other instance is
// deactivated, and the last rendered frame is captured into a surface and
// shown behind the panel (deactivated instances stop drawing, so without the
// capture the world would visually empty out).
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

// --- capture the last frame, then freeze the world ---
pause_surf = -1;
if (surface_exists(application_surface)) {
    var _w = surface_get_width(application_surface);
    var _h = surface_get_height(application_surface);
    if (_w > 0 && _h > 0) {
        pause_surf = surface_create(_w, _h);
        surface_set_target(pause_surf);
        draw_surface(application_surface, 0, 0);
        surface_reset_target();
    }
}
instance_deactivate_all(true);   // true = keep this instance active
