# Art reference

Templates only — nothing here is loaded by the game or referenced in Overtime.yyp.

## pad_icons_template.png (132x12)

Layout for `spr_ui_pad_icons`: a single horizontal strip, 11 frames of 12x12.
Draw directly over this file (keep the 12 px cell grid exact), then in the IDE:
Create Sprite -> name `spr_ui_pad_icons` -> Image > Import from strip ->
images per row = 11. Origin: middle-centre (6,6).

Frame order (matches the PAD_ICON_* macros the menu code will use):

  0 A (gp_face1)   1 B (gp_face2)   2 X (gp_face3)   3 Y (gp_face4)
  4 LB (gp_shoulderl)               5 RB (gp_shoulderr)
  6 LT (gp_axisl2)  7 RT (gp_axisr2)
  8 Start (gp_start)  9 D-pad  10 left stick

Palette: #363636 outline, #ececec body. No cyan in the icons — focus/selection
is shown by spr_ui_cursor / spr_ui_row_highlight next to the glyph.
pad_icons_template_8x_preview.png is a zoomed copy with cell labels; draw in
the real 132x12 file, not the preview.
