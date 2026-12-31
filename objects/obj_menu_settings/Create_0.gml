/// obj_menu_settings — settings screen (opened from the title menu)
// Rows: 0 Master volume, 1 Music volume, 2 SFX volume, 3 Screenshake, 4 Back.
// Sliders adjust with left/right (edge + key-repeat while held); confirm
// toggles the checkbox row; confirm or Back (Esc/B) on the Back row saves and
// returns to the title. All layout is in 640 x 360 UI space.

#macro SETTINGS_ROW_BACK 4

row_index    = 0;
anim_tick    = 0;
repeat_timer = 0;   // key-repeat countdown for held left/right

// --- layout (640 x 360 UI space) ---
row_y0     = 128;   // first row centre y
row_gap    = 30;
row_label_x = 172;
track_cx   = 408;   // slider track centre (track is 104 wide, origin centre)
row_pct_x  = 478;   // right-aligned "NN%" value text
checkbox_x = 428;
back_y     = 266;

scr_settings_load();   // guarded: no-op if already loaded this run
