extends Node3D
var sprites:Array[Sprite3D]=[]
var on_ground:bool
var cells1444:Array[Sprite3D]=[]
var worm1444:Sprite3D

func add_actor(tex:Texture2D, frames:int, width:float, warmth:Color)->void:
 var s:=Sprite3D.new()
 s.texture=tex
 s.hframes=frames
 s.pixel_size=width*frames/tex.get_width()
 s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.modulate=warmth
 add_child(s)
 sprites.append(s)

func setup(ground:bool):
 on_ground=ground
 if ground:
  add_actor(preload("res://press/vein_assets/wave.png"),16,1.08,Color("d9aab7"))
 else:
  add_actor(preload("res://press/vein_assets/fever.png"),4,.58,Color("e17c8c"))
  add_actor(preload("res://press/vein_assets/weird.png"),4,.62,Color("d89963"))
  add_actor(preload("res://press/vein_assets/chill.png"),4,.59,Color("9386cc"))

  worm1444=Sprite3D.new()
  worm1444.texture=preload("res://press/vein_assets/worms1444/wwalk.png")
  worm1444.hframes=5
  worm1444.vframes=3
  worm1444.pixel_size=.037
  worm1444.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
  worm1444.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  worm1444.modulate=Color("df98a4")
  add_child(worm1444)
  worm1444.hide()
  for spec in [
   [preload("res://press/vein_assets/spore1444/puffish.png"),1.04,Color("a882b2")],
   [preload("res://press/vein_assets/spore1444/jawhead.png"),1.10,Color("c99470")]
  ]:
   var cell:=Sprite3D.new()
   cell.texture=spec[0]
   cell.pixel_size=spec[1]/float(cell.texture.get_width())
   cell.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
   cell.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
   cell.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
   cell.modulate=spec[2]
   add_child(cell)
   cells1444.append(cell)
   cell.hide()

func sample(t:float):
 if on_ground:
  var s=sprites[0]
  visible=t>=79.65 and t<83.9
  if not visible:return
  var retreat=smoothstep(82.65,83.8,t)
  s.position=Vector3(2.48+.85*retreat,.44,-3.14-.75*retreat)
  s.flip_h=t<82.93
  s.frame=posmod(int((t-79.65)*10.),16)
  return
 worm1444.visible=t>=63.15 and t<65.4
 if worm1444.visible:
  var stride:=smoothstep(63.15,65.4,t)
  # A small outward bias and bank keep the character by the seam, not inside it.
  worm1444.position=Vector3(-2.87-.42*stride,-1.74+.17*sin(stride*PI),-12.70-2.95*stride)
  worm1444.rotation.z=-.41+.34*stride
  worm1444.modulate.a=smoothstep(63.15,63.37,t)*(1.-smoothstep(65.10,65.40,t))
  worm1444.frame=mini(14,floori(stride*15.))
 # After the Dr. Mario beat, two original Maxis cells briefly drift past the far seam.
 for k in cells1444.size():
  var cell:=cells1444[k]
  var begin:=70.91+float(k)*.47
  var end:=73.83+float(k)*.33
  var u:=smoothstep(begin,end,t)
  cell.visible=t>=begin and t<end
  if cell.visible:
   # Distinct tracks retain the pair without merging their silhouettes.
   var bank:=float(k)
   cell.position=Vector3(1.48+.92*u-.39*bank,.75+.27*sin(u*PI)+.85*bank,-40.35-3.54*u-1.12*bank)
   cell.rotation.z=.18*sin(u*PI*1.5+bank*.61)
   cell.scale=Vector3.ONE*lerpf(1.,.75,smoothstep(.72,1.,u))
   cell.modulate.a=smoothstep(begin,begin+.18,t)*(1.-smoothstep(end-.29,end,t))
 for j in sprites.size():
  var s=sprites[j]
  var p=t-65.82-2.36*j
  s.visible=p>=-.35 and p<1.7
  if not s.visible:continue
  # Advected down the vessel; always out to one side and gone well before the aperture.
  s.position=Vector3((-1. if j%2==0 else 1.)*(1.65+.24*sin(p*1.6)),.48+.20*sin(j*1.9+p*2.7),-16.7-j*7.7-p*1.05)
  s.frame=posmod(int(p*5.)+j,4)
  s.rotation_degrees.z=7.*sin(p*3.+j)
