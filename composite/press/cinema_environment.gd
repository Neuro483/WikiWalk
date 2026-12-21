extends Node3D
## The note, the blackout and the uneaten bowl are objects in one room, not captions.
const PREP := 667.30
const STOP := 674.26
const CANCEL := 680.07
const PATH := [
 [667.30,Vector3(-.71,1.65,-.80),Vector3(-1,2.60,-5.70)],
 [669.60,Vector3(-.67,1.58,-1.10),Vector3(-.21,1.42,-2.62)],
 [670.98,Vector3(-.63,1.51,-1.32),Vector3(-.21,1.40,-2.61)],
 [673.24,Vector3(-.59,1.52,-1.37),Vector3(-.21,1.41,-2.61)],
 [674.40,Vector3(-.62,1.59,-1.32),Vector3(-.69,2.03,-4.40)],
 [675.08,Vector3(-.64,1.58,-1.30),Vector3(-.54,1.87,-3.96)],
 [676.95,Vector3(-.60,1.56,-1.39),Vector3(1.05,1.03,-3.18)],
 [679.92,Vector3(-.56,1.52,-1.47),Vector3(.99,1.06,-3.11)],
 [680.55,Vector3(-.63,1.56,-1.48),Vector3(.84,1.41,-3.84)],
 [681.12,Vector3(-.91,1.87,-2.14),Vector3(-1,2.56,-5.70)],
 [681.56,Vector3(-1.,2.46,-3.43),Vector3(-1,2.59,-5.70)]]
var hall
var decor
var note_lamp: OmniLight3D
var cart_lamp: OmniLight3D
var projection: MeshInstance3D
var wash: ShaderMaterial
var cart: Node3D
var wheels: Array[Node3D] = []
var attendant: Node3D
var paper: Node3D
var notice_stool: Node3D
var mats := {}
var aisle_lamps:Array[OmniLight3D]=[]
var surveillance:Node3D
var status:MeshInstance3D
var freddy_glass: StandardMaterial3D
const FREDDY_FEED = preload("res://art/retro1405/freddy_feed.jpg")
const FEED_START := 624.0
const FEED_END := 628.28

func _install_freddy_feed() -> void:
 var housing:=Node3D.new()
 housing.name="AlternateCinemaFeed"
 add_child(housing)
 housing.position=Vector3(1.95,2.29,5.99)
 housing.rotation.y=-.32
 _box(housing,Vector3.ZERO,Vector3(1.025,.81,.19),"332e35",preload("res://press/patina.png"))
 _box(housing,Vector3(0,0,.101),Vector3(.951,.725,.014),"18151a")
 var pane:=QuadMesh.new()
 pane.size=Vector2(.893,.670)
 var glass:=MeshInstance3D.new()
 glass.mesh=pane
 housing.add_child(glass)
 glass.position.z=.111
 freddy_glass=StandardMaterial3D.new()
 freddy_glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 freddy_glass.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 freddy_glass.albedo_texture=FREDDY_FEED
 freddy_glass.uv1_scale=Vector3(.25,.25,1)
 glass.material_override=freddy_glass

func _play_freddy_feed(t: float) -> void:
 if not freddy_glass:return
 var beat:=smoothstep(FEED_START,FEED_START+.20,t)*(1.-smoothstep(FEED_END-.44,FEED_END,t))
 var k:=clampi(floori((t-FEED_START)*5.),0,15)
 freddy_glass.uv1_offset=Vector3(float(k%4)*.25,float(floori(float(k)/4.))*.25,0)
 freddy_glass.albedo_color=Color("111017").lerp(Color("f3ded8"),beat)


func _hall_details(w)->void:
 var rough:=preload("res://press/patina.png")
 # The original Habitat sprite is preserved as the face of an actual fixture.
 for child in decor.get_children():
  if child.get_meta("caption","")=="Habitat · 1985":
   surveillance=child
   break
 if surveillance:
  surveillance.material_override.billboard_mode=BaseMaterial3D.BILLBOARD_DISABLED
  surveillance.rotation.y=-.12
  surveillance.position.z+=.048
  var x:=Vector3(2.,2.97,6.)
  _box(self,x+Vector3(0,0,-.102),Vector3(1.29,.29,.23),"383039",rough)
  _box(self,x+Vector3(0,.202,-.020),Vector3(1.47,.07,.29),"4f4a54",rough)
  _box(self,x+Vector3(.32,.63,-.21),Vector3(.08,.92,.10),"6c5555",rough)
  _box(self,x+Vector3(.32,1.083,-.20),Vector3(.34,.083,.32),"65545e",rough)
  status=_box(self,x+Vector3(.54,-.093,.049),Vector3(.051,.031,.034),"533330")
  status.material_override=status.material_override.duplicate()
  status.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  _install_freddy_feed()
 for i in 4:
  for side in [-1,1]:
   var x:=Vector3(side*1.22,.13,.8+i*1.54)
   _box(self,x,Vector3(.14,.14,.12),"51433f",rough)
   var light:=_box(self,x+Vector3(0,.049,.062),Vector3(.079,.029,.012),"998065")
   light.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   if i%2==0:
    aisle_lamps.append(w.light(x+Vector3(0,.13,.10),"f4be79",.21,1.33))


func setup(w) -> void:
 hall=w
 decor=w.get_node("Decor")
 _hall_details(w)
 preload("res://press/catac_cinema_cameos.gd").new().projection_room(self)
 notice_stool=decor.fit("Stool",Vector3(-.21,.025,-2.65),Vector3(.58,.93,.56),.05)
 notice_stool.name="NoticeStool"
 paper=Node3D.new()
 add_child(paper)
 paper.position=Vector3(-.21,1.38,-2.62)
 paper.rotation=Vector3(-.32,.08,-.035)
 _box(paper,Vector3(0,-.04,-.029),Vector3(.53,.83,.046),"5b4135",preload("res://press/plank_flooring_04.png"))
 _box(paper,Vector3(0,0,.002),Vector3(.455,.594,.009),"d6c3a0")
 _box(paper,Vector3(-.11,-.29,.007),Vector3(.231,.011,.008),"c7ae8f")
 _box(paper,Vector3(.183,-.25,.011),Vector3(.068,.074,.014),"ebd9b4").rotation.z=.145
 _box(paper,Vector3(0,.27,.030),Vector3(.175,.040,.032),"736355")
 # A few broken ink strokes, with no added title or transcription.
 for row in 4:
  for j in [0,1,3,4,5,7]:
   var ink := _box(paper,Vector3(-.151+.041*j,.122-.048*row+.008*sin(j*4.+row),.0095),Vector3(.017+.020*abs(sin(row*3.+j)),.0035,.001),"675041")
   ink.rotation.z=.14*sin(row*2.+j)
 preload("res://press/postal7/postal.gd").new().attach_certificate(w,paper)
 note_lamp=w.light(Vector3(-.47,1.81,-2.11),"ffe5c0",0.,1.26)
 cart=Node3D.new()
 add_child(cart)
 preload("res://press/postal7/postal.gd").new().install_cart(w,cart)
 _box(cart,Vector3(0,.86,0),Vector3(1.08,.087,.70),"593d36",preload("res://press/plank_flooring_04.png"))
 _box(cart,Vector3(0,.37,0),Vector3(.91,.065,.58),"624238",preload("res://press/plank_flooring_04.png"))
 for x in [-.45,.45]:
  for z in [-.27,.27]:
   _box(cart,Vector3(x,.46,z),Vector3(.051,.77,.051),"706867",preload("res://press/patina.png"))
   var wheel := Node3D.new()
   cart.add_child(wheel)
   wheel.position=Vector3(x,.13,z)
   wheels.append(wheel)
   _cylinder(wheel,Vector3.ZERO,.121,.121,.046,"251d23").rotation.x=PI*.5
   _cylinder(wheel,Vector3(0,0,.028),.045,.045,.016,"756052").rotation.x=PI*.5
   _box(wheel,Vector3(0,0,.035),Vector3(.179,.021,.010),"666164")
 _box(cart,Vector3(.86,.91,0),Vector3(.045,.037,.58),"83716a")
 for z in [-.254,.254]:
  _box(cart,Vector3(.696,.877,z),Vector3(.33,.033,.031),"83716a").rotation.z=.41
 var tray := _box(cart,Vector3(-.12,.922,.04),Vector3(.68,.021,.46),"5c4235",preload("res://press/plank_flooring_04.png"))
 tray.rotation.y=.108
 var bowl: Node3D=decor.cast("Table_Plate",Vector3.ZERO,.028,.17)
 bowl.reparent(cart,false)
 bowl.position=Vector3(-.10,.932,.028)
 var pot: Node3D=decor.cast("Pot_1",Vector3.ZERO,.32,-.24)
 pot.reparent(cart,false)
 pot.position=Vector3(.31,.906,-.129)
 # Low-poly servings: a flat, irregular heap of yellow grain, not decorative confetti.
 var heap:=_mesh(cart,SphereMesh.new(),Vector3(-.10,.975,.028),"b99355")
 heap.scale=Vector3(.31,.070,.255)
 var sphere := SphereMesh.new()
 sphere.radial_segments=5
 sphere.rings=2
 for j in 68:
  var r:=sqrt((j+.5)/68.)*(.92+.08*sin(j*2.7))
  var a:=j*2.39996323
  var grain:=_mesh(cart,sphere,Vector3(-.10+.146*r*cos(a),0.989+.028*(1.-r)+.009*sin(j*2.3),.028+.116*r*sin(a)),["d5b674","c2a062","ac8248"][j%3])
  grain.scale=Vector3(.020+.009*abs(sin(j)),.014,.016)
 cart_lamp=w.light(Vector3(.90,1.92,-2.22),"ffbb73",0.,2.85)
 if decor.population914:
  attendant=decor.population914.actor
 projection=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(5.81,3.54)
 projection.mesh=q
 wash=ShaderMaterial.new()
 wash.shader=preload("res://press/cinema_cloth1727.gdshader")
 wash.set_shader_parameter("linen",preload("res://art/surface914/fabric.jpg"))
 wash.set_shader_parameter("passage",preload("res://art/night917/cinema-aperture.jpg"))
 projection.material_override=wash
 add_child(projection)
 projection.position=Vector3(-1,2.65,-5.694)
 projection.hide()
 # The next screen is wound onto a real roller over the existing screen.
 # Leave Cohl's original projection face and its timing alone.
 var roller:=_cylinder(self,Vector3(-1,4.432,-5.685),.054,.054,5.86,"716353")
 roller.rotation.z=PI*.5
 for edge in [-1,1]:
  _box(self,Vector3(-1+edge*2.965,4.435,-5.742),Vector3(.144,.164,.174),"493e44",preload("res://press/patina.png"))


func play(t: float) -> void:
 _play_freddy_feed(t)
 hall.page.hide()
 # Stool and document exist throughout. A hinged back lifts the note
 # off its support; both are real objects even if the viewer looks back.
 var raised:=smoothstep(656.40,657.48,t)
 paper.visible=true
 notice_stool.visible=true
 paper.position=Vector3(-.21,lerpf(.985,1.38,raised),lerpf(-2.66,-2.62,raised))
 paper.rotation=Vector3(lerpf(-PI*.5,-.32,raised),.08,-.035)
 decor.notice_blackout.hide()
 var length:=smoothstep(659.44,660.52,t)
 projection.visible=length>.001
 projection.scale.y=maxf(.001,length)
 projection.position.y=4.42-1.77*length
 var shaft:=smoothstep(666.60,669.60,t)*(1.-smoothstep(STOP-.025,STOP+.12,t))
 decor.projector.light_energy=(1.15+.09*sin(t*47.))*shaft if t>=659.44 else decor.projector.light_energy
 if status:
  var live:=smoothstep(629.95,630.12,t)*(1.-smoothstep(633.28,633.77,t))
  status.material_override.albedo_color=Color("4b312d").lerp(Color("ac4636"),live*(.84+.16*sin(t*9.)))
 for lamp in aisle_lamps:
  lamp.light_energy=.24-.16*smoothstep(STOP,STOP+.38,t)
 var transfer:=smoothstep(680.70,681.16,t)
 wash.set_shader_parameter("lamp",shaft)
 wash.set_shader_parameter("handoff",transfer)
 note_lamp.light_energy=(.84+.04*sin(t*4.))*smoothstep(668.1,670.2,t)*(1.-smoothstep(STOP,STOP+.29,t))
 # The attendant walks up to a parked cart in the right-hand bay;
 # it does not spawn under the hand on the cue.
 cart.visible=true
 var arrive:=smoothstep(674.95,677.20,t)
 var leave:=smoothstep(CANCEL,681.56,t)
 var x:=lerpf(2.94,1.08,arrive)+1.85*leave
 cart.position=Vector3(x,.025,-3.17-.16*leave)
 cart.rotation.y=.12-.15*arrive-.14*leave
 for wheel in wheels:wheel.rotation.z=(2.94-x)/.121
 cart_lamp.light_energy=2.4*smoothstep(675.03,675.85,t)*(1.-smoothstep(680.21,681.32,t))
 if attendant and t>=674.7:
  attendant.position=cart.to_global(Vector3(1.04,-.005,-.37))
  attendant.rotation.y=cart.rotation.y-PI/2
  if (t<677.20 or t>=CANCEL) and decor.population914.first_player:
   var stride:float=(2.94-x)*.66
   decor.population914._clip(decor.population914.first_player,&"Walk",stride)
  _guide_cart_hand()


func camera(t: float) -> Array:
 if t<PREP:return []
 for j in range(1,PATH.size()):
  var a: Array=PATH[j-1]
  var b: Array=PATH[j]
  if t<=b[0] or j==PATH.size()-1:
   var f:=smoothstep(a[0],b[0],t)
   return [a[1].lerp(b[1],f),a[2].lerp(b[2],f)]
 return []

func _mesh(parent: Node3D,geom: Mesh,p: Vector3,c: String,tex: Texture2D=null) -> MeshInstance3D:
 var k:=c+str(tex)
 if not mats.has(k):
  var m:=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.91
  if tex:
   m.albedo_texture=tex
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
  mats[k]=m
 var obj:=MeshInstance3D.new()
 obj.mesh=geom
 obj.material_override=mats[k]
 parent.add_child(obj)
 obj.position=p
 return obj

func _box(parent: Node3D,p: Vector3,d: Vector3,c: String,tex: Texture2D=null) -> MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=d
 return _mesh(parent,b,p,c,tex)

func _cylinder(parent: Node3D,p: Vector3,top: float,bottom: float,h: float,c: String) -> MeshInstance3D:
 var cyl:=CylinderMesh.new()
 cyl.height=h
 cyl.top_radius=top
 cyl.bottom_radius=bottom
 cyl.radial_segments=10
 return _mesh(parent,cyl,p,c)

# Preserve the original walk and shoulders. The nearest hand bends toward the
# end of the handle; the grip never drags the rest of the model into the cart.
func _guide_cart_hand() -> void:
 var bones:=attendant.find_children("*","Skeleton3D",true,false)
 if bones.is_empty():return
 var rig:=bones[0] as Skeleton3D
 rig.force_update_all_bone_transforms()
 var target:=rig.to_local(cart.to_global(Vector3(.86,.911,-.246)))
 var arm:=rig.find_bone("UpperArm.L")
 var other:=rig.find_bone("UpperArm.R")
 var use:="L"
 if arm<0 or other<0:return
 if rig.get_bone_global_pose(other).origin.distance_to(target)<rig.get_bone_global_pose(arm).origin.distance_to(target):
  arm=other
  use="R"
 var fore:=rig.find_bone("LowerArm."+use)
 var finger:=rig.find_bone("Middle1."+use)
 if fore<0 or finger<0:return
 var A:=rig.get_bone_global_pose(arm)
 var B:=rig.get_bone_global_pose(fore)
 var C:=rig.get_bone_global_pose(finger)
 var l1:=A.origin.distance_to(B.origin)
 var l2:=B.origin.distance_to(C.origin)
 var v:=target-A.origin
 if minf(l1,l2)<.01 or v.length()<.05:return
 var axis:=v.normalized()
 var d:=clampf(v.length(),absf(l1-l2)+.012,l1+l2-.012)
 var reach:=A.origin+axis*d
 var h:=(l1*l1-l2*l2+d*d)/(2.*d)
 var offset:=sqrt(maxf(.0,l1*l1-h*h))
 var plane:=(B.origin-A.origin).slide(axis)
 if plane.length()<.003:plane=Vector3.DOWN.slide(axis)
 var elbow:=A.origin+axis*h+plane.normalized()*offset
 A.basis=Basis(Quaternion((B.origin-A.origin).normalized(),(elbow-A.origin).normalized()))*A.basis
 B.basis=Basis(Quaternion((C.origin-B.origin).normalized(),(reach-elbow).normalized()))*B.basis
 B.origin=elbow
 rig.set_bone_global_pose(arm,A)
 rig.force_update_all_bone_transforms()
 rig.set_bone_global_pose(fore,B)
