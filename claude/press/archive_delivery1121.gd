extends Node3D
## A service run behind the archive's reader and its original photographic
## action: one file comes off one trolley and stays at the rear worktable.
const STUD=preload("res://studio.gd")
const SURF=preload("res://art/surface914/surfaces.gd")
const PRINT=preload("res://art/references916/neubronner-de204721.jpg")
const A=Vector3(2.42,.022,10.43)
const TURN=Vector3(1.13,.022,7.19)
const B=Vector3(-2.10,.022,6.70)
const DESK=Vector3(-4.60,1.019,6.73)
var world
var trolley:Node3D
var carriage:Node3D
var helper:Node3D
var worker:Node3D
var wheels:Array[Node3D]=[]
var parcel:Node3D
var paper:StandardMaterial3D
var bulb:OmniLight3D
var folio_tag:MeshInstance3D
func mat(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 SURF.apply(m,role,.89,true)
 return m
func box(node:Node3D,at:Vector3,size:Vector3,m:Material)->MeshInstance3D:
 var mesh:=BoxMesh.new()
 mesh.size=size
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 node.add_child(n)
 n.position=at
 return n
func setup(w)->void:
 name="ArchiveDelivery1121"
 world=w
 var iron:=mat("514648","metal")
 var wood:=mat("846852","wood")
 var leather:=mat("785846","leather")
 var parchment:=mat("d3c7ac","fabric")
 parchment.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 trolley=Node3D.new()
 add_child(trolley)
 box(trolley,Vector3(0,.27,0),Vector3(.66,.09,1.01),iron)
 box(trolley,Vector3(0,.59,.0),Vector3(.64,.103,1.00),wood)
 for x in [-.27,.27]:
  for z in [-.38,.38]:
   box(trolley,Vector3(x,.413,z),Vector3(.067,.37,.075),iron)
   var hub:=Node3D.new()
   trolley.add_child(hub)
   hub.position=Vector3(1.19*x,.126,z)
   var rim:=CylinderMesh.new()
   rim.top_radius=.118
   rim.bottom_radius=.118
   rim.height=.041
   rim.radial_segments=12
   var wheel:=MeshInstance3D.new()
   wheel.mesh=rim
   wheel.material_override=iron
   hub.add_child(wheel)
   wheel.rotation.z=PI*.5
   for i in 3:
    var pin=box(hub,Vector3(signf(x)*.025,0,0),Vector3(.021,.196,.026),wood)
    pin.rotation.x=i*PI/3.
   wheels.append(hub)
 for x in [-.22,.22]:
  box(trolley,Vector3(x,.792,-.455),Vector3(.057,.432,.06),iron)
 box(trolley,Vector3(0,1.006,-.456),Vector3(.51,.058,.068),wood)
 for z in [-.29,.17]:
  box(trolley,Vector3(-.14,.718,z),Vector3(.25,.152,.27),leather)
  box(trolley,Vector3(-.14,.799,z),Vector3(.26,.021,.275),parchment)
 carriage=Node3D.new()
 add_child(carriage)
 parcel=Node3D.new()
 carriage.add_child(parcel)
 box(parcel,Vector3.ZERO,Vector3(.361,.029,.273),leather)
 box(parcel,Vector3(0,.022,0),Vector3(.341,.009,.252),parchment)
 var q:=QuadMesh.new()
 q.size=Vector2(.302,.217)
 folio_tag=MeshInstance3D.new()
 folio_tag.mesh=q
 paper=StandardMaterial3D.new()
 paper.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 paper.albedo_texture=PRINT
 paper.albedo_color=Color("dfd0b1")
 folio_tag.material_override=paper
 parcel.add_child(folio_tag)
 folio_tag.position.y=.027
 folio_tag.rotation.x=-PI*.5
 helper=STUD.new()
 add_child(helper)
 helper.keep_original_materials=true
 worker=helper.cast("Characters_Sam",A,1.76,0.,"Walk")
 bulb=world.light(Vector3(0,.84,0),"f5c99f",.57,2.2)
 bulb.shadow_enabled=false
 seek(893.)

func cart_route(h:float)->Vector3:
 return A.lerp(TURN,h).lerp(TURN.lerp(B,h),h)

func walk(t:float)->Array:
 var move:=smoothstep(909.1,922.14,t)
 var footprint:=cart_route(move)
 var tangent:=(cart_route(minf(1.,move+.024))-cart_route(maxf(0.,move-.024))).normalized()
 trolley.position=footprint
 trolley.rotation.y=atan2(tangent.x,tangent.z)
 var stride:=0.
 var prev:=A
 for j in range(1,11):
  var current:=cart_route(move*float(j)/10.)
  stride+=prev.distance_to(current)
  prev=current
 for wheel in wheels:wheel.rotation.x=-stride/.116
 return [stride,tangent]

func wrist(weight:float,aim:Vector3)->void:
 if weight<.002:return
 var skeleton:=worker.find_children("*","Skeleton3D",true,false)
 if skeleton.is_empty():return
 var rig:=skeleton[0] as Skeleton3D
 rig.force_update_all_bone_transforms()
 var b0:=rig.find_bone("UpperArm.L")
 var b1:=rig.find_bone("LowerArm.L")
 var b2:=rig.find_bone("Middle1.L")
 if mini(b0,mini(b1,b2))<0:return
 var shoulder:=rig.get_bone_global_pose(b0)
 var elbow:=rig.get_bone_global_pose(b1)
 var hand:=rig.get_bone_global_pose(b2)
 var upper:=elbow.origin-shoulder.origin
 var lower:=hand.origin-elbow.origin
 var to:=hand.origin.lerp(rig.to_local(aim),weight)-shoulder.origin
 if to.length()<.05 or minf(upper.length(),lower.length())<.01:return
 var axis:=to.normalized()
 var d:=clampf(to.length(),absf(upper.length()-lower.length())+.02,upper.length()+lower.length()-.02)
 var h:=(upper.length_squared()-lower.length_squared()+d*d)/(2.*d)
 var bend:=upper.slide(axis)
 if bend.length()<.005:bend=Vector3.DOWN.slide(axis)
 var hinge:=shoulder.origin+axis*h+bend.normalized()*sqrt(maxf(0.,upper.length_squared()-h*h))
 shoulder.basis=Basis(Quaternion(upper.normalized(),(hinge-shoulder.origin).normalized()))*shoulder.basis
 elbow.basis=Basis(Quaternion(lower.normalized(),(shoulder.origin+axis*d-hinge).normalized()))*elbow.basis
 elbow.origin=hinge
 rig.set_bone_global_pose(b0,shoulder)
 rig.force_update_all_bone_transforms()
 rig.set_bone_global_pose(b1,elbow)

func seek(t:float)->void:
 var pose:=walk(t)
 var along:Vector3=pose[1]
 var distance:float=pose[0]
 var pickup:=smoothstep(922.44,923.96,t)
 var leave:=smoothstep(924.1,927.42,t)
 var lower:=smoothstep(927.45,929.45,t)
 var at:=trolley.to_global(Vector3(.15,.644,.081))
 var body:=trolley.position-.72*along
 var sidestep:=Vector3(-2.31,.025,7.32)
 var desk_edge:=Vector3(-4.02,.025,7.12)
 worker.position=body.lerp(sidestep,pickup).lerp(desk_edge,leave)
 var face:=atan2(along.x,along.z)
 worker.rotation.y=lerp_angle(face,-2.16,pickup)
 worker.rotation.y=lerp_angle(worker.rotation.y,-1.47,leave)
 worker.rotation.y=lerp_angle(worker.rotation.y,3.10,lower)
 worker.set_meta("route_clock",maxf(0.,t-909.1))
 worker.set_meta("stride_cycles",(distance+1.4*leave)/1.31)
 var walking:bool=(t>909.18 and t<922.09) or (t>924.13 and t<927.37)
 worker.set_meta("route_idle",&"" if walking else &"Idle")
 helper.run(t-893.)
 var under_arm:=worker.position+Vector3(-.28,1.08,-.28)
 carriage.global_position=at.lerp(under_arm,pickup).lerp(DESK,lower)
 carriage.global_rotation=Vector3(.13*sin(pickup*PI)+.17*leave*(1.-lower),trolley.rotation.y*(1.-pickup)-1.04*pickup+.72*lower,.10*(pickup-lower))
 var handoff:=smoothstep(922.31,922.78,t)*(1.-smoothstep(929.13,929.67,t))
 var push:=smoothstep(908.77,909.59,t)*(1.-smoothstep(921.77,922.29,t))
 if push>handoff:wrist(push*.86,trolley.to_global(Vector3(.16,.995,-.452)))
 else:wrist(handoff,carriage.to_global(Vector3(.119,.027,.039)))
 bulb.global_position=trolley.position+Vector3(-.13,1.47,-.22)
 bulb.light_energy=.24+.62*smoothstep(909.2,911.1,t)*(1.-smoothstep(923.96,927.66,t))
