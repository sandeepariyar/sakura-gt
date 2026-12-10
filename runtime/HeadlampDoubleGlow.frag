VARYING float frontView;
VARYING vec2 washUv;
void MAIN() {
    // Compact bright core and broader skirt. Same billboard, depth and blend state.
    vec2 p = washUv * 2.0 - 1.0;
    float r2 = dot(p,p);
    float broad = max(0.0,1.0-r2);
    float hot = max(0.0,1.0-r2*5.4);
    hot *= hot;
    float outer = broad*broad;
    float alpha = power * (.52*hot + .70*outer);
    vec3 glow = mix(glowTint.rgb,vec3(1.0,.965,.91),.52*hot);
    FRAGCOLOR=vec4(glow,alpha*frontView);
}
