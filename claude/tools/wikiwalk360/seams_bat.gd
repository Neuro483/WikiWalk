extends Node3D
## Site-specific architecture for the spherical version. Two fixed copies
## of each threshold share local dimensions, not a camera-following matte.
const BRICK=preload("res://art/surface914/brick.jpg")
const STONE=preload("res://art/surface914/stone.jpg")
const PLANK=preload("res://press/plank_flooring_04.png")
const IRON=preload("res://art/surface914/metal.jpg")
const TILE=preload("res://art/surface914/tile.jpg")
var post:Node3D
var cage:Node3D
var nadar_threshold:Node3D
var gate:Array[Node3D]=[]
var lattice:Array[Node3D]=[]
var warm:StandardMaterial3D
var brass:StandardMaterial3D
var slate:StandardMaterial3D
var status_lamp:MeshInstance3D
var cage_louvers:Array[Node3D]=[]

func built(t:Texture2D,c:String,repeat:Vector2=Vector2.ONE)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=t
 m.albedo_color=Color(c)
 m.uv1_scale=Vector3(repeat.x,repeat.y,1.)
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.disable_fog=true
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.91
 return m

func box(parent:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var q:=BoxMesh.new()
 q.size=s
 n.mesh=q
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 n.position=p
 return n

func bar(parent:Node3D,a:Vector3,b:Vector3,th:Vector2,m:Material)->void:
 var x:=box(parent,(a+b)*.5,Vector3(th.x,a.distance_to(b),th.y),m)
 x.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))

func _ready()->void:
 var oak:=built(PLANK,"645850",Vector2(1.3,2.1))
 var plank:=built(PLANK,"514742",Vector2(1.35,1.3))
 var ashlar:=built(STONE,"8c7265",Vector2(1.0,1.7))
 var brick:=built(BRICK,"956e57",Vector2(2.5,1.8))
 var tile:=built(TILE,"68575d",Vector2(2.5,2.8))
 brass=built(IRON,"a98159")
 slate=built(IRON,"544754")
 warm=brass.duplicate()
 warm.albedo_color=Color("f1a86c")
 warm.albedo_texture=null
 post=Node3D.new()
 post.name="PharmacyPostalVestibule"
 add_child(post)
 # The approach is dry stone, with an iron threshold and glazed leaves.
 box(post,Vector3(0,-1.547,1.21),Vector3(3.43,.14,4.27),tile)
 box(post,Vector3(0,-1.454,.53),Vector3(2.61,.045,.30),ashlar)
 box(post,Vector3(0,-1.424,.57),Vector3(2.45,.025,.085),brass)
 # This porch continues beyond the glazed leaves and shares the same blind
 # service returns on both banks; it doesn't follow the viewer.
 var rain_oak:=built(PLANK,"4e443f",Vector2(1.64,1.14))
 var wool_stone:=built(STONE,"52514f",Vector2(1.3,1.75))
 var amber:=built(STONE,"686457",Vector2(1.6,1.8))
 var amber_dim:=built(STONE,"5c594e",Vector2(1.2,1.65))
 for side in [-1,1]:
  var x:=float(side)
  box(post,Vector3(x*1.77,-.32,2.95),Vector3(.34,3.06,2.56),wool_stone)
  box(post,Vector3(x*1.54,-1.42,3.55),Vector3(.25,.15,1.64),ashlar)
  box(post,Vector3(x*1.56,1.14,3.18),Vector3(.32,.23,2.14),rain_oak)
  box(post,Vector3(x*1.52,-.30,1.40),Vector3(.32,2.92,1.93),brick)
  box(post,Vector3(x*1.43,-.23,.56),Vector3(.23,2.86,.52),ashlar)
  box(post,Vector3(x*1.43,-1.42,.51),Vector3(.34,.32,.65),ashlar)
  box(post,Vector3(x*1.43,1.06,.58),Vector3(.36,.15,.57),ashlar)
  box(post,Vector3(x*1.13,.45,1.97),Vector3(.095,.075,.09),warm)
  box(post,Vector3(x*1.19,.46,1.99),Vector3(.15,.23,.15),brass)
  var door:=Node3D.new()
  post.add_child(door)
  door.position=Vector3(x*1.20,-.26,2.02)
  gate.append(door)
  var dx:=-x
  box(door,Vector3(dx*.595,-.72,0),Vector3(1.17,1.10,.094),oak)
  box(door,Vector3(dx*.595,-.29,.061),Vector3(1.19,.077,.031),brass)
  box(door,Vector3(dx*.595,.90,0),Vector3(1.18,.108,.107),oak)
  for col in 6:
   box(door,Vector3(dx*(.04+col*.219),.30,0),Vector3(.052,1.26,.084),oak)
  for y in [.16,.51,.73]:
   box(door,Vector3(dx*.595,y,0),Vector3(1.16,.045,.071),oak)
  # Pebbled old glass gives the room lamps a solid reflection and prevents
  # an unrelated street sky flashing through each individual glazing cell.
  for col in 5:
   for row in 4:
    var lows:=[-.265,.188,.538,.758]
    var highs:=[.136,.484,.702,.842]
    var y:float=(float(lows[row])+float(highs[row]))*.5
    var style:Material=amber if posmod(col+row*2+side,4)!=0 else amber_dim
    box(door,Vector3(dx*(.148+col*.219),y,-.019),Vector3(.171,float(highs[row])-float(lows[row]),.023),style)

  box(door,Vector3(dx*1.01,-.40,.078),Vector3(.15,.065,.09),brass)
 for j in 11:
  var a:=PI*j/10.
  var b:=box(post,Vector3(1.40*cos(a),1.013+.73*sin(a),.58),Vector3(.31,.27,.54),ashlar)
  b.rotation.z=a
 box(post,Vector3(0,1.76,1.43),Vector3(3.30,.16,2.25),plank)
 # A heavy stone back transom shaves the sky/dark discontinuity above the
 # closed leaves; the actual doorway bars retain small honest sightlines.
 box(post,Vector3(0,1.50,2.075),Vector3(2.79,.61,.34),ashlar)
 box(post,Vector3(0,1.24,2.073),Vector3(2.83,.12,.43),brass)
 # Fixed underside of the outer porch and a wood transom immediately over
 # the doors. The exterior remains visible through the opening when ajar.
 box(post,Vector3(0,1.395,2.95),Vector3(3.60,.34,2.50),rain_oak)
 box(post,Vector3(0,.965,2.033),Vector3(2.90,.43,.23),rain_oak)
 box(post,Vector3(0,.766,2.014),Vector3(2.90,.105,.27),ashlar)
 for slat in 8:
  var x:=.338*(slat-3.5)
  box(post,Vector3(x,.985,1.911),Vector3(.284,.119,.024),wool_stone)

 for j in 3:
  box(post,Vector3(0,1.68,.65+.60*j),Vector3(3.0,.11,.14),oak)
 # The corner dispensary occupies the same stone return on both banks.
 # These two shallow cases frame the geographical change. They preserve the
 # central view into the room and the actual street beyond the side edge.
 var disp_wood:=built(preload("res://art/surface914/wood.jpg"),"806359",Vector2(1.6,1.1))
 var disp_dark:=built(preload("res://art/surface914/wood.jpg"),"503b40")
 var blue_glass:=built(IRON,"50658d")
 var amber_glass:=built(IRON,"a6693e")
 var paper:=built(STONE,"cfb184")
 for sign in [-1,1]:
  var side:=float(sign)
  box(post,Vector3(side*1.57,-.31,-.03),Vector3(.32,2.52,1.53),ashlar)
  box(post,Vector3(side*1.446,-1.301,-.038),Vector3(.26,.26,1.43),disp_wood)
  box(post,Vector3(side*1.481,-.31,-.050),Vector3(.132,1.77,1.32),disp_dark)
  box(post,Vector3(side*1.417,.63,-.048),Vector3(.21,.105,1.49),disp_wood)
  for z in [-.704,.608]:
   box(post,Vector3(side*1.413,-.298,z),Vector3(.232,1.91,.094),disp_wood)
  for row in 3:
   var y:float=-.975+row*.462
   box(post,Vector3(side*1.386,y,-.040),Vector3(.245,.085,1.29),disp_wood)
   for col in 4:
    var j:int=row*4+col+int(sign)
    if posmod(j,7)==4:continue
    var z:float=-.478+.295*col
    var r:float=.056+.012*posmod(j,3)
    var h:float=.154+.031*posmod(j+1,3)
    var glass:Material=blue_glass if posmod(j+row,3)==0 else amber_glass
    box(post,Vector3(side*1.378,y+.036+(.43*h),z),Vector3(r*1.70,h*.86,r*1.78),glass)
    box(post,Vector3(side*1.378,y+.036+h*.98,z),Vector3(r*.97,h*.24,r*.96),glass)
    box(post,Vector3(side*1.377,y+.043+h*1.14,z),Vector3(r*1.10,.026,r*1.12),brass)
    box(post,Vector3(side*(1.370-r*.8),y+.041+h*.38,z),Vector3(.012,h*.35,r*1.33),paper)
 # A service lift at the cinema reel, open towards the original
 # matching reel/gear. Rear cage and axle mount share the shaft.
 cage=Node3D.new()
 cage.name="ReelToHoistCage"
 add_child(cage)
 box(cage,Vector3(0,-1.46,0.89),Vector3(2.30,.10,2.47),oak)
 for j in 9:
  box(cage,Vector3(0,-1.394,-.22+j*.276),Vector3(2.25,.04,.021),slate)
 for side in [-1,1]:
  var x:=float(side)
  for z in [.17,1.85]:
   box(cage,Vector3(x*1.13,.12,z),Vector3(.103,3.18,.10),slate)
   for y in [-1.19,1.11]:
    box(cage,Vector3(x*1.13,y,z),Vector3(.169,.135,.158),brass)
  for y in [-.54,.70,1.47]:
   box(cage,Vector3(x*1.14,y,1.01),Vector3(.086,.08,1.81),slate)
  bar(cage,Vector3(x*1.13,-1.21,.17),Vector3(x*1.13,-.54,1.85),Vector2(.065,.067),brass)
 for z in [.28,1.83]:
  box(cage,Vector3(0,1.52,z),Vector3(2.35,.098,.12),slate)
 for j in 7:
  var x:=(j-3)*.35
  box(cage,Vector3(x,1.55,1.01),Vector3(.052,.09,1.74),brass)
 box(cage,Vector3(0,-1.15,1.84),Vector3(2.31,.13,.096),slate)
 box(cage,Vector3(0,1.39,1.84),Vector3(2.35,.10,.10),slate)
 for side in [-1,1]:
  var x:=float(side)
  var leaf:=Node3D.new()
  cage.add_child(leaf)
  leaf.position=Vector3(x*1.09,-.02,1.85)
  lattice.append(leaf)
  for j in 4:
   box(leaf,Vector3(-x*(j*.30+.08),-.04,0),Vector3(.052,2.49,.062),slate)
  for y in [-.71,.14,.79]:
   box(leaf,Vector3(-x*.521,y,0),Vector3(1.08,.067,.071),brass)
  box(leaf,Vector3(-x*.10,-.04,.08),Vector3(.12,.22,.11),warm)
  bar(leaf,Vector3(-x*.1,-1.12,-.014),Vector3(-x*.96,1.21,-.014),Vector2(.043,.047),slate)
 # The back of the service bay is a material machine wall. The two
 # spaces share this short return and the same working status light.
 # Nothing sits between the viewer and the established matching wheel.
 var wall:=built(BRICK,"615355",Vector2(1.46,1.65))
 var liner:=built(PLANK,"6d5e59",Vector2(1.1,2.4))
 var plinth:=built(STONE,"796965",Vector2(1.4,1.08))
 var grime:=built(IRON,"423b43")
 var lining:=Node3D.new()
 lining.name="LiftServiceBay"
 cage.add_child(lining)
 box(lining,Vector3(0,-.077,2.515),Vector3(2.48,2.88,.17),wall)
 box(lining,Vector3(0,-1.37,2.39),Vector3(2.52,.23,.44),plinth)
 box(lining,Vector3(0,1.34,2.385),Vector3(2.51,.19,.41),plinth)
 for side in [-1,1]:
  var x:float=1.188*side
  # The shoulder-height pressboard sides remain outside the clear passage.
  box(lining,Vector3(x,-.95,1.42),Vector3(.095,.88,2.15),liner)
  box(lining,Vector3(x,-.493,1.43),Vector3(.135,.065,2.18),brass)
  box(lining,Vector3(x,.08,2.371),Vector3(.136,2.72,.24),grime)
  box(lining,Vector3(x*.79,.09,2.385),Vector3(.072,2.71,.045),brass)
  var louver:=Node3D.new()
  louver.name="LiftGuardLeft" if side<0 else "LiftGuardRight"
  cage.add_child(louver)
  louver.position=Vector3(x,-.11,.29)
  for zz in [.32,1.66]:
   box(lining,Vector3(x*1.015,1.25,zz),Vector3(.048,2.38,.054),grime)

  cage_louvers.append(louver)
  var panel:=built(IRON,"65565a",Vector2(1.38,1.48))
  box(louver,Vector3(0,-.015,.715),Vector3(.072,1.31,1.42),panel)
  box(louver,Vector3(0,.691,.720),Vector3(.103,.133,1.43),brass)
  box(louver,Vector3(0,-.688,.720),Vector3(.103,.116,1.43),slate)
  for j in 3:
   box(louver,Vector3(-.04*side,.29-.226*j,.715),Vector3(.041,.032,1.37),grime)
  for zz in [.058,1.374]:
   box(louver,Vector3(0,.020,zz),Vector3(.093,1.48,.061),slate)

  for y in [-.94,.97]:
   box(lining,Vector3(x*.78,y,2.358),Vector3(.14,.08,.04),slate)
 # A hand-operated steel access plate with a small amber lamp. It gives
 # the rear view a stable subject, not a featureless dark obstruction.
 box(lining,Vector3(0,.29,2.398),Vector3(.65,.94,.055),grime)
 for j in 8:
  box(lining,Vector3(0,-.072+.102*j,2.350),Vector3(.53,.033,.039),slate)
 box(lining,Vector3(0,.687,2.328),Vector3(.32,.11,.08),brass)
 status_lamp=box(lining,Vector3(0,.684,2.278),Vector3(.153,.056,.021),warm.duplicate())
 box(lining,Vector3(.235,-.15,2.321),Vector3(.047,.16,.045),brass)
 # An open, worn stone throat between the quarry and archive. It is
 # the same geometry in two local sets, never a camera-following overlay.
 nadar_threshold=Node3D.new()
 nadar_threshold.name="NadarStoneThreshold"
 add_child(nadar_threshold)
 var bedding:=built(STONE,"4e4143",Vector2(1.15,1.45))
 var cut_face:=built(STONE,"625148",Vector2(1.14,1.02))
 var worn:=built(TILE,"4f3d37",Vector2(1.34,1.08))
 var throat_brick:=built(BRICK,"4b3935",Vector2(1.75,1.38))
 var timber:=built(PLANK,"3b2b26",Vector2(1.4,1.5))
 var wick:=built(IRON,"8a6e53")
 for side in [-1,1]:
  var x:=float(side)
  for course in 4:
   var y:=-1.24+.48*course
   box(nadar_threshold,Vector3(x*(1.46+.025*(course%2)),y,1.209),Vector3(.32,.477,1.39),throat_brick if course%2 else bedding)
  box(nadar_threshold,Vector3(x*1.39,-1.477,1.20),Vector3(.29,.145,1.41),cut_face)
  box(nadar_threshold,Vector3(x*1.307,-.98,1.201),Vector3(.105,.066,1.35),timber)
  box(nadar_threshold,Vector3(x*1.29,-.46,1.535),Vector3(.095,.21,.066),brass)
  box(nadar_threshold,Vector3(x*1.22,-.38,1.535),Vector3(.077,.058,.094),wick)
 for i in range(13):
  var phi:=PI*float(i)/12.
  var p:=Vector3(1.44*cos(phi),.17+1.32*sin(phi),1.659)
  var arch:=box(nadar_threshold,p,Vector3(.27,.40,.42),cut_face if i%3!=1 else bedding)
  arch.rotation.z=phi
  var arch_liner:=box(nadar_threshold,p-Vector3(0,0,.53),Vector3(.26,.39,.66),bedding)
  arch_liner.rotation.z=phi
 for i in 4:
  box(nadar_threshold,Vector3(0,-1.555,.58+float(i)*.335),Vector3(2.94,.11,.327),worn)
 nadar_threshold.hide()
 post.hide()
 cage.hide()

func anchor(p:Vector3,rear:Vector3)->Transform3D:
 return Transform3D(Basis.looking_at(Vector3(-rear.x,0,-rear.z).normalized(),Vector3.UP),p)

func sample(t:float,source:Transform3D)->Transform3D:
 post.visible=t>=352.02 and t<361.
 cage.visible=t>=709.36 and t<716.40
 nadar_threshold.visible=t>=549.99 and t<582.27
 if nadar_threshold.visible:
  nadar_threshold.global_transform=anchor(Vector3(-2.582366,3.330289,1.187204),Vector3(.141875,0,.978685)) if t<553.42 else anchor(Vector3(-.007649,1.862608,5.481429),Vector3(.159233,0,.977007))
 var result:=source
 if post.visible:
  var before:=t<355.74
  post.global_transform=anchor(Vector3(-3.00,1.650,5.00),Vector3(-.477,0,.795)) if before else anchor(Vector3(5.926,1.655,15.84),Vector3(-.02185,0,.9997))
  var shut:=smoothstep(354.65,355.45,t)
  for k in 2:
   gate[k].rotation.y=(1.34*(1.-shut))*(-1. if k==0 else 1.)
  # For the sphere only, close the pitch mismatch at the real threshold.
  # The ordinary Godot frame follows the unchanged original camera.
  var phase:=smoothstep(354.57,355.68,t)*(1.-smoothstep(355.74,356.48,t))
  var horiz:=anchor(source.origin,source.basis.z).basis
  result.basis=source.basis.slerp(horiz,phase)
 if cage.visible:
  var before:=t<712.88
  cage.global_transform=anchor(Vector3(.221384,2.076,-5.892631),Vector3(-.94575,0,.32478)) if before else anchor(Vector3(-.461856,2.3079,5.001223),Vector3(.86712,0,.498025))
  var close:=smoothstep(711.7,712.73,t)
  var exit:=smoothstep(713.43,714.83,t)
  for k in 2:lattice[k].rotation.y=(.99*(1.-close)+1.08*exit)*(-1. if k==0 else 1.)
  var open_sides:=1.-smoothstep(711.89,712.54,t)+smoothstep(713.56,714.79,t)
  # Vertical guide travel leaves the diagonal approach unobstructed.
  for i in cage_louvers.size():
   cage_louvers[i].position.y=-.11+1.78*open_sides
  var lamp_phase:=smoothstep(711.56,712.30,t)*(1.-smoothstep(713.63,714.28,t))
  status_lamp.material_override.albedo_color=Color("633b31").lerp(Color("f3bb76"),lamp_phase)
 return result
