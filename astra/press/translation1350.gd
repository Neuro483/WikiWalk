extends Node3D
## A short, material act of editing. Historic article captures are the two
## sheets in the translator's tray, not panels pasted on the film.
const RU=preload("res://art/references916/ru-edition.jpg")
var world
var desk:Node3D
var editor:Node3D
var second_editor:Node3D
var first_rig:Skeleton3D
var second_rig:Skeleton3D
var arm:Node3D
var contact_print:Node3D
var photo_carriage:Node3D
var photo_clamp:Node3D
var pages:Array[MeshInstance3D]=[]
var light:OmniLight3D
func part(p:Node3D,v:Vector3,s:Vector3,c:String)->MeshInstance3D:
 return world.part(p,v,s,c)
func setup(w):
 world=w
 position=Vector3(-3.65,0.,.51)
 rotation.y=-.28
 desk=Node3D.new()
 add_child(desk)
 part(desk,Vector3(0,.84,0),Vector3(1.33,.115,.83),"695143")
 part(desk,Vector3(0,.70,.35),Vector3(1.23,.20,.091),"593934")
 for x in [-.54,.54]:
  for z in [-.31,.31]:part(desk,Vector3(x,.41,z),Vector3(.105,.81,.101),"594436")
 for j in 5:
  part(desk,Vector3(-.72+j*.36,.02,0),Vector3(.35,.052,1.30),"6a5550")
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.cast("Stool",Vector3(-.44,.04,-.62),.43,.2)
 editor=kit.cast("Characters_Lis",Vector3(.080,.183,-.277),1.55,1.30,"Idle")
 second_editor=kit.cast("Characters_Matt",Vector3(-.108,.158,-.19),1.62,-1.23,"Idle")
 for person in [editor,second_editor]:
  for part99 in person.find_children("*","MeshInstance3D",true,false):
   if part99.name in ["Axe","Guitar","Knife","Pistol","Rifle","Shotgun","SMG","Spear","WoodenBat_Barbed","WoodenBat_Saw","Shoulder"]:
    part99.hide()
 first_rig=first_skeleton(editor)
 second_rig=first_skeleton(second_editor)
 kit.cast("CandleStick_Triple",Vector3(-.49,.906,-.20),.41,.84)
 # One stout composing press: slope, roller, pressure plate, metal return handle.
 var base=part(desk,Vector3(.11,.928,.03),Vector3(.77,.066,.58),"81705c")
 var housing=part(desk,Vector3(.10,.991,-.11),Vector3(.68,.11,.21),"493c41")
 var roller=part(desk,Vector3(.10,1.054,-.10),Vector3.ONE,"5a4841")
 var cylinder:=CylinderMesh.new()
 cylinder.radial_segments=12
 cylinder.top_radius=.063
 cylinder.bottom_radius=.063
 cylinder.height=.58
 roller.mesh=cylinder
 roller.rotation.z=PI*.5
 for x in [-.24,.44]:part(desk,Vector3(x,.997,-.106),Vector3(.043,.124,.24),"85735d")
 arm=Node3D.new()
 desk.add_child(arm)
 arm.position=Vector3(.44,1.06,-.087)
 part(arm,Vector3(0,.02,.10),Vector3(.036,.039,.282),"948172")
 part(arm,Vector3(0,.029,.251),Vector3(.14,.059,.063),"5a4037")
 for i in 2:
  var tex:Texture2D=world.articles[0] if i==0 else RU
  var q:MeshInstance3D=world.picture(tex,Vector3.ZERO,Vector2(.42,.30))
  q.reparent(desk,false)
  q.rotation.x=-PI*.5+.060
  var anchor:=Label3D.new()
  q.add_child(anchor)
  anchor.text="[1]"
  anchor.font_size=32
  anchor.pixel_size=.00115
  anchor.outline_size=0
  anchor.modulate=Color("2d4356")
  anchor.position=Vector3(.105,-.027,.007)
  pages.append(q)
 # The real Dovecote print counts once. It stays detached from the
 # two different printed pages and is carried by a little side platen.
 var photographic:=preload("res://art/references916/neubronner-dovecote.jpg")
 contact_print=Node3D.new()
 contact_print.name="SingleDovecoteContactPrint"
 desk.add_child(contact_print)
 part(contact_print,Vector3.ZERO,Vector3(.302,.006,.178),"c9b797")
 var photo:MeshInstance3D=world.picture(photographic,Vector3.ZERO,Vector2(.273,.153))
 photo.reparent(contact_print,false)
 photo.position.y=.0039
 photo.rotation.x=-PI*.5
 for x in [.269,.369]:
  part(desk,Vector3(x,.974,.232),Vector3(.012,.012,.305),"aa9173")
 photo_carriage=Node3D.new()
 photo_carriage.name="TranslatorSidePlaten"
 desk.add_child(photo_carriage)
 part(photo_carriage,Vector3(.057,-.009,.0),Vector3(.113,.011,.092),"574746")
 part(photo_carriage,Vector3(.067,-.013,-.064),Vector3(.018,.014,.083),"a0866a")
 photo_clamp=Node3D.new()
 photo_carriage.add_child(photo_clamp)
 photo_clamp.position=Vector3(.058,.006,-.043)
 part(photo_clamp,Vector3(.005,0.,.044),Vector3(.056,.013,.105),"7d695b")
 part(photo_clamp,Vector3(.005,-.004,.095),Vector3(.093,.025,.018),"433937")
 light=world.light(Vector3(-3.55,1.85,1.01),"ffca85",0.,3.8)
func sample(t:float)->float:
 var visit=smoothstep(913.65,915.15,t)*(1.-smoothstep(918.35,920.12,t))
 visible=true
 var kit=editor.get_parent()
 kit.run(clampf(t,913.65,920.12)-913.65)
 var work=smoothstep(914.48,915.53,t)
 var feed=smoothstep(915.46,916.44,t)
 var show_ru=smoothstep(916.57,917.39,t)
 var release=smoothstep(916.08,916.86,t)
 arm.rotation.x=.52*(feed-release)
 pages[0].position=Vector3(.06,.918,lerpf(.28,-.20,feed))
 pages[0].visible=feed<.78
 pages[1].position=Vector3(.04,.925,lerpf(-.22,.25,show_ru))
 pages[1].visible=show_ru>.12
 # The lever exposes the carriage; it picks up the print, draws it
 # over the platen while the editions change, then deposits it.
 var pick:=smoothstep(914.79,915.34,t)
 var clamp_down:=smoothstep(915.20,915.45,t)
 var transfer:=smoothstep(915.45,916.66,t)
 var deposit:=smoothstep(917.04,917.49,t)
 var home:=smoothstep(917.68,918.31,t)
 var input:=Vector3(.174,1.057,.162)
 var source:=Vector3(-.236,1.065,.017)
 var offer:=Vector3(-.026,1.188,.084)
 var lift:=smoothstep(914.48,914.93,t)
 var give:=smoothstep(914.71,915.04,t)
 var receive:=smoothstep(915.03,915.29,t)
 var berth:=Vector3(.290,.997,.279)
 var out:=Vector3(.174,.978,.347)
 var secure:=berth.lerp(Vector3(.295,.997,.122),transfer)
 photo_carriage.position=Vector3(.269,.986,.328).lerp(secure,pick).lerp(Vector3(.269,.986,.328),home)
 photo_clamp.rotation.x=lerpf(-.47,0.,clamp_down*(1.-deposit))
 # One node belongs to the archive. During common grip the two
 # fingertips hold opposite edges; after release only the platen owns it.
 var carry:=maxf(smoothstep(915.26,915.47,t),deposit)
 var card_at:=source.lerp(offer,give).lerp(input,receive)
 var on_carriage:=input.lerp(secure,pick).lerp(out,deposit)
 contact_print.position=card_at.lerp(on_carriage,carry)
 contact_print.position.y+=.074*sin(lift*PI)*(1.-give)
 var tilt:=.67*smoothstep(914.56,914.93,t)*(1.-smoothstep(915.07,915.42,t))
 contact_print.rotation=Vector3(tilt-.07*sin(give*PI)*(1.-carry),lerpf(-.16,.0,carry)+.055*deposit,.08*sin((give+receive)*PI)*(1.-carry))
 var first:=smoothstep(914.05,914.49,t)*(1.-smoothstep(915.08,915.27,t))
 var second:=smoothstep(914.66,914.91,t)*(1.-smoothstep(915.38,915.62,t))
 var handoff_left:=contact_print.to_global(Vector3(-.134,.016,.006))
 var handoff_right:=contact_print.to_global(Vector3(.136,.016,.006))
 move_fingers(first_rig,"R",handoff_left,first)
 move_fingers(second_rig,"L",handoff_right,second)
 light.light_energy=.24+1.23*visit+.30*sin(work*PI)
 return visit


func first_skeleton(person:Node3D)->Skeleton3D:
 var rigs:=person.find_children("*","Skeleton3D",true,false)
 return null if rigs.is_empty() else rigs[0] as Skeleton3D

func move_fingers(rig:Skeleton3D,side:String,aim:Vector3,w:float)->void:
 if not rig or w<.002:return
 rig.force_update_all_bone_transforms()
 var b0:=rig.find_bone("UpperArm."+side)
 var b1:=rig.find_bone("LowerArm."+side)
 var b2:=rig.find_bone("Middle1."+side)
 if mini(b0,mini(b1,b2))<0:return
 var shoulder:=rig.get_bone_global_pose(b0)
 var elbow:=rig.get_bone_global_pose(b1)
 var hand:=rig.get_bone_global_pose(b2)
 var upper:=elbow.origin-shoulder.origin
 var lower:=hand.origin-elbow.origin
 var to:=hand.origin.lerp(rig.to_local(aim),w)-shoulder.origin
 if to.length()<.05 or minf(upper.length(),lower.length())<.01:return
 var axis:=to.normalized()
 var d:=clampf(to.length(),absf(upper.length()-lower.length())+.014,upper.length()+lower.length()-.012)
 var h:=(upper.length_squared()-lower.length_squared()+d*d)/(2.*d)
 var bend:=upper.slide(axis)
 if bend.length()<.005:bend=Vector3.DOWN.slide(axis)
 var hinge:=shoulder.origin+axis*h+bend.normalized()*sqrt(maxf(0.,upper.length_squared()-h*h))
 shoulder.basis=Basis(Quaternion(upper.normalized(),(hinge-shoulder.origin).normalized()))*shoulder.basis
 elbow.basis=Basis(Quaternion(lower.normalized(),(shoulder.origin+axis*d-hinge).normalized()))*elbow.basis
 elbow.origin=hinge
 rig.set_bone_global_pose(b0,shoulder)
 rig.force_update_all_bone_transforms()
 rig.set_bone_global_pose(b1,elbow)
