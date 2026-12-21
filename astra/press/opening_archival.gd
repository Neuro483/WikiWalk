extends Node3D
## Set dressing for the authored opening shot, not layer/screen overlays.
const BLISS = preload("res://art/retro_opening/bliss_xp.jpg")
const ITPEDIA_COVER = preload("res://art/retro_opening/itpedia_ps4.jpg")

func install(crt: Node3D) -> void:
 crt.get_parent().add_child(self)
 name="OpeningArchives"
 var base:Vector3=crt.position
 var wallpaper:=_mount(base+Vector3(-1.105,-.095,-.123),.16)
 _box(wallpaper,Vector3(0,0,-.116),Vector3(.58,.467,.207),"343845")
 _box(wallpaper,Vector3(0,0,-.014),Vector3(.54,.426,.037),"56545c")
 _box(wallpaper,Vector3(0,0,.005),Vector3(.486,.367,.008),"22232b")
 _box(wallpaper,Vector3(0,-.302,-.081),Vector3(.338,.042,.237),"393a46")
 _box(wallpaper,Vector3(0,-.26,-.082),Vector3(.129,.101,.121),"3b3e4a")
 _box(wallpaper,Vector3(.217,-.196,.006),Vector3(.022,.016,.009),"87a470")
 _image(wallpaper,Vector3(0,0,.012),Vector2(.463,.347),BLISS,Color("d4c8dd"))
 var sleeve:=_mount(base+Vector3(1.075,-.141,-.075),-.14)
 sleeve.rotation.z=-.064
 _box(sleeve,Vector3(0,.01,-.007),Vector3(.558,.35,.045),"2c2630")
 _box(sleeve,Vector3(-.263,.01,.018),Vector3(.026,.346,.012),"575164")
 _box(sleeve,Vector3(.013,.161,.018),Vector3(.516,.023,.012),"4c4751")
 _image(sleeve,Vector3(.014,.014,.025),Vector2(.510,.287),ITPEDIA_COVER,Color("ae9fad"))

func _mount(p: Vector3,yaw:float) -> Node3D:
 var n:=Node3D.new()
 add_child(n)
 n.position=p
 n.rotation.y=yaw
 return n

func _box(parent:Node3D,p:Vector3,d:Vector3,c:String) -> void:
 var m:=BoxMesh.new()
 m.size=d
 var n:=MeshInstance3D.new()
 n.mesh=m
 var tint:=StandardMaterial3D.new()
 tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 tint.albedo_color=Color(c)
 n.material_override=tint
 parent.add_child(n)
 n.position=p

func _image(parent:Node3D,p:Vector3,d:Vector2,tex:Texture2D,tint:Color) -> void:
 var m:=QuadMesh.new()
 m.size=d
 var n:=MeshInstance3D.new()
 n.mesh=m
 var glass:=StandardMaterial3D.new()
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glass.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 glass.albedo_texture=tex
 glass.albedo_color=tint
 n.material_override=glass
 parent.add_child(n)
 n.position=p
