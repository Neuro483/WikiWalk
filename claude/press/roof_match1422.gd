extends Node3D
## Shared solid apron at the two banks of the 14:22.60 roof crossing.
const MODEL=preload("res://press/roof_apron1121.gd")
const SKY=preload("res://press/sky.jpg")
const POST_EYE:=Vector3(0.,15.65,-15.)
const PRE_EYE:=Vector3(20.04173,19.33018,2.25998)
const PRE_BEARING:=Vector3(.653,0.,-.7574)
var dome:ShaderMaterial
var rear_leaves:Array[Node3D]=[]

static func find_or_install(host:Node3D,outbound:bool)->Node3D:
 var copy:=host.get_node_or_null("RoofMatch1422") as Node3D
 if not copy:
  copy=load("res://press/roof_match1422.gd").new()
  host.add_child(copy)
  copy.construct(outbound)
 return copy

func construct(outbound:bool)->void:
 name="RoofMatch1422"
 var rotation_match:=Basis.looking_at(PRE_BEARING.normalized(),Vector3.UP) if outbound else Basis.IDENTITY
 position=PRE_EYE-rotation_match*POST_EYE if outbound else Vector3.ZERO
 basis=rotation_match
 var shared:Node3D=MODEL.new()
 if outbound:
  shared.install(self,false)
  var orig_floor:=shared.get_child(0) as MeshInstance3D
  var orig_tiles:=orig_floor.material_override as ShaderMaterial
  orig_tiles.set_shader_parameter("bank_origin",position)
  orig_tiles.set_shader_parameter("bank_cs",Vector2(rotation_match.x.x,rotation_match.z.x))
 else:
  var original:=get_parent().get_node_or_null("RoofServiceApron1121") as Node3D
  if original:
   original.hide()
  shared.install(self,false)
 var tile:ShaderMaterial=shared.paving()
 var slate:StandardMaterial3D=shared.surface("a37881","brick")
 var dark:StandardMaterial3D=shared.surface("68545b","wood")
 var tongue:StandardMaterial3D=shared.surface("98767f","stone")
 var iron:StandardMaterial3D=shared.surface("524655","metal")
 tile.set_shader_parameter("bank_origin",position)
 tile.set_shader_parameter("bank_cs",Vector2(rotation_match.x.x,rotation_match.z.x))
 # Same floor continues past the visible instruments. Its lower edge sits
 # below the nominal route and above the two original plaza surfaces.
 shared.box(Vector3(0.,14.24,-16.50),Vector3(4.44,.055,7.44),tile)
 for x in [-2.27,2.27]:
  shared.box(Vector3(x,14.26,-16.49),Vector3(.16,.075,7.41),tongue)
  for z in [-15.95,-17.24,-18.55,-19.80]:
   shared.box(Vector3(x,14.33,z),Vector3(.29,.48,.31),slate)
   shared.box(Vector3(x,14.586,z),Vector3(.34,.078,.36),tongue)
  shared.box(Vector3(x,14.551,-17.88),Vector3(.073,.073,4.15),iron)
  shared.box(Vector3(x,14.328,-17.88),Vector3(.06,.046,4.13),iron)
 # Door lintel / tiled flooring both refer to the same roof service structure.
 # A local portal roof plus side returns make the rear a physical place, not a postcard.
 for sign in [-1,1]:
  var x:float=float(sign)
  shared.box(Vector3(x*1.76,16.23,-12.38),Vector3(.38,4.15,.84),slate)
  shared.box(Vector3(x*1.52,16.12,-11.91),Vector3(.19,3.98,1.08),dark)
  shared.box(Vector3(x*1.43,14.045,-11.55),Vector3(.21,.105,2.04),tongue)
 shared.box(Vector3(0.,17.32,-12.09),Vector3(3.92,.36,1.20),slate)
 shared.box(Vector3(0.,17.58,-12.17),Vector3(4.10,.15,1.39),tongue)
 # Matching maintenance doors beyond the arch pull focus away from the
 # two different backgrounds. They sit deeper than the masonry opening
 # and leave a passage to their left and right.
 var frame_wood:StandardMaterial3D=shared.surface("97766a","wood")
 var bronze:StandardMaterial3D=shared.surface("997956","metal")
 var baffle:=Node3D.new()
 shared.add_child(baffle)
 baffle.position=Vector3(.06,14.109,-10.51)
 baffle.rotation.y=.12
 for i in 6:
  var leaf:=BoxMesh.new()
  leaf.size=Vector3(.248,2.42,.118)
  var board:=MeshInstance3D.new()
  board.mesh=leaf
  board.material_override=frame_wood if i%3==0 else dark
  baffle.add_child(board)
  board.position=Vector3((i-2.5)*.255,1.21,.0)
 for y in [.24,1.93,2.34]:
  var strap:=BoxMesh.new()
  strap.size=Vector3(1.52,.109,.081)
  var bracket:=MeshInstance3D.new()
  bracket.mesh=strap
  bracket.material_override=bronze if y==1.93 else frame_wood
  baffle.add_child(bracket)
  bracket.position=Vector3(.0,y,-.089)
 var room_lamp:=OmniLight3D.new()
 room_lamp.light_color=Color("f7c098")
 room_lamp.light_energy=.94 if outbound else .74
 room_lamp.omni_range=3.85
 shared.add_child(room_lamp)
 room_lamp.position=Vector3(-.67,16.05,-11.65)
 if outbound:
  # Carry the actual tower's timber eaves and side returns into this bank.
  # Their front edge and placement match room20 rather than the camera.
  var eave_wood:StandardMaterial3D=shared.surface("4d3944","wood")
  var beam_wood:StandardMaterial3D=shared.surface("624b4f","wood")
  eave_wood.emission_enabled=true
  eave_wood.emission=Color("5e464e")
  eave_wood.emission_energy_multiplier=.29
  beam_wood.emission_enabled=true
  beam_wood.emission=Color("735444")
  beam_wood.emission_energy_multiplier=.33
  shared.box(Vector3(0.,20.85,-11.89),Vector3(10.98,.37,7.23),eave_wood)
  shared.box(Vector3(0.,20.59,-15.19),Vector3(10.75,.22,.21),beam_wood)
  for i in 5:
   shared.box(Vector3(-4.+float(i)*2.,19.91,-11.85),Vector3(.23,.27,7.07),beam_wood)
  for sign in [-1,1]:
   var sx:=float(sign)
   if sign>0:
    shared.box(Vector3(sx*5.15,17.0,-11.74),Vector3(.31,6.1,6.5),eave_wood)
   else:
    # The approach crosses this side return, not the rail by the main arch.
    # Frame a real passage in the timber instead of putting the lens
    # inside a false wall or hiding the wall at a certain frame.
    var lower_z:=-14.77
    var upper_z:=-11.80
    var mid:=(lower_z+upper_z)*.5
    var gap:=upper_z-lower_z
    for bay in [Vector2(-14.99,lower_z),Vector2(upper_z,-8.49)]:
     shared.box(Vector3(-5.15,17.0,(bay.x+bay.y)*.5),Vector3(.31,6.1,bay.y-bay.x),eave_wood)
    shared.box(Vector3(-5.15,18.555,mid),Vector3(.31,2.99,gap),eave_wood)
    for end in [lower_z-.016,upper_z+.016]:
     shared.box(Vector3(-5.15,15.48,end),Vector3(.415,3.06,.105),beam_wood)
    shared.box(Vector3(-5.15,17.067,mid),Vector3(.46,.19,gap+.15),beam_wood)
    shared.box(Vector3(-5.15,14.01,mid),Vector3(.48,.08,gap-.08),tongue)
   shared.box(Vector3(sx*5.04,17.48,-14.92),Vector3(.28,6.87,.28),beam_wood)
  var late_sun:=OmniLight3D.new()
  late_sun.light_color=Color("f5ccb2")
  late_sun.light_energy=.84
  late_sun.omni_range=5.1
  shared.add_child(late_sun)
  late_sun.position=Vector3(.12,16.98,-14.95)
 if outbound:
  # On the roof the reverse bay really has a floor, joists and two return
  # walls. An open end still shows dusk and the earlier roof.
  shared.box(Vector3(0.,14.075,-10.97),Vector3(3.12,.13,2.39),dark)
  for sign in [-1,1]:
   shared.box(Vector3(float(sign)*1.46,15.58,-10.99),Vector3(.24,2.95,2.14),dark)
  shared.box(Vector3(0.,17.08,-11.05),Vector3(3.10,.19,2.09),dark)
  for z in [-10.03,-10.65,-11.27,-11.89]:
   shared.box(Vector3(0.,16.942,z),Vector3(2.94,.085,.112),dark)
  var lamp=OmniLight3D.new()
  lamp.light_color=Color("f1b58a")
  lamp.light_energy=.94
  lamp.omni_range=3.0
  shared.add_child(lamp)
  lamp.position=Vector3(.0,16.24,-11.14)
 # The iron-and-wood storm shutters sit in a real rebate behind the arch.
 # They briefly close before the step out, then open onto the clock room.
 # This preserves the light and geometry at the authored front.
 var shutter_wood:StandardMaterial3D=shared.surface("725655","wood")
 shutter_wood.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shutter_wood.disable_fog=true
 var shutter_board:StandardMaterial3D=shared.surface("695254","wood")
 shutter_board.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shutter_board.disable_fog=true
 var shutter_iron:StandardMaterial3D=shared.surface("443742","metal")
 shutter_iron.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shutter_iron.disable_fog=true
 var knob:StandardMaterial3D=shared.surface("b49269","metal")
 knob.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 knob.disable_fog=true
 # A real full-depth sill and a timber transom hold the leaves in the arch.
 shutter_box(shared,Vector3(0.,14.107,-12.43),Vector3(2.42,.19,.31),shutter_iron)
 shutter_box(shared,Vector3(0.,16.489,-12.43),Vector3(2.45,.52,.33),shutter_wood)
 shutter_box(shared,Vector3(0.,16.282,-12.609),Vector3(2.47,.084,.085),shutter_iron)
 for side in [-1,1]:
  shutter_box(shared,Vector3(float(side)*1.192,15.224,-12.43),Vector3(.09,2.095,.148),shutter_iron)
 for side in [-1,1]:
  var x:=float(side)
  var leaf:=Node3D.new()
  leaf.name="RoofRearLeaf"
  shared.add_child(leaf,true)
  leaf.position=Vector3(x*1.155,14.18,-12.43)
  rear_leaves.append(leaf)
  for strip in 5:
   shutter_box(leaf,Vector3(-x*(.117+float(strip)*.230),1.032,0.),Vector3(.229,2.064,.084),shutter_board if strip%2==0 else shutter_wood)
  for y in [.174,1.015,1.88]:
   shutter_box(leaf,Vector3(-x*.575,y,-.066),Vector3(1.149,.066,.044),shutter_iron)
   for rivet in [.085,.568,1.056]:
    shutter_box(leaf,Vector3(-x*rivet,y,-.095),Vector3(.029,.033,.020),knob)
  shutter_box(leaf,Vector3(-x*1.037,1.042,-.109),Vector3(.105,.119,.052),knob)
 make_sky(rotation_match)

func shutter_box(p:Node3D,at:Vector3,size:Vector3,m:Material)->void:
 var mesh:=BoxMesh.new()
 mesh.size=size
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 n.position=at
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 p.add_child(n)

func make_sky(bank:Basis)->void:
 var q:=MeshInstance3D.new()
 var tile:=QuadMesh.new()
 tile.size=Vector2(2.,2.)
 q.mesh=tile
 q.extra_cull_margin=180.
 q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 dome=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""
 shader_type spatial;
 render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled;
 uniform sampler2D plate:source_color,repeat_enable,filter_linear;
 uniform mat3 bank_inverse;
 uniform float strength=0.;
 varying vec3 ray;
 void vertex(){POSITION=vec4(VERTEX.xy,CLIP_SPACE_FAR+.000001,1.); ray=mat3(INV_VIEW_MATRIX)*(INV_PROJECTION_MATRIX*vec4(VERTEX.xy,1.,1.)).xyz;}
 void fragment(){
  vec3 d=normalize(bank_inverse*ray);
  vec2 uv=vec2(atan(d.x,d.z)/TAU+.79,acos(clamp(d.y,-1.,1.))/PI);
  vec3 cloud=texture(plate,uv).rgb;
  vec3 wash=mix(vec3(.91,.58,.47),vec3(.27,.40,.73),smoothstep(-.06,.91,d.y));
  ALBEDO=mix(cloud,wash,.30);
  ALPHA=strength;
 }
 """
 dome.shader=shader
 dome.render_priority=-126
 dome.set_shader_parameter("plate",SKY)
 dome.set_shader_parameter("bank_inverse",bank.inverse())
 q.material_override=dome
 add_child(q)

func sample(t:float)->void:
 var closed:=smoothstep(861.18,862.38,t)*(1.-smoothstep(862.83,863.95,t))
 for i in rear_leaves.size():
  var leaf:=rear_leaves[i]
  leaf.visible=closed>.002
  leaf.rotation.y=(1.68*(1.-closed))*(-1. if i==0 else 1.)
 dome.set_shader_parameter("strength",smoothstep(859.5,861.84,t)*(1.-smoothstep(863.18,866.4,t)))
