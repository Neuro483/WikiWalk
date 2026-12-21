extends Node3D
## World objects imported from the original Uplink demo. Fixed story-time motion.
var crab:Node3D
var motor:AnimationPlayer
var body_basis:Basis
var ground_pivot:float

func install(w:Node3D)->void:
 name="UplinkProps1550"
 w.add_child(self)
 crab=preload("res://art/goldsrc1550/uplink-headcrab.glb").instantiate()
 add_child(crab)
 crab.basis=Basis(Vector3(0,0,1),Vector3(-1,0,0),Vector3(0,-1,0)).scaled(Vector3.ONE*.61)
 crab.position=Vector3(2.449,2.44,-4.05)
 body_basis=crab.basis
 var lowest:=INF
 for part in crab.find_children("*","MeshInstance3D",true,false):
  var mesh:=part as MeshInstance3D
  var local:Transform3D=crab.global_transform.affine_inverse()*mesh.global_transform
  var aligned: AABB=Transform3D(body_basis,Vector3.ZERO)*local*mesh.get_aabb()
  lowest=minf(lowest,aligned.position.y)
 ground_pivot=.029-lowest if is_finite(lowest) else .18
 var players=crab.find_children("*","AnimationPlayer",true,false)
 if not players.is_empty():motor=players[0] as AnimationPlayer
 var bar:Node3D=preload("res://art/goldsrc1550/uplink-crowbar.glb").instantiate()
 add_child(bar)
 bar.position=Vector3(1.33,.012,-5.24)
 bar.scale=Vector3.ONE*.67
 bar.rotation.y=-.48
 for body in [crab,bar]:
  for n in body.find_children("*","MeshInstance3D",true,false):
   for j in n.mesh.get_surface_count():
    var material=n.mesh.surface_get_material(j) as StandardMaterial3D
    if material:
     material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
     material.roughness=.83

func sample(t:float)->void:
 # An actual crawl from the dark recess, drop to the paving, then a
 # retreat along the aisle. Never vanish over the open stone.
 var approach:=smoothstep(613.94,616.42,t)
 var drop:float=clampf((t-616.42)/.51,0.,1.)
 var run:=smoothstep(616.97,620.8,t)
 var settle:float=maxf(0.,1.-absf(t-617.04)*10.)
 var start:=Vector3(2.93,2.52,-6.76).lerp(Vector3(2.28,2.49,-4.18),approach)
 var floor:=Vector3(2.15,ground_pivot,-4.04).lerp(Vector3(1.05,ground_pivot,-10.68),run)
 crab.position=start.lerp(floor,drop*drop)
 crab.position.y+=.072*settle*(1.-settle)
 crab.basis=Basis(Vector3.UP,-.66*run)*body_basis
 if motor and motor.has_animation("walk"):
  if motor.current_animation!="walk":motor.play("walk")
  motor.pause()
  var phase:=approach*.77+run*2.39
  motor.seek(fposmod(phase,motor.get_animation("walk").length),true)
