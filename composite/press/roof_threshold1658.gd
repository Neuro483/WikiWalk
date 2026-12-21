extends Node3D
## A short architectural reveal on the authored roof path. The earlier
## lantern leads here; material seam / visible sky precede the wide view.
var wings:Array[Node3D]=[]
var light_edge:MeshInstance3D
func mat(code:String,kind:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(code)
 preload("res://art/surface914/surfaces.gd").apply(m,kind,.92,true)
 m.roughness=.92
 return m

func slab(parent:Node3D,at:Vector3,size:Vector3,m:Material)->MeshInstance3D:
 var obj:=MeshInstance3D.new()
 var geom:=BoxMesh.new()
 geom.size=size
 obj.mesh=geom
 obj.material_override=m
 parent.add_child(obj)
 obj.position=at
 return obj

func setup() -> void:
 name="RoofThreshold1658"
 position=Vector3(10.27,17.05,0.)
 var iron:=mat("383640","metal")
 var edge:=mat("776958","metal")
 var oak:=mat("594251","wood")
 var inset:=mat("563c41","wood")
 var stone:=mat("675861","stone")
 for side in [-1,1]:
  slab(self,Vector3(0,1.30,1.23*side),Vector3(.34,2.60,.26),stone)
  var hinge:=Node3D.new()
  add_child(hinge)
  hinge.position=Vector3(-.015,.043,1.06*side)
  wings.append(hinge)
  slab(hinge,Vector3(0,1.25,-side*.50),Vector3(.115,2.50,.99),oak)
  for y in [.49,1.66]:
   slab(hinge,Vector3(-.068,y,-side*.50),Vector3(.023,.53,.77),inset)
   for z in [-.81,-.19]:
    slab(hinge,Vector3(-.082,y,z*side),Vector3(.030,.60,.034),edge)
  for y in [.21,1.29,2.38]:
   slab(hinge,Vector3(-.083,y,-side*.50),Vector3(.071,.058,.94),iron)
  slab(hinge,Vector3(-.12,1.18,-side*.84),Vector3(.089,.12,.064),edge)
 slab(self,Vector3(0,2.65,0),Vector3(.32,.23,2.73),stone)
 var burn:=StandardMaterial3D.new()
 burn.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 burn.albedo_color=Color("dfbb92")
 light_edge=slab(self,Vector3(.094,1.26,0),Vector3(.021,2.38,.043),burn)

func sample(t:float)->void:
 # Clear the spectator several metres before the camera reaches the leaf plane.
 var opening:=smoothstep(849.75,852.83,t)
 wings[0].rotation.y=-1.52*opening
 wings[1].rotation.y=1.52*opening
 light_edge.visible=opening<.035
