import {neighborhood} from './Neighborhood'
import * as T from 'three'
import {RoundedBoxGeometry} from 'three/examples/jsm/geometries/RoundedBoxGeometry.js'
import {MercatorCoordinate, type Map} from 'maplibre-gl'

function suv(color:string){
 const body=new T.Group(), tires:T.Mesh[]=[]
 function part(x:number,y:number,z:number,w:number,l:number,h:number,c:string,r=.04){
 const mesh=new T.Mesh(new RoundedBoxGeometry(w,l,h,2,r),new T.MeshStandardMaterial({color:c,roughness:.42,metalness:.18}))
 mesh.position.set(x,y,z);body.add(mesh);return mesh
 }
 const glass='#183344',trim='#222d35'
 part(0,0,.49,1.99,4.6,.36,trim,.14)
 part(0,0,.91,2.02,4.65,.82,color,.22)
 part(0,-.25,1.27,1.84,3.45,.85,glass,.26)
 part(0,-.39,1.74,1.79,2.78,.14,color,.07)
 part(0,-.35,1.815,1.3,1.72,.03,glass)
 part(0,1.64,1.19,1.91,1.18,.21,color,.1)
 part(0,2.32,.82,1.23,.045,.5,trim)
 part(0,-2.34,.82,.52,.025,.17,'#ffdf76')
 for(const s of [-1,1]){
 part(s*.76,-.35,1.84,.055,2.49,.055,trim)
 part(s*.92,-.21,1.45,.06,.12,.51,trim)
 part(s*1.08,.8,1.27,.26,.18,.14,color)
 part(s*.76,2.31,1,.42,.07,.15,'#fffbdc')
 part(s*.68,-2.3,1.02,.56,.09,.19,'#de2020')
 for(const y of [-1.46,1.46]){
 const tire=new T.Mesh(new T.CylinderGeometry(.41,.41,.26,24),new T.MeshStandardMaterial({color:'#14191c'}))
 tire.rotation.z=Math.PI/2;tire.position.set(s*.93,y,.42);body.add(tire);tires.push(tire)
 for(let j=0;j<4;j++){
 const spoke=part(s*1.07,y,.42,.035,.53,.06,'#c2cdd1')
 spoke.rotation.x=j*Math.PI/4;tire.attach(spoke)
 }
 }
 }
 const shadow=new T.Mesh(new T.CircleGeometry(1,32),new T.MeshBasicMaterial({color:0x132431,transparent:true,opacity:.28}))
 shadow.scale.set(1.34,2.7,1);shadow.position.z=.035;body.add(shadow)
 for(let j=1;j<=5;j++){
 const soft=shadow.clone();soft.material=shadow.material.clone();soft.material.opacity=.052
 soft.scale.set(1.28+j*.11,2.6+j*.095,1);soft.position.set(.19*j,-.14*j,.04);body.add(soft)
 }
 part(0,-1.99,1.37,1.52,.095,.08,'#192934')
 part(0,-2.326,1.03,.97,.056,.05,'#982b30')
 part(0,-2.336,.84,.53,.05,.2,'#f6f6ed')
 for(const x of [-1,1])for(const y of [-.92,.23])part(x,y,1.1,.05,.24,.06,'#52626c')
 return {body,tires}
}
export function addFleet(map:Map,count:number,settings:any,samples:any[],routes:any[]){
 const scene=new T.Scene(),camera=new T.Camera(),sun=new T.DirectionalLight(0xfff5dc,2.4)
 sun.position.set(-4,3,9);scene.add(sun,new T.AmbientLight(0xffffff,1.65))
 const cars=Array.from({length:count},(_,i)=>suv(['#ffffff','#7660cc','#ec7727'][i]))
 cars.forEach(c=>scene.add(c.body))
 let renderer:T.WebGLRenderer
 const origin=MercatorCoordinate.fromLngLat(map.getCenter()),unit=origin.meterInMercatorCoordinateUnits()
 let detailFailed=false;const environment=neighborhood(map,origin,unit,scene)
 const rider=new T.Group()
 function riderPart(geo:T.BufferGeometry,c:string,z:number){
 const o=new T.Mesh(geo,new T.MeshLambertMaterial({color:c}));o.position.z=z;rider.add(o)
 }
 riderPart(new T.CylinderGeometry(.16,.18,.84).rotateX(Math.PI/2),'#263d54',.42)
 riderPart(new T.CylinderGeometry(.23,.18,.72).rotateX(Math.PI/2),'#00a165',1.17)
 riderPart(new T.SphereGeometry(.21,12,9),'#995f40',1.72)
 riderPart(new T.RingGeometry(.85,1,32),'#00c277',.08)
 scene.add(rider)
 const traffic=Array.from({length:10},(_,i)=>{
 const g=new T.Group()
 function part(x:number,y:number,z:number,w:number,l:number,h:number,c:string,wheel=false){
 const o=new T.Mesh(wheel?new T.CylinderGeometry(h/2,h/2,w,12).rotateZ(Math.PI/2):new RoundedBoxGeometry(w,l,h,1,.09),new T.MeshLambertMaterial({color:c}))
 o.position.set(x,y,z);g.add(o)
 }
 const dark='#202f39'
 if(i%3===0){
 for(const y of [-.68,.68])part(0,y,.32,.18,.65,.65,dark,true)
 part(0,0,.64,.48,1.43,.43,'#9b3331');part(0,.03,1.14,.49,.46,.76,'#275177');part(0,.09,1.69,.45,.47,.44,dark)
 }else if(i%3===1){
 part(0,0,.64,1.42,2.53,.79,'#30935c');part(0,-.08,1.35,1.39,2.15,.86,dark);part(0,-.08,1.84,1.51,2.37,.25,'#f8b334')
 for(const x of [-.67,.67])part(x,-.71,.29,.22,.56,.56,dark,true)
 part(0,1,.29,.22,.56,.56,dark,true)
 }else{
 part(0,0,.74,1.82,4.1,.9,i===2?'#367299':'#c3c9cb');part(0,-.26,1.31,1.62,2.62,.65,dark)
 for(const x of [-.85,.85])for(const y of [-1.29,1.29])part(x,y,.35,.21,.69,.69,dark,true)
 }
 scene.add(g);return g
 })
 const transform=new T.Matrix4().makeTranslation(origin.x,origin.y,0).scale(new T.Vector3(unit,-unit,unit))
 map.addLayer({id:'pool-fleet',type:'custom',renderingMode:'3d',
 onAdd(m,gl){renderer=new T.WebGLRenderer({canvas:m.getCanvas(),context:gl});renderer.autoClear=false},
 render(gl,args){
 if(settings.current.sat||map.getPitch()<15||map.getZoom()<15)return
 const {level,dusk,index,t}=settings.current
 const fraction=settings.current.pickup;const pickup=samples[index](Number.isFinite(fraction)?fraction:0),pt=MercatorCoordinate.fromLngLat(pickup.point)
 const walking=Math.max(0,Math.min(1,(settings.current.wait-performance.now())/2600))
 const side=t<fraction?4.5:1+3.5*walking
 rider.visible=Number.isFinite(fraction)&&(t<fraction||walking>0)
 rider.position.set((pt.x-origin.x)/unit-side*Math.cos(pickup.angle*Math.PI/180),(origin.y-pt.y)/unit+side*Math.sin(pickup.angle*Math.PI/180),0)
 sun.intensity=dusk?1.25:2.35
 sun.color.set(dusk?'#ffad72':'#fff5dc')
 if(!detailFailed)try{environment(level,dusk)}catch(e){detailFailed=true;console.warn('Using standard city layer',e)}
 traffic.forEach((g,i)=>{
 const offset=(i+1)*(29+i*2)+8*Math.sin(i*7+t*51)
 const u=t+offset/routes[index].distance
 g.visible=u<1&&i<(level==='High'?10:level==='Medium'?5:2)
 if(!g.visible)return
 const pos=samples[index](u),q=MercatorCoordinate.fromLngLat(pos.point)
 g.position.set((q.x-origin.x)/unit,(origin.y-q.y)/unit,.03)
 g.rotation.z=-pos.angle*Math.PI/180
 })
 camera.projectionMatrix.fromArray(args.defaultProjectionData.mainMatrix).multiply(transform)
 camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert()
 renderer.resetState();renderer.render(scene,camera)
 },
 onRemove(){scene.traverse(o=>{if(o instanceof T.InstancedMesh)o.dispose();if(o instanceof T.Mesh){o.geometry.dispose();o.material.dispose()}});renderer.dispose()}
 })
 return (i:number,p:[number,number],angle:number,distance:number)=>{
 const q=MercatorCoordinate.fromLngLat(p),car=cars[i]
 car.body.position.set((q.x-origin.x)/unit,(origin.y-q.y)/unit,.15)
 car.body.visible=i===settings.current.index||map.getZoom()<17
 const diff=-angle*Math.PI/180-car.body.rotation.z
 car.body.rotation.z+=Math.atan2(Math.sin(diff),Math.cos(diff))*.22
 car.body.scale.setScalar(Math.max(1,Math.min(6,2**(19.2-map.getZoom()))))
 car.tires.forEach(t=>t.rotation.y=distance/.41)
 if(i===0&&map.getPitch()>=15)map.triggerRepaint()
 }
}
