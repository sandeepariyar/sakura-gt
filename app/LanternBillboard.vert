VARYING vec2 washUv;
void MAIN() {
    // Billboard in view space, once per vertex. Centers and sizes remain instanced.
    vec4 center = VIEW_MATRIX * INSTANCE_MODEL_MATRIX * vec4(0.0,0.0,0.0,1.0);
    vec2 scale = vec2(length(INSTANCE_MODEL_MATRIX[0].xyz),
                      length(INSTANCE_MODEL_MATRIX[1].xyz));
    center.xy += VERTEX.xy * scale;
    // Keep scene depth occlusion, but place the halo just forward of the lantern center.
    // Lantern head: 25 cm wide/deep, 13.5 cm tall. Project the box's
    // half-extents onto the camera axis and keep a small clearance.
    vec3 viewDepth = abs(vec3(VIEW_MATRIX[0].z, VIEW_MATRIX[1].z, VIEW_MATRIX[2].z));
    float clearance = dot(viewDepth, vec3(.125, .0675, .125)) + .014;
    // Slide along the viewing ray, so perspective cannot displace the halo center.
    center.xyz *= max(.1, 1.0 - clearance / max(-center.z, .001));
    POSITION = PROJECTION_MATRIX * center;
    washUv = UV0;
}
