extends Node3D
## Мастерская под куполом. Реставраторов никто не видел, поэтому от них остаются только тени:
## на матовых стёклах строгают, пилят и носят доски, а «на протяжении года» один и тот же человек
## выходит на обод часов столько раз, сколько было вечеров.
const SHEET=preload("res://art/claude/muybridge/shadows.png")
var glass:Array[ShaderMaterial]=[]
var man:MeshInstance3D
var man_ink:ShaderMaterial
var chair:MeshInstance3D
var chair_ink:ShaderMaterial
var wheel:MeshInstance3D
var wheel_ink:ShaderMaterial

func _card(size:Vector2,shader:String)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=size
 q.center_offset=Vector3(0,size.y*.5,0)
 n.mesh=q
 var m:=ShaderMaterial.new()
 m.shader=load(shader)
 m.set_shader_parameter("sheet",SHEET)
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 return n

func setup()->void:
 name="ShadowMen"
 for j in 2:
  var pane:=_card(Vector2(1.42,2.20),"res://press/claude/shadow_man.gdshader")
  pane.position=Vector3(-4.862,14.30,-6.8-2.7*j)
  pane.rotation.y=PI/2.
  var m:=pane.material_override as ShaderMaterial
  m.set_shader_parameter("panes",1.)
  m.set_shader_parameter("ink",Color("1d2350"))
  m.set_shader_parameter("soft",1.6)
  m.render_priority=2
  glass.append(m)
 man=_card(Vector2(2.35,2.35),"res://press/claude/shadow_man.gdshader")
 man_ink=man.material_override
 man_ink.set_shader_parameter("rim",Color(1.,.62,.32,.85))
 chair=_card(Vector2(2.75,2.75),"res://press/claude/shadow_man.gdshader")
 chair_ink=chair.material_override
 chair_ink.set_shader_parameter("rim",Color(1.,.62,.32,.85))
 chair.position=Vector3(-2.02,14.66,-9.12)
 wheel=_card(Vector2(5.4,5.4),"res://press/claude/shadow_wheel.gdshader")
 wheel_ink=wheel.material_override
 wheel.position=Vector3(2.94,16.55-2.7,-11.105)

func _in(t:float,a:float,b:float,fade:=.25)->float:
 return smoothstep(a,a+fade,t)*(1.-smoothstep(b-fade,b,t))

func _pose(m:ShaderMaterial,row:float,frame:float,amount:float,flip:=0.,slide:=0.,zoom:=Vector2.ONE)->void:
 m.set_shader_parameter("row_",row)
 m.set_shader_parameter("frame_",fposmod(floorf(frame),8.))
 m.set_shader_parameter("amount",amount)
 m.set_shader_parameter("flip",flip)
 m.set_shader_parameter("slide",slide)
 m.set_shader_parameter("zoom",zoom)

func _face(n:Node3D,eye:Vector3)->void:
 var d:=eye-n.position
 n.rotation.y=atan2(d.x,d.z)

func sample(t:float,eye:Vector3)->void:
 # --- the frosted windows
 var a:=0.
 if t<761.2:
  a=_in(t,755.5,761.2,.35)
  _pose(glass[0],2.,(t-755.)*8.,a,0.,0.,Vector2(1.75,1.13))
  _pose(glass[1],3.,(t-755.)*9.,a,0.,-.02,Vector2(1.72,1.11))
 elif t<766.2:
  # planks are the hardest part: one after another they go up past the glass
  var u:=t-761.3
  for j in 2:
   var s:=fposmod(u*.52+.5*j,1.)
   _pose(glass[j],4.,u*7.+j*3.,_in(t,761.3,766.1,.3)*smoothstep(0.,.12,s)*(1.-smoothstep(.88,1.,s)),0.,.10-.16*s,Vector2(1.55,1.02))
 elif t<812.4:
  # «…человека, который однажды вечером»: someone walks by outside
  var u:=(t-807.9)/4.2
  _pose(glass[0],0.,t*9.,_in(t,804.5,807.9,.2),0.,lerpf(-1.25,1.25,clampf((t-804.6)/3.2,0.,1.)),Vector2(1.72,1.13))
  _pose(glass[1],0.,t*9.,_in(t,807.9,812.3,.2),0.,lerpf(-1.25,1.25,clampf(u,0.,1.)),Vector2(1.72,1.13))
 else:
  # work goes on behind the glass for as long as anybody looks that way
  var on:=_in(t,829.6,848.,.8)*.92
  _pose(glass[0],3.,t*9.,on,1.,.02,Vector2(1.72,1.11))
  _pose(glass[1],1.,t*9.,on,0.,0.,Vector2(1.72,1.11))
 # --- the man in the room
 var go:=smoothstep(814.4,817.1,t)
 var back:=smoothstep(819.35,821.2,t)
 man.visible=t>=814.3 and t<821.3
 if man.visible:
  var x:=lerpf(-1.9,4.02,go)
  x=lerpf(x,-2.2,back)
  man.position=Vector3(x,14.015,-10.35)
  _face(man,eye)
  if t<817.1:_pose(man_ink,0.,t*11.,_in(t,814.35,822.,.2))
  elif t<819.35:_pose(man_ink,1.,(t-817.1)*10.,1.,1.)
  else:_pose(man_ink,0.,t*12.,1.-smoothstep(820.9,821.25,t),1.)
 # --- the year
 var on_rim:=_in(t,820.7,830.1,.45)
 wheel.visible=on_rim>.001
 if wheel.visible:
  var e:=clampf((t-820.7)/6.6,0.,1.)
  wheel_ink.set_shader_parameter("clock",t)
  wheel_ink.set_shader_parameter("evenings",floorf(pow(2.,e*4.75)))
  wheel_ink.set_shader_parameter("turned",.62*(t-820.7)+2.6*pow(maxf(0.,t-825.2)/3.6,2.4)-1.35)
  wheel_ink.set_shader_parameter("amount",on_rim)
 # --- «Мне нравится этот стул»
 var act:=_in(t,833.7,843.6,.35)
 chair.visible=act>.001
 if chair.visible:
  _face(chair,eye)
  var f:=0.
  if t<835.4:f=0.
  elif t<837.2:f=(t-835.4)/1.8*6.
  elif t<841.:f=6. if fposmod(t,1.6)<1.1 else 5.
  else:f=6.-(t-841.)/1.7*6.
  _pose(chair_ink,5.,maxf(0.,f),act)
