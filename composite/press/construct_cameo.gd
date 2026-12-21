extends Sprite3D

func setup()->void:
 name="GeoCitiesUnderConstruction"
 texture=preload("res://press/construct/under_construction.png")
 texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 vframes=2
 shaded=false
 pixel_size=.0105
 position=Vector3(-2.72,3.54,-35.92)
 rotation.y=.27
 hide()

func sample(t:float)->void:
 visible=t>=29.86 and t<32.77
 if visible:
  frame=int((t-29.86)/.20)%2
  modulate=Color(.91,.83,.57,smoothstep(29.86,30.09,t)*(1.-smoothstep(32.45,32.77,t)))
