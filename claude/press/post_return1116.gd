extends Node3D
## Physical back of the last postal exhibit. Only the falling gallery uses it.
const COBBLE=preload("res://press/plank_flooring_04.png")
var w:Node3D
func mount(stage:Node3D)->void:
 w=stage
 var surface:=StandardMaterial3D.new()
 surface.albedo_texture=COBBLE
 surface.albedo_color=Color("514b4c")
 surface.uv1_scale=Vector3(1.7,4.2,1.0)
 surface.roughness=1.
 surface.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 var paving:=w.part(self,Vector3(4.,-.19,2.77),Vector3(4.02,.16,5.59),"675950") as MeshInstance3D
 paving.material_override=surface
 var stone:=surface.duplicate() as StandardMaterial3D
 stone.albedo_texture=preload("res://press/stone_floor.png")
 stone.albedo_color=Color("716067")
 stone.uv1_scale=Vector3(1.7,1.3,1.0)
 var landing:=w.part(self,Vector3(4.,-.27,-.63),Vector3(4.02,.18,2.1),"65535a") as MeshInstance3D
 landing.material_override=stone
 for s in [-1,1]:
  var x:=4.+1.68*float(s)
  w.part(self,Vector3(x,.23,2.97),Vector3(.34,.62,5.48),"65535a")
  w.part(self,Vector3(x,.64,2.97),Vector3(.46,.13,5.55),"967f71")
  for i in 4:
   w.part(self,Vector3(x,.6,1.04+1.23*i),Vector3(.48,1.36,.41),"786164")
   w.part(self,Vector3(x,1.34,1.04+1.23*i),Vector3(.58,.14,.53),"a08172")
  w.part(self,Vector3(x,1.81,5.84),Vector3(.69,3.8,.78),"725763")
  w.part(self,Vector3(x,3.67,5.84),Vector3(.94,.21,1.02),"a48273")
 w.part(self,Vector3(4.,4.,5.84),Vector3(4.16,.52,.62),"745c61")
 w.part(self,Vector3(4.,4.29,5.84),Vector3(4.30,.11,.73),"a48273")
 var portal:=w.part(self,Vector3(4.,1.83,6.17),Vector3(3.38,3.55,.18),"413044") as MeshInstance3D
 var weather:=surface.duplicate() as StandardMaterial3D
 weather.albedo_color=Color("332532")
 weather.uv1_scale=Vector3(1.4,1.25,1.0)
 portal.material_override=weather
 for x in [3.95,4.05]:
  w.part(self,Vector3(x,1.76,6.06),Vector3(.04,3.4,.08),"685451")
 var warm:=OmniLight3D.new()
 warm.light_color=Color("fec280")
 warm.light_energy=1.55
 warm.omni_range=6.9
 add_child(warm)
 warm.position=Vector3(4.,2.74,2.51)
 hide()

func sample(t:float)->void:
 visible=t>=292.25 and t<296.94
