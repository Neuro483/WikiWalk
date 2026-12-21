extends Sprite3D

func setup()->void:
 name="NyanCat2011"
 texture=preload("res://press/nyan/original.png")
 texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 hframes=4
 vframes=3
 shaded=false
 modulate=Color(.84,.80,.91)
 pixel_size=.0065
 position=Vector3(-5.45,4.79,-13.80)
 rotation.y=1.30
 hide()

func sample(t:float)->void:
 visible=t>=18.40 and t<24.07
 if visible:frame=int((t-18.40)/.07)%12
