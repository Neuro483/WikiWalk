extends RefCounted
# The two genuine base sheets remain untouched. Pencil strokes share a single
# authored, notched outline; the copy uses the same points with a later start.
const INK:=Color("2e4750")
const LIGHT_INK:=Color("f4dda1")
const SHAPE:=[Vector2(-.37,.11),Vector2(-.21,.38),Vector2(.16,.33),Vector2(.06,.13),Vector2(.37,.04),Vector2(.22,-.28),Vector2(-.14,-.34),Vector2(-.29,-.16),Vector2(-.37,.11)]
const CENTRE:=Vector3(.20,.99,.087)
var pages:Array[Node3D]=[]
var strokes:Array[Array]=[]
var borders:Array[Array]=[]
var fills:Array[MeshInstance3D]=[]
var pen:Node3D

func ink(room,parent:Node3D,p:Vector3,s:Vector3,c:Color)->MeshInstance3D:
 return room.block(parent,p,s,c.to_html(false))

func setup_pen(room:Node3D)->void:
 pen=Node3D.new()
 pen.name="TheSameMappingPen"
 room.add_child(pen)
 var nib:=ink(room,pen,Vector3(.018,.049,.008),Vector3(.052,.15,.033),Color("c4ae77"))
 nib.rotation.z=-.42
 var barrel:=ink(room,pen,Vector3(.06,.181,.018),Vector3(.067,.232,.057),Color("766047"))
 barrel.rotation.z=-.32
 preload("res://art/surface914/surfaces.gd").apply(barrel.material_override,"wood",1.24)
 var badge:=ink(room,pen,Vector3(.101,.282,.020),Vector3(.078,.039,.061),Color("a7a086"))
 badge.rotation.z=-.32
 pen.hide()

func attach(room:Node3D,page:Node3D)->void:
 if not pen:setup_pen(room)
 pages.append(page)
 var root:=Node3D.new()
 page.add_child(root)
 root.name="CopiedFalseBoundary"
 root.position=CENTRE
 var outer:Array=[]
 var line:Array=[]
 for i in range(SHAPE.size()-1):
  outer.append(ink(room,root,Vector3.ZERO,Vector3(1.,.092,.014),LIGHT_INK))
  line.append(ink(room,root,Vector3.ZERO,Vector3(1.,.049,.015),INK))
 borders.append(outer)
 strokes.append(line)
 var poly:=SurfaceTool.new()
 poly.begin(Mesh.PRIMITIVE_TRIANGLES)
 var points:=PackedVector2Array(SHAPE.slice(0,SHAPE.size()-1))
 for id in Geometry2D.triangulate_polygon(points):
  poly.add_vertex(Vector3(points[id].x,points[id].y,0))
 var fill:=MeshInstance3D.new()
 fill.mesh=poly.commit()
 var mat:=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 fill.material_override=mat
 root.add_child(fill)
 fills.append(fill)
 root.hide()

func local_point(p:Vector2,z:float)->Vector3:
 return CENTRE+Vector3(p.x,p.y,z)

func pen_tip(run:float)->Vector2:
 var f:=clampf(run,0.,.9999)*(SHAPE.size()-1)
 var i:=floori(f)
 return SHAPE[i].lerp(SHAPE[i+1],f-i)

func sample(room:Node3D,t:float)->void:
 var drives:=[smoothstep(131.36,133.54,t),smoothstep(135.64,138.20,t)]
 for j in pages.size():
  var f:float=drives[j]
  fills[j].get_parent().visible=f>.002 and t<142.10
  var cover:=smoothstep(.77,1.,f)
  fills[j].visible=cover>.01
  fills[j].material_override.albedo_color=Color(.13,.25,.27,.68*cover)
  for i in strokes[j].size():
   var start:Vector2=SHAPE[i]
   var next:Vector2=SHAPE[i+1]
   var q:=clampf(f*strokes[j].size()-i,0.,1.)
   for offset in 2:
    var node:MeshInstance3D=strokes[j][i] if offset else borders[j][i]
    node.visible=q>.006
    if not node.visible:continue
    var centre:=start.lerp(next,q*.5)
    node.position=Vector3(centre.x,centre.y,.031+.016*offset)
    node.rotation.z=(next-start).angle()
    node.scale.x=start.distance_to(next)*q+.018
 pen.visible=t>=131.08 and t<138.66
 if pen.visible:
  var left:Vector3=pages[0].to_global(local_point(pen_tip(drives[0]),.071))
  var right:Vector3=pages[1].to_global(local_point(pen_tip(drives[1]),.071))
  var flight:=smoothstep(133.55,135.58,t)
  pen.position=room.to_local(left.lerp(right,flight))+Vector3(.0,sin(flight*PI)*.33,.16*sin(flight*PI))
  pen.rotation.z=-.075+.25*sin(t*5.)*sin(drives[0]*PI+drives[1]*PI)
