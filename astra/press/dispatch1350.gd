extends Node3D
## Same physical dispatch slip, with its paper clip, on both sides of the cut.
const NAME="DictionaryDispatch1350"
var sheet:Node3D
static func attach(to:Node3D):
 var memo=to.get_node_or_null(NAME)
 if memo:return memo
 memo=load("res://press/dispatch1350.gd").new()
 memo.name=NAME
 to.add_child(memo)
 memo.build()
 return memo
func solid(parent:Node3D,p:Vector3,d:Vector3,tint:Color):
 var m=MeshInstance3D.new()
 var cube=BoxMesh.new()
 cube.size=d
 m.mesh=cube
 var mat=StandardMaterial3D.new()
 mat.albedo_color=tint
 mat.roughness=.9
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.material_override=mat
 parent.add_child(m)
 m.position=p
func build():
 sheet=Node3D.new()
 add_child(sheet)
 solid(sheet,Vector3.ZERO,Vector3(.66,.38,.018),Color("e7d8ac"))
 solid(sheet,Vector3(-.25,.134,.017),Vector3(.065,.13,.019),Color("90715d"))
 for row in 3:
  solid(sheet,Vector3(-.02,-.023-.034*row,.016),Vector3(.43-.047*row,.006,.003),Color("a69275"))
 var text=Label3D.new()
 text.text="esquivalience"
 text.font_size=38
 text.pixel_size=.0017
 text.outline_size=0
 text.modulate=Color("2e272c")
 sheet.add_child(text)
 text.position=Vector3(.02,.064,.016)
func seek(t:float, incoming:bool):
 visible=t>=175.60 and t<183.26
 if not visible:return
 if incoming:
  var f=smoothstep(179.15,183.26,t)
  sheet.position=Vector3(22.13,8.02,-11.80).lerp(Vector3(29.48,6.51,-6.22),f)
  sheet.rotation=Vector3(-.27,-2.33,.12+.17*sin(PI*f))
 else:
  var f=smoothstep(175.60,179.15,t)
  sheet.position=Vector3(.10,2.77,-3.59).lerp(Vector3(-.14,1.54,-.27),f)
  sheet.rotation=Vector3(-.28,0,.12*sin(PI*f)+.12)
func focus()->Vector3:
 return sheet.global_position
