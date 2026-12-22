extends Node3D
## 06:11,6–06:17. «Необходимо предварительно обменяться голубями». Обмен проходит как положено:
## ночь, туман, мост, белая черта и два голубя, которые идут друг другу навстречу.
const T0:=371.62
const T1:=377.06
const DIR:="res://art/claude/bridge/"
const LINE:=-2.72
var env:Environment
var kit:Node3D
var birds:Array[Dictionary]=[]
var goose:MeshInstance3D
var goose_ink:ShaderMaterial
var veil:ShaderMaterial
var tails:Array[MeshInstance3D]=[]

static func preheat()->void:
 for f in ["bridge_night.jpg","sector_sign.webp","trabant.webp","border_strip.jpg","border_line.jpg","poor_poet.jpg"]:
  ResourceLoader.load_threaded_request(DIR+f)

func setup()->void:
 name="PigeonBridge"
 env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("101a2c")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("7f9cc0")
 env.ambient_light_energy=.42
 env.fog_enabled=true
 env.fog_light_color=Color("58777f")
 env.fog_density=.085
 env.fog_sky_affect=0.
 load("res://press/claude/panorama.gd").build(self,load(DIR+"bridge_night.jpg"),Vector3.ZERO,60.,{lens=Vector3(0,1.55,0)},true)
 kit=load("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 # the headlights of the other side stand behind whoever is coming to us
 _beam(Vector3(-9.,180.,0.),"ffe2ae",1.25)
 _beam(Vector3(-16.,12.,0.),"9fc0d8",.55)
 _border()
 _car()
 _bird(Color("e9edf2"),1.18)
 _bird(Color("8b8791"),1.26)
 goose=_card("res://press/postal7/goose-bottle.png",.92,Color("7c94a4"))
 goose_ink=goose.material_override
 var ball:=SphereMesh.new()
 ball.radius=.30
 ball.height=.60
 veil=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled;
uniform vec4 colour : source_color = vec4(1.0);
void fragment(){ALBEDO=colour.rgb;ALPHA=colour.a;}"""
 veil.shader=sh
 veil.render_priority=100
 var v:=MeshInstance3D.new()
 v.name="Veil"
 v.mesh=ball
 v.material_override=veil
 add_child(v)

func _beam(turn:Vector3,color:String,power:float)->void:
 var d:=DirectionalLight3D.new()
 d.light_color=Color(color)
 d.light_energy=power
 add_child(d)
 d.rotation_degrees=turn

func _card(path:String,high:float,tint:Color)->MeshInstance3D:
 var tex:Texture2D=load(path)
 var q:=QuadMesh.new()
 q.size=Vector2(high*tex.get_width()/float(tex.get_height()),high)
 var ink:=ShaderMaterial.new()
 ink.shader=load("res://press/claude/cutout.gdshader")
 ink.set_shader_parameter("picture",tex)
 ink.set_shader_parameter("tint",tint)
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=ink
 n.extra_cull_margin=q.size.x+1.
 add_child(n)
 return n

func _flat(size:Vector2,at:Vector3,code:String,tex:Texture2D=null)->MeshInstance3D:
 var q:=PlaneMesh.new()
 q.size=size
 var m:=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code=code
 m.shader=sh
 if tex:m.set_shader_parameter("picture",tex)
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 n.position=at
 return n

func _border()->void:
 # the painted line and the brass strip that lie across the real Bridge of Unity
 var paint:="""shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
void fragment(){float l=texture(picture,vec2(UV.x*1.6,UV.y)).r;float e=smoothstep(0.0,.06,UV.x)*smoothstep(1.0,.94,UV.x);ALBEDO=vec3(.62,.72,.76)*(.45+.55*l);ALPHA=smoothstep(.30,.62,l)*.85*e;}"""
 _flat(Vector2(3.1,.30),Vector3(0,.012,LINE+.25),paint,load(DIR+"border_line.jpg"))
 var brass:="""shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
void fragment(){ALBEDO=texture(picture,UV).rgb*vec3(.86,.92,.98);}"""
 _flat(Vector2(2.05,.192),Vector3(-.05,.014,LINE),brass,load(DIR+"border_strip.jpg"))
 var board:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(1.36,1.15)
 board.mesh=q
 var m:=StandardMaterial3D.new()
 m.albedo_texture=load(DIR+"sector_sign.webp")
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color=Color("7f94a2")
 board.material_override=m
 add_child(board)
 board.position=Vector3(1.86,1.72,LINE-.45)
 board.rotation.y=-.34
 var wood:=StandardMaterial3D.new()
 wood.albedo_texture=load("res://press/plank_flooring_04.png")
 wood.albedo_color=Color("27384a")
 wood.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for s in [-1.,1.]:
  var post:=MeshInstance3D.new()
  var b:=BoxMesh.new()
  b.size=Vector3(.075,1.24,.05)
  post.mesh=b
  post.material_override=wood
  board.add_child(post)
  post.position=Vector3(s*.642,-1.12,-.03)

func _car()->void:
 var car:=_card(DIR+"trabant.webp",1.42,Color("9fb0b2"))
 car.position=Vector3(-.62,.70,-12.2)
 (car.material_override as ShaderMaterial).set_shader_parameter("pivot",car.position)
 var glow:="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform float power = 1.0;
void fragment(){float r=length((UV-vec2(.5))*2.0);ALBEDO=vec3(1.0,.16,.08)*(exp(-r*r*18.0)*1.4+exp(-r*4.2)*.40)*power*smoothstep(1.0,.7,r);}"""
 for x in [-.02,1.17]:
  var lamp:=_flat(Vector2(1.5,1.5),car.position+Vector3(x,-.13,.12),glow)
  lamp.rotation.x=PI/2.
  tails.append(lamp)

func _bird(tone:Color,high:float)->void:
 var b:Node3D=kit.cast("cast914/bird",Vector3.ZERO,high,0.)
 load("res://press/pigeon_finish.gd").apply(b)
 for n in b.find_children("*","MeshInstance3D",true,false):
  for j in n.mesh.get_surface_count():
   var s:=n.get_active_material(j) as StandardMaterial3D
   if s:
    s=s.duplicate()
    s.albedo_color=tone
    n.set_surface_override_material(j,s)
 var rig:Skeleton3D
 for r in b.find_children("*","Skeleton3D",true,false):rig=r
 var bones:={}
 var bind:={}
 for k in ["leg_root.L","leg_root.R","leg_tip.L","leg_tip.R","foot.L","foot.R","head","body","wing_root.L","wing_root.R"]:
  bones[k]=rig.find_bone(k)
  bind[k]=rig.get_bone_pose_rotation(bones[k])
 bind["head_at"]=rig.get_bone_pose_position(bones["head"])
 var shade:=_flat(Vector2(high*.46,high*1.9),Vector3.ZERO,"""shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled;
void fragment(){vec2 p=vec2((UV.x-.5)*2.0,UV.y);float w=.45+.55*p.y;float e=smoothstep(1.0,.25,abs(p.x)/w)*smoothstep(1.0,.25,p.y)*smoothstep(0.0,.10,p.y);ALBEDO=mix(vec3(1.0),vec3(.20,.24,.34),e*.85);}""")
 birds.append({node=b,rig=rig,bones=bones,bind=bind,shade=shade,high=high})

func _place(b:Dictionary,at:Vector3,yaw:float,far:float,walking:float,nod:float,look:float)->void:
 var node:Node3D=b.node
 var rig:Skeleton3D=b.rig
 var bones:Dictionary=b.bones
 var bind:Dictionary=b.bind
 # two steps to a stride of 0.62 of its height; the head waits in the air while the body goes on
 var c:=far/(.62*float(b.high))*TAU
 node.position=at+Vector3(0,.022*absf(sin(c))*walking,0)
 node.rotation=Vector3(0,yaw,.045*sin(c)*walking)
 for side in ["L","R"]:
  var s:=sin(c+(0. if side=="L" else PI))
  var lift:=maxf(0.,cos(c+(0. if side=="L" else PI)))
  rig.set_bone_pose_rotation(bones["leg_root."+side],bind["leg_root."+side]*Quaternion(Vector3.RIGHT,.55*s*walking))
  rig.set_bone_pose_rotation(bones["leg_tip."+side],bind["leg_tip."+side]*Quaternion(Vector3.RIGHT,-.75*lift*walking))
  rig.set_bone_pose_rotation(bones["wing_root."+side],bind["wing_root."+side]*Quaternion(Vector3.FORWARD,.86 if side=="L" else -.86))
 var u:=fposmod(c/PI,1.)
 var thrust:=(smoothstep(0.,.22,u)-u)*walking
 rig.set_bone_pose_position(bones["head"],bind["head_at"]+Vector3(0,.034*thrust,.0))
 rig.set_bone_pose_rotation(bones["head"],bind["head"]*Quaternion(Vector3.UP,look)*Quaternion(Vector3.RIGHT,nod))
 var shade:MeshInstance3D=b.shade
 shade.position=Vector3(at.x,.018,at.z+.62*float(b.high))

func _run(keys:Array,t:float)->float:
 for i in keys.size()-1:
  var a:Array=keys[i]
  var b:Array=keys[i+1]
  if t<=float(b[0]):
   var u:=clampf((t-float(a[0]))/(float(b[0])-float(a[0])),0.,1.)
   return lerpf(a[1],b[1],u*u*(3.-2.*u) if bool(b[2]) else u)
 return keys[-1][1]

func sample(film:Node,t:float)->void:
 var u:=clampf((t-T0)/(T1-T0),0.,1.)
 var eye:=Vector3(.10,1.44,.62).lerp(Vector3(-.10,1.24,.22),u*u*(3.-2.*u))
 film.frame(eye,Vector3(.20,1.12,-4.0).lerp(Vector3(.12,.92,-3.6),u),lerpf(56.,47.,u),.006*sin(t*1.1))
 eye=film.eye.global_position
 # ours goes away, theirs comes home; at «обменяться» both step over the line at once
 var a:=_run([[371.0,-10.6,false],[374.70,-3.62,false],[375.05,-3.45,true],[375.66,-3.45,false],[376.05,-2.70,true],[377.10,-.02,false]],t)
 var b:=_run([[371.0,2.75,false],[374.55,-1.75,false],[374.95,-1.95,true],[375.66,-1.95,false],[376.05,-2.75,true],[377.10,-5.2,false]],t)
 var pause:=smoothstep(374.65,375.0,t)*(1.-smoothstep(375.62,375.85,t))
 var nod:=sin(PI*clampf((t-375.08)/.42,0.,1.))
 var near:=smoothstep(376.2,377.0,t)
 _place(birds[0],Vector3(lerpf(-.56,-.14,near),0,a),0.+.10*pause,a+20.,1.-pause,-.42*nod,.30*pause)
 _place(birds[1],Vector3(.66,0,b),PI+.08*pause,20.-b,1.-pause,-.42*sin(PI*clampf((t-375.24)/.42,0.,1.)),.30*pause)
 # a third party crosses without papers
 var g:=(t-373.35)/1.75
 goose.visible=g>-.05 and g<1.1
 var hop:=absf(sin(t*17.))
 goose.position=Vector3(lerpf(2.75,-2.9,g),.45+.05*hop,-6.9-.5*g)
 goose.rotation.z=.09*sin(t*17.)
 goose_ink.set_shader_parameter("pivot",goose.position)
 var stop:=.55+.45*smoothstep(372.2,372.35,t)*(1.-smoothstep(376.3,376.5,t))
 for l in tails:l.material_override.set_shader_parameter("power",stop)
 var v:=get_node("Veil") as MeshInstance3D
 v.global_position=eye
 var pale:=1.-smoothstep(T0,T0+.95,t)
 var dark:=smoothstep(376.84,377.04,t)
 v.visible=pale>.002 or dark>.002
 var tint:=Color("c3c6bb").lerp(Color("58777f"),smoothstep(T0,T0+.55,t))
 tint.a=pale
 if dark>.002:tint=Color(.035,.035,.05,dark)
 veil.set_shader_parameter("colour",tint)
