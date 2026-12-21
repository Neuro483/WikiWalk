extends Node3D
## World-space aerated wake. Advection and camera descent give every drop
## independent parallax; the shallow water is not an animated screen plate.
var knots:Array[Vector3]=[]
var inks:Array[Color]=[]

func install(sea:Node3D)->void:
 sea.add_child(self)
 name="WorldWake1004"
 var pool:=QuadMesh.new()
 pool.size=Vector2.ONE
 var spray:=Shader.new()
 spray.code="shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;uniform vec4 ink:source_color=vec4(0.52,0.77,0.84,0.2);void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.0),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.0),vec4(INV_VIEW_MATRIX[2].xyz*length(MODEL_MATRIX[2].xyz),0.0),MODEL_MATRIX[3]);}void fragment(){ vec2 p=(UV-.5)*vec2(1.0,1.14); float r=length(p); float rim=exp(-abs(r-.31)*51.); float fleck=exp(-dot(p+vec2(.13,.12),p+vec2(.13,.12))*34.); float north=smoothstep(-.4,.15,dot(normalize(p+vec2(.001)),vec2(-.32,-.94))); ALBEDO=ink.rgb; ALPHA=ink.a*(rim*(.17+.77*north)+.32*fleck);}"
 var rng:=RandomNumberGenerator.new()
 rng.seed=5174
 var breaking:Array[Vector3]=[Vector3(-.84,-7.95,-3.18),Vector3(-.17,-9.6,-4.32),Vector3(.62,-10.65,-4.06),Vector3(1.48,-9.23,-4.62),Vector3(.22,-8.7,-3.81),Vector3(-.49,-11.8,-5.24)]
 for i in 57:
  # Mesh avoids allocating a new texture per particle while following camera orientation.
  var node:=MeshInstance3D.new()
  node.mesh=pool
  var m:=ShaderMaterial.new()
  m.shader=spray
  node.material_override=m
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(node)
  dots.append(node)
  var k:=Vector3(rng.randf_range(-4.2,4.2),rng.randf_range(-12.2 if i%2 else -7.0,-1.2),rng.randf_range(-7.3,-1.45))
  knots.append(breaking[i] if i<breaking.size() else k)
  var width:=rng.randf_range(.046,.143)*(1. if i%7 else 1.27)
  node.scale=Vector3.ONE*width
  inks.append(Color(.64,.81,.82,.59) if i<breaking.size() else Color(.43,.66,.72,rng.randf_range(.10,.34)))
 hide()

var dots:Array[MeshInstance3D]=[]
func seek(t:float,camera:Vector3)->void:
 visible=t>=15.99 and t<17.80
 if not visible:return
 var u:=t-16.
 var gate:=smoothstep(15.99,16.29,t)*(1.-smoothstep(17.23,17.79,t))
 for i in dots.size():
  var k:=knots[i]
  var v:=Vector3(k.x-.48*u+.13*sin(i*2.+u*2.7),k.y+(.83+.17*sin(i*1.7))*u,k.z+.19*u)
  dots[i].position=v
  var distance:=v.distance_to(camera)
  var alpha:=gate*smoothstep(.15,.55,distance)*(1.-smoothstep(4.4,8.5,distance))
  var c:=inks[i]
  c.a*=alpha
  dots[i].material_override.set_shader_parameter("ink",c)
