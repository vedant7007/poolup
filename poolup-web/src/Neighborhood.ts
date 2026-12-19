import * as T from 'three'
import {MercatorCoordinate,type Map as GLMap} from 'maplibre-gl'
type XY=[number,number]
export function neighborhood(map:GLMap,origin:MercatorCoordinate,unit:number,scene:T.Scene){
 const root=new T.Group(),obj=new T.Object3D(),color=new T.Color()
 scene.add(root)
 const batch=(geo:T.BufferGeometry,n:number)=>{
 const mesh=new T.InstancedMesh(geo,new T.MeshLambertMaterial(),n)
 mesh.frustumCulled=false;mesh.count=0;mesh.instanceMatrix.setUsage(T.DynamicDrawUsage);root.add(mesh)
 return mesh
 }
 const boxes=batch(new T.BoxGeometry(),32000),leaves=batch(new T.IcosahedronGeometry(.5,1),3000),round=batch(new T.CylinderGeometry(.5,.5,1,12).rotateX(Math.PI/2),2000)
 const shade=batch(new T.CircleGeometry(.5,16),1600)
 const mat=shade.material as T.MeshLambertMaterial
 mat.transparent=true;mat.opacity=.21;mat.depthWrite=false
 function put(x:number,y:number,z:number,w:number,d:number,h:number,c:string,a=0,m=boxes){
 if(m.count>=m.instanceMatrix.count)return
 obj.position.set(x,y,z);obj.rotation.z=a;obj.scale.set(w,d,h);obj.updateMatrix()
 m.setMatrixAt(m.count,obj.matrix);m.setColorAt(m.count++,color.set(c))
 }
 function xy(p:XY):XY{const q=MercatorCoordinate.fromLngLat(p);return [(q.x-origin.x)/unit,(origin.y-q.y)/unit]}
 const features=(sourceLayer:string)=>map.querySourceFeatures('openmaptiles',{sourceLayer})
 let last=0,center:XY=[Infinity,Infinity],quality='',night=false
 return (level:string,dusk:boolean)=>{
 const now=performance.now(),[cx,cy]=xy(map.getCenter().toArray())
 root.visible=map.getZoom()>16.4
 if(!root.visible||now-last<700)return
 const moved=Math.hypot(cx-center[0],cy-center[1])
 if(moved<36&&quality===level&&night===dusk&&boxes.count&&now-last<5000)return
 last=now;center=[cx,cy];quality=level;night=dusk
 const radius=level==='High'?305:level==='Medium'?205:120
 const roads:any[]=[],lots:number[][]=[],used=new Set<string>()
 for(const f of features('transportation')){
 const g:any=f.geometry,k=f.properties.class
 if(!['motorway','trunk','primary','secondary','tertiary','minor','service'].includes(k))continue
 const w=['motorway','trunk'].includes(k)?7:k==='primary'?5:k==='service'?2.5:3.6
 for(const line of g.type==='LineString'?[g.coordinates]:g.type==='MultiLineString'?g.coordinates:[]){
 let [x,y]=xy(line[0])
 for(const p of line.slice(1)){
 const [u,v]=xy(p),l=Math.hypot(u-x,v-y)
 if(l>1&&Math.hypot((x+u)/2-cx,(y+v)/2-cy)<radius+l/2)roads.push({x,y,u,v,l,w,a:Math.atan2(v-y,u-x)})
 x=u;y=v
 }
 }
 }
 for(const mesh of [boxes,round,leaves,shade])mesh.count=0
 for(const f of features('building')){
 const g:any=f.geometry
 for(const polygon of g.type==='Polygon'?[g.coordinates]:g.type==='MultiPolygon'?g.coordinates:[]){
 const ring:XY[]=polygon[0].map(xy),xs=ring.map(p=>p[0]),ys=ring.map(p=>p[1]),left=Math.min(...xs),right=Math.max(...xs),top=Math.max(...ys),bottom=Math.min(...ys)
 const x=(left+right)/2,y=(top+bottom)/2,dist=Math.hypot(x-cx,y-cy)
 if(dist>radius||right-left<2||top-bottom<2)continue
 lots.push([left,bottom,right,top])
 const seed=Math.abs(Math.round(x*13+y*17)),id='b'+x+','+y
 if(used.has(id)||f.properties.render_min_height>0)continue
 used.add(id)
 if(level!=='Low'&&ring.length<=7&&polygon.length===1)put(x+1.7,y-1.2,.035,(right-left)*1.3,(top-bottom)*1.28,.01,'#384450',0,shade)
 const h=Math.max(4,+f.properties.render_height||7),floors=Math.max(1,Math.round(h/3.45)),step=h/floors
 const glass=['#385566','#305372','#527889','#435767','#64848c'],kind=seed%6
 for(let j=1;j<ring.length;j++){
 const [a,b]=ring[j-1],[u,v]=ring[j],l=Math.hypot(u-a,v-b),angle=Math.atan2(v-b,u-a)
 if(l<3)continue
 put((a+u)/2,(b+v)/2,h+.19,l,.22,.4,'#dddeda',angle)
 if(dist>radius*.76||level==='Low')continue
 const cols=Math.min(18,Math.floor(l/(kind===1?2.2:3.2)))
 for(let k=0;k<cols;k++){
 const t=(k+.5)/cols,X=a+t*(u-a),Y=b+t*(v-b),w=l/cols
 for(let m=0;m<Math.min(14,floors);m++){
 const shop=m===0&&kind===2,door=m===0&&k===0
 const z=m*step+(door?1.18:step*.54),height=door?2.36:step*(kind===1||shop?.76:.48)
 put(X,Y,z,w*(kind===1||shop?.91:.56),.18,height,dusk&&(seed+k+m)%4===0?'#ffe1a0':glass[(seed+k*3+m)%5],angle)
 if(dist<120){
 put(X,Y,z,.12,.23,height,'#c5c9c6',angle)
 put(X,Y,z-height/2,w*.7,.35,.12,'#eee9de',angle)
 if(shop||kind===3&&m>0)put(X,Y,shop?2.75:m*step,w*.94,1.35,.18,shop?'#087869':'#e6e2db',angle)
 }
 }
 }
 }
 if(polygon.length===1&&ring.length<=7&&Math.min(right-left,top-bottom)>6){
 put(x,y,h+.85,3.6,3.1,1.7,'#b6afa7')
 if(seed%2)put(x,y,h+2.45,1.6,1.6,1.55,'#39444a',0,round)
 else for(let j=-1;j<=1;j++)put(x+j*1.1,y,h+1.77,1,2.6,.12,'#294563')
 }
 }
 }
 function clear(x:number,y:number){
 if(lots.some(([l,b,r,t])=>x>l-1&&x<r+1&&y>b-1&&y<t+1))return false
 return !roads.some(({x:a,y:b,u,v,l,w})=>{const t=Math.max(0,Math.min(1,((x-a)*(u-a)+(y-b)*(v-b))/(l*l)));return Math.hypot(x-a-t*(u-a),y-b-t*(v-b))<w+.45})
 }
 for(const {x,y,w,l,a} of roads){
 const dx=Math.cos(a),dy=Math.sin(a)
 for(let j=7;j<l-2;j+=level==='Low'?38:15){
 for(const side of [-1,1]){
 const X=x+dx*j-dy*side*(w+1.8),Y=y+dy*j+dx*side*(w+1.8),seed=Math.abs(Math.floor(X+Y*5)),key=Math.round(X/6)+':'+Math.round(Y/6)
 if(Math.hypot(X-cx,Y-cy)>radius||used.has(key)||!clear(X,Y))continue
 used.add(key)
 if(w<5&&seed%11===0&&level!=='Low'){
 put(X,Y,1.35,3.3,.15,2.7,'#68878a',a)
 put(X,Y,2.78,3.8,1.9,.18,'#136960',a)
 put(X+dy*side*.4,Y-dx*side*.4,.52,2.65,.52,.15,'#9e694b',a)
 for(const n of [-1,1]){
 const xx=X+dx*n+dy*side*.79,yy=Y+dy*n-dx*side*.79
 put(xx,yy,.45,.28,.23,.9,'#384259',a)
 put(xx,yy,1.14,.45,.32,.71,n===1?'#bc653a':'#3a6893',a)
 put(xx,yy,1.69,.34,.34,.41,'#985f48',0,leaves)
 }
 }else if(seed%3===0){
 const h=w>=5?10:7
 put(X,Y,h/2,.15,.15,h,'#53626a',0,round)
 put(X+dy*side,Y-dx*side,h,.11,2.2,.11,'#63757a',a)
 put(X+dy*side*2,Y-dx*side*2,h,.43,.94,.2,dusk?'#ffda83':'#d0d7d9',a)
 }else{
 if(level!=='Low')put(X+1.65,Y-1.6,.04,7,4.3,.01,'#273c35',-.68,shade)
 const s= .74+seed%11*.055
 put(X,Y,2*s,.34,.34,4*s,'#705441',0,round)
 for(let n=0;n<(level==='High'?12:4);n++){
 const t=n*2.4+seed
 put(X+Math.sin(t)*s,Y+Math.cos(t)*s,(4.3+n%3*.85)*s,(2.1+n%3*.52)*s,(2.4+n%2*.65)*s,(2.7+n%4*.35)*s,['#367444','#779743','#508038','#32664a','#719151'][(seed+n)%5],t,leaves)
 }
 }
 }
 }
 }
 for(const mesh of [boxes,round,leaves,shade]){mesh.instanceMatrix.needsUpdate=true;if(mesh.instanceColor)mesh.instanceColor.needsUpdate=true}
 }
}
