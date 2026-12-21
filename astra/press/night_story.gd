extends Node3D
## A small object carries information across each physical space.
var room
var envelope:Node3D
var latch:Node3D
var indicator:OmniLight3D
var delivery_bird:Node3D
var bird_rig:Skeleton3D
var bird_wings:Array[int]=[]
var bird_wing_bind:Array[Quaternion]=[]

const FLIGHT_KEYS=[
 [403.91,Vector3(-.09,1.224,.035)],
 [404.30,Vector3(-.17,1.57,-.41)],
 [404.86,Vector3(-.55,2.38,-2.61)],
 [405.53,Vector3(-2.14,2.77,-6.20)],
 [406.47,Vector3(-2.30,3.42,-9.6)],
 [407.86,Vector3(-1.75,4.14,-14.5)],
 [408.75,Vector3(-.87,4.10,-13.1)],
 [409.35,Vector3(-2.19,2.79,-7.12)],
 [410.07,Vector3(-1.01,2.26,-2.66)],
 [410.76,Vector3(-.62,1.67,-.43)],
 [411.18,Vector3(-.09,1.224,.035)],
]

func attach(w:Node3D):
 room=w
 name="NightStory"
 if w.level in [6,9]:
  var paper:=StandardMaterial3D.new()
  paper.albedo_color=Color("f7e7c7")
  paper.roughness=.96
  var ink:=StandardMaterial3D.new()
  ink.albedo_color=Color("77463d")
  envelope=Node3D.new()
  add_child(envelope)
  block(envelope,Vector3.ZERO,Vector3(.32,.021,.205),paper)
  for side in [-1,1]:
   var crease=block(envelope,Vector3(.053*side,.011,.014),Vector3(.14,.004,.009),ink)
   crease.rotation.y=side*.51
  block(envelope,Vector3(.115,.012,-.059),Vector3(.039,.004,.045),ink)
  envelope.hide()
 if w.level==6:
  latch=w.flags[0]
 if w.level==9:
  indicator=w.light(Vector3(-2.87,1.94,.09),"ffc17b",0.,3.2)
  var kit=preload("res://studio.gd").new()
  add_child(kit)
  kit.keep_original_materials=true
  delivery_bird=kit.cast("cast914/bird",Vector3.ZERO,.45)
  delivery_bird.name="PharmacyPigeonInFlight"
  preload("res://press/pigeon_finish.gd").apply(delivery_bird)
  delivery_bird.hide()
  var found=delivery_bird.find_children("*","Skeleton3D",true,false)
  if not found.is_empty():
   bird_rig=found[0] as Skeleton3D
   for name_ in ["wing_root.L","wing_root.R"]:
    var idx:=bird_rig.find_bone(name_)
    if idx<0:continue
    bird_wings.append(idx)
    bird_wing_bind.append(bird_rig.get_bone_pose_rotation(idx))

func block(parent:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var mesh:=BoxMesh.new()
 mesh.size=s
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n

func sample(t:float):
 if room.level==6:
  # Raised flag means outgoing mail, not mail delivered. The film points at the
  # actual slot and lets the flag respond only after the envelope is inserted.
  if t>307.9 and t<315.0:
   var arrive:=smoothstep(312.58,313.82,t)
   var seat:=smoothstep(313.81,314.07,t)
   var rise:=smoothstep(314.07,314.51,t)
   latch.rotation.x=-1.52*(1.-rise)+.115*sin((t-314.38)*27.)*rise*(1.-smoothstep(314.51,314.91,t))
   envelope.visible=t>=312.58 and t<314.06
   envelope.position=Vector3(-1.38,1.62,6.42).lerp(Vector3(.015,1.603,5.63),arrive)
   envelope.position.y+=.21*sin(PI*arrive)
   envelope.position.z-=.21*seat
   envelope.rotation=Vector3(-.69*(1.-arrive),.67*(1.-arrive),.14*sin(PI*arrive))
  else:
   envelope.hide()
 elif room.level==9:
  # The same paper motif now answers the static page: prescribed orders
  # actually travel to the pharmacist rather than remaining a caption.
  var arrive:=smoothstep(392.84,395.43,t)
  var settle:=smoothstep(395.43,395.95,t)
  envelope.visible=true
  # The order starts on the familiar table and remains at the delivery
  # point after the reaction light has gone out.
  envelope.position=Vector3(-.53,1.239,-.67).lerp(Vector3(-2.31,1.71,.19),arrive).lerp(Vector3(-3.44,1.347,.17),settle)
  envelope.position.y+=.31*sin(PI*arrive)
  envelope.rotation=Vector3(.44*sin(PI*arrive)+.31*arrive*(1.-settle),-.57+.25*arrive,.54*sin(PI*arrive))
  sample_delivery_bird(t)
  indicator.light_energy=1.35*smoothstep(394.78,395.43,t)*(1.-smoothstep(396.25,397.0,t))
 elif room.level==8:
  if room.tabletop_pigeon:room.tabletop_pigeon.shadow.visible=true
  if t<366.74 or t>=371.38:return
  # Narration: the addressee has to live with the pigeon. Fly back to the
  # exact perch we saw at departure, not to an arbitrary point offscreen.
  var u:=smoothstep(366.74,371.38,t)
  var d:=home_loop(u)
  var turn:=smoothstep(.0,.13,u)*(1.-smoothstep(.85,1.,u))
  var heading:=home_loop(minf(1.,u+.013))-home_loop(maxf(0.,u-.013))
  var rest:=Vector3(-.09,1.224,.035) if room.tabletop_pigeon else Vector3(0.,1.66+.025*sin(t*4.),0.)
  room.messenger.position=rest+d
  # This is an archival silhouette, not a fully modeled bird. Keep it
  # broadside enough to read; a full yaw makes the photo vanish edge-on.
  var yaw:=lerp_angle(0.,atan2(heading.x,heading.z),turn)
  if room.tabletop_pigeon:
   yaw=clampf(yaw,-.45,.45)
   room.tabletop_pigeon.shadow.visible=u<.085 or u>.915
  room.messenger.rotation=Vector3(-.25*sin(TAU*u)*turn,yaw,.24*sin(TAU*u)*turn)
  if room.sprite:room.flap(t,u>.01 and u<.983,heading)
 

func flight_point(t:float)->Vector3:
 for j in range(1,FLIGHT_KEYS.size()):
  var next:Array=FLIGHT_KEYS[j]
  if t<=next[0]:
   var start:Array=FLIGHT_KEYS[j-1]
   var previous:Array=FLIGHT_KEYS[maxi(j-2,0)]
   var beyond:Array=FLIGHT_KEYS[mini(j+1,FLIGHT_KEYS.size()-1)]
   var a:Vector3=start[1]
   var b:Vector3=next[1]
   var duration:float=next[0]-start[0]
   var u:=clampf((t-float(start[0]))/duration,0.,1.)
   var pre:Vector3=previous[1]
   var after:Vector3=beyond[1]
   var a_velocity:Vector3=(b-pre)/maxf(.001,float(next[0])-float(previous[0]))
   var b_velocity:Vector3=(after-a)/maxf(.001,float(beyond[0])-float(start[0]))
   if j==1:a_velocity=Vector3.ZERO
   if j==FLIGHT_KEYS.size()-1:b_velocity=Vector3.ZERO
   return a*(2.*u*u*u-3.*u*u+1.)+a_velocity*duration*(u*u*u-2.*u*u+u)+b*(-2.*u*u*u+3.*u*u)+b_velocity*duration*(u*u*u-u*u)
 return FLIGHT_KEYS[-1][1]

func sample_delivery_bird(t:float)->void:
 var airborne:=t>=403.91 and t<411.18
 delivery_bird.visible=airborne
 if not airborne:
  if room.tabletop_pigeon:room.messenger.visible=true
  return
 room.messenger.visible=false
 var now:=flight_point(t)
 var travel:=flight_point(t+.027)-flight_point(t-.027)
 delivery_bird.position=now
 delivery_bird.rotation.y=atan2(travel.x,travel.z)
 delivery_bird.rotation.x=clampf(-travel.normalized().y*.6,-.38,.29)
 var close:=smoothstep(410.6,411.18,t)
 var flap:=lerpf(.74*sin((t-403.91)*TAU*4.5),.03,close)
 if bird_rig:
  for j in bird_wings.size():
   bird_rig.set_bone_pose_rotation(bird_wings[j],bird_wing_bind[j]*Quaternion(Vector3.FORWARD,flap*(-1. if j else 1.)))

func home_loop(u:float)->Vector3:
 return Vector3(-1.39*sin(TAU*u),.85*sin(PI*u),-2.91*pow(sin(PI*u),2.))

func mail_camera(cam,t:float):
 if room.level!=6 or t<311.08 or t>=315.:return
 var w:=smoothstep(311.08,312.9,t)*(1.-smoothstep(314.57,315.,t))
 var eye:Vector3=cam.eye.position
 var target:Vector3=eye-cam.eye.global_basis.z*3.1
 var follow:=smoothstep(312.70,314.22,t)
 var active=Vector3(-.87,1.84,7.18)
 var action=Vector3(-.35,1.64,5.87).lerp(Vector3(.43,1.79,5.33),follow)
 cam.frame(eye.lerp(active,w),target.lerp(action,w),lerpf(cam.eye.fov,51.,w))
