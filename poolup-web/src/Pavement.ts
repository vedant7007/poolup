import type {Map as StreetMap} from 'maplibre-gl'

// A power-of-two seamless aggregate texture, generated once per map.
export function pave(map:StreetMap){
 const size=512, data=new Uint8Array(size*size*4)
 let seed=26871
 const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
 const layers=[8,32,128].map(n=>{
 const samples=Float32Array.from({length:n*n},()=>rand()-.5)
 return (x:number,y:number)=>{
 const a=x*n/size,b=y*n/size,i=Math.floor(a),j=Math.floor(b)
 const row=(k:number)=>samples[k%n*n+i]*(1-a+i)+samples[k%n*n+(i+1)%n]*(a-i)
 return row(j)*(1-b+j)+row(j+1)*(b-j)
 }
 })
 for(let y=0;y<size;y++)for(let x=0;x<size;x++){
 const v=80+layers[0](x,y)*13+layers[1](x,y)*13+layers[2](x,y)*18+(rand()-.5)*42+(rand()>.99?35:0)
 const k=(y*size+x)*4
 data[k]=v;data[k+1]=v+3;data[k+2]=v+6;data[k+3]=255
 }
 map.addImage('pool-asphalt',{width:size,height:size,data},{pixelRatio:2})
 for(const layer of map.getStyle().layers){
 if(!layer.id.endsWith('-asphaltsurface'))continue
 const id=layer.id,road=id.split('-')[0]
 const width=road==='road_motorway'?14:road==='road_trunk_primary'?13:road==='road_secondary_tertiary'?10:road==='road_minor'?7:5
 const lanes=width>=13?4:width>=7?2:1
 const scale=(m:number):any=>['interpolate',['exponential',2],['zoom'],16,.88*m,22,56.2*m]
 const stripe=(suffix:string,w:number,offset:number,c:string,opacity:number,blur:number)=>{
 const spec:any={...layer,id:id+suffix,minzoom:17,paint:{'line-width':scale(w),'line-offset':scale(offset),'line-color':c,'line-opacity':opacity,'line-blur':blur}}
 const before=map.getStyle().layers.find(l=>l.id===road+'-asphaltedge-1')
 map.addLayer(spec,before?.id)
 }
 map.setPaintProperty(id,'line-pattern','pool-asphalt')
 for(const side of [-1,1]){
 stripe('gutter'+side,.44,side*(width/2-.22),'#1c2428',.39,1)
 stripe('lip'+side,.13,side*(width/2+.1),'#ede7d8',.8,0)
 }
 for(let lane=0;lane<lanes;lane++){
 const center=(lane+.5)*width/lanes-width/2
 for(const side of [-1,1])stripe('wear'+lane+side,.52,center+side*.76,'#1b2024',.19,3)
 }
 }
}
