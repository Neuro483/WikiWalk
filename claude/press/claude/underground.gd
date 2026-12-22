extends Node3D
## 11:21–11:52. Коридор подпольного объединения. Кто чем занят, видно по нишам: каждый загорается
## на своём слове. Лои Фуллер танцует на «культурных мероприятиях», Надар снимает, телефонистка
## держит связь, Ирма Веп проникает, Стрига с Нотр-Дама изучает историю архитектуры.
const DIR:="res://art/claude/ux/"
const DANCE:=Vector3(-.55,.03,-5.6)
var kit:Node3D
var nadar:Dictionary
var operator:Dictionary
var stryge:Dictionary
var vep:Dictionary
var dance:MeshInstance3D
var dance_ink:ShaderMaterial
var dance_light:OmniLight3D
var floor_glow:ShaderMaterial
var flash:OmniLight3D
var burst:ShaderMaterial
var beam:SpotLight3D
var spot_ink:ShaderMaterial
var plan:MeshInstance3D
var plan_ink:ShaderMaterial
var worker:MeshInstance3D
var worker_ink:ShaderMaterial
var bulbs:Array[ShaderMaterial]=[]

func _lamp(at:Vector3,color:String,reach:float,power:=0.)->OmniLight3D:
 var l:=OmniLight3D.new()
 l.light_color=Color(color)
 l.omni_range=reach
 l.light_energy=power
 add_child(l)
 l.position=at
 return l

func _figure(pic:String,at:Vector3,high:float,lamp_at:Vector3,color:String)->Dictionary:
 var tex:Texture2D=load(DIR+pic)
 var q:=QuadMesh.new()
 q.size=Vector2(high*tex.get_width()/float(tex.get_height()),high)
 var ink:=ShaderMaterial.new()
 ink.shader=preload("res://press/claude/cutout.gdshader")
 ink.set_shader_parameter("picture",tex)
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=ink
 n.extra_cull_margin=q.size.x+1.
 add_child(n)
 n.position=at+Vector3(0,high*.5,0)
 ink.set_shader_parameter("pivot",n.position)
 return {node=n,ink=ink,at=n.position,lamp=_lamp(lamp_at,color,2.6)}

func _light(who:Dictionary,on_:float,dark:Color,lit:Color,power:float)->void:
 (who.ink as ShaderMaterial).set_shader_parameter("tint",dark.lerp(lit,on_))
 (who.lamp as OmniLight3D).light_energy=power*on_
 (who.lamp as OmniLight3D).visible=power*on_>.004

func _glow_quad(size:float,at:Vector3,code:String)->ShaderMaterial:
 var q:=QuadMesh.new()
 q.size=Vector2(size,size)
 var m:=ShaderMaterial.new()
 var s:=Shader.new()
 s.code=code
 m.shader=s
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=m
 add_child(n)
 n.position=at
 return m

func setup()->void:
 name="Underground"
 kit=load("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 # the lamps on the pillars are finally strong enough to see the masonry by
 for z in [6.2,2.1,-1.9,-5.9,-9.9]:
  _lamp(Vector3(1.55,2.35,z),"ffb878",5.4,.62)
  _lamp(Vector3(-1.75,2.35,z-2.),"ffb878",5.0,.42)
 kit.cast("Crate_Wooden",Vector3(2.35,.03,-4.95),.46,.3)
 nadar=_figure("nadar.webp",Vector3(2.12,.03,-4.86),1.30,Vector3(1.55,1.9,-4.3),"ffd9a8")
 operator=_figure("operator.webp",Vector3(2.28,1.02,-.95),.82,Vector3(1.75,1.95,-.55),"ffcf96")
 stryge=_figure("stryge.webp",Vector3(2.30,1.02,-2.55),.98,Vector3(1.70,2.0,-2.15),"cfe0ff")
 vep=_figure("vep.webp",Vector3(2.6,.03,-4.1),1.68,Vector3(0,9,0),"ffffff")
 # the far wall: the passage goes on inside the photograph taken here in 1861
 var deep:=MeshInstance3D.new()
 var dq:=QuadMesh.new()
 dq.size=Vector2(2.86,3.57)
 deep.mesh=dq
 var dm:=StandardMaterial3D.new()
 dm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 dm.albedo_texture=load("res://press/nad0.jpg")
 dm.albedo_color=Color("8a7560")
 deep.material_override=dm
 add_child(deep)
 deep.position=Vector3(0,1.80,-12.02)
 _lamp(Vector3(0,2.6,-10.9),"ffcf96",4.2,.7)
 # Loie Fuller, nine photographs in one breath
 dance=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(4.24,3.48)
 dance.mesh=q
 dance_ink=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, world_vertex_coords, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D dance : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 pivot = vec3(0.0);
uniform float clock = 0.0;
uniform float power = 0.0;
varying float side;
void vertex(){
 vec3 d=CAMERA_POSITION_WORLD-pivot;
 float a=atan(d.x,d.z);
 vec3 p=VERTEX-pivot;
 VERTEX=pivot+vec3(cos(a)*p.x+sin(a)*p.z,p.y,cos(a)*p.z-sin(a)*p.x);
}
vec4 pose(float n,vec2 uv){
 n=mod(n,18.0);
 float m=n<9.0?n:17.0-n; // there and back again, the other way round
 vec2 p=vec2(n<9.0?uv.x:1.0-uv.x,uv.y);
 vec2 c=vec2(mod(m,4.0),floor(m/4.0));
 return texture(dance,(c+clamp(p,vec2(.004),vec2(.996)))/vec2(4.0,3.0));
}
vec3 gel(float h){return clamp(vec3(.62+.55*sin(h),.52+.45*sin(h+2.2),.66+.50*sin(h+4.1)),0.0,1.3);}
void fragment(){
 float f=clock*7.0;
 float k=floor(f);
 float u=smoothstep(.45,1.0,fract(f));
 vec2 uv=UV+vec2(.010*sin(clock*5.0+UV.y*7.0),.006*sin(clock*6.1+UV.x*9.0));
 vec4 a=pose(k,uv);
 vec4 b=pose(k+1.0,uv);
 vec3 tint=gel(clock*1.35+UV.y*2.4+UV.x*1.1);
 vec3 ca=vec3(pow(a.r,1.5))*a.a;
 vec3 cb=vec3(pow(b.r,1.5))*b.a;
 float al=mix(a.a,b.a,u);
 vec3 c=mix(ca,cb,u)*tint*1.75/max(al,.02);
 ALBEDO=c;
 ALPHA=al*power;
}"""
 dance_ink.shader=sh
 dance_ink.set_shader_parameter("dance",load(DIR+"serpentine.webp"))
 dance.material_override=dance_ink
 dance.extra_cull_margin=5.
 add_child(dance)
 dance.position=DANCE+Vector3(0,1.70,0)
 dance_ink.set_shader_parameter("pivot",dance.position)
 dance_light=_lamp(DANCE+Vector3(.2,1.5,.7),"ffffff",7.5)
 flash=_lamp(Vector3(1.45,1.55,-4.3),"f4f7ff",11.)
 burst=_glow_quad(2.8,Vector3(1.62,1.42,-4.45),"""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform float power = 0.0;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){vec2 p=(UV-vec2(.5))*2.0;float r=length(p);float s=exp(-abs(p.x)*26.0)*exp(-abs(p.y)*3.6)+exp(-abs(p.y)*26.0)*exp(-abs(p.x)*3.6);ALBEDO=vec3(.95,.97,1.0)*(exp(-r*r*16.0)*1.8+s)*power*smoothstep(1.0,.6,r);}""")
 # the watchman's torch, which finds what it was not looking for
 beam=SpotLight3D.new()
 beam.light_color=Color("fff0cf")
 beam.spot_range=13.
 beam.spot_angle=13.
 add_child(beam)
 spot_ink=_glow_quad(2.5,Vector3.ZERO,"""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform float power = 0.0;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){float r=length((UV-vec2(.5))*2.0);ALBEDO=vec3(1.0,.90,.68)*(.20*smoothstep(1.0,.62,r)+.08*smoothstep(.86,.78,r))*power;}""")
 # the drawing that rolls down from the shelf belongs to the next building of the film
 plan=MeshInstance3D.new()
 var pq:=QuadMesh.new()
 pq.size=Vector2(1.,1.)
 plan.mesh=pq
 plan_ink=ShaderMaterial.new()
 var ps:=Shader.new()
 ps.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float open = 0.0;
uniform float lit = 0.0;
void fragment(){
 float y=UV.y*1.04;
 if(y>open+.035)discard;
 vec3 c=texture(sheet,vec2(UV.x,clamp(UV.y,.003,.997))).rgb*vec3(1.0,.93,.80);
 float curl=smoothstep(open-.05,open+.035,y);
 c*=1.0-.55*curl+.35*smoothstep(.55,.75,curl);
 ALBEDO=c*mix(.10,.80,lit);
}"""
 plan_ink.shader=ps
 if ResourceLoader.exists(DIR+"pantheon_section.jpg"):plan_ink.set_shader_parameter("sheet",load(DIR+"pantheon_section.jpg"))
 plan.material_override=plan_ink
 add_child(plan)
 plan.scale=Vector3(1.92,1.33,1.)
 plan.position=Vector3(2.93,1.78,-2.75)
 plan.rotation.y=-PI*.5
 # and somebody is already repairing something
 worker=MeshInstance3D.new()
 var wq:=QuadMesh.new()
 wq.size=Vector2(2.2,2.2)
 worker.mesh=wq
 worker_ink=ShaderMaterial.new()
 worker_ink.shader=load("res://press/claude/shadow_man.gdshader")
 worker_ink.set_shader_parameter("sheet",load("res://art/claude/muybridge/shadows.png"))
 worker_ink.set_shader_parameter("row_",1.)
 worker.material_override=worker_ink
 add_child(worker)
 worker.position=Vector3(2.90,1.62,-1.35)
 worker.rotation.y=-PI*.5

func sample(t:float)->void:
 visible=t>=681. and t<712.88
 if not visible:return
 var dark:=Color(.10,.095,.12)
 # «фотографии» — Nadar's magnesium
 var shot:=t-701.78
 var power:=0. if shot<0. else exp(-shot*7.)*smoothstep(0.,.03,shot)
 flash.light_energy=9.*power
 flash.visible=power>.003
 burst.set_shader_parameter("power",power*1.5)
 _light(nadar,smoothstep(701.76,701.80,t)*(.45+.55*exp(-maxf(0.,shot)*3.)),dark*1.4,Color(1.15,1.08,.98),.85)
 # «культурных мероприятий» … «организации представлений»
 var show:=smoothstep(691.9,692.7,t)*(1.-smoothstep(703.7,704.4,t))
 show*=.62+.38*maxf(1.-smoothstep(697.2,698.4,t),smoothstep(702.2,702.7,t))
 dance.visible=show>.002
 dance_ink.set_shader_parameter("clock",t)
 dance_ink.set_shader_parameter("power",show)
 var h:=t*1.35+1.8
 dance_light.light_color=Color(clampf(.62+.55*sin(h),0.,1.),clampf(.52+.45*sin(h+2.2),0.,1.),clampf(.66+.50*sin(h+4.1),0.,1.))
 dance_light.light_energy=2.3*show*(.9+.1*sin(t*21.))
 dance_light.visible=show>.002
 # «обеспечения связи»
 var call:=smoothstep(703.62,703.80,t)*(1.-.35*smoothstep(705.6,706.4,t))
 _light(operator,call,dark,Color(1.12,1.04,.94),.95)
 operator.node.rotation.z=.018*sin(t*2.6)*call
 # «проникновения на территорию охраняемых объектов»
 var go:=clampf((t-704.42)/2.5,0.,1.)
 var held:=smoothstep(705.02,705.10,t)*(1.-smoothstep(705.66,705.74,t))
 var walk:=clampf(t-704.42,0.,.64)+clampf(t-705.70,0.,1.5)*1.25
 var x:=2.62-1.95*walk
 vep.node.visible=t>=704.40 and x>-3.1
 var step:=absf(sin(walk*9.5))
 vep.node.position=Vector3(x,.03+.84+.05*step,-4.15+.10*walk)
 vep.node.rotation.z=.07*sin(walk*9.5)*(1.-held)
 (vep.ink as ShaderMaterial).set_shader_parameter("pivot",vep.node.position)
 var found:=smoothstep(704.98,705.06,t)*(1.-smoothstep(705.62,705.74,t))
 (vep.ink as ShaderMaterial).set_shader_parameter("tint",Color(.42,.40,.50).lerp(Color(1.7,1.55,1.3),found))
 var look:=Vector3(lerpf(-2.6,1.38,smoothstep(704.45,705.04,t)),1.05+.25*sin(t*2.2)*(1.-held),-4.3).lerp(Vector3(2.9,2.4,-5.2),smoothstep(705.62,706.15,t))
 var torch:=smoothstep(704.40,704.52,t)*(1.-smoothstep(706.0,706.3,t))
 beam.position=Vector3(-1.9,1.75,1.4)
 beam.look_at_from_position(beam.position,look)
 beam.light_energy=5.5*torch
 beam.visible=torch>.002
 spot_ink.set_shader_parameter("power",torch*(.55+.45*found))
 _spot_node().position=look+Vector3(0,0,.12)
 # «изучения истории архитектуры»
 var study:=smoothstep(706.24,706.42,t)
 _light(stryge,study,dark,Color(1.10,1.12,1.18),1.05)
 stryge.node.rotation.z=.03*sin((t-706.3)*2.4)*study
 plan.visible=study>.01 and ResourceLoader.exists(DIR+"pantheon_section.jpg")
 plan_ink.set_shader_parameter("open",smoothstep(706.35,707.5,t)*1.04)
 plan_ink.set_shader_parameter("lit",study)
 # «проведения реставрационных работ»
 var work:=smoothstep(707.62,707.95,t)
 worker.visible=work>.01
 worker_ink.set_shader_parameter("frame_",fposmod(floorf(t*9.),8.))
 worker_ink.set_shader_parameter("amount",.86*work)

var _spot:MeshInstance3D
func _spot_node()->MeshInstance3D:
 if not _spot:
  for n in get_children():
   if n is MeshInstance3D and n.material_override==spot_ink:_spot=n
 return _spot
