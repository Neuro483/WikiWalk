extends Node3D
## A small exterior off the archive. The reference stays on the reader
## while the same tree, light and paving carry several seasons behind it.
const TREE:=preload("res://art/CommonTree_1.gltf")
const SURF:=preload("res://art/surface914/surfaces.gd")
var sky:StandardMaterial3D
var leaves:StandardMaterial3D
var frost:StandardMaterial3D
var branch:Node3D
var pane:Node3D
var tree:Node3D
var rain:MultiMeshInstance3D
var light:OmniLight3D
var spots:Array[Vector3]=[]
func surface(c:String,key:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.91
 SURF.apply(m,key,.88,true)
 return m
func box(node:Node3D,at:Vector3,size:Vector3,mat:Material)->MeshInstance3D:
 var part:=MeshInstance3D.new()
 var shape:=BoxMesh.new()
 shape.size=size
 part.mesh=shape
 part.material_override=mat
 part.position=at
 node.add_child(part)
 return part
func install(room:Node3D)->void:
 name="EditorialCourtyardSeasons"
 position=Vector3(.92,2.77,-1.00)
 var oak:=surface("735848","wood")
 var brick:=surface("766776","brick")
 pane=Node3D.new()
 add_child(pane)
 for side in [-1.,1.]:
  box(pane,Vector3(side*.71,0.,-.56),Vector3(.17,1.08,1.31),brick)
  box(pane,Vector3(side*.66,0.,.041),Vector3(.11,1.12,.18),oak)
  box(pane,Vector3(0.,side*.54,.039),Vector3(1.40,.11,.21),oak)
  box(pane,Vector3(0.,side*.57,-.57),Vector3(1.47,.10,1.26),brick)
 box(pane,Vector3(-.14,0,.051),Vector3(.035,1.05,.11),oak)
 box(pane,Vector3(0,-.17,.052),Vector3(1.32,.031,.11),oak)
 sky=StandardMaterial3D.new()
 sky.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 box(pane,Vector3(0,0,-1.24),Vector3(1.43,1.06,.08),sky)
 frost=surface("857966","stone")
 box(pane,Vector3(0,-.46,-.88),Vector3(1.31,.10,.64),frost)
 tree=TREE.instantiate() as Node3D
 pane.add_child(tree)
 tree.position=Vector3(.20,-.465,-.73)
 tree.scale=Vector3.ONE*.131
 var meshes:=tree.find_children("*","MeshInstance3D",true,false)
 if tree is MeshInstance3D:meshes.push_front(tree)
 for n in meshes:
  var mesh:=n as MeshInstance3D
  for i in mesh.mesh.get_surface_count():
   var mat:=mesh.mesh.surface_get_material(i) as StandardMaterial3D
   if mat and "Leaves" in mat.resource_name:
    leaves=mat.duplicate()
    leaves.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    leaves.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    mesh.set_surface_override_material(i,leaves)
 branch=Node3D.new()
 pane.add_child(branch)
 branch.position=tree.position
 var bark:=surface("574546","wood")
 for data in [[Vector3(.046,.271,.015),Vector3(.064,.450,.059),-.34],[Vector3(-.13,.31,.012),Vector3(.034,.32,.034),.64],[Vector3(.19,.42,-.01),Vector3(.023,.28,.022),-.64],[Vector3(-.22,.42,-.025),Vector3(.017,.24,.017),.75]]:
  box(branch,data[0],data[1],bark).rotation.z=data[2]
 var mr:=StandardMaterial3D.new()
 mr.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mr.albedo_color=Color("adbecb")
 var drops:=MultiMesh.new()
 drops.transform_format=MultiMesh.TRANSFORM_3D
 var streak:=BoxMesh.new()
 streak.size=Vector3(.006,.069,.004)
 streak.material=mr
 drops.mesh=streak
 drops.instance_count=13
 rain=MultiMeshInstance3D.new()
 rain.multimesh=drops
 pane.add_child(rain)
 for i in 13:spots.append(Vector3(-.55+fposmod(i*.347,1.08),i*.339,-.73+fposmod(i*.157,.405)))
 light=room.light(position+Vector3(0,.01,.16),"d9e3ed",0.,3.0)
 light.shadow_enabled=false
func sample(t:float)->float:
 var autumn:=smoothstep(923.6,925.7,t)
 var winter:=smoothstep(927.04,928.72,t)
 var opening:=smoothstep(924.02,925.32,t)*(1.-smoothstep(929.0,930.78,t))
 sky.albedo_color=Color("6d9fac").lerp(Color("daad86"),autumn).lerp(Color("263d60"),winter)
 var tint:=Color("8ca967").lerp(Color("d68843"),autumn).lerp(Color("b7c8c0"),winter)
 if leaves:
  leaves.albedo_color=tint
  leaves.alpha_scissor_threshold=.42+.581*smoothstep(926.6,928.76,t)
 frost.albedo_color=Color("887858").lerp(Color("d4d7dc"),winter)
 branch.scale=Vector3.ONE*lerpf(.04,1.,smoothstep(.2,.82,winter))
 branch.rotation.z=.014*sin(t*4.4)
 tree.rotation.z=.018*sin(t*3.)+.026*winter*sin(t*6.)
 light.light_color=Color("d4edc5").lerp(Color("f9bb70"),autumn).lerp(Color("82a5d7"),winter)
 light.light_energy=.24+.69*opening
 rain.visible=opening>.07 and autumn>.65 and winter<.87
 if rain.visible:
  for i in spots.size():
   var s:=spots[i]
   var origin:=Vector3(s.x,.44-fposmod((t-923.)*(.44+float(i%4)*.10)+s.y,.86),s.z)
   rain.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,-.13),origin))
 return opening
