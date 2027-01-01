tpl_name  = "platform";
tpl_biome = "above";
tpl_tags  = ["room"];
tpl_doors = "R";   // "L", "R", "U", "D" in any combination, e.g. "LRD"

// Block size in chunk slots (override per instance via creation code).
// tpl_cells_w = 3 makes this header export a 60x23-tile block spanning three
// workshop slots — one constant section with guaranteed interior seams.
// The header itself must sit in the TOP-LEFT slot of the block. Doors/floor
// markers/markers/zones are all relative to the whole block. v1 supports
// single-row blocks only (tpl_cells_h must stay 1).
tpl_cells_w = 1;
tpl_cells_h = 1;