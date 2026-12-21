extends RefCounted

const MAN=preload("res://art/gman1414/gman.glb")

static func set_at(parent:Node3D,at:Vector3,yaw:float,scale_:float)->Node3D:
 var observer:Node3D=MAN.instantiate()
 observer.name="GoldSrcObserver"
 parent.add_child(observer)
 observer.position=at
 observer.scale=Vector3.ONE*scale_
 observer.rotation.y=yaw
 for mesh in observer.find_children("*","MeshInstance3D",true,false):
  for i in mesh.mesh.get_surface_count():
   var mat:=mesh.mesh.surface_get_material(i) as StandardMaterial3D
   if mat!=null:mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 return observer
