extends Node3D
## Physical quotes: a pressed emblem on the ledge, a jamb card, and a tape prop.
const DOOM=preload("res://art/catac_cinema/doom_m_skull1.png")
const SANS=preload("res://art/catac_cinema/sans_chill_6.png")
const VHS=preload("res://art/catac_cinema/wikiwalk_vhs.jpg")
const PATINA=preload("res://press/patina.png")

const EXIT_LINES=[
 preload("res://art/projection_props0819/sortie.jpg"),
 preload("res://art/projection_props0819/exit.jpg"),
 preload("res://art/projection_props0819/vyhod.jpg"),
 preload("res://art/projection_props0819/backrooms.jpg"),
]
const SIDE_TAPES=[
 preload("res://art/projection_props0819/shrek.jpg"),
 preload("res://art/projection_props0819/lost.jpg"),
 preload("res://art/projection_props0819/wedding.jpg"),
]

func ossuary(parent:Node3D) -> void:
 parent.add_child(self)
 name="CatacombReferences"
 # Wrong-way navigation preoccupies the passage's margins, not the centre.
 wayfinding(Vector3(-1.05,2.38,-9.897),.04,-.048,.61,EXIT_LINES[0])
 wayfinding(Vector3(1.057,2.43,-9.897),-.03,.051,.51,EXIT_LINES[1])
 wayfinding(Vector3(-1.04,2.10,-9.886),.02,.087,.58,EXIT_LINES[2])
 wayfinding(Vector3(1.04,2.15,-9.881),-.05,-.034,.68,EXIT_LINES[3])
 # Sideline in the stratigraphy shot, before the camera observes the real geometry of remains.
 var tag:=at(Vector3(2.529,1.79,2.095),-PI*.5)
 tag.rotation.z=.049
 box(tag,Vector3.ZERO,Vector3(.326,.295,.052),Color("32272a"),PATINA)
 box(tag,Vector3(0,0,.026),Vector3(.288,.255,.007),Color("4c3432"),PATINA)
 var q:=image(tag,Vector3(0,0,.032),Vector2(.235,.21),DOOM,Color("d4a47f"),true)
 q.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 for x in [-.136,.136]:
  box(tag,Vector3(x,.122,.034),Vector3(.019,.019,.012),Color("a98261"))
 # A separate still, tucked onto the arch's left jamb, not a jumpscare.
 var card:=at(Vector3(-1.13,1.55,-9.73),.10)
 card.rotation.z=-.049
 box(self,Vector3(-1.322,1.55,-9.864),Vector3(.34,.056,.231),Color("524a4c"),PATINA)
 box(card,Vector3.ZERO,Vector3(.433,.32,.052),Color("302932"),PATINA)
 image(card,Vector3(0,0,.029),Vector2(.391,.277),SANS,Color("a69d8c"),true)

func wayfinding(p:Vector3,yaw:float,tilt:float,width:float,tex:Texture2D) -> void:
 var plate:=at(p,yaw)
 plate.rotation.z=tilt
 var h:=width*81./300.
 box(plate,Vector3.ZERO,Vector3(width+.012,h+.009,.025),Color("302727"),PATINA)
 image(plate,Vector3(0,0,.013),Vector2(width,h),tex,Color("d9c1a8"))
 # A short metal stay takes the load back to the existing jamb.
 box(self,Vector3(p.x+signf(p.x)*.18,p.y-.014,-9.945),Vector3(.42,.067,.095),Color("4a3e34"),PATINA)

func projection_room(parent:Node3D) -> void:
 parent.add_child(self)
 name="MasterTape"
 var tape:=at(Vector3(-4.37,1.567,8.35),2.34)
 tape.rotation.x=-.19
 tape.rotation.z=-.052
 box(tape,Vector3(0,-.013,-.009),Vector3(.55,.32,.066),Color("29212a"),PATINA)
 box(tape,Vector3(0,-.162,-.056),Vector3(.46,.036,.18),Color("34303a"),PATINA)
 image(tape,Vector3(0,0,.026),Vector2(.545,.30),VHS,Color("efd4b3"),false)
 # TDK shell photographs, hand-lettered off-air copies nestled into the same actual workbench.
 shelf_tape(Vector3(-2.61,1.433,9.19),2.72,-PI/2.,SIDE_TAPES[2],.54)
 shelf_tape(Vector3(-3.17,1.434,8.545),2.57,-PI/2.,SIDE_TAPES[0],.55)
 shelf_tape(Vector3(-3.98,1.44,8.43),2.60,-PI/2.,SIDE_TAPES[1],.54)

 # The other three off-air copies are kept in a slotted rack below the monitor.
 var rack:=at(Vector3(-3.64,2.214,9.47),PI)
 box(rack,Vector3(0,-.015,0),Vector3(1.46,.047,.29),Color("483a32"),PATINA)
 for i in 3:
  var tex:Texture2D=[
   preload("res://art/projection_labels0857/scary.jpg"),
   preload("res://art/projection_labels0857/final.jpg"),
   preload("res://art/projection_labels0857/docs.jpg"),
  ][i]
  var fold:=Node3D.new()
  rack.add_child(fold)
  fold.position=Vector3((i-1)*.465,.123,-.042)
  fold.rotation.x=-.19+i*.04
  fold.rotation.y=-.09+i*.084
  box(fold,Vector3.ZERO,Vector3(.426,.235,.040),Color("322a2d"),PATINA)
  image(fold,Vector3(0,0,.0206),Vector2(.426,.235),tex,Color("d4b69d"))
 for x in [-.58,.58]:box(rack,Vector3(x,-.103,-.255),Vector3(.053,.151,.56),Color("534238"),PATINA)

func shelf_tape(p:Vector3,yaw:float,tilt:float,tex:Texture2D,width:float) -> void:
 var t:=at(p,yaw)
 t.rotation.x=tilt
 var h:=width*419./760.
 box(t,Vector3(0,0,-.003),Vector3(width,h,.047),Color("30292b"),PATINA)
 image(t,Vector3(0,0,.021),Vector2(width,h),tex,Color("debb9e"))

func at(p:Vector3,yaw:float) -> Node3D:
 var n:=Node3D.new()
 add_child(n)
 n.position=p
 n.rotation.y=yaw
 return n

func box(parent:Node3D,p:Vector3,d:Vector3,c:Color,tex:Texture2D=null) -> MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=d
 return piece(parent,b,p,c,tex,false)

func image(parent:Node3D,p:Vector3,d:Vector2,tex:Texture2D,tint:Color,pixel:=false) -> MeshInstance3D:
 var q:=QuadMesh.new()
 var a:=Vector2(tex.get_size())
 q.size=a*minf(d.x/a.x,d.y/a.y)
 return piece(parent,q,p,tint,tex,pixel)

func piece(parent:Node3D,geom:Mesh,p:Vector3,tint:Color,tex:Texture2D,pixel:bool) -> MeshInstance3D:
 var n:=MeshInstance3D.new()
 n.mesh=geom
 var m:=StandardMaterial3D.new()
 m.albedo_color=tint
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST if pixel else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n
