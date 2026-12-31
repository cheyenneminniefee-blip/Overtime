/// obj_menu_title — Step: navigation + confirm
scr_input_tick();
anim_tick += 1;
if (settings_msg_timer > 0) settings_msg_timer -= 1;

var _n = array_length(menu_items);

if (global.inp_ui_up_pressed)   menu_index = (menu_index + _n - 1) % _n;
if (global.inp_ui_down_pressed) menu_index = (menu_index + 1) % _n;

if (global.inp_ui_back_pressed) {
    // On the title screen Back does nothing (there is nowhere to go back to).
}

if (global.inp_ui_confirm_pressed) {
    switch (menu_items[menu_index].action) {
        case "start":
            room_goto(rm_generated);
            break;
        case "settings":
            // Stub until the settings screen is built.
            settings_msg_timer = 90;
            break;
        case "quit":
            game_end();
            break;
    }
}
