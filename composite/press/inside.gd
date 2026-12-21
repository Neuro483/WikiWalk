extends Node3D
const INK="110e2a"
const PAPER="fff5cd"
const RED="ff4032"
const LINK="1838f4"
const GOLD="ffbd17"
const MINT="51ffd4"
var w
var z
var cards=[]
var letters=[]
var sheets=[]
var islands=[]
var atlas_edges:Array[Node3D]=[]
var atlas_note
var printline
var caption
var word_blocks=[]
var dictionary_tome: Node3D
var lex_music:Node3D
var lex_editorial:Node3D
var solar
var prism
var actors=[]
var trail=[]
var tickers=[]
var album=[]
var field_camera:Node3D
var field_shutters:Array[Node3D]=[]
var field_props:Array[Node3D]=[]
const MOUNT0857=preload("res://press/mount0857.gd")
var career_mail:Node3D
var gallery_easter:Array[Node3D]=[]
var margins=[]
var portal
var o
var alt=false

func word(p,s,size,color=INK,rot=0.):
 var l=w.text3(p,s,size/54.,color,rot)
 l.outline_size=0
 return l
func plate(tex,p,sz):
 var n=w.picture(tex,p,sz)
 n.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 n.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 return n
func block(parent,p,sz,col):
 var n=w.part(parent,p,sz,col)
 n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return n
func frame(p,sz,c,name_):
 var root=Node3D.new()
 add_child(root)
 root.position=p
 var x=sz.x*.5
 var y=sz.y*.5
 for s in [-1,1]:
  block(root,Vector3(x*s,0,0),Vector3(.14,sz.y,.21),PAPER)
  block(root,Vector3(0,y*s,0),Vector3(sz.x+.13,.14,.21),PAPER)
 block(root,Vector3(0,y-.31,0),Vector3(sz.x-.11,.52,.15),c)
 var l=word(Vector3(0,y-.32,.11),name_,.31,PAPER)
 l.reparent(root,false)
 l.layers=0 # invented captions; the simulated frames themselves remain
 block(root,Vector3(x-.36,y-.31,.102),Vector3(.36,.34,.06),PAPER)
 var q=word(Vector3(x-.36,y-.3,.14),"×",.35,INK)
 q.reparent(root,false)
 return root
func build(world,level):
 w=world
 z=level
 if z==0:
  for i in 16:
   var r=frame(Vector3(0,40,-4*i),Vector2(7.5,5.25),[LINK,RED,INK][i%3],["ПРОГУЛКА","Ссылки на страницу","Переход","См. также"][i%4])
   r.rotation.z=.14*sin(i*1.1)
   cards.append(r)
   for s in [-1,1]:
    var n=plate(preload("res://press/grid0.png"),Vector3(s*4.8,40,-i*4),Vector2(4,4))
    n.rotation.y=-s*PI/2
    word(Vector3(s*2.7,38.5,-i*4),"[%d]"%(i+1),.59,MINT)
  w.box(0,40,-65,55,50,.2,LINK)
  word(Vector3(0,40,-64),"↗",5,PAPER)
  return
 w.env.background_mode=Environment.BG_COLOR
 w.env.background_color=Color([INK,"110c40","064aee","c92232","ffc488"][z])
 w.env.fog_light_color=w.env.background_color
 w.env.fog_sky_affect=0
 w.env.fog_density=.009
 if z in [2,3,4]:
  var sky=PanoramaSkyMaterial.new()
  sky.panorama=preload("res://press/day.jpg")
  w.env.sky.sky_material=sky
  w.env.background_mode=Environment.BG_SKY
  w.env.fog_light_color=Color("6794df")
  w.env.fog_density=.017
 w.sun.light_energy=.78
 w.sun.light_color=Color("fff2cb")
 w.env.ambient_light_color=Color("a5abed")
 w.env.ambient_light_energy=.55
 w.exit=Vector3(0,0,-12)
 w.start=Vector3(0,0,9)
 w.solid(0,-.31,0,16,.6,28,"")
 for k in 7:
  var tex=[preload("res://press/grid0.png"),preload("res://press/grid1.png"),preload("res://press/grid3.png"),preload("res://press/grid2.png"),preload("res://press/grid1.png")][z]
  for s in [-1,1]:
   var tile=plate(tex,Vector3(s*4,0,12-k*4),Vector2(8,4))
   tile.rotation.x=-PI/2
   if z==2:
    var parquet:StandardMaterial3D=tile.material_override
    parquet.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
    parquet.albedo_texture=preload("res://art/surface914/wood.jpg")
    parquet.albedo_color=Color("aa947c")
    parquet.uv1_scale=Vector3(2.4,1.23,1.)
   if z==4:
    var floor:StandardMaterial3D=tile.material_override
    var lab:bool=s<0 and k in [3,4]
    floor.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
    floor.albedo_texture=preload("res://press/old_wood_floor.png") if lab else preload("res://art/paving.jpg")
    floor.albedo_color=Color("8f7364") if lab else Color("8d8279")
    floor.uv1_scale=Vector3(3.2,1.8,1.)
    floor.roughness=.88

   if z==3:
    var floor:StandardMaterial3D=tile.material_override
    floor.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
    floor.albedo_texture=preload("res://press/plank_flooring_04.png")
    floor.albedo_color=Color("727d6a")
    floor.uv1_scale=Vector3(2.,1.,1.)
   w.box(s*7.9,.05,12-k*4,.14,.14,4,PAPER)
 for s in [-1,1]:
  for j in (0 if z in [2,4] else 17):
   var d=13-j*2.6
   var h=randf_range(3,19)
   var x=s*randf_range(10,17)
   w.box(x,h*.5-5,d,3.8,h+10,2.4,[INK,LINK,INK,RED,"512053"][z])
   w.box(x,h+.07,d,4,.21,2.6,PAPER)
   if z==1 or z==3:
    var sheet=plate(preload("res://press/grid0.png"),Vector3(x-s*1.93,h-2,d),Vector2(2.33,4))
    sheet.rotation.y=-s*PI/2
   for f in 4:w.box(x-s*1.94,h-5-f*.59,d,.1,.13,1.56,[GOLD,PAPER,MINT][f%3])
  for j in (0 if z in [2,4] else 7):
   var p=Vector3(s*7.55,.09,10-j*3.5)
   var link=word(p,"[%d]"%(j+1),.6,PAPER if z!=2 else LINK)
   link.rotation.x=-PI/2
  for i in (0 if z in [2,4] else 12):
   var g=word(Vector3(s*randf_range(3,9),randf_range(4,17),randf_range(-18,10)),["*","↗","§","?","¶","×"][i%6],randf_range(.33,1.9),[PAPER,GOLD,MINT][i%3])
   margins.append([g,g.position])
 # The Mountweazel courtyard's optional exit has its own masonry opening
 # in MountServiceCloister; the oversized generic outline is not its frame.
 if z not in [2,4]:portal=frame(Vector3(0,2.23,-12),Vector2(4.8,4.35),LINK,["","Атлас","Словарь","Маунтвизел","Flags Up!"][z])
 for i in (0 if z in [2,4] else 12):
  var n=block(self,Vector3(0,.026,10-i*1.88),Vector3(.105,.025,1.7),LINK)
  trail.append(n)
 match z:
  1:quarry()
  2:
   atlas()
   wicket917(-13.36)
  3:
   music()
   wicket917(12.79)
  4:portrait()
 legible()
func wicket917(d:float):
 # A passage exists on both sides of the article break; the camera walks through it.
 var masonry="303c64"
 var lip="aba584"
 for side in [-1,1]:
  w.box(side*2.08,2.13,d,.37,4.35,3.55,masonry)
  w.box(side*1.94,.37,d,.078,.10,3.49,lip)
 w.box(0,4.17,d,4.23,.38,3.55,masonry)
 w.box(0,-.045,d,4.24,.103,3.55,"59556c")
 w.box(0,4.03,d,2.15,.027,.063,lip)
func quarry():
 for s in [-1,1]:
  for i in 6:
   var x=s*6.6
   var d=10-i*4
   w.model(self,preload("res://press/pillar.obj"),preload("res://press/stoneware.png"),Vector3(x,0,d))
   w.box(x,10.36,d,1.94,1,4,PAPER)
   word(Vector3(x,7.3,d+.58),"W",1.24,RED)
  w.box(4.8*s,.05,0,.11,.08,27,MINT)
 for j in 4:
  for i in 7:
   var p=Vector3(-5+i,.51+j,-4)
   var n=block(self,p,Vector3(.978,.978,.96),PAPER if j!=2 else LINK)
   var l=word(Vector3(0,0,.497),"ПРОГУЛКА"[i] if j==2 else "ЖΩπאWДλ"[(i+j)%7],.65,PAPER if j==2 else INK)
   l.reparent(n,false)
   letters.append([n,p])
 w.wallshape=w.solid(-2,2,-4,7,4,1,"")
 w.insect()
 w.mobile(Vector3(0,.32,1.55),Vector3(.87,.64,.85),w.stone,"chip")
 for j in 20:
  var a=TAU*j/20
  var n=block(self,Vector3.ZERO,Vector3(.1,.12,.19),PAPER)
  actors.append([n,a])
 for i in 9:
  var n=block(self,Vector3.ZERO,Vector3(.065,1.19,.47),RED if i%2 else PAPER)
  sheets.append(n)
  n.material_override.albedo_color=Color([RED,LINK,MINT][i%3])
 var banner=word(Vector3(4,2.86,1.52),"Petrophaga lorioti",.22,MINT)
 banner.outline_size=14
 banner.outline_modulate=Color(INK)
 for i in 6:
  var n=w.part(self,Vector3(4,1.91-.086*i,1.8),Vector3(.4-i*.023,.27,.25),"f03846",true)
  n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  tickers.append(n)
 w.box(4,.47,1.87,2.1,.94,1.86,LINK)
 prism=frame(Vector3(4.22,2.34,-3),Vector2(4.75,4.6),LINK,"Pschyrembel")
 printline=word(Vector3(4.2,2.19,-2.61),"257",1.28,PAPER)
 caption=word(Vector3(4.2,1.24,-2.61),"",.36,MINT)
 for j in 8:
  var card=plate(preload("res://press/grid0.png"),Vector3(4.2,2,-3.3-j),Vector2(3.6,3))
  cards.append(card)
var geo4=preload("res://press/geo4/geography.gd").new()
var survey_architecture=preload("res://press/geo4/habitat1629.gd").new()
var survey_hall:Node3D
var atlas_gimbals:Array[MeshInstance3D]=[]
var station_1735=preload("res://press/geo4/stations1735.gd").new()
var survey_return:Node3D
var survey_car_scale:Vector3
var trace_copy=preload("res://press/geo4/cartography1735.gd").new()
var survey_sky:PanoramaSkyMaterial
var survey_town:Node3D
var survey_car:Node3D
var survey_bars:Array[Node3D]=[]
var survey_flags:Array[Node3D]=[]
var survey_workers:Node3D
var survey_people:Array[Node3D]=[]
var survey_drawings:Array[Node3D]=[]
var survey_backings:Array[Node3D]=[]
var survey_lamps:Array[OmniLight3D]=[]
func survey_atlas():
 survey_town=Node3D.new()
 add_child(survey_town)
 survey_architecture.settlement(w,survey_town)
 survey_hall=preload("res://press/observatory/chamber.gd").new()
 survey_hall.mount(w,self)
 survey_sky=null
 var kit=preload("res://studio.gd").new()
 survey_town.add_child(kit)
 kit.keep_original_materials=true
 var surface=preload("res://art/surface914/surfaces.gd")
 for j in 2:
  var at=-11.2-j*6.9
  geo4.roadside(self,survey_town,at,j==1)
  var verge=w.part(survey_town,Vector3(0,.12,at),Vector3(11,.28,6.89),"879071")
  surface.apply(verge.material_override,"stone",1.3)
  var road=w.part(survey_town,Vector3(-.54,.288,at),Vector3(3.68,.052,6.89),"3d464a")
  surface.apply(road.material_override,"stone",.75)
  for side in [-1,1]:
   kit.cast("Wall_Arch",Vector3(3.43*side,.25,at+1.15),2.6,side*.74)
  kit.cast("CommonTree_1",Vector3(4.4,.22,at-2.7),3.7,.5+j*1.1)
  kit.cast("TwistedTree_3",Vector3(-4.3,.22,at+1.8),3.1,-.9-j)
  var pivot=Node3D.new()
  survey_town.add_child(pivot)
  pivot.position=Vector3(-1.28,1.02,at+.30)
  block(pivot,Vector3(.0,-.38,0),Vector3(.13,.75,.14),"7d6551")
  var arm=Node3D.new()
  pivot.add_child(arm)
  survey_bars.append(arm)
  for k in 6:
   block(arm,Vector3(.224+.444*k,0,0),Vector3(.445,.11,.095),"cfb479" if k%2==0 else "72544d")
  block(survey_town,Vector3(1.75,1.54,at-.75),Vector3(.043,2.52,.04),"aea39a")
  var flag=Node3D.new()
  survey_town.add_child(flag)
  flag.position=Vector3(1.75,2.45,at-.75)
  survey_flags.append(flag)
  block(flag,Vector3(.315,0.,0),Vector3(.63,.39,.032),"110e2a")
  for k in 4:
   block(flag,Vector3(.315,-.123+k*.080,.021),Vector3(.39,.027,.014),"51ffd4")
 # The blue ruled baseline becomes the verge seam as the existing road is revealed.
 for j in 9:
  var u:=float(j)/8.
  var at_z:=lerpf(-4.37,-7.76,u)
  var height:=lerpf(.008,.272,u)
  var slab=w.part(survey_town,Vector3(0,height*.5,at_z),Vector3(lerpf(.21,2.60,u),height,.43),["837673","777373","656a6a","545b5c"][int(floor(u*3.99))])
  surface.apply(slab.material_override,"stone",.92)
 var exit_road=w.part(survey_town,Vector3(0,.288,-23.6),Vector3(2.6,.052,4.0),"3d464a")
 surface.apply(exit_road.material_override,"stone",.75)
 for side in [-1,1]:
  var rail=w.part(survey_town,Vector3(side*.62,.322,-23.58),Vector3(.039,.046,3.8),"8b7f68")
  surface.apply(rail.material_override,"stone",.8)
 station_1735.gate(self,survey_town,-24.12,true)
 survey_car=kit.cast("car2-trb1-2008",Vector3.ZERO,1.04,0.)
 survey_car.reparent(self,false)
 survey_car_scale=survey_car.scale
 survey_car.hide()
 survey_return=kit.cast("car2-trb1-2008",Vector3.ZERO,.94,PI)
 survey_return.hide()
 survey_town.show()
 survey_workers=preload("res://studio.gd").new()
 add_child(survey_workers)
 for side in [-1,1]:
  var x=float(side)*2.65
  var desk=w.part(survey_workers,Vector3(x,.96,-1.69),Vector3(1.53,.125,.81),"705841")
  surface.apply(desk.material_override,"wood",1.15)
  # Durable survey cabinet tucked behind the working edge, clear of the atlas leaves.
  var cabinet=w.part(survey_workers,Vector3(x+side*1.41,.462,-2.93),Vector3(1.25,.913,.68),"68513a")
  surface.apply(cabinet.material_override,"wood",1.21)
  for drawer in 3:
   var y:=.23+float(drawer)*.24
   var face=w.part(survey_workers,Vector3(x+side*1.41,y,-2.56),Vector3(1.12,.196,.068),"826547")
   surface.apply(face.material_override,"wood",1.03)
   block(survey_workers,Vector3(x+side*1.41,y,-2.515),Vector3(.228,.03,.044),"8e825f")
  var lamp_base:=Vector3(x-side*.56,1.035,-1.92)
  block(survey_workers,lamp_base+Vector3(0,.026,0),Vector3(.195,.052,.17),"52493a")
  block(survey_workers,lamp_base+Vector3(0,.258,0),Vector3(.043,.46,.045),"514b45")
  block(survey_workers,lamp_base+Vector3(0,.448,.11),Vector3(.29,.084,.25),"5e5749")
  block(survey_workers,lamp_base+Vector3(0,.399,.11),Vector3(.235,.024,.193),"d9b677")
  survey_lamps.append(w.light(lamp_base+Vector3(.028,.347,.19),"ffe0a6",0.,1.43))
  for i in 3:
   var roll:=CylinderMesh.new()
   roll.radial_segments=7
   roll.height=.235+.061*i
   roll.top_radius=.025
   roll.bottom_radius=.025
   var prop=w.part(survey_workers,Vector3(x+side*(.45+.055*i),1.054,-1.48-i*.046),Vector3.ONE,"b6a48a")
   prop.mesh=roll
   prop.rotation=Vector3(.16*sin(i),.31*(i-1),PI/2)
   surface.apply(prop.material_override,"plaster",1.1)
  for k in [-1,1]:
   var foot=w.part(survey_workers,Vector3(x+.56*k,.46,-1.69),Vector3(.15,.94,.64),"523c31")
   surface.apply(foot.material_override,"wood",.9)
  var proof=plate(preload("res://press/chart_fiction.png"),Vector3.ZERO,Vector2(.58,.65))
  proof.reparent(survey_workers,false)
  proof.position=Vector3(x,1.041,-1.64)
  proof.rotation.x=-PI/2
  survey_backings.append(block(survey_workers,Vector3(x,1.027,-1.64),Vector3(.58,.011,.64),"c6ae88"))
  survey_drawings.append(proof)
  var worker:Node3D=survey_workers.cast("worker",Vector3(x+float(side)*.86,.025,-2.16),1.79,-float(side)*.79,"idle")
  survey_people.append(worker)
 survey_workers.cast("Pigeon",Vector3(2.12,1.024,-1.45),.34,-.88,"Idle")
 survey_workers.show()
func survey_motion(t:float):
 survey_workers.visible=true
 for j in survey_lamps.size():
  var lead:=114.8 if j else 118.1
  survey_lamps[j].light_energy=.23+.45*smoothstep(lead,lead+1.5,t)*(1.-smoothstep(122.,124.14,t))
 if survey_workers.visible:
  for j in 2:
   var lead:=112.8+3.45*j
   var pull:=smoothstep(lead,lead+1.50,t)
   survey_people[j].rotation.y=(.78 if j==0 else -.78)+(.43 if j else -.21)*(1.-pull)
   survey_people[j].set_meta("route_clock",maxf(0.,t-lead))
   survey_people[j].set_meta("route_idle",&"")
   survey_drawings[j].position.z=lerpf(-1.79,-1.54,pull)
   survey_backings[j].position.z=survey_drawings[j].position.z
  survey_workers.run(t-112.)
 survey_hall.sample(t)
 w.env.fog_density=lerpf(.014,.0076,smoothstep(139.4,144.6,t))
 survey_car.visible=t>=137.98
 var u:=smoothstep(137.98,141.12,t)
 var drive:=smoothstep(140.28,147.2,t)
 var car_z:=lerpf(-3.45,-8.4,u)-16.12*drive
 var road_height:=lerpf(.039,.315,smoothstep(4.42,7.76,-car_z))
 survey_car.position=Vector3(.18+.21*u,road_height,car_z)
 survey_car.scale=survey_car_scale*lerpf(.37,1.,smoothstep(138.7,141.52,t))
 if not survey_town.visible:return
 var turn_back:=smoothstep(144.14,147.2,t)
 survey_return.visible=t>=144.18
 survey_return.position=Vector3(lerpf(-1.62,-1.48,smoothstep(144.27,145.12,t)),.315,lerpf(-16.9,-12.1,turn_back))
 for j in 2:
  var cycle=smoothstep(141.12+2.6*j,142.05+2.6*j,t)*(1.-smoothstep(143.55+2.53*j,144.32+2.4*j,t))
  survey_bars[j].rotation.z=1.27*cycle
  survey_flags[j].rotation.y=.14*sin(t*4.6-.88*j)
func atlas():
 survey_atlas()
 for i in 2:
  var a=plate(preload("res://press/chart0.png"),Vector3.ZERO,Vector2(5.15,6.3))
  if i:a.material_override.albedo_texture=preload("res://press/chart1.png")
  islands.append(a)
  # Thin wood and brass carriers leave the coastlines and the comparison transparent.
  var carrier:=Node3D.new()
  carrier.name="AtlasCarrier%d"%i
  a.add_child(carrier)
  atlas_edges.append(carrier)
  var veneer:=preload("res://art/surface914/surfaces.gd")
  for side in [-1,1]:
   var trim=block(carrier,Vector3(side*2.52,0,-.034),Vector3(.069,6.21,.055),"6c5143")
   veneer.apply(trim.material_override,"wood",1.17)
   trim=block(carrier,Vector3(0,side*3.085,-.034),Vector3(5.10,.086,.055),"6c5143")
   veneer.apply(trim.material_override,"wood",1.17)
   for y in [-3.04,3.04]:
    block(carrier,Vector3(side*2.50,y,.007),Vector3(.147,.164,.035),"a9956a")
  carrier.hide()
  # Bearings and a variable-length rod take the place of unrelated
  # rectangles in the background without obscuring the original map.
  var s:float=(2.*i-1.)
  var mount:=Vector3(s*6.78,5.75,-3.66)
  survey_hall.box(survey_hall,mount,Vector3(.55,.45,.54),"9d8360","metal")
  var link:MeshInstance3D=survey_hall.box(survey_hall,mount,Vector3(.065,.065,1.),"968463","metal")
  atlas_gimbals.append(link)
  trace_copy.attach(self,a)
  geo4.duplicate(self,a,i)
 atlas_note=word(Vector3(0,1.10,-3.66),"Условный пример  /  вымышленное государство",.38,PAPER)
 atlas_note.outline_size=15
 atlas_note.outline_modulate=Color(INK)
 atlas_note.layers=0
 atlas_note.visible=false
 for i in 6:
  var q=word(Vector3(0,.04,9-i*2.9),"%02d°    +    %02d°"%[i*10,i*8],.54,INK)
  q.rotation.x=-PI/2
 printline=word(Vector3(0,6.98,-3.4),"A                          B",.69,PAPER)
 printline.layers=0
var source_folio:Node3D
var type_case:Node3D
var reply_hammer:Node3D
func music():
 preload("res://press/lexicon_hall1627.gd").new().place(self,w)
 station_1735.gate(self,self,8.70,false)
 lex_music=preload("res://press/lex1435.gd").new()
 lex_music.instrument(self)
 source_folio=preload("res://press/lex_folio1230.gd").new()
 add_child(source_folio)
 source_folio.install(w)
 reply_hammer=preload("res://press/lex_hammer13.gd").new()
 reply_hammer.fit(self,w)
 lex_music.set_index_window(portal)
 # Left and right keys share the same bevel geometry, not their animated nodes.
 var key_meshes:Array[ArrayMesh]=[]
 for s in [-1,1]:
  for j in 26:
   var d=12-j*.92
   var h=3+sin(j*.5)*2
   var n=block(self,Vector3(s*4.9,h*.5,d),Vector3(3.3,h,.86),PAPER)
   n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
   if s<0:key_meshes.append(preload("res://press/lexicon_hall1627.gd").key_body(h))
   n.mesh=key_meshes[j]
   n.material_override.albedo_color=Color("dfccb4").darkened(.035*(j%3))
   n.material_override.roughness=.43
   n.material_override.albedo_texture=preload("res://art/surface914/plaster.jpg")
   actors.append([n,s,j])
   # Veneered risers articulate the rows of keys while retaining their pale playing faces.
   var riser=block(n,Vector3((-1.653)*s,-.045,0),Vector3(.028,h-.088,.817),["b4967c","a18873","c5ae91"][j%3])
   preload("res://art/surface914/surfaces.gd").apply(riser.material_override,"wood",.93)
   riser.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
   riser.material_override.albedo_color=Color("ab8365").darkened(.04*(j%3))
   # Keys are one assembly: the label and dark tab stay attached during a strike.
   var face=word(Vector3(3.36*s,h+.014,d),char(65+j),.38,INK,-s*PI/2)
   face.rotation.x=-PI/2
   face.reparent(n,true)
   if j%7 in [0,1,3,4,5]:
    block(n,Vector3(.96*s,h*.5+.18,-.18),Vector3(1.28,.36,.33),INK)
   w.pole(s*6.81,5.24,d,.44,10+sin(j)*4,GOLD)
 for i in 8:
  var n=word(Vector3.ZERO,"Zzxjoanw"[i],1.29,PAPER)
  n.outline_size=13
  n.outline_modulate=Color(INK)

  var tile:=Node3D.new()
  add_child(tile)
  var cap=block(tile,Vector3.ZERO,Vector3(.72,.76,.19),"ddd0b0")
  cap.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
  n.reparent(tile,false)
  n.position.z=.113
  n.pixel_size=.0105
  n.modulate=Color("231c35")
  n.outline_size=0
  letters.append(tile)
 type_case=preload("res://press/type_case.gd").new()
 type_case.install(self,w,letters)
 # Brass reed tongues rise through a slotted floor register, not a row of mint blocks.
 var base=block(self,Vector3(0,.026,-2.),Vector3(6.76,.054,.78),"3f3440")
 base.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 for rail_z in [-2.31,-1.69]:
  block(self,Vector3(0,.055,rail_z),Vector3(6.73,.039,.037),"947951")
 for i in 19:
  var n=block(self,Vector3((i-9)*.35,1,-2),Vector3(.23,1,.4),"b88e5b")
  n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
  n.material_override.metallic=.16
  block(n,Vector3(0,.487,0),Vector3(.185,.04,.341),"d0ae7c")
  sheets.append(n)
 printline=word(Vector3(0,3.66,-3),"",.49,GOLD)
 caption=word(Vector3(0,1.94,-4),"",.42,PAPER)
 caption.layers=0
 printline.layers=0
 dictionary_tome=Node3D.new()
 add_child(dictionary_tome)
 block(dictionary_tome,Vector3(0,0,0),Vector3(5.2,.96,.29),"522546")
 block(dictionary_tome,Vector3(.10,0,.096),Vector3(4.76,.72,.167),"ede1bf")
 var material=preload("res://art/surface914/surfaces.gd")
 material.apply(dictionary_tome.get_child(0).material_override,"leather",.77)
 material.apply(dictionary_tome.get_child(1).material_override,"plaster",.84)
 # Page edges and two rigid covers: the object comes down as a real volume.
 for f in [-1,1]:
  var cover=block(dictionary_tome,Vector3(.06,.434*f,.071),Vector3(5.28,.085,.38),"4d303c")
  material.apply(cover.material_override,"leather",.78)
  block(dictionary_tome,Vector3(.08,.363*f,.192),Vector3(4.78,.024,.021),"b49465")
 for side in [-1,1]:
  block(dictionary_tome,Vector3(side*2.39+.10,.01,.186),Vector3(.019,.69,.018),"b59d79")
 for x in [-2.5,2.52]:
  for y in [-.423,.423]:
   block(dictionary_tome,Vector3(x,y,.254),Vector3(.152,.078,.024),"927658")
 dictionary_tome.get_child(1).hide()
 dictionary_tome.get_child(0).position.z=-1.07
 station_1735.window(self,dictionary_tome)
 dictionary_tome.hide()
 # The volume lands on brackets straddling a keyed type rack, not in mid-air.
 for x in [-2.2,2.2]:
  var bracket=block(self,Vector3(x,1.10,-3.90),Vector3(.16,2.19,.25),"5d4250")
  material.apply(bracket.material_override,"wood",1.17)
 var cradle=block(self,Vector3(0,2.021,-3.84),Vector3(5.55,.10,.61),"76534b")
 material.apply(cradle.material_override,"wood",.95)
 w.light(Vector3(-2.6,3.98,-1.7),"ffce8f",.59,4.2)

 for i in 5: w.box(0,4.5+i*.38,-7,14,.034,.05,INK)
 for i in 12:
  var note=word(Vector3(0,5,-6.95),"♪",1.1,INK)
  cards.append(note)
var borrowed
var found_entry:MeshInstance3D
var found_entry_mount:Node3D
var gallery_jamb:Node3D
var portrait_mounts:Array[Node3D]=[]
var monika_card:Node3D
var contact_clips:Array[Node3D]=[]
var mount_observation:Node3D
var records:Node3D
var drawer:Node3D
var file_card:MeshInstance3D
func record_unit(at:Vector3)->Node3D:
 var unit=Node3D.new()
 records.add_child(unit)
 unit.position=at
 block(unit,Vector3(0,0,-.09),Vector3(.58,.235,.18),"5e412d")
 block(unit,Vector3(0,-.036,.022),Vector3(.22,.059,.026),"94724e")
 block(unit,Vector3(0,-.016,.046),Vector3(.105,.014,.025),"c39c68")
 return unit
# Physical depth in front of documentary reference prints, not attributed
# to the fictional photographer. The lens crosses the frame and looks back out.
func build_field_camera():
 field_camera=Node3D.new()
 add_child(field_camera)
 field_camera.position=Vector3(-4.,2.40,-3.23)
 for side in [-1,1]:
  var leaf=block(field_camera,Vector3(0,side*1.75,-.037),Vector3(4.6,1.30,.042),"25212a")
  field_shutters.append(leaf)
 for i in 3:
  var layer=Node3D.new()
  field_camera.add_child(layer)
  layer.position=Vector3(0,-1.02,.16)
  field_props.append(layer)
 var edge=block(field_props[0],Vector3(0,.52,.06),Vector3(3.9,.095,.33),"73717b")
 edge.rotation.y=-.09
 for x in [-1.13,.77]:
  block(field_props[0],Vector3(x,.79,.07),Vector3(.048,.59,.049),"474349")
  block(field_props[0],Vector3(x,.09,.04),Vector3(.13,.027,.29),"a69984")
 for x in [-1.02,.96]:
  var pier=block(field_props[1],Vector3(x,.62,.053),Vector3(.19,.62,.23),"66606c")
  pier.rotation.y=x*.28
  for u in [.51,.69]:
   block(field_props[1],Vector3(x,u,.174),Vector3(.182,.018,.009),"4c4754")
  block(field_props[1],Vector3(x,.918,.053),Vector3(.25,.056,.28),"b0a5a1")
 block(field_props[2],Vector3(-.84,.64,.04),Vector3(.059,.57,.093),"694d3e")
 var flag=block(field_props[2],Vector3(-.71,.90,.04),Vector3(.25,.061,.042),"aa533c")
 flag.set_meta("swing",true)
 MOUNT0857.cemetery(field_props[1])
 career_mail=MOUNT0857.mailbox(field_camera)
 field_camera.hide()

func field_exposure(t:float,selected:int):
 var live=t>=204.55 and t<208.62
 field_camera.visible=live
 if not live:return
 var close=0.
 for cut in [205.76,206.98]:
  close=maxf(close,smoothstep(cut-.08,cut,t)*(1.-smoothstep(cut,cut+.13,t)))
 for j in field_shutters.size():
  field_shutters[j].position.y=(1.68-1.08*close)*(-1 if j==0 else 1)
  field_shutters[j].visible=close>.52
 for j in field_props.size():
  field_props[j].visible=j==selected and j!=2 and close<.83 and t>=205.03
  field_props[j].position.x=.15*sin((t-204.55)*1.45+j)
 career_mail.visible=selected==2 and t>=207.46 and close<.83
 var tab=field_props[2].get_child(1)
 tab.rotation.z=.92*smoothstep(207.2,207.78,t)
 if selected>=0:
  for j in 3:album[j].visible=j==selected
  var q=album[selected]
  q.position=Vector3(-4,2.4,-3.48)
  q.scale=Vector3.ONE*lerpf(1.,1.24,smoothstep(204.55,205.24,t))
  q.rotation.z=0.

func field_shot(t:float,eye_:Vector3,aim_:Vector3)->Array:
 var move=smoothstep(204.42,205.19,t)*(1.-smoothstep(208.31,210.20,t))
 var sweep=.24*sin((t-205.19)*1.96)
 var post=smoothstep(206.90,207.13,t)
 var centre=Vector3(-4.-.17*post,2.4+.49*post,-3.48)
 var field_eye=Vector3(-4.06+sweep,2.43-.12*smoothstep(205.92,206.91,t)+.34*post,-2.33+.63*post)
 return [eye_.lerp(field_eye,move),aim_.lerp(centre+Vector3(sweep*.39,0.,0.),move)]

func portrait():
 gallery_easter.append(MOUNT0857.picture(self,"Bliss",Vector3(-6.48,1.42,-3.19),.54,"res://art/retro_opening/bliss_xp.jpg",-.030,"c9b894"))
 gallery_easter.append(MOUNT0857.picture(self,"DisasterGirl",Vector3(-1.68,3.83,-3.18),.50,"res://art/mount0857/disaster.jpg",.025,"c4af97"))
 gallery_easter.append(MOUNT0857.picture(self,"ThisIsFine",Vector3(-6.47,1.81,-3.15),.62,"res://art/mount0857/fine.png",.028,"aa937d"))
 monika_card=preload("res://press/monika1428.gd").archive_card(self)
 lex_editorial=preload("res://press/lex1435.gd").new()
 lex_editorial.editorial(self)
 borrowed=plate(preload("res://art/office.jpg"),Vector3(-4,2.4,-3.565),Vector2(3.69,2.38))
 borrowed.set_meta("caption","Лиллиан Маунтвайзел · образ")
 records=Node3D.new()
 add_child(records)
 records.position=Vector3(-4.,1.45,-3.48)
 for side in [-1,1]:
  var x:float=side*2.39
  var bank=block(records,Vector3(x,.48,-.17),Vector3(.80,2.38,.49),"50372f")
  preload("res://art/surface914/surfaces.gd").apply(bank.material_override,"wood",.9)
  for j in 8:record_unit(Vector3(x,-.51+float(j)*.265,.07))
 block(records,Vector3(0,-.53,.10),Vector3(3.43,.34,.47),"554032")
 for j in 5:
  var holder=record_unit(Vector3(-1.27+float(j)*.635,-.53,.39))
  if j==2:drawer=holder
 preload("res://press/archival_cases.gd").new().install(self,records)
 preload("res://press/case_labels.gd").records(w,records,drawer)
 block(drawer,Vector3(0,-.105,-.276),Vector3(.51,.048,.55),"755739")
 file_card=plate(preload("res://art/office.jpg"),Vector3.ZERO,Vector2(.44,.286))
 file_card.reparent(drawer,false)
 file_card.position=Vector3(0,.026,-.21)
 file_card.rotation.x=-PI*.5
 var practical=OmniLight3D.new()
 records.add_child(practical)
 practical.position=Vector3(-.32,1.30,1.20)
 practical.light_color=Color("f9ce9e")
 practical.omni_range=3.1
 practical.light_energy=.45

 portrait_mounts.append(block(self,Vector3(-4,2.4,-3.69),Vector3(4.08,2.76,.10),"302820"))
 for side in [-1,1]:
  portrait_mounts.append(block(self,Vector3(-4+2.01*side,2.4,-3.60),Vector3(.09,2.77,.16),"896547"))
  portrait_mounts.append(block(self,Vector3(-4,2.4+1.36*side,-3.60),Vector3(4.14,.085,.16),"896547"))
 # The rail-mounted exhibit is braced down to the floor before it retracts.
 for x in [-5.64,-2.36]:
  var stand=block(self,Vector3(x,.58,-3.67),Vector3(.11,1.16,.19),"66534b")
  preload("res://art/surface914/surfaces.gd").apply(stand.material_override,"wood",1.14)
  portrait_mounts.append(stand)
  portrait_mounts.append(block(self,Vector3(x,.065,-3.57),Vector3(.42,.13,.42),"52404a"))
 for y in [2.67,1.79]:
  var clip=block(self,Vector3(-5.41,y+.37,-3.511),Vector3(.34,.064,.045),"92704c")
  contact_clips.append(clip)
  clip.hide()
 gallery_jamb=preload("res://press/gallery_threshold812.gd").new()
 gallery_jamb.install(self,Vector3(-4.,2.29,-3.73))
 gallery_jamb.hide()
 var topics=[preload("res://art/Bus.jpg"),w.prints6[6],w.prints6[7]]
 var topic_names=["Нью-Йоркский автобус","Париж, Пер-Лашез","Сельский почтовый ящик · флажок"]
 for i in 3:
  var img=topics[i]
  var size99=Vector2(img.get_size())
  var n=plate(img,Vector3(-4,2.4,-3.56),size99*min(3.69/size99.x,2.29/size99.y))
  n.set_meta("caption",topic_names[i]+"   /   Wikimedia Commons")
  album.append(n)
 build_field_camera()
 found_entry=plate(preload("res://art/night917/mountweazel-entry.jpg"),Vector3(-4,2.4,-3.548),Vector2(3.43,2.0))
 found_entry.set_meta("caption","The New Columbia Encyclopedia · 1975 · p. 1850")
 found_entry_mount=Node3D.new()
 found_entry_mount.name="EncyclopediaSideRunners"
 add_child(found_entry_mount)
 found_entry.reparent(found_entry_mount,false)
 found_entry.position=Vector3(0,0,.029)
 found_entry.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var back:=block(found_entry_mount,Vector3(0,0,-.015),Vector3(3.50,2.067,.064),"54443b") as MeshInstance3D
 back.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 # The retaining lip stays outside the paper's actual typesetting.
 for side in [-1,1]:
  var rail:=block(found_entry_mount,Vector3(side*1.711,.0,.033),Vector3(.044,2.06,.023),"90765a") as MeshInstance3D
  rail.material_override.albedo_texture=preload("res://press/bakelite.png")
  block(found_entry_mount,Vector3(side*1.54,-1.02,.022),Vector3(.27,.044,.047),"938264")
 var head:=block(found_entry_mount,Vector3(0,1.022,.025),Vector3(3.47,.034,.052),"66564a") as MeshInstance3D
 head.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 preload("res://press/case_labels.gd").record(w,found_entry_mount)
 found_entry_mount.hide()
 printline=word(Vector3(-4,3.94,-4.11),"1942 — 1973",.39,PAPER)
 caption=word(Vector3(-4,1.03,-4.12),"",.25,PAPER)
 caption.layers=0
 printline.layers=0
 w.basin()
 mount_observation=preload("res://press/mount_observation1019.gd").new()
 add_child(mount_observation)
 mount_observation.install(w)
 var service_cloister:=preload("res://press/mount_backstage1041.gd").new()
 add_child(service_cloister)
 service_cloister.install(w)
 var droplet=SphereMesh.new()
 droplet.radial_segments=6
 droplet.rings=3
 droplet.radius=.033
 droplet.height=.078
 var drop_glass=StandardMaterial3D.new()
 drop_glass.albedo_color=Color(.62,.85,.82,.59)
 drop_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 drop_glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for j in 48:
  var a=j*TAU/48
  var n=MeshInstance3D.new()
  n.mesh=droplet
  n.material_override=drop_glass
  add_child(n)
  actors.append([n,a])
 for i in 7:
  var size99=Vector2(w.prints6[i].get_size())
  var n=plate(w.prints6[i],Vector3.ZERO,size99*min(2.12/size99.x,1.28/size99.y))
  n.set_meta("caption",w.captions99[i]+"   /   Wikimedia Commons")
  sheets.append(n)
 for j in 16:
  var n=block(self,Vector3(-4,1.02+j*.166,-4.34),Vector3(1,.17,.08),INK)
  letters.append(n)
func legible():
 for l in [caption,printline]:
  if l:
   l.outline_size=13
   l.outline_modulate=Color(INK)
func animate(t,p):
 if z in [2,3,4]:w.env.sky_rotation.y=t*.032
 if z==0:
  for i in cards.size():cards[i].rotation.z=.21*sin(i*.7+t)
  return
 for a in margins:
  a[0].position=a[1]+Vector3(0,.7*sin(.63*t+a[1].x),0)
 for n in trail:
  n.material_override.albedo_color=Color("9841c5" if n.position.z>p.z else LINK)
 if z==1:
  for a in letters:
   var f=smoothstep(79.4+a[1].x*.18,81.4+a[1].y*.21,t)
   a[0].position=a[1]+Vector3(sin(a[1].x)*2,-6,-2)*f
   a[0].rotation.x=f*3.5
  for a in actors:
   var f=clampf((t-45)*.7,0.,1.)
   a[0].position=Vector3(sin(a[1])*f*2,.4+6*f*(1-f),1.52+cos(a[1])*f)
   a[0].visible=f>0 and f<1
  for j in sheets.size():
   var a=j*.22+t*.94
   sheets[j].position=Vector3(4+.84*sin(a),1.82,1.65+.84*cos(a))
   sheets[j].visible=cos(a)<.52
   sheets[j].rotation.y=a
   sheets[j].rotation.z=.34*sin(a)
  for j in tickers.size():tickers[j].position=Vector3(4+.11*sin(t*4+j),2.27-j*.18,1.95+.13*cos(t*4+j))
  for i in cards.size():
   var f: float=t*.37+i*TAU/cards.size()
   cards[i].position=Vector3(3.35+.37*sin(f),2.+.16*cos(f*2.),-7.45+3.45*cos(f))
   cards[i].rotation.y=.24*sin(f)
   cards[i].rotation.z=.18*cos(f)
  printline.pixel_size=.017
  printline.text="258" if t>96 else "257"
  caption.text="Petrophaga lorioti" if t>96 else "[ … ]"
 if z==2:
  var f=smoothstep(124.,130.,t)
  # First register the shared real coastline, then fan apart for the proof.
  var spread=smoothstep(133.70,135.58,t)
  var separate=1.-f+spread*f
  var presentation:=smoothstep(108.25,113.1,t)
  var rear_clear:=smoothstep(.15,.55,separate)
  for i in 2:
   var n=islands[i]
   n.position=Vector3((2*i-1)*2.71*separate,3.7+.23*sin(t+i)*(1-f),-3.9-i*.07)
   n.scale=Vector3.ONE*(1.-spread*.10)
   n.rotation.y=(1-f)*.47*sin(t*.4+i)
   n.rotation.x=-1.57*(1-smoothstep(104.25,113.1,t))
   n.rotation.z=.03*sin(t)*(1.-spread)
   # Rise with the unfolding leaves. The rear frame retracts during registration.
   atlas_edges[i].visible=presentation>.008
   var extension:=presentation*(rear_clear if i else 1.)
   atlas_edges[i].scale=Vector3(1.,maxf(.001,extension),1.)
   atlas_edges[i].position.y=-3.12*(1.-extension)
  # Registered leaves stay loaded together. After the copy is made, each
  # leaf pivots into its own side bay as the survey shutters open.
  var retract:=smoothstep(139.94,142.37,t)
  for i in 2:
   var sign_:float=(2.*i-1.)
   var leaf:Node3D=islands[i]
   leaf.visible=true
   leaf.position.x=lerpf(leaf.position.x,sign_*6.15,retract)
   leaf.position.y=lerpf(leaf.position.y,3.54,retract)
   leaf.position.z=lerpf(leaf.position.z,-4.51,retract)
   leaf.rotation.y=lerpf(leaf.rotation.y,sign_*-1.11,retract)
   var brace:=atlas_gimbals[i]
   var mount:=Vector3(sign_*6.78,5.75,-3.66)
   var local_tip:=leaf.transform*Vector3(sign_*2.49,2.27,-.11)
   brace.position=mount.lerp(local_tip,.5)
   brace.look_at(to_global(local_tip),Vector3.UP)
   brace.scale.z=mount.distance_to(local_tip)
  # The rear register slides a small amount back instead of vanishing
  # while the original matching boundaries and coastline remain legible.
  islands[1].position.z-=.105*smoothstep(128.7,131.08,t)*(1.-smoothstep(132.9,134.0,t))
  atlas_note.visible=false
  trace_copy.sample(self,t)
  geo4.play(t)
  survey_motion(t)
  for card in cards:card.visible=false
  printline.text="A  =  B" if f>.92 and spread<.25 else "A                          B"
  for i in cards.size():cards[i].rotation.z=i*.026*sin(t*.69)
 if z==3:
  lex_music.play(t)
  station_1735.type(t)
  source_folio.sample(t)
  var prepare:=smoothstep(154.9,157.58,t)*(1.-smoothstep(158.65,159.42,t))
  var hush:=smoothstep(157.34,157.86,t)*(1.-smoothstep(158.88,159.36,t))
  var hit:=smoothstep(158.59,158.71,t)*(1.-smoothstep(158.72,159.18,t))
  reply_hammer.sample(t)
  for a in actors:
   var j: int=a[2]
   var phase: float=t*2.55-j*.39+a[1]*.16
   var strike: float=pow(maxf(0.,cos(phase)),5.)
   var h: float=3.+sin(j*.5)*2.
   # Translate the rigid key; resizing made the top eat its label and backing.
   a[0].position.y=.5*h-.23*strike*(1.-hush)+prepare*.22*smoothstep(0.,1.,sin(j*.45)*.5+.5)
  type_case.sample(t)
  for j in sheets.size():
   var h=.23+(.5+.5*sin(j*.7+t*6))*(1.55 if t>158 and t<166 else .35)
   h=lerpf(h,.26+1.55*prepare*(.34+.66*sin(float(j)*.25)*sin(float(j)*.25)),hush)
   if j==9:h-=hit*.21
   if j==9 and t>=175.6:h=.48+.68*(1.-smoothstep(175.60,176.27,t))
   sheets[j].scale.y=h
   sheets[j].position.y=h*.5
   var release:=smoothstep(177.52,179.1,t)
   sheets[j].material_override.albedo_color=Color("b88e5b").lerp(Color("655044"),release)
  for j in cards.size():
   var phase: float=t*.34+j*TAU/cards.size()
   cards[j].position=Vector3(6.55*sin(phase),5.24+cos(phase)*.72+.08*sin(phase*3.),-6.85+.085*cos(phase))
  dictionary_tome.visible=t>=170.66
  var land:=smoothstep(170.66,172.01,t)
  var settle:=smoothstep(171.81,172.21,t)
  var bounce:=.04*absf(sin(settle*TAU))*(1.-settle)
  dictionary_tome.position=Vector3(0,2.54+1.91*(1.-land)+bounce,-3.77)
  dictionary_tome.rotation.z=.12*(1.-land)

  if t>=170.66:printline.position.y=2.82
  else:printline.position.y=3.66
  caption.text="намеренное уклонение\nот служебных обязанностей" if t>=175.6 else ""
 if z==4:
  for detail in gallery_easter:detail.visible=t>=193.4 and t<217.40 and detail.get_child_count()>0
  monika_card.visible=t>=209.16 and t<217.40
  lex_editorial.editorial_play(t)
  for a in actors:
   var f: float=fposmod(t*.68+a[1],1.)
   var r: float=.38+1.56*f
   a[0].position=Vector3(sin(a[1])*r,2.51+3.65*f-5.50*f*f,cos(a[1])*r)
   var pump:=.14+.86*smoothstep(198.40,199.40,t)
   var shape: float=smoothstep(0.,.16,f)*(1.-smoothstep(.76,1.,f))*pump
   a[0].scale=Vector3.ONE*shape
   a[0].visible=shape>.02
  for j in sheets.size():
   var a=j*TAU/7+t*.34
   sheets[j].position=Vector3(3.7*sin(a),3.46+.33*sin(a*4),3.7*cos(a))
   sheets[j].rotation.y=a
   sheets[j].rotation.z=.34*sin(a)
   sheets[j].visible=t<192
  for j in letters.size():
   var u=(j-8.)/8
   letters[j].scale.x=([1.98,2.01,2.06,2.1,2.03,1.81,1.51,.85,.58,.77,.94,1.,1.,.89,.78,.45][j])
   letters[j].visible=t>=221.56
   letters[j].position.x=-4+sin(j*3.3)*9*smoothstep(228.2,230.3,t)
  var topic_times=[204.55,205.76,206.98,214.65]
  var topic_idx=-1
  for j in 3:
   var f=inverse_lerp(topic_times[j],topic_times[j+1],t)
   album[j].visible=f>=0 and f<1
   if album[j].visible:topic_idx=j
   # Two prints first take the exhibit singly, then remain as contact prints
   # beside the mailbox while the lecture settles on postal photography.
   var works=t>=206.98 and t<214.65
   var fan=smoothstep(206.98,207.68,t)
   var card:MeshInstance3D=album[j]
   card.visible=card.visible or works
   card.position=Vector3(-4.,2.40,-3.560+float(j)*.002)
   card.scale=Vector3.ONE
   card.rotation.z=.012*sin(clampf(f,0.,1.)*PI)
   if works:
    if j<2:
     card.position=Vector3(-5.41,2.67-float(j)*.88,-3.552+float(j)*.002)
     card.scale=Vector3.ONE*(.30+.038*sin(float(j)*1.3))
     card.rotation.z=.018*(-1. if j==0 else 1.)
    else:
     card.position.x+=.28+.32*fan
     card.scale=Vector3.ONE*(.76-.045*fan)
     card.rotation.z=0.
  field_exposure(t,topic_idx)
  for clip in contact_clips:clip.visible=t>=208.62 and t<214.65
  printline.position.y=3.92
  caption.text="1975    /    с. 1850" if t>=221.61 else (["Нью-Йоркские автобусы","Парижские кладбища","Сельские почтовые ящики"][topic_idx] if topic_idx>=0 else "")
  printline.text="404" if t>=228.2 else "1942 — 1973"
  printline.position.y=2.65 if t>229.7 else 3.92
  var open=smoothstep(189.58,192.65,t)
  var ready=smoothstep(192.5,194.90,t)
  var retract=smoothstep(195.3,196.9,t)
  var erase=smoothstep(217.55,221.56,t)
  records.visible=t<221.56
  drawer.position.z=.39+.56*(open-retract)+.38*erase
  file_card.visible=t<194.20
  file_card.position.y=.026+.27*ready
  file_card.rotation.x=lerpf(-PI*.5,-.05,ready)
  borrowed.visible=t>=193.52 and t<204.55
  mount_observation.sample(t)
  borrowed.position=Vector3(-4.,2.4,-3.565)
  borrowed.scale=Vector3.ONE
  if t<196.05:
   var project=smoothstep(193.52,196.05,t)
   borrowed.position.y=lerpf(1.48,2.4,project)
   borrowed.scale=Vector3.ONE*lerpf(.18,1.,project)
  if t>=217.55 and t<221.56:
   borrowed.position.y=lerpf(2.4,.99,erase)
   borrowed.scale=Vector3.ONE*lerpf(1.,.12,erase)
  borrowed.rotation.z=-.029+.021*smoothstep(193.,197.8,t)+.008*smoothstep(215.,218.,t)
  # A face vanishes; an actual print trace is left in the exhibition mount.
  var uncover=smoothstep(221.56,222.36,t)
  var withdraw=smoothstep(229.21,231.88,t)
  # The display slides away as a real flat object; its thickness is
  # retained while the timber aperture behind it becomes visible.
  var slide=smoothstep(229.86,231.11,t)
  var rail_offset=.24*smoothstep(229.72,230.06,t)+.09*slide
  gallery_jamb.visible=t>=230.02
  for old_mount in portrait_mounts:
   if not old_mount.has_meta("unmoved"):old_mount.set_meta("unmoved",old_mount.position)
   old_mount.visible=t<231.11
   old_mount.position=old_mount.get_meta("unmoved")+Vector3(-4.42*slide,.095*slide,rail_offset)
  found_entry_mount.visible=t>=221.56 and t<231.11
  found_entry_mount.position=Vector3(-4.05+.05*uncover,2.38-.14*(1.-uncover),-3.516+.11*(1.-uncover)+.06*withdraw)+Vector3(-4.42*slide,.095*slide,rail_offset)
  found_entry_mount.rotation=Vector3(-.27*(1.-uncover)+.048*withdraw,0.,-.035*(1.-uncover)+.012*withdraw)
  if t<204.55:caption.text="Flags Up!"
  elif t>=215. and t<221.56:
   caption.text="Источник не указан"
   caption.pixel_size=.0031
   printline.text="Подтверждение личности"
  else:caption.pixel_size=.0046
  caption.visible=t<228.2
  for j in cards.size():
   cards[j].rotation.z=smoothstep(228.2,232,t)*j*.12
   cards[j].get_child(5).text=""
   cards[j].get_child(4).visible=j==0
   cards[j].get_child(6).visible=j==0
   cards[j].get_child(7).visible=j==0
func shot(t):
 if z==0:
  var f=smoothstep(29.6,33.08,t)
  return [Vector3(.32*sin(f*9),40,3-64*f),Vector3(0,40,-66)]
 var keys=[]
 match z:
  1:keys=[
   [33,0,2.4,11,0,2,-2],[37,1.25,1.16,4.7,0,1.3,0],[41,-.27,1.52,2.33,0,1.47,.76],[45,0,1.22,3.8,0,.8,1.3],[47,.85,.59,2.86,0,.52,1.4],[51,-1,1.84,4.29,0,1.1,0],[55,-3,1.23,.82,0,1.3,-1],[59,-3.18,2.43,-2.16,0,1.37,-1],[61.35,-3.4,2.48,-1.9,0,1.29,-1],[61.36,3.1,2.55,4.8,4,1.9,1.87],[62,3,1.65,4.6,4,1.84,1.87],[66,4.7,1.7,3.54,4,1.94,1.87],[70,5.74,2.68,2.48,4,1.76,1.87],[73,4,4.24,2.24,4,1.65,1.87],[77,3.1,1.74,4.3,4,1.8,1.83],[78.16,-2.62,1.61,3.8,-2,2,-4],[79,-2.62,1.55,3,-2,2,-4],[82,-2.62,1.55,1,-2,1.64,-4],[86,-2,1.55,-2.5,-2,1,-8],[87.38,-2,1.55,-2.5,-2,1,-8],[87.39,4,1.8,.24,4.22,2.34,-3],[92,5.37,2.43,.67,4.14,2,-3],[95.99,4,2.02,.58,4.12,2,-3],[96,4.23,2.19,-.32,4.22,2.1,-3],[100,4.6,2.55,.14,4.22,2.25,-3],[103.97,4.22,2.32,-.32,4.22,2.2,-4]]
  2:keys=[
   [103.97,0,8.0,-3.85,0,3.68,-3.86],[106.1,0,8.1,-.9,0,3.68,-3.9],[109,2,10,1,0,3.4,-4],[113,4.4,8,.82,0,3.7,-4],[117,3.4,2.18,.74,2.88,1.25,-1.91],[120,-.8,2.12,2.55,-2.71,1.30,-1.94],[122,-1.7,3.1,5,0,3.7,-4],[131,0,3.9,2,0,3.75,-4],[134,0,3.9,2.38,0,3.75,-4],[136,0,3.90,4.0,0,3.65,-4],[141.2,0,3.82,3.85,0,3.60,-4],[142,0,3.15,-3,0,1.68,-10],[144.3,0,1.87,-9.4,.18,1.52,-14.5],[145.6,0,1.77,-13.8,0,1.46,-18.],[147.2,0,2.65,-20.4,0,3.0,-25.1]]
  3:keys=[
   [147.2,0,2.65,13.21,0,3.0,8.5],[148.31,0,2.65,9.37,0,3.35,-4.0],[150,-1.87,3.96,6.45,-1.24,1.72,1.7],[154,1.53,2.15,3.4,0,2.7,-3],[158,-.3,2.87,1.91,0,2.64,-3],[158.6,0,2.5,1.67,0,2.45,-3],[159.6,0,2.4,4.62,0,2.51,-3],[163,-1.47,1.2,2.86,0,2.41,-3],[166.5,1,1.7,3.1,0,2.41,-3],[170,0,2.32,3.3,0,3,-3],[175.5,.51,2.20,1.92,.1,2.55,-3.66],[177.4,.42,2.24,1.15,.1,2.54,-3.61],[179.15,.10,2.15,1.52,-.32,.66,-2.16],[183.63,0,2.3,1.9,0,2.49,-3]]
  4:keys=[
   [183.63,0,1.5,10,0,2,0],[189,-2,2.5,6,0,2.3,0],[193,-4.18,1.65,1.45,-4,1.22,-3.18],[195.6,-4.12,1.87,1.06,-4,2.14,-3.63],[197.8,-4.52,2.12,.88,-4,2.43,-4.8],[200.5,-3.30,1.88,3.8,0,1.25,0],[202.0,-3.24,1.93,3.75,0,1.49,-.15],[204.42,-4.58,2.46,.0,-4,2.4,-5],[207.0,-4.08,2.36,-.10,-4,2.44,-5],[212.0,-3.63,2.26,.40,-4.06,2.43,-5],[216,-4,2.6,-.3,-4,2.6,-5],[223,-4.9,2.4,-.49,-4,2.4,-5],[229,-4,2.43,.04,-4,2.42,-5],[231.95,-4,2.41,-2.88,-4,2.38,-7]]
 for i in range(1,keys.size()):
  var a=keys[i-1]
  var b=keys[i]
  if b[0]>=t or i==keys.size()-1:
   var u=smoothstep(a[0],b[0],t)
   var eye_=Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),u)
   var aim_=Vector3(a[4],a[5],a[6]).lerp(Vector3(b[4],b[5],b[6]),u)
   if z==4 and t>204.42 and t<210.20:return field_shot(t,eye_,aim_)
   if z==4 and mount_observation:return mount_observation.shot(t,eye_,aim_)
   return [eye_,aim_]
