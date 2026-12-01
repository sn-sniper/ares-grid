// Ares Grid surface pass for Ghostty.
//
// Grid floor only paints pixels that are plain terminal background, so text
// and Claude Code's colored cells are never covered or blurred.
// Branches depend only on uniforms so fwidth() stays well-defined.

const vec3 ARES  = vec3(1.00, 0.00, 0.00);
const float PI = 3.14159265;

const float GRID_STRENGTH  = 0.17;
const float BOOT_SECONDS   = 0.9;

float hash11(float n) { return fract(sin(n * 127.1) * 43758.5453); }

float bgMask(vec3 c) {
    return 1.0 - smoothstep(0.015, 0.06, distance(c, iBackgroundColor));
}

float gridLine(float v) {
    float d = abs(fract(v + 0.5) - 0.5);
    return 1.0 - smoothstep(0.0, fwidth(v) * 1.25, d);
}

vec3 floorGrid(vec2 uv, float t) {
    const float horizon = 0.38;
    float aspect = iResolution.x / iResolution.y;
    float d = max(horizon - uv.y, 0.002);
    float z = 0.35 / d;
    float x = (uv.x - 0.5) * aspect * z;

    float lines = max(gridLine(x * 6.0), gridLine(z * 3.0 + t * 1.4));
    // Lines converge into moire near the horizon; fog them out.
    float fog = smoothstep(0.0, 0.16, d);
    float onFloor = 1.0 - smoothstep(horizon - 0.002, horizon, uv.y);

    float hy = abs(uv.y - horizon);
    vec3 horizonGlow = ARES * (exp(-hy * 90.0) * 0.22 + exp(-hy * 9.0) * 0.045);

    return ARES * lines * GRID_STRENGTH * fog * onFloor + horizonGlow;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float t = iTime;

    // Derez glitch: roughly every 6.5 s, sometimes, a band tears for 140 ms.
    float cyc = floor(t / 6.5);
    float local = t - cyc * 6.5;
    float on = step(local, 0.14) * step(0.45, hash11(cyc));
    float by = hash11(cyc + 3.7);
    float bh = 0.012 + 0.03 * hash11(cyc + 9.1);
    float inBand = on * step(abs(uv.y - by), bh);
    float shift = (hash11(cyc + floor(local * 60.0)) - 0.5) * 0.03 * inBand;

    vec4 base = texture(iChannel0, uv);
    vec3 col = texture(iChannel0, uv + vec2(shift, 0.0)).rgb;

    col += floorGrid(uv, t) * bgMask(base.rgb);

    float sweep = exp(-pow((fract(-uv.y + t * 0.07) - 0.5) * 16.0, 2.0));
    col += ARES * sweep * 0.018;

    vec2 v = (uv - 0.5) * vec2(1.0, 1.15);
    col *= 1.0 - 0.22 * pow(length(v) * 1.35, 2.6);

    // Rez-in at launch: a red beam scans top to bottom, revealing the frame.
    if (t < BOOT_SECONDS) {
        float beam = 1.0 - t / BOOT_SECONDS;
        float revealed = smoothstep(beam - 0.004, beam + 0.004, uv.y);
        col *= mix(0.08, 1.0, revealed);
        float db = abs(uv.y - beam);
        col += ARES * (exp(-db * 140.0) * 1.4 + exp(-db * 14.0) * 0.25);
    }

    fragColor = vec4(col, base.a);
}
