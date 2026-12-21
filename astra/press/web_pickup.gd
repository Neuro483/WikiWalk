extends Node3D
const PICKUP=preload("res://press/pickup/Pickup.glb")
const AD=preload("res://press/pickup/retroweb-ad.png")

func setup()->void:
 name="WarzonePickup1999"
 var car:Node3D=PICKUP.instantiate()
 add_child(car)
 for m in car.find_children("*","MeshInstance3D",true,false):
  for i in m.mesh.get_surface_count():
   var original:=m.mesh.surface_get_material(i) as StandardMaterial3D
   if original:
    var mat:=original.duplicate() as StandardMaterial3D
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    m.set_surface_override_material(i,mat)
 var sign:=Sprite3D.new()
 sign.name="ClassifiedOnKerbSide"
 sign.texture=AD
 sign.pixel_size=1.63/252.
 sign.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 sign.shaded=false
 sign.double_sided=false
 sign.modulate=Color(.87,.86,.80)
 sign.position=Vector3(.795,.915,.44)
 sign.rotation.y=PI*.5
 add_child(sign)
 scale=Vector3.ONE*1.22
 hide()

func sample(t:float)->void:
 visible=t>=19.8 and t<26.6
 if not visible:return
 var u:=clampf((t-20.)/6.6,0.,1.)
 position=Vector3(-3.31+.46*u,.018,-12.3-3.85*u)
 rotation.y=-.23+.055*sin(u*PI)
