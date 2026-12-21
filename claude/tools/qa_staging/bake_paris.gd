extends SceneTree
# Bake only immutable authored geometry from the live Paris scene. Dynamic
# particles, lamps, carts, destruction and their scene nodes remain live.
func _initialize():call_deferred("run")
func run():
 var project=load("res://main.tscn").instantiate()
 root.add_child(project)
 await process_frame
 project.started=true
 project.quick=true
 project.set_process(false)
 project.set_physics_process(false)
 var t:=538.48
 project.timer=t
 project.draw_take(t)
 var city=project.cutaways[12].get_node("ParisCity1627")
 var surface_names:Array[String]=[]
 var holder:=Node3D.new()
 holder.name="ParisAuthoredMeshes"
 for n in city.get_children():
  if not n is MeshInstance3D or not n.mesh is ArrayMesh:continue
  # The city generator names each static batch exactly as a role.
  if not ["Quay","Road","Terrace","Façade","Facade","Glass","Tiles","Tiles Bat Plug","Brick","Metal","Wood","Tiles Light","Tiles Dark","Tiles Trim","Tiles Break Rim"].has(str(n.name)):continue
  var entry:=MeshInstance3D.new()
  entry.name=n.name
  entry.mesh=n.mesh
  entry.transform=n.transform
  holder.add_child(entry)
  entry.owner=holder
  var body:PackedVector3Array=n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  surface_names.append("%s:%d"%[entry.name,body.size()])
 print("BAKE ",surface_names)
 var packed:=PackedScene.new()
 if packed.pack(holder)!=OK or surface_names.size()<5:quit(3);return
 var result=ResourceSaver.save(packed,OS.get_cmdline_user_args()[0],ResourceSaver.FLAG_COMPRESS)
 holder.free()
 quit(result)
