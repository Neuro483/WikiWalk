extends SceneTree
const C=preload("res://press/paris1627/city.gd")
func _initialize():call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.started=true
 g.film=true
 g.quick=true
 g.set_process(false)
 g.set_physics_process(false)
 if not "--live-paris" in OS.get_cmdline_user_args():
  for j in 240:
   if ResourceLoader.load_threaded_get_status(C.BAKED)==ResourceLoader.THREAD_LOAD_LOADED:break
   await process_frame
 var t:=538.48
 var start:=Time.get_ticks_usec()
 g.timer=t
 g.draw_take(t)
 var ms:float=(Time.get_ticks_usec()-start)*.001
 var city:Node3D=g.cutaways[12].get_node("ParisCity1627")
 print("PARIS_BUILD_MS ",ms," FIXED ",city.fixed_meshes)
 print("CAM ",g.eye.global_transform)
 var arr:=[]
 for n in city.get_children():
  if n is MeshInstance3D and n.mesh is ArrayMesh:
   var mesh:Mesh=n.mesh
   for i in mesh.get_surface_count():
    var parts:Array=mesh.surface_get_arrays(i)
    arr.append([n.name,var_to_bytes(parts).hex_encode().sha256_text()])
 print("HASH ",str(arr).sha256_text()," COUNT ",arr.size()," BRIDGES ",city.get_children().filter(func(n):return str(n.name).begins_with("SeineStoneBridge")).size())
 quit()
