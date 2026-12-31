/// obj_menu_settings — Step: navigation, slider adjust, toggle, back
scr_input_tick();
anim_tick += 1;

var _buses = ["master", "music", "sfx"];
var _n = SETTINGS_ROW_BACK + 1;

// --- vertical navigation (rows) + hover ---
if (global.inp_ui_up_pressed)   row_index = (row_index + _n - 1) % _n;
if (global.inp_ui_down_pressed) row_index = (row_index + 1) % _n;

// --- mouse hover: rows and the Back button select on point ---
var _hs = scr_ui_scale();
var _mx = mouse_x / _hs;
var _my = mouse_y / _hs;
for (var i = 0; i < SETTINGS_ROW_BACK; i++) {
    var _hy = row_y0 + i * row_gap;
    if (abs(_mx - 320) <= 164) && (abs(_my - _hy) <= 12) { row_index = i; break; }
}
if (abs(_mx - 320) <= 64) && (abs(_my - back_y) <= 12) row_index = SETTINGS_ROW_BACK;

// --- horizontal adjust (sliders only, with key-repeat while held) ---
var _dir = 0;
if (global.inp_ui_left_pressed)  { _dir = -1; repeat_timer = 0; }
if (global.inp_ui_right_pressed) { _dir =  1; repeat_timer = 0; }
if (_dir == 0 && row_index < SETTINGS_ROW_BACK
&& (global.inp_left || global.inp_right)) {
    repeat_timer += 1;
    if (repeat_timer >= 24) {          // first repeat after 0.4 s...
        _dir = global.inp_left ? -1 : 1;
        repeat_timer = 18;             // ...then every 6 frames (24-18)
    }
}
if (_dir != 0 && row_index < 3) {
    var _bus = _buses[row_index];
    var _v = variable_struct_get(global.settings, _bus);
    scr_settings_set_volume(_bus, _v + _dir * SETTINGS_VOL_STEP);
    scr_sfx(snd_walkSand, 5);          // live SFX-bus feedback on each step
}

// --- confirm: toggle checkbox, or leave via the Back row ---
if (global.inp_ui_confirm_pressed) {
    if (row_index == 3) {
        global.settings.screenshake = !global.settings.screenshake;
    } else if (row_index == SETTINGS_ROW_BACK) {
        scr_settings_save();
        room_goto(rm_title);
    }
}

// --- Back (Esc / pad B) always saves and returns ---
if (global.inp_ui_back_pressed) {
    scr_settings_save();
    room_goto(rm_title);
}
