extends Node3D
const BLIMP=preload("res://press/paris_more/blimp.glb")
var hull:Node3D
var cloth:Node3D

func setup(room:Node3D)->void:
 name="WinRARParcelBlimp"
 room.add_child(self)
 hull=BLIMP.instantiate()
 add_child(hull)
 hull.scale=Vector3.ONE*.475
 hull.rotation.y=-PI*.51
 cloth=Node3D.new()
 add_child(cloth)
 cloth.position=Vector3(-.84,-1.46,1.05)
 var fabric:MeshInstance3D=room.part(cloth,Vector3.ZERO,Vector3(4.0,1.12,.045),"d4b68a")
 var mat:StandardMaterial3D=fabric.material_override
 mat.emission_enabled=true
 mat.emission=Color("94724d")
 mat.emission_energy_multiplier=.85
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color("dfbd8e")
 for x in [-1.56,1.56]:
  var cord:MeshInstance3D=room.part(cloth,Vector3(x,.695,-.04),Vector3(.026,.45,.026),"69564d")
  cord.rotation.z=signf(x)*.09
 for pair in [[Vector3(0,.16,.031),"WinRAR",.0123],[Vector3(0,-.279,.031),"40 DAYS",.0059]]:
  var title:Label3D=room.text3(Vector3.ZERO,pair[1],pair[2],"412a28")
  title.reparent(cloth,false)
  title.position=pair[0]
  title.font_size=58
  title.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 # The airship is a resident prop until the whole city is left.

func sample(t:float)->void:
 # The initial silhouette clears the roofs on the left as we rise. Keep
 # the established middle crossing, and do not stop the flight at 543.20.
 var u:=smoothstep(530.36,542.98,t)
 var launch:=1.-smoothstep(530.36,534.15,t)
 var clear:=smoothstep(542.18,550.22,t)
 position=Vector3(lerpf(-28.,5.25,u),lerpf(12.8,19.1,u)+.18*sin(t*1.72),lerpf(-22.,-41.,u))
 position+=Vector3(-19.,-8.8,-11.)*launch
 position+=Vector3(53.,-16.6,-77.)*clear
 rotation.z=.026*sin(t*1.33)
 rotation.y=.11*sin(t*.71)
 cloth.rotation.z=.068*sin(t*4.4)+.034*sin(t*2.7)
 cloth.rotation.x=.12*sin(t*3.1)
