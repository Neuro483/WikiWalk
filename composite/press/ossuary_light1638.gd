extends RefCounted
## A former quarry ventilation bay left between the masonry and service door.
static func mount(room:Node3D)->void:
 var rig:=Node3D.new()
 rig.name="OssuaryVentBay"
 room.add_child(rig)
 # Preserve the practicals, but separate their pools instead of washing the vault orange.
 for obj in room.get_children():
  if obj is OmniLight3D and obj.light_color.is_equal_approx(Color("ff8539")):
   obj.light_color=Color("f7bc83")
   obj.light_energy=2.14 if obj.position.z>2. else 1.65
   obj.omni_range=4.85
 room.env.ambient_light_color=Color("aaa8b2")
 room.env.ambient_light_energy=.25
 var raw:=StandardMaterial3D.new()
 raw.albedo_texture=preload("res://art/surface914/stone.jpg")
 raw.albedo_color=Color("8e8f83")
 raw.uv1_triplanar=true
 raw.uv1_scale=Vector3.ONE*.62
 raw.roughness=.97
 var deep:=raw.duplicate() as StandardMaterial3D
 deep.albedo_color=Color("454b48")
 var metal:=StandardMaterial3D.new()
 metal.albedo_texture=preload("res://art/surface914/metal.jpg")
 metal.albedo_color=Color("44474a")
 metal.roughness=.86
 var z:=-4.53
 # Top-side reserve: all additions above camera and beyond foremost skull shelves.
 for side in [-1,1]:
  for i in 5:
   var slab:=block(rig,Vector3(side*(2.18+.16*i),3.7-.115*i,z+.24*sin(i*1.6)),Vector3(.32,.23,3.55+.18*cos(i*2.7)),raw if i%3 else deep)
   slab.rotation=Vector3(.02*sin(i*4.4),.065*sin(i*1.78),side*(.33+.043*i))
 var pit:=deep.duplicate() as StandardMaterial3D
 pit.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 pit.albedo_color=Color("151d24")
 block(rig,Vector3(1.40,4.52,z),Vector3(1.62,.08,.91),pit)
 for side in [-1,1]:
  block(rig,Vector3(1.40+side*.85,4.43,z),Vector3(.18,.22,1.10),raw)
  block(rig,Vector3(1.40,4.43,z+side*.5),Vector3(1.82,.21,.17),raw)
 for i in 6:
  block(rig,Vector3(.732+i*.268,4.455,z),Vector3(.036,.054,.91),metal)
 var bounce:=SpotLight3D.new()
 rig.add_child(bounce)
 bounce.position=Vector3(1.39,4.34,z)
 bounce.look_at(Vector3(-.43,.30,z+.56))
 bounce.spot_range=8.
 bounce.spot_angle=38.
 bounce.spot_angle_attenuation=1.46
 bounce.light_color=Color("a7c7e9")
 bounce.light_energy=2.62

static func block(rig:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var part:=MeshInstance3D.new()
 var mesh:=BoxMesh.new()
 mesh.size=s
 part.mesh=mesh
 part.material_override=m
 part.position=p
 rig.add_child(part)
 return part
