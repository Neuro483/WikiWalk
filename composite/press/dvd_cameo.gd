extends Sprite3D

func setup()->void:
 name="DVDVideoCorner"
 texture=preload("res://press/dvd/dvd_video.png")
 texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 pixel_size=2.16/float(texture.get_width())
 shaded=false
 transparent=true
 rotation.y=-1.24
 hide()

func sample(t:float)->void:
 visible=t>=26.88 and t<30.48
 if not visible:return
 # The mark travels along the facade and both screen edges are met once, at 28.77.
 var travel:=absf(t-28.77)
 position=Vector3(5.43,4.78-.88*travel,-30.85+1.85*travel)
 var alpha:=smoothstep(26.88,27.23,t)*(1.-smoothstep(30.06,30.48,t))
 modulate=Color(.44,.86,.92,.82*alpha) if t<28.77 else Color(1.,.51,.74,.87*alpha)
