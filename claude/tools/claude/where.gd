extends SceneTree
## Где стоит камера: --headless -s res://tools/claude/where.gd -- --times=726.8,728.6
func _initialize()->void:_go.call_deferred()
func _go()->void:
 var times:=""
 for a in OS.get_cmdline_user_args():
  if a.begins_with("--times="):times=a.trim_prefix("--times=")
 var film:Node=load("res://main.tscn").instantiate()
 root.add_child(film)
 await process_frame
 film.set_process(false)
 film.set_physics_process(false)
 film.started=true
 film.quick=true
 for s in times.split(",",false):
  film.timer=float(s)
  film.draw_take(float(s))
  var x:Transform3D=film.eye.global_transform
  print("AT %7.2f eye %s fwd %s fov %.1f"%[float(s),str(x.origin.snapped(Vector3.ONE*.01)),str((-x.basis.z).snapped(Vector3.ONE*.001)),film.eye.fov])
 quit()
