extends Node3D
## A familiar cook in a different place: the pigeon gets fed while the walk continues.
const HOSTI := Vector3(-1.35,.72,-5.76)
const COUNTER := Vector3(-1.90,.73,-5.24)
const LAND := Vector3(-2.34,1.527,-4.98)
const PERCH := preload("res://press/pond_arrival.gd").PERCH
const FLYOFF:=953.83
const ARRIVE:=956.76
const LEAVE:=968.74
var fly_scale:=Vector3.ONE
var kit:Node3D
var chef:Node3D
var guest:Node3D
var animation:AnimationPlayer
var crumbs:Array[MeshInstance3D]=[]
var flight:Node3D
var flight_rig:Skeleton3D
var left:int
var right:int
var bind_l:Quaternion
var bind_r:Quaternion
func prepare(parent:Node3D):
 name="LanternCameo917"
 parent.add_child(self)
 kit=preload("res://scenery.gd").new()
 add_child(kit)
 kit.fit("Workbench",COUNTER,Vector3(1.33,.79,.68),-.12)
 kit.cast("Table_Plate",Vector3(-1.62,1.52,-5.14),.052)
 chef=kit.cast("cast914/Panda",HOSTI,1.48,-1.62)
 var choices=chef.find_children("*","AnimationPlayer",true,false)
 if not choices.is_empty():
  animation=choices[0] as AnimationPlayer
  animation.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 guest=preload("res://press/table_pigeon.gd").new()
 add_child(guest)
 guest.scale=Vector3.ONE*.74
 guest.position=LAND
 guest.rotation.y=.27
 var fliers=preload("res://studio.gd").new()
 add_child(fliers)
 flight=fliers.cast("cast914/bird",Vector3.ZERO,.40,-.4)
 preload("res://press/pigeon_finish.gd").apply(flight)
 flight.reparent(self,false)
 fly_scale=flight.scale
 var rigs:=flight.find_children("*","Skeleton3D",true,false)
 if not rigs.is_empty():
  flight_rig=rigs[0] as Skeleton3D
  left=flight_rig.find_bone("wing_root.L")
  right=flight_rig.find_bone("wing_root.R")
  bind_l=flight_rig.get_bone_pose_rotation(left)
  bind_r=flight_rig.get_bone_pose_rotation(right)
 var tone=StandardMaterial3D.new()
 tone.albedo_color=Color("f1c682")
 tone.roughness=.92
 for j in 4:
  var crumb=MeshInstance3D.new()
  var m=SphereMesh.new()
  m.radial_segments=5
  m.rings=2
  m.radius=.012+.003*j
  m.height=m.radius*1.72
  crumb.mesh=m
  crumb.material_override=tone
  add_child(crumb)
  crumbs.append(crumb)
 var lamp=OmniLight3D.new()
 lamp.position=Vector3(-2.9,2.50,-4.06)
 lamp.light_color=Color("ffd39c")
 lamp.light_energy=2.0
 lamp.omni_range=4.1
 add_child(lamp)
func sample(t:float):
 visible=t>=944.77 and t<977.50
 if not visible:return
 var drop=smoothstep(951.04,951.52,t)
 var recover=smoothstep(951.62,952.06,t)
 chef.rotation.y=-1.52-.26*drop+.24*recover+.11*smoothstep(952.40,953.78,t)
 var action="Assembly_Start" if t<951.11 else ("Assembly" if t<952.03 else "Assembly_End")
 if animation and animation.has_animation(action):
  if animation.current_animation!=action:animation.play(action)
  animation.seek(clampf(t-(950.63 if action=="Assembly_Start" else (951.11 if action=="Assembly" else 952.03)),0.,animation.get_animation(action).length-.01),true)
 var peck=sin(t*12.3)*smoothstep(951.56,951.79,t)*(1.-smoothstep(952.60,953.08,t))
 # One bird makes the approach; the original authentic image remains the
 # settled profile, matching the landing point underneath the live feeder.
 var approach:=smoothstep(950.58,951.66,t)
 var fly_from:=LAND+Vector3(-2.6,1.81,-2.15)
 flight.position=fly_from.lerp(LAND,approach)+Vector3(0,.28*sin(approach*PI),0)
 flight.rotation=Vector3(-.25*(1.-approach),-.91*approach+.27,.14*sin(PI*approach))
 flight.visible=approach<.993
 guest.visible=approach>=.993
 if flight_rig:
  var wing:=lerpf(.72*sin(t*33.),.88,smoothstep(.72,1.,approach))
  flight_rig.set_bone_pose_rotation(left,bind_l*Quaternion(Vector3.FORWARD,wing))
  flight_rig.set_bone_pose_rotation(right,bind_r*Quaternion(Vector3.FORWARD,-wing))
 guest.sample(399.+clampf(t-947.0,0.,10.))
 guest.rotation=Vector3(.14*peck,-.79-.19*smoothstep(951.18,952.06,t),.012*peck)
 for j in 4:
  var f=smoothstep(951.27+j*.042,951.72+j*.042,t)
  crumbs[j].visible=t>=951.27+j*.042 and (j==3 or t<952.02+j*.27)
  var hand=Vector3(-1.42,1.91,-5.34)
  var dish=Vector3(-1.69-j*.05,1.555,-5.14+j*.035)
  crumbs[j].position=hand.lerp(dish,f)+Vector3.UP*.15*sin(PI*f)
 if t>=953.43:pond_departure(t)

func pond_curve(start:Vector3,c1:Vector3,c2:Vector3,end:Vector3,u:float)->Vector3:
 return start.bezier_interpolate(c1,c2,end,u)

func pond_departure(t:float)->void:
 var u:=smoothstep(FLYOFF,ARRIVE,t)
 var launch:=LAND+Vector3(.0,.015,-.015)
 var flight_point:=pond_curve(launch,Vector3(.58,2.77,-7.40),Vector3(5.99,2.22,-11.85),PERCH,u)
 var sight:=pond_curve(launch,Vector3(.58,2.77,-7.40),Vector3(5.99,2.22,-11.85),PERCH,minf(.99998,u+.012))
 var direction:=sight-flight_point
 var depart:=smoothstep(LEAVE,971.00,t)
 if t>=LEAVE:
  flight_point=pond_curve(PERCH,Vector3(11.9,1.48,-12.15),Vector3(14.98,2.62,-9.6),Vector3(22.7,3.54,-8.70),depart)
  sight=pond_curve(PERCH,Vector3(11.9,1.48,-12.15),Vector3(14.98,2.62,-9.6),Vector3(22.7,3.54,-8.70),minf(.99998,depart+.013))
  direction=sight-flight_point
 guest.rotation.y=lerpf(guest.rotation.y,-1.62,smoothstep(953.43,FLYOFF,t))
 if t<FLYOFF:return
 var perched:=t>=ARRIVE-.04 and t<LEAVE
 guest.visible=false
 flight.visible=true
 flight.position=flight_point
 if direction.length_squared()>.00001:
  flight.rotation=Vector3(clampf(-direction.normalized().y*.67,-.29,.40),atan2(direction.x,direction.z),.14*sin(t*7.7))
 if perched:
  flight.position=PERCH
  flight.rotation=Vector3(.043*sin(t*3.1),1.89+.13*sin(t*1.9),.012*sin(t*3.4))
 var travel_flap:=smoothstep(FLYOFF,FLYOFF+.10,t)*(1.-smoothstep(ARRIVE-.26,ARRIVE,t))
 if t>=LEAVE:travel_flap=smoothstep(LEAVE,LEAVE+.11,t)
 if flight_rig:
  var wing:=sin(t*29.0)*.86*travel_flap-.08*(1.-travel_flap)
  flight_rig.set_bone_pose_rotation(left,bind_l*Quaternion(Vector3.FORWARD,wing))
  flight_rig.set_bone_pose_rotation(right,bind_r*Quaternion(Vector3.FORWARD,-wing))
 flight.scale=fly_scale*(.88+.12*smoothstep(FLYOFF,FLYOFF+.16,t))

