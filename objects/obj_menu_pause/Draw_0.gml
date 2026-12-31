/// obj_menu_pause — Draw: captured frame, dim veil, pause panel / settings overlay
// Drawn in the NORMAL Draw event, in camera-relative world space (NOT Draw
// GUI). This game proves runtime-created instances render in the room pass
// (grenades, ion bolts), while this instance's Draw GUI draws were verified
// executing (console diagnostics) but never reaching the screen during the
// freeze. The camera is frozen while paused (the player is deactivated), so
// camera-relative UI drawing is stable.
//
// UI space is 640 x 360; the world scale is the camera view width / 640
// (= 2 on the current 1280 x 720 view). AVOID chained ternaries in this
// file — the 2024.14 compiler rejects them; use single-line ternaries.
var _cam = view_camera[0];
var _cx  = 0;
var _cy  = 0;
var _cw  = 0;
var _ch  = 0;
if (_cam != -1) {
    _cx = camera_get_view_x(_cam);
    _cy = camera_get_view_y(_cam);
    _cw = camera_get_view_width(_cam);
    _ch = camera_get_view_height(_cam);
}
if (_cw <= 0) {   // no view enabled (test rooms): 1:1 at the room origin
    _cw = display_get_gui_width();
    _ch = display_get_gui_height();
}
var _s = _cw / UI_BASE_W;

// Nothing to show until the first Step has frozen the world. Drawing earlier
// would bake the dim + panel into the capture and show a stray menu frame
// over live play.
if (!frozen) exit;

// One-shot diagnostic: proves whether this event executes at all.
if (!dbg_draw_logged) {
    dbg_draw_logged = true;
    show_debug_message("[pause] Draw running; view=" + string(_cx) + "," + string(_cy)
                       + " " + string(_cw) + "x" + string(_ch) + " s=" + string(_s)
                       + " surf=" + string(pause_surf));
}

// Draw-state hardening: we inherit whatever state the last frame left.
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);

// 1. The frozen world frame, stretched over the camera view. If the capture
//    failed, fall back to a solid dark backdrop so the menu is always usable.
if (pause_surf != -1) && (surface_exists(pause_surf)) {
    var _sw = surface_get_width(pause_surf);
    var _sh = surface_get_height(pause_surf);
    if (_sw > 0) && (_sh > 0) {
        draw_surface_ext(pause_surf, _cx, _cy, _cw / _sw, _ch / _sh, 0, c_white, 1);
    } else {
        draw_set_colour(UI_COL_OUTLINE);
        draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, false);
        draw_set_colour(c_white);
    }
} else {
    draw_set_colour(UI_COL_OUTLINE);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, false);
    draw_set_colour(c_white);
}

// 2. Dim veil: spr_ui_dim is a 1 x 1 sprite with the darkness baked into its
//    pixel alpha, stretched over the whole view (origin 0,0 = top-left).
draw_sprite_ext(spr_ui_dim, 0, _cx, _cy, _cw, _ch, 0, c_white, 1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

if (sub_state == "main") {
    // --- panel + header (spr_ui_panel_pause is 224 x 152, middle-centre) ---
    draw_sprite_ext(spr_ui_panel_pause, 0, _cx + 320 * _s, _cy + 180 * _s, _s, _s, 0, c_white, 1);
    draw_set_colour(UI_COL_ACCENT);
    draw_text_transformed(_cx + 320 * _s, _cy + 124 * _s, "PAUSED", _s * 1.4, _s * 1.4, 0);

    // --- menu buttons (RESUME / SETTINGS / QUIT) ---
    var _n = array_length(menu_items);
    for (var i = 0; i < _n; i++) {
        var _by = btn_y0 + i * btn_gap;
        var _focused = (i == menu_index);
        var _frame = _focused ? 2 : 0;   // 2 = focused (cyan border), 0 = idle

        draw_sprite_ext(spr_ui_button, _frame, _cx + 320 * _s, _cy + _by * _s, _s, _s, 0, c_white, 1);
        draw_set_colour(_focused ? UI_COL_ACCENT : UI_COL_TEXT);
        draw_text_transformed(_cx + 320 * _s, _cy + _by * _s, menu_items[i].label, _s, _s, 0);

        // Focus cursor (bobs) beside the focused button.
        if (_focused) {
            var _cf = scr_ui_cursor_frame(anim_tick);
            draw_sprite_ext(spr_ui_cursor, _cf, _cx + (320 - 64 - 14) * _s, _cy + _by * _s, _s, _s, 0, c_white, 1);
        }
    }

    // --- control hint footer (inside the panel, below the last button) ---
    draw_set_colour(UI_COL_TEXT);
    draw_text_transformed(_cx + 320 * _s, _cy + 248 * _s, "ARROWS/W-S: SELECT    ENTER/A: CONFIRM    ESC: RESUME", _s, _s, 0);
} else {
    // --- settings overlay: same rows and layout as obj_menu_settings, drawn
    //     over the frozen frame (no room change: rm_generated regenerates on
    //     re-entry, so the real settings room is title-menu-only) ---
    var _buses = ["master", "music", "sfx"];

    draw_sprite_ext(spr_ui_panel_settings, 0, _cx + 320 * _s, _cy + 180 * _s, _s, _s, 0, c_white, 1);
    draw_set_colour(UI_COL_ACCENT);
    draw_text_transformed(_cx + 320 * _s, _cy + 78 * _s, "SETTINGS", _s * 1.4, _s * 1.4, 0);

    var _labels = ["MASTER VOLUME", "MUSIC VOLUME", "SFX VOLUME", "SCREENSHAKE"];
    for (var i = 0; i < SETTINGS_ROW_BACK; i++) {
        var _ry = 128 + i * 30;
        var _focused = (i == set_row_index);

        if (_focused) {
            draw_sprite_ext(spr_ui_row_highlight, 0, _cx + 320 * _s, _cy + _ry * _s, _s, _s, 0, c_white, 1);
        }

        draw_set_halign(fa_left);
        draw_set_colour(UI_COL_TEXT);
        if (_focused) draw_set_colour(UI_COL_ACCENT);
        draw_text_transformed(_cx + 172 * _s, _cy + _ry * _s, _labels[i], _s, _s, 0);

        if (i < 3) {
            // Volume row: track + handle + live percentage.
            var _v = variable_struct_get(global.settings, _buses[i]);
            draw_set_colour(c_white);
            draw_sprite_ext(spr_ui_slider_track, 0, _cx + 408 * _s, _cy + _ry * _s, _s, _s, 0, c_white, 1);
            var _hx = 408 - 52 + round(_v * 90);   // handle ends flush at 100%
            draw_sprite_ext(spr_ui_slider_handle, 0, _cx + _hx * _s, _cy + _ry * _s, _s, _s, 0, c_white, 1);
            draw_set_halign(fa_right);
            draw_set_colour(UI_COL_TEXT);
            draw_text_transformed(_cx + 478 * _s, _cy + _ry * _s, string(round(_v * 100)) + "%", _s, _s, 0);
        } else {
            // Toggle row: checkbox, frame 1 = on.
            draw_set_colour(c_white);
            draw_sprite_ext(spr_ui_checkbox, global.settings.screenshake ? 1 : 0,
                            _cx + 428 * _s, _cy + _ry * _s, _s, _s, 0, c_white, 1);
        }
        draw_set_halign(fa_center);
    }

    // --- back row (focused button style) ---
    var _bf = (set_row_index == SETTINGS_ROW_BACK);
    var _back_frame = _bf ? 2 : 0;
    draw_set_halign(fa_center);
    draw_sprite_ext(spr_ui_button, _back_frame, _cx + 320 * _s, _cy + 266 * _s, _s, _s, 0, c_white, 1);
    var _back_col = UI_COL_TEXT;
    if (_bf) _back_col = UI_COL_ACCENT;
    draw_set_colour(_back_col);
    draw_text_transformed(_cx + 320 * _s, _cy + 266 * _s, "BACK", _s, _s, 0);

    // --- control hint footer ---
    draw_set_colour(UI_COL_TEXT);
    draw_text_transformed(_cx + 320 * _s, _cy + 296 * _s, "ARROWS/W-S: SELECT + ADJUST    ENTER/A: TOGGLE    ESC/B: BACK", _s, _s, 0);
}

draw_set_colour(c_white);
