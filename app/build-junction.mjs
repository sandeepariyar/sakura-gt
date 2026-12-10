import fs from 'node:fs';
import path from 'node:path';
const base=path.resolve(process.argv[2]||'.')
const out=(kind,rows)=>fs.writeFileSync(path.join(base,'junction-'+kind+'.xml'),'<?xml version="1.0" encoding="UTF-8"?>\n<InstanceTable>\n'+rows.join('\n')+'\n</InstanceTable>\n')
const fmt=v=>Math.round(v*1e6)/1e6;
function box(x,y,z,w,h,d,c){
 return '<Instance position="'+[x,y,z].map(fmt).join(' ')+'" scale="'+[w/100,h/100,d/100].map(fmt).join(' ')+'" color="'+c+'"/>';
}
const main=[], west=[]
for(const [x,z,width,depth,rows] of [[1.4,-16,14,116,main],[1.4,90,14,68,main],[-2,49,102,14,main],[0,0,14,43.2,west]]){
 const add=(...a)=>rows.push(box(...a))
 for(let i=1;i<width;i+=1.2) add(x-width/2+i,.002,z,.017,.002,depth,'#364c61')
 for(let j=1;j<depth;j+=1.35) add(x,.003,z-depth/2+j,width,.002,.017,'#364c61')
 if(width<16){
   for(const dx of [-5.7,8.5]){
     add(x-1.4+dx,.009,z,.038,.007,depth,'#718191')
     add(x-1.4+dx*1.14,.085,z,1.30,.16,depth,'#485d72')
   }
   for(let j=2;j<depth-1;j+=4){
      add(x+1.0,.008,z-depth/2+j,.040,.008,1.85,'#d0b386')
      add(x-3.1,.008,z-depth/2+j,.039,.008,1.7,'#8e9ba7')
      add(x+4.4,.008,z-depth/2+j,.039,.008,1.7,'#8e9ba7')
   }
 }else{
   for(let j=2;j<width-1;j+=4){
     const xmark=x-width/2+j;
     if(Math.abs(xmark-1.4)<8)continue;
     add(xmark,.008,z+1.7,1.8,.008,.04,'#d0b386')
     add(xmark,.008,z-2.7,1.7,.008,.038,'#8e9ba7')
     add(xmark,.008,z+4.7,1.7,.008,.038,'#8e9ba7')
   }
 }
}
for(let i=-5;i<=5;i++){
 main.push(box(i+.8,.012,41.65,.53,.01,1.05,'#acbac8'))
 main.push(box(i+.8,.012,56.35,.53,.01,1.05,'#acbac8'))
 main.push(box(-6.15,.012,48.95+i,1.02,.010,.52,'#acbac8'))
}
for(const [x,z] of [[-7.6,38.1],[8.9,39.6],[-8.3,56.5],[9.1,57.8]]){
 main.push(box(x,1.62,z,.14,3.20,.14,'#547087'))
 main.push(box(x,3.28,z,.44,.76,.35,'#253c52'))
 main.push(box(x,3.30,z-.184,.23,.22,.038,'#4ad8aa'))
}
for(const [x,z] of [[-12.6,23],[9,27],[-11.8,6],[9,9],[-11.2,-11],[8.4,-8],[-17,41],[-20,57],[-33,42],[-41,56]]){
 main.push(box(x,1.75,z,.12,3.45,.12,'#405e76'))
 main.push(box(x,3.51,z,.61,.16,.42,'#e1c298'))
}
out('road',main);out('west-road',west)
for(const name of ['shell','edges','lights']){
 const rows=[]
 const src=fs.readFileSync(path.join(base,'city-'+name+'.xml'),'utf8').split(/\r?\n/).flatMap(s=>{
 const m=/<Instance position="([^"]*)" scale="([^"]*)" color="([^"]*)"\/>/.exec(s);
 return m? [{p:m[1].split(' ').map(Number),s:m[2].split(' ').map(Number),c:m[3]}]:[]
 })
 const westSide=src.map(({p:[x,y,z],s:[w,h,d],c})=>box(x+(x>0?1.12:-.9),y,z,w*100,h*100,d*100,c))
 for(const off of [-52,-8.8,14,80,123]){
   for(const {p:[x,y,z],s:[w,h,d],c} of src){
     if(off===14&&z<5)continue;
     const xx=x+(x>0?1.15:-1.3);
     const zz=z+off;
     if(zz+d*50>39&&zz-d*50<58)continue;
     rows.push(box(xx,y,zz,w*100,h*100,d*100,c))
   }
 }
 for(const off of [-40.5,-18.5,26]){
   for(const {p:[x,y,z],s:[w,h,d],c} of src){
     let xx=off-z,zz=49+x+(x>0?1.1:-1.7)
     if(xx>-8.5&&xx<9.5)continue;
     if(off===-18.5&&xx<-34)continue;
     if(off===-40.5&&xx<-52)continue;
     rows.push(box(xx,y,zz,d*100,h*100,w*100,c))
   }
 }
 out(name,rows);out('west-'+name,westSide)
}
console.log('Native instance tables generated for Neon City junction')
