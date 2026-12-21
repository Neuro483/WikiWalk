extends Node3D
## Two small diegetic traces of the same original game character.
const ASSET="res://art/lex1435/monika.png"

static func label(to:Node3D,at:Vector3,s:String,px:float,tint:String)->Label3D:
 var l=Label3D.new()
 l.text=s
 l.font_size=38
 l.pixel_size=px
 l.outline_size=0
 l.modulate=Color(tint)
 to.add_child(l)
 l.position=at
 return l

static func piece(to:Node3D,at:Vector3,size:Vector3,tint:String)->MeshInstance3D:
 var n=MeshInstance3D.new()
 var q=BoxMesh.new()
 q.size=size
 n.mesh=q
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override=m
 to.add_child(n)
 n.position=at
 return n

static func archive_card(to:Node3D)->Node3D:
 var tex=load(ASSET) as Texture2D
 if not tex:return Node3D.new()
 var card=Node3D.new()
 to.add_child(card)
 card.position=Vector3(-1.65,1.58,-3.294)
 card.rotation.z=-.048
 piece(card,Vector3.ZERO,Vector3(.58,.78,.024),"bdab9b")
 piece(card,Vector3(0,.089,.014),Vector3(.49,.53,.008),"52424f")
 piece(card,Vector3(0,.388,.004),Vector3(.13,.05,.058),"86786e")
 var inset=Sprite3D.new()
 var crop=AtlasTexture.new()
 crop.atlas=tex
 crop.region=Rect2(0,0,tex.get_width()*.77,tex.get_height()*.61)
 inset.texture=crop
 inset.pixel_size=.49/crop.region.size.x
 inset.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 card.add_child(inset)
 inset.position=Vector3(-.007,.085,.025)
 label(card,Vector3(0,-.268,.021),"Моника",.0022,"3b2739")
 return card

static func authors(to:Node3D)->Node3D:
 var desk=Node3D.new()
 to.add_child(desk)
 desk.position=Vector3(-2.46,.985,.255)
 desk.scale=Vector3.ONE*.85
 desk.rotation.z=.012
 # A short clamp bridges the bottom lip of the archive reader to this tag.
 piece(desk,Vector3(-.36,.165,-.294),Vector3(.048,.038,.61),"805f53")
 piece(desk,Vector3(.36,.165,-.294),Vector3(.048,.038,.61),"805f53")
 piece(desk,Vector3.ZERO,Vector3(.87,.435,.009),"ddd4b7")
 piece(desk,Vector3(0,.134,.008),Vector3(.80,.095,.006),"5c5260")
 label(desk,Vector3(0,.134,.014),"Авторы сеанса",.00173,"fff3cc")
 label(desk,Vector3(0,.025,.014),"Сеанс 21",.00180,"413841")
 label(desk,Vector3(0,-.098,.014),"Monika",.00251,"60484d")
 return desk
