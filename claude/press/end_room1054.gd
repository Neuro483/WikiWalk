extends RefCounted

# A quiet service side of the same room: no extra graphic on the monitor.
const BOARDS=preload("res://press/plank_flooring_04.png")
func dress(w:Node3D)->void:
 var boards:=StandardMaterial3D.new()
 boards.albedo_texture=BOARDS
 boards.albedo_color=Color("63505a")
 boards.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 boards.uv1_scale=Vector3(3.2,2.0,1.0)
 var panels:Array[Vector3]=[Vector3(-2.77,1.11,6.65),Vector3(2.77,1.11,6.65),Vector3(0,4.76,3.8)]
 for i in panels.size():
  var board:=MeshInstance3D.new()
  var form:=BoxMesh.new()
  form.size=Vector3(4.12,2.14,.095) if i<2 else Vector3(9.60,.14,5.74)
  board.mesh=form
  board.material_override=boards
  w.add_child(board)
  board.position=panels[i]
 for i in [-1,1]:
  w.box(float(i)*.68,1.05,6.63,.105,2.1,.19,"49353a")
 w.box(0,2.16,6.65,1.49,.12,.19,"49353a")
 w.box(0,1.05,6.666,1.24,2.0,.085,"3d353b")
 w.box(.48,1.02,6.56,.074,.04,.05,"75604d")
 w.box(-2.55,2.32,6.55,1.88,.085,.35,"594452")
 w.box(-2.55,2.76,6.55,1.88,.085,.35,"594452")
 for i in 12:
  var y:=2.47+.44*float(i >= 6)
  var x:=-3.28+float(i%6)*.24
  w.box(x,y,6.55,.14,.23,.17,["4d384b","483955","584734"][i%3])
 w.light(Vector3(-2.65,2.93,6.22),"c08e7d",.95,3.2)
 w.light(Vector3(0,.14,6.33),"7d7398",.46,2.2)
