VARYING float frontView;
VARYING vec2 washUv;
void MAIN() {
    vec2 p = washUv * 2.0 - 1.0;
    float r2 = dot(p,p);
    float edge = max(0.0,1.0-r2);
    float core = edge * edge;
    float alpha = power * core * mix(.26,1.0,core);
    FRAGCOLOR = vec4(glowTint.rgb,alpha*frontView);
}
