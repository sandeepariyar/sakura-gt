// Convert a tangent-space micro normal to the world space expected by Qt.
vec3 surfaceDetail(vec3 n, vec3 dp1, vec3 dp2, vec2 duv1, vec2 duv2, vec2 bump)
{
    vec3 dp2perp = cross(dp2, n);
    vec3 dp1perp = cross(n, dp1);
    vec3 t = dp2perp * duv1.x + dp1perp * duv2.x;
    vec3 b = dp2perp * duv1.y + dp1perp * duv2.y;
    float m = max(dot(t,t), dot(b,b));
    if (m < 1e-17)
        return n;
    return normalize(n + (t * bump.x + b * bump.y) * inversesqrt(m));
}
// Pigmented metallic base and optically smoother dielectric top coat.
// Coherent reflection accents: broad lobes in world direction, no extra texture or pass.
vec3 horizonColorLobes(vec3 ray, float palette)
{
    float canopy = smoothstep(-.10,.42,ray.y);
    float side = smoothstep(-.70,.30,ray.x + .26*ray.z);
    float warm = smoothstep(.06,.68,-ray.x + .24*ray.z);
    float cool = smoothstep(-.18,.66,ray.x + .28*ray.z);
    vec3 sakura = vec3(.90,.23,.50) * canopy * (.52+.48*side);
    vec3 city = vec3(.19,.62,1.02) * cool*(.44+.56*canopy)
              + vec3(1.0,.66,.23) * warm * smoothstep(-.19,.25,ray.y);
    return mix(sakura,city,step(1.5,palette))*step(.5,palette);
}
float blossomLobe(vec2 p, vec2 center, vec2 radii)
{
    vec2 d=(p-center)/radii;
    return exp(-dot(d,d)*1.5);
}
// Low-frequency reflection rig: canopy and lantern shapes in the clearcoat ray.
// No frame history, decals, reflection textures, or secondary scene render.
vec3 sakuraClearcoat(vec3 wp, vec3 ray)
{
    float rise=smoothstep(.03,.36,ray.y);
    vec2 p=wp.xz+ray.xz*clamp((2.85-wp.y)/max(.15,ray.y),0.0,6.0);
    float petal= .76*blossomLobe(p,vec2(-1.35,.72),vec2(1.42,1.31))
               + .80*blossomLobe(p,vec2(1.31,-.34),vec2(1.35,1.58))
               + .52*blossomLobe(p,vec2(.12,1.76),vec2(1.15,.85))
               + .82*blossomLobe(p,vec2(-.85,-2.1),vec2(1.78,1.62)) + .66*blossomLobe(p,vec2(1.38,-3.15),vec2(1.59,1.62));
    float inner=blossomLobe(p,vec2(1.02,-.48),vec2(.78,.89))
               + .75*blossomLobe(p,vec2(-1.44,.88),vec2(.84,.72));
    float amber=blossomLobe(ray.xz,vec2(.54,.67),vec2(.38,.47))
               + .55*blossomLobe(ray.xz,vec2(-.71,.56),vec2(.43,.34));
    return rise*(petal*vec3(.89,.20,.43)+inner*vec3(.29,.15,.23))
         + amber*smoothstep(-.30,.3,ray.y)*vec3(.44,.26,.12);
}
float blossomPlate(vec2 p,vec2 c,vec2 h,float feather)
{
    vec2 d=abs(p-c)-h;
    return 1.0-smoothstep(-feather,feather,max(d.x,d.y));
}
float branchGap(vec2 p,vec2 a,vec2 b,float radius,float feather)
{
    vec2 axis=b-a;
    vec2 d=p-a-axis*clamp(dot(p-a,axis)/dot(axis,axis),0.0,1.0);
    return 1.0-smoothstep(radius,radius+feather,length(d));
}
vec4 sakuraBranchReflection(vec3 wp,vec3 ray,float soft)
{
    // One world-anchored canopy shared by the roof, windows, and paint.
    float up=smoothstep(.035,.36,ray.y);
    vec2 p=wp.xz+ray.xz*clamp((2.85-wp.y)/max(.15,ray.y),0.0,7.0);
    float f=max(soft, clamp(length(fwidth(p))*.6,.035,.23));
    float a=max(blossomPlate(p,vec2(-1.44,-1.80),vec2(.78,.66),f),
                blossomPlate(p,vec2(-.83,-2.36),vec2(.66,.62),f));
    a=max(a,blossomPlate(p,vec2(-1.55,-2.74),vec2(.82,.43),f));
    float b=max(blossomPlate(p,vec2(.76,-3.04),vec2(.62,.84),f),
                blossomPlate(p,vec2(1.43,-2.57),vec2(.74,.67),f));
    b=max(b,blossomPlate(p,vec2(1.56,-3.49),vec2(.57,.48),f));
    float c=max(blossomPlate(p,vec2(1.25,-.44),vec2(.69,.66),f),
                blossomPlate(p,vec2(.57,-.93),vec2(.58,.47),f));
    float stem=branchGap(p,vec2(-.15,.42),vec2(-.96,-2.82),.085,f*.8);
    stem=max(stem,branchGap(p,vec2(-.60,-1.13),vec2(1.25,-3.30),.071,f*.8));
    stem=max(stem,branchGap(p,vec2(.21,-1.92),vec2(1.46,-1.01),.065,f*.8));
    float d=max(blossomPlate(p,vec2(-2.38,1.79),vec2(.65,.94),f),
                blossomPlate(p,vec2(-1.54,2.52),vec2(.67,.62),f));
    d=max(d,blossomPlate(p,vec2(-2.81,2.80),vec2(.52,.54),f));
    float e=max(blossomPlate(p,vec2(-3.32,3.8),vec2(.67,.53),f),
                blossomPlate(p,vec2(-2.67,4.14),vec2(.53,.49),f));
    stem=max(stem,branchGap(p,vec2(-1.30,1.35),vec2(-2.98,3.57),.107,f*.84));
    stem=max(stem,branchGap(p,vec2(-2.24,2.54),vec2(-3.37,2.50),.073,f*.84));
    vec3 canopy=d*vec3(.69,.17,.37)+e*vec3(.54,.16,.28)+a*vec3(.62,.16,.34)+b*vec3(.73,.24,.43)+c*vec3(.38,.115,.26);
    float branch=stem*up;
    return vec4(canopy*up*(1.0-.83*stem),branch);
}
void MAIN()
{
    vec3 n = normalize(NORMAL);
    vec2 uv = UV0;
    vec2 uvx = dFdx(uv);
    vec2 uvy = dFdy(uv);
    vec3 px = dFdx(VAR_WORLD_POSITION);
    vec3 py = dFdy(VAR_WORLD_POSITION);
    vec2 grain = uv * flakeTiling;
    vec2 flakes = texture(flakeNormal, grain).rg * 2.0 - 1.0;
    vec2 orangePeel = texture(flakeNormal, uv * 1.37 + vec2(0.13,0.39)).rg * 2.0 - 1.0;
    // Fade sparkle below pixel resolution; avoid temporal glitter on orbit.
    float resolvable = 1.0 - smoothstep(0.45, 2.5, max(length(uvx), length(uvy)) * flakeTiling * 90.0);
    float face = clamp(dot(n, normalize(VIEW_VECTOR)), 0.0, 1.0);
    float edge = (1.0-face)*(1.0-face);
    vec3 pigment = mix(facePigment, edgePigment, 0.55 * edge);
    BASE_COLOR = vec4(pigment * (1.0 + flakes.x * pigmentVariation * resolvable), 1.0);
    NORMAL = surfaceDetail(n, px, py, uvx, uvy, flakes * flakeStrength * resolvable);
    if (accentPalette > .5) {
        vec3 ray = reflect(-normalize(VIEW_VECTOR), n);
        float highlight = .13 + .28*edge;
                if (accentPalette > 3.5) {
            vec4 crown=sakuraBranchReflection(VAR_WORLD_POSITION,ray,.25);
            float upper=smoothstep(.41,.78,VAR_WORLD_POSITION.y);
            EMISSIVE_COLOR = upper*(sakuraClearcoat(VAR_WORLD_POSITION,ray)*(.29+.22*edge)
                           + crown.rgb*(.25+.17*edge))*(1.0-.26*crown.a);
        } else {
            EMISSIVE_COLOR = horizonColorLobes(ray,accentPalette)*highlight;
        }
    }
    METALNESS = metallicLevel;
    ROUGHNESS = clamp(baseRoughness + abs(flakes.y) * resolvable * 0.06, 0.07, 0.92);
    SPECULAR_AMOUNT = topSpecular;
    CLEARCOAT_AMOUNT = coatWeight;
    CLEARCOAT_ROUGHNESS = coatRoughness;
    CLEARCOAT_NORMAL = surfaceDetail(n, px, py, uvx, uvy, orangePeel * peelStrength);
}

