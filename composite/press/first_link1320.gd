extends Node
## A rendering camera for the live picture physically on the CRT. The donor
## is the real alley, in the same World3D, not a second fabricated set.
const ALLEY_LAYER := 1 << 18
var view: SubViewport
var shot: Camera3D
var mat: ShaderMaterial
func setup(world:World3D,alley:Node3D,sun:DirectionalLight3D,base_env:Environment):
 view=SubViewport.new()
 view.size=Vector2i(640,360)
 view.world_3d=world
 view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 view.render_target_clear_mode=SubViewport.CLEAR_MODE_ALWAYS
 add_child(view)
 shot=Camera3D.new()
 view.add_child(shot)
 shot.current=true
 shot.cull_mask=ALLEY_LAYER
 for item in alley.find_children("*","VisualInstance3D",true,false):
  if (item is GeometryInstance3D or item is Light3D) and item.layers!=0:item.layers|=ALLEY_LAYER
 sun.layers|=ALLEY_LAYER
 var e:=base_env.duplicate() as Environment
 e.background_color=Color("101c39")
 e.fog_enabled=true
 e.fog_light_color=e.background_color
 e.fog_depth_end=22.
 e.ambient_light_energy=.18
 shot.environment=e
 mat=ShaderMaterial.new()
 mat.shader=preload("res://press/first_link1320.gdshader")
 mat.set_shader_parameter("alley_view",view.get_texture())
func play(t:float,page:Texture2D,from:Vector3,to:Vector3):
 view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 shot.position=from
 shot.look_at(to)
 shot.rotate_object_local(Vector3.BACK,.01536)
 shot.fov=69.
 mat.set_shader_parameter("article",page)
 mat.set_shader_parameter("story",t)
func stop():
 if view and view.render_target_update_mode!=SubViewport.UPDATE_DISABLED:
  view.render_target_update_mode=SubViewport.UPDATE_DISABLED
