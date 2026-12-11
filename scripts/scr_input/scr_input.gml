/// scr_input — unified action-flag input layer (PRD §4.3 / §16: gamepad parity)
// Keyboard + mouse AND gamepad both write the same action flags, so gameplay
// code never reads raw devices. Gamepad is optional: when no pad is connected
// every pad contribution is false and the flags reduce to the keyboard map.
//
// Bindings (PRD §4.3):
//   Move            A/D or arrows      left stick + D-pad
//   Aim up/down     W/S or up/down     stick up/down + D-pad
//   Jump            Space              A       (gp_face1)
//   Sword tap /     LMB                X       (gp_face3) — tap/hold contract
//     Heavy hold
//   Guard           RMB                Y       (gp_face4)
//   Dodge/Sprint    Shift              LT      (gp_axisl2, analog edge)
//   Phase Slash     Q                  RT      (gp_axisr2, analog edge)
//   Time Freeze     E                  RB      (gp_shoulderb)
//   Grenade         G                  B       (gp_face2)
//   Weapon swap 1-4 (debug)             — keyboard-only dev keys
//
// Scope note: this layer is device mapping ONLY. The PRD §4.3 pressed-buffers
// (a press landing between samples registered on the next frame) are a
// gameplay-input change and land with the M1b input rework, not here.
//
// Triggers are axes in GML, so LT/RT edges are tracked manually via
// prev-frame globals initialized on first tick.

#macro INPUT_DEADZONE           0.25
#macro INPUT_TRIGGER_THRESHOLD  0.40

function scr_input_tick() {
    var _pad = 0;
    var _has_pad = gamepad_is_connected(_pad);

    // --- analog stick with deadzone ---
    var _gx = 0;
    var _gy = 0;
    if (_has_pad) {
        _gx = gamepad_axis_value(_pad, gp_axislh);
        _gy = gamepad_axis_value(_pad, gp_axislv);
        if (abs(_gx) < INPUT_DEADZONE) _gx = 0;
        if (abs(_gy) < INPUT_DEADZONE) _gy = 0;
    }

    // --- held: movement + aim (keyboard OR stick OR D-pad) ---
    global.inp_left  = keyboard_check(vk_left)  || keyboard_check(ord("A"))
                       || (_has_pad && (gamepad_check(_pad, gp_padl) || _gx < 0));
    global.inp_right = keyboard_check(vk_right) || keyboard_check(ord("D"))
                       || (_has_pad && (gamepad_check(_pad, gp_padr) || _gx > 0));
    global.inp_up    = keyboard_check(vk_up)    || keyboard_check(ord("W"))
                       || (_has_pad && (gamepad_check(_pad, gp_padu) || _gy < 0));
    global.inp_down  = keyboard_check(vk_down)  || keyboard_check(ord("S"))
                       || (_has_pad && (gamepad_check(_pad, gp_padd) || _gy > 0));

    // --- face buttons: native pressed edges ---
    var _jump    = _has_pad && gamepad_check_pressed(_pad, gp_face1);        // A
    var _attack  = _has_pad && gamepad_check_pressed(_pad, gp_face3);        // X
    var _attackH = _has_pad && gamepad_check(_pad, gp_face3);
    var _guard   = _has_pad && gamepad_check_pressed(_pad, gp_face4);        // Y
    var _guardH  = _has_pad && gamepad_check(_pad, gp_face4);
    var _nade    = _has_pad && gamepad_check_pressed(_pad, gp_face2);        // B
    var _rb      = _has_pad && gamepad_check_pressed(_pad, gp_shoulderb);    // RB

    // --- triggers: analog axes, manual edge detection ---
    var _lt_held = _has_pad && gamepad_axis_value(_pad, gp_axisl2) > INPUT_TRIGGER_THRESHOLD;  // LT
    var _rt_held = _has_pad && gamepad_axis_value(_pad, gp_axisr2) > INPUT_TRIGGER_THRESHOLD;  // RT
    if (!variable_global_exists("inp_pad_lt_prev")) global.inp_pad_lt_prev = false;
    if (!variable_global_exists("inp_pad_rt_prev")) global.inp_pad_rt_prev = false;
    var _lt_pressed = _lt_held && !global.inp_pad_lt_prev;
    var _rt_pressed = _rt_held && !global.inp_pad_rt_prev;
    global.inp_pad_lt_prev = _lt_held;
    global.inp_pad_rt_prev = _rt_held;

    // --- action flags (keyboard keeps its shipped bindings) ---
    global.inp_jump_pressed     = keyboard_check_pressed(vk_space)        || _jump;
    global.inp_attack_pressed   = mouse_check_button_pressed(mb_left)     || _attack;
    global.inp_attack_held      = mouse_check_button(mb_left)             || _attackH;
    global.inp_guard_pressed    = mouse_check_button_pressed(mb_right)    || _guard;
    global.inp_guard_held       = mouse_check_button(mb_right)            || _guardH;
    global.inp_dodge_pressed    = keyboard_check_pressed(vk_shift)        || _lt_pressed;  // shared dodge-sprint press
    global.inp_dodge_held       = keyboard_check(vk_shift)                || _lt_held;     // hold continues into sprint
    global.inp_phase_pressed    = keyboard_check_pressed(ord("Q"))        || _rt_pressed;  // PRD §4.3: Phase Slash
    global.inp_freeze_pressed   = keyboard_check_pressed(ord("E"))        || _rb;          // PRD §4.3: Time Freeze
    global.inp_grenade_pressed  = keyboard_check_pressed(ord("G"))        || _nade;
}
