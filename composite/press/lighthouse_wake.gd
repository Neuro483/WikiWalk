extends Node3D
## A rear landmark, never attached to the eye. The face is a physical film
## quotation in sea mist; the actual light sweeps across the island.
const FACE=preload("res://art/lighthouse_wake/wake.png")
const TOWER=preload("res://art/lighthouse_wake/lighthouse.glb")
const ROCK=preload("res://art/Rock_Medium_1.gltf")
const SURF=preload("res://art/surface914/surfaces.gd")
var face:ShaderMaterial
var optic:Node3D
var practical:OmniLight3D
var glow:StandardMaterial3D

func fit(resource:PackedScene,p:Vector3,height:float,yaw:float,is_stone:bool)->Node3D:
 var anchor:=Node3D.new()
 add_child(anchor)
 anchor.position=p
 anchor.rotation.y=yaw
 var model:=resource.instantiate() as Node3D
 anchor.add_child(model)
 var bounds:=AABB()
 var initialized:=false
 for ob in model.find_children("*","MeshInstance3D",true,false):
  var m:=ob as MeshInstance3D
  if not m.mesh:continue
  var b:AABB=anchor.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
  bounds=bounds.merge(b) if initialized else b
  initialized=true
  if is_stone or "body" in str(m.name).to_lower():
   var skin:=StandardMaterial3D.new()
   skin.albedo_color=Color("657079" if is_stone else "89939a")
   skin.roughness=.91
   SURF.apply(skin,"stone",.62 if is_stone else .86,true)
   m.material_override=skin
 model.position-=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
 anchor.scale=Vector3.ONE*(height/maxf(.001,bounds.size.y))
 return anchor

func setup(parent:Node3D)->void:
 name="Lighthouse_Wake"
 parent.add_child(self)
 position=Vector3(-6.9,-.35,31.0)
 var main_rock=fit(ROCK,Vector3.ZERO,3.8,.29,true)
 main_rock.scale.x*=5.8
 main_rock.scale.z*=3.1
 for v in [Vector3(-8.1,-.65,1.3),Vector3(-5.3,-1.08,-3.1),Vector3(5.9,-.49,-1.5),Vector3(8.7,-.64,1.1),Vector3(1.7,-.64,-3.95)]:
  var slab=fit(ROCK,v,2.1+.73*absf(sin(v.x)),v.x*.53,true)
  slab.scale.x*=1.64
 fit(TOWER,Vector3(-3.85,2.46,.63),8.7,-.11,false)
 optic=Node3D.new()
 add_child(optic)
 optic.position=Vector3(-3.85,9.91,.63)
 practical=OmniLight3D.new()
 optic.add_child(practical)
 practical.light_color=Color("d4d7c8")
 practical.omni_range=10.4
 practical.light_energy=.45
 var optical:=MeshInstance3D.new()
 var ball:=SphereMesh.new()
 ball.radius=.18
 ball.height=.36
 optical.mesh=ball
 glow=StandardMaterial3D.new()
 glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glow.albedo_color=Color("d5d9ba")
 optical.material_override=glow
 optic.add_child(optical)
 var ray:=SpotLight3D.new()
 ray.light_color=Color("d4dddc")
 ray.light_energy=2.1
 ray.spot_range=23.
 ray.spot_angle=16.
 optic.add_child(ray)
 var portrait:=MeshInstance3D.new()
 var card:=QuadMesh.new()
 card.size=Vector2(8.67,11.72)
 portrait.mesh=card
 portrait.position=Vector3(3.43,8.48,3.67)
 portrait.rotation.y=PI+.10
 portrait.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var shader:=Shader.new()
 shader.code="""
 shader_type spatial;
 render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
 uniform sampler2D wake_grey : source_color, filter_linear_mipmap;
 uniform float lamp=0.;
 uniform float haze_phase=0.;
 void fragment(){
  vec4 s=texture(wake_grey,UV);
  float grey=dot(s.rgb,vec3(.299,.587,.114));
  float mist=(.47+.53*smoothstep(.02,.46,1.-UV.y));
  float curl=.83+.17*sin(UV.y*8.9+UV.x*5.4+haze_phase*.79);
  ALBEDO=mix(vec3(.052,.074,.088),vec3(.67,.72,.74),grey*(.46+.47*lamp));
  ALPHA=s.a*mist*curl*(.44+.53*lamp);
 }"""
 face=ShaderMaterial.new()
 face.shader=shader
 face.set_shader_parameter("wake_grey",FACE)
 portrait.material_override=face
 add_child(portrait)
 sample(9.24)

func sample(t:float)->void:
 var cycle:float=(t-10.15)*1.03
 optic.rotation.y=-1.01+cycle
 var sweep:=pow(maxf(0.,cos(cycle-2.95)),9.)
 face.set_shader_parameter("lamp",.19+.81*sweep)
 face.set_shader_parameter("haze_phase",t)
 practical.light_energy=.25+.42*sweep
 glow.albedo_color=Color("b1b8aa").lerp(Color("f0edd2"),sweep)
