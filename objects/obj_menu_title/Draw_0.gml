/// obj_menu_title — Draw: the whole title screen, in 640 x 360 UI space
var _s = scr_ui_scale();

// --- background ---
// spr_ui_title_bg is a dark-veil + sand overlay authored at 640 x 320. The
// room clears to black, so the veil blends into a night sky. The art is
// anchored to the BOTTOM of the 640 x 360 frame; the 40 px band above it is
// filled black by the room's clear (nothing to draw).
draw_sprite_ext(spr_ui_title_bg, 0, 0, UI_TITLE_BG_TOP * _s, _s, _s, 0, c_white, 1);

// --- logo ---
draw_sprite_ext(spr_ui_title_logo, 0, 320 * _s, 64 * _s, _s, _s, 0, c_white, 1);

// --- menu buttons ---
var _n = array_length(menu_items);
var _btn_x = menu_btn_x;
var _btn_y0 = menu_btn_y0;
var _btn_gap = menu_btn_gap;

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

for (var i = 0; i < _n; i++) {
    var _y = (_btn_y0 + i * _btn_gap) * _s;
    var _focused = (i == menu_index);

    // Button sprite: frame 0 idle, frame 2 focused (cyan border),
    // frame 1 pressed (kept for the pause menu's press feedback).
    var _frame = _focused ? 2 : 0;

    draw_sprite_ext(spr_ui_button, _frame, _btn_x * _s, _y, _s, _s, 0, c_white, 1);

    // Label: cyan on the hovered/focused button, silver otherwise.
    draw_set_colour(_focused ? UI_COL_ACCENT : UI_COL_TEXT);
    draw_text_transformed(_btn_x * _s, _y, menu_items[i].label, _s, _s, 0);

    // Focus cursor (bobs at its authored 5 fps) beside the focused button.
    if (_focused) {
        var _cf = scr_ui_cursor_frame(anim_tick);
        draw_sprite_ext(spr_ui_cursor, _cf, (_btn_x - 64 - 14) * _s, _y, _s, _s, 0, c_white, 1);
    }
}
draw_set_colour(c_white);

// --- settings stub message ---
if (settings_msg_timer > 0) {
    var _msg_y = (_btn_y0 + _n * _btn_gap + 12) * _s;
    if (settings_msg_timer > 30 || (settings_msg_timer div 4) mod 2 == 0) {
        draw_text_transformed(320 * _s, _msg_y, "SETTINGS — COMING SOON", _s, _s, 0);
    }
}
