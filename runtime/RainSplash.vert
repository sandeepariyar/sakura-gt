VARYING vec2 splashUv;
VARYING vec3 splashLife;
void MAIN(){
    float t=fract(phase+INSTANCE_DATA.x);
    float age=clamp((t-.815)/.168,0.0,1.0);
    splashUv=UV0;
    splashLife=vec3(age, step(.815,t)*(1.0-step(.983,t)),INSTANCE_DATA.z);
    float size=.13+age*(.16+.11*INSTANCE_DATA.y);
    vec3 v=vec3(VERTEX.x,0.0,VERTEX.y)*(size*.01);
    POSITION=INSTANCE_MODELVIEWPROJECTION_MATRIX*vec4(v,1.0);
}