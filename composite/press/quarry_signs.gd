extends RefCounted
const REGISTER:=preload("res://art/quiet_type/quarry-register.png")
const TYPE:=preload("res://press/type_roles.gd")

static func print_on(parent:Node3D,p:Vector3,yaw:float,d:Vector2,ink:Texture2D)->void:
 var stencil:=MeshInstance3D.new()
 var mesh:=QuadMesh.new()
 mesh.size=d
 stencil.mesh=mesh
 stencil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var material:=StandardMaterial3D.new()
 material.albedo_texture=ink
 material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 material.alpha_scissor_threshold=.43
 material.roughness=1.
 material.albedo_color=Color("ddcdbc")
 stencil.material_override=material
 parent.add_child(stencil)
 stencil.position=p
 stencil.rotation.y=yaw

static func install(w:Node3D,quarry:Node3D)->void:
 var panel:=Node3D.new()
 panel.name="QuarryServiceSigns"
 quarry.add_child(panel)
 # Right face is a maintenance mark on stone. The shallow lintel chisel
 # plane under the paint hides small profile errors from the old uneven mesh.
 var cut:=TYPE.part(w,panel,Vector3(2.580,2.32,2.31),Vector3(.058,.367,.817),"9e8d77","stone")
 cut.rotation.x=.021
 print_on(panel,Vector3(2.548,2.323,2.31),-PI*.5,Vector2(.733,.35),REGISTER)
