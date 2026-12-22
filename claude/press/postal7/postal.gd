extends Node3D
const HATOFUL=preload("res://press/postal7/hatoful.jpg")
const TELEGRAM=preload("res://press/postal7/telegram.png")
const FRAMES=[preload("res://press/postal7/ramsay2.png"),preload("res://press/postal7/ramsay3.png")]
var prop:MeshInstance3D
var light:OmniLight3D
var zone:int
var goose:MeshInstance3D
var duo:MeshInstance3D

func cutout(w:Node3D,tex:Texture2D,where:Vector3,dims:Vector2)->MeshInstance3D:
 var face:MeshInstance3D=w.picture(tex,where,dims)
 face.reparent(self,false)
 var m:StandardMaterial3D=face.material_override
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.alpha_scissor_threshold=.43
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.albedo_color=Color("dfd0b4")
 return face

func install(w:Node3D,id:int)->void:
 name="PostalCameos"
 zone=id
 w.add_child(self)
 match id:
  6:
   courier_docket(w)
   preload("res://press/postal7/radio_letter.gd").new().install(w)
   prop=w.picture(TELEGRAM,Vector3.ZERO,Vector2(.59,.48))
   prop.reparent(self,false)
   var m:StandardMaterial3D=prop.material_override
   m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
   m.alpha_scissor_threshold=.4
   m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
   m.albedo_color=Color("f1e7d2")
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
   hide()
  8:
   var hatch:Node3D=w.get_node("Dovecote742").panel
   var board:Node3D=w.part(hatch,Vector3(-.045,.187,.021),Vector3(.44,.248,.007),"725d53")
   board.rotation.z=.055
   prop=w.picture(HATOFUL,Vector3.ZERO,Vector2(.417,.231))
   prop.reparent(board,false)
   prop.position.z=.006
   prop.material_override.albedo_color=Color("cbbb9d")
   prop.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
   duo=cutout(w,preload("res://press/postal7/duo-peek.png"),Vector3(1.09,1.51,-.529),Vector2(.31,.245))
   duo.hide()
   goose=cutout(w,preload("res://press/postal7/goose-bottle.png"),Vector3(-1.07,1.419,-.45),Vector2(.39,.405))
   goose.rotation.y=.19
   goose.hide()
   preload("res://press/postal7/dovecote_refs.gd").new().install(w)
  15:
   position=Vector3(-4.75,2.50,9.20)
   rotation.y=PI*.83
   var back:Node3D=w.part(self,Vector3(0.,-.25,-.13),Vector3(1.02,.08,.53),"634e43")
   back.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
   var shell:Node3D=w.part(self,Vector3(0.,.03,-.104),Vector3(.92,.56,.47),"252228")
   shell.material_override.albedo_texture=preload("res://press/bakelite.png")
   w.part(self,Vector3(0.,.03,.139),Vector3(.848,.489,.048),"18171b")
   for k in 5:w.part(self,Vector3(.355,.142-.055*k,.170),Vector3(.078,.013,.008),"433348")
   w.part(self,Vector3(.354,-.153,.171),Vector3(.026,.02,.014),"774228")
   prop=w.picture(FRAMES[0],Vector3.ZERO,Vector2(.631,.383))
   prop.reparent(self,false)
   prop.position=Vector3(-.082,.031,.167)
   var m:ShaderMaterial=ShaderMaterial.new()
   m.shader=preload("res://press/postal7/telly.gdshader")
   m.set_shader_parameter("picture",FRAMES[0])
   prop.material_override=m
   light=w.light(position+Vector3(.22,.015,-.29),"8aabd8",0.,1.40)

func seek(t:float)->void:
 if zone==6:
  get_parent().get_node("PostalRadioBird").sample(t)
  var flight:=smoothstep(333.2,336.26,t)
  visible=flight>.001 and flight<.999
  var p:=Vector3(1.70,4.27,-4.40).lerp(Vector3(7.85,4.76,-.81),flight)
  prop.position=p+Vector3.UP*.43*sin(flight*PI)
  prop.rotation.z=.27*sin(TAU*flight)
  prop.scale=Vector3.ONE*maxf(.001,smoothstep(.00,.09,flight)*(1.-smoothstep(.85,1.,flight)))
 elif zone==8:
  get_parent().get_node("DovecoteRefs").seek(t)
  var peek:=smoothstep(367.40,368.28,t)*(1.-smoothstep(369.10,369.62,t))
  duo.visible=peek>.012
  duo.position.y=1.315+.121*peek
  duo.rotation.z=-.09*(1.-peek)+.035*sin(t*4.2)
  var dash:=smoothstep(373.75,376.65,t)
  goose.visible=t>=373.75 and t<376.65
  goose.position=Vector3(-.22-1.54*dash,1.422-.60*smoothstep(.78,1.,dash)+.029*absf(sin(dash*13.)), -.69+.42*dash)
  goose.rotation.z=-.13*sin(PI*dash)+.044*sin(24.*dash)
 elif zone==15:
  var on:=smoothstep(652.8,653.24,t)*(1.-smoothstep(658.84,659.30,t))
  var m:ShaderMaterial=prop.material_override
  m.set_shader_parameter("picture",FRAMES[1] if t>=656.8 else FRAMES[0])
  m.set_shader_parameter("signal",on)
  m.set_shader_parameter("clock",t)
  light.light_energy=.34*on

func courier_docket(w:Node3D)->void:
 var panel=Node3D.new()
 panel.name="CargoDocket"
 add_child(panel)
 panel.position=Vector3(5.62,2.13,-4.15)
 panel.rotation.y=-.54
 w.part(panel,Vector3(0.,-.18,-.087),Vector3(1.35,.91,.16),"4e4549")
 w.part(panel,Vector3(0.,-.18,.001),Vector3(1.283,.756,.025),"ad9880")
 for x in [-.50,.50]:
  w.part(panel,Vector3(x,-1.24,-.105),Vector3(.070,1.74,.085),"655844")
 var docket:MeshInstance3D=w.picture(preload("res://press/postal7/cargo-kjp.jpg"),Vector3.ZERO,Vector2(1.24,.704))
 docket.reparent(panel,false)
 docket.position=Vector3(0.,-.18,.016)
 docket.material_override.albedo_color=Color("dfd3bf")

func install_cart(w:Node3D,cart:Node3D)->void:
 name="RatatouilleCards"
 cart.add_child(self)
 # True film stills mounted as two small service cards on the cart;
 # no changes to the existing cook, dish or trolley motion.
 position=Vector3(-.06,.53,.239)
 rotation.y=-.085
 cookbook_card(w,preload("res://press/postal7/pixar-remy.jpg"),Vector3(-.215,.023,0.),Vector2(.227,.225),.08)
 cookbook_card(w,preload("res://press/postal7/pixar-linguini.jpg"),Vector3(.083,.012,-.014),Vector2(.304,.203),-.045)

func cookbook_card(w:Node3D,tex:Texture2D,p:Vector3,dim:Vector2,tilt:float)->void:
 var board:Node3D=w.part(self,p,Vector3(dim.x+.025,dim.y+.023,.025),"bf9b74")
 board.rotation.z=tilt
 var picture:MeshInstance3D=w.picture(tex,Vector3.ZERO,dim)
 picture.reparent(board,false)
 picture.position.z=.016
 picture.material_override.albedo_color=Color("d8b792")

func attach_certificate(w:Node3D,clipboard:Node3D)->void:
 var mount=Node3D.new()
 mount.name="MinistryCertificate"
 clipboard.add_child(mount)
 mount.position=Vector3(.026,-.074,.020)
 mount.rotation.z=.034
 var wood:MeshInstance3D=w.part(mount,Vector3.ZERO,Vector3(.39,.405,.016),"574540")
 wood.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 var award:MeshInstance3D=w.picture(preload("res://press/postal7/arstotzka-sufficience.png"),Vector3.ZERO,Vector2(.365,.375))
 award.reparent(mount,false)
 award.position=Vector3(0.,.00,.009)
 award.material_override.albedo_color=Color("dfbb8a")
 award.material_override.emission_enabled=true
 award.material_override.emission_texture=award.material_override.albedo_texture
 award.material_override.emission=Color("dfbb8a")
 award.material_override.emission_energy_multiplier=.45
 award.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 var card:MeshInstance3D=w.picture(preload("res://press/postal7/arstotzka-vaccine-header.png"),Vector3.ZERO,Vector2(.172,.078))
 card.reparent(mount,false)
 card.position=Vector3(.092,-.129,.012)
 card.rotation.z=.06
 card.material_override.albedo_color=Color("d4b989")
 card.material_override.emission_enabled=true
 card.material_override.emission_texture=card.material_override.albedo_texture
 card.material_override.emission=Color("d4b989")
 card.material_override.emission_energy_multiplier=.35
 card.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
