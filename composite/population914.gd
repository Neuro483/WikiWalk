extends Node3D
## Secondary authored actions. Time sampling, not frame-dependent tweens: scrubbing is safe.
const ROOT := "cast914/"
var room: int
var decor: Node3D
var world: Node3D
var actor: Node3D
var first_player: AnimationPlayer
var bird_rig: Skeleton3D
var wing_l := -1
var wing_r := -1
var wing_pose_l := Quaternion.IDENTITY
var wing_pose_r := Quaternion.IDENTITY
var archivist: Sprite3D
var pages: Node3D
var sprite_frames: Array[Texture2D] = []
var signal_lamp: OmniLight3D
var held_lantern: Node3D
var counter_actor:Node3D
var counter_player:AnimationPlayer
var self_delivery:Node3D

var lantern_rig: Skeleton3D
var lantern_hand := -1

func prepare(set_art: Node3D, set_world: Node3D, id: int) -> void:
	room = id
	world = set_world
	decor = set_art
	match id:
		7:
			# Narrow verge, separated from both the red car and the automatic camera.
			actor = _cast("Characters_Shaun", Vector3(-3.73,.039,1.04),1.69,PI)
			# One small dispatch bench on the verge. Paper and leather carry the
			# same parcel motif as the film moves from roads to aerial delivery.
			var tray := Node3D.new()
			tray.name="PostalSortingBench"
			add_child(tray)
			tray.position=Vector3(-2.76,.016,-2.62)
			tray.rotation.y=.15
			world.part(tray,Vector3(0,.82,0),Vector3(1.14,.135,.63),"41525b")
			world.part(tray,Vector3(0,.89,-.21),Vector3(1.14,.14,.075),"5b4b42")
			for x in [-.42,.42]:
				for z in [-.18,.18]:
					world.part(tray,Vector3(x,.41,z),Vector3(.09,.82,.086),"584c41")
			for i in 3:
				var parcel:MeshInstance3D=world.part(tray,Vector3(-.25+i*.27,.901+i*.009,-.018),Vector3(.22,.047+i*.018,.30),"c8b58c")
				parcel.rotation.y=-.12+i*.11
				world.part(parcel,Vector3(.032,.026+i*.009,.046),Vector3(.095,.003,.055),"dcd4b9")
				world.part(parcel,Vector3(-.057,.026+i*.009,-.069),Vector3(.027,.004,.27),"775a4e")
			# The same courier appears at the far side of the dispatch bench
			# for a one-time self-addressed handoff, not another looped crowd.
			counter_actor=_cast("Characters_Shaun",Vector3(-2.01,.04,-3.04),1.69,-1.02)
			counter_player=_player(counter_actor)
			self_delivery=Node3D.new()
			add_child(self_delivery)
			var box:MeshInstance3D=world.part(self_delivery,Vector3.ZERO,Vector3(.30,.19,.24),"b19972")
			box.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
			world.part(self_delivery,Vector3(-.046,.097,0.),Vector3(.028,.004,.227),"6a5770")
			world.part(self_delivery,Vector3(.046,.098,.019),Vector3(.15,.005,.089),"e2ceb3")
			self_delivery.hide()

		9:
			# A cook performs next to the recipe counter, without hiding the portrait or pigeon.
			actor = _cast("Panda", Vector3(3.48,.034,2.25),1.48,-2.16)
			var worktop: Node3D=decor.cast("Workbench_Drawers",Vector3(2.73,.03,1.56),.93,.36)
			worktop.reparent(self)
			var plate: Node3D=decor.cast("Table_Plate",Vector3(2.64,.962,1.52),.06,.36)
			plate.reparent(self)
			var bowl: Node3D=decor.cast("Mug",Vector3(3.09,.962,1.49),.22,.11)
			bowl.reparent(self)
		15:
			# A cinema worker looks back as the dog alerts, then heads towards the screen.
			actor = _cast("Characters_Henry", Vector3(4.48,.047,6.91),1.73,2.6)
		16:
			# The turning light discloses a person and, behind them, the secondary gallery.
			actor = _cast("Characters_Anne", Vector3(1.48,.044,-3.3),1.66,PI)
			signal_lamp = world.light(Vector3(1.55,1.45,-3.08),"e2ab6a",.18,2.65)
			held_lantern=decor.cast("Lantern_Wall",Vector3(1.55,1.0,-3.08),.28,.6)
			held_lantern.reparent(self)
			var rigs:=actor.find_children("*","Skeleton3D",true,false)
			if not rigs.is_empty():
				lantern_rig=rigs[0] as Skeleton3D
				lantern_hand=lantern_rig.find_bone("Middle1.L")
		21:
			# An original Dink sprite is a two-dimensional archivist in this three-dimensional index.
			archivist=Sprite3D.new()
			archivist.name="PaperArchivist"
			archivist.pixel_size=.011
			archivist.centered=true
			archivist.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
			archivist.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			archivist.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
			archivist.shaded=true
			add_child(archivist)
			for i in range(1,11):
				sprite_frames.append(load("res://art/cast914/c09w3-%02d.png"%i) as Texture2D)
			archivist.texture=sprite_frames[0]
			pages=decor.cast("Scroll_1",Vector3(-1.78,1.1,-.97),.2,.4)
			pages.reparent(self)
		24:
			# A real released-game bird answers the flutter at the bank and leaves above it.
			actor = _cast("bird", Vector3(-1.90,.045,5.45),.33,-.64)
			var rigs := actor.find_children("*","Skeleton3D",true,false)
			if not rigs.is_empty():bird_rig=rigs[0] as Skeleton3D
			if bird_rig:
				wing_l=bird_rig.find_bone("wing_root.L")
				wing_r=bird_rig.find_bone("wing_root.R")
				if wing_l>=0:wing_pose_l=bird_rig.get_bone_pose_rotation(wing_l)
				if wing_r>=0:wing_pose_r=bird_rig.get_bone_pose_rotation(wing_r)
	if actor:
		first_player=_player(actor)

func _cast(key: String,p: Vector3,h: float,yaw: float) -> Node3D:
	var o: Node3D=decor.cast(ROOT+key,p,h,yaw)
	# Models from action games include accessory meshes. These characters are not armed.
	for n in o.find_children("*","MeshInstance3D",true,false):
		var path := str(o.get_path_to(n)).to_lower()
		if "weapon" in path or "knife" in path or "doubleaxe" in path:
			n.hide()
	o.reparent(self)
	return o

func _player(o: Node3D) -> AnimationPlayer:
	var ps := o.find_children("*","AnimationPlayer",true,false)
	if ps.is_empty():
		return null
	var player := ps[0] as AnimationPlayer
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	return player

func _clip(p: AnimationPlayer, wanted: StringName, seconds: float,loop:=true) -> void:
	if not p or not p.has_animation(wanted):
		return
	if p.assigned_animation!=wanted:
		p.play(wanted)
		p.pause()
	var length := maxf(.01,p.get_animation(wanted).length)
	p.seek(fposmod(seconds,length) if loop else clampf(seconds,0.,length-.002),true)

func _transit(u:float)->bool:
	return u>.005 and u<.995

func sample(t: float) -> void:
	match room:
		7:
			var start := 347.28
			var stop := 351.52
			var go := smoothstep(start,stop,t)
			var greet := t>=351.62 and t<352.82
			actor.position=Vector3(-3.73+.16*sin(PI*go),.039,1.04-3.54*go)
			actor.rotation.y=lerp_angle(PI,.82,smoothstep(351.43,352.08,t))
			var handoff:=smoothstep(351.38,352.1,t)
			var stock:=Vector3(-3.00,1.04,-2.62)
			var hand:=actor.position+actor.basis.z.normalized()*.36+Vector3(0.,1.02+.027*sin((t-start)*13.),0.)
			self_delivery.visible=t>=347.05
			self_delivery.position=hand.lerp(stock,handoff)
			self_delivery.rotation.y=lerp_angle(actor.rotation.y,.15,handoff)
			if t>=352.02 and t<353.35:
				_clip(counter_player,&"Wave",t-352.02,false)
			else:_clip(counter_player,&"Idle",t)

			if greet:
				_clip(first_player,&"Wave",t-351.62,false)
			elif t>=start and t<stop:
				_clip(first_player,&"Walk",(t-start)*1.02)
			else:
				_clip(first_player,&"Idle",t)
		9:
			var work := t>=422.1 and t<427.2
			actor.rotation.y=-2.14+.27*smoothstep(427.2,429.0,t)
			if work:
				var action:=t-422.1
				if action<.5:_clip(first_player,&"Assembly_Start",action,false)
				elif action<4.64:
					# Godot's glTF importer may strip "_Loop" when enabling loop mode.
					var cycle:=&"Assembly_Loop" if first_player and first_player.has_animation(&"Assembly_Loop") else &"Assembly"
					_clip(first_player,cycle,(action-.5)*.81)
				else:_clip(first_player,&"Assembly_End",action-4.64,false)
			else:
				_clip(first_player,&"Idle",(t-421.61)*.93)
		15:
			var first := smoothstep(632.75,635.25,t)
			var to_aisle := smoothstep(645.6,648.2,t)
			var approach := smoothstep(648.1,658.2,t)
			var ready := smoothstep(671.65,674.69,t)
			# Right-hand aisle beyond the row ends leads to the service cart.
			# Finish on the cart handle's exact position before CinemaEnvironment takes over.
			var curb:=Vector3(4.17,.047,5.48)
			var staging:=Vector3(4.17,.047,-3.98)
			var grip:=Vector3(2.94,.025,-3.17)+Vector3(1.04,-.005,-.37).rotated(Vector3.UP,.12)
			actor.position=Vector3(4.48+.18*sin(first*PI),.047,6.91-first*1.43)
			actor.position=actor.position.lerp(curb,to_aisle).lerp(staging,approach).lerp(grip,ready)
			actor.rotation.y=lerp_angle(-1.36,PI,smoothstep(631.45,632.72,t))
			if t>=645.6:actor.rotation.y=lerp_angle(PI,-PI/2,to_aisle)
			if t>=647.75:actor.rotation.y=lerp_angle(actor.rotation.y,PI,smoothstep(647.75,648.19,t))
			if t>=671.1:actor.rotation.y=lerp_angle(actor.rotation.y,.12-PI/2,smoothstep(671.1,674.69,t))
			var walk:=_transit(first) or _transit(to_aisle) or _transit(approach) or _transit(ready)
			_clip(first_player,&"Walk" if walk else &"Idle",t*.72)
		16:
			var move := smoothstep(697.72,701.32,t)
			actor.position=Vector3(1.43+.06*sin(move*PI),.044,-3.3-3.42*move)
			actor.rotation.y=lerp_angle(-1.15,PI,smoothstep(697.05,697.73,t))
			_clip(first_player,&"Walk" if move>0 and move<1 else &"Idle",t*.87)
			var grip:=actor.global_position+Vector3(-.25,1.20,.19)
			if lantern_rig and lantern_hand>=0:
				grip=lantern_rig.to_global(lantern_rig.get_bone_global_pose(lantern_hand).origin)
			held_lantern.global_position=grip-Vector3.UP*.25
			held_lantern.rotation.z=.13*sin(3.6*t)
			signal_lamp.global_position=grip-Vector3.UP*.08
			signal_lamp.light_energy=.31+.033*sin(3.8*t)
		21:
			var step := clampf((t-911.8)/6.7,0.,1.)
			archivist.position=Vector3(-4.18+1.38*step,.03,-.48+1.27*step)
			archivist.texture=sprite_frames[posmod(int((t-911.8)*10),sprite_frames.size())] if step>0. and step<1. else sprite_frames[0]
			archivist.position.y=.03+archivist.texture.get_height()*archivist.pixel_size*.5
			var page_shift:=smoothstep(918.35,919.25,t)
			pages.position=Vector3(-2.98+.42*page_shift,.87+.38*sin(page_shift*PI),.58-.28*page_shift)
			pages.rotation.z=-.42+.59*page_shift
			pages.visible=t>=918.05 and t<921.25
		24:
			var f:=maxf(0.,(t-1009.21)/2.54)
			var flight:=clampf(f,0.,1.)
			var climb:=2.65*pow(flight,.68)+maxf(0.,f-1.)*1.36
			actor.position=Vector3(-1.90+1.63*f,.045+climb,5.45-3.68*f)
			# Face the actual vector before the feet leave the bank.
			var launch_yaw:=atan2(1.63,-3.68)
			actor.rotation.y=lerp_angle(-.64,launch_yaw,smoothstep(1008.56,1009.21,t))
			if bird_rig:
				var takeoff:=smoothstep(0.,.11,f)
				var flap:=.68*sin(f*TAU*14.)*takeoff+(1.-takeoff)*.88
				if wing_l>=0:bird_rig.set_bone_pose_rotation(wing_l,wing_pose_l*Quaternion(Vector3.FORWARD,flap))
				if wing_r>=0:bird_rig.set_bone_pose_rotation(wing_r,wing_pose_r*Quaternion(Vector3.FORWARD,-flap))
