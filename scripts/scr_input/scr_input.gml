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
// Pressed-buffer (PRD §4.3): every pressed action is held in a 4 f buffer —
// a press stays live for 4 frames (the landing frame + 3) and is consumed by
// gameplay at the point of use via scr_input_consume(). A press that cannot
// be acted on yet (cooldown, wrong state) is therefore never eaten; it fires
// as soon as the action becomes possible, or expires after 4 f. The buffer
// also yields the PRD's heavy-commitment rule for free: a commitment lasts
// far longer than 4 f, so presses during one expire — except presses in the
// final 4 frames of recovery, which carry over into the next action.
//   NOT buffered here: the sword-combo chain buffer (attack_buffered in the
//   scr_player_*_attack scripts) and the jump buffer target (0.12 s / 7 f,
//   Appendix A.1) are gameplay-side feel buffers on top of this layer.
//
// Triggers are axes in GML, so LT/RT edges are tracked manually via
// prev-frame globals initialized on first tick.
//
// UI/menu flags: menus (title, pause, settings) also read flags only, never
// raw devices. Confirm/back reuse the console convention and the shipped
// action bindings — A (jump) confirms, B (grenade) backs out — plus Enter /
// Esc on keyboard. Nav edges are NOT buffered (no 4 f window on menu focus).

#macro INPUT_DEADZONE           0.25
#macro INPUT_TRIGGER_THRESHOLD  0.40
#macro INPUT_BUFFER_FRAMES      4

function scr_input_tick() {
    // --- buffer state (init once) ---
    if (!variable_global_exists("inp_buffers")) {
        global.inp_buffers = {
            jump    : 0,
            attack  : 0,
            guard   : 0,
            dodge   : 0,
            phase   : 0,
            freeze  : 0,
            grenade : 0
        };
    }
    var _buf = global.inp_buffers;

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

    // --- register presses into the 4 f buffers (keyboard keeps its shipped bindings) ---
    if (keyboard_check_pressed(vk_space)                    || _jump)       _buf.jump    = INPUT_BUFFER_FRAMES;
    if (mouse_check_button_pressed(mb_left)                 || _attack)     _buf.attack  = INPUT_BUFFER_FRAMES;
    if (mouse_check_button_pressed(mb_right)                || _guard)      _buf.guard   = INPUT_BUFFER_FRAMES;
    if (keyboard_check_pressed(vk_shift)                    || _lt_pressed) _buf.dodge   = INPUT_BUFFER_FRAMES;
    if (keyboard_check_pressed(ord("Q"))                    || _rt_pressed) _buf.phase   = INPUT_BUFFER_FRAMES;  // PRD §4.3: Phase Slash
    if (keyboard_check_pressed(ord("E"))                    || _rb)         _buf.freeze  = INPUT_BUFFER_FRAMES;  // PRD §4.3: Time Freeze
    if (keyboard_check_pressed(ord("G"))                    || _nade)       _buf.grenade = INPUT_BUFFER_FRAMES;

    // --- pressed flags: live while the buffer holds a press ---
    global.inp_jump_pressed     = _buf.jump    > 0;
    global.inp_attack_pressed   = _buf.attack  > 0;
    global.inp_guard_pressed    = _buf.guard   > 0;
    global.inp_dodge_pressed    = _buf.dodge   > 0;
    global.inp_phase_pressed    = _buf.phase   > 0;
    global.inp_freeze_pressed   = _buf.freeze  > 0;
    global.inp_grenade_pressed  = _buf.grenade > 0;

    // --- held flags (no buffer — held is continuous) ---
    global.inp_attack_held      = mouse_check_button(mb_left)             || _attackH;
    global.inp_guard_held       = mouse_check_button(mb_right)            || _guardH;
    global.inp_dodge_held       = keyboard_check(vk_shift)                || _lt_held;   // hold continues into sprint

    // --- age the buffers: a fresh press lives this frame + 3 more ---
    if (_buf.jump    > 0) _buf.jump    -= 1;
    if (_buf.attack  > 0) _buf.attack  -= 1;
    if (_buf.guard   > 0) _buf.guard   -= 1;
    if (_buf.dodge   > 0) _buf.dodge   -= 1;
    if (_buf.phase   > 0) _buf.phase   -= 1;
    if (_buf.freeze  > 0) _buf.freeze  -= 1;
    if (_buf.grenade > 0) _buf.grenade -= 1;

    // --- UI/menu inputs (edge-detected, unbuffered) ---
    // Nav edges from the already-merged held flags + pad stick/D-pad edges.
    if (!variable_global_exists("inp_ui_prev")) {
        global.inp_ui_prev = { up : false, down : false, left : false, right : false };
    }
    var _pv = global.inp_ui_prev;
    global.inp_ui_up_pressed    = global.inp_up    && !_pv.up;
    global.inp_ui_down_pressed  = global.inp_down  && !_pv.down;
    global.inp_ui_left_pressed  = global.inp_left  && !_pv.left;
    global.inp_ui_right_pressed = global.inp_right && !_pv.right;
    _pv.up    = global.inp_up;
    _pv.down  = global.inp_down;
    _pv.left  = global.inp_left;
    _pv.right = global.inp_right;

    // Confirm: Enter or Space on keyboard, A (gp_face1) on pad.
    // Back: Esc on keyboard, B (gp_face2) on pad.
    // Pause: Esc or pad Start — reserved for the in-game pause menu.
    var _start = _has_pad && gamepad_check_pressed(_pad, gp_start);
    global.inp_ui_confirm_pressed = keyboard_check_pressed(vk_enter)
                                    || keyboard_check_pressed(vk_space)
                                    || _jump;
    global.inp_ui_back_pressed    = keyboard_check_pressed(vk_escape) || _nade;
    global.inp_ui_pause_pressed   = keyboard_check_pressed(vk_escape) || _start;
}

/// scr_input_consume(_action) — consume a buffered press at the point of use.
// Call this when gameplay acts on a pressed flag (e.g. the jump fires, the
// swing starts). The flag goes false immediately, so the same press can never
// fire the action twice inside its 4 f window. Actions that could not run
// (cooldown, wrong state) simply don't consume — the press stays live until
// the action becomes possible or the buffer expires.
function scr_input_consume(_action) {
    if (!variable_global_exists("inp_buffers")) exit;
    var _buf = global.inp_buffers;
    switch (_action) {
        case "jump":    _buf.jump    = 0; global.inp_jump_pressed    = false; break;
        case "attack":  _buf.attack  = 0; global.inp_attack_pressed  = false; break;
        case "guard":   _buf.guard   = 0; global.inp_guard_pressed   = false; break;
        case "dodge":   _buf.dodge   = 0; global.inp_dodge_pressed   = false; break;
        case "phase":   _buf.phase   = 0; global.inp_phase_pressed   = false; break;
        case "freeze":  _buf.freeze  = 0; global.inp_freeze_pressed  = false; break;
        case "grenade": _buf.grenade = 0; global.inp_grenade_pressed = false; break;
    }
}
