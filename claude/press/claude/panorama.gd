extends RefCounted
## Купол и земля из одной настоящей панорамной фотографии.
const SHADER=preload("res://press/claude/panorama.gdshader")

static func build(parent:Node3D,photo:Texture2D,at:Vector3,radius:float,look:Dictionary={},ground:=true)->ShaderMaterial:
 var ink:=ShaderMaterial.new()
 ink.shader=SHADER
 ink.set_shader_parameter("pano",photo)
 for k in look:ink.set_shader_parameter(k,look[k])
 var root:=Node3D.new()
 root.name="RealPanorama"
 parent.add_child(root)
 root.position=at
 var ball:=SphereMesh.new()
 ball.radius=radius
 ball.height=radius*2.
 ball.radial_segments=72
 ball.rings=36
 var sky:=MeshInstance3D.new()
 sky.name="Sky"
 sky.mesh=ball
 sky.material_override=ink
 sky.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(sky)
 if ground:
  var plane:=PlaneMesh.new()
  plane.size=Vector2.ONE*radius*2.
  plane.subdivide_width=8
  plane.subdivide_depth=8
  var floor_:=MeshInstance3D.new()
  floor_.name="Ground"
  floor_.mesh=plane
  floor_.material_override=ink
  floor_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(floor_)
 return ink
