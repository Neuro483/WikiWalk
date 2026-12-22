extends SceneTree
## Свободная камера: посмотреть на сцену в момент t не оттуда, откуда смотрит фильм.
## -s res://tools/claude/free.gd -- --out=DIR --shots="637|0:1.6:5|0:1:-5|60;640|..."
func _initialize()->void:_go.call_deferred()
func _v(s:String)->Vector3:
 var q:=s.split(":")
 return Vector3(float(q[0]),float(q[1]),float(q[2]))
func _go()->void:
 var out:=""
 var shots:=""
 for a in OS.get_cmdline_user_args():
  if a.begins_with("--out="):out=a.trim_prefix("--out=")
  if a.begins_with("--shots="):shots=a.trim_prefix("--shots=")
 var film:Node=load("res://main.tscn").instantiate()
 root.add_child(film)
 await process_frame
 film.set_process(false)
 film.set_physics_process(false)
 film.started=true
 film.quick=true
 var i:=0
 for s in shots.split(";",false):
  var q:=s.split("|")
  var t:=float(q[0])
  for k in 2:
   film.timer=t
   film.draw_take(t)
  film.eye.global_position=_v(q[1])
  film.eye.look_at(_v(q[2]))
  film.eye.fov=float(q[3])
  for k in 3:await process_frame
  await RenderingServer.frame_post_draw
  root.get_viewport().get_texture().get_image().save_jpg(out+"/%03d.jpg"%i,.92)
  i+=1
 quit()
