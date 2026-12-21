extends RefCounted
# Framed architectural print anchored to the outside of the ascending ramp.
const PLATE=Vector3(-2.51,7.83,-5.75)
const DRUM_DIAL=Vector3(-6.60,17.,0.)

static func install_dial(loc:Node3D)->void:
 var clock:=preload("res://press/clock_octagon.gd").new()
 clock.build(loc,false)
 clock.name="TowerRegulator"
 clock.position=DRUM_DIAL
 clock.rotation.y=PI/2.
 clock.scale=Vector3.ONE*2.35
 var stone:=clock.look(preload("res://art/surface914/stone.jpg"),"857283",.93,0.)
 for z in [-2.30,2.30]:
  for y in [15.52,18.48]:
   clock.block(loc,Vector3(-7.20,y,z),Vector3(1.13,.37,.45),stone)
 # The casing is mortised into the existing drum. A fixed lamp beside it
 # brings out the same face and hand silhouette seen in the next room.
 var mount:=OmniLight3D.new()
 mount.position=Vector3(-1.88,19.1,1.9)
 mount.light_color=Color("f7cfa9")
 mount.light_energy=2.2
 mount.omni_range=10.4
 mount.omni_attenuation=1.55
 loc.add_child(mount)

static func sample_dial(loc:Node3D,t:float)->void:
 var clock:=loc.get_node("TowerRegulator")
 # Do not play a second recording for the same mechanism.
 if t<783.75:clock.sample(0.)
 else:clock.sample(maxf(t,787.20))

static func dial_lens(t:float,fov:float)->float:
 return lerpf(fov,67.,smoothstep(731.55,734.88,t))

static func install(g:Node,loc:Node3D)->void:
 if loc.has_node("PantheonLanding912"):return
 var mount:=Node3D.new()
 mount.name="PantheonLanding912"
 loc.add_child(mount)
 mount.position=PLATE
 mount.rotation.y=.40
 g.box(mount,0,0,-.045,1.46,1.70,.14,"493a42","old_wood_floor")
 for i in [-1,1]:
  g.box(mount,i*.69,0,.052,.09,1.69,.062,"72614f","old_wood_floor")
  g.box(mount,0,i*.81,.050,1.4,.087,.07,"72614f","old_wood_floor")
  # Deep brackets reach the masonry instead of standing on thin air.
  g.box(mount,i*.45,-.57,-.72,.10,.12,1.52,"403544","old_wood_floor")
  g.box(mount,i*.45,-.34,-1.45,.21,.65,.16,"55475a","old_wood_floor")
 var tex:=preload("res://art/Pantheon.png")
 var print_mat:=StandardMaterial3D.new()
 print_mat.albedo_texture=tex
 print_mat.albedo_color=Color("dfd0b6")
 print_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 g.panel(mount,Vector3(0,0,.043),1.27,1.55,print_mat)
 g.box(mount,0,.98,.194,.41,.09,.16,"564c4a")
 g.box(mount,0,.91,.046,.102,.11,.29,"44353f")
 var lamp:OmniLight3D=g.glow(mount,Vector3(0,.82,.37),"edc791",.62,2.25)
 lamp.omni_attenuation=1.8

static func compose(t:float,pos:Vector3,aim:Vector3)->Vector3:
 var weight:=smoothstep(716.4,719.5,t)*(1.-smoothstep(721.2,724.15,t))
 var guide:=aim.lerp(PLATE,weight*.98)
 # Follow the outer spiral and let the eye climb to the real regulator,
 # rather than jumping from a side railing to a shot of a different dial.
 var rise:=smoothstep(730.85,734.82,t)
 return guide.lerp(DRUM_DIAL+Vector3(.80,.06,0.),rise)
