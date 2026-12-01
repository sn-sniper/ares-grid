// Light-cycle cursor for Ghostty: when the cursor moves, a light wall
// streaks from the old position to the new one and fades out.
// Runs before ares-grid.glsl.

const vec3 ARES = vec3(1.00, 0.00, 0.00);
const float TRAIL_SECONDS = 0.32;

// Returns (distance to segment ab, projection 0 at a .. 1 at b).
vec2 sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return vec2(length(pa - ba * h), h);
}

float sdBox(vec2 p, vec2 halfSize) {
    vec2 d = abs(p) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 base = texture(iChannel0, fragCoord / iResolution.xy);
    vec3 col = base.rgb;

    // xy is the left/top corner in fragCoord space (origin bottom-left).
    vec4 cur = iCurrentCursor;
    vec4 prev = iPreviousCursor;
    vec2 cc = cur.xy + vec2(cur.z, -cur.w) * 0.5;
    vec2 pc = prev.xy + vec2(prev.z, -prev.w) * 0.5;
    float cellH = max(cur.w, 1.0);

    float age = iTime - iTimeCursorChange;
    float jump = length(cc - pc);
    // TUI repaints (Claude Code streaming) teleport the cursor across the
    // screen; streaking those would strobe, so long jumps are ignored.
    bool trail = iCursorVisible == 1 && age < TRAIL_SECONDS
              && jump > 1.0 && jump < iResolution.x * 0.45;

    if (trail) {
        vec2 seg = sdSegment(fragCoord, pc, cc);
        float d = seg.x, h = seg.y;
        float fade = 1.0 - age / TRAIL_SECONDS;
        fade *= fade;
        float core = 1.0 - smoothstep(cellH * 0.06, cellH * 0.2, d);
        float glow = exp(-d / (cellH * 0.35)) * 0.55;
        float taper = smoothstep(0.0, 1.0, h);
        col += ARES * (core + glow) * taper * fade;
    }

    if (iCursorVisible == 1) {
        float db = max(sdBox(fragCoord - cc, cur.zw * 0.5), 0.0);
        float pulse = 0.75 + 0.25 * sin(iTime * 5.0);
        col += ARES * exp(-db / (cellH * 0.25)) * 0.28 * pulse * step(0.001, db);
    }

    fragColor = vec4(col, base.a);
}
