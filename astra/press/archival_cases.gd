extends Node3D
## Physical case records and documentary facsimiles. Do not parent anything
## to Mountweazel's portrait: that primary print retains its independent cue.
const STRAND=preload("res://art/archival_cases/strand_1920.jpg")
const COTTINGLEY=preload("res://art/archival_cases/cottingley_1917.jpg")
const LOCH=preload("res://art/archival_cases/loch_1934.jpg")
const MOON=preload("res://art/archival_cases/moon_1835.jpg")
const ZOO=preload("res://art/archival_cases/zoo_2005.jpg")
const LUNCH1506=preload("res://art/archival_cases/1506/lunch_1932.jpg")
const PATTERSON1506=preload("res://art/archival_cases/1506/patterson_352.png")
const RIVERSIDE1514=preload("res://art/archival_cases/1514/riverside_1951.jpg")
const PATINA=preload("res://press/patina.png")
const WOOD=preload("res://press/plank_flooring_04.png")

func install(room:Node3D,records:Node3D) -> void:
 room.add_child(self)
 name="ArchiveCaseObjects"
 var left:=mount(records,Vector3(-2.39,1.10,.150),.0)
 var right:=mount(records,Vector3(2.39,1.05,.150),.0)
 paper(left,Vector3(-.052,.085,.023),Vector2(.58,.68),STRAND,-.098,Color("d8cbb5"))
 paper(left,Vector3(.034,-.24,.050),Vector2(.76,.54),COTTINGLEY,.077,Color("e7d8c2"))
 paper(right,Vector3(.0,-.015,.026),Vector2(.743,.62),LOCH,-.035,Color("c5c6cf"))
 # A staged press photograph and a disputed image are treated as documents,
 # not as evidence about Lillian or a creature.
 paper(left,Vector3(-.052,.68,.035),Vector2(1.02,.405),LUNCH1506,-.031,Color("d9c9b9"))
 paper(right,Vector3(.095,-.56,.045),Vector2(.47,.47),PATTERSON1506,.041,Color("d5c7bf"))
 paper(right,Vector3(.005,.573,.038),Vector2(.89,.43),RIVERSIDE1514,.023,Color("cbc2b1"))
 var archive_tag:=Label3D.new()
 archive_tag.text="BLUE BOOK • 1951"
 archive_tag.font_size=40
 archive_tag.pixel_size=.00094
 archive_tag.modulate=Color("dfd0b1")
 archive_tag.outline_size=0
 right.add_child(archive_tag)
 archive_tag.position=Vector3(0,.354,.059)
 foot_mount(Vector3(3.43,1.95,.94),-.79,MOON,Vector2(1.09,.872),Color("d4c6a9"),"1835  /  THE GREAT MOON HOAX")
 foot_mount(Vector3(2.76,1.17,2.38),-.79,ZOO,Vector2(.83,.62),Color("d5d4cb"),"2005  /  ME AT THE ZOO")

func foot_mount(at:Vector3,yaw:float,photo:Texture2D,d:Vector2,tint:Color,caption:String) -> void:
 var stand:=mount(self,at,yaw)
 stand.name="FacsimileDisplay"
 var bottom:float=at.y-d.y*.52
 box(stand,Vector3(0,-at.y+.039,-.085),Vector3(d.x*.72,.078,.35),"484050",PATINA)
 box(stand,Vector3(0,-at.y+bottom*.54,-.093),Vector3(.105,bottom*1.08,.133),"5d4947",WOOD)
 box(stand,Vector3(0,-.008,-.020),Vector3(d.x+.156,d.y+.17,.085),"534342",WOOD)
 paper(stand,Vector3(0,0,.033),d,photo,-.016,tint)
 var note:=Label3D.new()
 note.text=caption
 note.font_size=32
 note.pixel_size=.00084
 note.modulate=Color("dfd0b1")
 note.outline_size=0
 note.no_depth_test=false
 stand.add_child(note)
 note.position=Vector3(0,-d.y*.5-.035,.039)

func mount(parent:Node3D,at:Vector3,yaw:float) -> Node3D:
 var face:=Node3D.new()
 parent.add_child(face)
 face.position=at
 face.rotation.y=yaw
 return face

func paper(parent:Node3D,at:Vector3,d:Vector2,photo:Texture2D,roll:float,tint:Color) -> void:
 var n:=mount(parent,at,0.)
 n.rotation.z=roll
 var q:=QuadMesh.new()
 var a:=Vector2(photo.get_size())
 q.size=a*minf(d.x/a.x,d.y/a.y)
 box(n,Vector3(0,0,-.006),Vector3(q.size.x+.033,q.size.y+.031,.009),"afa18e",null)
 mesh(n,q,Vector3.ZERO,tint,photo)
 box(n,Vector3(.0,q.size.y*.492,.009),Vector3(q.size.x*.25,.036,.012),"867057",PATINA)

func box(parent:Node3D,p:Vector3,d:Vector3,c:String,tex:Texture2D) -> void:
 var b:=BoxMesh.new()
 b.size=d
 mesh(parent,b,p,Color(c),tex)

func mesh(parent:Node3D,geom:Mesh,p:Vector3,tint:Color,tex:Texture2D) -> void:
 var n:=MeshInstance3D.new()
 n.mesh=geom
 var m:=StandardMaterial3D.new()
 m.albedo_color=tint
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override=m
 parent.add_child(n)
 n.position=p
