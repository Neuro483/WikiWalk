extends Node3D
## A returned clipping at the rim of the puddle; all glyphs are from the capture.
const NEWSPRINT=preload("res://art/xp_sh2/neely_memoprint.jpg")

func leave_on_stones(alley:Node3D) -> void:
 alley.add_child(self)
 name="NeelysWindowClipping"
 position=Vector3(-1.342,.240,-3.38)
 rotation=Vector3(-.67,.31,.035)
 var mat:=StandardMaterial3D.new()
 mat.albedo_texture=NEWSPRINT
 mat.albedo_color=Color("e0d1bb")
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var q:=QuadMesh.new()
 q.size=Vector2(.575,.607)
 var p:=MeshInstance3D.new()
 p.mesh=q
 p.material_override=mat
 add_child(p)
 var back:=MeshInstance3D.new()
 var stock:=BoxMesh.new()
 stock.size=Vector3(.581,.613,.011)
 back.mesh=stock
 var faded:=StandardMaterial3D.new()
 faded.albedo_color=Color("84735f")
 back.material_override=faded
 add_child(back)
 back.position.z=-.009
 # A loose paving fragment physically braces the soaked clipping.
 var rest:=MeshInstance3D.new()
 var chock:=BoxMesh.new()
 chock.size=Vector3(.191,.096,.178)
 rest.mesh=chock
 var stone:=StandardMaterial3D.new()
 stone.albedo_color=Color("645b53")
 stone.albedo_texture=preload("res://press/stone_floor.png")
 rest.material_override=stone
 add_child(rest)
 rest.position=Vector3(-.14,-.092,-.20)
 rest.global_rotation=Vector3(.04,.31,.05)
