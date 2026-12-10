#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 controls;
} ubuf;
layout(binding = 1) uniform sampler2D source;
// Portable LDR grade. RGB is display-referred, straight alpha.
// The renderer supplies uv; no textures or framework state are used in this function.
vec3 sceneGrade(vec3 rgb, vec2 uv, vec4 controls) {
    float strength = clamp(controls.x, 0.0, 1.0);
    float y = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
    float pivot = y - 0.43;
    float contrast = controls.y * pivot * (1.0 - 1.50 * abs(pivot));
    float toe = 1.0 - y;
    vec3 splitTone = toe * toe * vec3(-0.006, -0.003, 0.017)
                   + y * y * vec3(0.022, 0.008, -0.011);
    vec2 p = (uv - vec2(0.50, 0.46)) * vec2(1.0, 0.76);
    float vignette = controls.z * smoothstep(0.055, 0.40, dot(p,p));
    vec3 result = (rgb + vec3(contrast) + controls.w * splitTone) * (1.0 - vignette);
    float highlight = smoothstep(.40,.92,y);
    float exposure = mix(.65,.82,highlight);
    result *= exposure;
    return mix(rgb, clamp(result, 0.0, 1.0), strength);
}
void main() {
    vec4 c = texture(source, qt_TexCoord0);
    vec3 rgb = c.rgb / max(c.a, 0.0001);
    fragColor = vec4(sceneGrade(rgb, qt_TexCoord0, ubuf.controls)*c.a,c.a)*ubuf.qt_Opacity;
}