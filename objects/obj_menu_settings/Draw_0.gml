/// obj_menu_settings — Draw: panel, rows, sliders, checkbox, back button
var _s = scr_ui_scale();
var _buses = ["master", "music", "sfx"];

// --- panel + header ---
draw_sprite_ext(spr_ui_panel_settings, 0, 320 * _s, 180 * _s, _s, _s, 0, c_white, 1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_colour(UI_COL_ACCENT);
draw_text_transformed(320 * _s, 78 * _s, "SETTINGS", _s * 1.4, _s * 1.4, 0);

// --- the four setting rows ---
for (var i = 0; i < SETTINGS_ROW_BACK; i++) {
    var _y = row_y0 + i * row_gap;
    var _focused = (i == row_index);

    if (_focused) {
        draw_sprite_ext(spr_ui_row_highlight, 0, 320 * _s, _y * _s, _s, _s, 0, c_white, 1);
    }

    draw_set_halign(fa_left);
    draw_set_colour(_focused ? UI_COL_ACCENT : UI_COL_TEXT);
    var _label = (i == 0) ? "MASTER VOLUME"
               : (i == 1) ? "MUSIC VOLUME"
               : (i == 2) ? "SFX VOLUME"
               : "SCREENSHAKE";
    draw_text_transformed(row_label_x * _s, _y * _s, _label, _s, _s, 0);

    if (i < 3) {
        // Volume row: track + handle + live percentage.
        var _v = variable_struct_get(global.settings, _buses[i]);
        draw_set_colour(c_white);
        draw_sprite_ext(spr_ui_slider_track, 0, track_cx * _s, _y * _s, _s, _s, 0, c_white, 1);
        var _hx = track_cx - 52 + round(_v * 90);   // handle (10 wide) ends flush at 100%
        draw_sprite_ext(spr_ui_slider_handle, 0, _hx * _s, _y * _s, _s, _s, 0, c_white, 1);
        draw_set_halign(fa_right);
        draw_set_colour(UI_COL_TEXT);
        draw_text_transformed(row_pct_x * _s, _y * _s, string(round(_v * 100)) + "%", _s, _s, 0);
    } else {
        // Toggle row: checkbox, frame 1 = on.
        draw_set_colour(c_white);
        draw_sprite_ext(spr_ui_checkbox, global.settings.screenshake ? 1 : 0,
                        checkbox_x * _s, _y * _s, _s, _s, 0, c_white, 1);
    }
}

// --- back button ---
var _bf = (row_index == SETTINGS_ROW_BACK);
draw_set_halign(fa_center);
draw_sprite_ext(spr_ui_button, _bf ? 2 : 0, 320 * _s, back_y * _s, _s, _s, 0, c_white, 1);
draw_set_colour(_bf ? UI_COL_ACCENT : UI_COL_TEXT);
draw_text_transformed(320 * _s, back_y * _s, "BACK", _s, _s, 0);

// --- control hint footer ---
draw_set_colour(UI_COL_TEXT);
draw_text_transformed(320 * _s, 296 * _s, "ARROWS/W-S: SELECT + ADJUST    ENTER/A: TOGGLE    ESC/B: BACK", _s, _s, 0);

draw_set_colour(c_white);
