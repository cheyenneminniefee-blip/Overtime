/// obj_player_death — True Death corpse (same contract as obj_enemy_death)
// Plays spr_player_death once at its authored fps, then holds the final frame
// for ~1.5 s before the same-seed level restart (PRD 4.4 O2; see Step_0).
// Debris: no collisions, no interactions.
sprite_index = spr_player_death;
facing_dir = 1;
image_speed = 0;

// Frames to hold on the final death frame before room_restart() (PRD 4.4 O2).
restart_timer = 90;

gpu_set_texfilter(false);
