/// scr_audio — SFX + music helpers (PRD §4.3, §7)
// All gameplay sound goes through here so every effect gets the same
// treatment: one-shot playback with a small per-play pitch variance, plus a
// loop-safe music controller.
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

/// scr_sfx(_snd, _priority) — one-shot SFX with slight randomized pitch.
// _priority follows audio_play_sound semantics (0-100): when too many sounds
// play at once, lower-priority ones are culled. Gunplay/explosions deserve a
// higher priority than quiet footsteps.
function scr_sfx(_snd, _priority = 15) {
    var _inst = audio_play_sound(_snd, _priority, false);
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
    if (variable_global_exists("mus_current")) {
        audio_stop_sound(global.mus_current);
        global.mus_current = -1;
    }
}
