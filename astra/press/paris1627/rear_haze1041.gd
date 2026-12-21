extends RefCounted
## A low veil at the horizon behind the balloon, never on the forward axis.
## Brush only the dusk/ground join. The existing city, sky and river stay put.
static func attach(city:Node3D)->void:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius:=435.
 var bottom:=-75.
 var top:=75.
 for i in 42:
  var u:=i/42.
  var v:=(i+1)/42.
  var a:=lerpf(-1.48,1.48,u)
  var b:=lerpf(-1.48,1.48,v)
  var pa:=Vector3(radius*sin(a),bottom,radius*cos(a))
  var pb:=Vector3(radius*sin(b),bottom,radius*cos(b))
  var rise:=Vector3.UP*(top-bottom)
  for point in [[pa,Vector2(u,0.)],[pb,Vector2(v,0.)],[pb+rise,Vector2(v,1.)],[pa,Vector2(u,0.)],[pb+rise,Vector2(v,1.)],[pa+rise,Vector2(u,1.)]]:
   st.set_uv(point[1])
   st.add_vertex(point[0])
 var mat:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
 uniform vec4 cool : source_color=vec4(.48,.44,.53,1.);
 uniform vec4 warm : source_color=vec4(.66,.53,.42,1.);
 void fragment(){
   float y=UV.y*150.-75.;
   float glow=1.-smoothstep(.10,.55,UV.x);
   float horizontal=smoothstep(.0,.13,UV.x)*(1.-smoothstep(.84,1.,UV.x));
   float width=mix(23.,31.,glow);
   float veil=exp(-pow((y+5.)/width,2.))*horizontal;
   ALBEDO=mix(cool.rgb,warm.rgb,glow*.84);
   ALPHA=veil*.90;
 }
 """
 mat.shader=shader
 mat.render_priority=21
 st.set_material(mat)
 var node:=MeshInstance3D.new()
 node.name="RearHorizonHaze1041"
 node.mesh=st.commit()
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 city.add_child(node)
