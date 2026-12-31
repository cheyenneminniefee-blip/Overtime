/// obj_menu_pause — Step: freeze + menu nav + settings overlay + unpause
// While paused, THIS instance is the only scr_input_tick caller (the player
// is deactivated), so the UI flags stay live.

// --- freeze the world on the FIRST STEP, not in Create ---
// In the Create event this instance is not yet fully registered in the room's
// active list, so instance_deactivate_all(true)'s "keep me" flag can miss it
// and the menu would freeze itself along with the game. By the first Step it
// is fully registered, so the deactivation is reliable. The one-frame delay
// after Esc is imperceptible at 60 fps. The capture must happen in the same
// block: after the deactivation, deactivated instances stop drawing, so the
// application surface would show an empty room on the next capture.
if (!frozen) {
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
    frozen = true;
    show_debug_message("[pause] frozen; capture=" + string(pause_surf));
    exit;   // skip nav this frame; the Esc edge belongs to the opening press
}

scr_input_tick();
anim_tick += 1;

if (sub_state == "main") {
    var _n = array_length(menu_items);

    if (global.inp_ui_up_pressed)   menu_index = (menu_index + _n - 1) % _n;
    if (global.inp_ui_down_pressed) menu_index = (menu_index + 1) % _n;

    // mouse hover (GUI space -> UI space)
    var _hs = display_get_gui_height() / UI_BASE_H;
    var _mx = display_mouse_get_x() / _hs;
    var _my = display_mouse_get_y() / _hs;
    for (var i = 0; i < _n; i++) {
        var _hy = btn_y0 + i * btn_gap;
        if (abs(_mx - 320) <= 64) && (abs(_my - _hy) <= 12) { menu_index = i; break; }
    }

    // Esc / pad Start unpauses directly
    if (global.inp_ui_pause_pressed) scr_pause_resume();

    if (global.inp_ui_confirm_pressed) {
        switch (menu_items[menu_index].action) {
            case "resume":   scr_pause_resume(); break;
            case "settings": sub_state = "settings"; set_row_index = 0; set_repeat = 0; break;
            case "quit":     scr_settings_save(); game_end(); break;
        }
    }
    exit;
}

// --- settings overlay (mirrors obj_menu_settings) ---
var _buses = ["master", "music", "sfx"];
var _n2 = 5;   // 4 setting rows + BACK

if (global.inp_ui_up_pressed)   set_row_index = (set_row_index + _n2 - 1) % _n2;
if (global.inp_ui_down_pressed) set_row_index = (set_row_index + 1) % _n2;

// sliders: edge + key-repeat while held
var _dir = 0;
if (global.inp_ui_left_pressed)  { _dir = -1; set_repeat = 0; }
if (global.inp_ui_right_pressed) { _dir =  1; set_repeat = 0; }
if (_dir == 0 && set_row_index < 4 && (global.inp_left || global.inp_right)) {
    set_repeat += 1;
    if (set_repeat >= 24) {
        _dir = -1;
        if (global.inp_right) _dir = 1;
        set_repeat = 18;
    }
}
if (_dir != 0 && set_row_index < 3) {
    var _bus = _buses[set_row_index];
    var _v = variable_struct_get(global.settings, _bus);
    scr_settings_set_volume(_bus, _v + _dir * SETTINGS_VOL_STEP);
    scr_sfx(snd_walkSand, 5);
}

// confirm toggles the checkbox / leaves the overlay via its BACK row
if (global.inp_ui_confirm_pressed) {
    if (set_row_index == 3) {
        global.settings.screenshake = !global.settings.screenshake;
    } else if (set_row_index == 4) {
        scr_settings_save();
        sub_state = "main";
    }
}

// Esc / pad B leaves the overlay (back to the pause menu, world stays frozen)
if (global.inp_ui_back_pressed) {
    scr_settings_save();
    sub_state = "main";
}
