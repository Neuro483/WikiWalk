extends Node3D
## 14:53–15:44. «Кто-то посчитал необходимым… Кто-то нашёл… Потом другой человек прочитал всё это».
## За доской поднимается амфитеатр редакторов. Сначала на каждое «кто-то» зажигается одна лампа,
## на истории правок их десятки, на «мы привыкли» светится весь зал, и правки летят к статье.
const DIR:="res://art/claude/editors/"
const CUES:=[902.72,908.12,911.62,913.10,921.22]
const BOARD:=Vector3(-1.1,2.25,-1.75)
const CARDS:=150
var seats:Array[Vector3]=[]
var born:PackedFloat32Array=[]
var kind:PackedInt32Array=[]
var mirror:PackedInt32Array=[]
var people:MultiMeshInstance3D
var desks:MultiMeshInstance3D
var glows:MultiMeshInstance3D
var cards:MultiMeshInstance3D
var trips:Array=[]
var washes:Array[OmniLight3D]=[]
var ambient:=Color.WHITE
var energy:=.4
var haze:=Color.WHITE
var thick:=.01
var env:Environment

func _many(mesh:Mesh,skin:Material,count:int,custom:=false)->MultiMeshInstance3D:
 var m:=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.use_custom_data=custom
 m.mesh=mesh
 m.instance_count=count
 var n:=MultiMeshInstance3D.new()
 n.multimesh=m
 n.material_override=skin
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.custom_aabb=AABB(Vector3(-30,-4,-40),Vector3(60,30,60))
 add_child(n)
 return n

func _ink(code:String)->ShaderMaterial:
 var m:=ShaderMaterial.new()
 var s:=Shader.new()
 s.code=code
 m.shader=s
 return m

func setup(w:Node3D)->void:
 name="Editors"
 env=w.env
 ambient=env.ambient_light_color
 energy=env.ambient_light_energy
 haze=env.fog_light_color
 thick=env.fog_density
 var rng:=RandomNumberGenerator.new()
 rng.seed=2001 # the year it all started
 # the tiers behind the board, then both galleries
 for row in 7:
  var many:=13+row
  for i in many:
   var x:=(i-(many-1)*.5)*(1.62+.05*row)
   seats.append(Vector3(x+rng.randf_range(-.12,.12),3.15+1.24*row,-10.4-1.42*row-.028*x*x*.5))
 for side in [-1.,1.]:
  for i in 11:seats.append(Vector3(side*(9.0+.25*sin(i*2.)),3.62,3.4-1.95*i))
 var order:=range(seats.size())
 order.sort_custom(func(a,b):return seats[a].distance_to(Vector3(3.2,4.2,-10.))<seats[b].distance_to(Vector3(3.2,4.2,-10.)))
 born.resize(seats.size())
 var first:=[]
 # five particular somebodies sit where the camera can see them beside the article
 for want in [Vector3(4.2,3.2,-10.6),Vector3(6.,4.4,-12.),Vector3(-6.4,4.4,-12.),Vector3(2.6,4.4,-11.9),Vector3(4.6,5.6,-13.4)]:
  var best:=-1
  for i in seats.size():
   if i in first:continue
   if best<0 or seats[i].distance_to(want)<seats[best].distance_to(want):best=i
  first.append(best)
 var rest:=[]
 for i in seats.size():
  if not i in first:rest.append(i)
 for k in rest.size():
  var j:=rng.randi_range(k,rest.size()-1)
  var o=rest[k]
  rest[k]=rest[j]
  rest[j]=o
 for k in first.size():born[first[k]]=CUES[k]
 for k in rest.size():
  var u:=float(k)/rest.size()
  born[rest[k]]=922.3+10.2*(1.-pow(1.-u,.42)) # one after another, then all at once
 for i in seats.size():
  kind.append(rng.randi()%4)
  mirror.append(rng.randi()%2)
 var wood:=StandardMaterial3D.new()
 wood.albedo_texture=load("res://press/old_wood_floor.png")
 wood.albedo_color=Color("b59a86")
 wood.vertex_color_use_as_albedo=true
 wood.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 wood.uv1_scale=Vector3(1.4,.9,1.)
 var box:=BoxMesh.new()
 box.size=Vector3(1.16,.78,.62)
 desks=_many(box,wood,seats.size())
 var card:=QuadMesh.new()
 card.size=Vector2(1.26,1.26)
 people=_many(card,_ink("""shader_type spatial;
render_mode unshaded, world_vertex_coords, cull_disabled, shadows_disabled;
uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec4 who; // cell, mirror, light, seed
void vertex(){
 who=INSTANCE_CUSTOM;
 vec3 o=MODEL_MATRIX[3].xyz;
 vec3 d=CAMERA_POSITION_WORLD-o;
 float a=atan(d.x,d.z);
 vec3 p=VERTEX-o;
 VERTEX=o+vec3(cos(a)*p.x+sin(a)*p.z,p.y,cos(a)*p.z-sin(a)*p.x);
}
void fragment(){
 float n=floor(who.x*4.0+.5);
 vec2 p=UV;
 if(who.y>.5)p.x=1.0-p.x;
 vec4 c=texture(sheet,(vec2(mod(n,2.0),floor(n/2.0))+clamp(p,vec2(.006),vec2(.994)))*.5);
 if(c.a<.5)discard;
 vec3 dark=c.rgb*vec3(.115,.095,.185);
 vec3 lamp=c.rgb*vec3(1.16,.92,.66)*(1.18-.42*UV.y);
 ALBEDO=mix(dark,lamp,who.z);
}"""),seats.size(),true)
 people.material_override.set_shader_parameter("sheet",load(DIR+"editors.webp"))
 var halo:=QuadMesh.new()
 halo.size=Vector2(2.1,2.1)
 glows=_many(halo,_ink("""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
varying float lit;
void vertex(){lit=INSTANCE_CUSTOM.x;MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){float r=length((UV-vec2(.5))*2.0);ALBEDO=vec3(1.0,.66,.30)*(exp(-r*r*70.0)*1.5+exp(-r*r*5.5)*.20)*lit*smoothstep(1.0,.7,r);}"""),seats.size(),true)
 # every correction is a card that flies down to the article
 var slip:=QuadMesh.new()
 slip.size=Vector2(.30,.19)
 cards=_many(slip,_ink("""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
void fragment(){
 float line=step(.62,fract(UV.y*6.0))*step(.10,UV.x)*step(UV.x,.55+.35*fract(sin(floor(UV.y*6.0)*12.9)*437.5))*step(.16,UV.y)*step(UV.y,.90);
 ALBEDO=mix(vec3(.95,.90,.78),vec3(.24,.26,.46),line*.75)*(.92+.08*UV.y);
}"""),CARDS)
 for i in CARDS:
  var s:int=rest[rng.randi()%rest.size()]
  var t:=926.0+17.2*pow(rng.randf(),.62)
  t=maxf(t,born[s]+.35)
  trips.append([t,s,rng.randf_range(1.5,2.4),Vector3(rng.randf_range(-1.3,1.3),rng.randf_range(-.8,.8),0),rng.randf_range(-3.,3.)])
 for i in seats.size():
  var at:=seats[i]
  var turn:=atan2(BOARD.x-at.x,4.-at.z)
  desks.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,turn),at+Vector3(0,.39,0)))
  people.multimesh.set_instance_transform(i,Transform3D(Basis(),at+Vector3(0,1.16,0)-Vector3(sin(turn),0,cos(turn))*.34))
  glows.multimesh.set_instance_transform(i,Transform3D(Basis(),at+Vector3((.52 if i%2 else -.52)*cos(turn),1.20,.12)))
 # they stay behind the board: a mesh takes only so many lights, and the desk in front keeps its own
 for p in [Vector3(-4.6,6.2,-10.5),Vector3(4.8,6.2,-10.5),Vector3(0,8.4,-14.5)]:
  var l:=OmniLight3D.new()
  l.light_color=Color("ffb469")
  l.omni_range=8.2
  l.light_energy=0.
  add_child(l)
  l.position=p
  washes.append(l)

func sample(film:Node,t:float)->void:
 visible=t>=893. and t<944.77
 if not visible:return
 # «мы привыкли к существованию Википедии»: one step back, and there they all are
 var k:=smoothstep(929.9,932.3,t)*(1.-smoothstep(935.0,937.9,t))
 if k>0.:
  var from:Vector3=film.eye.position
  var aim:Vector3=from-film.eye.basis.z*9.
  film.frame(from.lerp(Vector3(.2,3.3+.10*(t-932.),5.9+.12*(t-932.)),k),aim.lerp(Vector3(.2,5.6,-10.),k),lerpf(film.eye.fov,68.,k),0.)
 var on_:=0.
 for i in seats.size():
  var b:=born[i]
  var u:=smoothstep(b-.03,b+.10,t)*(1.-.6*(smoothstep(b+.11,b+.14,t)-smoothstep(b+.16,b+.24,t)))
  on_+=u
  # hands are photographs, but the paper shakes
  var key:=.010*sin(t*(17.+i%5)+i)*u
  var g:=.93+.07*sin(t*(3.1+.07*i)+i*2.)
  people.multimesh.set_instance_custom_data(i,Color(kind[i]*.25,float(mirror[i]),u*g+key,0.))
  desks.multimesh.set_instance_color(i,Color(.13,.105,.17).lerp(Color(1.02,.80,.58),u*g*.86))
  glows.multimesh.set_instance_custom_data(i,Color(u*g,0,0,0))
 var share:=on_/seats.size()
 for l in washes:
  l.light_energy=1.35*share # never hidden: switching a lamp on would reshuffle the lights of the whole hall
 env.ambient_light_color=ambient.lerp(Color("d9b79c"),.75*share)
 env.ambient_light_energy=energy*(1.+.35*share)
 env.fog_light_color=haze.lerp(Color("7a4f58"),.80*share)
 env.fog_density=thick*(1.-.35*share)
 for i in CARDS:
  var c:Array=trips[i]
  var u:=(t-float(c[0]))/float(c[2])
  if u<=0. or u>=1.:
   cards.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.0001),Vector3(0,-3,0)))
   continue
  var a:Vector3=seats[c[1]]+Vector3(0,1.15,.4)
  var d:Vector3=BOARD+(c[3] as Vector3)+Vector3(0,0,.16)
  var top:=(a+d)*.5+Vector3(float(c[4])*.8,1.7,2.6)
  var e:=u*u*(3.-2.*u)
  var p:=a.lerp(top,e).lerp(top.lerp(d,e),e)
  var flat:=smoothstep(.72,.97,u)
  var spin:=Basis.from_euler(Vector3((1.-flat)*sin(u*9.+i),(1.-flat)*(u*7.+i),(1.-flat)*cos(u*8.+i*2.)))
  cards.multimesh.set_instance_transform(i,Transform3D(spin.scaled(Vector3.ONE*lerpf(1.,.75,flat)*smoothstep(1.,.96,u)),p))
