VARYING float rainOpacity;
void MAIN(){
    float t = fract(phase + INSTANCE_DATA.x);
    float fall = clamp(1.0 - t/.82, 0.0, 1.0);
    float y = fall * (3.3 + INSTANCE_DATA.y*2.7);
    float len = (.10 + .14*INSTANCE_DATA.y) * min(1.0,y*10.0+.12);
    vec3 v = VERTEX * vec3(.000077, len*.01, .000077);
    v.y += y + len*.5;
    v.x += -.115*v.y;
    POSITION = INSTANCE_MODELVIEWPROJECTION_MATRIX * vec4(v,1.0);
    rainOpacity = (1.0-smoothstep(.807,.822,t)) * smoothstep(.015,.095,t) * (.31+.27*INSTANCE_DATA.z);
}