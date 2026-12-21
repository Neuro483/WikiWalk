extends Node3D
## Stage 5 only: a public garden inhabited before the pictures are hung.
## No changes to camera, the existing exhibition objects or the exit event.
const S=preload("res://art/surface914/surfaces.gd")
const ASSETS="res://art/"
var masonry:Array[Node3D]=[]
var plantings:Array[Node3D]=[]
var pools:Array[OmniLight3D]=[]
var palettes:Dictionary={}
var base_y:Dictionary={}

func mat(color:String,kind:String,density:float)->StandardMaterial3D:
 var k=color+kind+str(density)
 if not palettes.has(k):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(color)
  m.roughness=.91
  S.apply(m,kind,density,true)
  palettes[k]=m
 return palettes[k]

func box(to:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var mesh=BoxMesh.new()
 mesh.size=s
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 to.add_child(n)
 n.position=p
 return n

func group(p:Vector3,planted:bool=false)->Node3D:
 var n=Node3D.new()
 add_child(n)
 n.position=p
 base_y[n]=p.y
 if planted:plantings.append(n)
 else:masonry.append(n)
 return n

func cast(n:Node3D,path:String,p:Vector3,h:float,heading:float):
 var src=load(ASSETS+path+".gltf") as PackedScene
 if not src:return
 var a=Node3D.new()
 n.add_child(a)
 a.position=p
 a.rotation.y=heading
 var instance=src.instantiate()
 a.add_child(instance)
 var bound=AABB()
 var init=false
 for m in instance.find_children("*","MeshInstance3D",true,false):
  var local:AABB=a.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
  bound=bound.merge(local) if init else local
  init=true
 if not init:return
 instance.position-=Vector3(bound.get_center().x,bound.position.y,bound.get_center().z)
 a.scale=Vector3.ONE*h/maxf(bound.size.y,.001)

func fence_run(at:Vector3,span:float,angle:float):
 var n=group(at)
 n.rotation.y=angle
 var stone=mat("8e8b79","stone",1.17)
 var block_tone=mat("969e89","brick",1.22)
 var rail=mat("334747","metal",.82)
 var pier=mat("777668","stone",1.22)
 box(n,Vector3(0,.27,0),Vector3(span,.54,.42),block_tone)
 box(n,Vector3(0,.53,.0),Vector3(span+.09,.112,.54),stone)
 for i in [-1,1]:
  box(n,Vector3(i*span*.50,.43,0),Vector3(.51,.91,.58),pier)
  box(n,Vector3(i*span*.50,.91,0),Vector3(.64,.115,.65),stone)
 for y in [.70,1.14]:
  box(n,Vector3(0,y,0),Vector3(span,.029,.037),rail)
 var count=maxi(1,floori(span/.24))
 for j in count:
  var x:float=float(j+1)/(count+1.)*span-span*.5
  box(n,Vector3(x,.885,0),Vector3(.026,.55,.033),rail)
  var tip=box(n,Vector3(x,1.178,0),Vector3(.046,.046,.039),rail)
  tip.rotation.z=PI*.25

func side_walk(side:int):
 var n=group(Vector3(side*5.49,0.,0.))
 for row in 24:
  var z:float=6.9-row*.585
  for col in 2:
   var p=Vector3((col-.5)*.49,.018,z+.29*(col%2))
   var stone=mat(["8d8670","a3987f","918573","7f7d6a"][(col+row*3)%4],"stone",1.80)
   box(n,p,Vector3(.464,.042,.552),stone)
  box(n,Vector3(.57*side,.041,z),Vector3(.15,.077,.572),mat("a6a18b","stone",1.46))
  box(n,Vector3(-.57*side,.025,z),Vector3(.13,.042,.569),mat("747363","stone",1.22))
 for j in range(10):
  var z:float=5.8-j*1.35
  var cover=box(n,Vector3(-.76*side,.019,z),Vector3(.29,.048,.22),mat("555744","stone",1.5))
  cover.rotation.y=.17*sin(j*9)

func plant_set():
 # Plane trees in asymmetrical groups, not a row of clones. Benches and
 # low flowering shade under the gallery only, behind exhibition plane.
 for row in [[-8.9,4.4,6.1],[-9.5,-4.8,7.8],[-11.7,-9.6,6.3],[-6.3,-13.7,7.4],
             [8.8,3.8,6.0],[10.4,-7.2,8.3],[8.65,-13.05,7.4],[4.25,-17.4,8.2],[-3.4,-16.2,8.8]]:
  var n=group(Vector3(row[0],-.04,row[1]),true)
  cast(n,"CommonTree_1" if int(absf(row[0]*2.))%3 else "TwistedTree_3",Vector3.ZERO,row[2],row[0]*.37+row[1])
 for row in [[-8.45,3.25],[-8.26,-5.7],[-8.1,-11.2],[8.43,3.75],[8.38,-5.8],[8.49,-11.7],[-4.8,-13.45],[4.2,-14.1]]:
  var n=group(Vector3(row[0],-.02,row[1]),true)
  for s in [-1,1]:
   cast(n,"Bush_Common_Flowers",Vector3(s*.53,0.,.20*s),.64+.16*s,row[0]+s)
 for row in [[-8.05,2.1,PI/2],[-8.2,-7.9,PI/2],[8.18,-8.1,-PI/2],[8.13,3.7,-PI/2]]:
  var n=group(Vector3(row[0],.025,row[1]),true)
  cast(n,"Bench",Vector3.ZERO,.90,row[2])

func shaded_rear_court():
 # Dark boughs and handrails reveal another court beyond the blue-gray arch.
 # No panel crosses the original route through the middle.
 for side in [-1,1]:
  var n=group(Vector3(side*1.72,-.028,-13.80+float(side)*.53),true)
  cast(n,"TwistedTree_3",Vector3.ZERO,3.98,float(side)*1.83)
  cast(n,"Bush_Common_Flowers",Vector3(.32*side,0.,.33),1.25,1.3*side)
  cast(n,"Bush_Common_Flowers",Vector3(.58*side,0.,-.74),1.65,-1.7*side)
  for m in n.find_children("*","MeshInstance3D",true,false):
   for j in m.mesh.get_surface_count():
    var src=m.get_active_material(j)
    if src is StandardMaterial3D and ("leaves" in src.resource_name.to_lower() or "flower" in src.resource_name.to_lower()):
     var toned=src.duplicate() as StandardMaterial3D
     toned.albedo_color=Color("657e63")
     m.set_surface_override_material(j,toned)

func lamp(at:Vector3,turn:float,w:Node3D):
 var n=group(at,true)
 cast(n,"StreetLights",Vector3.ZERO,3.34,turn)
 var l=w.light(at+Vector3(0,2.93,0),"ffda9d",.37,4.45)
 l.shadow_enabled=false
 pools.append(l)

func install(w:Node3D):
 name="GalleryPark0926"
 side_walk(-1)
 side_walk(1)
 for side in [-1,1]:
  for pair in [[6.2,5.1],[-4.9,6.6],[-11.5,5.1]]:
   fence_run(Vector3(side*9.67,0.,pair[0]),pair[1],PI/2)
  fence_run(Vector3(side*6.55,0.,-13.75),5.72,0.)
  fence_run(Vector3(side*2.39,0.,-15.48),2.58,0.)
 plant_set()
 shaded_rear_court()
 lamp(Vector3(-7.72,0.,-4.25),PI/2,w)
 lamp(Vector3(7.78,0.,-4.25),-PI/2,w)
 lamp(Vector3(-4.52,0.,-12.31),0.,w)

func sample(w:Node3D,t:float):
 for j in masonry.size():
  var n=masonry[j]
  var f=smoothstep(281.6+j*.027,284.70+j*.027,t)
  n.visible=f<.997
  n.position.y=float(base_y[n])-f*7.
 for i in plantings.size():
  var n=plantings[i]
  var f=smoothstep(280.9+i*.035,284.11+i*.045,t)
  n.visible=f<.997
  n.position.y=float(base_y[n])-f*10.
 for l in pools:l.light_energy=.37*(1.-smoothstep(281.20,283.27,t))
 var close=smoothstep(278.65,281.60,t)
 w.sun.rotation_degrees=Vector3(-33,-48,0).lerp(Vector3(-42,-33,0),close)
 w.sun.light_color=Color("fce1c3").lerp(Color.WHITE,close)
 w.sun.light_energy=lerpf(.52,.39,close)
 w.sun.shadow_enabled=close<.98
 w.sun.directional_shadow_max_distance=29.
 w.env.ambient_light_color=Color("a9bcce").lerp(Color("a1b3e4"),close)
 w.env.ambient_light_energy+=.05*(1.-close)
 w.env.fog_density*=lerpf(.59,1.,close)
 w.env.fog_light_color=w.env.fog_light_color.lerp(Color("9bacbf"),.54*(1.-close))
