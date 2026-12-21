extends Node3D
var w
var studio
var room=[]
var labels=[]
var images=[]
var actors=[]
var mail
var post
var city
var courier
var beacon
var cinema
var dial
var flock=[]
var volume=[]
var edit
var lamp
var witness
var state={}
var fountain_office:Node3D
var mount_observation:Node3D
var gallery_trace: Node3D
var post_return: Node3D
var gallery_loan:Node3D
var borrowed_exhibits:Node3D
var gallery_park:Node3D
var gallery_checker:ShaderMaterial
var gallery_letter:Node3D
var bare_frames=[]
var fading_lamp: OmniLight3D
var post_lamp: OmniLight3D
var darkroom:Node3D
func prepare(world,st):
 w=world
 studio=st
 match w.level:
  5:gallery()
  6:
   var lead:=w.get_node_or_null("LeadMailbox037") as Node3D
   if lead:gallery_letter=_letter_to_mailbox(lead)
  10,11:air()
  18,19:clockwork()
  24:epilogue()
func perform(cam,t,id):
 match w.level:
  5:unwrite(cam,t)
  6:
   if t<300.5:
    var u=smoothstep(296.94,297.45,t)
    var c=cam.eye.position
    var dest=c-cam.eye.global_basis.z*4.
    cam.frame(Vector3(0,1.55,6.36).lerp(c,u),Vector3(0,1.54,5.).lerp(dest,u),48.+16*u)
  10,11:fly(cam,t)
  18,19:wind_up(cam,t,id)
  24:lake(cam,t)
 if w.level==6 and w.get_node("Decor").has_node("NightStory"):
  w.get_node("Decor/NightStory").mail_camera(cam,t)
func mailbox(x,z):
 post=w.part(self,Vector3(x,.66,z),Vector3(.15,1.32,.15),"76462d")
 mail=w.mailbox(x,z,0)
func gallery():
 gallery_park=preload("res://press/park0926.gd").new()
 add_child(gallery_park)
 gallery_park.install(w)
 for o in w.get_children():
  if o is Label3D:labels.append([o,o.position])
  elif o is MeshInstance3D and o.has_meta("caption"):images.append([o,o.position,o.rotation])
  elif o is MultiMeshInstance3D or o is MeshInstance3D or o.name=="BasinAssembly":room.append(o)
 for o in studio.get_children():
  if o is Node3D:actors.append([o,o.position])
 for i in 4:
  var s=1 if i%2 else -1
  if i<2:
   var a=studio.cast("cast914/Rabbit_Grey" if i==0 else "Characters_Sam",Vector3(s*5.25,.04,5.-3.95*i),1.46 if i==0 else 1.77,s*PI/2,"Idle_Holding" if i==0 else "Idle")
   actors.append([a,a.position])
  var b=studio.cast("stone_archway",Vector3(0,0,-9.6-i*2.15),6.2-i*.47)
  actors.append([b,b.position])
 fountain_office=preload("res://press/fountain_office1342.gd").new()
 add_child(fountain_office)
 fountain_office.install(w,studio)
 mount_observation=preload("res://press/mount_observation1019.gd").new()
 add_child(mount_observation)
 mount_observation.install(w,true)
 mailbox(4,-2)
 mount_observation.attach_strip(mail)
 _gallery_loan_and_letter()
 borrowed_exhibits=preload("res://press/gallery0915.gd").new()
 borrowed_exhibits.exhibit(self)
 var signboard=w.text3(Vector3(.0,4.55,-8.92),"LILLIAN   MOUNTWEAZEL",.007,"fff5df")
 signboard.layers=0
 labels.append([signboard,signboard.position])
 witness=w.text3(Vector3(4,2.77,-2.),"Лиллиан Маунтвайзел\n1942 — 1973",.004,"ffedc5")
 witness.layers=0
 post_lamp=w.light(Vector3(4,3.,-.3),"ffba65",2.5,5)
 w.env.fog_density=.016
 # Once the encyclopaedia drops the captions and portraits the corridor still
 # has material traces. Its surviving slabs lead to the last postal exhibit.
 gallery_trace=Node3D.new()
 add_child(gallery_trace)
 var a=Vector3(-1.75,-.14,6.6)
 var b=Vector3(4.,-.14,-2.1)
 var angle=atan2((b-a).x,(b-a).z)
 for j in 17:
  var center=a.lerp(b,float(j)/16.)
  for side in [-1,1]:
   if (j*17+side)%7==0 and j<12:continue
   var position=center+Vector3(side*.48,.018*sin(j*3.),0)
   var tile=w.part(gallery_trace,position,Vector3(.89,.18,.56),["635354","8b7770","715f51"][posmod(j*3+side,3)])
   tile.rotation.y=angle+.06*sin(j)
 fading_lamp=w.light(Vector3(3.81,3.43,-.4),"ffd098",0.,7.1)
 gallery_trace.hide()
 post_return=preload("res://press/post_return1116.gd").new()
 add_child(post_return)
 post_return.mount(w)
 darkroom=preload("res://press/claude/darkroom.gd").new()
 add_child(darkroom)
 darkroom.setup(w,studio)
func _gallery_loan_and_letter():
 gallery_loan=Node3D.new()
 add_child(gallery_loan)
 gallery_loan.position=Vector3(6.51,2.38,.05)
 gallery_loan.rotation.y=-PI/2
 var surround=w.part(gallery_loan,Vector3.ZERO,Vector3(1.05,1.05,.072),"684953")
 surround.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 # Two brackets run back through the edge of the gallery column.
 for y in [-.33,.33]:
  w.part(gallery_loan,Vector3(0,y,-.089),Vector3(.41,.069,.235),"6a5a55")
 var backing=w.part(gallery_loan,Vector3(0,0,.043),Vector3(.986,.98,.020),"b3a28b")
 var face:=MeshInstance3D.new()
 var square:=QuadMesh.new()
 square.size=Vector2(.885,.89)
 face.mesh=square
 gallery_checker=ShaderMaterial.new()
 gallery_checker.shader=preload("res://press/gallery0744/texture_loss.gdshader")
 gallery_checker.set_shader_parameter("canvas_art",preload("res://press/gallery0744/malevich.jpg"))
 face.material_override=gallery_checker
 gallery_loan.add_child(face)
 face.position.z=.055
 gallery_letter=_letter_to_mailbox(mail)

func _letter_to_mailbox(box:Node3D)->Node3D:
 var letter:=Node3D.new()
 box.add_child(letter)
 letter.position=Vector3(-.065,.248,.563)
 letter.rotation=Vector3(-.26,.036,-.104)
 w.part(letter,Vector3.ZERO,Vector3(.59,.444,.009),"c9b698")
 # The old brass handle supports the tucked edge. The spring tab grips
 # the front of the envelope, never the address or the metal serial.
 var clip=w.part(letter,Vector3(.192,-.203,.012),Vector3(.067,.043,.018),"77633d")
 clip.material_override.roughness=.73
 var paper:=MeshInstance3D.new()
 var leaf:=QuadMesh.new()
 leaf.size=Vector2(.582,.436)
 paper.mesh=leaf
 var ink:=StandardMaterial3D.new()
 ink.albedo_texture=preload("res://press/gallery0744/hogwarts.jpg")
 ink.roughness=.91
 ink.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 ink.emission_enabled=true
 ink.emission=Color("dfd0b1")
 ink.emission_energy_multiplier=.075
 paper.material_override=ink
 letter.add_child(paper)
 paper.position.z=.0056
 return letter

func unwrite(cam,t):
 borrowed_exhibits.sample(t)
 if gallery_loan:
  var vanish=smoothstep(277.35,279.03,t)
  gallery_loan.visible=vanish<.996
  gallery_loan.position=Vector3(6.51-2.1*vanish,2.38+1.75*vanish,.05+1.3*vanish)
  gallery_loan.rotation=Vector3(1.23*vanish,-PI/2+.87*vanish,.68*vanish)
  gallery_loan.scale=Vector3.ONE*maxf(.001,1.-vanish*vanish)
  gallery_checker.set_shader_parameter("error_pass",smoothstep(276.58,277.73,t))
 var u=smoothstep(282.2,287.25,t)
 for record in labels:
  record[0].visible=t<276.71+abs(record[1].z)*.12
 for i in images.size():
  var a=images[i]
  var f=smoothstep(277.35+i*.21,278.98+i*.21,t)
  a[0].visible=f<1
  a[0].position=a[1]+Vector3(-sign(a[1].x)*2.1,1.75,1.3)*f
  a[0].rotation=a[2]+Vector3(f*1.23,f*.87,f*.68)
  a[0].scale=Vector3.ONE*maxf(.001,1-f*f)
 for i in actors.size():
  var a=actors[i]
  var f=smoothstep(279.92+i*.124,281.1+i*.124,t)
  if a[0].has_meta("role") and a[0].get_meta("role") in ["worker","butterfly"] and a[1].x==0:continue
  a[0].position.y=a[1].y-f*8.
 for a in w.movers:
  if a[2]=="drop":a[0].visible=t<281.94
 studio.visible=t<281.6
 for i in room.size():
  var o=room[i]
  var f=smoothstep(281.6+i*.076,284.5+i*.076,t)
  o.position.y=-18.*f
  o.visible=f<.985
 w.env.fog_light_color=Color("c0def3").lerp(Color("281837"),u)
 w.env.fog_density=.016+.059*u
 w.env.background_energy_multiplier=1.-smoothstep(281.59,281.6,t)
 w.env.fog_sky_affect=.1+.9*u
 w.env.background_color=Color("221838")
 gallery_trace.visible=t>=281.6
 post_return.sample(t)
 fading_lamp.light_energy=2.84*smoothstep(281.6,282.7,t)
 w.env.ambient_light_energy=.42-.2*u
 gallery_park.sample(w,t)
 witness.visible=t>280.63 and t<283.75
 post.visible=true
 fountain_office.sample(t)
 mount_observation.sample(t,true)
 darkroom.sample(t)
 mount_observation.late_strip.hide()
 var red_hour:=smoothstep(286.6,287.4,t)*(1.-smoothstep(294.72,294.90,t))
 post_lamp.light_energy=lerpf(2.5,.12,red_hour)
 fading_lamp.light_energy*=1.-.93*red_hour
 post_return.visible=post_return.visible and t<296.3
 if not w.has_meta("day_sun"):w.set_meta("day_sun",w.sun.light_energy)
 w.sun.light_energy=float(w.get_meta("day_sun"))*(1.-.90*red_hour)
 var target=Vector3(4,1.55,-1.49)
 # The fountain and editorial bay share the same courtyard. Let the
 # already-audible water turn our head before the warm desk draws us in.
 if t>=254. and t<262.05:
  var open:=smoothstep(254.,256.2,t)
  var toward:=smoothstep(257.20,261.72,t)
  var entry_eye:Vector3=cam.eye.position
  var entry_aim:Vector3=entry_eye-cam.eye.global_basis.z*4.4
  var first:=Vector3(-3.78,1.76,4.14)
  var last:=Vector3(-4.20,2.1,3.7)
  var destination:=Vector3(-3.06,1.35,-.84)
  var fountain:=Vector3(-.32,1.12,.10)
  cam.frame(entry_eye.lerp(first.lerp(last,toward),open),entry_aim.lerp(fountain.lerp(destination,toward),open),lerpf(cam.eye.fov,62.,open),0.)
 if t>=262.05:
  var p
  var q
  if t<276.42:
   var a=smoothstep(262.05,276.42,t)
   p=Vector3(-4.2+6.6*a,2.1+.77*sin(PI*a),3.7+2.7*sin(a*PI))
   q=Vector3(-3.06,1.35,-.84).lerp(Vector3(5.3,2.4,-3.3),a)
   var inspect=smoothstep(262.05,263.83,t)*(1.-smoothstep(275.1,276.42,t))
   var turn=smoothstep(268.87,270.78,t)*(1.-smoothstep(271.60,273.18,t))
   var workshop_eye=Vector3(-4.06,1.80,1.95).lerp(Vector3(-3.74,1.62,1.09),smoothstep(263.2,267.7,t))
   var water_memory=preload("res://press/mount_observation1019.gd")
   workshop_eye=workshop_eye.lerp(water_memory.VIEW,turn)
   p=p.lerp(workshop_eye,inspect)
   q=q.lerp(Vector3(-3.00,1.28,-.85).lerp(water_memory.AIM,turn),inspect)
  else:
   var a=smoothstep(276.42,284.,t)
   var b=smoothstep(284.,294.5,t)
   var c=smoothstep(295.84,296.94,t)
   p=Vector3(2.4,2.1,3.7).lerp(Vector3(.3,2.42,5.45),a)
   p=p.lerp(Vector3(4.35,1.76,.18),b)+Vector3(-1.32*sin(b*PI),.17*sin(b*TAU),0)
   p=p.lerp(Vector3(4,1.55,-.53),c)
   q=Vector3(5.3,2.4,-3.3).lerp(target,smoothstep(276.42,281.2,t))
  cam.frame(p,q,62.-14*smoothstep(288.,296.8,t),.027*sin((t-262.05)*.52))

func air():
 if w.level==10:optical_bench()
 city=Node3D.new()
 add_child(city)
 var first=w.get_child_count()
 w.paris(true)
 w.box(0,-2,-60,310,1,285,"614351")
 w.flush()
 for o in w.get_children().slice(first):
  o.reparent(city,false)
 city.position.y=96
 city.visible=false
 state["fog"]=w.env.fog_density
 state["sun"]=w.sun.light_energy
 state["color"]=w.env.fog_light_color
 state["approach_ambient"]=w.env.ambient_light_energy
 var sky:=w.env.sky.sky_material as PanoramaSkyMaterial
 if sky:state["approach_sky"]=sky.energy_multiplier
 for i in 3:
  var wing=Sprite3D.new()
  city.add_child(wing)
  wing.texture=preload("res://art/carrier.png")
  wing.hframes=1
  wing.pixel_size=.0024
  wing.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  wing.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  flock.append(wing)
func optical_bench():
 # Preserve the exact historic carrier image, but at the scale of a bird
 # beside the apparatus rather than a billboard as tall as the room.
 var carrier:Sprite3D=w.sprite
 carrier.pixel_size=.69/carrier.texture.get_height()
 carrier.position.y=.025
 var bench:=Node3D.new()
 bench.name="OpticalBench942"
 add_child(bench)
 bench.position=Vector3(.28,1.22,.40)
 var optics=w.part(bench,Vector3(0,.026,0),Vector3(1.02,.051,.77),"574535")
 var carousel=preload("res://press/optics1342.gd").new()
 add_child(carousel)
 carousel.setup(w)
 state["real_carousel"]=carousel
 carousel.sample(0.)
 var tex:=preload("res://art/references916/neubronner-cameras.jpg")
 var width:=.79
 var height:=width*float(tex.get_height())/tex.get_width()
 var plate:MeshInstance3D=w.picture(tex,Vector3(.38,1.25,.714),Vector2(width,height))
 plate.rotation.x=-PI/2
 var back:MeshInstance3D=w.part(self,Vector3(.38,1.229,.714),Vector3(.82,.026,height+.026),"938371")
 plate.set_meta("caption","Камеры Нойброннера")
 var pool=w.light(Vector3(.19,2.4,1.26),"f1c894",0.,3.1)
 state["bench_lamp"]=pool

func fly(cam,t):
 var first=w.level==10
 var airborne=first and t>=451.14 and t<463.43
 city.visible=airborne
 w.env.fog_density=.013 if airborne else state.fog
 w.sun.light_energy=.78 if airborne else state.sun
 w.env.fog_light_color=Color("a6a4b8") if airborne else state.color
 # Adapt the outdoor exposure as the camera enters the covered blue gallery.
 # The photograph sky remains the original resource and fades only in energy.
 if first:
  var covered:=smoothstep(461.24,463.42,t) if airborne else 0.
  var sky:=w.env.sky.sky_material as PanoramaSkyMaterial
  if sky and state.has("approach_sky"):sky.energy_multiplier=lerpf(state.approach_sky,.24,covered)
  w.env.ambient_light_energy=lerpf(state.approach_ambient,.15,covered)
  if airborne:
   w.env.fog_light_color=Color("a6a4b8").lerp(Color("353457"),covered)
   w.env.fog_density=lerpf(.013,.029,covered)
   w.sun.light_energy=lerpf(.78,.28,covered)
 if first and t>=439.2 and t<451.14:
  var a=smoothstep(439.2,448.1,t)
  var b=smoothstep(448.6,451.18,t)
  w.messenger.position=Vector3(.32*sin(t*1.65),1.657+b*1.82,-b*3.65)
  w.flap(t,t>=450.58)
  cam.frame(Vector3(1.71-2.91*a,2.4-.58*a,3.8-a).lerp(Vector3(-.07,2.41,-2.62),b),w.messenger.position+Vector3.UP*.10,45.+b*29.,-.05*b)
 if first and state.has("bench_lamp"):
  state.real_carousel.sample(t)
  var accent:=smoothstep(471.81,474.6,t)*(1.-smoothstep(479.84,482.74,t))
  state.bench_lamp.light_energy=.24+.91*accent
  if t>=471.81 and t<482.74:
   var drift:=smoothstep(471.81,481.88,t)
   var lean:=smoothstep(472.12,474.37,t)*(1.-smoothstep(480.73,482.62,t))
   var demonstration:=smoothstep(474.65,476.32,t)*(1.-smoothstep(479.86,481.12,t))
   var p:=Vector3(-1.83,2.22,3.54).lerp(Vector3(.91,2.08,2.76),drift)
   var detail:=Vector3(-.25,1.96,2.23).lerp(Vector3(.46,2.08,2.13),demonstration)
   var target:=Vector3(.16,1.69,.42).lerp(Vector3(.34,1.39,.49).lerp(Vector3(.46,1.40,.75),demonstration*.75),lean)
   cam.frame(p.lerp(detail,lean),target,54.-11.*lean,.008*sin(lean*PI))
 if not airborne:return
 var u=clampf((t-451.14)/12.29,0,1) if first else clampf((t-490.91)/5.37,0,1)
 var x=-23.+24.*sin(u*3.4-.41)
 var p=Vector3(x,21.+17.*sin(u*PI*.88),-10.-80.*u)
 var target=p+Vector3(10*cos(u*3.4-.41),-21.-16.*smoothstep(.15,.64,u),-21.)
 if not first:
  p=Vector3(-25.+15.*u,44.-u*12,-37.-55.*u)
  target=p+Vector3(2.,-19.-16.*smoothstep(.13,.5,u),-20.+18.*u)
 # The lead bird dips across the lens; the next two bank away in sequence.
 # Arrival and exit both happen off the frame edge instead of at a visibility cut.
 for j in 3:
  var bird:Sprite3D=flock[j]
  var side:float=-1. if j==2 else 1.
  var arrive:=smoothstep(.025+.027*j,.16+.017*j,u)
  var evade:=smoothstep(.25+.032*j,.5+.033*j,u)
  var wing_y:=sin(t*3.+j)*.18
  var offset_x:=side*(2.03+.49*j+22.*(1.-arrive)+18.*evade)
  var offset_y:=.46+j*.61+wing_y
  if j==0:
   offset_x-=2.75*sin((arrive-evade)*PI*.5)
   offset_y-=1.01*(arrive-evade)
  else:
   offset_y+=1.83*evade
  bird.position=p+p.direction_to(target)*(5.+j*1.65)+Vector3(offset_x,offset_y,.3)
  bird.rotation.z=.12*sin(t*4.4+j)+side*.51*sin(PI*evade)
  bird.visible=first
 var arrival=0.
 if first:
  preload("res://press/flight_loft_threshold.gd").sample_on(city,t,true)
  arrival=smoothstep(461.40,463.43,t)
  var level_ray:=Vector3(-.710,.331,-.704).normalized()
  var old_ray:Vector3=(target-p).normalized()
  target=p+old_ray.slerp(level_ray,arrival)*20.
 var air_fov:float=lerpf(60.+sin(u*PI)*7.,69.,arrival)
 var bank:float=lerpf(.27*sin(u*TAU*1.5)+.055*sin(t*4.),0.,arrival)
 cam.frame(p+city.position,target+city.position,air_fov,bank)

func clockwork():
 for o in studio.get_children():
  if o.get_meta("role","")=="worker":
   edit=o
   o.position=Vector3(-.72,14.04,-10.28)
   o.rotation.y=-2.38
  if o.get_meta("role","")=="Desktop":o.visible=false
 # The axle remains fixed even when the pinion is pulled free.
 for i in 3:
  var gear=w.gears[i]
  var x=gear.position.x
  w.beam(Vector3(x,16.38,-11.91),Vector3(x,16.38,-10.48),.063,"d59a50")
  w.beam(Vector3(x,16.38,-11.86),Vector3(x,17.4,-11.86),.089,"533226")
  for j in 8:
   var theta=TAU*j/8.
   w.part(gear,Vector3(.44*cos(theta),.44*sin(theta),.103),Vector3(.04,.04,.026),"ffe4ae",true)
  var bolt=w.part(self,Vector3(x,16.38,-10.58),Vector3(.119,.119,.1),"7c4231",true)
  volume.append(bolt)
 w.beam(Vector3(-4.35,17.4,-11.86),Vector3(.37,17.4,-11.86),.16,"9e642f")
 for x in [-4.26,.27]:
  w.beam(Vector3(x,14.,-11.86),Vector3(x,21,-11.86),.22,"734024")
 w.flush()
 lamp=w.light(Vector3(-2.2,16.98,-10.22),"e9bb78",1.94,3.8)
 beacon=w.light(Vector3(2.94,15.87,-9.6),"ffd287",.1,4.2)
 state["day"]=w.env.ambient_light_color
 state["picture"]=studio.print_at("Clock.jpg",Vector3(-4.72,16.2,-9.51),1.24,PI/2)
 state["picture"].set_meta("caption","Panthéon   /   Kristine Riskær")
 state["chairlight"]=w.light(Vector3(-1.6,16.14,-8.7),"faac49",0.,3.2)
func wind_up(cam,t,id):
 var repair=smoothstep(766.2,775.78,t)
 # Reflected task light migrates across the faces; the whole room no longer flashes.
 var dark:=.22*smoothstep(766.2,768.08,t)*(1.-smoothstep(773.83,776.12,t))
 var glow=smoothstep(751.7,752.25,t)
 lamp.light_energy=glow*(.54+dark*.68)
 w.get_node("Relay").visible=t>=753.19 and t<765.68
 w.env.ambient_light_color=state.day.lerp(Color("5b66af"),dark)
 w.sun.light_energy=.24*(1.-dark)
 var lit=smoothstep(783.85,785.1,t)
 beacon.light_energy=.12+lit*.54
 var beat=maxf(.0,t-784.06)
 var ratchet=floor(beat)+smoothstep(.0,.11,fposmod(beat,1.))
 # Weight transfers into the restorer's feet as a pinion seats; he lets
 # the mechanism run and backs out along the open aisle rather than popping out.
 var seats:=smoothstep(772.06,773.12,t)
 var release:=smoothstep(773.15,775.34,t)
 var clear:=smoothstep(775.40,778.82,t)
 var arrive:=smoothstep(746.95,748.62,t)
 edit.visible=t>=746.95 and t<778.94
 edit.position=Vector3(-.69-.39*repair+.86*clear,14.04,-10.28+.32*(1.-arrive)+.38*release+.88*clear)
 edit.rotation=Vector3(-.07*sin(PI*repair)+.09*(seats-release),-2.38+.48*release+1.04*clear,.055*(seats-release))
 lamp.light_energy+=.54*(smoothstep(770.93,771.65,t)-smoothstep(775.42,776.10,t))
 for i in 3:
  var o=w.gears[i]
  var a=smoothstep(766.1+i*.7,767.33+i*.7,t)-smoothstep(771.13+i*1.11,772.7+i*1.11,t)
  o.position.z=-11.6+.79*a
  o.rotation.z=(.25+float(i))*a+(.196 if i==1 else 0.)+ratchet*(-.3927 if i!=1 else .3927)
  volume[i].position.z=o.position.z+.17
  for child in o.get_children():
   if not child is MeshInstance3D:continue
   var m=child.material_override
   if m:
    if not child.has_meta("gold"):child.set_meta("gold",m.albedo_color)
    m.albedo_color=Color("694034").lerp(child.get_meta("gold"),smoothstep(767.8+i*1.2,770.+i*1.2,t))
 state.chairlight.light_energy=2.*(smoothstep(786.72,788.24,t)-smoothstep(795.,797.,t)+smoothstep(829.24,830.8,t)-smoothstep(837.,841.,t))
 if id==444:
  var a=smoothstep(765.68,770.52,t)
  var b=smoothstep(770.52,776.1,t)
  var c=smoothstep(776.1,778.94,t)
  var p=Vector3(-.19,16.97,-7.2).lerp(Vector3(-3.05,16.65,-9.76),a).lerp(Vector3(-1.58,16.58,-9.92),b).lerp(Vector3(-.21,17.18,-8.22),c)
  var q=Vector3(-2.18,16.13,-11.61).lerp(Vector3(-3.36,16.37,-10.76),a).lerp(Vector3(-1.34,16.36,-11.49),b).lerp(Vector3(-2.11,16.09,-11.4),c)
  # Give the restorer and the pinion the same frame at the moment of contact.
  var witness:=smoothstep(770.72,772.22,t)*(1.-smoothstep(776.10,778.94,t))
  p=p.lerp(Vector3(-.69,16.22,-7.77),witness)
  q=q.lerp(Vector3(-1.37,15.46,-10.65),witness)
  cam.frame(p,q,58.+8*sin(PI*b)+5.*witness,.046*sin(b*TAU)*(1.-witness))
 if id in [459,461]:
  var a=smoothstep(778.94,783.75,t)
  var b=smoothstep(783.86,786.72,t)
  var p=Vector3(-.21,17.18,-8.22).lerp(Vector3(2.59,15.33,-9.12),a).lerp(Vector3(2.9,16.54,-8.31),b)
  var q=Vector3(-2.11,16.09,-11.4).lerp(Vector3(2.94,14.71,-10.98),a).lerp(Vector3(2.94,16.55,-11.12),b)
  cam.frame(p,q,58.-12.*a+26.*b)
 if id==465 and t<797.12:
  var a=smoothstep(786.72,797.18,t)
  var carry:=smoothstep(793.40,797.12,t)
  var glance_release:=smoothstep(786.72,790.80,t)
  var old_eye:=Vector3(2.90,16.54,-8.31).lerp(Vector3(.24-3.68*a,15.56+.42*sin(a*PI),-6.49),glance_release)
  var old_aim:=Vector3(2.94,16.55,-11.12).lerp(Vector3(-2,15.17,-9.1),glance_release)
  var old_fov:=lerpf(72.,54.-9.*sin(a*PI),glance_release)
  var authored:Array=preload("res://press/workshop_camera642.gd").shot(t)
  cam.frame(old_eye.lerp(authored[0],carry),old_aim.lerp(authored[1],carry),lerpf(old_fov,authored[2],carry),.012*sin(t*1.12)*carry)


func epilogue():
 w.sprite.hide()
 w.env.fog_density=.021
 w.env.fog_light_color=Color("da9080")
 w.sun.light_energy=.51
 w.env.ambient_light_color=Color("a7a5ed")
 w.env.ambient_light_energy=.42
 w.env.background_energy_multiplier=.86
 mailbox(3.43,4.27)
 # The same pond viewed from the bench. No cards in front of the lens.
 courier=studio.cast("Pigeon",Vector3(-2.35,.733,6.42),.43,-.68,"Idle")
 studio.cast("vine_corner",Vector3(-4.42,.02,6.51),.83,-.25)
 var gate=studio.cast("stone_archway",Vector3(-2.65,-.08,-5.27),4.74,.22)
 var backing=studio.cast("door_wood_rounded",Vector3(-2.65,0,-5.15),3.52,.22)
 studio.cast("vine_corner",Vector3(-4.23,1.1,-4.75),2.85,.22)
 # A clock face from the actual Paris mechanism and a small restorer.
 dial=studio.print_at("Clock.jpg",Vector3(-2.35,3.08,-3.86),1.22,.22)
 dial.mesh.size=Vector2(1.22,1.22)
 dial.material_override.albedo_texture=preload("res://art/clock_cut.png")
 dial.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 dial.set_meta("caption","Panthéon   /   Kristine Riskær")
 edit=studio.cast("worker",Vector3(-1.81,.05,-4.94),1.75,-1.55,"build")
 studio.cast("barrel_open",Vector3(-3.62,.01,-4.26),.8,.18)
 cinema=studio.print_at("cohl.jpg",Vector3(2.42,1.95,-4.25),2.72,-.29,8)
 cinema.set_meta("caption","Fantasmagorie   /   Émile Cohl")
 # Treat the film as an outdoor viewing cabinet, not a floating image.
 var cinema_size:Vector2=cinema.mesh.size
 var drawer:=Node3D.new()
 add_child(drawer)
 drawer.transform=cinema.transform
 var rear=w.part(drawer,Vector3(0,0,-.076),Vector3(cinema_size.x+.21,cinema_size.y+.23,.128),"46353f")
 rear.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 for s in [-1,1]:
  w.part(drawer,Vector3(s*(cinema_size.x*.5+.046),0,.017),Vector3(.09,cinema_size.y+.22,.15),"584250")
  w.part(drawer,Vector3(0,s*(cinema_size.y*.5+.054),.019),Vector3(cinema_size.x+.20,.104,.167),"63505a")
 var cowl=w.part(drawer,Vector3(0,cinema_size.y*.5+.19,.093),Vector3(cinema_size.x+.31,.085,.38),"4c414e")
 cowl.rotation.x=.095
 for i in [-1,1]:
  w.beam(Vector3(2.42+i*1.27,0,-4.39+i*.37),Vector3(2.42+i*1.27,3.,-4.39+i*.37),.088,"473030")
 w.beam(Vector3(1.,3.,-4.81),Vector3(3.84,3.,-3.98),.094,"473030")
 w.flush()
 beacon=w.light(Vector3(-2.1,2.64,-3.69),"ffab59",1.84,4.88)
 lamp=w.light(Vector3(2.14,1.67,-3.48),"688eff",1.,4.18)
 studio.cast("stone_archway",Vector3(7.46,-.08,2.19),4.4,-1.24)
 studio.cast("vine_corner",Vector3(6.56,.31,3.14),2.72,-1.1)
 studio.cast("flower_box",Vector3(4.21,.04,4.41),.61,-1.1)
 w.light(Vector3(3.54,2.32,5.64),"ffad60",1.83,4.1)
 w.light(Vector3(-2.74,2.5,6.69),"ffd290",1.1,4.8)
 state["deep"]=studio.cast("Tentacle",Vector3(-1.27,-3.95,.32),3.8,.45,"Idle")
func lake(cam,t):
 var u=smoothstep(998.84,1005.5,t)
 var lean=smoothstep(1005.,1010.37,t)
 var right=smoothstep(1012.83,1016.44,t)
 var turn=smoothstep(1017.64,1021.14,t)
 var closing=smoothstep(1021.14,1024.6,t)
 var deep=state.deep
 deep.position.y=-4.06+2.42*(smoothstep(1006.8,1009.64,t)-smoothstep(1009.64,1013.4,t))
 deep.rotation.z=.35*sin((t-1006.)*1.2)
 deep.visible=t>1006.8 and t<1013.5
 courier.rotation.y=-.68+.54*lean+.14*sin(t*2.32)
 beacon.light_energy=1.72+.35*smoothstep(1005.,1010.37,t)*(1.-smoothstep(1012.4,1016.44,t))
 lamp.light_energy=.77+.80*smoothstep(1012.83,1016.44,t)*(1.-smoothstep(1017.64,1021.14,t))+.12*sin(t*2.7)
 var p=Vector3(-4.53,1.82,8.56).lerp(Vector3(-3.12,1.34,7.84),u)
 var q=Vector3(-2.9,.87,6.14).lerp(Vector3(-2.39,.99,6.42),u)
 p=p.lerp(Vector3(-3.02,1.54,5.78),lean)
 q=q.lerp(Vector3(-2.5,2.45,-4.73),lean)
 var pan=smoothstep(1008.91,1012.07,t)
 q.x+=1.64*pan*(1.-right)
 p=p.lerp(Vector3(-1.54,1.48,5.81),right)
 q=q.lerp(Vector3(2.38,1.75,-4.23),right)
 p=p.lerp(Vector3(.24,1.64,6.13),turn)
 q=q.lerp(Vector3(3.43,1.52,4.27),turn)
 p=p.lerp(Vector3(.96,1.49,6.08),closing)
 cam.frame(p,q,61.-10.*u-18.*lean+7.*right+10.*turn,.012*sin(t*1.52))
