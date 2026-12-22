extends SceneTree
## Высота поверхности под заданными точками мира: -- --world=1 --at=341 --pts="24:0,19:10"
func _init()->void:_go.call_deferred()
func _go()->void:
 var world:=1
 var at:=341.
 var top:=8.
 var pts:=[]
 for a in OS.get_cmdline_user_args():
  if a.begins_with("--world="):world=int(a.trim_prefix("--world="))
  if a.begins_with("--at="):at=float(a.trim_prefix("--at="))
  if a.begins_with("--top="):top=float(a.trim_prefix("--top="))
  if a.begins_with("--pts="):
   for p in a.trim_prefix("--pts=").split(","):
    var q:=p.split(":")
    pts.append(Vector2(float(q[0]),float(q[1])))
 var take=load("res://take.gd").new()
 root.add_child(take)
 await process_frame
 take.draw_take(at)
 var soup:=[]
 for m:MeshInstance3D in take.locs[world].find_children("*","MeshInstance3D",true,false):
  if not m.is_visible_in_tree() or not m.mesh or m.mesh is QuadMesh:continue
  var g:=m.global_transform
  var box:=g*m.mesh.get_aabb()
  var near:=false
  for p:Vector2 in pts:
   if p.x>box.position.x-.1 and p.x<box.end.x+.1 and p.y>box.position.z-.1 and p.y<box.end.z+.1:near=true
  if not near:continue
  var tri:=m.mesh.generate_triangle_mesh()
  if tri:soup.append([m,g,tri])
 for p:Vector2 in pts:
  var best:=-1e9
  var who:=""
  for s in soup:
   var inv:Transform3D=(s[1] as Transform3D).affine_inverse()
   var hit:Dictionary=(s[2] as TriangleMesh).intersect_segment(inv*Vector3(p.x,top,p.y),inv*Vector3(p.x,-12.,p.y))
   if hit.is_empty():continue
   var w:Vector3=s[1]*hit.position
   if w.y>best:
    best=w.y
    who=String((s[0] as Node).name)
  print("GROUND %.2f %.2f y %.3f %s"%[p.x,p.y,best,who])
 quit()
