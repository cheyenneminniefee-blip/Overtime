/// scr_gen_assign(_biome, _cell, _tags_pref, _need_l, _need_r, [_cells_w], [_quiet])
// _need_l/_need_r: edge heights required by already-assigned neighbors, or -1.
// _cells_w: required template width in chunk cells (default 1). Multi-cell
//   blocks are only returned when explicitly asked for; single-cell assigns
//   never receive one (and multi-row blocks never fit the walker at all).
// _quiet: suppress the NO TEMPLATE console message (used when probing
//   several block widths in a row — the caller logs one summary instead).
// Fallback: exact height + tags → exact + no tags → ±2 seam (jumpable) → free
// (picked only if the mask exists at NO height; the seam audit will flag it).
// Pool picks use gen_rng (PRD §8.4) — deterministic per level seed.
function scr_gen_assign(_biome, _cell, _tags_pref, _need_l, _need_r, _cells_w = 1, _quiet = false) {
    var _doors = { l: _cell.l, r: _cell.r, u: _cell.u, d: _cell.d };

    // Width/row-shape filter applied to every pool fetch
    var _by_shape = function(_pool) {
        var _out = [];
        for (var i = 0; i < array_length(_pool); i++) {
            var _t = _pool[i];
            if (_t.cells_w != _cells_w) continue;
            if (_t.cells_h != 1) continue;   // multi-row blocks: never assignable
            array_push(_out, _t);
        }
        return _out;
    };

    var _pool = _by_shape(scr_tpl_pool(_biome, _doors, _tags_pref, _need_l, _need_r, 0));
    if (array_length(_pool) == 0) _pool = _by_shape(scr_tpl_pool(_biome, _doors, [], _need_l, _need_r, 0));
    if (array_length(_pool) == 0) _pool = _by_shape(scr_tpl_pool(_biome, _doors, _tags_pref, _need_l, _need_r, 2));
    if (array_length(_pool) == 0) _pool = _by_shape(scr_tpl_pool(_biome, _doors, [], _need_l, _need_r, 2));

    if (array_length(_pool) == 0) {
        if (!_quiet) {
            show_debug_message("NO TEMPLATE: biome '" + _biome + "', mask '" +
                scr_gen_mask_string(_doors) + "', floor L" + string(_need_l) +
                "/R" + string(_need_r) + ", tags " + json_stringify(_tags_pref) +
                " — author one and re-export (F4).");
        }
        return noone;
    }
    return _pool[scr_prng_int(global.gen_rng, array_length(_pool))];
}
