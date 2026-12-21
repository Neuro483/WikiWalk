extends Node3D
var window_lamp:OmniLight3D
var work_key:SpotLight3D
var desk_lamp:OmniLight3D
var task_diffuser:StandardMaterial3D
var contact_emulsion:StandardMaterial3D
var carriage:Node3D
var sheet:Node3D
var print_stack:Node3D
var field_print:Node3D
var keys:Array[MeshInstance3D]=[]
var editor:Node3D
var worker_anim:AnimationPlayer
var bay_collisions:Array[CollisionShape3D]=[]

func install(w,studio):
 position=Vector3(-3.13,.02,-.92)
 rotation.y=-.12
 var plank=preload("res://press/old_wood_floor.png")
 _build_archive_bay(w)
 var top=w.part(self,Vector3(0,.866,.02),Vector3(1.59,.094,.79),"595d5a")
 top.material_override.albedo_texture=plank
 for x in [-.66,.66]:
  for z in [-.27,.28]:
   var leg=w.part(self,Vector3(x,.46,z),Vector3(.088,.77,.092),"555951")
   leg.material_override.albedo_texture=plank
 w.part(self,Vector3(0,.775,.375),Vector3(1.49,.12,.08),"3f4745")
 studio.cast("Stool",position+Vector3(.05,.085,-.77),.44,-.12).reparent(self)
 editor=studio.cast("worker",position+Vector3(-.25,.25,-.61),1.69,0.12,"idle")
 editor.reparent(self)
 var clips=editor.find_children("*","AnimationPlayer",true,false)
 if not clips.is_empty():worker_anim=clips[0]
 var case=w.part(self,Vector3(.12,.98,.15),Vector3(.60,.17,.43),"443733")
 case.material_override.albedo_texture=preload("res://press/bakelite.png")
 w.part(self,Vector3(.12,1.10,-.035),Vector3(.61,.14,.12),"4c4640")
 for row in 3:
  for col in 8:
   keys.append(w.part(self,Vector3(-.103+col*.062,1.073,.115+row*.057),Vector3(.044,.018,.036),"a49b89"))
 carriage=Node3D.new()
 add_child(carriage)
 carriage.position=Vector3(.12,1.19,-.03)
 w.part(carriage,Vector3.ZERO,Vector3(.52,.037,.065),"323033")
 sheet=Node3D.new()
 carriage.add_child(sheet)
 var paper=w.part(sheet,Vector3(0,.108,-.025),Vector3(.33,.247,.008),"e7dac0")
 paper.rotation.x=-.19
 for row in 7:
  var ink=w.part(sheet,Vector3(-.025,.024+.025*row,-.014+.0055*row),Vector3(.12+.07*absf(sin(row*5.7)),.006,.002),"76695b")
  ink.rotation.x=-.19
 print_stack=Node3D.new()
 add_child(print_stack)
 var card:MeshInstance3D=w.part(print_stack,Vector3(-.27,.949,.18),Vector3(.257,.011,.21),"d8c8a9")
 var plane=PlaneMesh.new()
 plane.size=Vector2(.229,.171)
 var pl=MeshInstance3D.new()
 pl.mesh=plane
 var pm=StandardMaterial3D.new()
 pm.albedo_texture=preload("res://press/photo7.jpg")
 pm.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 pl.material_override=pm
 card.add_child(pl)
 pl.position.y=.008
 var lamp=w.light(to_global(Vector3(-.59,1.52,.42)),"e8e1c4",0.,3.25)
 desk_lamp=lamp
 _build_task_light(w)
 _build_field_print(w)
 studio.cast("Bottle_1",to_global(Vector3(.63,.91,-.06)),.29,.40).reparent(self)
 window_lamp=w.light(Vector3(.9,3.8,1.68),"9dbbd9",0.,6.2)
 hide()

func _archive_panel(w,at:Vector3,extent:Vector3,tint:String,texture:Texture2D,collide:bool=false)->MeshInstance3D:
 var face:MeshInstance3D=w.part(self,at,extent,tint)
 var surface:StandardMaterial3D=face.material_override
 surface.albedo_texture=texture
 surface.uv1_triplanar=true
 surface.uv1_world_triplanar=true
 surface.uv1_scale=Vector3.ONE*1.6
 surface.roughness=.81
 if collide:
  var body:=StaticBody3D.new()
  add_child(body)
  body.position=at
  var c:=CollisionShape3D.new()
  var b:=BoxShape3D.new()
  b.size=extent
  c.shape=b
  c.disabled=true
  body.add_child(c)
  bay_collisions.append(c)
 return face

func _build_archive_bay(w)->void:
 var tile:=preload("res://press/stone_floor.png")
 var frame:=preload("res://press/bakelite.png")
 # A former arch service bay, open to the courtyard. It stands behind
 # the seated editor and leaves the turn to the fountain and arch clear.
 _archive_panel(w,Vector3(-.12,.031,-.23),Vector3(2.39,.068,2.24),"545d5f",tile)
 _archive_panel(w,Vector3(-.12,.429,-1.23),Vector3(1.95,.86,.107),"666d69",tile,true)
 _archive_panel(w,Vector3(-1.04,.45,-.75),Vector3(.084,.9,.95),"68706d",tile,true)
 for x in [-1.04,-.43,.17,.81]:
  _archive_panel(w,Vector3(x,1.52,-1.23),Vector3(.058,1.38,.096),"67716f",frame)
 for y in [.88,1.34,2.20]:
  _archive_panel(w,Vector3(-.12,y,-1.23),Vector3(1.95,.049,.097),"70817b",frame)
 for j in 11:
  var v:=_archive_panel(w,Vector3(-.115,1.40+j*.061,-1.265),Vector3(1.84,.045,.086),"77807d",frame)
  v.rotation.x=-.40
 _archive_panel(w,Vector3(-.12,2.24,-.87),Vector3(1.98,.067,.78),"626d67",frame)
 _archive_panel(w,Vector3(-1.04,1.53,-.42),Vector3(.069,1.18,.069),"64746d",frame)

func _build_task_light(w)->void:
 var base=w.part(self,Vector3(-.62,.936,-.18),Vector3(.34,.051,.23),"484a4b")
 base.material_override.albedo_texture=preload("res://press/bakelite.png")
 w.part(self,Vector3(-.72,1.25,-.18),Vector3(.038,.62,.045),"777e7a")
 var arm=w.part(self,Vector3(-.51,1.58,-.07),Vector3(.46,.036,.038),"767874")
 arm.rotation.y=-.44
 var hood=w.part(self,Vector3(-.31,1.58,.022),Vector3(.51,.095,.193),"6f776e")
 hood.material_override.albedo_texture=preload("res://press/bakelite.png")
 var light_plate=w.part(self,Vector3(-.31,1.529,.023),Vector3(.43,.013,.117),"c5d5cd")
 var glow:StandardMaterial3D=light_plate.material_override
 task_diffuser=glow
 glow.emission_enabled=true
 glow.emission=Color("abbfb6")
 glow.emission_energy_multiplier=.42
 work_key=SpotLight3D.new()
 add_child(work_key)
 work_key.position=Vector3(-.31,1.509,.026)
 work_key.look_at(to_global(Vector3(-.05,.90,.17)))
 work_key.spot_range=1.75
 work_key.spot_angle=40.
 work_key.spot_attenuation=1.30
 work_key.light_color=Color("c9e6ef")
 work_key.light_energy=0.
 
func _build_field_print(w)->void:
 # Prop only: the source is a still from this project's own courtyard,
 # at the earlier matching fountain pose (03:21.91), not an archive scan.
 field_print=Node3D.new()
 field_print.name="FountainProofProp"
 add_child(field_print)
 field_print.position=Vector3(.44,.917,.247)
 var backing=w.part(field_print,Vector3(0,.189,0),Vector3(.49,.378,.014),"a89d83")
 backing.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 var stock=w.part(field_print,Vector3(0,.189,.010),Vector3(.471,.361,.009),"ddd8c9")
 stock.material_override.roughness=.91
 var leaf:=MeshInstance3D.new()
 var square:=QuadMesh.new()
 square.size=Vector2(.418,.322)
 leaf.mesh=square
 var proof:=StandardMaterial3D.new()
 proof.albedo_texture=preload("res://press/mount_fountain_diegetic.jpg")
 proof.albedo_color=Color("dfdcd0")
 proof.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 proof.roughness=.79
 proof.emission_enabled=true
 proof.emission=Color("cbc5b6")
 proof.emission_energy_multiplier=.10
 contact_emulsion=proof
 proof.emission_texture=proof.albedo_texture
 leaf.material_override=proof
 field_print.add_child(leaf)
 leaf.position=Vector3(0,.189,.016)
 var clip:MeshInstance3D=w.part(field_print,Vector3(-.174,.350,.022),Vector3(.065,.037,.019),"626968")
 clip.rotation.z=.12

func accumulated(t:float,a:float,b:float)->float:
 var u=clampf((t-a)/(b-a),0.,1.)
 return (b-a)*u*u*u*(1.-.5*u)+maxf(0.,t-b)

func sample(t:float):
 visible=t>=237.0 and t<281.60
 for panel in bay_collisions:
  if panel.disabled==visible:panel.set_deferred("disabled",not visible)
 var work=smoothstep(263.,264.16,t)*(1.-smoothstep(269.16,270.13,t))
 var resume=smoothstep(272.,272.5,t)*(1.-smoothstep(275.6,276.20,t))
 var active=maxf(work,resume)
 var glance=smoothstep(268.86,270.72,t)*(1.-smoothstep(272.10,273.10,t))
 var delivery=smoothstep(273.73,276.0,t)
 editor.rotation.y=lerpf(.10,1.12,glance)
 if worker_anim and worker_anim.has_animation("build"):
  if worker_anim.current_animation!="build":worker_anim.play("build")
  var phase=.23*(t-258.0)+.77*(accumulated(t,263.,264.16)-accumulated(t,269.16,270.13)+accumulated(t,272.,272.5)-accumulated(t,275.6,276.20))
  worker_anim.seek(fposmod(phase,worker_anim.get_animation("build").length),true)
 carriage.position.x=.12+(.12-fposmod(maxf(0.,t-262.05)*.055,.24))*active
 sheet.position.y=.015+.057*smoothstep(263.,268.5,t)+.064*smoothstep(273.,276.16,t)
 for i in keys.size():
  keys[i].position.y=1.073-.012*active*pow(maxf(0.,sin(t*15.+i*2.7)),10.)
 var reading:=smoothstep(266.34,267.87,t)*(1.-smoothstep(270.46,272.31,t))
 field_print.position=Vector3(.49,.917,.245)+Vector3(-.13,.0,.075)*reading
 field_print.rotation=Vector3(-1.04+.83*reading,.07-.24*reading,-.115)
 print_stack.position.x=.10*(1.-delivery)
 print_stack.position.y=.14*sin(PI*delivery)
 print_stack.position.z=.29*(1.-delivery)
 var envelope:=smoothstep(255.2,263.,t)*(1.-smoothstep(278.8,281.6,t))
 var lamp_ready:=smoothstep(259.15,263.35,t)
 desk_lamp.light_color=Color("f2deb1").lerp(Color("aec1e2"),lamp_ready)
 desk_lamp.light_energy=.22*envelope
 work_key.light_energy=(.76+1.49*lamp_ready)*envelope
 task_diffuser.emission_energy_multiplier=.14+.46*lamp_ready
 window_lamp.light_energy=.54*envelope+1.07*glance
 contact_emulsion.emission_energy_multiplier=.10+.22*reading
