extends SceneTree
const P=preload("res://press/physical14.gd")

func _initialize():
 call_deferred("_test")

func _test():
 var envelopes := 0
 for n in 20:
  var is_paper := n>0
  var half:=Vector3(.23,.145,.012) if is_paper else Vector3(.48,.422,.54)
  var start:=Vector3(-.57,1.49,-2.62) if is_paper else Vector3(-.62,1.52,-2.7)
  var v:=Vector3(2.85,7.15,-1.03)
  if is_paper:
   v=Vector3(sin(n)*2.5,3.+n*.25,cos(n)*1.8)
   envelopes+=1
  var poses:=P.trajectory(start,v,Vector3(.6,-.62,4.2),half,-3.48,is_paper)
  var samples := []
  for k in 540:
   var t:=k/120.+.0017
   var pose:=P.at(poses,t,half,-3.48)
   assert(pose.is_finite())
   assert(pose.origin.y-P.support_y(pose.basis.get_euler(),half)>=P.floor_height(pose.origin.x,pose.origin.z,-3.48)-.0001)
   samples.append(pose)
  for k in range(539,-1,-1):
   assert(samples[k].is_equal_approx(P.at(poses,k/120.+.0017,half,-3.48)))
  assert(poses[-1].origin.distance_to(poses[-3].origin)<.025)
 var scene:=Node3D.new()
 root.add_child(scene)
 var solid:=StaticBody3D.new()
 scene.add_child(solid)
 var shape:=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(2.2,2.4,.74)
 solid.add_child(shape)
 shape.position=Vector3(0,1.2,0)
 shape.rotation.y=.4
 var unblocked:=Vector3(0,1.66,4.)
 assert(P.camera_clear(unblocked,solid).is_equal_approx(unblocked))
 var collision_point:=shape.to_global(Vector3(0,.35,.21))
 var cleared:=shape.to_local(P.camera_clear(collision_point,solid))
 assert(cleared.z > shape.shape.size.z*.5+.19)
 var market:=Node3D.new()
 scene.add_child(market)
 var wagon:=Node3D.new()
 wagon.set_meta("role","Prop_Wagon")
 wagon.position=Vector3(2,0,1)
 market.add_child(wagon)
 var mesh:=MeshInstance3D.new()
 mesh.mesh=BoxMesh.new()
 mesh.mesh.size=Vector3(1.,.85,1.32)
 mesh.position.y=.425
 wagon.add_child(mesh)
 var blocks:=P.market_shapes(market)
 assert(blocks.size()==1)
 var from:=Vector3(0,1.63,1)
 var occupied:=Vector3(1.6,1.63,1)
 assert(not P.market_clear(from,occupied,blocks))
 assert(P.market_clear(occupied,from,blocks))
 assert(P.market_clear(from,Vector3(0,1.63,2),blocks))
 print("PHYSICS-PASS 20 debris tracks including ",envelopes," envelopes; 10800 gravity/support samples monotonic AND reverse; camera OBB; market blocker enter/escape")
 quit()
