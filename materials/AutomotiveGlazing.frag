VARYING vec3 glazingWorldNormal;
VARYING vec3 glazingWorldPosition;
VARYING vec3 glazingToCamera;

// Single-shell regular automotive glazing. Transmit the actual cabin using
// framebuffer compositing; no screen-space refraction or fake second shell.
vec2 probeUv(vec3 d)
{
    return vec2(atan(d.x, d.z) * 0.159154943 + 0.5,
                0.5 + asin(clamp(d.y, -1.0, 1.0)) * 0.318309886);
}
float fresnelDielectric(float c, float ior)
{
    float s2 = (1.0 - c*c) / (ior * ior);
    float t = sqrt(max(1.0 - s2, 0.0));
    float rs = (c-ior*t)/(c+ior*t);
    float rp = (ior*c-t)/(ior*c+t);
    return 0.5*(rs*rs+rp*rp);
}
vec3 aces(vec3 x)
{
    return clamp(x*(2.51*x+.03)/(x*(2.43*x+.59)+.14), 0.0, 1.0);
}
vec3 toSrgb(vec3 c)
{
    return mix(12.92*c, 1.055*pow(c,vec3(1.0/2.4))-.055, step(vec3(.0031308),c));
}
vec3 studioProjection(vec3 wp, vec3 r)
{
    vec3 localPos = wp - vec3(0.0, .85, 0.0);
    vec3 halfSize = vec3(4.0, 3.75, 6.2);
    vec3 direction = mix(vec3(-1.0), vec3(1.0), step(vec3(0.0), r));
    vec3 safeR = direction * max(abs(r), vec3(.0001));
    vec3 exitDistances = (direction * halfSize - localPos) / safeR;
    float t = min(exitDistances.x, min(exitDistances.y, exitDistances.z));
    vec3 parallaxDirection = normalize(localPos + r * t);
    return normalize(mix(r, parallaxDirection, .76));
}
float softCard(vec2 p, vec2 center, vec2 extent, vec2 edge)
{
    vec2 d = abs(p-center);
    vec2 m = 1.0-smoothstep(extent-edge,extent+edge,d);
    return m.x*m.y;
}
vec3 glassCards(vec3 wp, vec3 ray)
{
    // One finite ceiling rig and one finite side rig. These are reflection-only;
    // underlying diffuse studio lighting remains in the Qt scene light probe.
    float ty = (3.12-wp.y) / max(ray.y, .025);
    vec3 ceiling = wp+ray*ty;
    float ceilingGate = smoothstep(.08,.20,ray.y);
    float softbox = softCard(ceiling.xz,vec2(-1.28,.6),vec2(.57,2.85),vec2(.12,.25));
    softbox += .63*softCard(ceiling.xz,vec2(1.48,.3),vec2(.36,2.32),vec2(.10,.24));
    float silk = softCard(ceiling.xz,vec2(-.18,-.25),vec2(2.45,3.8),vec2(.81,.8));
    float sideX = ray.x < 0.0 ? -3.4 : 3.4;
    float tx = abs(sideX-wp.x)/max(abs(ray.x),.025);
    vec3 wall = wp+ray*tx;
    float side = softCard(wall.yz,vec2(1.93,.28),vec2(.37,2.72),vec2(.18,.36));
    side *= smoothstep(.22,.40,abs(ray.x));
    return ceilingGate*(vec3(3.55,3.43,3.23)*softbox + vec3(.24,.33,.41)*silk)
         + vec3(1.43,1.63,1.88)*side;
}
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
vec4 reflectedNearCrown(vec3 wp,vec3 ray)
{
    // Low-frequency nearby canopy, shifted by reflected direction for parallax.
    vec2 p=wp.xz+ray.xz*.43;
    float f=max(.055,min(.18,length(fwidth(p))*.75));
    float a=max(blossomPlate(p,vec2(-.37,.47),vec2(.34,.32),f),
                blossomPlate(p,vec2(-.62,.75),vec2(.30,.22),f));
    a=max(a,blossomPlate(p,vec2(-.19,.76),vec2(.19,.21),f));
    float b=max(blossomPlate(p,vec2(.43,.11),vec2(.25,.32),f),
                blossomPlate(p,vec2(.62,.27),vec2(.28,.22),f));
    float twig=branchGap(p,vec2(-.65,.88),vec2(.36,.19),.032,f*.68);
    twig=max(twig,branchGap(p,vec2(-.21,.58),vec2(-.49,.31),.027,f*.68));
    float mask=smoothstep(.78,1.10,wp.y);
    return vec4(mask*(vec3(.69,.24,.43)*a+vec3(.36,.13,.26)*b)*(1.0-.82*twig),twig*mask);
}
void MAIN()
{
    vec3 n = normalize(glazingWorldNormal);
    vec3 v = normalize(glazingToCamera);
    if (dot(n,v) < 0.0) n = -n;
    float nv = max(dot(n,v), 0.001);
    float r = fresnelDielectric(nv, glassIor);
    // Effective reflection across both thin, optically incoherent air/glass interfaces.
    float reflection = 2.0*r/(1.0+r);
    vec3 ray = reflect(-v,n);
    vec3 probeDirection = environmentMap ? ray : studioProjection(glazingWorldPosition, ray);
    vec2 uv = probeUv(probeDirection);
    vec3 spec = environmentMap ? textureLod(opticalStudio, uv, 1.8).rgb : texture(opticalStudio, uv).rgb;
    if (!coatedStudio) {
        float oldAtt = (1.0-reflection) * (1.0-exp(-absorbance/max(nv,.36)));
        vec3 oldSpec = toSrgb(aces(spec * hdrExposure));
        FRAGCOLOR = vec4(reflection*oldSpec + oldAtt*tintSrgb, reflection+oldAtt);
        return;
    }
    // A restrained coating layer is an art-directed approximation, not measured Lucid glass.
    float coatedReflection = reflection + (1.0-reflection)*coatingReflectance;
    float extinction = 1.0-exp(-(absorbance + coatingDensity) / max(nv, .43));
    float absorption = (1.0-coatedReflection)*extinction;
    vec3 lights = environmentMap ? spec*1.26 : spec*.58 + glassCards(glazingWorldPosition, ray);
    float canopyCoat=0.0;
    if (accentPalette > 3.5) {
                vec4 crown=sakuraBranchReflection(glazingWorldPosition,ray,.09);
        vec4 nearCrown=reflectedNearCrown(glazingWorldPosition,ray);
        crown.rgb=max(crown.rgb,nearCrown.rgb*.77);
        crown.a=max(crown.a,nearCrown.a*.7);
        canopyCoat=.13*smoothstep(.04,.48,max(crown.r,crown.b));
        lights *= 1.0-.40*crown.a;
        lights += sakuraClearcoat(glazingWorldPosition,ray)*.42 + crown.rgb*(2.1+.60*(1.0-nv));
    } else if (accentPalette > .5) {
        lights += horizonColorLobes(ray,accentPalette)*(.21+.39*(1.0-nv));
    }
    float cardLuma = dot(lights, vec3(.2126,.7152,.0722));
    // Make bright reflections survive the display-referred blend without lifting dark areas.
    float highlightWeight = (1.0-coatedReflection-absorption)
                          * .19 * smoothstep(.27,2.65,cardLuma);
    float layer = coatedReflection+highlightWeight+canopyCoat*(1.0-coatedReflection-absorption);
    vec3 reflectedSrgb = toSrgb(aces(lights * hdrExposure));
    FRAGCOLOR = vec4(layer*reflectedSrgb + absorption*coatingTint,
                     clamp(layer+absorption,0.0,1.0));
}
