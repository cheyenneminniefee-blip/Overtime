// Collision overlay: red = solid. Compare against the stamped art above it.
if (!variable_global_exists("templates") || array_length(global.templates) == 0) exit;

var _t = global.templates[tpl_index];
draw_set_alpha(0.35);
draw_set_color(c_red);
for (var _r = 0; _r < CHUNK_H; _r++) {
    for (var _c = 0; _c < CHUNK_W; _c++) {
        if (_t.collision[_r * CHUNK_W + _c]) {
            draw_rectangle(_c * TILE_SIZE, _r * TILE_SIZE,
                           (_c + 1) * TILE_SIZE - 1, (_r + 1) * TILE_SIZE - 1, false);
        }
    }
}
draw_set_alpha(1);

// Info overlay: which template you're on and how to move
var _doors = _t.doors;
var _dstr = (_doors.l ? "L" : "") + (_doors.r ? "R" : "") + (_doors.u ? "U" : "") + (_doors.d ? "D" : "");
if (_dstr == "") _dstr = "none";
draw_set_color(c_white);
draw_text(8, 8,
    "[" + string(tpl_index + 1) + "/" + string(array_length(global.templates)) + "] " + _t.name + "\n" +
    "biome: " + _t.biome + " | doors: " + _dstr +
    " | floor: " + string(_t.floor_l) + "->" + string(_t.floor_r) + "\n" +
    "tags: " + json_stringify(_t.tags) + "\n" +
    "left/right = browse | up/down = jump 10");