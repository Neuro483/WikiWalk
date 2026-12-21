extends Node3D
## 15:54–16:26,6. Обычный двор у дома рассказчика.
## Чужой голубь находит единственное горящее окно, лужа по очереди вспоминает всю прогулку,
## а потом человек выходит из подъезда и идёт ровно так, как сказано в тексте.
const T0:=953.92
const T1:=986.62
const DIR:="res://art/claude/yard/"
const DUSK:="res://art/claude/pond/pond_dusk.jpg"
const TURN:=-.07
const HOUSE_X:=-7.5
const Z_NEAR:=9.0
const Z_FAR:=-16.2
const TALL:=14.8
const SILL:=Vector3(-7.33,4.74,-2.50)
const PUDDLE:=Vector2(-3.25,2.15)
const WORDS:=[[959.98,0],[960.86,1],[962.06,2],[962.72,3],[963.62,4],[964.30,5]]
const LOUSE:=preload("res://press/claude/stone_louse.gd")
const CAMERA:=[ # t, eye, aim, fov
 [953.92,Vector3(-1.35,1.72,4.9),Vector3(-4.3,2.9,-2.6),62.],
 [954.7,Vector3(-1.55,1.70,4.7),Vector3(-6.7,4.6,-2.6),56.],
 [956.5,Vector3(-2.0,1.67,4.0),Vector3(-7.4,5.18,-2.5),36.],
 [957.55,Vector3(-2.2,1.66,4.3),Vector3(-7.4,5.20,-2.5),35.],
 [959.35,Vector3(-3.0,1.34,5.55),Vector3(-3.45,.02,1.75),62.],
 [962.4,Vector3(-3.15,1.27,5.30),Vector3(-3.6,.02,1.60),59.],
 [965.7,Vector3(-2.95,1.22,5.20),Vector3(-3.5,.02,1.75),57.],
 [966.75,Vector3(-2.65,1.12,4.95),Vector3(-1.9,.08,2.60),52.],
 [967.55,Vector3(-2.15,.74,4.30),Vector3(-.86,.17,2.70),43.],
 [968.9,Vector3(-2.05,.70,4.15),Vector3(-.80,.18,2.66),42.],
 [970.6,Vector3(-2.1,1.60,3.0),Vector3(-.2,1.25,-4.0),62.],
 [972.4,Vector3(-2.2,1.65,.6),Vector3(-3.6,1.55,-8.0),62.],
 [973.9,Vector3(-2.6,1.66,-2.9),Vector3(-7.0,1.35,-12.1),54.],
 [975.3,Vector3(-2.3,1.67,-6.2),Vector3(-4.2,1.50,-14.0),58.],
 [977.0,Vector3(-2.0,1.69,-9.6),Vector3(-2.3,2.15,-23.0),60.],
 [979.0,Vector3(-2.05,1.67,-13.4),Vector3(-2.2,2.35,-23.0),56.],
 [980.3,Vector3(-1.45,1.66,-16.0),Vector3(-.3,2.0,-23.0),59.],
 [981.6,Vector3(.35,1.65,-18.3),Vector3(2.5,1.75,-25.0),63.],
 [983.0,Vector3(2.05,1.64,-20.6),Vector3(3.1,1.65,-28.0),63.],
 [985.2,Vector3(2.75,1.62,-24.8),Vector3(3.0,1.55,-32.0),60.],
 [986.2,Vector3(2.9,1.60,-27.6),Vector3(3.0,1.55,-34.0),60.],
 [986.62,Vector3(2.95,1.58,-29.3),Vector3(3.05,1.55,-36.0),58.]]
const WALK:=[ # t, x, z
 [973.1,-8.3,-12.1],[973.9,-7.5,-12.1],[975.0,-5.2,-13.3],[976.2,-3.3,-15.1],[977.6,-2.35,-17.2],[978.5,-2.2,-18.2],
 [979.25,-2.15,-18.4],[980.0,-1.4,-19.0],[981.1,.35,-20.0],[982.3,1.95,-21.8],[984.0,2.75,-25.0],[985.6,3.0,-28.2],[987.5,3.1,-32.4]]
var env:Environment
var kit:Node3D
var puddle:ShaderMaterial
var walls:Array[ShaderMaterial]=[]
var pane:ShaderMaterial
var bird:Node3D
var bird_scale:=Vector3.ONE
var rig:Skeleton3D
var wing_l:=-1
var wing_r:=-1
var bind_l:Quaternion
var bind_r:Quaternion
var walker:Node3D
var steps:=PackedFloat32Array()
var pug:Node3D
var swans:Array[Node3D]=[]
var bug:Node3D
var bug_scan:MeshInstance3D
var meal:Node3D
var door_light:OmniLight3D
var door_glow:MeshInstance3D
var leaves:MultiMeshInstance3D
var curtain:Node3D
var flash_light:OmniLight3D

static func preheat()->void:
 for f in ["facade_brick.jpg","facade_far.jpg","izba.webp","block9.webp","garages.webp","swan_white.webp","swan_black.webp","memories.webp"]:
  ResourceLoader.load_threaded_request(DIR+f)
 ResourceLoader.load_threaded_request(DUSK)

func _wall(tex:String,size:Vector2,at:Vector3,yaw:float,look:={},windows:=[],lights:=[])->MeshInstance3D:
 var m:=ShaderMaterial.new()
 m.shader=load("res://press/claude/photo_wall.gdshader")
 m.set_shader_parameter("photo",load(DIR+tex))
 for k in look:m.set_shader_parameter(k,look[k])
 if not windows.is_empty():
  var a:=PackedVector4Array()
  var b:=PackedVector4Array()
  for i in 12:
   a.append(windows[i] if i<windows.size() else Vector4())
   b.append(lights[i] if i<lights.size() else Vector4())
  m.set_shader_parameter("window_rect",a)
  m.set_shader_parameter("window_light",b)
 var q:=QuadMesh.new()
 q.size=size
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 n.position=at
 n.rotation.y=yaw
 walls.append(m)
 return n

func _stone(at:Vector3,size:Vector3,tex:Texture2D,tint:Color,scale_:=.6)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var b:=BoxMesh.new()
 b.size=size
 n.mesh=b
 var m:=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.albedo_color=tint
 m.uv1_triplanar=true
 m.uv1_world_triplanar=true
 m.uv1_scale=Vector3.ONE*scale_
 m.roughness=1.
 n.material_override=m
 add_child(n)
 n.position=at
 return n

func _lamp(at:Vector3,color:String,power:float,reach:float)->OmniLight3D:
 var l:=OmniLight3D.new()
 l.light_color=Color(color)
 l.light_energy=power
 l.omni_range=reach
 add_child(l)
 l.position=at
 return l

func setup()->void:
 name="HomeYard"
 _air()
 kit=load("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 _ground()
 _houses()
 _lane()
 _puddle()
 _residents()
 _trees()
 _fallen_leaves()

func _air()->void:
 env=Environment.new()
 var sky:=PanoramaSkyMaterial.new()
 sky.panorama=load(DUSK)
 env.sky=Sky.new()
 env.sky.sky_material=sky
 sky.energy_multiplier=.90
 env.background_mode=Environment.BG_SKY
 env.sky_rotation.y=PI-TURN*TAU
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("8f8cb4")
 env.ambient_light_energy=.80
 env.fog_enabled=true
 env.fog_light_color=Color("5c5478")
 env.fog_density=.008
 env.fog_sky_affect=0.
 var dusk:=DirectionalLight3D.new()
 dusk.light_color=Color("ffb98c")
 dusk.light_energy=.38
 add_child(dusk)
 dusk.rotation_degrees=Vector3(-19,-128,0)

func _ground()->void:
 var m:=ShaderMaterial.new()
 m.shader=load("res://press/claude/yard_ground.gdshader")
 m.set_shader_parameter("road",load(DIR+"asphalt.jpg"))
 m.set_shader_parameter("worn",load(DIR+"asphalt_worn.jpg"))
 m.set_shader_parameter("leaves",load("res://art/claude/pond/leaves_ground.jpg"))
 m.set_shader_parameter("moss",load("res://art/claude/pond/moss_ground.jpg"))
 m.set_shader_parameter("lamps",PackedVector4Array([Vector4(.25,-5.6,7.5,1.5),Vector4(-7.2,-11.9,4.2,1.7),Vector4(-2.4,-22.4,4.6,1.2),Vector4(-6.6,-2.4,3.4,.5)]))
 var p:=PlaneMesh.new()
 p.size=Vector2(150,150)
 p.subdivide_width=30
 p.subdivide_depth=30
 var n:=MeshInstance3D.new()
 n.mesh=p
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 # The kerb. One stone of it is already missing.
 var concrete:Texture2D=load("res://art/claude/isopod/rock_boulder_dry.jpg")
 for i in 30:
  var z:=14.4-i*1.0
  if absf(z-2.72)<.5:
   _stone(Vector3(-.45,.055,z+.40),Vector3(.15,.17,.20),concrete,Color("b9b2bd"),1.4).rotation=Vector3(.05,.12,.02)
   _stone(Vector3(-.45,.055,z-.40),Vector3(.15,.17,.18),concrete,Color("b9b2bd"),1.4).rotation=Vector3(-.04,-.09,0)
   continue
  _stone(Vector3(-.45,.055,z),Vector3(.15,.17,.965),concrete,Color("b9b2bd"),1.4).rotation=Vector3(.008*sin(i*2.1),.012*sin(i*3.7),.02*sin(i*1.3))

func _houses()->void:
 # warm and blue windows of the real facade; the blue ones all watch the same programme
 var rects:=[Vector4(.026,.606,.068,.684),Vector4(.026,.228,.065,.304),Vector4(.513,.420,.556,.493),Vector4(.932,.040,.978,.118),Vector4(.932,.418,.978,.494),Vector4(.302,.796,.343,.866),Vector4(.157,.795,.196,.866),Vector4(.747,.040,.778,.112),Vector4(.870,.604,.899,.678)]
 var warm:=Vector4(1.25,.80,.42,1.)
 var tv:=Vector4(0,0,0,2.)
 var lights:=[Vector4(1.15,.72,.36,1.),warm*Vector4(.8,.8,.8,1.),tv,tv,tv,Vector4(.95,.86,.62,1.),Vector4(.80,.50,.27,1.),warm,tv]
 var wide:=Z_NEAR-Z_FAR
 _wall("facade_brick.jpg",Vector2(wide,TALL),Vector3(HOUSE_X,TALL*.5,(Z_NEAR+Z_FAR)*.5),PI/2.,{pool=Vector4(-6.6,2.4,-11.6,5.2)},rects,lights)
 var brick:Texture2D=load("res://art/surface914/brick.jpg")
 _stone(Vector3(HOUSE_X-5.6,TALL*.5,Z_NEAR-.10),Vector3(11.1,TALL,.2),brick,Color("8a6b63"),.55)
 _stone(Vector3(HOUSE_X-5.6,TALL*.5,Z_FAR+.10),Vector3(11.1,TALL,.2),brick,Color("8a6b63"),.55)
 _stone(Vector3(HOUSE_X-5.3,TALL+.12,(Z_NEAR+Z_FAR)*.5),Vector3(11.8,.26,wide+.7),load("res://art/claude/isopod/rock_boulder_dry.jpg"),Color("6e6875"),.8)
 # his window: behind the glass stands the very desk of the last scene
 pane=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
global uniform float ww360_time;
uniform sampler2D room : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec3 v=normalize(wp-CAMERA_POSITION_WORLD);
 // the photograph of the room hangs 1.3 m behind the glass
 vec2 slip=vec2(-v.z,v.y)/max(.15,-v.x)*1.3/vec2(1.09,1.13);
 vec2 uv=(UV-vec2(.5))*vec2(.62,.62)+vec2(.5,.48)+vec2(slip.x,-slip.y)*.30;
 vec3 c=texture(room,clamp(uv,.01,.99)).rgb;
 float flick=.96+.04*sin(ww360_time*7.0)*sin(ww360_time*3.1);
 c=c*vec3(1.35,1.12,.86)*flick+vec3(.10,.055,.018);
 // curtains pushed aside, frame and mullion
 float left=smoothstep(.20,.13,UV.x+.02*sin(UV.y*19.0));
 float right=smoothstep(.86,.93,UV.x+.015*sin(UV.y*23.0+1.0));
 c=mix(c,vec3(.92,.58,.30)*(.62+.30*sin(UV.x*150.0)*.5+.2),max(left,right)*.92);
 float bar=max(step(UV.x,.045),max(step(.955,UV.x),max(step(UV.y,.04),step(.95,UV.y))));
 bar=max(bar,step(abs(UV.x-.40),.018));
 bar=max(bar,step(abs(UV.y-.30),.014)*step(.40,UV.x));
 c=mix(c,vec3(.50,.47,.56),bar);
 ALBEDO=c;
}"""
 pane.shader=sh
 pane.set_shader_parameter("room",load(DIR+"desk_inside.jpg"))
 var glass:=MeshInstance3D.new()
 var g:=QuadMesh.new()
 g.size=Vector2(1.09,1.13)
 glass.mesh=g
 glass.material_override=pane
 add_child(glass)
 glass.position=Vector3(HOUSE_X+.012,5.29,-2.52)
 glass.rotation.y=PI/2.
 _lamp(Vector3(HOUSE_X+.75,5.2,-2.5),"ffb060",.9,3.6)
 # the entrance, cut from a real wall that was repainted only as high as the brush could reach
 _wall("porch.jpg",Vector2(2.28,2.62),Vector3(HOUSE_X+.03,1.31,-12.05),PI/2.,{gain=.86,pool=Vector4(-6.7,2.3,-12.0,3.0)})
 door_glow=MeshInstance3D.new()
 var d:=QuadMesh.new()
 d.size=Vector2(.86,1.62)
 door_glow.mesh=d
 var dm:=ShaderMaterial.new()
 var ds:=Shader.new()
 ds.code="""shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform float power = 0.0;
void fragment(){float e=smoothstep(0.0,.12,UV.x)*smoothstep(1.0,.80,UV.x)*smoothstep(0.0,.08,UV.y);ALBEDO=vec3(1.0,.66,.34)*power*e*(.35+.75*UV.y);}"""
 dm.shader=ds
 door_glow.material_override=dm
 add_child(door_glow)
 door_glow.position=Vector3(HOUSE_X+.045,1.02,-12.09)
 door_glow.rotation.y=PI/2.
 door_light=_lamp(Vector3(-6.75,2.25,-12.0),"ffc07a",0.,5.)
 # the rest of the block closes the yard on every side
 _wall("facade_far.jpg",Vector2(36.5,13.6),Vector3(2.,6.8,27.),PI,{gain=.95},[Vector4(.505,.095,.545,.215),Vector4(.128,.50,.158,.60),Vector4(.852,.70,.885,.80),Vector4(.300,.312,.330,.425)],[tv,Vector4(1.1,.75,.4,1.),Vector4(1.1,.75,.4,1.),tv])
 _wall("block9.webp",Vector2(52.,22.2),Vector3(46.,10.6,-6.),-PI/2.,{gain=.95,mist_far=95.})
 _wall("block9.webp",Vector2(46.,19.6),Vector3(-46.,9.3,-48.),.9,{gain=.88,mist_far=80.})
 _wall("facade_far.jpg",Vector2(36.5,13.6),Vector3(30.,6.7,-52.),-.62,{gain=.85,mist_far=80.},[Vector4(.505,.695,.545,.80)],[tv])

func _lane()->void:
 var iron:Texture2D=load(DIR+"corrugated.jpg")
 var boards:Texture2D=load(DIR+"planks.jpg")
 # garages on the left
 _wall("garages.webp",Vector2(10.6,2.06),Vector3(-5.35,1.02,-19.0),PI/2.,{gain=.95,pool=Vector4(-4.0,2.6,-20.5,5.0)})
 _stone(Vector3(-7.4,1.0,-19.0),Vector3(4.0,2.0,10.4),iron,Color("a08478"),1.1)
 # fence on the right, up to the corner where nobody turns
 for i in 7:
  var f:=_stone(Vector3(1.62+.03*sin(i*2.),1.02,-13.3-i*.86),Vector3(.045,2.05-.10*float(i%3),.85),iron,[Color("7fa596"),Color("8db0a2"),Color("a87762")][i%3],1.2)
  f.rotation=Vector3(0,.02*sin(i*3.1),.025*sin(i*1.7))
 # the pretty house: its photographed face, real thickness behind it
 var face:=[Vector4(.430,.528,.503,.710),Vector4(.590,.528,.666,.710),Vector4(.745,.528,.822,.710),Vector4(.592,.171,.661,.263)]
 var home:=Vector4(1.35,.86,.40,1.)
 _wall("izba.webp",Vector2(10.75,7.5),Vector3(-4.02,3.62,-23.),0.,{gain=1.08,low=Color(.86,.74,.66),high=Color(.66,.64,.84),pool=Vector4(-2.4,2.2,-21.6,4.6)},face,[home,home,home,home*Vector4(.7,.7,.7,1.)])
 _stone(Vector3(-2.35,1.55,-26.6),Vector3(6.1,3.1,7.0),boards,Color("7fd0a8"),.55)
 for s in [-1.,1.]:
  var slope:=_stone(Vector3(-2.0+s*1.62,5.80,-26.75),Vector3(4.20,.10,7.2),iron,Color("8d7f8c"),.6)
  slope.rotation.z=-s*.695
 _stone(Vector3(-3.4,7.35,-26.4),Vector3(.55,1.5,.55),load("res://art/surface914/brick.jpg"),Color("a07a6c"),.9)
 _lamp(Vector3(-2.4,1.9,-21.7),"ffc27c",1.5,6.)
 # the other lane
 var poem:=_wall("garage_poem.jpg",Vector2(2.2,2.98),Vector3(4.86,1.49,-23.4),-PI/2.,{gain=.98,pool=Vector4(3.4,2.4,-23.2,4.0)})
 poem.name="GarageApology"
 _stone(Vector3(6.2,1.45,-23.4),Vector3(2.6,2.9,2.2),iron,Color("9a8076"),1.1)
 _wall("garages.webp",Vector2(9.2,1.80),Vector3(4.9,.88,-29.4),-PI/2.,{gain=.80})
 for i in 9:
  var f:=_stone(Vector3(1.02+.04*sin(i*2.7),.92,-30.6-i*.78),Vector3(.04,1.86-.14*float(i%3),.77),boards,Color("c9b2b4"),.8)
  f.rotation=Vector3(.03*sin(i*2.2),.03*sin(i*1.9),.05*sin(i*1.4))
 _plate(Vector3(.86,2.52,-23.95),PI/2.)
 _plate(Vector3(4.80,2.62,-22.62),-PI/2.)
 # poles and wires carry the light from house to house
 var last:=Vector3.INF
 for p:Vector3 in [Vector3(1.05,0,-2.6),Vector3(1.95,0,-12.9),Vector3(4.65,0,-21.2),Vector3(4.55,0,-33.)]:
  var pole:=MeshInstance3D.new()
  var c:=CylinderMesh.new()
  c.height=7.4
  c.top_radius=.085
  c.bottom_radius=.13
  c.radial_segments=8
  pole.mesh=c
  var pm:=StandardMaterial3D.new()
  pm.albedo_texture=boards
  pm.albedo_color=Color("7a6d72")
  pm.roughness=1.
  pole.material_override=pm
  add_child(pole)
  pole.position=p+Vector3(0,3.7,0)
  pole.rotation.z=.02*sin(p.z)
  var top:=p+Vector3(0,7.15,0)
  if last!=Vector3.INF:
   for k in 3:_wire(last+Vector3((k-1)*.26,0,0),top+Vector3((k-1)*.26,0,0),.55+.12*k)
  last=top
 _wire(Vector3(1.05,7.1,-2.6),Vector3(HOUSE_X,10.4,-7.),.8)
 kit.cast("StreetLights",Vector3(.25,0.,-5.6),4.3,-.6)
 _lamp(Vector3(-.1,3.9,-5.4),"ffb873",2.1,8.5)
 _lamp(Vector3(3.6,3.3,-24.6),"ffb070",1.1,6.5)
 kit.cast("Bench",Vector3(1.7,.02,-9.2),.82,-PI/2.)

func _plate(at:Vector3,yaw:float)->void:
 # a street that exists only because somebody wrote it down
 var n:=Node3D.new()
 add_child(n)
 n.position=at
 n.rotation.y=yaw
 for spec in [[Vector2(1.04,.30),"e8e6ea",0.],[Vector2(1.0,.26),"1d3f86",.004]]:
  var q:=QuadMesh.new()
  q.size=spec[0]
  var m:=StandardMaterial3D.new()
  m.albedo_color=Color(spec[1])
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  m.albedo_color=m.albedo_color.darkened(.22)
  var b:=MeshInstance3D.new()
  b.mesh=q
  b.material_override=m
  n.add_child(b)
  b.position.z=spec[2]
 var l:=Label3D.new()
 l.text="пер. Маунтвизел   31"
 l.font=load("res://art/type_licensed/DejaVuSansCondensed-Bold.ttf")
 l.font_size=48
 l.outline_size=0
 l.pixel_size=.00172
 l.modulate=Color("dcdde6")
 n.add_child(l)
 l.position=Vector3(0,0,.008)

func _wire(a:Vector3,b:Vector3,sag:float)->void:
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 14:
  var u:=i/14.
  var w:=(i+1)/14.
  var p:=a.lerp(b,u)-Vector3(0,sag*4.*u*(1.-u),0)
  var q:=a.lerp(b,w)-Vector3(0,sag*4.*w*(1.-w),0)
  for o in [Vector3(0,.017,0),(q-p).normalized().cross(Vector3.UP)*.017]:
   for v in [p-o,p+o,q+o,p-o,q+o,q-o]:tool.add_vertex(v)
 var n:=MeshInstance3D.new()
 n.mesh=tool.commit()
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color("17131d")
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 n.material_override=m
 add_child(n)

func _puddle()->void:
 puddle=ShaderMaterial.new()
 puddle.shader=load("res://press/claude/puddle_memory.gdshader")
 puddle.set_shader_parameter("pano",load(DUSK))
 puddle.set_shader_parameter("turn",TURN)
 puddle.set_shader_parameter("wall",load(DIR+"facade_brick.jpg"))
 puddle.set_shader_parameter("memories",load(DIR+"memories.webp"))
 puddle.set_shader_parameter("ground",load(DIR+"asphalt.jpg"))
 puddle.set_shader_parameter("centre",PUDDLE)
 puddle.set_shader_parameter("size",Vector2(3.05,2.30))
 puddle.set_shader_parameter("house",Vector4(HOUSE_X,Z_NEAR,Z_FAR,TALL))
 puddle.set_shader_parameter("card_at",Vector3(-4.9,7.0,-9.))
 puddle.set_shader_parameter("card_right",Vector3(1,0,.10).normalized())
 puddle.set_shader_parameter("card_size",Vector2(10.2,10.2))
 var rings:=PackedVector4Array()
 var spots:=[Vector2(-.2,.1),Vector2(.7,-.4),Vector2(-.8,.3),Vector2(.3,.5),Vector2(-.4,-.5),Vector2(.5,.1)]
 for i in WORDS.size():rings.append(Vector4(PUDDLE.x+spots[i].x,PUDDLE.y+spots[i].y,float(WORDS[i][0])-.16,1.))
 rings.append(Vector4(PUDDLE.x+1.9,PUDDLE.y+.5,966.55,.8))
 puddle.set_shader_parameter("drops",rings)
 var q:=PlaneMesh.new()
 q.size=Vector2(9.4,7.4)
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=puddle
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 n.position=Vector3(PUDDLE.x,.006,PUDDLE.y)
 flash_light=_lamp(Vector3(PUDDLE.x,.8,PUDDLE.y-.5),"fff2dc",0.,6.)

func _swan(tex:String,wide:float)->Node3D:
 var hold:=Node3D.new()
 add_child(hold)
 var t:Texture2D=load(DIR+tex)
 var high:=wide*t.get_height()/float(t.get_width())
 var card:=_wall(tex,Vector2(wide,high),Vector3.ZERO,0.,{gain=1.5 if "black" in tex else .92,low=Color(.92,.80,.74),high=Color(.72,.70,.90)})
 card.reparent(hold,false)
 card.position=Vector3(0,high*.5-.05,0)
 swans.append(hold)
 return hold

func _residents()->void:
 _swan("swan_white.webp",1.12)
 _swan("swan_black.webp",1.55)
 bird=kit.cast("cast914/bird",SILL,.40,0.)
 load("res://press/pigeon_finish.gd").apply(bird)
 bird_scale=bird.scale
 for r in bird.find_children("*","Skeleton3D",true,false):rig=r
 if rig!=null:
  wing_l=rig.find_bone("wing_root.L")
  wing_r=rig.find_bone("wing_root.R")
  bind_l=rig.get_bone_pose_rotation(wing_l)
  bind_r=rig.get_bone_pose_rotation(wing_r)
 walker=kit.cast("Characters_Matt",Vector3(-8.3,.01,-12.1),1.76,PI/2.,"Walk")
 # He is only going for a walk: whatever the original kit put into his hands stays at home.
 for n in walker.find_children("*","MeshInstance3D",true,false):
  if n.skin==null:n.hide()
 var sum:=0.
 var last:=_walk(973.1)
 for i in 300:
  var now:=_walk(973.1+i*.05)
  sum+=now.distance_to(last)
  steps.append(sum)
  last=now
 pug=kit.cast("Characters_Pug",Vector3(6,.01,-8),.44,0.,"Walk")
 bug=Node3D.new()
 add_child(bug)
 bug.scale=Vector3.ONE*.80
 bug_scan=LOUSE.new()
 bug.add_child(bug_scan)
 bug_scan.setup("street")
 meal=load("res://press/claude/bite.gd").new()
 add_child(meal)
 meal.setup(.30,Color("8f8796"),Color("7f7d92"),34,11.)
 meal.position=Vector3(-.50,.012,2.72)
 _lamp(Vector3(-1.15,1.15,3.55),"ffc994",.85,2.6)

func _trees()->void:
 var photo:=load("res://press/claude/photo_tree.gd")
 for s in [[8.5,-1.5,9.6,0],[11.5,-7.5,12.2,2],[6.6,-13.2,9.0,3],[13.5,4.5,12.8,1],[10.5,11.5,10.4,6],[7.4,18.,9.6,4],[-3.,19.5,10.5,2],[-13.,21.,12.,5],
   [9.2,-19.5,11.5,5],[8.0,-27.5,10.2,0],[8.8,-35.,12.6,1],[-9.5,-22.5,9.8,3],[-8.8,-29.5,12.0,2],[-12.,-36.,13.,6],[-2.2,-33.8,10.5,4],[.0,-39.,12.0,0],[5.2,-40.5,11.5,3],[16.,-14.,13.,7],[19.,-30.,14.,1],[17.,13.,13.,9]]:
  photo.plant(self,Vector3(s[0],-.12,s[1]),s[2],s[3],Color("e6d8dc"),int(s[0]*3.)%2==0)
 for s in [[4.8,-35.2],[1.6,-36.8],[3.3,-38.2]]:kit.cast("Bush_Common_Flowers",Vector3(s[0],-.02,s[1]),2.1,s[1])
 for s in [[1.35,-25.4],[4.35,-26.2],[1.3,-29.5],[4.4,-31.2],[.9,-19.8]]:kit.cast("Grass_Wispy_Tall",Vector3(s[0],.0,s[1]),.62,s[1])
 # branches that hang into the path and close it like a curtain
 curtain=Node3D.new()
 add_child(curtain)
 for i in 5:
  var tree:=photo.plant(curtain,Vector3([1.9,4.3,3.1,2.5,3.6][i],-5.2-.5*(i%2),-30.6-.42*i),11.8,[2,0,5,3,2][i],Color("c9bcc6"),i%2==0) as Node3D
  tree.name="Branches%d"%i

func _fallen_leaves()->void:
 var many:=MultiMesh.new()
 many.transform_format=MultiMesh.TRANSFORM_3D
 many.use_colors=true
 var q:=QuadMesh.new()
 q.size=Vector2(.085,.07)
 many.mesh=q
 many.instance_count=90
 leaves=MultiMeshInstance3D.new()
 leaves.multimesh=many
 var m:=ShaderMaterial.new()
 var s:=Shader.new()
 s.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D litter : source_color, repeat_enable;
varying vec4 tone;
void vertex(){tone=COLOR;}
void fragment(){vec2 p=(UV-vec2(.5))*2.0;float r=length(p)*(1.0+.32*sin(atan(p.y,p.x)*5.0));if(r>.92)discard;ALBEDO=tone.rgb*(.55+.9*texture(litter,UV*.10+tone.ba).r);}"""
 m.shader=s
 m.set_shader_parameter("litter",load("res://art/claude/pond/leaves_ground.jpg"))
 leaves.material_override=m
 leaves.custom_aabb=AABB(Vector3(-12,-1,-40),Vector3(24,14,60))
 add_child(leaves)
 for i in many.instance_count:many.set_instance_color(i,[Color(.78,.44,.16,.3),Color(.70,.56,.18,.7),Color(.55,.24,.13,.1),Color(.62,.50,.40,.5)][i%4])

func _curve(keys:Array,t:float,field:int):
 var n:=keys.size()
 var i:=0
 while i<n-2 and t>=float(keys[i+1][0]):i+=1
 var a:Array=keys[maxi(0,i-1)]
 var b:Array=keys[i]
 var c:Array=keys[i+1]
 var d:Array=keys[mini(n-1,i+2)]
 var h:=float(c[0])-float(b[0])
 var u:=clampf((t-float(b[0]))/h,0.,1.)
 var m0=(c[field]-a[field])*(h/maxf(.01,float(c[0])-float(a[0])))
 var m1=(d[field]-b[field])*(h/maxf(.01,float(d[0])-float(b[0])))
 return b[field]*(2.*u*u*u-3.*u*u+1.)+m0*(u*u*u-2.*u*u+u)+c[field]*(-2.*u*u*u+3.*u*u)+m1*(u*u*u-u*u)

func _walk(t:float)->Vector3:
 return Vector3(_curve(WALK,t,1),.012,_curve(WALK,t,2))

func sample(film:Node,t:float)->void:
 var eye:Vector3=_curve(CAMERA,t,1)
 var aim:Vector3=_curve(CAMERA,t,2)
 var moving:=clampf((_curve(CAMERA,t+.05,1) as Vector3).distance_to(_curve(CAMERA,t-.05,1))/.16,0.,1.)
 eye.y+=.026*sin(t*9.6)*moving
 eye.x+=.018*sin(t*4.8)*moving
 film.frame(eye,aim,_curve(CAMERA,t,3),.010*sin(t*1.2)+.006*sin(t*4.8)*moving)
 _bird(t)
 _words(t)
 _louse(t)
 _swans(t,eye)
 _walker(t)
 for i in leaves.multimesh.instance_count:
  var r1:=fposmod(sin(i*12.9898)*43758.5453,1.)
  var r2:=fposmod(sin(i*78.233)*24634.6345,1.)
  var r3:=fposmod(sin(i*37.719)*13758.137,1.)
  var life:=7.+5.*r3
  var s:=fposmod(t/life+r1,1.)
  var at:=Vector3(lerpf(-7.,9.,r2)+.9*sin(t*.9+i)+1.6*s,lerpf(8.5,-.05,s),lerpf(9.,-36.,r1)+.7*cos(t*.7+i*2.))
  leaves.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(t*(1.2+r1)+i,t*(.8+r2),t*.9*r3+i*2.)),at))

func _bird(t:float)->void:
 # It leaves the cook's table, passes the lens and finds the only lit desk.
 var u:=smoothstep(953.90,956.45,t)
 var a:=Vector3(-1.75,1.98,3.6)
 var b:=Vector3(-3.0,3.1,2.4)
 var c:=Vector3(-5.6,5.9,-1.6)
 var at:=a.bezier_interpolate(b,c,SILL,u)
 var next:=a.bezier_interpolate(b,c,SILL,minf(1.,u+.02))
 var way:=next-at
 var landed:=smoothstep(956.2,956.55,t)
 bird.position=at
 var yaw:=atan2(way.x,way.z) if way.length_squared()>.00001 else -1.9
 bird.rotation=Vector3(-.30*(1.-landed),lerp_angle(yaw,1.95+.22*sin(t*.8)*landed,landed),.10*sin(t*9.)*(1.-landed))
 bird.scale=bird_scale
 if rig!=null:
  var flap:=sin(t*30.)*.90*(1.-landed)+landed*.86
  rig.set_bone_pose_rotation(wing_l,bind_l*Quaternion(Vector3.FORWARD,flap))
  rig.set_bone_pose_rotation(wing_r,bind_r*Quaternion(Vector3.FORWARD,-flap))

func _words(t:float)->void:
 var now:=-1
 for i in WORDS.size():
  if t>=float(WORDS[i][0])-.12:now=i
 var amount:=0.
 var before:=0.
 if now>=0:
  amount=smoothstep(float(WORDS[now][0])-.12,float(WORDS[now][0])+.30,t)*(1.-smoothstep(966.1,966.9,t))
  before=(1.-smoothstep(float(WORDS[now][0])-.12,float(WORDS[now][0])+.26,t)) if now>0 else 0.
 puddle.set_shader_parameter("now_",float(WORDS[now][1]) if now>=0 else -1.)
 puddle.set_shader_parameter("now_amount",amount)
 puddle.set_shader_parameter("before_",float(WORDS[now-1][1]) if now>0 else -1.)
 puddle.set_shader_parameter("before_amount",before)
 # Lillian takes one more photograph: of us
 var shot:=t-965.42
 var power:=0. if shot<0. else exp(-shot*9.)*smoothstep(0.,.03,shot)
 puddle.set_shader_parameter("flash",.85*power)
 flash_light.light_energy=2.6*power

func _louse(t:float)->void:
 var go:=smoothstep(962.6,966.75,t)
 var from:=Vector3(-.98,.0,-7.6)
 var to:=Vector3(-1.0,.0,2.74)
 var at:=from.lerp(to,go)
 at.x+=.22*sin(go*9.)*(1.-go)
 var ahead:=from.lerp(to,minf(1.,go+.01))-from.lerp(to,go)
 ahead.x+=.22*(sin((go+.01)*9.)-sin(go*9.))
 var yaw:=atan2(ahead.x,ahead.z) if ahead.length()>.001 else 0.
 var turn:=smoothstep(966.2,967.0,t)
 bug.position=at
 bug.rotation.y=lerp_angle(yaw,PI/2.-.10,turn)
 var eat:=smoothstep(966.95,967.25,t)
 bug_scan.pose(t,(at-from).length()/.80+turn*.5,.05*sin(t*2.3)+eat*(.12+.17*sin(t*12.)*smoothstep(-.4,.5,sin(t*2.1))),.10*sin(t*1.4),maxf(.3,eat))
 meal.sample(t,.35+.65*smoothstep(967.0,972.,t),.30,967.0,974.)

func _swans(t:float,eye:Vector3)->void:
 # Nobody looks at them for two seconds, and the lawn is empty.
 var home:=[Vector3(2.0,.02,-1.1),Vector3(3.75,.02,-2.1)]
 for i in 2:
  var go:=smoothstep(967.5+i*.35,970.2+i*.4,t)
  var a:Vector3=home[i]
  var orbit:=t*.34+i*2.7
  var pond:=Vector3(PUDDLE.x+1.15*cos(orbit),-.05+.012*sin(t*2.+i),PUDDLE.y+.80*sin(orbit))
  var at:=a.lerp(pond,go)
  at.y+=.30*sin(PI*go)
  var hold:=swans[i]
  hold.position=at
  hold.scale=Vector3.ONE*lerpf(1.,.74,go)
  var to_eye:=eye-at
  hold.rotation=Vector3(0,atan2(to_eye.x,to_eye.z)+.16*sin(t*.7+i)*go,.035*sin(t*2.1+i*1.7)*go+.05*sin(t*8.)*sin(PI*go))

func _walker(t:float)->void:
 var p:=_walk(t)
 var q:=_walk(t+.06)-_walk(t-.06)
 var speed:=q.length()/.12
 walker.visible=t>=973.2
 walker.position=p
 if q.length()>.012:walker.rotation.y=atan2(q.x,q.z)
 var i:=clampf((t-973.1)/.05,0.,float(steps.size()-2))
 var far:=lerpf(steps[int(i)],steps[int(i)+1],i-int(i))
 walker.set_meta("route_clock",t)
 walker.set_meta("route_idle",&"Idle" if speed<.28 else &"")
 walker.set_meta("stride_cycles",far/1.55)
 var u:=(t-968.4)/9.5
 pug.visible=u>-.2 and u<1.3
 pug.position=Vector3(6.4-13.2*u,.012,-7.2+2.2*sin(u*2.6))
 pug.rotation.y=atan2(-13.2,2.2*2.6*cos(u*2.6))
 pug.set_meta("route_clock",t)
 pug.set_meta("route_idle",&"")
 pug.set_meta("stride_cycles",maxf(0.,u+.3)*13.4/.72)
 kit.run(t)
 var open:=smoothstep(972.7,973.1,t)*(1.-smoothstep(977.,979.,t))
 door_light.light_energy=2.2*open
 door_glow.material_override.set_shader_parameter("power",.9*open)
