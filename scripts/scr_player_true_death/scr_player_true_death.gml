/// scr_player_true_death() — True Death (PRD 5.1)
// Timer expiry or unguarded damage during Overtime. Spawns the death corpse
// (obj_player_death), which plays the death animation, holds ~1.5 s, then
// restarts the CURRENT level with the SAME seed (PRD 4.4 O2 — see its Step).
// deaths++ and the Afterlife arrive with their systems (currently out of
// scope).
function scr_player_true_death() {
    var _corpse = instance_create_layer(x, y, layer, obj_player_death);
    _corpse.facing_dir = facing_dir;
    instance_destroy();
}
