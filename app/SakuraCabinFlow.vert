VARYING vec2 spriteUv;
VARYING float visibility;
VARYING float tint;

vec3 streamline(float t, vec4 seed)
{
    // Lucid vent positions: outer left, center left, center right, outer right.
    vec3 origin = seed.w < .5 ? vec3(-.58,.755,.672)
        : seed.w < 1.5 ? vec3(-.127,.749,.708)
        : seed.w < 2.5 ? vec3(.113,.749,.708) : vec3(.68,.759,.66);
    float side = sign(origin.x);
    float outerVent = step(.4,abs(origin.x));
    float spread = mix(.13,1.,smoothstep(.0,.92,t));
    float wave = 6.283185*(seed.y+t*.19);
    float targetX = side*mix(.32,.54,outerVent);
    float x = mix(origin.x,targetX,t) + flowAim*.29*t*t + sin(wave)*.049*spread + (seed.z-.5)*.064*spread;
    float y = origin.y + .21*t + sin(t*3.14159)*.06 + cos(wave)*.038*spread;
    return vec3(x,y,origin.z - t*1.04);
}
void MAIN()
{
    vec4 seed = INSTANCE_DATA;
    float t = fract(seed.x + flowTime * mix(.91,1.04,seed.y));
    vec3 a = (VIEW_MATRIX * vec4(streamline(t,seed),1.0)).xyz;
    vec3 b = (VIEW_MATRIX * vec4(streamline(t+.018,seed),1.0)).xyz;
    vec2 d = b.xy - a.xy;
    vec2 along = length(d) > .00001 ? normalize(d) : vec2(0.,1.);
    vec2 across = vec2(-along.y,along.x);
    vec2 corner = UV0-.5;
    float width = mix(.015,.033,seed.y);
    float len = mix(.075,.143,flowAmount)*mix(.72,1.22,seed.z);
    a.xy += along*corner.x*len + across*corner.y*width;
    POSITION = PROJECTION_MATRIX*vec4(a,1.);
    spriteUv = UV0;
    float envelope = smoothstep(.015,.10,t)*(1.0-smoothstep(.70,.99,t));
    float density = 1.0-smoothstep(mix(.29,.98,flowAmount),mix(.56,1.18,flowAmount),seed.z);
    visibility = envelope*density * smoothstep(.0,.16,flowAmount) * (.80+.18*flowAmount);
    tint = seed.y;
}