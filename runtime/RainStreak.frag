VARYING float rainOpacity;
void MAIN(){ if(rainOpacity<.01) discard; FRAGCOLOR=vec4(.74,.87,1.0,rainOpacity); }