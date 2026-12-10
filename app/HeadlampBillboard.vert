VARYING vec2 washUv;
VARYING float frontView;
void MAIN() {
    vec4 worldCenter = MODEL_MATRIX * vec4(0.0,0.0,0.0,1.0);
    vec4 center = VIEW_MATRIX * worldCenter;
    vec2 scale = vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
    center.xy += VERTEX.xy * scale;
    center.z += .06;
    POSITION = PROJECTION_MATRIX * center;
    washUv = UV0;
    float facing = dot(normalize(MODEL_MATRIX[2].xyz), normalize(CAMERA_POSITION - worldCenter.xyz));
    frontView = smoothstep(.02,.48,facing);
}
