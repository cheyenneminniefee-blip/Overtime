/// scr_tpl_load_all — load exported templates (file must be an Included File)
// Loads the committed catalog (datafiles/templates.json), then merges the
// live workshop export (templates_workshop.json, written by F4) on top of it
// by name. This keeps the two from shadowing each other: the sandbox save
// area takes priority over Included Files on reads, so a F4 export written
// as templates.json used to hide every catalog chunk added on disk after it.
function scr_tpl_load_all() {
    var _read = function(_fname) {
        if (!file_exists(_fname)) return "";
        var _f = file_text_open_read(_fname);
        var _s = "";
        while (!file_text_eof(_f)) {
            _s += file_text_read_string(_f);
            file_text_readln(_f);
        }
        file_text_close(_f);
        return _s;
    };

    global.templates = [];
    var _s = _read("templates.json");
    if (_s != "") {
        global.templates = json_parse(_s);
        // Byte size in the log: if this is much smaller than the catalog in
        // datafiles/, a stale save-area copy is shadowing the Included File.
        show_debug_message("templates.json: " + string(string_length(_s)) + " bytes");
    } else {
        show_debug_message("scr_tpl_load_all: templates.json not found in Included Files");
    }

    // Merge the workshop export: exported chunks replace same-named catalog
    // entries; hand-authored catalog chunks (not painted in rm_workshop)
    // are preserved.
    var _ws = _read("templates_workshop.json");
    if (_ws != "") {
        var _exported = json_parse(_ws);
        show_debug_message("templates_workshop.json: " + string(string_length(_ws)) + " bytes");
        for (var _e = 0; _e < array_length(_exported); _e++) {
            var _name = _exported[_e].name;
            // Defense against junk exports: an "unnamed" entry (the header
            // default) must never replace or join the catalog.
            if (_name == "unnamed" || string_length(_name) == 0) {
                show_debug_message("scr_tpl_load_all: ignored an 'unnamed' entry in templates_workshop.json.");
                continue;
            }
            var _found = false;
            for (var _t = 0; _t < array_length(global.templates); _t++) {
                if (global.templates[_t].name == _name) {
                    global.templates[_t] = _exported[_e];
                    _found = true;
                    break;
                }
            }
            if (!_found) array_push(global.templates, _exported[_e]);
        }
        show_debug_message("Merged " + string(array_length(_exported)) +
            " workshop-exported templates");
    }

	    // Normalize exports made before the floor-marker / block-size systems
    for (var _t2 = 0; _t2 < array_length(global.templates); _t2++) {
        if (!variable_struct_exists(global.templates[_t2], "floor_l")) global.templates[_t2].floor_l = 21;
        if (!variable_struct_exists(global.templates[_t2], "floor_r")) global.templates[_t2].floor_r = 21;
        if (!variable_struct_exists(global.templates[_t2], "cells_w")) global.templates[_t2].cells_w = 1;
        if (!variable_struct_exists(global.templates[_t2], "cells_h")) global.templates[_t2].cells_h = 1;
    }
    show_debug_message("Loaded " + string(array_length(global.templates)) + " room templates");
}
