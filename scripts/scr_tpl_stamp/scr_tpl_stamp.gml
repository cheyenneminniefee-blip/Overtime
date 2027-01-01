/// scr_tpl_stamp(_tpl, _chunk_x, _chunk_y) — art + physics for one cell.
// Art writes RAW tile data, so flips/mirrors survive. The runtime tile layer
// must use the SAME tileset as the workshop layer or indices point at
// the wrong art.
// (_chunk_x, _chunk_y) is the template's TOP-LEFT grid cell; a multi-cell
// block (cells_w > 1) stamps across all the cells it covers.
function scr_tpl_stamp(_tpl, _chunk_x, _chunk_y) {
    var _tm = layer_tilemap_get_id(layer_get_id("Tiles_runtime"));
    var _tw = CHUNK_W * _tpl.cells_w;
    var _th = CHUNK_H * _tpl.cells_h;
    var _ox = _chunk_x * CHUNK_W;
    var _oy = _chunk_y * CHUNK_H;

    for (var _row = 0; _row < _th; _row++) {
        for (var _col = 0; _col < _tw; _col++) {
            var _data = _tpl.art[_row * _tw + _col];
            if (_data != 0) {
                tilemap_set(_tm, _data, _ox + _col, _oy + _row);
            }
        }
    }

    scr_tpl_spawn_solids(_tpl, _chunk_x, _chunk_y);

    // --- HAZARD ZONES (obj_void_kill) ---
    // Recreate each exported rect: origin is the zone's top-left, the sprite
    // (64x64, origin 0,0) is stretched to the rect with xscale/yscale, which
    // exactly restores the exported bbox. Guard for catalog entries exported
    // before the zones field existed.
    if (variable_struct_exists(_tpl, "zones")) {
        var _zx = _chunk_x * CHUNK_W_PX;
        var _zy = _chunk_y * CHUNK_H_PX;
        var _sw = sprite_get_width(spr_void_kill);
        var _sh = sprite_get_height(spr_void_kill);
        for (var _zi = 0; _zi < array_length(_tpl.zones); _zi++) {
            var _z = _tpl.zones[_zi];
            var _vk = instance_create_layer(_zx + _z.x, _zy + _z.y,
                                            layer_get_id("Instances"), obj_void_kill);
            _vk.image_xscale = _z.w / _sw;
            _vk.image_yscale = _z.h / _sh;
        }
    }
}
