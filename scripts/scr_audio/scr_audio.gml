/// scr_audio — SFX + music helpers (PRD §4.3, §7)
// All gameplay sound goes through here so every effect gets the same
// treatment: one-shot playback with a small per-play pitch variance, plus a
// loop-safe music controller.
//
// Audio groups: ONLY audiogroup_default loads automatically at game start.
// Every other group must be loaded with audio_group_load() before any of its
// sounds can play (otherwise the runner warns "Audio group ... is not
// loaded" and the play call returns a dead handle). scr_audio_ensure_groups()
// requests both custom groups once; the scr_sfx / scr_music_play entry points
// then refuse to play until their group actually reports loaded, so an early
// press during the load window drops its sound silently instead of crashing.
//
// Determinism note (PRD §8.4): the no-random rule covers the level
// generator and spawner logic only. Audio is presentation, not simulation —
// random() here is fine and must not feed back into gameplay state.
//
// Asset map (add new sounds here as they land):
//   snd_jumpSand    — jump takeoff (desert)
//   snd_walkSand    — footstep (desert)
//   snd_swordSwing  — sword swings (all directions, air included)
//   snd_hitHurt     — damage lands (player hurt + enemy hit reactions)
//   snd_explosion   — grenade detonation (chain detonations included)
//   mus_Desert_Surface — desert surface levels (looped, streamed)

#macro SFX_PITCH_VARIANCE 0.06   // ±6% per play — kills the machine-gun effect

/// scr_audio_ensure_groups() — request the custom audio groups once.
// Called by scr_sfx / scr_music_play. Loading is asynchronous; entry points
// gate on audio_group_is_loaded() before playing.
function scr_audio_ensure_groups() {
    if (variable_global_exists("audio_groups_requested")) exit;
    global.audio_groups_requested = true;
    if (!audio_group_is_loaded(audiogroup_sfx))   audio_group_load(audiogroup_sfx);
    if (!audio_group_is_loaded(audiogroup_music)) audio_group_load(audiogroup_music);
}

/// scr_sfx(_snd, _priority) — one-shot SFX with slight randomized pitch.
// _priority follows audio_play_sound semantics (0-100): when too many sounds
// play at once, lower-priority ones are culled. Gunplay/explosions deserve a
// higher priority than quiet footsteps.
function scr_sfx(_snd, _priority = 15) {
    scr_audio_ensure_groups();
    // Group still loading (only possible in the first frames of a run):
    // drop the sound silently instead of playing a dead handle.
    if (!audio_group_is_loaded(audiogroup_sfx)) return -1;
    var _inst = audio_play_sound(_snd, _priority, false);
    if (_inst < 0) return -1;   // play failed for any reason — never pitch a dead handle
    // Pitch the returned instance (not the asset) so concurrent takes of the
    // same sound keep their own pitch.
    audio_sound_pitch(_inst, 1 + (random(2) - 1) * SFX_PITCH_VARIANCE);
    return _inst;
}

/// scr_music_play(_track, _gain) — looped music with a same-track guard.
// Safe to call every frame or on every room entry: if the track is already
// playing, nothing happens; otherwise the previous track stops and the new
// one starts looping. Music assets should be Compressed - Streamed so the
// full track never sits in RAM.
function scr_music_play(_track, _gain = 0.7) {
    // NOTE: do NOT gate music on audio_group_is_loaded() — audio_group_load
    // never "loads" streamed audio (it plays straight from disk by design),
    // so a group holding only streamed tracks can report not-loaded forever.
    scr_audio_ensure_groups();
    if (variable_global_exists("mus_current")
    &&  global.mus_current == _track
    &&  audio_is_playing(_track)) exit;
    if (variable_global_exists("mus_current")) {
        audio_stop_sound(global.mus_current);
    }
    global.mus_current = _track;
    audio_play_sound(_track, 1, true);   // loop
    audio_sound_gain(_track, _gain, 0);
}

/// scr_music_stop() — stop whatever track is playing (boss stings, menus).
function scr_music_stop() {
    if (variable_global_exists("mus_current")
    &&  global.mus_current != -1) {
        audio_stop_sound(global.mus_current);
        global.mus_current = -1;
    }
}
