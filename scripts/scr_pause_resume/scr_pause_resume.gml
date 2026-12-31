/// scr_pause_resume — unpause: restore the world, free the capture, remove the menu
// Called only from obj_menu_pause (Step), so self = the pause instance and
// its pause_surf variable resolves here. instance_destroy() destroys self.
function scr_pause_resume() {
    instance_activate_all();
    if (pause_surf != -1) && (surface_exists(pause_surf)) {
        surface_free(pause_surf);
    }
    pause_surf = -1;
    instance_destroy();
}
