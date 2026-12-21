extends Node3D
const SCREEN_FRAMES=preload("res://press/paris_more/roof-monitor.jpg")
var monitor:ShaderMaterial
var table_light:OmniLight3D
var actor:Node3D

func setup(room:Node3D)->void:
 name="ParisPlaybackWindow"
 room.add_child(self)
 position=Vector3(2.62,.018,-8.13)
 rotation.y=-.34
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.cast("Cabinet",Vector3(0,0,-.17),.79,0.)
 var desktop:Node3D=kit.cast("Desktop",Vector3(0,.80,-.17),.77,0.)
 var white:Node3D=desktop.find_child("screentext",true,false)
 if white:white.hide()
 var monitor_mesh:MeshInstance3D=desktop.find_child("monitorAxistilt",true,false)
 monitor=ShaderMaterial.new()
 monitor.shader=preload("res://press/paris_more/window_screen.gdshader")
 monitor.set_shader_parameter("shots",SCREEN_FRAMES)
 monitor_mesh.set_surface_override_material(1,monitor)
 actor=kit.cast("Characters_Matt",Vector3(-.74,0,.24),1.69,2.38,"Idle")
 # A defensible sill and dark jambs read as a roof attendant's aperture,
 # not another floating picture. The screen remains behind the aperture.
 var frame_color="69585c"
 for x in [-.94,.97]:
  var cheek:MeshInstance3D=room.part(self,Vector3(x,.97,-.03),Vector3(.09,1.96,.14),frame_color)
  cheek.material_override.albedo_texture=preload("res://press/old_wood_floor.png")
 for y in [.11,1.96]:
  var sill:MeshInstance3D=room.part(self,Vector3(.014,y,-.031),Vector3(1.98,.085,.18),frame_color)
  sill.material_override.albedo_texture=preload("res://press/old_wood_floor.png")
 table_light=room.light(position+Vector3(-.19,1.24,.24),"799dcb",0.,1.61)

func sample(t:float)->void:
 var lit:=smoothstep(542.90,543.72,t)*(1.-smoothstep(547.34,548.11,t))
 monitor.set_shader_parameter("ink",lit)
 monitor.set_shader_parameter("frame_i",float(clampi(floori((t-543.48)*1.21),0,3)))
 table_light.light_energy=.34*lit
 actor.rotation.y=2.38+.10*sin(t*2.7)*lit
