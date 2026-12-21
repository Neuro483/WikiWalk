extends RefCounted
## Physical performance of the original project creature, with its source mesh
## skinned to 23 authored Blender bones. Every pose is seek/direction independent.
const CAST=preload("res://art/sleeper1330/sleeper-rig.glb")
var skeleton:Skeleton3D
var bones:Dictionary={}
var base:Dictionary={}
var skin:ShaderMaterial
const SCALE:=152.
const ABYSS_FLOOR:=-100.
const CONTACT:=Vector2(1.8,-80.)
const START_WALL:=14.20
var figure:Node3D
var legs:Array[Node3D]=[]
var leg_skin:ShaderMaterial

func install(parent:Node3D,ink:ShaderMaterial)->void:
 skin=ink
 var rig:=CAST.instantiate() as Node3D
 rig.name="SleeperBody23Bone"
 parent.add_child(rig)
 figure=parent
 rig.scale=Vector3.ONE*SCALE
 leg_skin=ink.duplicate()
 leg_skin.set_shader_parameter("beast_body",false)
 # Long legs continue out of the known visibility range; the abyss floor
 # is a staging height, not a bright floor polygon visible to the camera.
 for side in [-1,1]:
  legs.append(_segment(parent.get_parent(),8.2,5.6))
  legs.append(_segment(parent.get_parent(),5.9,3.8))
  var foot:=_segment(parent.get_parent(),5.3,6.1)
  foot.rotation.x=PI*.5
  foot.scale.y=1.6
  legs.append(foot)
 for node in rig.find_children("*","MeshInstance3D",true,false):
  var surface:=node as MeshInstance3D
  surface.material_override=ink
  surface.extra_cull_margin=5.0
 for node in rig.find_children("*","Skeleton3D",true,false):
  skeleton=node as Skeleton3D
  break
 if skeleton:
  for i in skeleton.get_bone_count():
   var key:=skeleton.get_bone_name(i)
   bones[key]=i
   base[key]=skeleton.get_bone_pose_rotation(i)

var audio:Array[Node]=[]
var audio_t:=-1.

func install_sound(parent:Node3D)->void:
 var mouth:=AudioStreamPlayer3D.new()
 mouth.name="AbyssMouth"
 mouth.stream=preload("res://sound/abyss_roar/Abyss-Emitter.wav")
 mouth.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
 mouth.panning_strength=.87
 mouth.bus="Actions"
 parent.add_child(mouth)
 audio.append(mouth)
 var foam:=AudioStreamPlayer.new()
 foam.name="WaveAtListener"
 foam.stream=preload("res://sound/abyss_roar/Abyss-Lens-Water.wav")
 foam.bus="Actions"
 foam.volume_db=-5.
 parent.add_child(foam)
 audio.append(foam)

func stop_audio()->void:
 for emitter in audio:
  if is_instance_valid(emitter) and emitter.playing:emitter.stop()
 audio_t=-1.

func place_sound(t:float,audible:bool,skull:Vector3)->void:
 if not audible or audio.size()!=2:return
 var mouth:=audio[0] as AudioStreamPlayer3D
 mouth.global_position=skull+Vector3(0.,-.9,3.8)
 mouth.volume_db=-4.5+6.6*smoothstep(13.81,14.06,t)*(1.-smoothstep(14.55,14.82,t))-9.0*smoothstep(15.19,16.18,t)
 var discontinuity:=t<audio_t or t-audio_t>.18
 for i in 2:
  var emitter=audio[i]
  var at:=t-(13.4 if i==0 else 15.63)
  var inside:bool=at>=0. and at<emitter.stream.get_length()
  if inside:
   if discontinuity or not emitter.playing:
    emitter.stream_paused=false
    emitter.play(at)
  elif emitter.playing:
   emitter.stop()
 audio_t=t

func _segment(parent:Node3D,top:float,bottom:float)->MeshInstance3D:
 var mesh:=CylinderMesh.new()
 mesh.top_radius=top
 mesh.bottom_radius=bottom
 mesh.height=1.
 mesh.radial_segments=9
 mesh.rings=2
 var limb:=MeshInstance3D.new()
 limb.mesh=mesh
 limb.material_override=leg_skin
 parent.add_child(limb)
 return limb

func _connect(limb:Node3D,a:Vector3,b:Vector3)->void:
 var delta:=a-b
 limb.position=(a+b)*.5
 limb.basis=Basis(Quaternion(Vector3.UP,delta.normalized())).scaled_local(Vector3(1.,delta.length()+4.,1.))

func place(t:float)->void:
 # One translation along a bearing. The apparent acceleration comes from
 # a sustained transfer of weight, not a curved run next to the camera.
 var weight:=smoothstep(10.03,15.46,t)
 var rise:=smoothstep(9.26,14.95,t)
 figure.position=Vector3(-10.4+3.1*weight,-32.0+70.0*rise,-107.5+29.0*weight)
 figure.rotation=Vector3(0.,-.17,0.)

func _legs(t:float)->void:
 var pelvis:Vector3=bone_at("Pelvis")
 for i in 2:
  var sgn:float=-1. if i==0 else 1.
  var step:=smoothstep(11.62,14.11,t) if i==1 else 0.
  var hip:=pelvis+Vector3(sgn*8.15,3.5,.4)
  var foot:=Vector3(-10.4+sgn*12.2,ABYSS_FLOOR+7.5*sin(PI*step),-106.+(26.*step if i==1 else 5.))
  var knee:=hip.lerp(foot,.53)+Vector3(sgn*.78,0.,10.4+4.0*sin(PI*step))
  _connect(legs[3*i],hip,knee)
  _connect(legs[3*i+1],knee,foot+Vector3.UP*2.7)
  legs[3*i+2].position=foot+Vector3(0,1.3,2.4)

func bone_at(part:String)->Vector3:
 if is_instance_valid(skeleton) and bones.has(part):
  var idx:int=bones[part]
  return skeleton.to_global(skeleton.get_bone_global_pose(idx).origin)
 return figure.position+Vector3.UP*45.

func turn(part:String,axis:Vector3,angle:float)->void:
 if not bones.has(part):return
 var i:int=bones[part]
 var local_axis:Vector3=skeleton.get_bone_global_rest(i).basis.inverse()*axis
 var rest:Quaternion=base[part]
 skeleton.set_bone_pose_rotation(i,rest*Quaternion(local_axis.normalized(),angle))

func bend_pair(part:String,pitch:float,yaw:float)->void:
 if not bones.has(part):return
 var i:int=bones[part]
 var coord:Basis=skeleton.get_bone_global_rest(i).basis.inverse()
 var rest:Quaternion=base[part]
 skeleton.set_bone_pose_rotation(i,rest*Quaternion((coord*Vector3.UP).normalized(),yaw)*Quaternion((coord*Vector3.RIGHT).normalized(),pitch))

func medium(wet:float)->void:
 skin.set_shader_parameter("submerge",wet)
 leg_skin.set_shader_parameter("submerge",wet)

func sample(t:float,lightning:float,submerge:float)->void:
 var inspect:=smoothstep(11.64,13.16,t)
 var back:=smoothstep(12.88,13.77,t)*(1.-smoothstep(14.03,14.72,t))
 var bearing:=smoothstep(13.45,15.52,t)
 var roar:=smoothstep(13.34,14.02,t)*(1.-smoothstep(14.71,15.63,t))
 var follow:=smoothstep(15.27,16.91,t)
 var load_up:=smoothstep(12.14,13.49,t)
 var palm_down:=smoothstep(13.98,15.03,t)
 var release:=smoothstep(15.33,16.66,t)
 var breath:=.022*sin((t-9.24)*1.44)
 skin.set_shader_parameter("edge_flash",.47+.79*lightning)
 skin.set_shader_parameter("submerge",submerge)
 skin.set_shader_parameter("performance",Vector3(t-9.24,inspect,smoothstep(12.72,13.05,t)*(1.-.86*submerge)))
 skin.set_shader_parameter("attention",.62*roar)
 leg_skin.set_shader_parameter("edge_flash",.29)
 leg_skin.set_shader_parameter("submerge",submerge)
 if not is_instance_valid(skeleton):return
 bend_pair("Pelvis",.11-.08*inspect+.12*bearing,-.084+.10*bearing)
 bend_pair("Thorax",.21-.19*inspect-.30*back+.39*bearing+breath,-.18+.26*inspect-.21*bearing)
 bend_pair("Neck",.075-.16*inspect-.24*back+.38*bearing+.15*follow,.38-.47*inspect-.07*bearing)
 bend_pair("Skull",-.04+.14*inspect-.28*back+.28*bearing+.18*follow,.31-.43*inspect)
 turn("Jaw",Vector3.RIGHT,.025+.63*roar+.085*sin((t-13.28)*5.1)*roar)
 for i in 2:
  var s:=1.0 if i==0 else -1.0
  var side:="R" if i==0 else "L"
  var opening:=smoothstep(9.92+i*.22,13.22+i*.68,t)
  var gather:=smoothstep(13.35+i*.10,14.02+i*.18,t)
  if i==0:
   bend_pair("Shoulder"+side,-.11-.37*load_up+.24*palm_down,-.08-.28*load_up+.31*palm_down)
   bend_pair("Arm"+side,.11-.86*load_up+.59*palm_down-.16*release,-.15*load_up)
   turn("Wrist"+side,Vector3.RIGHT,-.21*load_up+.62*palm_down-.28*release)
  else:
   bend_pair("Shoulder"+side,-.23+.46*opening-.17*gather,.12+.17*opening)
   bend_pair("Arm"+side,.25-.37*opening+.32*back-.18*bearing,.14*inspect)
   turn("Wrist"+side,Vector3.FORWARD,-.24+.32*opening-.18*follow)
  turn("Wing"+side,Vector3.FORWARD,s*(.63*(1.-opening)-.19*opening+.18*back-.12*bearing))
  turn("WingMid"+side,Vector3.UP,s*(.36*(1.-opening)-.17*opening+.22*back-.12*bearing))
  turn("WingTip"+side,Vector3.FORWARD,s*(.31*(1.-opening)+breath+.22*back-.14*bearing))
  for j in 3:
   var swing:=sin(t*1.72+float(j)*.82+s*.45)*(.075+.036*j)
   turn("Filament"+str(j)+side,Vector3.RIGHT,swing+.33*roar-.22*follow)
 skeleton.force_update_all_bone_transforms()
 _legs(t)

static func wave_body(w:Vector2,u:float)->float:
 var age:=u-(START_WALL-9.24)
 var offset:=w-CONTACT
 var along:=offset.y-.13*offset.x
 var across:=offset.x-.09*offset.y
 var front:=along-50.*age
 var swell:=smoothstep(-.06,.22,age)*(1.-smoothstep(1.78,2.37,age))
 var profile:=3.83*exp(-pow(front/3.3,2.))-.97*exp(-pow((front-5.8)/4.3,2.))+.86*exp(-pow((front+9.7)/5.3,2.))
 var cross:=exp(-pow(across/35.,2.))*(.84+.16*cos(across*.29-u*2.0))
 var body:=exp(-w.distance_squared_to(Vector2(-9.0,-91.))/(25.*25.))*sin((w-Vector2(-9.0,-91.)).length()*.34-u*1.54)
 var rise:=smoothstep(.72,2.78,u)*(1.-smoothstep(5.22,6.08,u))
 return profile*swell*cross+body*rise*.93

func edge_alley(stage:Node3D,kit:Node3D)->void:
 # Extend the walk under the rear approach arch. Its sightline is a route
 # from the earlier CRT, not a feature pasted over the world.
 var arch:Node3D=kit.cast("stone_archway",Vector3(-.25,-.03,13.36),4.6,PI)
 if arch:arch.name="RainAlleyRearApproach"
 var wet:=StandardMaterial3D.new()
 wet.albedo_texture=preload("res://press/stone_floor.png")
 wet.albedo_color=Color("536877")
 wet.roughness=.68
 wet.uv1_triplanar=true
 wet.uv1_scale=Vector3.ONE*.70
 var floor:=MeshInstance3D.new()
 var tile:=BoxMesh.new()
 tile.size=Vector3(5.62,.24,16.0)
 floor.mesh=tile
 floor.position=Vector3(0.,-.128,17.50)
 floor.material_override=wet
 stage.add_child(floor)
 for side in [-1,1]:
  for i in 3:
   var x:float=side*(6.1+2.6*i)
   var z:=11.6+3.4*i
   kit.cast("TwistedTree_3" if i==1 else "CommonTree_1",Vector3(x,-.15,z),6.2+1.15*i,side*(.35+.47*i))
  for i in 3:
   kit.cast("Bush_Common_Flowers",Vector3(side*(4.15+.48*i),-.09,10.05+2.54*i),.74+.28*i,.52*i*side)
 var lantern:=OmniLight3D.new()
 lantern.light_color=Color("e1a97b")
 lantern.light_energy=1.2
 lantern.omni_range=7.1
 stage.add_child(lantern)
 lantern.position=Vector3(-1.9,3.54,12.88)
