extends Node3D
## 06:09–06:19. «Достаточно, чтобы адресат жил у голубя». В голубятне горит свет:
## под зонтиком лежит «Бедный поэт» Шпицвега. Через его чердачное окно камера попадает на мост.
const PAINT:=Vector3(1.05,1.425,-.803)
const SIZE:=Vector2(.612,.331)
const PANE:=Vector3(.9025,1.4634,-.803)
var picture:ShaderMaterial
var lamp:OmniLight3D
var veil:MeshInstance3D

static func on(w:Node3D,film:Node,t:float)->void:
 var n:=w.get_node_or_null("Pigeonhole") as Node3D
 if not n:
  n=load("res://press/claude/pigeonhole.gd").new()
  w.add_child(n)
  n.setup()
 n.sample(film,t)

func setup()->void:
 name="Pigeonhole"
 var q:=QuadMesh.new()
 q.size=SIZE
 var n:=MeshInstance3D.new()
 n.mesh=q
 picture=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D room : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float lit = 0.0;
uniform float day = 0.0;
void fragment(){
 vec3 c=texture(room,clamp(UV,.003,.997)).rgb;
 float window=smoothstep(.10,.0,length((UV-vec2(.245,.30))*vec2(1.0,.55)));
 vec3 night=c*vec3(.20,.17,.24);
 vec3 warm=c*vec3(1.34,1.14,.90)*(1.15-.35*length(UV-vec2(.62,.62)));
 ALBEDO=mix(night,warm,lit)+vec3(.76,.78,.73)*day*window;
}"""
 picture.shader=sh
 picture.set_shader_parameter("room",load("res://art/claude/bridge/poor_poet.jpg"))
 n.material_override=picture
 add_child(n)
 n.position=PAINT
 # no daylight between the attic and the awning
 var dark:=MeshInstance3D.new()
 var dq:=QuadMesh.new()
 dq.size=Vector2(.72,.50)
 dark.mesh=dq
 var dm:=StandardMaterial3D.new()
 dm.albedo_texture=load("res://press/old_wood_floor.png")
 dm.albedo_color=Color("4a3a33")
 dark.material_override=dm
 add_child(dark)
 dark.position=PAINT+Vector3(0,.035,-.006)
 lamp=OmniLight3D.new()
 lamp.light_color=Color("ffc58a")
 lamp.omni_range=.95
 lamp.light_energy=0.
 add_child(lamp)
 lamp.position=PAINT+Vector3(.10,.10,.22)
 var ball:=SphereMesh.new()
 ball.radius=.06
 ball.height=.12
 veil=MeshInstance3D.new()
 veil.mesh=ball
 var vm:=ShaderMaterial.new()
 var vs:=Shader.new()
 vs.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled;
uniform vec4 colour : source_color = vec4(1.0);
void fragment(){ALBEDO=colour.rgb;ALPHA=colour.a;}"""
 vm.shader=vs
 vm.render_priority=100
 veil.material_override=vm
 add_child(veil)

func sample(film:Node,t:float)->void:
 var back:=t>374.
 var on_:=smoothstep(369.62,369.80,t)*(1.-.5*(smoothstep(369.84,369.88,t)-smoothstep(369.90,369.98,t)))
 var off:=smoothstep(378.0,378.5,t)
 var lit:=on_*(1.-off)
 picture.set_shader_parameter("lit",lit)
 picture.set_shader_parameter("day",smoothstep(370.9,371.6,t) if not back else 0.)
 lamp.light_energy=.30*lit
 lamp.visible=lit>.003
 var from:Vector3=film.eye.position
 var aim:Vector3=from-film.eye.basis.z*4.
 var f:float=film.eye.fov
 var white:=0.
 if not back and t>369.55:
  var a:=smoothstep(369.55,370.62,t)
  var b:=smoothstep(370.72,371.60,t)
  b=b*b
  var p:=from.lerp(Vector3(1.03,1.452,.40),a).lerp(PANE+Vector3(.004,-.002,.062),b)
  var q:=aim.lerp(PAINT,a).lerp(PANE,b)
  film.frame(p,q,lerpf(lerpf(f,44.,a),30.,b),0.)
  film.eye.global_position=film.cutaways[8].global_transform*p
  white=smoothstep(371.38,371.60,t)
 elif back and t<379.1:
  var c:=1.-smoothstep(377.06,379.0,t)
  film.frame(from.lerp(Vector3(1.04,1.447,-.30),c),aim.lerp(PAINT,smoothstep(.0,.75,c)),lerpf(f,52.,c),0.)
  film.eye.global_position=film.cutaways[8].global_transform*from.lerp(Vector3(1.04,1.447,-.30),c)
  white=-(1.-smoothstep(377.06,377.34,t))
 veil.visible=absf(white)>.002
 veil.global_position=film.eye.global_position
 veil.material_override.set_shader_parameter("colour",Color(.765,.776,.733,white) if white>0. else Color(.035,.035,.05,-white))
