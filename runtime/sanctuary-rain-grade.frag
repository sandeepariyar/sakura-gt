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
    // Four-edge falloff. The wide, clear center keeps the car and foreground light.
    vec2 edge = abs(uv - vec2(.50,.48));
    float side = .34 * smoothstep(.22,.50,edge.x);
    float topBottom = .37 * smoothstep(.245,.52,edge.y);
    // Keep the hood clear: ease out above the roof, with no horizontal seam.
    float skyline = smoothstep(.08,.19,uv.y)*(1.0-smoothstep(.25,.33,uv.y));
    float warmLamp = smoothstep(.10,.25,rgb.r-rgb.b)*smoothstep(.30,.64,y);
    float extraEdge = .065 * max(smoothstep(.25,.50,edge.x),smoothstep(.26,.51,edge.y));
    // Soft distant-ground falloff, tapering before the bodywork and nearby paving.
    float carWidth = smoothstep(.19,.29,uv.x)*(1.0-smoothstep(.70,.77,uv.x));
    float groundEnd = mix(.421,.326,carWidth);
    float distantGround = smoothstep(.22,.269,uv.y)*(1.0-smoothstep(groundEnd-.063,groundEnd,uv.y));
    float amber = smoothstep(.035,.12,rgb.r-rgb.b)*smoothstep(.15,.43,y);
    float protectBeam = smoothstep(.56,.65,uv.y)*amber;
    float vignette = 1.0 - (1.0 - side) * (1.0 - topBottom)
        * (1.0 - (extraEdge + .20 * skyline + .18*distantGround) * (1.0-max(.85*warmLamp,protectBeam)));
    vec3 result = (rgb + vec3(contrast) + controls.w * splitTone) * (1.0 - vignette);
    float highlight = smoothstep(.34,.86,y);
    float litBeam = smoothstep(.44,.67,uv.y)*amber;
    float exposure = mix(.70,.955,max(highlight,litBeam*.84));
    result *= exposure;
    return mix(rgb, clamp(result, 0.0, 1.0), strength);
}
void main() {
    vec4 c = texture(source, qt_TexCoord0);
    vec3 rgb = c.rgb / max(c.a, 0.0001);
    fragColor = vec4(sceneGrade(rgb, qt_TexCoord0, ubuf.controls)*c.a,c.a)*ubuf.qt_Opacity;
}