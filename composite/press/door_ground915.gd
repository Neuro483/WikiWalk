extends Node3D
## Runtime fittings on the existing six portal positions. Source albedo scans
## are credited in art/surface914/SOURCES.md. No extracted franchise graphics.
const NORMALS=[Vector3.RIGHT,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.LEFT,Vector3.FORWARD]
const FLOOR=[0.,-.224,0.,0.,0.,0.]
const STYLES=[
 ["wood","584052","a78065","ffc780"],
 ["metal","5b5c69","d9a742","e95b43"],
 ["tile","3a786f","8ab7a5","b7f4d0"],
 ["fabric","663041","a66a50","ffc481"],
 ["stone","9c8979","8f7648","f6c78a"],
 ["wood","455747","8b9b74","dceab4"],
]
const SCAN=preload("res://art/surface914/surfaces.gd")
var material: StandardMaterial3D
var trim: StandardMaterial3D
var dark: StandardMaterial3D
var lamp: StandardMaterial3D
var deck: StandardMaterial3D
var goal: Node3D

static func pane_drop(id: int) -> float:
 return FLOOR[id]

func mat(tint:String,role:String,density:=1.,unshaded:=false)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.roughness=.91
 if role!="":
  SCAN.apply(m,role,density)
  m.emission_enabled=true
  m.emission=Color(tint)
  m.emission_energy_multiplier=.27
 if unshaded:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return m

func box(label:String,p:Vector3,s:Vector3,m:Material) -> MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=s
 var n:=MeshInstance3D.new()
 n.name=label
 n.mesh=b
 n.material_override=m
 add_child(n)
 n.position=p
 return n

func collider(parent:Node3D,p:Vector3,s:Vector3)->void:
 var shape:=BoxShape3D.new()
 shape.size=s
 var child:=CollisionShape3D.new()
 child.shape=shape
 parent.add_child(child)
 child.position=p

func patch(p:Vector3,width:float,depth:float,slope:Vector2,m:Material,with_collision:=false)->void:
 var s:=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var corners:=[Vector2(-1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]
 for idx in [0,2,1,0,3,2]:
  var corner:Vector2=corners[idx]
  var dx:=corner.x*width*.5
  var dz:=corner.y*depth*.5
  s.set_uv(corner*.5+Vector2(.5,.5))
  s.add_vertex(p+Vector3(dx,slope.dot(Vector2(dx,dz)),dz))
 s.generate_normals()
 var n:=MeshInstance3D.new()
 n.mesh=s.commit()
 n.material_override=m
 add_child(n)
 if with_collision:
  var solid:=StaticBody3D.new()
  solid.name="ThresholdBacking"
  solid.collision_layer=1
  solid.collision_mask=0
  add_child(solid)
  var shape:=CollisionShape3D.new()
  var poly:=n.mesh.create_trimesh_shape()
  poly.backface_collision=true
  shape.shape=poly
  solid.add_child(shape)

func install(parent:Node3D,id:int,p:Vector3) -> void:
 parent.add_child(self)
 name="GroundedLink%d"%id
 position=p
 var n:Vector3=NORMALS[id]
 rotation.y=atan2(n.x,n.z)
 var st:Array=STYLES[id]
 material=mat(st[1],st[0],1.7)
 trim=mat(st[2],"metal",2.0)
 dark=mat("342b36","metal",1.3)
 lamp=mat(st[3],"",1.,true)
 deck=mat(st[1] if id in [0,2,5] else "6e6269","wood" if id==5 else ("metal" if id==1 else "stone"),1.8)
 var rear:float=.46 if id in [2,4] else -.46
 var bottom:float=FLOOR[id]
 # The frame follows the floor, not the bridge's nominal central altitude.
 for side in [-1,1]:
  var y0: float=bottom+(-.073*side*1.72 if id==1 else 0.)
  var depth:=rear*.5
  var base=box("Foot%d"%side,Vector3(1.70*side,y0-.017,depth),Vector3(.53,.19,1.12),deck)
  var low=box("Jamb%d"%side,Vector3(1.69*side,(3.80+y0)*.5,depth),Vector3(.38,3.8-y0,1.09),material)
  box("Ferrule",Vector3(1.70*side,y0+.205,depth),Vector3(.46,.20,1.10),trim)
  var blocker:=StaticBody3D.new()
  blocker.name="JambContact%d"%side
  blocker.collision_layer=1
  blocker.collision_mask=0
  add_child(blocker)
  # Only fill the old bottom gap; upper jamb collision lives in the base map.
  collider(blocker,Vector3(1.69*side,(y0+.48)*.5,depth),Vector3(.38,.48-y0,1.03))
  for end in [-1,1]:
   var zface: float=depth+end*.555
   var strap=box("Edge",Vector3(1.69*side,(3.69+y0)*.5,zface),Vector3(.12,3.58-y0,.036),trim)
   for y in [.35,1.48,2.81,3.34]:
    box("Rivet",Vector3(1.69*side,y+y0,zface+end*.017),Vector3(.065,.065,.044),trim)
   if id==1:
    for j in 15:
     var row=box("Diagonal warning",Vector3(1.69*side,.52+j*.198+bottom,zface+end*.027),Vector3(.28,.067,.028),trim if j%2==0 else dark)
     row.rotation.z=.51*side
   if id==2:
    for j in 3:
     box("Enamel tile",Vector3(1.69*side,1.36+j*.23,zface+end*.032),Vector3(.31,.18,.03),trim if j==1 else material)
   if id==3:
    for j in 6:
     box("Curtain rib",Vector3((1.58+j*.035)*side,1.80,zface+end*.031),Vector3(.028,2.68,.041),material)
  if id==5:
   box("Quay pile",Vector3(1.70*side,-.66,depth-.39),Vector3(.38,1.31,.45),deck)
 box("Lintel",Vector3(0,3.86,rear*.5),Vector3(3.92,.34,1.16),material)
 box("LintelClasp",Vector3(0,4.075,rear*.5),Vector3(4.09,.12,1.25),trim)
 for end in [-1,1]:
  var front: float=rear*.5+end*.59
  if id==1:
   for j in 11:
    var marker=box("Strip",Vector3(-1.39+j*.278,3.86,front),Vector3(.19,.109,.03),trim if j%2==0 else dark)
    marker.rotation.z=.46
   box("Pilot",Vector3(1.36,3.89,front+end*.042),Vector3(.19,.105,.08),lamp)
  elif id==4:
   for j in range(-4,5):box("Bronze tooth",Vector3(j*.18,3.94+(.15-.009*j*j),front),Vector3(.12,.15,.035),trim)
  elif id in [0,2,3,5]:
   box("Lintel inlay",Vector3(0,3.87,front),Vector3(.57,.14,.035),lamp if id==2 else trim)
 if id==1:
  # On this slope a flat step would introduce another gap on one side.
  patch(Vector3(0,bottom+.027,rear*.50),3.79,1.64,Vector2(-.073,-.20),deck,true)
 elif id in [2,5]:
  box("Sill apron",Vector3(0,-.077,rear*.70),Vector3(3.88,.18,1.44),deck)
  var surface:=StaticBody3D.new()
  surface.name="ApronContact"
  surface.collision_layer=1
  surface.collision_mask=0
  add_child(surface)
  collider(surface,Vector3(0,-.077,rear*.70),Vector3(3.88,.18,1.44))
 else:
  box("Flush threshold",Vector3(0,-.011,rear*.35),Vector3(3.54,.043,.82),deck)

func install_gallery(parent:Node3D) -> void:
 parent.add_child(self)
 name="GalleryJambFeet"
 var masonry:=mat("c6a188","stone",1.58)
 var iron:=mat("735b56","metal",1.7)
 var timber:=mat("645159","wood",1.72)
 var brass:=mat("d3a578","metal",1.51)
 var solid:=StaticBody3D.new()
 solid.name="GalleryCasingsContact"
 solid.collision_layer=1
 solid.collision_mask=0
 add_child(solid)
 # Every photographic display uses the nested frame of build.py. The stock
 # frame starts at Y=6.68, so its jamb bottoms need to meet Y=6, not Y=6.68.
 for side in [-1,1]:
  for i in 5:
   if side>0 and i%2==1:continue
   var z:=8.-4.*i
   var x:float=3.26*side
   for flange in [-1,1]:
    var edge:float=z+1.18*flange
    box("GalleryJambFoot",Vector3(x,6.355,edge),Vector3(.58,.725,.302),masonry)
    box("GalleryShoe",Vector3(x,6.073,edge),Vector3(.62,.155,.342),iron)
    box("GalleryReveal",Vector3(x-.302*side,7.88,edge),Vector3(.045,3.54,.085),masonry)
    for y in [6.92,8.52]:
     box("GalleryFastening",Vector3(x-.317*side,y,edge),Vector3(.055,.105,.109),brass)
    collider(solid,Vector3(x,6.355,edge),Vector3(.58,.725,.302))
   var border:Material=timber if (i+side)%3==0 else iron
   box("GalleryRecessKickplate",Vector3(x-.22*side,6.225,z),Vector3(.064,.418,2.13),border)
   box("GallerySill",Vector3(x-.19*side,6.035,z),Vector3(.62,.082,2.56),masonry)
   box("GalleryTransomEdge",Vector3(x-.313*side,9.57,z),Vector3(.05,.096,2.50),brass)
