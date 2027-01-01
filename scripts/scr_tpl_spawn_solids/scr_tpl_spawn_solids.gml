/// scr_tpl_spawn_solids(_tpl, _chunk_x, _chunk_y) — physics for one cell.
// Every unbroken horizontal run of collision cells becomes ONE instance, so
// however you placed solids in the workshop, the level gets the merged
// minimum instance count. Iterates the template's real dims (multi-cell
// blocks included); (_chunk_x, _chunk_y) is the block's top-left cell.
function scr_tpl_spawn_solids(_tpl, _chunk_x, _chunk_y) {
    var _ox = _chunk_x * CHUNK_W_PX;
    var _oy = _chunk_y * CHUNK_H_PX;
    var _tw = CHUNK_W * _tpl.cells_w;
    var _th = CHUNK_H * _tpl.cells_h;

    for (var _row = 0; _row < _th; _row++) {
        var _run = 0;
        for (var _col = 0; _col <= _tw; _col++) {
            var _solid = (_col < _tw) && (_tpl.collision[_row * _tw + _col] == 1);
            if (_solid) {
                _run++;
            } else if (_run > 0) {
                scr_spawn_solid_rect(_ox + (_col - _run) * TILE_SIZE,
                                     _oy +  _row        * TILE_SIZE,
                                     _run, 1);
                _run = 0;
            }
        }
    }
}
