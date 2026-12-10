VARYING vec2 washUv;
void MAIN() {
    float z = 1.0 - washUv.y;
    float x = 2.0 * washUv.x - 1.0;
    float side = abs(abs(x) - mix(.24,.34,z));
    float lobe = 1.0-smoothstep(.04,mix(.22,.58,z),side);
    float cutoff = smoothstep(.015,.16,z) * (1.0-smoothstep(.22,1.0,z));
    FRAGCOLOR = vec4(beamTint.rgb, power*lobe*cutoff);
}