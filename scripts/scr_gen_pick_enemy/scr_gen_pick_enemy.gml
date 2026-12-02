/// scr_gen_pick_enemy — post-process enemy selection (PRD §8.4: spawner code
// draws from gen_rng, never the global RNG stream)
function scr_gen_pick_enemy() {
    var _pool = [obj_enemy_melee, obj_ranger_enemy, obj_shield_enemy, obj_grenade_enemy];
    return _pool[scr_prng_int(global.gen_rng, array_length(_pool))];
}
