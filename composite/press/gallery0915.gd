extends Node3D
const SURF=preload("res://art/surface914/surfaces.gd")
const PATH="res://art/gallery0915/"
var things:Array[Node3D]=[]
var homes:Array[Vector3]=[]
var relief:Array[Node3D]=[]

func box(parent:Node3D,p:Vector3,s:Vector3,c:String,tex:String="")->MeshInstance3D:
 var m=MeshInstance3D.new()
 var q=BoxMesh.new()
 q.size=s
 m.mesh=q
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(c)
 mat.roughness=.91
 if tex.is_empty():mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 else:SURF.apply(mat,tex,.9)
 m.material_override=mat
 parent.add_child(m)
 m.position=p
 return m

func attach(p:Vector3,title:String)->Node3D:
 var n=Node3D.new()
 n.name=title
 add_child(n)
 n.position=p
 n.rotation.y=-PI/2
 things.append(n)
 homes.append(p)
 return n

func text(to:Node3D,at:Vector3,value:String,size:float,tint:String):
 var l=Label3D.new()
 l.text=value
 l.font_size=40
 l.pixel_size=size
 l.modulate=Color(tint)
 l.outline_size=0
 to.add_child(l)
 l.position=at

func portrait(n:Node3D,tex:Texture2D,width:float,z:float)->Vector2:
 var s=Sprite3D.new()
 s.texture=tex
 s.pixel_size=width/float(tex.get_width())
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 n.add_child(s)
 s.position.z=z
 return Vector2(width,width*float(tex.get_height())/tex.get_width())

func bracket(p:Node3D,width:float,height:float):
 for y in [-height*.36,height*.36]:
  box(p,Vector3(0,y,-.105),Vector3(width*.48,.055,.25),"82736b","metal")

func border(n:Node3D,w:float,h:float,frame:String,broken:bool=false):
 for side in [-1,1]:
  box(n,Vector3(side*w*.5,0,.03),Vector3(.058,h,.071),frame,"wood")
 box(n,Vector3(0,h*.5,.030),Vector3(w+.056,.058,.071),frame,"wood")
 if broken:
  box(n,Vector3(-w*.26,-h*.5,.029),Vector3(.37*w,.061,.071),frame,"wood")
  var piece=box(n,Vector3(w*.18,-h*.56,.048),Vector3(.42*w,.061,.071),frame,"wood")
  piece.rotation.z=-.13
 else:box(n,Vector3(0,-h*.5,.030),Vector3(w+.056,.058,.071),frame,"wood")

func exhibit(parent:Node3D):
 parent.add_child(self)
 name="Gallery0915"
 var ecce_tex=load(PATH+"ecce.jpg") as Texture2D
 if ecce_tex:
  var n=attach(Vector3(6.53,4.35,.03),"EcceHomoRestoration")
  var dims=portrait(n,ecce_tex,.36,.075)
  border(n,dims.x+.10,dims.y+.10,"876251")
  box(n,Vector3.ZERO,Vector3(dims.x+.072,dims.y+.074,.076),"b59d7d")
  bracket(n,dims.x+.10,dims.y+.10)
  box(n,Vector3(0,-dims.y*.5-.13,.022),Vector3(.44,.087,.033),"b39c82")
  text(n,Vector3(0,-dims.y*.5-.13,.042),"ECCE HOMO",.00118,"3f3038")
 var broken=attach(Vector3(6.54,3.54,.02),"BrokenFrame")
 bracket(broken,.69,.52)
 border(broken,.69,.52,"918275",true)
 box(broken,Vector3.ZERO,Vector3(.64,.47,.031),"b9ab93")
 # A broken thumbnail as physical painted enamel, not the HUD.
 box(broken,Vector3(0,.015,.022),Vector3(.22,.165,.010),"eee3d0")
 box(broken,Vector3(0,.015,.029),Vector3(.182,.126,.008),"827c74")
 var slash=box(broken,Vector3(0,.015,.037),Vector3(.161,.021,.009),"a45749")
 slash.rotation.z=.67
 var removed=attach(Vector3(6.54,1.71,-4.017),"RightsRemoval")
 bracket(removed,.67,.40)
 box(removed,Vector3.ZERO,Vector3(.79,.43,.07),"dcd5c7")
 text(removed,Vector3(0,.069,.04),"ИЗОБРАЖЕНИЕ\nУДАЛЕНО",.0022,"483a42")
 text(removed,Vector3(0,-.106,.040),"по требованию\nправообладателя",.0016,"665866")
 var banana_tex=ResourceLoader.load(PATH+"banana.png") as Texture2D if ResourceLoader.exists(PATH+"banana.png") else null
 if banana_tex:
  var n=attach(Vector3(6.54,3.89,-4.011),"ComedianStudy")
  bracket(n,.62,.49)
  box(n,Vector3.ZERO,Vector3(.62,.54,.037),"d2bb9d","plaster")
  var img=Node3D.new()
  n.add_child(img)
  img.rotation.z=-.31
  portrait(img,banana_tex,.51,.034)
  var tape=box(n,Vector3(.025,.013,.049),Vector3(.46,.13,.024),"777c80","metal")
  tape.rotation.z=.53
  var edge=box(n,Vector3(.023,.016,.063),Vector3(.44,.008,.006),"aaa4a0")
  edge.rotation.z=.53
 var stock_path=PATH+"distracted.jpg"
 if ResourceLoader.exists(stock_path):
  var tex=load(stock_path) as Texture2D
  if tex:
   var n=attach(Vector3(6.54,4.27,.065),"StockPreview")
   var size=portrait(n,tex,.64,.054)
   bracket(n,size.x,size.y)
   border(n,size.x+.075,size.y+.066,"806257")
   box(n,Vector3.ZERO,Vector3(size.x+.054,size.y+.05,.042),"c9b3a5")

func sample(t:float):
 for i in things.size():
  var n:=things[i]
  var f=smoothstep(278.65+i*.17,280.23+i*.19,t)
  n.visible=f<.997
  n.position=homes[i]+Vector3(-.69,.67,-.29)*f
  n.scale=Vector3.ONE*maxf(.001,1.-f*f)
  n.rotation=Vector3(.52*f,-PI/2+.24*f,-.61*f)
