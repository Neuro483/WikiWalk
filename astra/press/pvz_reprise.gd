extends Node3D
const PLANT=preload("res://press/pvz/plant.png")
const ZOMBIE=preload("res://press/pvz/zombie.png")
var passer:Sprite3D
var reader:Sprite3D
var pot:Sprite3D

func sprite(tex:Texture2D, width:float, rows:int)->Sprite3D:
 var s:=Sprite3D.new()
 s.texture=tex
 s.hframes=8
 s.vframes=rows
 s.pixel_size=width*8./float(tex.get_width())
 s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 s.shaded=false
 add_child(s)
 return s

func setup()->void:
 name="PvZReprise"
 passer=sprite(ZOMBIE,.59,6)
 passer.modulate=Color(.73,.79,.78)
 reader=sprite(ZOMBIE,.58,6)
 reader.modulate=Color(.69,.66,.72)
 pot=sprite(PLANT,.48,4)
 pot.modulate=Color(.68,.68,.59)
 pot.flip_h=true
 hide()

func sample(t:float)->void:
 var geo:=t>=141.86 and t<144.20
 var archive:=t>=935.35 and t<941.25
 visible=geo or archive
 if not visible:return
 passer.visible=geo
 reader.visible=archive
 pot.visible=archive
 if geo:
  var gait:=smoothstep(141.86,144.12,t)
  passer.position=Vector3(lerpf(-1.07,-2.79,gait),.761,-10.54)
  passer.frame=int((t-141.86)*25.)%47
 if archive:
  var drift:=smoothstep(938.46,940.24,t)
  reader.position=Vector3(lerpf(3.08,4.27,drift),.56,-2.08)
  pot.position=Vector3(3.74,.34,-2.31)
  reader.flip_h=true
  reader.frame=posmod(int((t-938.46)*25.),47) if drift>0. and drift<1. else 2
  pot.frame=int((t-935.35)*25.)%25
