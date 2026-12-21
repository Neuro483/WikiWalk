extends Node3D
## A short stone-and-brass landing between the external walkway and the
## tower mechanism, placed behind the authored frame. Uses the exact tile
## layer of the preceding arcade rather than covering the sphere with a wipe.
const SURF=preload("res://art/surface914/surfaces.gd")

func surface(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 SURF.apply(m,role,.81,true)
 return m

func box(at:Vector3,size:Vector3,m:Material,roll:=0.)->void:
 var b:=BoxMesh.new()
 b.size=size
 var n:=MeshInstance3D.new()
 n.mesh=b
 n.material_override=m
 add_child(n)
 n.position=at
 n.rotation.z=roll

func paving()->ShaderMaterial:
 var pixels:=FileAccess.get_file_as_bytes("res://light/tiles.bin").slice(0,4096)
 for i in pixels.size():pixels[i]*=17
 var source:=Image.create_from_data(64,64,false,Image.FORMAT_L8,pixels)
 source.generate_mipmaps()
 var m:=ShaderMaterial.new()
 var tile:=Shader.new()
 tile.code="shader_type spatial; render_mode unshaded; uniform sampler2D finish: repeat_enable, filter_linear_mipmap; uniform vec3 bank_origin=vec3(0.); uniform vec2 bank_cs=vec2(1.,0.); varying vec2 xz; void vertex(){ vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-bank_origin; xz=vec2(bank_cs.x*p.x-bank_cs.y*p.z,bank_cs.y*p.x+bank_cs.x*p.z);} void fragment(){vec2 uv=mat2(vec2(.755,.655),vec2(-.655,.755))*(xz+vec2(.31,15.75)); float stone=.35+.75*texture(finish,uv/2.65).r; ALBEDO=vec3(.895,.697,.636)*stone;}"
 m.shader=tile
 m.set_shader_parameter("finish",ImageTexture.create_from_image(source))
 return m

func install(w,with_light:=true)->void:
 name="RoofServiceApron1121"
 w.add_child(self)
 var ashlar:=surface("a37881","brick")
 var tongue:=surface("98767f","stone")
 var oak:=surface("6b4d51","wood")
 var bronze:=surface("4f3e49","metal")
 var sill=Vector3(0.,14.015,-14.53)
 box(sill,Vector3(2.96,.041,2.77),paving())
 # Only aperture width is paved. The old timber viewing deck begins right
 # outside the sill, so its established sky remains open and readable.
 box(Vector3(0.,14.035,-15.92),Vector3(2.97,.055,.092),tongue)
 box(Vector3(0.,14.035,-13.13),Vector3(2.96,.035,.086),tongue)
 for sign in [-1,1]:
  var x:float=1.48*sign
  for z in [-15.44,-14.73,-14.02,-13.31]:
   box(Vector3(x,14.265,z),Vector3(.32,.44,.28),ashlar)
   box(Vector3(x,14.51,z),Vector3(.37,.080,.33),tongue)
  box(Vector3(x,14.515,-14.38),Vector3(.085,.069,2.21),bronze)
  box(Vector3(x,14.231,-14.38),Vector3(.079,.071,2.21),bronze)
  for i in 12:
   box(Vector3(x,14.353,-15.455+.194*i),Vector3(.040,.285,.044),bronze)
  box(Vector3(1.40*sign,15.07,-12.63),Vector3(.36,2.15,.42),ashlar)
  box(Vector3(1.42*sign,14.13,-12.63),Vector3(.57,.230,.57),tongue)
  box(Vector3(1.40*sign,16.16,-12.63),Vector3(.46,.19,.53),tongue)
 for i in 13:
  var a:=PI*float(i)/12.
  var p:=Vector3(1.40*cos(a),16.17+.77*sin(a),-12.65)
  box(p,Vector3(.36,.306,.40),ashlar,atan2(.77*cos(a),-1.40*sin(a)))
 # The warm, reverse-facing door fittings frame the real clockwork behind.
 for x in [-1.34,1.34]:
  box(Vector3(x,15.85,-12.82),Vector3(.095,.22,.07),oak)
  box(Vector3(x,15.91,-12.87),Vector3(.062,.065,.044),bronze)
 if with_light:
  var l:OmniLight3D=w.light(Vector3(.24,16.19,-13.20),"f2bba0",1.24,2.77)
  l.shadow_enabled=false
