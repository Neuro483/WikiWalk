extends Node3D
## A found print on the opposite end of the bench from the pigeon.
const PRINT = preload("res://art/slender_2009/original_2009.jpg")

func install(bench:Node3D) -> void:
 bench.add_child(self)
 name="ArchivePhoto2009"
 position=Vector3(.833,1.015,-.335)
 rotation=Vector3(-.175,.025,-.087)
 tile(Vector3(0,0,-.004),Vector3(.495,.344,.008),"827765")
 var photo:=MeshInstance3D.new()
 var pane:=QuadMesh.new()
 var aspect:=float(PRINT.get_width())/PRINT.get_height()
 pane.size=Vector2(.463,.463/aspect)
 photo.mesh=pane
 var material:=StandardMaterial3D.new()
 material.albedo_texture=PRINT
 material.albedo_color=Color("dfd8cc")
 material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 photo.material_override=material
 add_child(photo)
 photo.position.z=.006
 for side in [-1,1]:
  tile(Vector3(side*.161,.158,.016),Vector3(.052,.026,.018),"625046")

func tile(p:Vector3,d:Vector3,color:String) -> void:
 var m:=BoxMesh.new()
 m.size=d
 var n:=MeshInstance3D.new()
 n.mesh=m
 var tint:=StandardMaterial3D.new()
 tint.albedo_color=Color(color)
 tint.roughness=.97
 n.material_override=tint
 add_child(n)
 n.position=p
