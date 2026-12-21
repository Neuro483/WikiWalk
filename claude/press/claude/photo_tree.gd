extends RefCounted
## Настоящие осенние деревья из панорам Poly Haven вместо плоских силуэтов.
const KINDS=["oak2","chestnut","maple","beech","elm","oak","ash","bare","willow","locust"]
const SHADER=preload("res://press/claude/photo_tree.gdshader")
static var inks:={}
static var shapes:={}

static func ink(kind:String)->ShaderMaterial:
 if not inks.has(kind) or not is_instance_valid(inks[kind]):
  var m:=ShaderMaterial.new()
  m.shader=SHADER
  m.set_shader_parameter("tree",load("res://art/claude/pond/tree_%s.webp"%kind))
  inks[kind]=m
 return inks[kind]

static func plant(parent:Node3D,at:Vector3,height:float,pick:int,tone:=Color.WHITE,mirror:=false)->MeshInstance3D:
 var kind:String=KINDS[posmod(pick,KINDS.size())]
 var m:=ink(kind)
 var tex:Texture2D=m.get_shader_parameter("tree")
 var wide:=height*tex.get_width()/float(tex.get_height())*.5
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for c in [[-1,0],[1,0],[1,1],[-1,0],[1,1],[-1,1]]:
  tool.set_color(tone)
  tool.set_uv(Vector2((c[0]*(-.5 if mirror else .5))+.5,1.-c[1]))
  tool.add_vertex(Vector3(c[0]*wide,c[1]*height,0.))
 var n:=MeshInstance3D.new()
 n.name="PhotoTree_"+kind
 n.mesh=tool.commit()
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.custom_aabb=AABB(Vector3(-wide,-.2,-wide),Vector3(wide*2.,height+.4,wide*2.))
 parent.add_child(n)
 n.position=at
 return n
