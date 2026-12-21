extends Node3D
## A small, dim submerged CRT; the screen is a sourced still and there is no new light.
const AQUARIUM_STILL=preload("res://art/xp_sh2/xp_plus_aquarium.jpg")
var glass:StandardMaterial3D

func install(sea:Node3D) -> void:
 sea.add_child(self)
 name="AquariumCRTSubmerged"
 scale=Vector3.ONE*.77
 box(Vector3(0,0,-.26),Vector3(.66,.53,.51),"133044")
 box(Vector3(0,0,-.047),Vector3(.73,.58,.106),"203446")
 box(Vector3(0,0,.014),Vector3(.643,.492,.032),"12222f")
 box(Vector3(.295,-.248,.021),Vector3(.043,.024,.016),"506365")
 for j in 3:
  box(Vector3(.334,-.15+.062*j,-.23),Vector3(.013,.023,.24),"213748")
 var q:=QuadMesh.new()
 q.size=Vector2(.618,.4635)
 var n:=MeshInstance3D.new()
 n.mesh=q
 glass=StandardMaterial3D.new()
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glass.albedo_texture=AQUARIUM_STILL
 glass.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 n.material_override=glass
 n.position.z=.036
 add_child(n)
 hide()

func sample(t:float) -> void:
 visible=t>=16.14 and t<17.05
 if not visible:return
 var drop:=t-16.14
 var power:=smoothstep(16.15,16.31,t)*(1.-smoothstep(16.65,16.98,t))
 # The dense cabinet actually falls, but not as fast as the viewer.
 # Let it leave outward while the existing murk hides it; no pop or camera chase.
 position=Vector3(1.71+.42*drop,-2.52-2.28*drop-.48*drop*drop,-5.06+.12*drop)
 rotation=Vector3(-.26-.26*drop,-.35+.10*power,.215+.43*drop)
 glass.albedo_color=Color("192936").lerp(Color("a1bac3"),power)

func box(p:Vector3,d:Vector3,c:String) -> void:
 var m:=BoxMesh.new()
 m.size=d
 var n:=MeshInstance3D.new()
 n.mesh=m
 var tint:=StandardMaterial3D.new()
 tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 tint.albedo_color=Color(c)
 n.material_override=tint
 add_child(n)
 n.position=p
