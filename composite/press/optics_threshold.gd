extends Node3D
## A short optical darkroom vestibule on both sides of the workshop transfer.
## Anchors mark the actual cut pose in each room: nothing follows the camera.
const OAK=preload("res://art/surface914/wood.jpg")
const STEEL=preload("res://art/surface914/metal.jpg")
const CLOTH=preload("res://art/surface914/fabric.jpg")
const OUT_EYE:=Vector3(.9836,13.61482,-6.03427)
const OUT_RAY:=Vector3(-.99860,.0,-.04620)
const IN_EYE:=Vector3(-1.83,2.22,3.54)
const IN_RAY:=Vector3(.532318,.0,-.834589)
var spill:OmniLight3D

static func sample_on(host:Node3D,t:float,outbound:bool)->void:
 var old:=host.get_node_or_null("OpticsThreshold") as Node3D
 if (outbound and (t<463.43 or t>=471.81)) or (not outbound and (t<471.81 or t>=482.74)):
  if old:old.hide()
  return
 if not old:
  old=load("res://press/optics_threshold.gd").new()
  host.add_child(old)
  old.install(outbound)
 old.show()
 old.spill.light_energy=.24+.39*smoothstep(470.85,471.52,t)

func stock(c:String,tex:Texture2D,uv:Vector2=Vector2.ONE)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.albedo_texture=tex
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.disable_fog=true
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.uv1_scale=Vector3(uv.x,uv.y,1.)
 return m

func box(p:Vector3,size:Vector3,material:Material)->void:
 var shape:=BoxMesh.new()
 shape.size=size
 var n:=MeshInstance3D.new()
 n.mesh=shape
 n.material_override=material
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.position=p
 add_child(n)

func install(outbound:bool)->void:
 name="OpticsThreshold"
 global_transform=Transform3D(Basis.looking_at((OUT_RAY if outbound else IN_RAY).normalized(),Vector3.UP),OUT_EYE if outbound else IN_EYE)
 var black:=stock("55434a",CLOTH,Vector2(1.7,1.3))
 var oak:=stock("856659",OAK,Vector2(1.3,1.2))
 var oak_dark:=stock("71574b",OAK,Vector2(2.4,1.3))
 var bronze:=stock("946851",STEEL)
 var iron:=stock("4d4045",STEEL)
 var glass:=stock("ffc87c",null)
 # Side cheeks and hinged red lamp frame are furnishings of a photography
 # workshop. Leave an honest open walk ahead with the camera table beyond.
 for side in [-1,1]:
  var x:=float(side)
  box(Vector3(x*1.28,-.212,.01),Vector3(.191,2.57,2.12),black)
  box(Vector3(x*1.238,-.829,.006),Vector3(.159,1.25,2.07),oak_dark)
  box(Vector3(x*1.273,-1.412,.003),Vector3(.221,.134,2.17),oak)
  box(Vector3(x*1.165,-.170,-1.033),Vector3(.192,2.73,.207),oak)
  box(Vector3(x*1.165,-.170,1.032),Vector3(.192,2.73,.238),oak)
  for z in [-.73,-.37,.0,.37,.73]:
   box(Vector3(x*1.170,-.177,z),Vector3(.049,2.61,.043),oak_dark)
  box(Vector3(x*1.139,.419,-.270),Vector3(.124,.314,.208),iron)
  box(Vector3(x*1.051,.419,-.270),Vector3(.057,.234,.135),glass)
  for y in [.289,.556]:
   box(Vector3(x*1.119,y,-.270),Vector3(.159,.042,.214),bronze)
  box(Vector3(x*1.158,.652,-.270),Vector3(.117,.16,.069),iron)
 for z in [-1.04,1.04]:
  box(Vector3(0.,1.084,z),Vector3(2.51,.224,.247),oak)
  box(Vector3(0.,.951,z),Vector3(2.31,.062,.18),bronze)
 box(Vector3(0.,1.159,.006),Vector3(2.63,.133,2.38),oak_dark)
 for j in 6:
  box(Vector3(0.,1.074,-.79+float(j)*.32),Vector3(2.46,.064,.071),oak)
 box(Vector3(0.,-1.554,.002),Vector3(2.42,.09,2.29),oak_dark)
 for j in 10:
  box(Vector3(0.,-1.502,-1.04+float(j)*.229),Vector3(2.4,.011,.029),oak)
 for z in [-1.138,1.138]:
  box(Vector3(0.,-1.490,z),Vector3(2.43,.040,.093),bronze)
 # The inner rebate is actually ahead of the crossing, so it remains
 # readable in the narrower authored frame as we see the next room.
 var opening_z:=-1.58
 for s in [-1,1]:
  var x:=float(s)*1.066
  box(Vector3(x,-.45,opening_z),Vector3(.167,2.095,.20),oak)
  box(Vector3(x,-1.34,opening_z-.019),Vector3(.203,.284,.237),oak_dark)
 box(Vector3(0.,.628,opening_z),Vector3(2.30,.166,.218),oak)
 box(Vector3(0.,.533,opening_z-.044),Vector3(2.03,.038,.12),bronze)
 box(Vector3(0.,-1.552,-1.42),Vector3(2.42,.09,.63),oak_dark)
 box(Vector3(0.,-1.482,-1.727),Vector3(2.42,.055,.091),bronze)
 if not outbound:
  # The worker crosses the raised vestibule, not a platform hovering over the studio.
  for pair in [[-1.91,-1.69,.55],[-2.23,-1.88,.34],[1.30,-1.69,.55],[1.60,-1.88,.34]]:
   box(Vector3(0.,pair[1],pair[0]),Vector3(2.42,pair[2],.32),oak_dark)
   box(Vector3(0.,pair[1]+pair[2]*.5,pair[0]),Vector3(2.44,.032,.323),oak)
 # One actual low-volume warm pool, not a cut overlay.
 spill=OmniLight3D.new()
 add_child(spill)
 spill.position=Vector3(.4,.55,-.56)
 spill.light_color=Color("f7bf84")
 spill.omni_range=3.0
 spill.shadow_enabled=false
