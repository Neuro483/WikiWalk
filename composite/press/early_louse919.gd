extends RefCounted
## Mineral silhouette for the street close-up, not a reskin of the vessel actor.
static func finish(bug:Node3D, head_index:int)->void:
 var rock:Texture2D=preload("res://art/paving.jpg")
 for i in range(49):
  var mesh=bug.get_child(i) as MeshInstance3D
  if mesh==null:continue
  var mat=mesh.material_override.duplicate() as StandardMaterial3D
  if i%7<3:
   mat.albedo_texture=rock
   mat.albedo_color=[Color("657386"),Color("b1b8c5"),Color("9298a6")][i%7]
   if i%7==1:mat.albedo_color=mat.albedo_color.lerp(Color("9ca6ad"),.14*(int(i/7)%3))
   mat.uv1_scale=Vector3.ONE*(1.9+.12*int(i/7))
  else:
   mat.albedo_color=Color("786660") if i%2==0 else Color("8d7a70")
  mesh.material_override=mat
 var face=bug.get_child(head_index)
 for j in [0,2,3,5,6]:
  var part=face.get_child(j) as MeshInstance3D
  var stone=part.material_override.duplicate() as StandardMaterial3D
  stone.albedo_texture=rock
  stone.albedo_color=Color("858b91") if j==0 else Color("a39c86")
  stone.uv1_scale=Vector3.ONE*1.72
  part.material_override=stone
 for j in [1,4]:
  var shell=face.get_child(j) as MeshInstance3D
  var eye=StandardMaterial3D.new()
  eye.albedo_color=Color("ab8b57")
  eye.roughness=.38
  eye.metallic_specular=.44
  shell.material_override=eye
  var pin=MeshInstance3D.new()
  var form=SphereMesh.new()
  form.radial_segments=6
  form.rings=3
  pin.mesh=form
  pin.position=Vector3(-.010,.012,.030)
  pin.scale=Vector3(.017,.015,.009)
  var amber=StandardMaterial3D.new()
  amber.albedo_color=Color("e4c290")
  amber.roughness=.7
  pin.material_override=amber
  # The source mesh scale already encodes the diameter. Place the catchlight
  # under the unscaled head so it follows without shrinking twice.
  pin.position+=shell.position
  face.add_child(pin)
 var shadow=MeshInstance3D.new()
 var q=QuadMesh.new()
 q.size=Vector2(1.05,1.28)
 shadow.mesh=q
 shadow.rotation.x=-PI/2.
 shadow.position.z=-.03
 var contact=ShaderMaterial.new()
 var fx=Shader.new()
 fx.code="""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;
 varying float drop;
 void vertex(){
  drop=MODEL_MATRIX[3].y;
  VERTEX.y=.007;
 }
 void fragment(){
  vec2 d=(UV-vec2(.5))*2.;
  ALBEDO=vec3(.055,.042,.076);
  ALPHA=.51*(1.-smoothstep(.15,1.,length(d)))*smoothstep(-.30,-.06,drop);
 }"""
 contact.shader=fx
 shadow.material_override=contact
 bug.add_child(shadow)
