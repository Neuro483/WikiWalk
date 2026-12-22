extends Node3D
## 10:21–10:59. Под площадью Трокадеро уже сидят зрители: им сюда ближе всех. На большом экране
## домашнее кино, «Танец скелетов» 1929 года. Когда диктор говорит во время сеанса, на нас шикают.
const DIR:="res://art/claude/cinema/"
const HERE:=[ # seat, height, 3D glasses, how eagerly it dances along
 [Vector3(-3.6,0,0.),1.60,false,1.],[Vector3(-2.5,0,0.),1.66,true,.5],[Vector3(1.8,0,0.),1.58,false,.8],[Vector3(2.9,0,0.),1.70,false,.3],
 [Vector3(-2.5,0,1.7),1.62,false,.9],[Vector3(1.8,0,1.7),1.68,true,.6],[Vector3(-3.6,0,3.4),1.56,false,.7],[Vector3(-2.5,0,3.4),1.66,true,.35],
 [Vector3(2.9,0,3.4),1.60,true,1.],[Vector3(1.8,0,5.1),1.64,false,.5],[Vector3(-3.6,0,5.1),1.70,false,.25]]
const SHUSH:=10
const SEAT:=.70
var kit:Node3D
var folk:Array[Dictionary]=[]
var reel:ShaderMaterial
var screen:MeshInstance3D
var glow:OmniLight3D
var candle:OmniLight3D
var pair:Array[Dictionary]=[]
const TABLE:=Vector3(.15,0,11.0)

func setup()->void:
 name="CinemaPublic"
 kit=load("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 for h in HERE:
  var one:=_rigged((h[0] as Vector3)+Vector3(0,0,-.17),h[1],PI+.04*sin(folk.size()*2.3),SEAT)
  if bool(h[2]):_glasses(one.rig,one.bones["Head"])
  one.eager=h[3]
  folk.append(one)
 _dinner()
 screen=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(4.61,3.46)
 screen.mesh=q
 reel=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D reel : source_color, filter_linear_mipmap, repeat_disable;
uniform float frame_ = 0.0;
uniform float clock = 0.0;
uniform float lamp = 1.0;
float grain(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
 float f=floor(clock*16.0);
 vec2 weave=vec2(grain(vec2(f,1.0))-.5,grain(vec2(f,2.0))-.5)*.004;
 vec2 s=vec2(UV.x,(UV.y-.5)*1.2248+.5); // the wide loop keeps its bars on the square screen
 float bar=step(0.0,s.y)*step(s.y,1.0);
 vec2 p=clamp(s+weave,vec2(.004),vec2(.996));
 vec2 c=vec2(mod(frame_,7.0),floor(frame_/7.0));
 float v=texture(reel,(c+p)/vec2(7.0,6.0)).r;
 v=pow(v,1.15)*1.12;
 float scratch=step(.985,grain(vec2(floor(UV.x*190.0),floor(clock*5.0))))*.10;
 float dust=step(.9992,grain(floor(UV*vec2(230.0,172.0))+f))*.5;
 float edge=smoothstep(.0,.035,UV.x)*smoothstep(1.0,.965,UV.x)*smoothstep(.0,.04,UV.y)*smoothstep(1.0,.96,UV.y);
 float flick=.93+.07*grain(vec2(f,3.0));
 ALBEDO=(vec3(.90,.88,.80)*(v*bar+scratch+dust)*edge+vec3(.020,.018,.022))*flick*lamp;
}"""
 reel.shader=sh
 reel.set_shader_parameter("reel",load(DIR+"skeleton_dance.jpg"))
 screen.material_override=reel
 add_child(screen)
 screen.position=Vector3(-1.,2.65,-5.585)
 glow=OmniLight3D.new()
 glow.light_color=Color("cfd6e6")
 glow.omni_range=11.5
 glow.omni_attenuation=1.15
 add_child(glow)
 glow.position=Vector3(-1.,2.7,-4.2)

func _rigged(at:Vector3,high:float,yaw:float,seat:float)->Dictionary:
 var n:Node3D=kit.cast("Characters_Skeleton",at,high,yaw)
 for m in n.find_children("*","MeshInstance3D",true,false):
  if m.skin==null:m.hide()
 var rig:Skeleton3D
 for s in n.find_children("*","Skeleton3D",true,false):rig=s
 var b:={}
 for k in ["Body","Torso","Head","UpperLeg.L","UpperLeg.R","Foot.L","Foot.R","UpperArm.L","UpperArm.R","LowerArm.L","LowerArm.R","Index1.R","Middle1.R","Pinky1.R","Thumb1.R"]:b[k]=rig.find_bone(k)
 _sit(rig,b,seat/n.scale.y)
 return {rig=rig,bones=b,at=at,node=n}

func _dinner()->void:
 # «В соседнем помещении располагался ресторан»: a table for two behind the column
 kit.cast("Crate_Wooden",TABLE,.74,.06)
 kit.cast("CandleStick_Triple",TABLE+Vector3(0,.74,-.05),.42,.3)
 kit.cast("Bottle_1",TABLE+Vector3(.05,.74,.20),.34,.9)
 for s in [-1.,1.]:
  kit.cast("Table_Plate",TABLE+Vector3(s*.21,.745,.06),.011,.0)
  kit.cast("Stool",TABLE+Vector3(s*.74,0,0),.60,.2*s)
  var one:=_rigged(TABLE+Vector3(s*.72,0,0),1.60 if s<0. else 1.52,-s*PI*.5,.60)
  var hand:=BoneAttachment3D.new()
  one.rig.add_child(hand)
  hand.bone_idx=one.bones["LowerArm.R"]
  var mug:Node3D=kit.cast("Mug",Vector3.ZERO,.23,0.)
  mug.reparent(hand,false)
  mug.scale/=(one.node as Node3D).scale.y
  mug.position=Vector3(-.03,.25,.09)
  one.mug=mug
  one.side=s
  pair.append(one)
 candle=OmniLight3D.new()
 candle.light_color=Color("ffb469")
 candle.omni_range=3.6
 candle.omni_attenuation=1.2
 add_child(candle)
 candle.position=TABLE+Vector3(0,1.32,-.12)

func _global(rig:Skeleton3D,bone:int)->Basis: # the pose of a bone in the space of the skeleton
 var b:=Basis()
 var i:=bone
 while i>=0:
  b=Basis(rig.get_bone_pose_rotation(i))*b
  i=rig.get_bone_parent(i)
 return b.orthonormalized()

func _swing(rig:Skeleton3D,bone:int,by:Basis)->void: # turn a bone in the space of the skeleton, from its rest
 var up:=rig.get_bone_parent(bone)
 var p:=_global(rig,up) if up>=0 else Basis()
 rig.set_bone_pose_rotation(bone,(p.inverse()*by*p*rig.get_bone_rest(bone).basis.orthonormalized()).get_rotation_quaternion())

func _aim(rig:Skeleton3D,bone:int,way:Vector3,roll:=0.)->void: # make a bone point along a direction
 var up:=rig.get_bone_parent(bone)
 var p:=_global(rig,up)
 var now:=p*rig.get_bone_rest(bone).basis.orthonormalized()
 var turn:=Basis(Quaternion(now.y.normalized(),way.normalized()))
 rig.set_bone_pose_rotation(bone,(p.inverse()*Basis(way.normalized(),roll)*turn*now).get_rotation_quaternion())

func _sit(rig:Skeleton3D,b:Dictionary,seat:float)->void:
 var lift:=seat-.40
 rig.set_bone_pose_position(b["Body"],rig.get_bone_rest(b["Body"]).origin+Vector3(0,lift,-.02))
 for s in ["L","R"]:
  _swing(rig,b["UpperLeg."+s],Basis(Vector3.RIGHT,-PI*.25))
  var x:=.165 if s=="L" else -.165
  rig.set_bone_pose_position(b["Foot."+s],rig.get_bone_rest(b["Foot."+s]).origin*0.+Vector3(x,.386+lift-.262+.001,.235))
  _aim(rig,b["UpperArm."+s],Vector3(.18 if s=="L" else -.18,-.92,.30))
  _aim(rig,b["LowerArm."+s],Vector3(-.16 if s=="L" else .16,-.42,.90))

func _glasses(rig:Skeleton3D,head:int)->void:
 var hold:=BoneAttachment3D.new()
 rig.add_child(hold)
 hold.bone_idx=head
 var q:=QuadMesh.new()
 q.size=Vector2(.44,.165)
 var n:=MeshInstance3D.new()
 n.mesh=q
 var m:=StandardMaterial3D.new()
 m.albedo_texture=load(DIR+"glasses.webp")
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_color=Color(.62,.60,.66)
 n.material_override=m
 hold.add_child(n)
 n.position=Vector3(0,.215,.225)

func sample(t:float,eye:Vector3)->void:
 visible=t>=620.7 and t<659.44
 if not visible:return
 var beat:=t*TAU/2.94*2.
 var show:=smoothstep(639.92,640.02,t)*(1.-smoothstep(645.42,645.5,t))
 screen.visible=show>.001
 var f:=floorf(fposmod(t-640.,2.94)/.07)
 reel.set_shader_parameter("frame_",minf(f,41.))
 reel.set_shader_parameter("clock",t)
 reel.set_shader_parameter("lamp",show*(1.+1.4*exp(-(t-639.95)*14.)))
 glow.light_energy=.34+.42*show+.05*sin(t*47.)*sin(t*31.)
 candle.light_energy=1.15+.16*sin(t*11.)*sin(t*7.3)+.06*sin(t*23.)
 for one in pair:
  # a toast, then the wine goes where wine goes when there is nothing to stop it
  var r:Skeleton3D=one.rig
  var k:Dictionary=one.bones
  var lift:=smoothstep(653.9,654.6,t)*(1.-smoothstep(656.6,657.4,t))
  var sip:=smoothstep(655.2,655.7,t)*(1.-smoothstep(656.5,657.1,t))
  var talk:=.05*sin(t*3.1+one.side)*(1.-lift)
  _swing(r,k["Torso"],Basis(Vector3.RIGHT,.12+.05*lift-.14*sip+talk*.4))
  _aim(r,k["UpperArm.R"],Vector3(-.18,-.86,.48).normalized().slerp(Vector3(-.10,-.30,.95).normalized(),lift))
  _aim(r,k["LowerArm.R"],Vector3(.14,-.05,.98).normalized().slerp(Vector3(.12,.52,.84).normalized(),lift).slerp(Vector3(.26,.90,.34).normalized(),sip))
  _swing(r,k["Head"],Basis(Vector3.UP,.10*sin(t*.9+one.side*2.))*Basis(Vector3.RIGHT,-.02+talk-.34*sip))
 for i in folk.size():
  var a:Dictionary=folk[i]
  var rig:Skeleton3D=a.rig
  var b:Dictionary=a.bones
  var joy:=float(a.eager)*(.25+.75*show)
  var sway:=.10*sin(beat+i*.35)*joy
  var nod:=.05*sin(beat*2.+i)*joy
  var yaw:=.10*sin(t*.23+i*1.9)
  var tip:=sway
  if i!=SHUSH:_swing(rig,b["Torso"],Basis(Vector3.BACK,sway*.6)*Basis(Vector3.RIGHT,.04+.02*sin(t*1.3+i)))
  else:
   # we are talking during the film
   var hush:=smoothstep(652.02,652.42,t)*(1.-smoothstep(654.3,654.9,t))
   var home:Vector3=a.at+Vector3(0,1.3,0)
   var to:=eye-home
   var want:=clampf(wrapf(atan2(to.x,to.z)-PI,-PI,PI),-1.45,1.45)
   yaw=lerpf(yaw,want,hush)
   tip*=1.-hush
   nod=lerpf(nod,-.05,hush)
   _swing(rig,b["Torso"],Basis(Vector3.UP,.5*yaw)*Basis(Vector3.RIGHT,.10))
   var up:=smoothstep(652.10,652.50,t)*(1.-smoothstep(654.2,654.8,t))
   _aim(rig,b["UpperArm.R"],Vector3(-.18,-.92,.30).slerp(Vector3(-.62,-.18,.62).normalized(),up))
   _aim(rig,b["LowerArm.R"],Vector3(.16,-.42,.90).normalized().slerp(Vector3(.52,.80,.14).normalized(),up))
   _aim(rig,b["Index1.R"],(_global(rig,b["LowerArm.R"]).y).slerp(Vector3(.30,.95,.02).normalized(),up))
  _swing(rig,b["Head"],Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,tip)*Basis(Vector3.RIGHT,nod-.10))
