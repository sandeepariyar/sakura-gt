VARYING vec2 spriteUv;
VARYING float visibility;
VARYING float tint;

void MAIN()
{
    vec2 uv = spriteUv*2.0-1.0;
    float crossfade = 1.0-smoothstep(.08,1.0,abs(uv.y));
    float tail = smoothstep(-1.0,.38,uv.x)*(1.0-smoothstep(.47,1.0,uv.x));
    float halo = .22*crossfade*tail;
    float core = .73*pow(crossfade,2.1)*tail;
    vec3 cool = mix(vec3(.25,.78,.79),vec3(.62,.94,1.0),tint);
    vec3 warm = mix(vec3(.92,.44,.55),vec3(1.,.73,.54),tint);
    vec3 color = mix(mix(cool,warm,flowWarmth),vec3(1.,.96,.96),.24*core);
    FRAGCOLOR = vec4(color,visibility*(core+halo));
}