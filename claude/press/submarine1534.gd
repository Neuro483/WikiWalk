extends Sprite3D

func install(sea:Node3D) -> void:
 sea.add_child(self)
 name="YellowSubmarineProductionCel"
 texture=preload("res://art/sea1534/yellow-submarine.png")
 texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 billboard=BaseMaterial3D.BILLBOARD_ENABLED
 pixel_size=.0041
 hide()

func sample(t:float) -> void:
 var present:=smoothstep(16.48,16.64,t)*(1.-smoothstep(16.91,17.19,t))
 visible=present>.006
 if not visible:return
 var pass_by:=clampf((t-16.48)/.71,0.,1.)
 position=Vector3(lerpf(-2.00,-5.50,pass_by),lerpf(-9.45,-11.93,pass_by),lerpf(-6.48,-6.76,pass_by))
 rotation.z=-.143+.042*sin(pass_by*PI)
 modulate=Color(.79,.87,.96,.93*present)
