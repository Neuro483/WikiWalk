extends Node3D
# The authentic dictionary excerpt feeds out of a brass-edged press; no camera attachment.
const SOURCE:=preload("res://art/word.png")
const SURFACES:=preload("res://art/surface914/surfaces.gd")
const SIZE:=Vector2(2.44,.957)
var leaf:MeshInstance3D
var world:Node3D

func part(p:Vector3,s:Vector3,c:String,role:String)->MeshInstance3D:
 var item:MeshInstance3D=world.part(self,p,s,c)
 item.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 SURFACES.apply(item.material_override,role,1.08)
 return item

func install(w:Node3D)->void:
 world=w
 position=Vector3(-1.60,1.95,-2.16)
 rotation.y=.17
 name="HughesDictionaryPaperFeed"
 for side in [-1,1]:
  part(Vector3(1.17*side,-.96,-.09),Vector3(.17,1.96,.29),"715849","wood")
  part(Vector3(1.17*side,-1.89,-.06),Vector3(.35,.10,.46),"5e4750","wood")
 part(Vector3(0,-.55,-.15),Vector3(2.50,1.12,.15),"5c474b","wood")
 part(Vector3(0,.01,-.14),Vector3(2.63,.068,.37),"9d784d","metal")
 var roller:MeshInstance3D=part(Vector3(0,.026,.057),Vector3.ONE,"ac855d","metal")
 var drum:=CylinderMesh.new()
 drum.top_radius=.033
 drum.bottom_radius=.033
 drum.height=2.55
 drum.radial_segments=10
 roller.mesh=drum
 roller.rotation.z=PI*.5
 for side in [-1,1]:
  part(Vector3(1.247*side,.018,.023),Vector3(.09,.128,.21),"795d4a","metal")
 leaf=MeshInstance3D.new()
 var page:=QuadMesh.new()
 page.size=SIZE
 page.center_offset.y=-SIZE.y*.5
 leaf.mesh=page
 add_child(leaf)
 var material:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D printed_face : source_color, filter_nearest_mipmap;
uniform float paid_out = 0.0;
void fragment() {
 if (UV.y >= paid_out) discard;
 vec3 paper = vec3(.79,.74,.62);
 if (FRONT_FACING) {
  vec4 source = texture(printed_face, UV);
  ALBEDO = mix(paper, source.rgb * paper, source.a);
 } else {
  ALBEDO = paper * .73;
 }
 ROUGHNESS = .92;
}
"""
 material.shader=shader
 material.set_shader_parameter("printed_face",SOURCE)
 leaf.material_override=material
 var stamp:=part(Vector3(0,-1.082,.031),Vector3(1.46,.133,.035),"76664f","metal")
 var source:=Label3D.new()
 stamp.add_child(source)
 source.position.z=.023
 source.text="HUGHES / 1903 · Т. I · С. 307"
 source.font_size=40
 source.pixel_size=.0024
 source.modulate=Color("efe2bf")
 source.outline_size=0
 preload("res://press/type_roles.gd").set_text(source,"sign")
 var light:=OmniLight3D.new()
 add_child(light)
 light.position=Vector3(0,.78,.85)
 light.light_color=Color("f7dfb4")
 light.omni_range=2.40
 light.light_energy=.78

func sample(t:float)->void:
 var length:=smoothstep(153.10,153.63,t)*(1.-smoothstep(157.73,158.22,t))
 # Translate the raster, don't stretch it. The material clips only the part still inside the mouth.
 leaf.position=Vector3(0,.034+SIZE.y*length,.038)
 (leaf.material_override as ShaderMaterial).set_shader_parameter("paid_out",length)
