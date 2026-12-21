extends SceneTree
## Быстрый просмотр моделей: -s res://tools/claude/preview_models.gd -- --out=<файл.png> --list=res://a.gltf,res://b.gltf
func _initialize()->void:_go.call_deferred()
func _go()->void:
 var arg:={}
 for a in OS.get_cmdline_user_args():
  var kv:=a.trim_prefix("--").split("=",true,1)
  if kv.size()==2:arg[kv[0]]=kv[1]
 var files:=String(arg.get("list","")).split(",",false)
 var env:=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR
 env.environment.background_color=Color("5a6276")
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color.WHITE
 env.environment.ambient_light_energy=.75
 root.add_child(env)
 var sun:=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-35,-25,0)
 root.add_child(sun)
 for i in files.size():
  var n:Node3D=load(files[i]).instantiate()
  var hold:=Node3D.new()
  root.add_child(hold)
  hold.add_child(n)
  var box:=AABB()
  var first:=true
  for m in n.find_children("*","MeshInstance3D",true,false):
   var b:AABB=m.global_transform*m.get_aabb()
   box=b if first else box.merge(b)
   first=false
  var s:=1.6/maxf(box.size.x,maxf(box.size.y,box.size.z))
  hold.scale=Vector3.ONE*s
  hold.position=Vector3((i%4-1.5)*2.,-floorf(i/4.)*2.+1.,0)-box.get_center()*s
  print(files[i].get_file()," ",box.size," ",n.find_children("*","MeshInstance3D",true,false).map(func(q):return q.name))
 var cam:=Camera3D.new()
 root.add_child(cam)
 cam.position=Vector3(0,.0,7.4)
 cam.fov=33.
 cam.make_current()
 for i in 4:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(arg.out)
 quit()
