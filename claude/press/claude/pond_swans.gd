extends Node3D
## Лебеди из шин ушли со двора и плавают в пруду. Отражаются в той же воде.
const DIR:="res://art/claude/yard/"
var cards:Array[Node3D]=[]
var middle:=Vector3.ZERO
var round_:=3.
var size:=1.

func setup(centre:Vector3,radius:float,scale_:float)->void:
 name="TyreSwans"
 middle=centre
 round_=radius
 size=scale_
 for spec in [["swan_white.webp",1.12,.92],["swan_black.webp",1.55,1.5]]:
  var t:Texture2D=load(DIR+String(spec[0]))
  var q:=QuadMesh.new()
  q.size=Vector2(float(spec[1]),float(spec[1])*t.get_height()/t.get_width())*size
  var m:=ShaderMaterial.new()
  m.shader=load("res://press/claude/photo_wall.gdshader")
  m.set_shader_parameter("photo",t)
  m.set_shader_parameter("gain",spec[2])
  m.set_shader_parameter("two_sided",1.)
  m.set_shader_parameter("low",Color(.84,.76,.76))
  m.set_shader_parameter("high",Color(.74,.72,.92))
  var hold:=Node3D.new()
  add_child(hold)
  var n:=MeshInstance3D.new()
  n.mesh=q
  n.material_override=m
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  hold.add_child(n)
  n.position.y=q.size.y*.5-.075*size
  hold.set_meta("wide",q.size)
  cards.append(hold)

func place(i:int,t:float)->Vector3:
 var a:=t*.085+i*.62+.35*sin(t*.11+i)
 var r:=round_*(1.+.16*sin(t*.13+i*2.1))
 return middle+Vector3(cos(a)*r,.010*sin(t*1.7+i*2.),sin(a)*r)

func sample(t:float,eye:Vector3)->void:
 var at:=PackedVector4Array()
 var wide:=PackedVector4Array()
 for i in cards.size():
  var p:=place(i,t)
  var q:=place(i,t+.4)-place(i,t-.4)
  var hold:=cards[i]
  hold.position=p
  var look:=to_local(eye)-p
  # the photograph shows them swimming to the left; turn it over when they swim to the right
  var right:=Vector3(look.z,0,-look.x).normalized()
  var flip:=-1. if q.dot(right)>0. else 1.
  hold.rotation=Vector3(0,atan2(look.x,look.z),.028*sin(t*1.3+i*1.7))
  hold.scale=Vector3(flip,1,1)
  var world:=to_global(p)
  var s:Vector2=hold.get_meta("wide")
  at.append(Vector4(world.x,world.y,world.z,flip))
  wide.append(Vector4(s.x,s.y,.075*size,1.))
 for m in load("res://press/pond_grounds0946.gd").waters:
  if m is ShaderMaterial:
   m.set_shader_parameter("swan_at",at)
   m.set_shader_parameter("swan_size",wide)
   m.set_shader_parameter("ring_a",Vector4(at[0].x,at[0].z,floorf(t/2.6)*2.6,.22))
   m.set_shader_parameter("ring_b",Vector4(at[1].x,at[1].z,floorf((t+1.3)/2.6)*2.6-1.3,.22))
