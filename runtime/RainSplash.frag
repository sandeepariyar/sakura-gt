VARYING vec2 splashUv;
VARYING vec3 splashLife;
void MAIN(){
    vec2 p=splashUv*2.0-1.0;
    float r=length(p);
    float age=splashLife.x;
    float ring=(1.0-smoothstep(.034,.12,abs(r-(.19+.57*age))));
    float broken=.55+.45*smoothstep(-.4,.75,sin(p.x*11.+p.y*17.+age*2.));
    float speck=1.0-smoothstep(.06,.32,r);
    float alpha=(.73*ring*broken+.35*speck*(1.0-age))*smoothstep(0.,.11,age)*(1.0-age)*splashLife.y;
    alpha*=.47+.40*splashLife.z;
    if(alpha<.012) discard;
    FRAGCOLOR=vec4(mix(vec3(.64,.77,.94),vec3(1.,.88,.75),splashLife.z),alpha);
}