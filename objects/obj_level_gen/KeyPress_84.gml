// Reload templates from disk first — picks up a fresh F4 export
// (templates_workshop.json) or pulled catalog changes without a restart.
scr_tpl_load_all();
last_rooms = scr_level_generate("above", 15, seed);
