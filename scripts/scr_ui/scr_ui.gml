/// scr_ui — shared constants + helpers for the menu / settings UI
// The UI art set (spr_ui_*) is authored at the PRD's 640 x 360 base
// resolution. The game currently runs a 1280 x 720 view (the PRD's M1a
// resolution switch has not happened yet), so every UI draw multiplies
// positions and sprite scales by scr_ui_scale(). When the base resolution
// switches to 640 x 360, scr_ui_scale() returns 1 and no UI code changes.
//
// No font asset exists yet; menus draw with the built-in default font at
// scr_ui_scale(). A pixel font can replace it later with one draw_set_font
// call per menu object.

#macro UI_BASE_W 640
#macro UI_BASE_H 360

// spr_ui_title_bg is 640 x 320 (40 px short of the 360 frame). The missing
// band is treated as sky above the art: menus anchor the bg to the BOTTOM of
// the 640 x 360 frame. UI_TITLE_BG_TOP is where the art starts, in UI pixels.
#macro UI_TITLE_BG_TOP 40

// --- pad icon frames (spr_ui_pad_icon_sheet, 11 subimages) ---
// Actual subimage order of the imported sheet. Frames 0-3 are the D-pad with
// one arm highlighted (the pressed direction); frame 9 is the neutral pad.
// NOTE: the face buttons (A/B/X/Y) are NOT in the sheet yet — when they are
// added, extend this list (suggested: frames 11-14) and the hint code can
// switch from text labels to glyphs.
#macro PAD_ICON_DPAD_DOWN   0
#macro PAD_ICON_DPAD_RIGHT  1
#macro PAD_ICON_DPAD_LEFT   2
#macro PAD_ICON_DPAD_UP     3
#macro PAD_ICON_LB          4
#macro PAD_ICON_RB          5
#macro PAD_ICON_LT          6
#macro PAD_ICON_RT          7
#macro PAD_ICON_START       8
#macro PAD_ICON_DPAD        9
#macro PAD_ICON_STICK       10

// --- palette (matches the gameplay art) ---
#macro UI_COL_OUTLINE  make_colour_rgb(0x36, 0x36, 0x36)
#macro UI_COL_TEXT     make_colour_rgb(0xec, 0xec, 0xec)
#macro UI_COL_ACCENT   make_colour_rgb(0x00, 0xae, 0xf0)

/// scr_ui_scale() — UI pixels -> current view pixels.
// Returns 2 on the current 1280 x 720 view, 1 after the M1a 640 x 360 switch.
function scr_ui_scale() {
    var _vw = UI_BASE_W * 2;
    if (view_camera[0] != -1) {
        var _w = camera_get_view_width(view_camera[0]);
        if (_w > 0) _vw = _w;
    }
    return _vw / UI_BASE_W;
}

/// scr_ui_cursor_frame(_tick) — animation frame index for spr_ui_cursor.
// The sprite is authored at 5 fps; at the 60 fps game speed one subimage
// lasts 12 logic frames.
function scr_ui_cursor_frame(_tick) {
    return (_tick div 12) mod 5;
}
