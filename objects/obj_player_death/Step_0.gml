/// obj_player_death — play the death animation once, hold ~1.5 s, restart level
// PRD 4.4 (O2): True Death restarts the CURRENT level with the SAME level_seed
// (roguelite design: saves happen only at level end; the Afterlife/saves land
// later). room_restart() reloads the room, which re-runs obj_level_gen's
// Create — the level regenerates deterministically from global.level_seed and
// the player respawns at the entrance at full HP (PRD O1).

// Advance the death animation once, then hold the last frame.
if (image_index < image_number - 1) {
    image_index += sprite_get_speed(spr_player_death) / game_get_speed(gamespeed_fps);
    if (image_index >= image_number - 1) {
        image_index = image_number - 1;
    }
}

// Once the animation settles, hold ~1.5 s (90 f at 60 fps) so the corpse and
// the death beat are readable, then reload the level (same seed — see
// obj_level_gen Create). The pause menu cannot be open here: it is only
// opened by the player, who is already destroyed.
if (image_index >= image_number - 1) {
    restart_timer -= 1;
    if (restart_timer <= 0) {
        room_restart();
    }
}
