#version 440
// Hextech Gate backdrop: an abyssal field, a brass hex lattice that wakes in
// rings around the core, slow volumetric shafts, ripples on every keystroke.
// Compiled to hexfield.frag.qsb with qsb (see build-shaders.sh).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 res;        // item size in px
    vec2 core;       // core centre in px
    vec2 pointer;    // pointer in px
    float time;      // seconds
    float energy;    // 0..1, typing heat
    float ripple;    // seconds since the last keystroke
    float deny;      // 0..1 rejection flash
    float grant;     // 0..1 unlock bloom
    float intro;     // 0..1 power-on
    float scale;     // ui scale
};

const vec3 ABYSS = vec3(0.004, 0.039, 0.075);
const vec3 NAVY  = vec3(0.039, 0.078, 0.157);
const vec3 GOLD  = vec3(0.784, 0.667, 0.431);
const vec3 BRASS = vec3(0.471, 0.353, 0.157);
const vec3 HEX   = vec3(0.039, 0.784, 0.725);
const vec3 HEXHI = vec3(0.804, 0.980, 0.980);
const vec3 EMBER = vec3(0.910, 0.251, 0.341);

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1, 0)), u.x),
               mix(hash21(i + vec2(0, 1)), hash21(i + vec2(1, 1)), u.x), u.y);
}

// pointy-top hex tiling: xy = local offset, zw = cell id
vec4 hexCell(vec2 uv) {
    const vec2 r = vec2(1.0, 1.7320508);
    const vec2 h = r * 0.5;
    vec2 a = mod(uv, r) - h;
    vec2 b = mod(uv - h, r) - h;
    vec2 g = dot(a, a) < dot(b, b) ? a : b;
    return vec4(g, uv - g);
}

float hexDist(vec2 p) {
    p = abs(p);
    return max(dot(p, vec2(0.5, 0.8660254)), p.x);
}

void main() {
    vec2 frag = qt_TexCoord0 * res;
    vec2 d = frag - core;
    float minDim = min(res.x, res.y);
    float rad = length(d) / minDim;            // 0 at core, ~0.5 at the short edge

    // ---- base: deep radial field, a faint teal breath around the core ------
    vec3 col = mix(NAVY * 1.15, ABYSS, smoothstep(0.0, 0.95, rad));
    float breath = 0.5 + 0.5 * sin(time * 0.6);
    col += HEX * 0.05 * (0.6 + 0.4 * breath + energy) * exp(-rad * 5.0);

    // ---- volumetric shafts radiating from the core --------------------------
    // sampled on the unit circle so the field has no seam where atan wraps
    vec2 dirv = d / max(length(d), 1e-3);
    float shafts = noise(dirv * 2.6 + vec2(time * 0.05, -time * 0.04)) *
                   noise(dirv * 6.0 + vec2(-time * 0.03, time * 0.02) + 7.3);
    shafts = pow(shafts, 2.2) * smoothstep(0.7, 0.1, rad) * smoothstep(0.03, 0.16, rad);
    col += mix(GOLD * 0.08, HEX * 0.14, 0.35 + 0.5 * energy) * shafts * (0.6 + energy);

    // ---- brass hex lattice ---------------------------------------------------
    float cellPx = 54.0 * scale;
    vec2 uv = d / cellPx;
    vec4 hc = hexCell(uv);
    float edge = 0.5 - hexDist(hc.xy);                     // 0 on the wall
    float aa = 1.5 / cellPx;
    float wall = 1.0 - smoothstep(0.0, aa * 1.6, edge);
    float cellR = length(hc.zw * cellPx) / minDim;          // cell distance from core
    float id = hash21(hc.zw);

    // lattice is revealed from the core outward during intro, fades to the rim
    float reveal = smoothstep(intro * 0.9 + 0.02, intro * 0.9 - 0.08, cellR);
    float fade = smoothstep(0.62, 0.16, cellR) * smoothstep(0.075, 0.13, cellR);
    float latt = wall * fade * reveal;

    // keystroke ripple: a bright front travelling out from the core
    float front = ripple * 0.55;
    float ring = exp(-pow((cellR - front) * 16.0, 2.0)) * exp(-ripple * 1.6);
    // pointer lamp
    float pl = exp(-pow(length(frag - pointer) / (220.0 * scale), 2.0));
    // idle circuitry: random cells hum on and off
    float hum = smoothstep(0.92, 1.0, sin(time * (0.35 + id * 0.6) + id * 40.0)) * step(0.55, id);

    vec3 wallCol = mix(BRASS, GOLD, 0.25 + 0.5 * pl);
    vec3 lit = mix(HEX, HEXHI, ring);
    col += latt * wallCol * (0.10 + 0.22 * pl);
    col += latt * lit * (ring * 0.9 + hum * 0.28 + energy * 0.06);
    // faint cell fills where the ripple or a hum passes, gives the lattice depth
    float fill = (1.0 - wall) * fade * reveal * (ring * 0.10 + hum * 0.035);
    col += HEX * fill;

    // ---- rejection / unlock ----------------------------------------------------
    col = mix(col, col * 0.6 + EMBER * (latt * 0.75 * smoothstep(0.5, 0.15, cellR) + 0.07 * exp(-rad * 3.0)), deny * 0.85);
    col += mix(HEX, HEXHI, 0.4) * grant * (0.30 * exp(-rad * 2.4) + latt * 0.35 * smoothstep(0.55, 0.1, cellR));

    // ---- vignette, grain (kills banding in the deep gradients) -------------------
    vec2 q = qt_TexCoord0 - 0.5;
    col *= 1.0 - dot(q, q) * 1.15;
    col += (hash21(frag + fract(time) * 91.0) - 0.5) * 0.018;

    col *= smoothstep(0.0, 0.35, intro);
    fragColor = vec4(max(col, 0.0), 1.0) * qt_Opacity;
}
