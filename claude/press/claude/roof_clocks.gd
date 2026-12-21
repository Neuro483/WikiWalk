extends Node3D
## 14:08–14:23. «…узнать время в 2005 году можно было куда более простыми и доступными способами».
## На крыше стоят все простые и доступные способы. Все они показывают одно и то же: 20:05.
const DIR:="res://art/claude/clocks/"
const RING:=860.62 # «простыми и доступными способами»
var hands:=[] # node, base, kind
var shakers:=[] # node, base transform, seed
var labels:Array[Label3D]=[]

func _put(file:String,at:Vector3,tall:float,yaw:float,tilt:=Vector3.ZERO,axis:=1)->Node3D:
 var hold:=Node3D.new()
 add_child(hold)
 var n:Node3D=load(DIR+file+".gltf").instantiate()
 hold.add_child(n)
 var box:=AABB()
 var first:=true
 for m in n.find_children("*","MeshInstance3D",true,false):
  var local:Transform3D=Transform3D.IDENTITY
  var walk:Node=m
  while walk!=hold:
   local=(walk as Node3D).transform*local
   walk=walk.get_parent()
  var b:AABB=local*m.get_aabb()
  box=b if first else box.merge(b)
  first=false
  for j in m.mesh.get_surface_count():
   var src=m.get_active_material(j)
   if src is StandardMaterial3D:
    var c:=src.duplicate() as StandardMaterial3D
    c.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    c.emission_enabled=c.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED
    c.emission_texture=c.albedo_texture
    c.emission=Color("ffffff") if c.albedo_texture else c.albedo_color
    c.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
    c.emission_energy_multiplier=.42
    c.metallic=0.
    c.roughness=.8
    m.set_surface_override_material(j,c)
 var s:=tall/maxf(.001,box.size[axis])
 n.position-=Vector3(box.get_center().x,box.position.y,box.get_center().z)
 hold.scale=Vector3.ONE*s
 hold.position=at
 hold.rotation=Vector3(tilt.x,yaw,tilt.z)
 shakers.append([hold,hold.transform,shakers.size()*1.7])
 # five past eight in the evening
 for m in n.find_children("*","MeshInstance3D",true,false):
  var name_:=String(m.name).to_lower()
  var kind:=""
  if "hour" in name_ or "houd" in name_:kind="h"
  elif "minute" in name_:kind="m"
  elif "second" in name_:kind="s"
  if kind!="":hands.append([m,m.transform,kind,file])
 return hold

static func on_roof(host:Node3D,t:float,outbound:bool)->void:
 var n:=host.get_node_or_null("SimplerWays") as Node3D
 if not n:
  n=load("res://press/claude/roof_clocks.gd").new()
  host.add_child(n)
  n.setup(not outbound)
  if not outbound:
   # the same skyline on both sides of the cut at 14:22,60
   var match_:=preload("res://press/roof_match1422.gd")
   var turn:=Basis.looking_at(match_.PRE_BEARING.normalized(),Vector3.UP)
   n.transform=Transform3D(turn,match_.PRE_EYE-turn*match_.POST_EYE).affine_inverse()
 n.visible=true
 n.sample(t)

func setup(far_only:=false)->void:
 name="SimplerWays"
 # along the parapet, as if they had come up for some air
 var row:=[["vintage_grandfather_clock_01",Vector3(13.1,17.02,-2.05),2.35,.25],["mantel_clock_01",Vector3(14.75,17.03,-2.20),.62,.10],["vintage_grandfather_clock_01",Vector3(16.6,17.06,-2.25),2.55,.05],["alarm_clock_01",Vector3(18.3,17.42,-1.60),1.15,-.30],["vintage_grandfather_clock_01",Vector3(20.6,17.72,-.55),2.30,-.15],
  ["vintage_grandfather_clock_01",Vector3(12.7,17.02,2.15),2.45,2.75],["alarm_clock_01",Vector3(14.4,17.02,2.45),.95,2.95],["vintage_grandfather_clock_01",Vector3(16.3,17.05,2.75),2.30,3.05],["mantel_clock_01",Vector3(18.4,17.45,4.0),.70,2.75]]
 if not far_only:
  for c in row:_put(c[0],c[1],c[2],c[3])
 # neighbours' roofs: the nearer the horizon, the larger the clock
 for c in [["alarm_clock_01",Vector3(27.5,13.8,-13.5),7.2,-.45],["vintage_grandfather_clock_01",Vector3(35.,10.5,-9.5),13.5,-.75],["alarm_clock_01",Vector3(22.5,12.4,-26.),8.4,-.05],["mantel_clock_01",Vector3(44.,12.2,-27.),8.2,-.75],["vintage_grandfather_clock_01",Vector3(30.5,8.6,-38.),18.,-.35],["alarm_clock_01",Vector3(58.,11.5,-44.),13.,-.75],["vintage_telephone_wall_clock",Vector3(50.,12.,-12.),9.5,-1.15],
   ["alarm_clock_01",Vector3(8.,12.0,-22.),6.4,.35],["vintage_grandfather_clock_01",Vector3(-2.,9.,-30.),15.,.45],["mantel_clock_01",Vector3(33.,13.,15.),6.8,-2.2],["alarm_clock_01",Vector3(21.,12.5,24.),7.5,2.95],["vintage_grandfather_clock_01",Vector3(5.,9.5,26.),14.,2.6]]:_put(c[0],c[1],c[2],c[3])
 # pocket watches on the wires of the city, round and unhurried like moons
 for c in [[Vector3(24.,24.5,-12.),2.1,-.4],[Vector3(33.,27.,-17.),3.0,-.6],[Vector3(15.,23.,-14.),1.7,.05],[Vector3(26.,25.,9.),2.2,-2.4]]:
  _put("vintage_pocket_watch",c[0],c[1],c[2])
  _cord(c[0]+Vector3(0,c[1],0))
 if far_only:return
 for c in [["wall_clock",Vector3(10.9,18.95,-1.63),.95,0.],["wall_clock",Vector3(10.9,18.95,1.63),.95,PI]]:_put(c[0],c[1],c[2],c[3])

func _cord(top:Vector3)->void:
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for o in [Vector3(.02,0,0),Vector3(0,0,.02)]:
  for p in [top-o,top+o,top+Vector3(0,60,0)+o,top-o,top+Vector3(0,60,0)+o,top+Vector3(0,60,0)-o]:tool.add_vertex(p)
 var n:=MeshInstance3D.new()
 n.mesh=tool.commit()
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color("2a2030")
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 n.material_override=m
 add_child(n)

func sample(t:float)->void:
 var sec:=floorf(t)+smoothstep(.0,.09,fposmod(t,1.))
 for h in hands:
  var turn:=0.
  match String(h[2]):
   "h":turn=TAU*(8.+5./60.)/12.
   "m":turn=TAU*5./60.
   "s":turn=TAU*fposmod(sec,60.)/60.
  # the wall and pocket hands were photographed at ten past ten; bring every dial to noon first
  if h[3]=="wall_clock":turn-={"h":TAU*(10.+9./60.)/12.,"m":TAU*9.6/60.,"s":TAU*28.4/60.}[h[2]]
  elif h[3]=="vintage_pocket_watch":turn-={"h":TAU*(1.+6./60.)/12.,"m":TAU*7./60.,"s":0.}[h[2]]
  h[0].transform=(h[1] as Transform3D)*Transform3D(Basis(Vector3.BACK,-turn),Vector3.ZERO)
 var ring:=smoothstep(RING-.04,RING+.04,t)*(1.-smoothstep(862.2,862.7,t))
 var tick:=exp(-fposmod(t,1.)*22.)
 for s in shakers:
  var x:Transform3D=s[1]
  var a:=ring*sin(t*61.+s[2])
  s[0].transform=x*Transform3D(Basis(Vector3.BACK,.045*a+.004*tick*sin(floorf(t)*PI)),Vector3(0,.018*ring*absf(sin(t*47.+s[2])),0))
