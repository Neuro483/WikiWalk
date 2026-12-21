extends Node3D
const SURF=preload("res://art/surface914/surfaces.gd")
static func slab(to:Node3D,p:Vector3,s:Vector3,tint:String,tex:String="")->MeshInstance3D:
 var n=MeshInstance3D.new()
 var q=BoxMesh.new()
 q.size=s
 n.mesh=q
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.roughness=.92
 if not tex.is_empty():SURF.apply(m,tex,.92)
 else:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override=m
 to.add_child(n)
 n.position=p
 return n
static func print_line(to:Node3D,p:Vector3,text:String,px:float,tint:String):
 var l=Label3D.new()
 l.text=text
 l.pixel_size=px
 l.font_size=38
 l.outline_size=0
 l.modulate=Color(tint)
 to.add_child(l)
 l.position=p
static func cemetery(to:Node3D):
 var values=[
  [-.41,.34,"FLASH PLAYER","1996–2020"],
  [-.175,.26,"INTERNET\nEXPLORER","1995–2022"],
  [.34,.27,"ICQ","1996–2024"],
  [.58,.31,"WINDOWS XP","2001–2014"]
 ]
 for j in values.size():
  var entry:Array=values[j]
  var grave=Node3D.new()
  to.add_child(grave)
  grave.position=Vector3(float(entry[0]),.62, -.016+(j%2)*.028)
  grave.rotation.y=[-.16,.015,-.09,.12][j]
  var h:float=entry[1]
  slab(grave,Vector3(0,.026,.004),Vector3(.228,.07,.111),"665e64","stone")
  slab(grave,Vector3(0,h*.5,.0),Vector3(.195,h,.075),"938a80","stone")
  slab(grave,Vector3(0,h*.53,.040),Vector3(.172,h*.56,.009),"afa49b")
  print_line(grave,Vector3(0,h*.64,.049),entry[2],.00063,"443a3a")
  print_line(grave,Vector3(0,h*.40,.049),entry[3],.00050,"443a3a")
static func mailbox(to:Node3D)->Node3D:
 var rack=Node3D.new()
 to.add_child(rack)
 rack.position=Vector3(.71,-.06,.186)
 slab(rack,Vector3(0,-.139,-.04),Vector3(.61,.107,.136),"6e4940","wood")
 slab(rack,Vector3(0,-.079,-.04),Vector3(.57,.031,.13),"947263","wood")
 for j in 6:
  var leaf=slab(rack,Vector3(.015*cos(j*2.7),-.06+.022*j,-.047+.012*j),Vector3(.39,.115,.008),["dbb692","e6d2a9","d5c6a9"][j%3])
  leaf.rotation.z=.12*sin(j*2.6)
 for i in 2:
  var env=Node3D.new()
  rack.add_child(env)
  env.position=Vector3(-.03+.035*i,-.023+.102*i,.048+.012*i)
  env.rotation.z=.09*(-1+i*2)
  slab(env,Vector3.ZERO,Vector3(.383,.145,.012),"e6d2ad")
  slab(env,Vector3(.126,.038,.009),Vector3(.039,.032,.006),"a16755")
  print_line(env,Vector3(-.016,.005,.010),"Тима" if not i else "noreply@wikipedia.org",.00103 if not i else .00071,"684955")
  if i:
   print_line(env,Vector3(-.016,-.036,.010),"СПАМ  •  17 копий",.00064,"947168")
 return rack

static func picture(to:Node3D,node_name:String,p:Vector3,width:float,path:String,angle:float,tint:String)->Node3D:
 var n=Node3D.new()
 n.name=node_name
 to.add_child(n)
 n.position=p
 n.rotation.z=angle
 if not ResourceLoader.exists(path):
  n.hide()
  return n
 var tex=load(path) as Texture2D
 var height=width*float(tex.get_height())/tex.get_width()
 slab(n,Vector3.ZERO,Vector3(width+.052,height+.066,.024),tint)
 slab(n,Vector3(0,height*.5+.02,.011),Vector3(.11,.032,.024),"786454")
 var s=Sprite3D.new()
 s.texture=tex
 s.pixel_size=width/tex.get_width()
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 n.add_child(s)
 s.position.z=.016
 return n
