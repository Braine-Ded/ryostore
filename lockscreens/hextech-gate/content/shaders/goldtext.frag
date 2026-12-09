#version 440
// Casts rendered glyphs in brass: a vertical pale-to-deep ramp keyed by the
// glyph alpha, with a slow diagonal sheen that crosses every few seconds.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 hi;
    vec4 mid;
    vec4 lo;
    float sheen;     // sweep position, -0.5..1.5
};
layout(binding = 1) uniform sampler2D source;

void main() {
    float a = texture(source, qt_TexCoord0).a;
    float y = qt_TexCoord0.y;
    vec3 c = y < 0.55
        ? mix(hi.rgb, mid.rgb, smoothstep(0.12, 0.55, y))
        : mix(mid.rgb, lo.rgb, smoothstep(0.55, 0.95, y));
    // a thin engraved highlight just under the cap line
    c += vec3(1.0, 0.96, 0.88) * 0.10 * exp(-pow((y - 0.30) * 18.0, 2.0));
    float d = qt_TexCoord0.x * 0.85 + y * 0.35 - sheen;
    c += vec3(1.0, 0.95, 0.84) * 0.42 * exp(-d * d * 140.0);
    fragColor = vec4(c * a, a) * qt_Opacity;
}
