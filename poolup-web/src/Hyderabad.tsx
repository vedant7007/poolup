import {pave} from './Pavement'
import {addFleet} from './Fleet'
import React,{useEffect,useRef,useState}from'react'
import * as maplibre from'maplibre-gl'
import{Link}from'react-router-dom'
maplibre.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs')
type Point=[number,number]
const places:Record<string,Point>={'Charminar':[78.4747,17.3616],'Hussain Sagar':[78.4744,17.4239],'Golconda Fort':[78.401,17.3833],'Kompally':[78.485,17.541],'CMR Technical Campus':[78.484,17.604],'HITEC City':[78.377,17.448],'Gachibowli':[78.349,17.441],'Kondapur':[78.358,17.462],'Madhapur':[78.391,17.448],'Ameerpet':[78.448,17.437],'Secunderabad':[78.501,17.439],'Kukatpally':[78.413,17.494],'Miyapur':[78.358,17.496],'Medchal':[78.481,17.629],'Financial District':[78.342,17.421]}
const colors=['#16a34a','#6366f1','#f97316'],drivers=['Sai Teja','Priya Sharma','Arjun Reddy']
function pathSampler(c:Point[]){
 const lengths=[0]
 for(let i=1;i<c.length;i++)lengths.push(lengths[i-1]+Math.hypot((c[i][0]-c[i-1][0])*.955,c[i][1]-c[i-1][1]))
 return (t:number)=>{
 const d=t*lengths.at(-1)!
 let i=1
 while(i<c.length-1&&lengths[i]<d)i++
 const a=c[i-1],b=c[i],f=(d-lengths[i-1])/(lengths[i]-lengths[i-1]||1)
 return {point:[a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f] as Point,angle:Math.atan2((b[0]-a[0])*.955,b[1]-a[1])*180/Math.PI,i}
 }
}
export function HyderabadSearch(){
 const [level,L]=useState(innerWidth<550?'Low':navigator.hardwareConcurrency<=4?'Medium':'High'),[dusk,H]=useState(false),[stop,Stop]=useState(''),[loading,Loading]=useState(false)
 const [sat,Sat]=useState(false),[blocks,Blocks]=useState(false)
 const settings=useRef({sat:false,blocks:false,level,dusk,index:0,t:0,wait:0,pickup:0}),pauseUntil=useRef(0),joined=useRef(false)
 settings.current.level=level;settings.current.dusk=dusk
 const host=useRef<HTMLDivElement>(null),map=useRef<maplibre.Map>(null),pick=useRef(-1),follow=useRef(false),progress=useRef(0),play=useRef(true),active=useRef(0)
 const [points,P]=useState<Point[]>([places.Kompally,places['CMR Technical Campus']]),[names,N]=useState(['Kompally','CMR Technical Campus']),[routes,R]=useState<any[]>([]),[ready,Ready]=useState(false),[msg,E]=useState('Loading Hyderabad streets…'),[index,I]=useState(0),[three,D]=useState(false),[tracking,F]=useState(false),[running,U]=useState(true),[pct,V]=useState(0),[error,Err]=useState('')
 function trackingMode(v:boolean){follow.current=v;F(v)}
 function change(i:number,p:Point,name:string){pick.current=-1;P(old=>old.map((x,j)=>i===j?p:x));N(old=>old.map((x,j)=>i===j?name:x));R([]);trackingMode(false);E('Calculating road routes…')}
 function fit(list=routes){
 const bounds=new maplibre.LngLatBounds()
 points.forEach(p=>bounds.extend(p))
 list.forEach(r=>r.geometry.coordinates.forEach((p:Point)=>bounds.extend(p)))
 map.current?.fitBounds(bounds,{padding:65,maxZoom:16,duration:900,pitch:0,bearing:0})
 }
 function choose(i:number){active.current=i;settings.current.index=i;I(i);trackingMode(false)}
 useEffect(()=>{
 let m:maplibre.Map
 try{m=new maplibre.Map({container:host.current!,style:'/streets.json',center:[78.44,17.47],zoom:10,pixelRatio:Math.min(2,Math.max(1.5,devicePixelRatio)),canvasContextAttributes:{antialias:true},maxPitch:75,attributionControl:{compact:true}})}catch{Err('This browser needs WebGL for the interactive map.');return}
 map.current=m
 m.addControl(new maplibre.NavigationControl({visualizePitch:true}))
 m.addControl(new maplibre.ScaleControl())
 
 m.on('load',()=>{
 pave(m)
 m.addSource('aerial',{type:'raster',tiles:['https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'],tileSize:256,maxzoom:18,attribution:'Powered by Esri · Esri, Maxar, Earthstar Geographics, Airbus, and the GIS User Community'})
 m.addSource('ground',{type:'raster-dem',tiles:['https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png'],tileSize:256,encoding:'terrarium',maxzoom:14,attribution:'Terrain Tiles © Mapzen contributors'})
 m.addLayer({id:'aerial',type:'raster',source:'aerial',layout:{visibility:'none'},paint:{'raster-fade-duration':200}},'building-3d')
 Ready(true);Err('')
 })
 m.on('error',e=>{console.warn(e.error.message);Err('Some map data is unavailable. Check your connection.')})
 m.on('dragstart',()=>trackingMode(false))
 m.on('pitchend',()=>{const tilted=m.getPitch()>15;D(tilted);
 if(!tilted){settings.current.sat=false;Sat(false);H(false);if(m.getTerrain())m.setTerrain(null);if(m.getLayer('aerial'))m.setLayoutProperty('aerial','visibility','none')}
 if(m.getLayer('building-3d'))m.setLayoutProperty('building-3d','visibility',tilted&&(!settings.current.sat||settings.current.blocks)?'visible':'none')})
 m.on('click',e=>{
 if(pick.current>=0){change(pick.current,[e.lngLat.lng,e.lngLat.lat],'Pinned location');return}
 const hits=m.queryRenderedFeatures(e.point),hit=hits.find(f=>/^roadChoice[0-9]$/.test(f.layer.id))
 if(hit){choose(Number(hit.layer.id.slice(10)));return}
 const building=hits.find(f=>f.layer.id==='building-3d')
 if(building)new maplibre.Popup().setLngLat(e.lngLat).setText('Mapped building · '+building.properties.render_height+' m rendered height').addTo(m)
 })
 const observer=new ResizeObserver(()=>m.resize());observer.observe(host.current!)
 return()=>{observer.disconnect();m.remove();map.current=null}
 },[])
 useEffect(()=>{
 if(!ready)return
 const markers=points.map((p,i)=>{const el=document.createElement('strong');el.className='roadPin';el.textContent=i?'B':'A';const marker=new maplibre.Marker({element:el,draggable:true}).setLngLat(p).addTo(map.current!);marker.on('dragend',()=>change(i,marker.getLngLat().toArray(),'Pinned location'));return marker})
 const controller=new AbortController()
 async function load(){
 if(Math.hypot(points[0][0]-points[1][0],points[0][1]-points[1][1])<.0004){E('Choose points at least 50 metres apart.');return}
 E('Finding road routes…')
 const demo=names[0]==='Kompally'&&names[1]==='CMR Technical Campus'
 try{
 const url=demo?'/road.json':'https://router.project-osrm.org/route/v1/driving/'+points.map(p=>p.join(',')).join(';')+'?alternatives=true&overview=full&geometries=geojson'
 const res=await fetch(url,{signal:AbortSignal.any([controller.signal,AbortSignal.timeout(14000)])})
 const data=await res.json()
 if(controller.signal.aborted)return
 const list=data.routes?.filter((r:any)=>r.distance>0&&r.geometry.coordinates.length>1).slice(0,3)
 if(!list?.length)throw Error()
 progress.current=0;joined.current=false;pauseUntil.current=0;Stop('');play.current=true;U(true);V(0);choose(0);R(list);fit(list);E('Drag A or B to refine your stops. Select a colored line to inspect it.')
 }catch{if(!controller.signal.aborted)E('No road route available. Move your pins or retry.')}
 }
 load()
 return()=>{controller.abort();markers.forEach(m=>m.remove())}
 },[points,ready])
 const opened=useRef(false)
 useEffect(()=>{if(!opened.current&&routes.length&&location.search.includes('satellite')){opened.current=true;imagery(true)}},[routes])
 useEffect(()=>{
 if(!routes.length)return
 const m=map.current!,samples=routes.map(r=>pathSampler(r.geometry.coordinates))
 const cars=routes.map((r,i)=>{
 const key='roadChoice'+i
 m.addSource(key,{type:'geojson',lineMetrics:true,data:{type:'Feature',properties:{},geometry:r.geometry}})
 m.addLayer({id:key+'halo',type:'line',source:key,layout:{'line-cap':'round','line-join':'round'},paint:{'line-width':['interpolate',['linear'],['zoom'],12,9,20,15],'line-blur':5,'line-color':'#81ffc5','line-opacity':.55}})
 m.addLayer({id:key,type:'line',source:key,layout:{'line-cap':'round','line-join':'round'},paint:{'line-width':6,'line-color':colors[i]}})
 const el=document.createElement('button');el.className='geoCar';el.style.backgroundColor=colors[i];el.setAttribute('aria-label',drivers[i]);el.onclick=e=>{e.stopPropagation();choose(i)}
 return new maplibre.Marker({element:el,rotationAlignment:'map'}).setLngLat(r.geometry.coordinates[0]).addTo(m)
 })
 const pickupFor=(i:number)=>names[0]==='Kompally'&&names[1]==='CMR Technical Campus'?144/routes[i].distance:Infinity
 const label=document.createElement('div');label.className='stopTag'
 const stopMarker=new maplibre.Marker({element:label,anchor:'bottom',offset:[0,-18]}).setLngLat(samples[0](0).point).addTo(m)
 const updateCar=addFleet(m,cars.length,settings,samples,routes)
 let last=performance.now(),frame=0,update=0
 function tick(now:number){
 const pickup=pickupFor(active.current);settings.current.pickup=pickup;const old=progress.current
 if(play.current&&!document.hidden&&now>=pauseUntil.current){
 const speed=m.getPitch()>15?Math.max(.16,Math.min(1,Math.abs(old-pickup)*620+.16,(1-old)*550+.16)):1
 progress.current=Math.min(1,old+Math.min(now-last,100)*speed/(m.getPitch()>15?routes[active.current].distance*86:230000))
 if(old<pickup&&progress.current>=pickup&&!joined.current){
 progress.current=pickup;joined.current=true;pauseUntil.current=now+3000
 }
 }
 settings.current.t=progress.current;settings.current.wait=pauseUntil.current
 last=now
 cars.forEach((car,i)=>{
 const pos=samples[i](progress.current)
 car.getElement().style.visibility=!settings.current.sat&&m.getPitch()>=15&&m.getZoom()>=15?'hidden':'visible'
 updateCar(i,pos.point,pos.angle,progress.current*routes[i].distance)
 car.setLngLat(pos.point).setRotation(pos.angle)
 if(i===active.current&&now-update>125){
 update=now;V(Math.floor(progress.current*100))
 const t=progress.current
 label.style.display=(Number.isFinite(pickup)&&t<pickup)||t>.9?'block':'none'
 label.textContent=t<.9?'Ravi · Pickup':names[1]
 stopMarker.setLngLat(samples[i](t<.9&&Number.isFinite(pickup)?pickup:1).point)
 Stop(t===1?'Arrived at '+names[1]:t>.975?'Arriving at '+names[1]:now<pauseUntil.current?'Ravi is boarding…':t>=pickup&&t<pickup+.01?'Ravi joined the pool ✓':!Number.isFinite(pickup)?'Route preview':t>=pickup?Math.round((1-pickup)*100)+'% shared · '+(t*routes[i].distance<225?'Local road':t*routes[i].distance<1031?'Doolapally Road':t*routes[i].distance<(i===0?7188:12570)?'NH44':'Campus approach'):'Ravi pickup · '+Math.ceil((pickup-t)*routes[i].distance)+' m')
 m.setPaintProperty('roadChoice'+i,'line-gradient',['step',['line-progress'],'#829f94',Math.max(.0001,t),t>=pickup?'#08c879':'#079658'])
 if(follow.current&&play.current){
 const ahead=samples[i](Math.min(1,progress.current+.003)).angle
 const delta=((ahead-m.getBearing()+540)%360)-180
 const screen=m.project(pos.point)
 const obstruction=m.getPitch()>15&&m.queryRenderedFeatures([screen.x,screen.y+20],{layers:['building-3d']}).length>0
 const focus=samples[i](Math.min(1,progress.current+(Math.abs(delta)>35?1:10)/routes[i].distance))
 m.easeTo({center:m.getPitch()>15?focus.point:pos.point,pitch:obstruction?47:m.getPitch()>15?Math.min(70,m.getPitch()+.75):0,bearing:m.getPitch()>15?m.getBearing()+delta*.23:0,duration:145,easing:t=>t})
 }
 }
 })
 if(progress.current===1&&play.current){play.current=false;U(false);V(100)}
 frame=requestAnimationFrame(tick)
 }
 frame=requestAnimationFrame(tick)
 return()=>{cancelAnimationFrame(frame);stopMarker.remove();if(map.current&&m.getLayer("pool-fleet"))m.removeLayer("pool-fleet");cars.forEach((car,i)=>{car.remove();const key='roadChoice'+i;if(map.current&&m.getLayer(key)){m.removeLayer(key+'halo');m.removeLayer(key);m.removeSource(key)}})}
 },[routes])
 useEffect(()=>{const m=map.current;routes.forEach((_,i)=>{const k='roadChoice'+i;m.setPaintProperty(k,'line-gradient',null);m.setPaintProperty(k+'halo','line-opacity',i===index?.38:0);m.setPaintProperty(k,'line-width',i===index?['interpolate',['exponential',1.6],['zoom'],12,6,18,6,21,14]:4);m.setPaintProperty(k,'line-opacity',i===index?.89:three?0:.35)});if(routes.length)m.moveLayer('roadChoice'+index,'pool-fleet')},[index,routes,three])
 function imagery(on:boolean){
 const m=map.current
 if(!ready||!m)return
 m.stop();trackingMode(false);H(false);Err('')
 settings.current.sat=on;Sat(on)
 m.moveLayer('aerial','building-3d')
 m.setPaintProperty('aerial','raster-opacity',1)
 m.setLayoutProperty('aerial','visibility',on?'visible':'none')
 m.setLayoutProperty('building-3d','visibility',on&&!settings.current.blocks?'none':'visible')
 
 m.setTerrain(on?{source:'ground',exaggeration:1}:null)
 if(on){
 const r=routes[index],center=r?pathSampler(r.geometry.coordinates)(progress.current).point:points[0]
 m.easeTo({center,pitch:60,bearing:-22,zoom:16.7,duration:1100})
 }else camera(true,true)
 }
 function camera(tilt:boolean,track:boolean){
 const m=map.current,r=routes[index]
 if(!m||!ready)return
 m.stop();trackingMode(false)
 if(!tilt||!settings.current.sat){
 settings.current.sat=false;Sat(false);H(false)
 if(m.getTerrain())m.setTerrain(null)
 m.moveLayer('aerial','road_minor-asphaltpave')
 m.setPaintProperty('aerial','raster-opacity',.83)
 m.setLayoutProperty('aerial','visibility',tilt?'visible':'none')
 }
 D(tilt);Loading(tilt);m.once("moveend",()=>Loading(false));if(track)m.once('moveend',()=>trackingMode(!tilt||m.getPitch()>15))
 m.setLayoutProperty('building-3d','visibility',tilt&&(!settings.current.sat||settings.current.blocks)?'visible':'none')
 if(!tilt&&!track){m.jumpTo({pitch:0,bearing:0});fit();return}
 const pos=r?pathSampler(r.geometry.coordinates)(progress.current).point:points[0]
 m.easeTo({center:pos,zoom:settings.current.sat?17.8:19.95,pitch:tilt?67:0,bearing:tilt&&r?pathSampler(r.geometry.coordinates)(progress.current).angle-14:0,duration:950})
 }
 return <section className="geo"><div className="search-strip">{names.map((n,i)=><label key={i}>{i?'B · Destination':'A · Starting point'}<select value={n} onChange={e=>change(i,places[e.target.value],e.target.value)}>{!places[n]&&<option disabled>{n}</option>}{Object.keys(places).map(p=><option key={p}>{p}</option>)}</select><button onClick={()=>{pick.current=i;E('Click the map to set '+(i?'destination':'pickup'))}}>Pin on map</button></label>)}<button className="button" onClick={()=>{R([]);P([...points])}}>Find routes</button></div>
 <p role="status">{error||msg}</p><div className="discovery"><div className={'mapStage '+(three?'driveStage ':'')+(dusk?'sunset':'')}><div ref={host} className="hyderabad-map"/>{three&&<div className="driveHUD"><b>{names[0]} → {names[1]}</b><span>{loading?'Building your 3D route…':stop}</span>{routes[index]&&<small>{((1-pct/100)*routes[index].distance/1000).toFixed(1)} km left · {Math.ceil((1-pct/100)*routes[index].duration/60)} min</small>}</div>}<div className="mapTools"><button disabled={!ready} aria-pressed={sat} onClick={()=>imagery(!sat)}>Satellite 3D</button><button aria-pressed={!three} onClick={()=>camera(false,false)}>2D</button><button aria-pressed={three&&!sat} onClick={()=>sat?imagery(false):camera(true,true)}>3D drive</button><button disabled={!routes.length} aria-pressed={tracking} onClick={()=>tracking?trackingMode(false):camera(three,true)}>Follow</button><button onClick={()=>{camera(false,false);map.current?.easeTo({center:[78.44,17.46],zoom:10,pitch:0,bearing:0})}}>Hyderabad</button></div></div>
 <aside className="card"><div className="eyebrow">HYDERABAD · DEMO TRAFFIC</div>{sat&&<><h3>Hyderabad from above</h3><p>Satellite imagery on elevation data · Powered by Esri</p><button aria-pressed={blocks} onClick={()=>{settings.current.blocks=!blocks;Blocks(!blocks);map.current?.setLayoutProperty('building-3d','visibility',!blocks?'visible':'none')}}>{blocks?'Hide':'Show'} building models</button><p>Building heights may be estimated. Roof imagery is clearest with models off.</p><select aria-label="Explore Hyderabad" defaultValue="" onChange={e=>{trackingMode(false);map.current?.flyTo({center:places[e.target.value],zoom:16.6,bearing:24,pitch:59,duration:1300})}}><option value="" disabled>Explore Hyderabad</option>{Object.keys(places).map(n=><option key={n}>{n}</option>)}</select></>}<h3>Choose your route</h3>{three&&!sat&&<div className="driveSettings"><select aria-label="Scene quality" value={level} onChange={e=>L(e.target.value)}>{['Low','Medium','High'].map(v=><option key={v}>{v}</option>)}</select><button onClick={()=>H(!dusk)}>{dusk?'Day':'Evening'}</button></div>}{routes.map((r,i)=><button className="route-option" key={i} style={{borderLeft:'5px solid '+colors[i],background:index===i?'#edf6ef':'white'}} onClick={()=>{choose(i);fit([r])}}><b>{drivers[i]} · {i===index?'Selected':'Route '+(i+1)}</b><p>{(r.distance/1000).toFixed(1)} km · {Math.round(r.duration/60)} min</p></button>)}{routes.length>0&&<><input aria-label="Journey position" type="range" min="0" max="100" value={pct} onChange={e=>{progress.current=+e.target.value/100;joined.current=progress.current>=settings.current.pickup;pauseUntil.current=0;joined.current=progress.current>=settings.current.pickup;pauseUntil.current=0;V(+e.target.value);if(tracking)map.current?.setCenter(pathSampler(routes[index].geometry.coordinates)(progress.current).point)}}/><p>{pct}% · Simulated journey</p><button onClick={()=>{if(progress.current===1){progress.current=0;joined.current=false};play.current=!play.current;U(play.current)}}>{running?'Pause':pct===100?'Replay':'Resume'}</button><p>Drag to pan, scroll to zoom, or right-drag to rotate. Tap a building in 3D to inspect its rendered height.</p>{index===0&&names[0]==='Kompally'&&names[1]==='CMR Technical Campus'&&<Link className="button" to="/customer/seats">Inspect Sai’s vehicle →</Link>}</>}</aside></div></section>
}
export function Reports({requests,rides,role}:any){const accepted=requests.filter((r:any)=>r.status==='Accepted').length;return <><h2>Your commute, at a glance.</h2><p>Track your trips, plan your next ride, and see what you’re working toward.</p><div className="grid four">{[['Offered rides',rides.length],['Accepted requests',accepted],['Pending requests',requests.filter((r:any)=>r.status==='Pending').length],['Completed trips',0]].map(([k,v])=><div className="card" key={k}><p>{k}</p><h2>{v}</h2></div>)}</div><div className="grid three" style={{marginTop:25}}><div className="card"><h3>Your next trip</h3><p>{accepted?'Your seat has been accepted. Open My Trips for your pickup.':'No confirmed trips yet. Your next commute starts here.'}</p><Link className="button" to={role==='rider'?'/rider/create':'/customer/search'}>{role==='rider'?'Offer a ride':'Find a ride'} →</Link></div><div className="card"><h3>Weekly quest</h3><p>Complete 3 shared rides</p><progress value="0" max="3"/><p>0 / 3 · earn 45 PoolPoints</p><p>Start a 7-day streak · unlock Week Warrior</p></div><div className="card"><h3>Reward milestones</h3><p>Chai on Us · 80 points · 6 rides at 15 points/ride</p><p>Metro ₹50 · 150 points · 10 rides</p><p>Fuel ₹100 · 300 points · 20 rides</p><Link to="/rewards">Open reward vault →</Link></div></div><div className="card" style={{marginTop:25}}><h3>Recent activity</h3>{requests.length?requests.slice(-5).reverse().map((r:any)=><div className="candidate" key={r.id}><b>{r.seat}</b><span>{r.status}</span><Link to={role==='rider'?'/rider/requests':'/customer/trips'}>View request →</Link></div>):<p>Your accepted, declined and cancelled requests will appear here.</p>}</div></>}
