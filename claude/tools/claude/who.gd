extends SceneTree
## Что стоит в кадре: --headless -s res://tools/claude/who.gd -- --at=370 --px=.5:.4,.2:.6 [--fov=] [--deep=4]
## Луч из камеры через точку кадра (0..1), ближайшие видимые сетки с путём и материалом.
func _initialize()->void:_go.call_deferred()
func _go()->void:
 var at:=0.
 var px:=[]
 var deep:=4
 for a in OS.get_cmdline_user_args():
  if a.begins_with("--at="):at=float(a.trim_prefix("--at="))
  if a.begins_with("--deep="):deep=int(a.trim_prefix("--deep="))
  if a.begins_with("--az="): # degrees to the right of the camera and up, for the sphere
   for p in a.trim_prefix("--az=").split(","):
    var q:=p.split(":")
    px.append(Vector3(float(q[0]),float(q[1]),0.))
  if a.begins_with("--px="):
   for p in a.trim_prefix("--px=").split(","):
    var q:=p.split(":")
    px.append(Vector2(float(q[0]),float(q[1])))
 var film:Node=load("res://main.tscn").instantiate()
 root.add_child(film)
 await process_frame
 film.set_process(false)
 film.set_physics_process(false)
 film.started=true
 film.quick=true
 film.timer=at
 film.draw_take(at)
 film.draw_take(at)
 var cam:Transform3D=film.eye.global_transform
 var k:=tan(deg_to_rad(film.eye.fov)*.5)
 print("EYE ",cam.origin.snapped(Vector3.ONE*.01)," fov %.1f"%film.eye.fov)
 var soup:=[]
 for m:MeshInstance3D in film.find_children("*","MeshInstance3D",true,false):
  if m.is_visible_in_tree() and m.mesh:soup.append(m)
 for p in px:
  var dir:=Vector3.ZERO
  if p is Vector3:
   var yaw:=atan2(-cam.basis.z.x,cam.basis.z.z)+deg_to_rad(p.x)
   dir=Vector3(sin(yaw)*cos(deg_to_rad(p.y)),sin(deg_to_rad(p.y)),-cos(yaw)*cos(deg_to_rad(p.y)))
  else:dir=(cam.basis*Vector3((p.x*2.-1.)*k*16./9.,(1.-p.y*2.)*k,-1.)).normalized()
  var hits:=[]
  for m:MeshInstance3D in soup:
   var inv:=m.global_transform.affine_inverse()
   var a:=inv*cam.origin
   var b:=inv*(cam.origin+dir*400.)
   if not m.mesh.get_aabb().grow(.02).intersects_segment(a,b):continue
   var tri:=m.mesh.generate_triangle_mesh()
   if not tri:continue
   var h:Dictionary=tri.intersect_segment(a,b)
   if h.is_empty():continue
   var w:Vector3=m.global_transform*(h.position as Vector3)
   hits.append([cam.origin.distance_to(w),w,m])
  hits.sort_custom(func(u,v):return u[0]<v[0])
  print("PX ",p)
  for h in hits.slice(0,deep):
   var m:MeshInstance3D=h[2]
   var mat:=m.get_active_material(0)
   var skin:=""
   if mat is StandardMaterial3D and mat.albedo_texture:skin=mat.albedo_texture.resource_path.get_file()
   elif mat is ShaderMaterial and mat.shader:skin="shader "+mat.shader.resource_path.get_file()
   print("  HIT %.2f at %s size %s %s | %s"%[h[0],str((h[1] as Vector3).snapped(Vector3.ONE*.01)),str(m.mesh.get_aabb().size.snapped(Vector3.ONE*.01)),str(film.get_path_to(m)).right(90),skin])
 quit()
