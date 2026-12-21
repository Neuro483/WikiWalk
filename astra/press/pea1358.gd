extends Node3D
var plant:Sprite3D
var zombie:Sprite3D
var pea:Sprite3D
var hit:Sprite3D

func sprite(tex:Texture2D, units:float, flip:=false, cells:=1, rows:=1)->Sprite3D:
 var s:=Sprite3D.new()
 s.texture=tex
 s.hframes=cells
 s.vframes=rows
 s.flip_h=flip
 s.pixel_size=units*cells/float(tex.get_width())
 s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 add_child(s)
 return s

func setup():
 position=Vector3(2.85,0.,-18.40)
 plant=sprite(preload("res://press/pvz/plant.png"),1.03,true,8,4)
 zombie=sprite(preload("res://press/pvz/zombie.png"),1.02,true,8,6)
 pea=sprite(preload("res://press/pvz/pea.png"),.21)
 hit=sprite(preload("res://press/pvz/hit.png"),.36,true)
 plant.position=Vector3(0.,plant.pixel_size*float(plant.texture.get_height())/8.,0.)
 zombie.position.y=zombie.pixel_size*float(zombie.texture.get_height())/12.

func sample(t:float):
 visible=t>=24.35 and t<27.65
 if not visible:return
 var progress=clampf((t-24.35)/2.95,0.,1.)
 var kick=smoothstep(25.08,25.19,t)*(1.-smoothstep(25.20,25.52,t))
 plant.frame=posmod(int((t-24.35)*25.),25)
 plant.position.x=.11*kick
 var impact=smoothstep(25.57,25.69,t)*(1.-smoothstep(25.78,26.35,t))
 zombie.frame=posmod(int((t-24.35)*25.-impact*4.),47)
 zombie.position.x=-2.31+.98*progress-.26*impact
 zombie.rotation.z=.24*impact
 var fly=inverse_lerp(25.18,25.57,t)
 pea.visible=fly>=0. and fly<1.
 pea.position=Vector3(lerpf(-.47,-1.77,clampf(fly,0.,1.)),.72+.12*sin(PI*clampf(fly,0.,1.)),.03)
 hit.visible=t>=25.57 and t<25.72
 hit.position=Vector3(-1.75,.79,.05)
