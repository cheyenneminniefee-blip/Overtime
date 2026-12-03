/// scr_tpl_export_all — export every chunk that has a header (F4)
// Writes to templates_workshop.json (NOT templates.json): with the sandbox
// on, this file lands in the save area, and save-area files shadow the
// bundled catalog on reads. A separate name lets scr_tpl_load_all merge the
// fresh export on top of the committed catalog instead of hiding it.
function scr_tpl_export_all() {
    var _list = [];
    var _skipped = 0;
    with (obj_tpl_header) {
        // "unnamed" is the obj_tpl_header Create default — a header that was
        // never configured. Exporting it would merge a junk "unnamed" entry
        // over a real catalog chunk (merge is by name), so refuse instead.
        if (tpl_name == "unnamed" || string_length(tpl_name) == 0) { _skipped++; continue; }
        var _cx = floor(x / CHUNK_PITCH_W_PX);
        var _cy = floor(y / CHUNK_PITCH_H_PX);
        var _tpl = scr_tpl_export(_cx, _cy);
        if (_tpl != noone) array_push(_list, _tpl);
    }
    if (_skipped > 0) {
        show_debug_message("scr_tpl_export_all: skipped " + string(_skipped) +
            " header(s) with the default 'unnamed' name — set tpl_name on every obj_tpl_header before exporting.");
    }

    if (array_length(_list) == 0) {
        show_debug_message("scr_tpl_export_all: no templates found.");
        return;
    }

        var _path = working_directory + "templates_workshop.json";

    var _f = file_text_open_write(_path);
    file_text_write_string(_f, json_stringify(_list));
    file_text_close(_f);

    show_debug_message("Exported " + string(array_length(_list)) + " templates -> " + _path);
}