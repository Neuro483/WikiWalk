extends Node3D
## Side doors on the gallery balcony: both fit around, not across, the route.
const STUDIO=preload("res://studio.gd")
const S=preload("res://art/surface914/surfaces.gd")
var hinge: Node3D
var actor: Node3D
var rig: Skeleton3D
var head_index := -1
var rest_head := Quaternion.IDENTITY
var player_anim: AnimationPlayer
var glow: StandardMaterial3D
var plinth: StandardMaterial3D
var timer_trigger:=0.
var which:=0
var state:=0.
var studio: Node3D
var doorway_light: OmniLight3D
var hull: StaticBody3D

func wood(c:String,tag:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.emission_enabled=true
 m.emission=Color(c)
 m.emission_energy_multiplier=.24
 S.apply(m,tag,1.5)
 return m

func beam(parent:Node3D,p:Vector3,s:Vector3,m:Material,solid:=false)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var geom:=BoxMesh.new()
 geom.size=s
 n.mesh=geom
 n.material_override=m
 parent.add_child(n)
 n.position=p
 if solid:
  var c:=CollisionShape3D.new()
  var h:=BoxShape3D.new()
  h.size=s
  c.shape=h
  hull.add_child(c)
  c.position=p
 return n

func install(parent:Node3D,i:int) -> void:
 parent.add_child(self)
 name="BalconyHatch%d"%i
 which=i
 position=[Vector3(13.13,12.,-6.02),Vector3(19.14,12.,-5.22)][i]
 rotation.y=-1.52 if i==0 else -1.61
 timer_trigger=519.92 if i==0 else 523.00
 hull=StaticBody3D.new()
 hull.collision_layer=1
 hull.collision_mask=0
 add_child(hull)
 var wall:=wood("654938" if i==0 else "587b70","wood" if i==0 else "metal")
 plinth=wood("c39165" if i==0 else "a1b3a5","wood" if i==0 else "tile")
 glow=wood("e89861","metal")
 # The jamb keeps its original front line; the recess gains the
 # depth needed for the person, the inward leaf and a little headroom.
 for x in [-.60,.60]:
  beam(self,Vector3(x,1.14,-.49),Vector3(.23,2.38,1.17),wall,true)
  beam(self,Vector3(x,1.11,.115),Vector3(.14,2.20,.12),plinth)
 beam(self,Vector3(0,2.30,-.42),Vector3(1.38,.29,1.30),wall,true)
 beam(self,Vector3(0,.01,-.41),Vector3(1.33,.083,1.31),plinth)
 beam(self,Vector3(0,1.10,-1.13),Vector3(1.28,2.2,.11),wall,true)
 hinge=AnimatableBody3D.new()
 hinge.sync_to_physics=false
 hinge.collision_layer=1
 hinge.collision_mask=0
 hinge.name="PhysicalHinge"
 add_child(hinge)
 hinge.position=Vector3(-.48,.06,.12)
 beam(hinge,Vector3(.478,1.04,0),Vector3(.955,2.063,.087),wall)
 var leaf_shape:=BoxShape3D.new()
 leaf_shape.size=Vector3(.955,2.063,.087)
 var leaf_collision:=CollisionShape3D.new()
 leaf_collision.name="CollisionShape3D"
 hinge.add_child(leaf_collision)
 leaf_collision.shape=leaf_shape
 leaf_collision.position=Vector3(.478,1.04,0)
 for y in [.31,.96,1.78]:beam(hinge,Vector3(.48,y,.049),Vector3(.88,.095,.028),plinth)
 beam(hinge,Vector3(.83,1.10,.081),Vector3(.09,.17,.07),glow)

 doorway_light=OmniLight3D.new()
 add_child(doorway_light)
 doorway_light.position=Vector3(.35,1.80,-.18)
 doorway_light.light_color=Color("f9bb79" if i==0 else "a4e1f3")
 doorway_light.light_energy=.105
 doorway_light.omni_range=2.7
 if is_inside_tree():install_actor()
 else:tree_entered.connect(install_actor,CONNECT_ONE_SHOT)

func install_actor()->void:
 if is_instance_valid(actor):return
 var i=which
 studio=STUDIO.new()
 add_child(studio)
 actor=studio.cast("cast914/Characters_Anne" if i==0 else "cast914/Rabbit_Grey",Vector3(.12,.054,-.52),1.69 if i==0 else 1.53,0.,"Idle")
 var bones:=actor.find_children("*","Skeleton3D",true,false)
 if not bones.is_empty():
  rig=bones[0] as Skeleton3D
  for candidate in ["Head","head","Bip01 Head"]:
   var b:=rig.find_bone(candidate)
   if b>=0:
    head_index=b
    rest_head=rig.get_bone_pose_rotation(b)
    break
 var anims:=actor.find_children("*","AnimationPlayer",true,false)
 if not anims.is_empty():player_anim=anims[0] as AnimationPlayer
 actor.position=Vector3(.29,.054,-.83)

func follow(p:Vector3,f:float,t:float) -> void:
 if not is_instance_valid(actor):return
 state=f
 hinge.rotation.y=1.38*f
 doorway_light.light_energy=.105+.94*f
 # Wait behind the swept end of the inward leaf. On closing, take
 # the same route back before the door cuts through the actor's chest.
 var peek:=smoothstep(.69,.98,f)
 actor.position=Vector3(lerpf(.29,.18+.05*which,peek),.054,lerpf(-.83,-.06,peek))
 studio.run(t)
 var v:=to_local(p)-actor.position
 var yaw:=clampf(atan2(v.x,v.z),-.88,.88)
 actor.rotation.y=yaw*.78
 actor.rotation.z=(.115 if which==0 else -.065)*peek
 if rig and head_index>=0:
  var ratio:=clampf(atan2(v.y-1.42,maxf(.16,Vector2(v.x,v.z).length())),.0,.22)
  rig.set_bone_pose_rotation(head_index,rest_head*Quaternion(Vector3.UP,yaw*.22)*Quaternion(Vector3.RIGHT,-ratio))
 glow.emission_energy_multiplier=.24+.36*f

func authored(p:Vector3,t:float)->void:
 var trigger:=timer_trigger
 if which==0:
  # On the authored loft crossing only, seat the first hatch on the
  # unused, floor-supported lateral landing rather than the old route.
  position=Vector3(8.68,12.,-5.67)
  trigger=468.56
 var f:=smoothstep(trigger,trigger+.72,t)*(1.-smoothstep(trigger+1.76,trigger+2.38,t))
 follow(p,f,t)

func nearby_eye(p:Vector3,dt:float,t:float)->void:
 var v:=to_local(p)
 var f:float=1.-smoothstep(2.15,5.15,v.length()) if v.z>-.10 else 0.
 follow(p,move_toward(state,f,dt*1.83),t)
