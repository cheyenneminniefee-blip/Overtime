/// obj_menu_pause — Draw GUI: captured frame, dim veil, pause panel / settings overlay
// Draw GUI (not Draw) because the gameplay camera moves in rm_generated; the
// 640 x 360 UI layout is scaled to the GUI layer the same way the HUD is.
// AVOID chained ternaries in this file — the 2024.14 compiler rejects them
// (see obj_menu_settings fix); use single-line ternaries or array lookups.
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _s  = _gh / UI_BASE_H;

// 0. Nothing to show until the first Step has frozen the world and captured
//    the frame. Drawing earlier would bake the dim + panel into the capture
//    (double-dim + ghost panel) and show a stray menu frame over live play.
if (!frozen) exit;

// One-shot diagnostic: proves whether this event executes at all. If the
// console shows "[pause] frozen" but never this line, the Draw GUI event is
// not attached/running in the build (IDE event list / asset cache issue).
if (!dbg_draw_logged) {
    dbg_draw_logged = true;
    show_debug_message("[pause] Draw GUI running; gui=" + string(_gw) + "x" + string(_gh)
                       + " s=" + string(_s) + " surf=" + string(pause_surf));
}

// Draw-state hardening: this is the only Draw GUI running while everything
// else is deactivated, so it inherits whatever state the last frame left.
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);

// 1. The captured world frame: everything else is deactivated and has stopped
//    drawing, so without this the dim layer would sit on an empty room.
if (pause_surf != -1) && (surface_exists(pause_surf)) {
    draw_surface(pause_surf, 0, 0);
}

// 2. Dim veil: spr_ui_dim is a 1 x 1 sprite with the darkness baked into its
//    pixel alpha, stretched over the whole GUI.
draw_sprite_ext(spr_ui_dim, 0, 0, 0, _gw, _gh, 0, c_white, 1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

if (sub_state == "main") {
    // --- panel + header (spr_ui_panel_pause is 224 x 152, middle-centre) ---
    draw_sprite_ext(spr_ui_panel_pause, 0, 320 * _s, 180 * _s, _s, _s, 0, c_white, 1);
    draw_set_colour(UI_COL_ACCENT);
    draw_text_transformed(320 * _s, 124 * _s, "PAUSED", _s * 1.4, _s * 1.4, 0);

    // --- menu buttons (RESUME / SETTINGS / QUIT) ---
    var _n = array_length(menu_items);
    for (var i = 0; i < _n; i++) {
        var _y = (btn_y0 + i * btn_gap) * _s;
        var _focused = (i == menu_index);
        var _frame = _focused ? 2 : 0;   // 2 = focused (cyan border), 0 = idle

        draw_sprite_ext(spr_ui_button, _frame, 320 * _s, _y, _s, _s, 0, c_white, 1);
        draw_set_colour(_focused ? UI_COL_ACCENT : UI_COL_TEXT);
        draw_text_transformed(320 * _s, _y, menu_items[i].label, _s, _s, 0);

        // Focus cursor (bobs) beside the focused button.
        if (_focused) {
            var _cf = scr_ui_cursor_frame(anim_tick);
            draw_sprite_ext(spr_ui_cursor, _cf, (320 - 64 - 14) * _s, _y, _s, _s, 0, c_white, 1);
        }
    }

    // --- control hint footer (inside the panel, below the last button) ---
    draw_set_colour(UI_COL_TEXT);
    draw_text_transformed(320 * _s, 248 * _s, "ARROWS/W-S: SELECT    ENTER/A: CONFIRM    ESC: RESUME", _s, _s, 0);
} else {
    // --- settings overlay: same rows and layout as obj_menu_settings, drawn
    //     over the frozen frame (no room change: rm_generated regenerates on
    //     re-entry, so the real settings room is title-menu-only) ---
    var _buses = ["master", "music", "sfx"];

    draw_sprite_ext(spr_ui_panel_settings, 0, 320 * _s, 180 * _s, _s, _s, 0, c_white, 1);
    draw_set_colour(UI_COL_ACCENT);
    draw_text_transformed(320 * _s, 78 * _s, "SETTINGS", _s * 1.4, _s * 1.4, 0);

    var _labels = ["MASTER VOLUME", "MUSIC VOLUME", "SFX VOLUME", "SCREENSHAKE"];
    for (var i = 0; i < SETTINGS_ROW_BACK; i++) {
        var _y = 128 + i * 30;
        var _focused = (i == set_row_index);

        if (_focused) {
            draw_sprite_ext(spr_ui_row_highlight, 0, 320 * _s, _y * _s, _s, _s, 0, c_white, 1);
        }

        draw_set_halign(fa_left);
        draw_set_colour(UI_COL_TEXT);
        if (_focused) draw_set_colour(UI_COL_ACCENT);
        draw_text_transformed(172 * _s, _y * _s, _labels[i], _s, _s, 0);

        if (i < 3) {
            // Volume row: track + handle + live percentage.
            var _v = variable_struct_get(global.settings, _buses[i]);
            draw_set_colour(c_white);
            draw_sprite_ext(spr_ui_slider_track, 0, 408 * _s, _y * _s, _s, _s, 0, c_white, 1);
            var _hx = 408 - 52 + round(_v * 90);   // handle ends flush at 100%
            draw_sprite_ext(spr_ui_slider_handle, 0, _hx * _s, _y * _s, _s, _s, 0, c_white, 1);
            draw_set_halign(fa_right);
            draw_set_colour(UI_COL_TEXT);
            draw_text_transformed(478 * _s, _y * _s, string(round(_v * 100)) + "%", _s, _s, 0);
        } else {
            // Toggle row: checkbox, frame 1 = on.
            draw_set_colour(c_white);
            draw_sprite_ext(spr_ui_checkbox, global.settings.screenshake ? 1 : 0,
                            428 * _s, _y * _s, _s, _s, 0, c_white, 1);
        }
        draw_set_halign(fa_center);
    }

    // --- back row (focused button style) ---
    var _bf = (set_row_index == SETTINGS_ROW_BACK);
    var _back_frame = _bf ? 2 : 0;
    draw_set_halign(fa_center);
    draw_sprite_ext(spr_ui_button, _back_frame, 320 * _s, 266 * _s, _s, _s, 0, c_white, 1);
    var _back_col = UI_COL_TEXT;
    if (_bf) _back_col = UI_COL_ACCENT;
    draw_set_colour(_back_col);
    draw_text_transformed(320 * _s, 266 * _s, "BACK", _s, _s, 0);

    // --- control hint footer ---
    draw_set_colour(UI_COL_TEXT);
    draw_text_transformed(320 * _s, 296 * _s, "ARROWS/W-S: SELECT + ADJUST    ENTER/A: TOGGLE    ESC/B: BACK", _s, _s, 0);
}

draw_set_colour(c_white);
