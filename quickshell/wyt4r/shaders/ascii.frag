#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float fill;
    float reveal;
    vec2 grid;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D glyphs;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
    vec2 pos = qt_TexCoord0 * grid;
    vec2 cell = floor(pos);

    if (hash(cell) >= fill || hash(cell + 7.0) < reveal) {
        fragColor = vec4(0.0);
        return;
    }

    vec3 c = texture(source, (cell + 0.5) / grid).rgb;
    float l = dot(c, vec3(0.299, 0.587, 0.114));

    // pick one of 9 characters by brightness
    float i = floor(clamp(pow(l, 0.6), 0.0, 0.999) * 9.0);
    float a = texture(glyphs, vec2((i + fract(pos.x)) / 9.0, fract(pos.y))).a;

    float boost = min(1.8, 1.0 / max(max(c.r, max(c.g, c.b)), 0.001));
    fragColor = vec4(mix(c * 0.12, c * boost, a), 1.0) * qt_Opacity;
}
