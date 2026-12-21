extends RefCounted
const PHOTO=preload("res://press/paris_more/roof-contact.jpg")
static func setup(room:Node3D)->void:
 # In-world contact print from the actual flight, independent of the historical
 # Neubronner documents and the main archive reader's changes.
 var print:=Node3D.new()
 print.name="ParisTestExposureContact"
 room.add_child(print)
 print.position=Vector3(-3.52,2.36,-.17)
 print.rotation.y=.17
 print.rotation.z=.045
 var backing:MeshInstance3D=room.part(print,Vector3(0,0,-.055),Vector3(1.03,.774,.11),"756348")
 backing.material_override.albedo_texture=preload("res://press/old_wood_floor.png")
 var paper:MeshInstance3D=room.part(print,Vector3(0,0,.008),Vector3(.986,.728,.014),"e4d7b4")
 paper.material_override.roughness=1.
 var p:MeshInstance3D=room.picture(PHOTO,Vector3.ZERO,Vector2(.938,.578))
 p.reparent(print,false)
 p.position=Vector3(0,.061,.018)
 p.material_override.albedo_color=Color("dfd0ac")
 var docket:Label3D=room.text3(Vector3.ZERO,"ПРОБНЫЙ СНИМОК",.00107,"57422d")
 docket.reparent(print,false)
 docket.position=Vector3(0.,-.293,.023)
