/// obj_menu_pause — Step: freeze + menu nav + settings overlay + unpause
// While paused, THIS instance is the only scr_input_tick caller (the player
// is deactivated), so the UI flags stay live.

// --- freeze the world on the FIRST STEP, not in Create ---
// In the Create event this instance is not yet fully registered in the room's
// active list, so instance_deactivate_all(true)'s "keep me" flag can miss it
// and the menu would freeze itself along with the game. By the first Step it
// is fully registered, so the deactivation is reliable. The one-frame delay
// after Esc is imperceptible at 60 fps.
// NOTE: no surface capture here — render targets must never be switched
// outside draw events (see Create). The frame was already captured by the
// player's Draw GUI event this same pause request.
if (!frozen) {
    pause_surf = global.pause_surf;
    instance_deactivate_all(true);   // true = keep this instance active
    // Wake the visual-only systems so the room render pass keeps drawing while
    // paused (with every instance deactivated the room renders as bare sky
    // colour — the user observed all layers visually disappearing). Their own
    // output sits behind this menu's opaque frozen frame, so nothing shows.
    // obj_lighting_system stays OFF: its darkening is already baked into the
    // captured frame and re-applying it would dim the panel.
    instance_activate_object(obj_parallax_bg);
    instance_activate_object(obj_time_domain);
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

    // mouse hover (world space -> UI space; mouse_x/y already follow the camera)
    var _cam = view_camera[0];
    var _vcx = 0;
    var _vcy = 0;
    var _vcw = 0;
    if (_cam != -1) {
        _vcx = camera_get_view_x(_cam);
        _vcy = camera_get_view_y(_cam);
        _vcw = camera_get_view_width(_cam);
    }
    if (_vcw <= 0) _vcw = display_get_gui_width();
    var _hs = _vcw / UI_BASE_W;
    var _mx = (mouse_x - _vcx) / _hs;
    var _my = (mouse_y - _vcy) / _hs;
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
