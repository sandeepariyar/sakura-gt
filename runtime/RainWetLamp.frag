VARYING vec2 washUv;
void MAIN(){
    vec2 p=washUv*2.0-1.0;
    float r2=dot(p,p);
    float e=max(0.0,1.0-r2);
    float c=e*e;
    float dry=power*c*mix(.26,1.0,c);
    float patches=smoothstep(.20,.80,.52+.28*sin(p.x*23.+p.y*8.)+.22*sin(p.x*8.-p.y*15.));
    float sheen=wetness*.14*c*patches;
    FRAGCOLOR=vec4(glowTint.rgb,dry+sheen);
}