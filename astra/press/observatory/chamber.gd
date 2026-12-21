extends Node3D
const SURF=preload("res://art/surface914/surfaces.gd")
const EARTH=preload("res://press/observatory/earth-nasa.png")
const MAP=preload("res://press/chart0.png")
var backed_panels:=false
const STONE:="596468"
const CAST:="454952"
const BRASS:="b59960"
const WOOD:="715943"
const PAPER:="c7b486"
var world:Node3D
var leaves:Array[Node3D]=[]
var press_head:Node3D
var slider:Node3D
var globe:Node3D
var earth_exterior:Node3D
var orrery:Node3D
var drift_clouds:Array[Array]=[]
var materials:Dictionary={}

func finish(rgb:String,style:String)->StandardMaterial3D:
 var k:=rgb+style
 if materials.has(k):return materials[k]
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(rgb)
 SURF.apply(m,style,1.10)
 if style=="metal":
  m.roughness=.54
  m.metallic=.42
 materials[k]=m
 return m

func box(parent:Node3D,p:Vector3,s:Vector3,rgb:String,k:String="stone")->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var mesh:=BoxMesh.new()
 mesh.size=s
 n.mesh=mesh
 n.material_override=finish(rgb,k)
 parent.add_child(n)
 n.position=p
 return n

func girder(parent:Node3D,a:Vector3,b:Vector3,w:float,d:float,rgb:String,k:String="metal")->MeshInstance3D:
 var n:=box(parent,a.lerp(b,.5),Vector3(w,d,a.distance_to(b)),rgb,k)
 n.look_at(b,Vector3.FORWARD if absf((b-a).normalized().dot(Vector3.UP))>.97 else Vector3.UP)
 return n

func wheel(parent:Node3D,p:Vector3,r:float,gauge:float,rgb:String)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var mesh:=TorusMesh.new()
 mesh.inner_radius=r-gauge
 mesh.outer_radius=r
 mesh.rings=18
 mesh.ring_segments=8
 n.mesh=mesh
 n.material_override=finish(rgb,"metal")
 parent.add_child(n)
 n.position=p
 return n

func pipe(parent:Node3D,p:Vector3,r:float,h:float,rgb:String,k:String="metal")->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var mesh:=CylinderMesh.new()
 mesh.radial_segments=12
 mesh.top_radius=r
 mesh.bottom_radius=r
 mesh.height=h
 n.mesh=mesh
 n.material_override=finish(rgb,k)
 parent.add_child(n)
 n.position=p
 return n

func map_frame(parent:Node3D,p:Vector3,s:Vector2,yaw:float,tilt:=0.)->void:
 var f:=Node3D.new()
 parent.add_child(f)
 f.position=p
 f.rotation=Vector3(tilt,yaw,0)
 box(f,Vector3.ZERO,Vector3(s.x+.115,s.y+.105,.056),WOOD,"wood")
 box(f,Vector3(0,0,.03),Vector3(s.x-.025,s.y-.02,.012),PAPER,"plaster")
 var n:=MeshInstance3D.new()
 f.add_child(n)
 n.position.z=.038
 var q:=QuadMesh.new()
 q.size=s
 n.mesh=q
 var m:=StandardMaterial3D.new()
 m.albedo_texture=MAP
 m.albedo_color=Color("f9dbc2")
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.alpha_scissor_threshold=.4
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 n.material_override=m

func sphere(parent:Node3D,p:Vector3,r:float,tex:Texture2D)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 parent.add_child(n)
 n.position=p
 var m:=SphereMesh.new()
 m.radius=r
 m.height=2.*r
 m.radial_segments=40 if r>5. else 24
 m.rings=20 if r>5. else 12
 n.mesh=m
 var tint:=StandardMaterial3D.new()
 tint.albedo_texture=tex
 tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 tint.albedo_color=Color("a8b9ca") if r>5. else Color("daae76")
 tint.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 tint.disable_fog=true
 tint.emission_enabled=true
 tint.emission=Color("386385") if r>5. else Color("4a5350")
 tint.emission_energy_multiplier=.29
 n.material_override=tint
 return n

func mount(room:Node3D,owner_:Node3D)->void:
 world=room
 var sky:=ShaderMaterial.new()
 sky.shader=preload("res://press/observatory/sky.gdshader")
 sky.set_shader_parameter("photograph",preload("res://press/day.jpg"))
 world.env.sky.sky_material=sky
 world.env.fog_light_color=Color("789bc5")
 world.env.sky_rotation.y=0.
 world.sun.light_color=Color("ffe2b3")
 world.sun.light_energy=.77
 owner_.add_child(self)
 name="CartographicObservatory"
 build_room()
 instruments()
 background()
 sample(104.)

func build_room()->void:
 # Floor above real structural skirt, with openings on both long sides.
 for side in [-1.,1.]:
  var x:float=side*7.05
  box(self,Vector3(side*7.58,-.46,1.18),Vector3(.92,.61,20.55),STONE)
  box(self,Vector3(side*7.52,-.96,1.18),Vector3(.54,.44,20.32),CAST,"metal")
  girder(self,Vector3(side*7.58,-.69,-8.68),Vector3(side*3.42,-3.04,-.26),.32,.37,CAST)
  girder(self,Vector3(side*7.58,-.69,11.36),Vector3(side*3.42,-3.04,2.4),.32,.37,CAST)
  for i in 6:
   var z:float=11.15-3.68*i
   box(self,Vector3(x,.23,z),Vector3(.63,.45,.67),STONE)
   box(self,Vector3(x,4.14,z),Vector3(.35,7.86,.42),WOOD,"wood")
   box(self,Vector3(x,4.02,z),Vector3(.51,.29,.58),BRASS,"metal")
   box(self,Vector3(x,7.97,z),Vector3(.62,.27,.68),STONE)
   if i<5:
    box(self,Vector3(x,1.02,z-1.84),Vector3(.259,.14,3.83),WOOD,"wood")
    box(self,Vector3(x,1.76,z-1.84),Vector3(.17,.10,3.66),BRASS,"metal")
    box(self,Vector3(x,7.72,z-1.84),Vector3(.42,.24,3.73),WOOD,"wood")
    for j in 5:box(self,Vector3(x,1.36,z-.3-j*.77),Vector3(.09,.62,.086),CAST,"metal")
    for j in 11:
     var a:=PI*float(j)/11.
     var b:=PI*float(j+1)/11.
     var dc:=z-1.84
     girder(self,Vector3(x,5.47+sin(a)*1.91,dc+cos(a)*1.68),Vector3(x,5.47+sin(b)*1.91,dc+cos(b)*1.68),.31,.27,STONE,"stone")
   if i in [0,2,4,5]:
    girder(self,Vector3(x,8.13,z),Vector3(side*3.85,10.64,z),.31,.32,CAST)
    girder(self,Vector3(side*3.85,10.64,z),Vector3(0,11.80,z),.31,.32,CAST)
  box(self,Vector3(x,8.13,1.86),Vector3(.46,.51,19.01),WOOD,"wood")
  box(self,Vector3(side*5.45,2.43,10.86),Vector3(2.94,4.8,.43),STONE)
  box(self,Vector3(side*3.13,3.29,10.86),Vector3(.42,6.6,.57),WOOD,"wood")
  map_frame(self,Vector3(side*5.04,2.41,10.61),Vector2(.94,1.15),PI)
 for j in 4:
  var x:float=(float(j)-1.5)*2.6
  box(self,Vector3(x,11.27+.45*(1.-absf(x/4.)),1.78),Vector3(.18,.22,19.22),CAST,"metal")
 box(self,Vector3(0.,7.14,10.86),Vector3(14.20,.35,.55),WOOD,"wood")

 var gateway:=Node3D.new()
 add_child(gateway)
 gateway.position.z=-7.55
 for s in [-1.,1.]:
  box(gateway,Vector3(s*3.06,2.83,0),Vector3(.63,5.66,.94),STONE)
  box(gateway,Vector3(s*5.10,2.47,-.05),Vector3(3.43,4.94,.40),STONE)
  map_frame(gateway,Vector3(s*5.05,2.68,.22),Vector2(1.33,1.56),0.)
  box(gateway,Vector3(s*3.06,.35,.0),Vector3(.82,.71,1.21),CAST,"metal")
  var leaf:=Node3D.new()
  gateway.add_child(leaf)
  leaf.position.z=.29
  leaves.append(leaf)
  box(leaf,Vector3(s*1.41,2.45,.055),Vector3(2.78,4.90,.32),WOOD,"wood")
  for j in 5:box(leaf,Vector3(s*1.41,.4+j*.98,.244),Vector3(2.67,.08,.07),CAST,"metal")
  map_frame(leaf,Vector3(s*1.41,2.61,.241),Vector2(1.82,2.08),0.)
  box(leaf,Vector3(s*.23,2.40,.27),Vector3(.14,.43,.12),BRASS,"metal")
 for j in 15:
  var a:=PI*float(j)/15.
  var b:=PI*float(j+1)/15.
  girder(gateway,Vector3(cos(a)*3.11,4.93+sin(a)*2.55,0),Vector3(cos(b)*3.11,4.93+sin(b)*2.55,0),.55,.51,STONE,"stone")
 box(gateway,Vector3(0,4.98,0),Vector3(5.86,.22,.57),CAST,"metal")
 for s in [-1.,1.]:
  box(self,Vector3(s*.68,.024,-4.58),Vector3(.039,.032,5.90),BRASS,"metal")
  box(self,Vector3(s*2.6,.024,-3.93),Vector3(.092,.025,1.41),CAST,"metal")
 world.light(Vector3(-.2,5.14,-6.47),"ffd895",.65,7.2)
 world.light(Vector3(0,4.73,6.70),"9bbdf0",.78,7.9)

func instruments()->void:
 var at:=Vector3(-4.77,1.43,6.88)
 pipe(self,Vector3(at.x,.139,at.z),.73,.26,STONE,"stone")
 pipe(self,Vector3(at.x,.63,at.z),.25,.78,WOOD,"wood")
 wheel(self,at,1.13,.073,BRASS).rotation.z=.39
 wheel(self,at,1.17,.071,BRASS).rotation.x=PI*.5
 globe=sphere(self,at,1.01,EARTH)
 var scope:=Vector3(4.64,1.07,6.1)
 for s in [-1.,0.,1.]:
  girder(self,scope,scope+Vector3(s*.60,-1.035,-.34 if s==0. else .34),.097,.12,WOOD,"wood")
 var telescope:=Node3D.new()
 add_child(telescope)
 telescope.position=scope+Vector3.UP*.53
 telescope.rotation=Vector3(.93,-.7,.1)
 pipe(telescope,Vector3.ZERO,.21,1.60,CAST)
 pipe(telescope,Vector3(0,.71,0),.29,.21,BRASS)
 pipe(telescope,Vector3(0,-.69,0),.15,.28,BRASS)
 pipe(telescope,Vector3(0,.83,0),.243,.023,"2d5670","metal")
 wheel(self,scope+Vector3.UP*.11,.69,.038,BRASS).rotation.z=.31
 orrery=Node3D.new()
 add_child(orrery)
 orrery.position=Vector3(-4.78,4.92,1.81)
 girder(self,orrery.position,orrery.position+Vector3(0,3.26,0),.061,.073,CAST)
 sphere(orrery,Vector3.ZERO,.57,EARTH)
 for i in 3:
  var radius:=.82+i*.30
  var rail:=wheel(orrery,Vector3.ZERO,radius,.038,BRASS)
  rail.rotation=Vector3(.41+.62*i,0,.19+.39*i)
  var stone:=sphere(rail,Vector3(0,0,radius),.076+.025*i,EARTH)
  stone.material_override=finish("aaaeb1","stone")
 var b:=Node3D.new()
 add_child(b)
 b.position=Vector3(-5.09,.025,-4.31)
 b.rotation.y=.30
 for s in [-1.,1.]:
  box(b,Vector3(s*.67,.45,.0),Vector3(.14,.90,.76),WOOD,"wood")
  box(b,Vector3(s*.70,1.24,0),Vector3(.15,.80,.79),CAST,"metal")
 box(b,Vector3(0,.91,.0),Vector3(1.48,.14,.95),WOOD,"wood")
 box(b,Vector3(0,1.61,.0),Vector3(1.53,.13,.84),CAST,"metal")
 press_head=pipe(b,Vector3(0,1.15,.12),.173,1.25,CAST)
 press_head.rotation.z=PI*.5
 wheel(b,Vector3(.77,1.27,.12),.30,.041,BRASS).rotation.z=PI*.5
 slider=Node3D.new()
 b.add_child(slider)
 slider.position.y=1.006
 box(slider,Vector3.ZERO,Vector3(.89,.016,.69),PAPER,"plaster")
 map_frame(slider,Vector3(0.,.015,0),Vector2(.66,.62),0.,-PI*.5)
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.cast("Bookcase_2",Vector3(5.86,.036,-5.7),2.52,PI*-.39)
 kit.cast("Book_Stack_2",Vector3(-4.72,.996,-4.53),.19,.47)
 world.light(Vector3(-5.1,2.1,-3.34),"f7cc82",.48,3.53)

func background()->void:
 earth_exterior=sphere(self,Vector3(-40.,-16.,-21.5),20.50,EARTH)
 earth_exterior.rotation.x=.25
 var cloud_mat:=StandardMaterial3D.new()
 cloud_mat.albedo_color=Color("b1c2cf")
 cloud_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for i in 10:
  var side:float=-1. if i%2==0 else 1.
  var p:=Vector3(side*(18.+i*2.85),-5.3-.60*(i%3),17.0-i*5.7)
  var bank:=Node3D.new()
  add_child(bank)
  for j in 5:
   var lump:=MeshInstance3D.new()
   var mesh:=SphereMesh.new()
   mesh.radial_segments=10
   mesh.rings=5
   lump.mesh=mesh
   lump.material_override=cloud_mat
   bank.add_child(lump)
   lump.position=Vector3((j-2.)*(2.40+i*.15),.13*cos(i+j),1.99*sin(i*1.17+j*1.62))
   lump.scale=Vector3(5.2+.65*sin(i+j),.68+.20*(j%3),2.39+.20*j)
  drift_clouds.append([bank,p])
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 for i in 9:
  var side:float=-1. if i<4 else 1.
  var x:float=side*(15.+1.60*(i%4))
  var z:float=-20.8-i*3.17
  var low:Node3D=kit.cast("Rock_Medium_1",Vector3(x,-7.2,z),4.4+.84*(i%3),i*1.30)
  low.scale*=Vector3(3.1,1.,2.2)

func hang_existing_sheets()->void:
 # Keep the original celestial print and legacy animated Earth study, but
 # mount them against a thickness of wood and a bracket on the same truss.
 for n:Sprite3D in world.find_children("*","Sprite3D",true,false):
  if not n.texture:continue
  var path:=n.texture.resource_path
  if not (path.ends_with("/Earth.png") or path.ends_with("/draco.jpg")):continue
  var pixel:Vector2=n.texture.get_size()
  var extent:=pixel*n.pixel_size/Vector2(n.hframes,n.vframes)
  var ink:=box(n,Vector3(0.,0.,-.035),Vector3(extent.x+.095,extent.y+.093,.078),WOOD,"wood")
  ink.position.z=-.048
  for s in [-1.,1.]:
   box(n,Vector3(s*(extent.x*.5+.026),0.,-.005),Vector3(.054,extent.y+.10,.12),BRASS,"metal")
  var here:=to_local(n.global_position)
  var truss:=Vector3(signf(here.x)*7.06,here.y+.38,here.z+.61)
  girder(self,here+Vector3(.0,.37,-.081),truss,.092,.10,CAST)

func sample(t:float)->void:
 if t>=104.01 and not backed_panels:
  hang_existing_sheets()
  backed_panels=true
 var travel:=smoothstep(139.20,142.05,t)
 for i in leaves.size():leaves[i].position.x=(i*2-1)*2.94*travel
 globe.rotation.y=(t-104.)*.14+.51
 earth_exterior.rotation.y=.76+(t-104.)*.015
 orrery.rotation.y=(t-104.)*.31
 press_head.rotation.x=(t-104.)*.71
 slider.position.z=.23*sin((t-104.)*1.11)
 for i in drift_clouds.size():
  var row:Array=drift_clouds[i]
  var at:Vector3=row[1]
  row[0].position=at+Vector3((t-104.)*(.18+i*.013),.18*sin(t*.4+i),.044*(t-104.))
