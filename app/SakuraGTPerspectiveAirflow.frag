#version 440
// Copyright (c) 2026 Sandeep Pariyar. Qt adaptation of ShaderLab airflow.
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float driverPhase;
    float passengerPhase;
    float driverTemp;
    float passengerTemp;
    vec3 driverRoutes;
    vec3 passengerRoutes;
    vec2 footDriver;
    vec2 feetEndDriver;
    vec2 footPassenger;
    vec2 feetEndPassenger;
    vec2 glassDriver;
    vec2 glassEndDriver;
    vec2 glassPassenger;
    vec2 glassEndPassenger;
    float regionTop;
    float regionWidth;
    float regionHeight;
    vec2 ventLeft;
    vec2 ventMidLeft;
    vec2 ventMidRight;
    vec2 ventRight;
    vec2 wheelL;
    vec2 wheelR;
    vec2 wheelTop;
    vec2 wheelBottom;
    vec2 wheelHub;
    vec2 seatLeftA;
    vec2 seatLeftB;
    vec2 seatLeftC;
    vec2 seatRightA;
    vec2 seatRightB;
    vec2 seatRightC;
    float steer;
};
float band(float x,float w) {return 1.-smoothstep(w*.27,w,abs(x));}
float roundHead(float x) {return smoothstep(.02,.42,x)*(1.-smoothstep(.74,.97,x));}
vec3 jet(vec2 p,vec2 origin,float bend,float finish,float seed,float strength,float fan,float phase) {
    if(fan<=0.) return vec3(0.);
    float u=(p.y-origin.y)/.235;
    float life=smoothstep(-.012,.045,u)*(1.-smoothstep(.64,1.,u));
    u=clamp(u,0.,1.);
    float bow=u*(2.-u);
    float center=origin.x+bend*bow+(finish+.105*steer)*u*u;
    float shear=sin(u*8.8-phase*2.15+seed)*.015*u;
    float eddy=sin(u*21.-phase*4.2+seed)*.0035*u*u;
    float width=mix(.015,.087,bow)*mix(.64,1.08,sqrt(fan));
    float lane=(p.x-center-shear-eddy)/width;
    float skirt=1.-smoothstep(.44,1.04,abs(lane));
    if (skirt<=0.0 || life<=0.0) return vec3(0.);
    float warp=.22*sin(u*8.8+lane*2.4+seed-phase*2.15);
    float lanes=lane*3.35+warp;
    float cell=floor(lanes+.5);
    float dist=abs(fract(lanes+.5)-.5);
    float ridge=1.-smoothstep(.036,.16,dist);
    float halo=1.-smoothstep(.09,.47,dist);
    float rate=mix(.81,1.21,fract(cell*.37+seed*.29));
    float run=fract(u*2.8-phase*rate+cell*.287+seed*.173);
    float pearl=roundHead(run);
    float mainWave=.55+.45*sin(u*12.7-phase*3.5+seed+lane*2.6);
    float mist=(.125+.19*mainWave)*skirt;
    float vein=ridge*(.24+.52*pearl)*mix(1.,.52,min(1.,abs(cell)*.3));
    float ember=ridge*band(run-.75,.105)*(.59+.22*sin(cell*6.));
    float slice=band(fract(u*4.+lane*lane*.24-phase*.34+seed*.19+.5)-.5,.082);
    return strength*life*skirt*vec3(mist+.12*halo+.085*slice,vein,ember);
}
float seatX(vec2 a,vec2 b,vec2 c,float y) {
    vec2 p=y<b.y?a:b;
    vec2 q=y<b.y?b:c;
    return mix(p.x,q.x,clamp((y-p.y)/max(q.y-p.y,.014),-.40,1.30));
}
float ellipse(vec2 p,vec2 center,vec2 a,vec2 b) {
    vec2 d=p-center;
    float det=a.x*b.y-a.y*b.x;
    return length(vec2(d.x*b.y-d.y*b.x,a.x*d.y-a.y*d.x)/max(.0001,abs(det)));
}
float lip(vec2 p,vec2 v,float width,float slant) {
    float x=p.x-v.x;
    float y=p.y-v.y-x*slant;
    return band(x,width)*(.105*band(y,.014)+.22*band(y,.0039));
}
vec3 route(vec2 p,vec2 a,vec2 b,float fan,float phase,float bow,float spread){
    if(fan<=0.) return vec3(0.);
    vec2 d=b-a;
    vec2 n=normalize(vec2(-d.y,d.x)+vec2(.0001));
    float t=dot(p-a,d)/max(dot(d,d),.0001);
    float life=smoothstep(-.018,.06,t)*(1.-smoothstep(.72,1.03,t));
    if(life<=0.)return vec3(0.);
    float x=dot(p-a,n)-bow*sin(t*3.14159);
    float width=mix(.018,spread,clamp(t,0.,1.))*mix(.69,1.08,sqrt(fan));
    float lane=x/width;
    float envelope=1.-smoothstep(.53,1.04,abs(lane));
    if(envelope<=0.)return vec3(0.);
    float wave=.15*sin(t*9.-phase*4.+lane*2.);
    float f=lane*3.3+wave;
    float vein=1.-smoothstep(.045,.23,abs(fract(f+.5)-.5));
    float pulse=roundHead(fract(t*3.4-phase*1.7+floor(f+.5)*.24));
    return vec3(.23,vein*(.27+.42*pulse),vein*pulse*.34)*life*envelope;
}
vec4 zoneLight(vec3 f,float contact,float strength,float temp,float mask){
    float power=smoothstep(0.,.20,strength)*mix(.53,1.,pow(strength,.76));
    float alpha=clamp((.72*f.x+.57*f.y+.39*f.z+contact)*mask*power*1.14,0.,.88);
    float pearl=clamp(.8*f.y+1.32*f.z+contact*1.35,0.,1.);
    vec3 low=mix(vec3(.14,.64,.59),vec3(.80,.30,.48),smoothstep(21.,28.,temp));
    vec3 high=mix(vec3(.77,1.,.93),vec3(1.,.78,.86),smoothstep(21.,28.,temp));
    return vec4(mix(low,high,pearl)*alpha,alpha);
}
void main() {
    vec2 p=vec2((qt_TexCoord0.x-.5)*regionWidth,regionTop+qt_TexCoord0.y*regionHeight);
    vec2 center=(wheelL+wheelR+wheelTop+wheelBottom)*.25;
    vec2 across=(wheelR-wheelL)*.53;
    vec2 down=(wheelBottom-wheelTop)*.53;
    float wheel=ellipse(p,center,across,down);
    float rim=(1.-smoothstep(.97,1.025,wheel))*smoothstep(.79,.88,wheel);
    float hub=1.-smoothstep(.83,1.01,ellipse(p,wheelHub,across*.80,down*.44));
    float l=seatX(seatLeftA,seatLeftB,seatLeftC,p.y);
    float r=seatX(seatRightA,seatRightB,seatRightC,p.y);
    float inset=.040*smoothstep(.57,.75,p.y);
    float seats=smoothstep(l+inset-.006,l+inset+.009,p.x)*(1.-smoothstep(r-inset-.009,r-inset+.006,p.x));
    float mask=(1.-max(rim,hub))*seats;
    if (mask < .004) { fragColor = vec4(0.); return; }
    float slope=(ventMidRight.y-ventMidLeft.y)/max(.03,ventMidRight.x-ventMidLeft.x);
    vec3 a=jet(p,ventMidLeft,-.11,-.022,.52,.94,driverRoutes.x,driverPhase)
          +jet(p,ventLeft,.069,.032,4.18,.74,driverRoutes.x,driverPhase)
          +route(p,footDriver,feetEndDriver,driverRoutes.y,driverPhase,-.032,.092)
          +route(p,glassDriver,glassEndDriver,driverRoutes.z,driverPhase,.033,.112);
    vec3 b=jet(p,ventMidRight,.112,-.018,1.82,1.03,passengerRoutes.x,passengerPhase)
          +jet(p,ventRight,-.109,-.036,3.04,.89,passengerRoutes.x,passengerPhase)
          +route(p,footPassenger,feetEndPassenger,passengerRoutes.y,passengerPhase,.032,.092)
          +route(p,glassPassenger,glassEndPassenger,passengerRoutes.z,passengerPhase,-.033,.112);
    float hitA=driverRoutes.x>0.?lip(p,ventMidLeft,.075,slope)+.75*lip(p,ventLeft,.043,slope):0.;
    float hitB=passengerRoutes.x>0.?lip(p,ventMidRight,.075,slope)+lip(p,ventRight,.048,slope):0.;
    vec4 A=zoneLight(a,hitA,max(driverRoutes.x,max(driverRoutes.y,driverRoutes.z)),driverTemp,mask);
    vec4 B=zoneLight(b,hitB,max(passengerRoutes.x,max(passengerRoutes.y,passengerRoutes.z)),passengerTemp,mask);
    fragColor=(A+B*(1.-A.a))*qt_Opacity;
}
