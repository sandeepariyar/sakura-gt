
float roofPanel(vec2 pt,vec2 center,vec2 size,vec2 penumbra)
{
    vec2 w=1.0-smoothstep(size-penumbra,size+penumbra,abs(pt-center));
    return w.x*w.y;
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
    // Front to rear through the real sedan roof; no mesh reparenting or duplicated geometry.
    float section = mix(.38,-1.96,sectionProgress);
    if ((sectionProgress > .001 && VAR_WORLD_POSITION.z > section) || sectionProgress > .999)
        discard;
    float scanEdge = sectionProgress > .001 ? 1.0-smoothstep(.006,.026,section-VAR_WORLD_POSITION.z) : 0.0;
    vec3 n=normalize(NORMAL), v=normalize(VIEW_VECTOR);
    float nv=clamp(dot(n,v),0.0,1.0);
    vec3 ray=reflect(-v,n);
    // Same finite ceiling rig as the window reflections.
    vec3 hit=VAR_WORLD_POSITION+ray*((3.12-VAR_WORLD_POSITION.y)/max(ray.y,.04));
    float a=roofPanel(hit.xz,vec2(-1.28,.6),vec2(.57,2.85),vec2(.14,.28));
    float b=roofPanel(hit.xz,vec2(1.48,.3),vec2(.36,2.32),vec2(.13,.25));
    float fill=roofPanel(hit.xz,vec2(-.18,-.25),vec2(2.45,3.8),vec2(.8,.8));
    float f=.031+.28*pow(1.0-nv,4.0);
    vec3 cards=(vec3(3.55,3.43,3.23)*a + vec3(2.16,2.23,2.28)*b + vec3(.24,.33,.41)*fill);
    BASE_COLOR=vec4(.008,.010,.014,1.0);
    ROUGHNESS=.235;
    METALNESS=0.0;
    SPECULAR_AMOUNT=.42;
    CLEARCOAT_AMOUNT=.82;
    CLEARCOAT_ROUGHNESS=.115;
    CLEARCOAT_NORMAL=n;
    // Reflection-only accents are additive in linear space, before Qt's tone mapping.
    EMISSIVE_COLOR=cards*f*.9*smoothstep(.08,.22,ray.y)+scanEdge*vec3(.25,1.3,1.75);
    if (sakuraBranch && !linerOnly && sectionProgress<.001) {
                vec4 crown=sakuraBranchReflection(VAR_WORLD_POSITION,ray,.09);
        vec4 nearCrown=reflectedNearCrown(VAR_WORLD_POSITION,ray);
        crown.rgb=max(crown.rgb,nearCrown.rgb*.53);
        crown.a=max(crown.a,nearCrown.a*.78);
        EMISSIVE_COLOR = EMISSIVE_COLOR*(1.0-.52*crown.a)+crown.rgb*(.28+f*.42);
    }
    if (linerOnly) {
        BASE_COLOR=vec4(.023,.026,.031,1.0);
        ROUGHNESS=.86;
        SPECULAR_AMOUNT=.17;
        CLEARCOAT_AMOUNT=0.0;
        EMISSIVE_COLOR=scanEdge*vec3(.09,.40,.55);
    }
}
