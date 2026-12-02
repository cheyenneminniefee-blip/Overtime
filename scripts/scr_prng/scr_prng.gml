/// scr_prng — struct-based mulberry32 PRNG (PRD §8.4: Determinism & RNG isolation)
// GML exposes one global RNG stream, so generator and spawner code must never
// call random() / irandom(). gen_rng (chunk selection, dips, spurs) and fx_rng
// (drops, cosmetic variance) are created from this instead, so gameplay draws
// can never disturb level determinism.
//
// Plain script functions taking the state struct as the first argument —
// deliberately NOT struct methods. Anonymous functions created in a script run
// with the calling instance's scope (locals are not captured, self is not
// rebound), so _p.next()-style method calls throw "obj_<caller>.x not set".
//
// The canonical mulberry32 step is reproduced exactly. GML reals are doubles,
// so every intermediate is kept below 2^53 and the 32-bit multiply is split
// into 16-bit halves (scr_prng_mul32) — the output stream matches the
// reference implementation bit for bit.

function scr_prng_new(_seed) {
    return { state: _seed & $FFFFFFFF };
}

function scr_prng_next(_p) {
    _p.state = (_p.state + $6D2B79F5) & $FFFFFFFF;
    var _t = _p.state;
    _t = scr_prng_mul32(_t ^ (_t >> 15), _t | 1);
    _t = (_t ^ ((_t + scr_prng_mul32(_t ^ (_t >> 7), _t | 61)) & $FFFFFFFF)) & $FFFFFFFF;
    return (_t ^ (_t >> 14)) & $FFFFFFFF;
}

function scr_prng_unit(_p) {
    return scr_prng_next(_p) / 4294967296;           // [0, 1)
}

function scr_prng_int(_p, _n) {
    return floor(scr_prng_unit(_p) * _n);            // 0 .. _n-1
}

function scr_prng_chance(_p, _prob) {
    return scr_prng_unit(_p) < _prob;
}

function scr_prng_mul32(_a, _b) {
    // (_a * _b) mod 2^32, exact in doubles via 16-bit halves
    var _al = _a & $FFFF;
    var _ah = _a >> 16;
    var _bl = _b & $FFFF;
    var _bh = _b >> 16;
    var _mid = ((_ah * _bl) + (_al * _bh)) & $FFFF;
    return ((_al * _bl) + (_mid << 16)) & $FFFFFFFF;
}
