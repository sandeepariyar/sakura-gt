VARYING vec3 proxyPosition;
void MAIN() {
    // Optical depth through a feathered ellipsoid; no ray march.
    vec3 ray = normalize(proxyPosition - cameraInProxy);
    vec3 offset = cross(cameraInProxy,ray);
    float chord2 = max(0.0,1.0-dot(offset,offset));
    float middle = clamp((cameraInProxy-dot(cameraInProxy,ray)*ray).z,-1.0,1.0);
    float nearLamp = mix(1.0,.38,smoothstep(-.85,.85,middle));
    FRAGCOLOR = vec4(beamTint.rgb, power * sqrt(chord2)*chord2*nearLamp);
}