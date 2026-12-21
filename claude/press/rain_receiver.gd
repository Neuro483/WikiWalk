extends Node3D
## A small rain-streaked tape monitor on the bench, distinct from the eye.
const FIRST:=7.10
const LENGTH:=2.03
var paper:StandardMaterial3D
var status:StandardMaterial3D
var amp:AudioStreamPlayer3D
var last_clock:=-20.
var owner_story:Node

func setup(owner_1:Node)->void:
 name="BenchTapeReceiver"
 owner_story=owner_1
 position=Vector3(1.66,.728,-2.84)
 rotation.y=-.54
 var shell:=StandardMaterial3D.new()
 shell.albedo_color=Color("65697a")
 shell.albedo_texture=preload("res://press/bakelite.png")
 shell.roughness=.69
 var iron:=StandardMaterial3D.new()
 iron.albedo_color=Color("353641")
 iron.albedo_texture=preload("res://press/patina.png")
 iron.roughness=.86
 block(Vector3.ZERO,Vector3(.484,.345,.258),shell)
 block(Vector3(0.,-.168,-.015),Vector3(.42,.053,.29),iron)
 block(Vector3(0,.01,.141),Vector3(.425,.270,.049),iron)
 for i in 4:
  block(Vector3(.173,.06-.026*i,.169),Vector3(.05,.009,.012),shell)
 var board:=MeshInstance3D.new()
 var square:=QuadMesh.new()
 square.size=Vector2(.319,.160)
 board.mesh=square
 paper=StandardMaterial3D.new()
 paper.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 paper.uv1_scale=Vector3(.124,.198,1.)
 paper.albedo_texture=preload("res://art/san_sanych/strip.jpg")
 board.material_override=paper
 add_child(board)
 board.position=Vector3(-.043,.038,.171)
 status=StandardMaterial3D.new()
 status.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 block(Vector3(.174,-.086,.170),Vector3(.021,.013,.008),status)
 amp=AudioStreamPlayer3D.new()
 add_child(amp)
 amp.stream=preload("res://art/san_sanych/quote.wav")
 amp.bus=&"Actions"
 amp.unit_size=3.0
 amp.max_distance=14.0
 amp.volume_db=-3.0
 sample(0.,false)

func block(at:Vector3,siz:Vector3,m:Material)->void:
 var shape:=BoxMesh.new()
 shape.size=siz
 var part:=MeshInstance3D.new()
 part.mesh=shape
 part.material_override=m
 add_child(part)
 part.position=at

func sample(t:float,live:bool)->void:
 var phase:=t-FIRST
 var power:=smoothstep(-.075,.09,phase)*(1.-smoothstep(LENGTH-.07,LENGTH+.04,phase))
 var frame:=clampi(floori(phase*16.),0,31)
 paper.uv1_offset=Vector3(.001+float(frame%8)*.125,.001+float(floori(float(frame)/8.))*.20,0.)
 paper.albedo_color=Color(.62,.67,.72).lerp(Color(.029,.045,.055),1.-power)
 status.albedo_color=Color("28312f").lerp(Color("accc8a"),power)
 var play_now:=live and phase>=0. and phase<LENGTH
 if play_now and (not amp.playing or absf(last_clock-t)>.27):amp.play(phase)
 elif not play_now and amp.playing:amp.stop()
 last_clock=t

func _process(_delta:float)->void:
 if not is_instance_valid(owner_story) or not is_instance_valid(amp):return
 if amp.playing:
  amp.stream_paused=owner_story.voice.stream_paused or owner_story.paused
  if not owner_story.started or not owner_story.film:amp.stop()
