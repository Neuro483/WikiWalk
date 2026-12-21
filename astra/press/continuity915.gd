extends Node3D
## Two match cuts built from the existing locations; animation is seekable.
const CUT := 712.88
var wheel: Node3D
var iron := preload("res://art/surface914/metal.jpg")
var timber := preload("res://press/plank_flooring_04.png")
var deck: Node3D
var rail: Node3D

func piece(parent: Node3D, p: Vector3, size: Vector3, tint: String, which := 0, tex: Texture2D = null) -> MeshInstance3D:
 var o := MeshInstance3D.new()
 if which != 0:
  var c := CylinderMesh.new()
  c.top_radius=size.x
  c.bottom_radius=size.x
  c.height=size.z
  c.radial_segments=24
  o.mesh=c
  o.rotation.x=PI*.5
 else:
  var b := BoxMesh.new()
  b.size=size
  o.mesh=b
 var m := StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.89
 o.material_override=m
 parent.add_child(o)
 o.position=p
 return o

func build_assembly(as_reel: bool) -> void:
 wheel=Node3D.new()
 add_child(wheel)
 var metal := "a77450" if as_reel else "a96837"
 var edge := "deac76" if as_reel else "b58550"
 piece(wheel,Vector3.ZERO,Vector3(.155,.155,.19),"654c43",1,iron)
 for i in 24:
  var a:=TAU*i/24.
  var p:=Vector2(sin(a),cos(a))
  var side := piece(wheel,Vector3(p.x*.62,p.y*.62,0),Vector3(.197,.075,.09),edge,0,iron)
  side.rotation.z=-a
  if i%4==0:
   var arm := piece(wheel,Vector3(p.x*.31,p.y*.31,.018),Vector3(.092,.59,.071),metal,0,iron)
   arm.rotation.z=-a
   piece(wheel,Vector3(p.x*.47,p.y*.47,.08),Vector3(.018,.018,.055),"d2bb99",1)
  if not as_reel:
   var tooth := piece(wheel,Vector3(p.x*.69,p.y*.69,.006),Vector3(.103,.116,.106),metal,0,iron)
   tooth.rotation.z=-a
 if as_reel:
  piece(self,Vector3(.06,-.73,-.08),Vector3(.74,.37,.45),"59372c",0,iron)
  piece(self,Vector3(-.25,-.68,.17),Vector3(.20,.20,.20),"af986a",1,iron)
  piece(self,Vector3(.02,-.48,-.10),Vector3(.20,.88,.18),"53433b",0,iron)
  piece(self,Vector3(.19,-.47,.07),Vector3(.035,.80,.018),"826655")
  piece(self,Vector3(.12,-.95,-.10),Vector3(1.0,.085,.59),"896948",0,timber)
 else:
  for dx in [-.91,.91]:
   piece(self,Vector3(dx,-.07,-.16),Vector3(.08,2.4,.15),"64514c",0,iron)
  deck=Node3D.new()
  add_child(deck)
  for j in 6:
   piece(deck,Vector3(-.87+j*.284,0,.24),Vector3(.27,.12,1.10),"89664d",0,timber)
  for dx in [-.72,.72]:
   piece(deck,Vector3(dx,-.13,.24),Vector3(.21,.17,1.17),"5c4340",0,iron)
  rail=Node3D.new()
  deck.add_child(rail)
  for dx in [-.88,.88]:
   piece(rail,Vector3(dx,.33,.23),Vector3(.052,.068,1.11),"987252",0,timber)
   for dz in [-.28,.75]:
    piece(rail,Vector3(dx,.19,dz),Vector3(.072,.40,.072),"725047",0,iron)
 var l := OmniLight3D.new()
 add_child(l)
 l.position=Vector3(-.57,.82,1.41)
 l.omni_range=3.0
 l.light_energy=.94
 l.light_color=Color("f6b982")

func phase(t: float) -> float:
 # The exact phase survives the cut; the gearing then comes under load.
 var d:=t-CUT
 return -.67-1.42*d+.33*pow(maxf(0.,d),1.32)

func prepare_reel(parent: Node3D) -> void:
 name="ContinuityReel"
 parent.add_child(self)
 position=Vector3(1.99,2.06,-6.50)
 rotation.y=-1.24
 build_assembly(true)
 visible=false

func reel_frame(cam: Node, t: float) -> void:
 visible=t>=710.02
 if not visible:return
 wheel.rotation.z=phase(t)
 var old: Vector3=cam.eye.position
 var old_aim: Vector3=old-cam.eye.global_basis.z*3.4
 var settle:=smoothstep(710.16,712.82,t)
 var final:=to_global(Vector3(0.,.016,1.87))
 cam.frame(old.lerp(final,settle),old_aim.lerp(global_position,settle),lerpf(62.,53.,settle),0.)

func prepare_lift(parent: Node3D, p: Vector3, step: Vector3) -> void:
 name="ContinuityLift"
 parent.add_child(self)
 position=p+Vector3.UP*1.52+step*1.87
 var n:=Vector3(step.x,0,step.z).normalized()
 look_at(position+n,Vector3.UP)
 build_assembly(false)

func lift_frame(cam: Node, t: float, p: Vector3, q: Vector3, f: float, roll: float) -> void:
 visible=t<716.35
 if not visible:return
 wheel.rotation.z=phase(t)
 var lift:=smoothstep(CUT+.24,715.52,t)
 deck.position.y=-1.30+.83*lift
 var leave:=smoothstep(713.47,716.23,t)
 var match_eye:=to_global(Vector3(0,.016+lift*.48,1.87))
 var match_aim:=global_position+Vector3.UP*(.14*lift-.31*smoothstep(713.31,714.28,t))
 cam.frame(match_eye.lerp(p,leave),match_aim.lerp(q,leave),lerpf(53.,f,leave),roll*leave)
