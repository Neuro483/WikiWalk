extends Node3D
## Exclusive to the spherical exporter. A physical pleated camera bellows
## hides the stage change; its open mouth is aligned with the photographed arch.
const START:=548.14
const CUT:=549.99
const EXIT:=551.12
const FABRIC=preload("res://art/surface914/fabric.jpg")
const SPATIAL=r"""
shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled,depth_draw_never;
uniform sampler2D fabric : source_color, filter_linear_mipmap,repeat_enable;
uniform float angle_start=2.65;
uniform float cloth_weight=0.0;
varying float axial;
varying float ridge;
void vertex() {
 float phi=TAU*UV.x;
 float tr=mix(angle_start,PI,UV.y);
 float fold=cos(phi*12.0+.45*sin(tr*5.0));
 float shell=(.57+.034*fold)*(1.0+.18*sin(tr));
 VERTEX=vec3(sin(phi)*sin(tr),cos(phi)*sin(tr),-cos(tr))*shell;
 axial=UV.y;
 ridge=fold;
}
void fragment(){
 vec3 grain=texture(fabric,UV*vec2(12.,5.)).rgb;
 float trim=1.-smoothstep(.0,.014,axial);
 vec3 umber=vec3(.122,.091,.101)+vec3(.16,.103,.071)*trim;
 ALBEDO=umber*(.62+.38*ridge)*(.51+.49*grain);
 ALPHA=cloth_weight;
}
"""
var silk:ShaderMaterial
var shell:MeshInstance3D
var glass:MeshInstance3D
var rim:MeshInstance3D
var grain:StandardMaterial3D
var developed:StandardMaterial3D

func _ready()->void:
 silk=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code=SPATIAL
 silk.shader=shader
 silk.set_shader_parameter("fabric",FABRIC)
 var build:=SurfaceTool.new()
 build.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 17:
  for i in 96:
   for q in [Vector2(i,j),Vector2(i+1,j),Vector2(i+1,j+1),Vector2(i,j),Vector2(i+1,j+1),Vector2(i,j+1)]:
    build.set_uv(q/Vector2(96.,17.))
    build.set_normal(Vector3.FORWARD)
    build.add_vertex(Vector3(q.x/96.-.5,q.y/17.-.5,0.))
 shell=MeshInstance3D.new()
 shell.mesh=build.commit()
 shell.material_override=silk
 shell.custom_aabb=AABB(Vector3(-1,-1,-1),Vector3(2,2,2))
 shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(shell)
 glass=MeshInstance3D.new()
 glass.mesh=QuadMesh.new()
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 rim=MeshInstance3D.new()
 rim.mesh=QuadMesh.new()
 rim.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 grain=StandardMaterial3D.new()
 grain.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 grain.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 grain.albedo_color=Color("645751")
 rim.material_override=grain
 developed=StandardMaterial3D.new()
 developed.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 developed.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 developed.albedo_texture=preload("res://press/nad0.jpg")
 developed.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 developed.render_priority=1
 glass.material_override=developed
 add_child(rim)
 add_child(glass)
 hide()

func sample(t:float,camera:Transform3D)->float:
 visible=t>=START and t<EXIT
 if not visible:return 0.
 global_transform=camera
 var close:=smoothstep(548.98,549.90,t)
 var open:=smoothstep(550.11,551.12,t)
 var iris:=lerpf(2.65,.438,close)
 iris=lerpf(iris,3.126,open)
 var shade:=smoothstep(549.29,549.82,t)*(1.-smoothstep(550.15,551.12,t))
 silk.set_shader_parameter("angle_start",iris)
 silk.set_shader_parameter("cloth_weight",smoothstep(549.02,549.73,t)*(1.-smoothstep(550.66,551.12,t)))
 var intake:=smoothstep(548.23,549.94,t)
 var distance:=lerpf(2.75,1.30,intake)
 var height:=lerpf(.88,1.21,intake)
 var aspect:float=float(developed.albedo_texture.get_width())/developed.albedo_texture.get_height()
 var opacity:=smoothstep(548.14,548.69,t)*(1.-smoothstep(550.03,550.51,t))
 rim.position=Vector3(0.,.045,-distance-.017)
 rim.mesh.size=Vector2(height*aspect,height)+Vector2(.025,.025)
 glass.position=Vector3(0.,.045,-distance)
 glass.mesh.size=Vector2(height*aspect,height)
 grain.albedo_color=Color(.44,.36,.28,.53*opacity)
 developed.albedo_color=Color(.76+.23*intake,.72+.26*intake,.66+.26*intake,opacity)
 return shade
