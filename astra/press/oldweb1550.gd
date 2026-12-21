extends Node3D
## Physical backstreet artifacts; no UI overdraw or changes to shot clocks.
const PLANK = preload("res://press/plank_flooring_04.png")
const POSTER = preload("res://press/day.jpg")
var strips:Array[MeshInstance3D]
var rollers:Array[Label3D]
var skin:= {}

func _mat(c:String, texture:Texture2D=null, light:bool=false)->StandardMaterial3D:
 var k:=c+str(texture)+str(light)
 if not skin.has(k):
  var m:=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.91
  m.albedo_texture=texture
  if light:
   m.emission_enabled=true
   m.emission=Color(c)
   m.emission_energy_multiplier=.23
  skin[k]=m
 return skin[k]

func box(p:Node3D, at:Vector3, d:Vector3, c:String, tex:Texture2D=null, lit:bool=false)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var q:=BoxMesh.new()
 q.size=d
 n.mesh=q
 n.material_override=_mat(c,tex,lit)
 p.add_child(n)
 n.position=at
 return n

func text_at(p:Node3D, at:Vector3, s:String, px:float, c:String)->Label3D:
 var n:=Label3D.new()
 n.text=s
 n.font_size=42
 n.outline_size=0
 n.pixel_size=px
 n.modulate=Color(c)
 n.shaded=false
 n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 p.add_child(n)
 n.position=at
 return n

func board(at:Vector3, yaw:float=0.)->Node3D:
 var h:=Node3D.new()
 add_child(h)
 h.position=at
 h.rotation.y=yaw
 return h

func post(h:Node3D, height:float)->void:
 box(h,Vector3(0.,-.5*height,-.065),Vector3(.080,height,.080),"493647",PLANK)
 box(h,Vector3(0.,.04-height,-.065),Vector3(.31,.09,.26),"4e495b",PLANK)

func missing(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3.ZERO,Vector3(1.13,.77,.13),"5a485e",PLANK)
 box(h,Vector3(0,0,.076),Vector3(1.06,.70,.025),"d7c8b3",null,true)
 box(h,Vector3(-.386,.174,.095),Vector3(.162,.16,.012),"f9ecd4",null,true)
 for r in [-.79,.79]:
  var line:=box(h,Vector3(-.386,.174,.103),Vector3(.113,.023,.013),"c33d52",null,true)
  line.rotation.z=r
 text_at(h,Vector3(.04,.16,.099),"Уличная карта",.0028,"3a3042")
 text_at(h,Vector3(.00,-.125,.099),"Картинка не найдена",.0021,"54405b")

func advert(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 h.name="TheMtanhStreetBillboard"
 var w:=2.04
 var ht:=w*.5
 # Printed sign inserted into a fixed wooden street frame, not attached to the camera.
 for x in [-.79,.79]:
  box(h,Vector3(x,-.5*at.y,-.086),Vector3(.080,at.y,.095),"493647",PLANK)
  box(h,Vector3(x,.04-at.y,-.086),Vector3(.22,.09,.19),"4e495b",PLANK)
 box(h,Vector3.ZERO,Vector3(w+.12,ht+.12,.14),"413e37",PLANK)
 var frame:=MeshInstance3D.new()
 var surface:=QuadMesh.new()
 surface.size=Vector2(w,ht)
 frame.mesh=surface
 var ink:=StandardMaterial3D.new()
 ink.albedo_texture=preload("res://press/themtanh_board.png")
 ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ink.disable_fog=true
 ink.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 frame.material_override=ink
 h.add_child(frame)
 frame.position.z=.071
 for side in [-1,1]:
  for top in [-1,1]:
   box(h,Vector3(side*(w*.5+.028),top*(ht*.5+.026),.074),Vector3(.030,.027,.014),"97a180")
 # Two small lamps as part of the frame. The QR ink remains unshaded
 # so reflections or a change of exposure cannot wash out its modules.
 for x in [-.79,.79]:
  box(h,Vector3(x,.577,.166),Vector3(.235,.055,.182),"544053",PLANK)
  box(h,Vector3(x,.547,.184),Vector3(.185,.020,.132),"edbf86")
  var lamp:=OmniLight3D.new()
  lamp.light_color=Color("f6c491")
  lamp.light_energy=.34
  lamp.omni_range=1.35
  lamp.shadow_enabled=false
  h.add_child(lamp)
  lamp.position=Vector3(x,.49,.21)


func popup(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3.ZERO,Vector3(1.44,.91,.11),"63617c",PLANK)
 box(h,Vector3(0,0,.061),Vector3(1.34,.81,.032),"dbd6bc",null,true)
 box(h,Vector3(0,.288,.084),Vector3(1.29,.194,.011),"283e83",null,true)
 text_at(h,Vector3(-.10,.293,.096),"Системное сообщение",.00205,"f1e8ca")
 text_at(h,Vector3(.558,.292,.097),"×",.0037,"fff5df")
 text_at(h,Vector3(0,.020,.096),"Недостаточно места",.00278,"403749")
 text_at(h,Vector3(0,-.100,.096),"на диске",.00277,"403749")
 box(h,Vector3(0,-.276,.088),Vector3(.33,.145,.022),"aaa7b0",null,true)
 text_at(h,Vector3(0,-.276,.106),"ОК",.00264,"3a3042")

func loading(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3.ZERO,Vector3(1.66,1.05,.14),"5d485c",PLANK)
 box(h,Vector3(0,.053,.085),Vector3(1.52,.79,.03),"504265",null,true)
 text_at(h,Vector3(0,-.412,.112),"Загрузка изображения…",.00224,"f4deaa")
 for i in 10:
  var tex:=AtlasTexture.new()
  tex.atlas=POSTER
  var dy:=float(POSTER.get_height())/10.
  tex.region=Rect2(0,float(i)*dy,POSTER.get_width(),dy)
  tex.filter_clip=true
  var strip:=MeshInstance3D.new()
  var quad:=QuadMesh.new()
  quad.size=Vector2(1.5,.0782)
  strip.mesh=quad
  strip.material_override=_mat("dfceb2",tex,true)
  h.add_child(strip)
  strip.position=Vector3(0,.402-.078*i,.108)
  strips.append(strip)

func xp_traces(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3.ZERO,Vector3(.92,.56,.11),"3d3649",PLANK)
 box(h,Vector3(0,0,.066),Vector3(.83,.46,.015),"303042")
 text_at(h,Vector3(0,.088,.083),"23:59",.0059,"cfba8b")
 text_at(h,Vector3(0,-.121,.083),"31.12.1999",.00265,"dfb187")

func mail(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3(0,-.21,0),Vector3(.91,.18,.20),"5d496a",PLANK)
 var glyph:=text_at(h,Vector3(0,.060,.024),"@",.01215,"d2b37d")
 rollers.append(glyph)

func gold(at:Vector3,yaw:float)->void:
 var h:=board(at,yaw)
 post(h,at.y)
 box(h,Vector3.ZERO,Vector3(.99,.52,.11),"6e5254",PLANK)
 text_at(h,Vector3(0,.078,.073),"ПРОДАМ ЗОЛОТО",.00240,"f9dea1")
 text_at(h,Vector3(0,-.111,.073),"1000 G  ·  ПИШИТЕ В ЛС",.00178,"dec3a0")

func archive_corner(w:Node3D)->void:
 name="OldWebArchive"
 w.add_child(self)
 # Fixed low shelf by the return passage, never in front of white fiche.
 var h:=board(Vector3(.34,.76,-3.18),.32)
 box(h,Vector3(0,-.36,0),Vector3(1.31,.10,.53),"5c4645",PLANK)
 box(h,Vector3(-.53,-.57,-.16),Vector3(.10,.39,.09),"5c4645",PLANK)
 box(h,Vector3(.53,-.57,-.16),Vector3(.10,.39,.09),"5c4645",PLANK)
 for j in 3:
  var at:=Vector3(-.32,.08*j-.22,.025)
  var brick:=board(Vector3.ZERO)
  brick.reparent(h,false)
  brick.position=at
  box(brick,Vector3.ZERO,Vector3(.49,.075,.29),["954466","52755e","3c6686"][j],PLANK)
  box(brick,Vector3(.061,.002,.148),Vector3(.071,.077,.009),"c4a16e")
  text_at(brick,Vector3(-.102,0,.156),".RAR",.00103,"f9e3b2")
 var f:=Node3D.new()
 h.add_child(f)
 f.position=Vector3(.29,-.10,.04)
 box(f,Vector3.ZERO,Vector3(.49,.29,.12),"b89a5c",PLANK)
 box(f,Vector3(-.134,.164,.003),Vector3(.21,.072,.10),"bb9c56",PLANK)
 box(f,Vector3(.009,.00,.066),Vector3(.418,.216,.021),"e4c283")
 text_at(f,Vector3(0,-.012,.084),"Новая папка",.00143,"48374a")
 box(f,Vector3(.018,.138,-.008),Vector3(.31,.21,.066),"d6ab62")
 text_at(f,Vector3(.020,.162,.031),"Новая папка",.00102,"43334a")

func street(set:Node3D)->void:
 name="OldWebStreet"
 set.add_child(self)
 missing(Vector3(-2.97,1.67,-7.10),.41)
 loading(Vector3(3.21,1.81,-10.65),-.45)
 gold(Vector3(-2.96,1.39,-12.52),.47)
 popup(Vector3(3.17,1.85,-16.10),-.40)
 advert(Vector3(-3.17,2.14,-19.25),.42)
 xp_traces(Vector3(3.13,1.66,-22.73),-.46)
 mail(Vector3(-3.13,2.18,-25.90),.43)

func seek(t:float)->void:
 var steps:=clampi(floori(10.*smoothstep(20.62,23.20,t)),0,10)
 for i in strips.size():strips[i].visible=i<steps
 for r in rollers:r.rotation.y=fposmod((t-17.8)*1.8,TAU)
