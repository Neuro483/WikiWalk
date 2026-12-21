extends Node3D
const PICTURES=[
 preload("res://art/post914/pony.jpg"),preload("res://art/post914/rail.jpg"),
 preload("res://art/post914/tube.jpg"),preload("res://art/post914/steam.jpg"),
 preload("res://art/post914/air.jpg")]
const CUES=[348.12,348.76,349.70,350.96,351.57]
const SURFACES:=preload("res://art/surface914/surfaces.gd")
var w:Node3D
var image:MeshInstance3D
var shutter:MeshInstance3D
var practical:OmniLight3D
var index:=-1

func block(p:Vector3,s:Vector3,c:String,role:String)->MeshInstance3D:
 var mesh:MeshInstance3D=w.part(self,p,s,c)
 mesh.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 SURFACES.apply(mesh.material_override,role,1.10)
 return mesh

func install(room:Node3D)->void:
 name="PostalRoutePhotographReader"
 room.add_child(self)
 w=room
 position=Vector3(-3.65,2.12,1.44)
 rotation.y=.11
 for s in [-1,1]:
  block(Vector3(.73*s,-1.095,-.066),Vector3(.115,2.16,.177),"65564d","wood")
  block(Vector3(.73*s,-2.043,-.06),Vector3(.26,.16,.51),"726859","stone")
  block(Vector3(.83*s,.012,.014),Vector3(.070,1.12,.245),"8d6a47","metal")
 block(Vector3(0,0,-.116),Vector3(1.72,1.12,.19),"655343","wood")
 block(Vector3(0,0,-.012),Vector3(1.58,1.006,.032),"2e3031","metal")
 block(Vector3(0,.553,.027),Vector3(1.79,.187,.31),"735b46","wood")
 block(Vector3(0,-.536,.032),Vector3(1.79,.105,.26),"8e785c","metal")
 shutter=block(Vector3(0,0,.056),Vector3(1.56,1.013,.028),"726450","metal")
 # The shutter remains inside its wood case. As it lifts, its lower edge
 # travels through the aperture, not past the open top of the mechanism.
 var mask:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""
shader_type spatial;
uniform float open = 0.0;
void fragment() {
 if (UV.y > 1.0-open) discard;
 ALBEDO = vec3(.225,.179,.125) + .034*step(.5, fract(UV.y*14.));
 ROUGHNESS = .76;
}
"""
 mask.shader=shader
 shutter.material_override=mask
 # Only the face of the blind participates in masking; sides belong to the case.
 var blind:=QuadMesh.new()
 blind.size=Vector2(1.566,1.010)
 shutter.mesh=blind
 image=MeshInstance3D.new()
 var page:=QuadMesh.new()
 image.mesh=page
 image.position.z=.029
 add_child(image)
 var material:=StandardMaterial3D.new()
 material.roughness=.92
 material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 image.material_override=material
 practical=OmniLight3D.new()
 add_child(practical)
 practical.position=Vector3(-.25,.39,.61)
 practical.omni_range=1.86
 practical.light_color=Color("f7dbab")
 sample(0.)

func sample(t:float)->void:
 var next:=0
 for i in CUES.size():
  if t>=CUES[i]:next=i
 var open:=smoothstep(348.12,348.28,t)*(1.-smoothstep(352.56,352.75,t))
 for i in range(1,CUES.size()):
  var cusp:float=CUES[i]
  open*=1.-smoothstep(cusp-.08,cusp,t)*(1.-smoothstep(cusp,cusp+.11,t))
 (shutter.material_override as ShaderMaterial).set_shader_parameter("open",open)
 if next!=index:
  index=next
  var tx:Texture2D=PICTURES[index]
  var native:=Vector2(tx.get_size())
  (image.mesh as QuadMesh).size=native*minf(1.52/native.x,.972/native.y)
  (image.material_override as StandardMaterial3D).albedo_texture=tx
  (image.material_override as StandardMaterial3D).emission_texture=tx
  (image.material_override as StandardMaterial3D).emission_enabled=true
  (image.material_override as StandardMaterial3D).emission=Color("d4c7af")
  (image.material_override as StandardMaterial3D).emission_energy_multiplier=.32
 image.visible=open>.001
 practical.light_energy=.34+.31*open
