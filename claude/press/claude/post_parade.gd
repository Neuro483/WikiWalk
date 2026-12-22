extends Node3D
## 05:39–05:47. «Человечество последовательно испробовало все доступные ему способы перемещения
## предметов». По дороге идут настоящие почтальоны с архивных снимков 1898–1959 годов: навстречу
## те, кто смотрит в объектив, к воротам повозка, автомобиль и ракета. Последней ползёт улитка
## с конвертом первой ракетной почты.
const DIR:="res://art/claude/post/"
const ROAD:=[Vector3(24,0,-14),Vector3(24,0,3),Vector3(19,1,10),Vector3(11,3,13)]
const GATE:=Vector3(11.1,3.,12.96)
const T0:=339.
# picture, height in metres, start on the road at T0, speed, lane, tilt of the paper walk, mirrored
const CAST:=[
 ["carriers_xmas",1.95,25.2,-1.45,-1.85,.050,false],
 ["carrier_left",1.86,28.6,-1.62,-2.15,.065,false],
 ["carrier_horse",1.86,31.6,-1.75,-1.35,.038,false],
 ["carrier_dogs",1.62,36.4,-2.05,-1.95,.0,false],
 ["carrier_bike",1.98,45.2,-3.7,-2.25,.022,false],
 ["wagon",2.36,3.6,4.35,1.45,.0,true],
 ["auto",1.86,-8.0,5.75,1.75,.0,false],
 ["snail",.74,28.9,.13,-.25,.0,true]]
var folk:Array[Node3D]=[]
var inks:Array=[] # every figure with its wheels and its envelope
var shades:Array[MeshInstance3D]=[]
var wheels:Array[MeshInstance3D]=[]
var missile:MeshInstance3D
var cover:MeshInstance3D

func road(s:float,lane:float)->Array: # the point, the heading along the ground, the slope
 var left:=maxf(s,0.)
 for i in ROAD.size()-1:
  var a:Vector3=ROAD[i]
  var b:Vector3=ROAD[i+1]
  var long:=Vector2(b.x-a.x,b.z-a.z).length()
  if left<=long or i==ROAD.size()-2:
   var way:=(b-a)/long
   var side:=Vector3(-way.z,0,way.x).normalized()
   return [a+way*left+side*lane,Vector3(way.x,0,way.z).normalized(),way.y]
  left-=long
 return [ROAD[0],Vector3.BACK,0.]

func ride(s:float,lane:float)->Array: # corners are walked in an arc
 var p:=Vector3.ZERO
 var way:=Vector3.ZERO
 var up:=0.
 for i in 5:
  var r:=road(s+(i-2)*.55,lane)
  p+=r[0]/5.
  way+=r[1]/5.
  up+=r[2]/5.
 return [p,way.normalized(),up]

func _card(tex:Texture2D,high:float,mirror:bool)->MeshInstance3D:
 var q:=QuadMesh.new()
 q.size=Vector2(high*tex.get_width()/float(tex.get_height()),high)
 var n:=MeshInstance3D.new()
 n.mesh=q
 var ink:=ShaderMaterial.new()
 ink.shader=preload("res://press/claude/cutout.gdshader")
 ink.set_shader_parameter("picture",tex)
 var way:=Vector3(-.936,0,.351)
 ink.set_shader_parameter("gate",Vector4(way.x,way.y,way.z,GATE.dot(way)))
 n.material_override=ink
 n.extra_cull_margin=q.size.x+1.
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if mirror:n.scale.x=-1.
 return n

func setup()->void:
 name="PostParade"
 var dark:=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled;
void fragment(){vec2 p=(UV-vec2(.5))*2.0;float r=length(p);ALBEDO=mix(vec3(.38,.33,.50),vec3(1.0),smoothstep(.15,1.0,r));}"""
 dark.shader=sh
 for c in CAST:
  var tex:Texture2D=load(DIR+c[0]+".webp")
  var man:=Node3D.new()
  add_child(man)
  var card:=_card(tex,c[1],c[6])
  man.add_child(card)
  inks.append([card.material_override])
  card.position.y=float(c[1])*.5
  folk.append(card)
  var shade:=MeshInstance3D.new()
  var q:=QuadMesh.new()
  q.orientation=PlaneMesh.FACE_Y
  q.size=Vector2((card.mesh as QuadMesh).size.x*1.05,.95 if c[1]>1. else .5)
  shade.mesh=q
  shade.material_override=dark
  add_child(shade)
  shades.append(shade)
  var spec:Array={"wagon":[[-.0444,.6308,.0984],[.2575,.7140,.1017]],"auto":[[.1574,.9323,.1596],[.8316,.8623,.1606]]}.get(c[0],[])
  for w in spec:
   var wide:=(card.mesh as QuadMesh).size.x
   var r:=float(w[2])*wide*1.03
   var wheel:=_card(load(DIR+("wagon_wheel" if c[0]=="wagon" else "auto_wheel")+".webp"),r*2.,false)
   card.add_child(wheel)
   wheel.position=Vector3((float(w[0])-.5)*wide,(.5-float(w[1]))*float(c[1]),.02)
   wheel.set_meta("round",r)
   inks[-1].append(wheel.material_override)
   wheels.append(wheel)
   if c[0]=="auto":card.position.y=float(c[1])*.5+.385
  if c[0]=="snail":
   cover=_card(load(DIR+"missile_mail_cover.jpg"),.30,false)
   man.add_child(cover)
   inks[-1].append(cover.material_override)
 missile=_card(load(DIR+"missile.webp"),5.2,false)
 (missile.material_override as ShaderMaterial).set_shader_parameter("gate",Vector4.ZERO)
 add_child(missile)

func sample(t:float,eye:Vector3)->void:
 var k:=0
 for i in CAST.size():
  var c:Array=CAST[i]
  var s:=float(c[2])+float(c[3])*(t-T0)
  var r:=ride(s,float(c[4]))
  var at:Vector3=r[0]
  var man:=folk[i].get_parent() as Node3D
  var seen:=s>1. and s<37.5
  man.visible=seen
  shades[i].visible=seen and s<33.6
  if not seen:
   k+=2 if String(c[0]) in ["wagon","auto"] else 0
   continue
  # the paper figure is moved by hand: twelve poses a second, a hop on every step
  var beat:=floorf(t*12.)/12.
  var step:=beat*(2.1+.25*i)+i*1.7
  man.position=at
  for ink:ShaderMaterial in inks[i]:ink.set_shader_parameter("pivot",at)
  var look:=eye-at
  var turn:=atan2(look.x,look.z)
  var tilt:=float(c[5])
  folk[i].rotation.z=tilt*sin(step*TAU*.5)
  var hop:=absf(sin(step*TAU*.5))*(.055 if tilt>0. else 0.)
  if c[0]=="carrier_dogs":hop=.03*absf(sin(beat*17.))
  if c[0]=="wagon":
   folk[i].rotation.z=.012*sin(beat*13.)
   hop=.035*absf(sin(beat*9.5))
  if c[0]=="auto":
   folk[i].rotation.z=.008*sin(beat*31.)
   hop=.385+.014*absf(sin(beat*27.))
  folk[i].position.y=float(c[1])*.5+hop
  if c[0]=="snail":
   var pull:=.5+.5*sin(t*2.6)
   folk[i].scale=Vector3(-(1.+.10*pull),1.-.05*pull,1.)
   folk[i].position.y=float(c[1])*.5*(1.-.05*pull)
   cover.position=Vector3(.16,.47-.03*pull,.03)
   cover.rotation.z=-.16+.03*sin(t*2.6)
  if String(c[0]) in ["wagon","auto"]:
   for j in 2:
    var w:=wheels[k]
    w.rotation.z=(1. if c[0]=="wagon" else 1.)*s/float(w.get_meta("round"))*(-1. if c[0]=="wagon" else 1.)
    k+=1
  var flat:Vector3=r[1]
  var side:=Vector3(cos(turn),0,-sin(turn))
  var out:=side.cross(Vector3.UP).normalized()
  var up:=float(r[2])
  shades[i].transform=Transform3D(Basis(side+Vector3.UP*up*side.dot(flat),Vector3.UP,-(out+Vector3.UP*up*out.dot(flat))),at+Vector3(0,.018,0)+out*-.04)
 # «…предметов в пространстве»
 var u:=(t-344.9)/2.6
 missile.visible=u>0. and u<1.15
 if missile.visible:
  missile.position=Vector3(30.,11.,14.).lerp(Vector3(-28.,15.5,24.),u)
  missile.rotation.z=.10+.01*sin(t*23.)
  (missile.material_override as ShaderMaterial).set_shader_parameter("pivot",missile.position)
