/// scr_prng — struct-based mulberry32 PRNG (PRD §8.4: Determinism & RNG isolation)
// GML exposes one global RNG stream, so generator and spawner code must never
// call random() / irandom(). gen_rng (chunk selection, dips, spurs) and fx_rng
// (drops, cosmetic variance) are created from this instead, so gameplay draws
// can never disturb level determinism.
//
// The canonical mulberry32 step is reproduced exactly. GML reals are doubles,
// so every intermediate is kept below 2^53 and the 32-bit multiply is split
// into 16-bit halves (scr_prng_mul32) — the output stream matches the
// reference implementation bit for bit.
//
// Sibling methods are called through the captured _p reference (_p.next(),
// _p.unit()), never bare: GML resolves bare function calls against the scope
// the anonymous function was created in (the calling instance), not the
// struct — a bare next() inside unit() throws "obj_<caller>.next not set".

function scr_prng_new(_seed) {
    var _p = { state: _seed & $FFFFFFFF };
    _p.next = function() {
        state = (state + $6D2B79F5) & $FFFFFFFF;
        var _t = state;
        _t = scr_prng_mul32(_t ^ (_t >> 15), _t | 1);
        _t = (_t ^ ((_t + scr_prng_mul32(_t ^ (_t >> 7), _t | 61)) & $FFFFFFFF)) & $FFFFFFFF;
        return (_t ^ (_t >> 14)) & $FFFFFFFF;
    };
    _p.unit = function() {
        return _p.next() / 4294967296;              // [0, 1)
    };
    _p.int = function(_n) {
        return floor(_p.unit() * _n);               // 0 .. _n-1
    };
    _p.chance = function(_prob) {
        return _p.unit() < _prob;
    };
    return _p;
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
