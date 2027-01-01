// Dev shortcuts (see the Draw GUI hint). Both reuse the death-restart path:
// set global.level_seed, then room_restart() re-runs Create, which regenerates
// deterministically from that seed (PRD 4.4 O2). Only reachable in rm_generated
// (this object is non-persistent and placed only there), and while the game is
// paused the pause menu deactivates this instance, so these can't fire then.
if (keyboard_check_pressed(ord("R"))) {
    // Dev-only seed roll from the global stream — the generator itself stays
    // fully deterministic (struct PRNG seeded from the chosen seed).
    global.level_seed = irandom(999999999);
    show_debug_message("[dev] R pressed — new seed " + string(global.level_seed));
    room_restart();
    exit;
}
if (keyboard_check_pressed(ord("T"))) {
    show_debug_message("[dev] T pressed — regenerating with same seed " + string(global.level_seed));
    room_restart();
    exit;
}

if (view_camera[0] == -1) exit;
var _vw  = camera_get_view_width(view_camera[0]);
var _vh  = camera_get_view_height(view_camera[0]);
var _spd = 12;

if (keyboard_check(vk_left))  cam_x -= _spd;
if (keyboard_check(vk_right)) cam_x += _spd;
if (keyboard_check(vk_up))    cam_y -= _spd;
if (keyboard_check(vk_down))  cam_y += _spd;

cam_x = clamp(cam_x, 0, room_width - _vw);
cam_y = clamp(cam_y, 0, room_height - _vh);
camera_set_view_pos(view_camera[0], cam_x, cam_y);