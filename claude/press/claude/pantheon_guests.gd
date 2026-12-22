extends Node3D
## 12:08–12:15. «В числе прочих в Пантеоне похоронены…» Портрет загорается на том витке лестницы,
## где камера находится, когда звучит имя. Последняя рама пуста: в ней чинит часы тень,
## имени которой никто не назвал.
const DIR:="res://art/claude/pantheon/"
const NAMES:=[ # moment, picture in the sheet, bearing on the drum in degrees, height
 [728.56,0,77.,9.85],[729.35,1,59.5,10.45],[730.36,2,42.,11.55],[731.30,3,24.5,11.65],[732.26,4,-2.,13.55],[733.46,5,-46.,16.15],[734.60,6,-23.5,14.05]]
const CANVAS:="""shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float cell = 0.0;
uniform float lit = 0.0;
void fragment(){
 vec2 c=vec2(mod(cell,3.0),floor(cell/3.0));
 vec3 p=texture(sheet,(c+clamp(UV,.004,.996))/vec2(3.0,2.0)).rgb;
 float lamp=1.18-.55*length(UV-vec2(.5,.12));
 vec3 dark=p*vec3(.16,.13,.26);
 ALBEDO=mix(dark,p*vec3(1.10,.98,.84)*lamp,lit);
}"""
var canvases:Array[ShaderMaterial]=[]
var frames:Array[StandardMaterial3D]=[]
var lamps:Array[OmniLight3D]=[]
var ghost:ShaderMaterial
var paper:StandardMaterial3D

static func on_stairs(host:Node3D,t:float)->void:
 var n:=host.get_node_or_null("PantheonGuests") as Node3D
 if not n:
  n=load("res://press/claude/pantheon_guests.gd").new()
  host.add_child(n)
  n.setup()
 n.visible=true
 n.sample(t)

func setup()->void:
 name="PantheonGuests"
 var model:PackedScene=load(DIR+"fancy_picture_frame_01.gltf")
 var sh:=Shader.new()
 sh.code=CANVAS
 for d in NAMES:
  var bearing:=deg_to_rad(float(d[2]))
  var at:=Vector3(sin(bearing)*6.75,float(d[3]),cos(bearing)*6.75)
  var hold:=Node3D.new()
  add_child(hold)
  hold.position=at
  hold.rotation.y=atan2(-at.x,-at.z)
  hold.rotation.x=.10
  var frame:Node3D=model.instantiate()
  hold.add_child(frame)
  frame.rotation.z=PI/2.
  frame.scale=Vector3.ONE*3.62
  for m in frame.find_children("*","MeshInstance3D",true,false):
   if "canvas" in String(m.name):
    m.hide()
    continue
   for j in m.mesh.get_surface_count():
    var s:=(m.get_active_material(j) as StandardMaterial3D).duplicate() as StandardMaterial3D
    s.emission_enabled=true
    s.emission=Color.WHITE
    s.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
    s.emission_texture=s.albedo_texture
    m.set_surface_override_material(j,s)
    frames.append(s)
  var q:=QuadMesh.new()
  q.size=Vector2(1.42,1.91)
  var face:=MeshInstance3D.new()
  face.mesh=q
  hold.add_child(face)
  face.position.z=.035
  if int(d[1])<6:
   var ink:=ShaderMaterial.new()
   ink.shader=sh
   ink.set_shader_parameter("sheet",load(DIR+"guests.jpg"))
   ink.set_shader_parameter("cell",float(d[1]))
   face.material_override=ink
   canvases.append(ink)
  else:
   paper=StandardMaterial3D.new()
   paper.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   paper.disable_fog=true
   face.material_override=paper
   var man:=MeshInstance3D.new()
   var mq:=QuadMesh.new()
   mq.size=Vector2(1.36,1.62)
   man.mesh=mq
   ghost=ShaderMaterial.new()
   ghost.shader=load("res://press/claude/shadow_man.gdshader")
   ghost.set_shader_parameter("sheet",load("res://art/claude/muybridge/shadows.png"))
   ghost.set_shader_parameter("row_",1.)
   man.material_override=ghost
   hold.add_child(man)
   man.position=Vector3(0,-.12,.045)
  var lamp:=OmniLight3D.new()
  lamp.light_color=Color("ffd09a")
  lamp.omni_range=2.7
  lamp.light_energy=0.
  hold.add_child(lamp)
  lamp.position=Vector3(0,1.15,.75)
  lamps.append(lamp)

func sample(t:float)->void:
 for i in NAMES.size():
  var born:=float(NAMES[i][0])
  var lit:=smoothstep(born-.10,born+.22,t)*(1.-.35*(smoothstep(born+.05,born+.10,t)-smoothstep(born+.12,born+.20,t)))
  if i<canvases.size():canvases[i].set_shader_parameter("lit",lit)
  frames[i].emission_energy_multiplier=.10+.55*lit
  lamps[i].light_energy=1.35*lit
  lamps[i].visible=lit>.003
  if i==6:
   paper.albedo_color=Color("1b1530").lerp(Color("e8c48e"),lit)
   ghost.set_shader_parameter("frame_",fposmod(floorf(t*9.),8.))
   ghost.set_shader_parameter("amount",lit)
