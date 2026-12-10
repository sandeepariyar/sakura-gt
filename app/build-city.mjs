import fs from 'node:fs';
import path from 'node:path';
const base=process.argv[2], ref=process.argv[3];
const source=fs.readFileSync(path.join(ref,'utils','voxelHmiBuilder.ts'),'utf8');
const specs=[...source.matchAll(/^\s+addXray(House|Skyscraper)\(xrayWorld,\s*envWorld,\s*(-?\d+),\s*(-?\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(?:(true|false),\s*)?VOXEL_PALETTE\.(WINDOW_[A-Z]+)\);/gm)];
if(specs.length!==15)throw new Error('Expected 15 source building records, got '+specs.length);
const u=.27, cells=new Set(), shell=[], lights=[], ledges=[], edges=[];
const tones={WINDOW_WARM:'#ffd19a',WINDOW_CYAN:'#65d9ff',WINDOW_CORAL:'#ff977f'};
const round=v=>Math.round(v*1e5)/1e5;
function box(out,x,y,z,w,h,d,c){
 out.push('<Instance position="'+[-x*u,y*u,-z*u].map(round).join(' ')+'" scale="'+[w*u/100,h*u/100,d*u/100].map(round).join(' ')+'" color="'+c+'"/>');
}
function volume(x,y,z,w,h,d){
 box(shell,x+w/2,y+h/2,z+d/2,w,h,d,'#ffffff');
 for(let i=x;i<x+w;i++)for(let j=y;j<y+h;j++)for(let k=z;k<z+d;k++)cells.add([i,j,k].join(','));
}
function windowOn(x,y,z,axis,c){
 const d=axis==='x'?[.10,.66,.68]:[.68,.66,.10];
 box(lights,x,y+.5,z,...d,c);
}
for(const [,kind,xx,zz,ww,dd,hh,face,t] of specs){
 const [x,z,w,d,h]=[xx,zz,ww,dd,hh].map(Number), accent=tones[t];
 volume(x,0,z,w,h,d);
 if(kind==='House'){
  for(let i=0;i<3;i++)volume(x+i,h+i,z,w-i*2,1,d);
  volume(x+1,h+2,z+1,1,3,1);
  const a=face==='true'?x+w+.018:x-.018;
  for(let k=1;k<d-1;k+=2){
    windowOn(a,2,z+k+.5,'x',accent);
    if(h>=5)windowOn(a,4,z+k+.5,'x',tones.WINDOW_WARM);
  }
  windowOn(x+w/2,2,z+d+.018,'z',accent);
  box(lights,a,.8,z+d/2,.12,1.58,.65,tones.WINDOW_WARM);
 }else{
  const mx=x+Math.floor((w-1)/2), mz=z+Math.floor((d-1)/2);
  volume(mx-1,h,mz-1,3,2,3);volume(mx,h+2,mz,1,1,1);
  for(let j=3;j<h-2;j+=3){
    for(let k=1;k<d-1;k+=2)windowOn(x+w+.018,j,z+k+.5,'x',accent);
    for(let i=1;i<w-1;i+=2)windowOn(x+i+.5,j,z+d+.018,'z',accent);
  }
  box(lights,x+w/2,h-.5,z+d+.06,w-2,.35,.08,'#69dfef');
  box(lights,mx+.5,h+3.16,mz+.5,.4,.32,.4,'#ff7782');
 }
}
const verts=new Map();
for(const k of cells){
 const xyz=k.split(',').map(Number);
 for(let a=0;a<3;a++)for(const dir of [-1,1]){
  const n=xyz.slice();n[a]+=dir;
  if(cells.has(n.join(',')))continue;
  const u=(a+1)%3,v=(a+2)%3;
  const plane=xyz.slice();if(dir===1)plane[a]++;
  for(const [axis,other] of [[u,v],[v,u]])for(let q=0;q<2;q++){
   const p=plane.slice();p[other]+=q;
   const key=axis+'|'+p.join(',');
   verts.set(key,(verts.get(key)||0)|(1<<a));
  }
 }
}
const groups=new Map();
for(const [k,mask] of verts)if((mask&(mask-1))!==0){
 const [aa,rest]=k.split('|'),a=+aa, p=rest.split(',').map(Number),i=p[a];p[a]=0;
 const key=a+'|'+p.join(',');
 if(!groups.has(key))groups.set(key,[]);
 groups.get(key).push(i);
}
for(const [k,list] of groups){
 const [aa,rest]=k.split('|'),a=+aa,p=rest.split(',').map(Number);
 const vv=[...new Set(list)].sort((a,b)=>a-b);
 function add(l,r){
  const pt=p.slice();pt[a]=(l+r+1)/2;
  const dims=[.061,.061,.061];dims[a]=r-l+1+.045;
  box(edges,...pt,...dims,'#58c7ee');
 }
 let l=vv[0],r=l;
 for(const i of vv.slice(1)){if(i===r+1)r=i;else{add(l,r);l=r=i;}}
 add(l,r);
}
for(let z=-80;z<80;z+=8){
 for(const x of [-22,-4,4])box(ledges,x,.095,z+1.6,.27,.055,3.8,'#a1aabe');
 box(ledges,-12.5,.36,z+2,.36,.19,.32,'#efaa5d');
 for(const x of [-29,12])box(ledges,x,.081,z+4,.22,.032,8,'#778fa6');
}
for(let x=-28;x<=11;x++)if(Math.abs(x%3)<2)box(ledges,x,.095,-40,.70,.043,2.4,'#bfc4d0');
for(const z of [-64,-32,0,32,64])for(const x of [-31,14]){
 box(ledges,x,2.7,z,.45,5.4,.45,'#233c59');
 box(ledges,x+(x<0?1:-1),5.45,z,2.45,.35,.44,'#355d80');
 box(lights,x+(x<0?2:-2),5.28,z,.55,.18,.51,'#ffe0ab');
}

const tiles=[], traffic=[];
for(let z=-80;z<80;z++){
 box(tiles,-8,.011,z+.5,44,.022,.037,'#32445b');
 if(z%2===0)for(const x of [-32.2,15.2]){
   box(ledges,x,.15,z+1,3.8,.29,1.98,'#73849a');
   box(tiles,x,.303,z+1,3.7,.015,.037,'#53677a');
 }
}
for(let x=-30;x<=14;x++)box(tiles,x,.012,0,.037,.021,160,'#32445b');
for(let x=-33;x<=17;x++)box(ledges,x+.5,6.1,-43, .99,1.0,1.16,(x>=-25 && x<=-19) ? '#62d8ef' : (x>=-7&&x<=-1) ? '#44d6a4' : '#c9d2dc');
for(const x of [-31,15]){
 for(let y=0;y<6;y++)box(ledges,x,y+.5,-43,1,1,1,y%2?'#34455b':'#435769');
 box(lights,x,4.85,-42.25,.68,.58,.41,'#ffc460');
}
for(let i=0;i<5;i++){
 const x=[-11,4,8,-20,8][i],z=[-18,-43,-58,-64,-29][i],accent=['#e54659','#3677bd','#4ecc9a','#e49d48','#e6eaf0'][i],truck=i===4;
 const depth=truck?12:9;
 for(let row=0;row<depth;row++)for(let col=-2;col<=2;col++){
   box(traffic,x+col,.52,z+row-depth/2,.98,1.04,.98,row===0?(col%2?'#c73e46':'#e95758'):accent);
   if(row>0 && row<depth-1)box(traffic,x+col,1.31,z+row-depth/2,.97,.56,.97,row%3?accent:'#aaafbc');
   if(row>1 && row<depth-2 && Math.abs(col)<=1)
     box(traffic,x+col,truck?2.54:2.06,z+row-depth/2,.975,truck?1.9:.89,.975,truck?(row%2?'#dce4ef':'#e6edf5'):(row===2||row===depth-3?'#3e5b72':'#dce4ef'));
 }
 for(const sx of [-2.4,2.4])for(const sz of [-depth*.31,depth*.29])box(traffic,x+sx,.42,z+sz,1.05,.84,1.25,'#131e2c');
}

for(const [n,list] of Object.entries({shell,lights,ledges,edges,tiles,traffic})){
 if(!list.length)throw new Error('Empty '+n);
 fs.writeFileSync(path.join(base,'city-'+n+'.xml'),'<?xml version="1.0" encoding="UTF-8"?>\n<InstanceTable>\n'+list.join('\n')+'\n</InstanceTable>\n');
}
console.log(JSON.stringify({referenceBuildings:specs.length,cells:cells.size,shell:shell.length,edges:edges.length,lights:lights.length,street:ledges.length}));
