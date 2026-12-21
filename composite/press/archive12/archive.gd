extends Node3D
const WEB=[
 preload("res://press/archive12/yandex.jpg"),
 preload("res://press/archive12/youtube.jpg"),
 preload("res://press/archive12/vk.jpg"),
 preload("res://press/archive12/bash2010-crt.jpg")]
const REEL1600=[
 preload("res://press/runet1600/this-is-good.jpg"),
 preload("res://press/runet1600/eva.jpg"),
 preload("res://press/runet1600/synduk.jpg"),
 preload("res://press/runet1600/larin.jpg"),
 preload("res://press/runet1600/druzhko.jpg")]
const REEL_MARKS=[931.52,932.68,933.96,935.23,936.62]
const HABITAT=preload("res://press/archive12/habitat-camera.png")
var media:MeshInstance3D
var display:Node3D
var shelf:Node3D
var pilot:OmniLight3D
var counter:Node3D
var proof:Node3D
var comma:Node3D
var actors:Array[Node3D]=[]
var stand:Node3D
var studio:Node3D
var room:Node3D
var runet:Node3D
var playback_lamp:MeshInstance3D
var title_strip:Label3D
var tape_tray:Node3D
const REEL_LABELS=["ЭТО ХОРОШО · 2010","СПАСИБО, ЕВА!","СЫЕНДУК · 2013","ДМИТРИЙ ЛАРИН · 2014","ДРУЖКО ШОУ · 2017"]

func setup(w:Node3D)->void:
 name="ArchiveCameos"
 room=w
 w.add_child(self)
 runet=preload("res://press/ruarch12_ext/print_rack.gd").new()
 runet.attach(w)
 display=Node3D.new()
 add_child(display)
 display.position=Vector3(3.75,2.43,-1.85)
 display.rotation.y=-.53
 w.part(display,Vector3(0,0,-.12),Vector3(1.34,.957,.53),"554544").material_override.albedo_texture=preload("res://press/bakelite.png")
 w.part(display,Vector3(0,0,.160),Vector3(1.29,.892,.081),"292638")
 media=w.picture(WEB[0],Vector3.ZERO,Vector2(1.137,.826))
 media.reparent(display,false)
 media.position=Vector3(-.018,.006,.205)
 media.material_override.albedo_color=Color("dfd0ba")
 media.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 shelf=w.part(display,Vector3(0,-.51,-.04),Vector3(1.52,.087,.77),"6d534a")
 shelf.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 # The previous archive channels retain their place; a silent cassette reel
 # plays through the same physical receiver after the editor puts away its proof.
 var deck:MeshInstance3D=w.part(display,Vector3(.34,-.635,.028),Vector3(.69,.139,.41),"39323b")
 deck.material_override.albedo_texture=preload("res://press/bakelite.png")
 w.part(display,Vector3(.265,-.625,.241),Vector3(.42,.046,.017),"1d1b26")
 tape_tray=Node3D.new()
 display.add_child(tape_tray)
 tape_tray.position=Vector3(.265,-.628,.271)
 w.part(tape_tray,Vector3(0,0,0),Vector3(.388,.019,.212),"443844")
 w.part(tape_tray,Vector3(0,.018,.039),Vector3(.281,.017,.127),"65493e")
 w.part(tape_tray,Vector3(0,.029,.064),Vector3(.206,.006,.040),"c6ae90")
 var bus:=w.part(display,Vector3(0,-.420,.225),Vector3(1.065,.118,.043),"3f3440") as MeshInstance3D
 bus.material_override.albedo_texture=preload("res://press/bakelite.png")
 title_strip=room.text3(Vector3.ZERO,"",.00147,"ddc5a5",0.0,"web")
 title_strip.reparent(bus,false)
 title_strip.position=Vector3(0,0,.027)
 title_strip.outline_size=0
 title_strip.no_depth_test=false
 playback_lamp=w.part(display,Vector3(.574,-.627,.254),Vector3(.049,.026,.014),"682b35")
 playback_lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for s in [-1,1]:
  w.part(display,Vector3(.535*s,-.745,-.43),Vector3(.09,.47,.12),"674d4c")
  var brace:Node3D=w.part(display,Vector3(.535*s,-.647,-.242),Vector3(.07,.08,.54),"674d4c")
  brace.rotation.x=.59
 # A slender backplane fixes the fixture to the same shelf upright.
 w.part(display,Vector3(.45,-.08,-.517),Vector3(.15,1.34,.21),"584249")
 counter=Node3D.new()
 display.add_child(counter)
 counter.position=Vector3(-.032,-.108,.218)
 var slip:MeshInstance3D=w.part(counter,Vector3.ZERO,Vector3(1.02,.284,.019),"e7ae56")
 slip.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 slip.material_override.albedo_color=Color("f7c972")
 _letter(counter,Vector3(0,.074,.02),"ВЫ МИЛЛИОННЫЙ",.00161,"583a43")
 _letter(counter,Vector3(0,-.067,.02),"ПОСЕТИТЕЛЬ!",.00187,"583a43")
 counter.hide()
 pilot=w.light(display.position+Vector3(-.14,-.17,.54),"ffe0bb",0.,1.62)
 pilot.shadow_enabled=false
 proof=Node3D.new()
 add_child(proof)
 proof.position=Vector3(1.04,1.66,-.41)
 proof.rotation.y=-.198
 w.part(proof,Vector3(0,0,-.063),Vector3(1.52,.68,.105),"655349")
 w.part(proof,Vector3(0,0,.006),Vector3(1.41,.577,.028),"c5a77c")
 w.part(proof,Vector3(0,-.183,.029),Vector3(1.27,.015,.029),"8a6e57")
 preload("res://press/type_roles.gd").proof_margins(w,proof)
 _letter(proof,Vector3(0,.20,.030),"ПРОБА НАБОРЩИКА",.00149,"302521")
 _letter(proof,Vector3(-.093,.052,.030),"Печатать   нельзя",.00208,"241c29")
 _letter(proof,Vector3(-.147,-.085,.030),"исправить",.00200,"241c29")
 _letter(proof,Vector3(.095,-.236,.030),"final_final_real_last_v8",.00113,"43313c")
 comma=Node3D.new()
 proof.add_child(comma)
 _letter(comma,Vector3.ZERO,",",.0059,"82454b")
 var cam=w.picture(HABITAT,Vector3.ZERO,Vector2(.23,.30))
 cam.reparent(proof,false)
 cam.position=Vector3(.491,-.13,.061)
 cam.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 cam.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 stand=Node3D.new()
 add_child(stand)
 for j in 5:
  var slat:MeshInstance3D=w.part(stand,Vector3(.72,.035,-1.47+j*.262),Vector3(1.47,.085,.252),"76564d")
  slat.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 w.part(stand,Vector3(.115,-.23,-.81),Vector3(.13,.48,.12),"604839")
 w.part(stand,Vector3(1.31,-.23,-.81),Vector3(.13,.48,.12),"604839")
 stand.hide()
 studio=preload("res://studio.gd").new()
 add_child(studio)
 # Two different workers operate the composing rail from either side;
 # no one needs to step into the repaired bridge lane.
 var a:Node3D=studio.cast("Characters_Lis",Vector3(.18,.025,-.67),1.69,.7,"Idle")
 var b:Node3D=studio.cast("worker",Vector3(1.48,.025,-.85),1.70,-.82,"build")
 actors=[a,b]
 proof.hide()

func _letter(parent:Node3D,at:Vector3,value:String,px:float,col:String)->void:
 var role:="web" if parent==counter or value.begins_with("final_") else ("sign" if value=="ПРОБА НАБОРЩИКА" else "book")
 var label:Label3D=room.text3(Vector3.ZERO,value,px,col,0.0,role)
 label.reparent(parent,false)
 label.position=at
 label.modulate=Color(col)
 label.no_depth_test=false
 label.pixel_size=px

func seek(t:float)->void:
 runet.seek(t)
 var i:=0
 if t>=902.95:i=1
 if t>=910.68:i=2
 if t>=914.32:i=3
 var glow:=smoothstep(893.15,894.20,t)*(1.-smoothstep(924.05,926.35,t))
 var switching:=1.-.66*(exp(-pow((t-902.95)/.09,2.))+exp(-pow((t-910.68)/.09,2.))+exp(-pow((t-914.32)/.09,2.)))
 var reel_gain:=smoothstep(931.40,931.65,t)*(1.-smoothstep(937.80,938.35,t))
 var load_tape:=smoothstep(930.65,930.93,t)*(1.-smoothstep(931.11,931.43,t))
 tape_tray.position.z=.228+.15*load_tape
 title_strip.visible=reel_gain>.035
 if reel_gain>.002:
  var clip:=0
  for k in range(1,REEL_MARKS.size()):
   if t>=REEL_MARKS[k]:clip=k
  title_strip.text=REEL_LABELS[clip]
  var settle:=1.-.49*exp(-pow((t-REEL_MARKS[clip])/.067,2.))
  media.material_override.albedo_texture=REEL1600[clip]
  media.material_override.albedo_color=Color("22202a").lerp(Color("e5cdb6"),reel_gain*settle)
 else:
  media.material_override.albedo_texture=WEB[i]
  media.material_override.albedo_color=Color("22202a").lerp(Color("f3e7d6"),glow*switching)
 playback_lamp.material_override.albedo_color=Color("682b35").lerp(Color("ef9e4e"),reel_gain)
 pilot.light_energy=maxf(maxf(glow*.21,reel_gain*.19),.16*load_tape)
 counter.visible=t>=912.38 and t<913.75
 var reveal:=smoothstep(924.62,926.02,t)
 var put_away:=1.-smoothstep(930.33,931.04,t)
 stand.visible=reveal>0. and put_away>.005
 stand.position.y=-.20*(1.-reveal*put_away)
 var first:=smoothstep(927.07,928.30,t)
 var undo:=smoothstep(929.07,929.72,t)
 proof.visible=reveal>0. and put_away>.005
 proof.position.y=lerpf(1.10,1.73,reveal)-.27*(1.-put_away)
 comma.position=Vector3(lerpf(.444,-.046,first-undo),.000+.072*(sin(PI*first)+sin(PI*undo)),.043)
 var enter_a:=smoothstep(924.85,925.89,t)
 var leave_a:=smoothstep(928.27,928.89,t)
 var enter_b:=smoothstep(927.11,928.38,t)
 var leave_b:=smoothstep(929.58,930.84,t)
 actors[0].visible=enter_a>.001 and leave_a<.999
 actors[1].visible=enter_b>.001 and leave_b<.999
 actors[0].position=Vector3(lerpf(.13,.41,enter_a-leave_a),.078,lerpf(-1.41,-.49,enter_a-leave_a))
 actors[0].rotation.y=.76+.54*first
 actors[1].position=Vector3(lerpf(1.49,1.35,enter_b-leave_b),.078,lerpf(-1.62,-.54,enter_b-leave_b))
 actors[1].rotation.y=-.72-.37*undo
 studio.run(t-925.)
