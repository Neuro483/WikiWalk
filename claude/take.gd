extends "res://main.gd"
var film=true
var started=false
var timer=0.
var setlist=[]
var sheets=[]
var runners=[]
var papers=[]
var page_migration=preload("res://press/page_migration.gd").new()
var legs=[]
var pony
var rain=[]
var physical_weather=preload("res://press/physical_weather.gd").new()
var beast
var arms=[]
var ocean=[]
var slabs=[]
var cracks=[]
var blood=[]
var spine=[]
var masonry=[]
var paper
var bug
const STONE_LOUSE=preload("res://press/claude/stone_louse.gd")
const LOUSE_WALK=preload("res://press/claude/louse_walk.gd")
var street_scan:MeshInstance3D
var vessel_scan:MeshInstance3D
var louse_meal:Node3D
# Whole places that stand in for the set of the moment: the narrator's own yard, the bridge of the pigeons.
const PREHEAT=preload("res://press/claude/preheat.gd")
const INTERLUDES=[preload("res://press/claude/home_yard.gd"),preload("res://press/claude/pigeon_bridge.gd")]
var interludes:={}
var interlude_now:=-1
var interlude_env:Environment
var snail:Node3D
func _interlude(t:float)->void:
 for i in INTERLUDES.size():
  if t<INTERLUDES[i].T0 or t>=INTERLUDES[i].T1:continue
  var place:Node3D=interludes.get(i)
  if not is_instance_valid(place):
   place=INTERLUDES[i].new()
   interludes[i]=place
   concert.add_child(place)
   place.setup()
  if interlude_now!=i:
   if interlude_now>=0:interludes[interlude_now].hide()
   if eye.environment!=place.env:interlude_env=eye.environment
   interlude_now=i
  if current_set<=-2 and locs.has(-current_set-2):locs[-current_set-2].hide()
  elif current_set>=0 and cutaways.has(current_set):cutaways[current_set].hide()
  place.show()
  eye.environment=place.env
  place.sample(self,t)
  return
func _leave_interlude(t:float)->void:
 if interlude_now<0:return
 var place:GDScript=INTERLUDES[interlude_now]
 if t>=float(place.T0) and t<float(place.T1):return
 interludes[interlude_now].hide()
 interlude_now=-1
 if interlude_env!=null:eye.environment=interlude_env
 if current_set<=-2 and locs.has(-current_set-2):locs[-current_set-2].show()
 elif current_set>=0 and cutaways.has(current_set):cutaways[current_set].show()
var scanning=false
var reading_page=false
var page_right_gesture=false
var mouse_xy=Vector2(640,360)
var idle=0.
var sheets99=[]
var arrow99
var shade99
var actors99=[]
var guest_masks={}
var horse_alpha
var dodge=false
var ticked=false
var pointer=Vector2(235,141)
var look=Vector2.ZERO
var offset=Vector2.ZERO
var spot
var mouse_on=false
var poster
var reader_chrome918:Control
var chosen=null
var target_pos
var lens_dir
var clip
var quick=false
var sky_light
var lamps=[]
var field
var highlight
var mt={}
var hover
var browser
var first_link1320
var pvz_reprise:Node3D
var sheet_pool=[]
var navigation
var _wide_menu:Node
var _wide_view:Node3D
var _wide_xr:Node3D
var _wide_mode:="author"
var _wide_sensitivity:=1.
var _wide_height:=1.68
var _wide_comfort:=true
var _wide_preference_follow:=false
var _wide_audio
var _clock_audio_source:Node3D
var navigation_atlas=false
var nav_return_time=0.
var inserts=preload("res://inserts.gd").new()
func _ready():
 super()
 if test:
  inserts.free()
  film=false
  return
 quick="--frames" in OS.get_cmdline_user_args() or "--movie" in OS.get_cmdline_user_args()
 seed(399)
 assemble()
 voice.finished.disconnect(next_line)
 eye.reparent(self)
 player.hide()
 traces.hide()
 marker.hide()
 pane.hide()
 setup_take()
 add_child(inserts)
 inserts.mouse_filter=Control.MOUSE_FILTER_IGNORE
 portals()
 build_reader()
 # Navigation is interactive only; scene export/diagnostic paths stay untouched.
 if not quick and not ["--production","--reel","--proof"].any(func(flag):return flag in OS.get_cmdline_user_args()):
  build_navigation()
 draw_take(0.)
 if get_tree().has_meta("wikiwalk_nav_return"):
  var t=float(get_tree().get_meta("wikiwalk_nav_return"))
  get_tree().remove_meta("wikiwalk_nav_return")
  jump_to(t,false)
  draw_take(timer)
  _start_at_playhead()
  if get_tree().has_meta("wikiwalk_nav_mode"):
   var next_mode:=str(get_tree().get_meta("wikiwalk_nav_mode"))
   get_tree().remove_meta("wikiwalk_nav_mode")
   _wide_select.call_deferred(next_mode)
  return
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--cue="):
   for r in rows:
    if int(r.id)==arg.get_slice("=",1).to_int():jump_to(r.start_ms*.001)
 if OS.get_cmdline_user_args().is_empty() and DisplayServer.get_name()!="headless":
  warm_intro()
  return
 if quick:capture()
 if "--production" in OS.get_cmdline_user_args():
  quick=true
  production()
 if "--reel" in OS.get_cmdline_user_args():
  quick=true
  reel()
 if "--proof" in OS.get_cmdline_user_args():
  quick=true
  proof()
 if "--verify" in OS.get_cmdline_user_args():verify()
func warm_intro():
 quick=true
 await RenderingServer.frame_post_draw
 var cover=TextureRect.new()
 cover.texture=ImageTexture.create_from_image(get_viewport().get_texture().get_image())
 cover.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(cover)
 var msg=Label.new()
 msg.text="Загрузка страниц…"
 msg.position=Vector2(40,654)
 cover.add_child(msg)
 for moment in [2.,10.,21.,0.]:
  last_time=-1
  draw_take(moment)
  await RenderingServer.frame_post_draw
 if OS.get_environment("WIKIWALK_SCENE_WARMUP")!="0":
  # The cover already has an image: don't redraw the full 3D prologue
  # for every progress update while assembling detached rooms.
  var viewport:=get_viewport()
  var was_disabled:=viewport.disable_3d
  viewport.disable_3d=true
  await _prepare_first_visits(msg)
  if is_instance_valid(viewport):viewport.disable_3d=was_disabled
 cover.queue_free()
 last_time=-1
 quick=false
 if is_instance_valid(navigation):open_navigation()
# Prepare the measured expensive chapters before narration begins. Detached
# stages consume no frame processing, lights, physics or animation time.
# Other timelines (exports, command-line starts) use the ordinary cold path.
const FIRST_VISITS:Array[int]=[3,6,12,15,21]
const FIRST_VISIT_NAMES:Dictionary={3:"Словарь",6:"Почта",12:"Париж",15:"Кинозал",21:"Правки"}
var _first_visits:Dictionary={}

func _prepare_first_visits(message:Label=null)->void:
 var candidates:=FIRST_VISITS.duplicate()
 var available:=int(OS.get_memory_info().get("available",-1))
 if available>=0 and available<1073741824:return
 if available>=0 and available<2147483648:candidates=[3,6]
 var built_usec:=0
 for id:int in candidates:
  if not is_inside_tree() or not film or started or built_usec>=1600000:return
  # The real Paris scene uses a prebuilt city mesh. Do not warm the fallback
  # geometry if its existing threaded load has not finished by this point.
  if id==12 and not preload("res://press/paris1627/city.gd").warm_bake_ready():continue
  if message:
   message.text="Подготовка сцен · %s"%FIRST_VISIT_NAMES[id]
   await RenderingServer.frame_post_draw
  else:await get_tree().process_frame
  if not is_inside_tree() or not film or started:return
  if _first_visits.has(id) or cutaways.has(id):continue
  var mark:=Time.get_ticks_usec()
  var room:Node3D=_build_film_room(id)
  concert.remove_child(room)
  _first_visits[id]=room
  built_usec+=Time.get_ticks_usec()-mark

func _clear_first_visits()->void:
 for room in _first_visits.values():
  if is_instance_valid(room):room.free()
 _first_visits.clear()

func _physics_process(dt):
 if not film:super(dt)
func _process(dt):
 if not film:
  super(dt)
  return
 if paused or quick or not field:return
 respond()
 if started and scanning:
  refresh_reader()
  return
 if gallery_mode:
  walk_market(minf(dt,.064))
  idle=maxf(0.,idle-dt)
  refresh_reader()
  return
 if started:
  if not voice.playing:
   finish_show()
   return
  timer=maxf(timer,voice.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
  if _wide_mode=="author":
   var k=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_W))-int(Input.is_physical_key_pressed(KEY_S)))
   offset=(offset+k*dt*1.35).limit_length(1.)
   look=look.lerp(Vector2.ZERO,min(1.,dt*1.4))
 draw_take(timer)
 _wide_update(dt)
 idle=maxf(0.,idle-dt)
 if started and _wide_mode=="author":refresh_reader()
func back(atlas):
 _wide_leave()
 if is_instance_valid(pvz_reprise):pvz_reprise.hide()
 if is_instance_valid(navigation) and not navigation_atlas:navigation.hide()
 close_show()
 if is_instance_valid(first_link1320):
  first_link1320.stop()
  first_link1320.queue_free()
  crt.material_override=browser
 inserts.hide()
 film=false
 voice.stop()
 voice.finished.connect(next_line)
 eye.reparent(player)
 eye.position=Vector3(0,1.61,0)
 eye.rotation=Vector3.ZERO
 eye.fov=71
 eye.environment=Environment.new()
 field.queue_free()
 arrow99.queue_free()
 shade99.queue_free()
 poster.queue_free()
 highlight.queue_free()
 player.show()
 chunk.show()
 enter(0)
 if atlas:
  safe=Vector3(0,11.3,-26)
  reset()
  player.rotation.y=-PI/2
  bookmarks={0:[],1:[],2:[]}
  linked=true
func _input(e):
 if not quick and _wide_input(e):
  get_viewport().set_input_as_handled()
  return
 if not film:
  if navigation_atlas and is_instance_valid(navigation):
   if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_F:
    nav_atlas_return(nav_return_time)
    get_viewport().set_input_as_handled()
    return
   if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_ESCAPE:
    if navigation.overlay.visible:nav_resume(false)
    else:
     paused=true
     voice.stream_paused=true
     effect.stream_paused=true
     label.hide()
     Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
     navigation.set_open(true,nav_return_time,false,true,false,true)
    get_viewport().set_input_as_handled()
    return
   if navigation.overlay.visible:return
  super(e)
  return
 if quick:return
 var key=e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else 0
 var click=e is InputEventMouseButton and e.pressed and e.button_index==1
 if is_instance_valid(navigation):
  if navigation.overlay.visible:
   if key==KEY_ESCAPE:
    nav_resume(false)
    get_viewport().set_input_as_handled()
   return
  if paused_end and key==KEY_ESCAPE:
   open_navigation()
   get_viewport().set_input_as_handled()
   return
 if paused_end and key_fix(e):return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
  if not e.pressed:
   page_right_gesture=false
  elif reading_page or mini:
   page_right_gesture=true
   if reading_page:
    freeze_reader(was_scanning)
   else:
    dismiss_preview()
   return
 if e is InputEventMouseMotion and page_right_gesture:
  if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:return
  page_right_gesture=false
 if reading_page and (click or key in [KEY_ESCAPE,KEY_TAB,KEY_E]):
  freeze_reader(was_scanning)
  preview()
  return
 if mini and click and not paused and idle>0 and poster.get_rect().has_point(mouse_xy):
  was_scanning=scanning
  freeze_reader(true)
  reading_page=true
  shade99.show()
  arrow99.hide()
  poster.position=Vector2(110,55)
  poster.size=Vector2(1060,561)
  poster.modulate.a=1.
  tag_text.text="ПКМ: закрыть  ·  Esc: свернуть"
  layout_reader_status(true)
  sync_reader918()
  return
 if scanning and key in [KEY_ESCAPE,KEY_TAB]:
  freeze_reader(false)
  return
 if key==KEY_G and started and not paused and not scanning:
  toggle_market()
  return
 if gallery_mode and key in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_F]:return
 if key==KEY_SPACE and started and not gallery_mode:
  playback_pause_toggle()
  get_viewport().set_input_as_handled()
  return
 if key in [KEY_LEFT,KEY_RIGHT] and started and not gallery_mode:
  playback_seek(-10. if key==KEY_LEFT else 10.)
  get_viewport().set_input_as_handled()
  return
 if paused and key!=KEY_ESCAPE:return
 if started and key==KEY_TAB and not veil.visible:
  freeze_reader(true)
  return
 if key==KEY_ESCAPE:
  arrow99.hide()
  highlight.hide()
  paused=not paused
  label.hide()
  voice.stream_paused=paused or gallery_mode
  effect.stream_paused=paused or gallery_mode
  for track in stems:track.stream_paused=paused or gallery_mode
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
  if paused and is_instance_valid(navigation):
   open_navigation()
   get_viewport().set_input_as_handled()
 if paused:return
 if key==KEY_N:
  AudioServer.set_bus_mute(AudioServer.get_bus_index("Location"),not AudioServer.is_bus_mute(AudioServer.get_bus_index("Location")))
  AudioServer.set_bus_mute(AudioServer.get_bus_index("Actions"),AudioServer.is_bus_mute(AudioServer.get_bus_index("Location")))
 if reading_page:return
 if scanning and key not in [0,KEY_E]:return
 if key==KEY_PAGEUP or key==KEY_PAGEDOWN:
  jump_to(timer+(-10. if key==KEY_PAGEUP else 10.))
  return
 if key==KEY_M:
  stems[0].volume_db=-80 if stems[0].volume_db>-70 else 0
 if key==KEY_F:
  # Shortcut and menu both bookmark the authored playhead before free walking.
  if is_instance_valid(navigation):nav_atlas()
  else:back(false)
  get_viewport().set_input_as_handled()
  return
 if key==KEY_HOME:
  get_tree().reload_current_scene()
  return
 if e is InputEventMouseMotion:
  if not started:
   pointer=(pointer+e.relative*.68).clamp(Vector2(2,2),Vector2(499,342))
   mouse_xy=(mouse_xy+e.relative).clamp(Vector2.ZERO,get_viewport().get_visible_rect().size-Vector2.ONE)
   idle=2.2
  elif e.button_mask & MOUSE_BUTTON_MASK_RIGHT and not scanning:
   if gallery_mode:
    heading.x-=e.relative.x*.0035
    heading.y=clampf(heading.y-e.relative.y*.0035,-1.34,1.34)
    idle=0.
    return
   look=(look+e.relative*.00185).limit_length(.66)
   idle=0.
  else:
   mouse_xy=(mouse_xy+e.relative).clamp(Vector2.ZERO,get_viewport().get_visible_rect().size-Vector2.ONE)
   idle=2.2
 if key==KEY_E or (e is InputEventMouseButton and e.pressed and e.button_index==1):
  if not started:
   if Rect2(202,124,65,33).has_point(pointer) or key==KEY_E:
    jump_to(0.)
    chime()
  else:
   if click and idle<=0 and not scanning:
    idle=2.2
    return
   var target=pick_page(mouse_xy if idle>0 or scanning else Vector2(640,360))
   if (target==rider or key==KEY_E) and timer>26. and timer<32. and not dodge:
    dodge=true
    freeze_reader(false)
    chime()
   elif target!=null:
    if target is Sprite3D or target.has_meta("role"):reaction(target)
    else:open_reader(target)
# Interactive navigation delegates time and movement to the existing playback/market.
func build_navigation():
 navigation=preload("res://navigation.gd").new()
 add_child(navigation)
 navigation.attach_cues(rows)
 navigation.resume_requested.connect(nav_resume)
 navigation.cue_requested.connect(nav_jump)
 navigation.mode_requested.connect(_wide_select)
 # Load saved settings once; the primary route never waits for a dialog.
 _wide_make_menu()
func playback_pause_toggle()->void:
 if paused_end:
  open_navigation()
  return
 paused=not paused
 label.hide()
 for track in stems+[voice,effect]+_authored_effects():track.stream_paused=paused or gallery_mode
 if is_instance_valid(arrow99):arrow99.hide()
 if is_instance_valid(highlight):highlight.hide()
 _wide_audio_sample()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func playback_seek(delta:float)->void:
 var remain_paused:bool=paused and not paused_end
 nav_jump(timer+delta,remain_paused)
func open_navigation():
 if scanning or reading_page:return
 paused=true
 label.hide()
 arrow99.hide()
 highlight.hide()
 for track in stems+[voice,effect]+_authored_effects():track.stream_paused=true
 _wide_audio_sample()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 navigation.set_open(true,saved_timer if gallery_mode else timer,gallery_mode,started,paused_end)
func nav_resume(restart=true,stay_paused:bool=false):
 if navigation_atlas:
  navigation.set_open(false,nav_return_time,false,true,false,true)
  paused=false
  voice.stream_paused=faded
  effect.stream_paused=false
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  return
 navigation.set_open(false,timer,gallery_mode,started,paused_end)
 if paused_end and restart:
  nav_jump(0.)
  return
 if paused_end:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  return
 paused=stay_paused
 idle=0.
 for track in stems+[voice,effect]+_authored_effects():track.stream_paused=gallery_mode or paused
 _wide_audio_sample()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func nav_atlas():
 if gallery_mode:toggle_market()
 nav_return_time=timer if started else 0.
 navigation.set_open(false,nav_return_time,false,true,false)
 paused=false
 paused_end=false
 navigation_atlas=true
 back(false)
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func nav_atlas_return(at):
 get_tree().set_meta("wikiwalk_nav_return",at)
 get_tree().call_deferred("reload_current_scene")
func nav_walk():
 _wide_leave()
 if navigation_atlas:
  nav_atlas_return(nav_return_time)
  return
 if paused_end:
  paused_end=false
  label.text="ПАУЗА    /    Esc — продолжить"
  jump_to(timer)
 if not started:jump_to(0.)
 toggle_market()
 nav_resume()
func nav_jump(at,stay_paused:bool=false):
 if navigation_atlas:
  nav_atlas_return(at)
  return
 if gallery_mode:toggle_market()
 paused_end=false
 label.hide()
 label.text="ПАУЗА    /    Esc — продолжить"
 freeze_reader(false)
 # First instantiate the destination stage. Starting the mixer before a
 # synchronous cold build would skip the beginning while no frame can draw.
 jump_to(at,false)
 draw_take(timer)
 _wide_update(0.)
 _start_at_playhead(true)
 nav_resume(true,stay_paused)
func chime():
 effect.stream=wav("link")
 effect.volume_db=-16
 effect.play()
func grp(parent,p=Vector3.ZERO):
 var g=Node3D.new()
 parent.add_child(g)
 g.position=p
 return g
func meshmat(hex,tex=""):
 var code=hex+tex+(":914" if preserve_914_look else "")
 if not mt.has(code):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(hex)
  m.roughness=1.
  m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
  if tex=="" and preserve_914_look and hex not in ["ffda86","ffed94"]:
   m.albedo_texture=preload("res://press/patina.png")
  elif tex=="" and not preserve_914_look and hex not in SURFACES_914.LIGHT:
   SURFACES_914.apply(m,SURFACES_914.category(hex),.85)
  if tex!="":
   m.albedo_texture=print_material(tex,"net").albedo_texture
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  mt[code]=m
 return mt[code]
func box(g,x,y,z,w,h,d,c,tex=""):
 var b=BoxMesh.new()
 b.size=Vector3(w,h,d)
 return prop(g,b,Vector3(x,y,z),meshmat(c,tex))
func orb(g,x,y,z,w,h,d,c):
 var o=bead(g,Vector3(x,y,z),Vector3(w,h,d),c)
 o.material_override=meshmat(c)
 return o
func bone(g,a,b,r1,r2,c):
 var m=CylinderMesh.new()
 m.radial_segments=7
 m.top_radius=r2
 m.bottom_radius=r1
 m.height=a.distance_to(b)
 var o=prop(g,m,(a+b)*.5,meshmat(c))
 o.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return o
func glow(g,p,hex,power,r):
 var lamp=OmniLight3D.new()
 g.add_child(lamp)
 lamp.position=p
 lamp.light_color=Color(hex)
 lamp.light_energy=power
 lamp.omni_range=r
 return lamp
var early_periphery=preload("res://press/early_periphery1045.gd").new()
var bench_receiver:Node3D
func setup_take():
 preload("res://press/paris1627/city.gd").request_bake()
 field=grp(self)
 for i in 7:setlist.append(grp(field))
 sky_light=DirectionalLight3D.new()
 field.add_child(sky_light)
 sky_light.rotation_degrees=Vector3(-44,-32,0)
 sky_light.light_color=Color("acc6ff")
 for i in 12:sheets.append(print_material("w"+str(i),"net"))
 poster=TextureRect.new()
 poster.size=Vector2(336,182)
 poster.position=Vector2(900,490)
 poster.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 poster.modulate.a=0.
 add_child(poster)
 highlight=Label.new()
 highlight.text="✦"
 highlight.position=Vector2(631,345)
 highlight.add_theme_font_size_override("font_size",14)
 highlight.add_theme_color_override("font_color",Color("d7ddd0"))
 var tip_panel=StyleBoxFlat.new()
 tip_panel.bg_color=Color("202b33ed")
 tip_panel.border_color=Color("506967")
 tip_panel.set_border_width_all(1)
 for edge in [SIDE_LEFT,SIDE_RIGHT]:tip_panel.set_content_margin(edge,7.)
 for edge in [SIDE_TOP,SIDE_BOTTOM]:tip_panel.set_content_margin(edge,3.)
 highlight.add_theme_stylebox_override("normal",tip_panel)
 highlight.hide()
 add_child(highlight)
 hover=print_material("over","net").albedo_texture
 browser=print_material("wiki0","net")
 var env=eye.environment
 env.background_mode=Environment.BG_COLOR
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("8ca0d5")
 env.ambient_light_energy=.42
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=3.
 env.fog_depth_end=42.
 env.fog_density=.92
 alley(setlist[0])
 bench_receiver=preload("res://press/rain_receiver.gd").new()
 setlist[0].add_child(bench_receiver)
 bench_receiver.setup(self)
 water(setlist[1])
 city(setlist[2])
 page_migration.install(setlist[2],sheets)
 physical_weather.install_carry(setlist[2])
 preload("res://press/oldweb1550.gd").new().street(setlist[2])
 pit(setlist[3])
 vein(setlist[4])
 berlin(setlist[5])
 edition(setlist[6])
 if is_instance_valid(bug) and is_instance_valid(head):
  preload("res://press/early_louse919.gd").finish(bug,head.get_index())
  street_scan=STONE_LOUSE.dress(bug,"street",head.get_index())
  louse_meal=preload("res://press/claude/louse_meal.gd").new()
  setlist[2].add_child(louse_meal)
  louse_meal.setup()
  for old in cracks:old.hide()
  for old in shreds:old[0].hide()
 detail_intro()
 early_periphery.city(self,setlist[2])
 early_periphery.library(self,setlist[6])
 preload("res://press/opening_archival.gd").new().install(crt)
 if DisplayServer.get_name()!="headless":
  first_link1320=preload("res://press/first_link1320.gd").new()
  add_child(first_link1320)
  first_link1320.setup(get_viewport().world_3d,setlist[0],sky_light,env)
func alley(g):
 var paving:=ShaderMaterial.new()
 paving.shader=preload("res://press/rain_paving1112.gdshader")
 paving.set_shader_parameter("stone",preload("res://press/stone_floor.png"))
 for j in 17:
  box(g,0,-.12,8-j*3,5.6,.24,2.999,"778298","stone_floor").material_override=paving
  for s in [-1,1]:
   box(g,s*3,-.08,8-j*3,.37,.38,2.999,"8b909e")
   for k in 2:
    var x=s*(4.+randf()*3+k*3)
    var z=8-j*3+randf()
    var tree=grp(g,Vector3(x,0,z))
    tree.rotation.z=randf_range(-.24,.24)
    bone(tree,Vector3.ZERO,Vector3(0,7,0),.46,.17,"211b29")
    for h in 3:
     var tip=Vector3(randf_range(-2.,2.),5+h,randf_range(-1.,1.))
     bone(tree,Vector3(0,2.+h,0),tip,.18,.062,"291f2b")
     orb(tree,tip.x,tip.y,tip.z,4.2,3.8,4.3,"183745")
   if j%3==0:
    var p=Vector3(2.72*s,0,8-j*3)
    bone(g,p,p+Vector3.UP*3.1,.105,.052,"141220")
    block(g,p+Vector3.UP*3.31,Vector3(.32,.54,.32),"ffda86")
    bone(g,p+Vector3.UP*3.58,p+Vector3.UP*3.92,.37,.035,"172136")
    glow(g,p+Vector3.UP*3.18,"ffad56",3.1,6.6)
 box(g,0,-.19,-14,55,.22,60,"202f38")
 var seat=grp(g,Vector3(1.47,0,-3.3))
 seat.rotation.y=-.8
 for i in 5:
  box(seat,0,.49,.28-i*.135,2.5,.086,.125,"ac693d","old_wood_floor")
  box(seat,0,.63+i*.138,-.36-i*.023,2.5,.123,.082,"c67a43","old_wood_floor")
 for x in [-.98,.98]:
  for z in [-.24,.24]:box(seat,x,.245,z,.092,.49,.087,"151228")
  box(seat,x,.84,-.43,.08,.92,.097,"141224").rotation.x=-.16
  box(seat,x,.43,0,.08,.09,.86,"141224")
  box(seat,x,.65,.25,.075,.36,.078,"141224")
  box(seat,x,.83,0,.083,.073,.78,"151528")
 glow(g,Vector3(1.35,2.16,-3),"ffa860",1.82,4.)
 sheet(seat,Vector3(0,.84,-.18),.94,0).rotation.x=-.22
 preload("res://press/slender_bench.gd").new().install(seat)
 preload("res://press/neely_paper.gd").new().leave_on_stones(g)
 preload("res://press/latecomer1600.gd").new().install(g)
 for i in 380:
  var drop=block(g,Vector3(randf_range(-5,5),0,randf_range(-11,7)),Vector3(.008,randf_range(.13,.41),.008),"7190b1")
  drop.rotation.z=-.29
  rain.append([drop,drop.position.x,randf()*10])
 physical_weather.make_rain(g)
func sheet(g,p,w,id):
 var o=panel(g,p,w,w*260/480,sheets[id])
 sheet_pool.append([o,id,w])
 return o
var wake_lighthouse:Node3D
func water(g):
 wake_lighthouse=preload("res://press/lighthouse_wake.gd").new()
 wake_lighthouse.setup(g)
 var tex=print_material("noise","net").albedo_texture
 for k in 2:
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://sea.gdshader")
  mat.set_shader_parameter("rnd",tex)
  mat.set_shader_parameter("sky",k==1)
  ocean.append(mat)
  if k==0:
   var grid=PlaneMesh.new()
   grid.size=Vector2(222,212)
   grid.subdivide_width=326
   grid.subdivide_depth=279
   prop(g,grid,Vector3(0,0,-14),mat)
  else:
   var dome=SphereMesh.new()
   dome.radius=319.
   dome.height=638.
   prop(g,dome,Vector3.ZERO,mat)
 beast=grp(g,Vector3(0,0,-33))
 var skin=ShaderMaterial.new()
 skin.shader=preload("res://eldritch.gdshader")
 skin.set_shader_parameter("hide_map",preload("res://art/surface914/leather.jpg"))
 skin.set_shader_parameter("beast_body",true)
 sea_performance.install(beast,skin)
 sea_performance.install_sound(g)

func city(g):
 for j in 35:
  var z=6-j*2
  for x in range(-3,4):
   var tile=box(g,x*1.6,-.161,z,1.596,.32,1.996,"c4abb1" if (x+j)%2 else "ead9cb","stone_floor")
   if abs(z+38)<=6:slabs.append([tile,tile.position])
  if j%2==0:
   for s in [-1,1]:
    if s<0 and j in [8,14]:continue
    var h=randf_range(7,25)
    box(g,s*7.7,h*.5,z,4.2,h,3.98,"6880b8" if s==1 else "cf7594","mossy_brick")
    box(g,s*5.42,3.3,z,.4,.27,3.98,"d5a176")
    for u in 3:
     block(g,Vector3(s*5.56,4.8+u*2.7,z),Vector3(.1,1.88,1.18),"fdf4be" if randf()<.35 else "282857")
    if j%4==0:
     glow(g,Vector3(s*4.4,2,z),"ff7891" if s<0 else "48ceff",5.,6.)
     var q=sheet(g,Vector3(s*4.68,2,z),3.25,(j/2+3*s+14)%12)
     q.rotation.y=-s*1.15
 var back_paper:=StandardMaterial3D.new()
 back_paper.albedo_texture=preload("res://art/surface914/fabric.jpg")
 back_paper.albedo_color=Color("aba390")
 back_paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 back_paper.roughness=1.
 for i in 42:
  var p=sheet(g,Vector3(randf_range(-6,6),randf_range(4.5,12),randf_range(-59,0)),randf_range(1.7,4.3),i%12)
  # Leave a crooked canopy of page scraps, but keep the flight path and sight line open.
  p.visible=i%4!=1 and (absf(p.position.x)>2.35 or i%3==0)
  papers.append([p,p.position])
  # These are physical loose sheets. The verso is paper, not the
  # front artwork mirrored through transparent geometry in panorama.
  var back:=MeshInstance3D.new()
  back.name="PaperVerso"
  back.mesh=p.mesh
  back.material_override=back_paper
  p.add_child(back)
  back.position.z=-.015
  back.rotation.y=PI
 for files in [["bunny1_walk1","bunny1_walk2","bunny1_jump"],["spikeMan_walk1","spikeMan_walk2"],[]]:
  if files.is_empty():
   for k in range(1,12):files.append("p1_walk%02d"%k)
  var frames=[]
  for file in files:frames.append(load("res://guests/"+file+".png"))
  for tex in frames:guest_masks[tex]=tex.get_image()
  actors99.append(frames)
 for i in 15:
  var guest=Sprite3D.new()
  g.add_child(guest)
  guest.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  guest.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
  guest.shaded=false
  runners.append(guest)
 pony=grp(g)
 rider=Sprite3D.new()
 rider.hframes=15
 rider.pixel_size=.019
 rider.texture=print_material("race","net").albedo_texture
 horse_alpha=rider.texture.get_image()
 rider.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 rider.position.y=1.09
 rider.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 pony.add_child(rider)
 rider.hide()
 bug=insect.duplicate()
 g.add_child(bug)
 bug.scale=Vector3.ONE*2.45
 bug.get_child(stone.get_index()).hide()
 for j in 17:
  var chat=Label3D.new()
  chat.text=["<guest_42>  я тут был","Re: Прогулка","[1]  Источник?","<admin>  откатил","Вы получили письмо","404   Страница не найдена"][j%6]
  chat.layers=0
  chat.pixel_size=.0073
  chat.font_size=42
  chat.outline_size=10
  chat.modulate=Color("82ffea" if j%2 else "ffdc62")
  g.add_child(chat)
  messages.append(chat)
 for i in 22:
  var fragment:=box(g,0,0,0,.1,.07,.08,"ddbc89") as MeshInstance3D
  fragment.hide()
  shreds.append([fragment,i*.37])
 for i in 16:
  var a=Vector3(0,.024,-37.4)
  var angle=i*TAU/16.
  for k in 4:
   var b=a+Vector3(sin(angle),0,cos(angle))*.59
   var crack=bone(g,a,b,.032,.024,"160f24")
   cracks.append(crack)
   a=b
   angle+=randf_range(-.72,.72)
var falling_index: ShaderMaterial
var index_paving:Array[Node3D]=[]
var index_throat:Node3D
var vessel_throat:Node3D
var berlin_shutter:Node3D
var berlin_scan:MeshInstance3D
# Same ribbed aperture in the two sets. The camera crosses it with one local pose.
func throat(g:Node3D, at:Vector3, vertical:bool)->Node3D:
 var passage:=grp(g,at) as Node3D
 if vertical:passage.rotation.x=-PI/2
 var skin:=StandardMaterial3D.new()
 skin.albedo_texture=preload("res://press/chitin.png")
 skin.albedo_color=Color("2e1421")
 skin.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 skin.cull_mode=BaseMaterial3D.CULL_DISABLED
 skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for i in 7:
  var lip:=TorusMesh.new()
  lip.rings=24
  lip.ring_segments=10
  lip.inner_radius=lerpf(2.8,1.22,sin(float(i)*PI/6.))
  lip.outer_radius=lip.inner_radius+.54
  var edge:=prop(passage,lip,Vector3(0,0,3.8-.95*i),skin) as Node3D
  edge.rotation.x=PI/2
 return passage
func throat_eye(node:Node3D,t:float)->Vector3:
 return node.to_global(Vector3(.11,.06,2.24-(t-61.36)*6.45))
func throat_aim(node:Node3D,t:float)->Vector3:
 return node.to_global(Vector3(.02,.015,-4.76-(t-61.36)*6.45))
func pit(g):
 # Pixel glyphs are authored here, and move on a real wall behind the papers.
 # Their physical depth leaves the photographic pages legible in front.
 var digits=["111101101101111","010110010010111","111001111100111","111001111001111","101101111001001","111100111001111","111100111101111","111001001001001","111101111101111","111101111001111"]
 var bitmap:=Image.create_empty(30,5,false,Image.FORMAT_L8)
 bitmap.fill(Color.BLACK)
 for i in 10:
  for j in 15:
   if digits[i][j]=="1":bitmap.set_pixel(i*3+j%3,int(j/3),Color.WHITE)
 falling_index=ShaderMaterial.new()
 falling_index.shader=preload("res://pit_index.gdshader")
 falling_index.set_shader_parameter("type_atlas",ImageTexture.create_from_image(bitmap))
 var cylinder:=CylinderMesh.new()
 cylinder.top_radius=11.4
 cylinder.bottom_radius=11.4
 cylinder.height=113.0
 cylinder.radial_segments=52
 cylinder.rings=2
 cylinder.cap_top=false
 cylinder.cap_bottom=false
 prop(g,cylinder,Vector3(0,-45,0),falling_index)
 index_throat=throat(g,Vector3(0,-75.3,0),true)
 # Last pieces of the street drop into the index before the letters overtake us.
 for i in 12:
  var block:=box(g,0,0,0,1.25+.71*fposmod(i*.817,1.),.14,1.12+.55*fposmod(i*.613,1.),"81889e","stone_floor") as Node3D
  index_paving.append(block)
 for i in 90:
  var a=i*2.4
  var q=sheet(g,Vector3(5*sin(a),-i*.87,5*cos(a)),4.36,i%12)
  q.rotation.y=a+PI
  q.rotation.z=.27*sin(i)
 for j in 15:
  var ring= TorusMesh.new()
  ring.inner_radius=6.7
  ring.outer_radius=6.88
  prop(g,ring,Vector3(0,-j*6,0),ink(Color("5560d5" if j%2 else "ef74b2")))
# Revolve a closed, concave profile (a dimple, not a hole).
func red_disc()->ArrayMesh:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var profile:Array[Vector2]=[Vector2(0.,.065),Vector2(.16,.073),Vector2(.34,.134),Vector2(.475,.114),Vector2(.53,.043),Vector2(.53,-.043),Vector2(.475,-.114),Vector2(.34,-.134),Vector2(.16,-.073),Vector2(0.,-.065)]
 for i in range(profile.size()-1):
  for j in 12:
   var a:=TAU*float(j)/12.
   var b:=TAU*float(j+1)/12.
   var p:=profile[i]
   var q:=profile[i+1]
   var v0:=Vector3(p.x*cos(a),p.y,p.x*sin(a))
   var v1:=Vector3(q.x*cos(a),q.y,q.x*sin(a))
   var v2:=Vector3(q.x*cos(b),q.y,q.x*sin(b))
   var v3:=Vector3(p.x*cos(b),p.y,p.x*sin(b))
   if p.x>0.:
    for pt in [v0,v2,v3]:st.add_vertex(pt)
   if q.x>0.:
    for pt in [v0,v1,v2]:st.add_vertex(pt)
 st.index()
 st.generate_normals()
 return st.commit()
var micro1405:Node3D
var scavenger1405:Node3D
func vein(g):
 micro1405=preload("res://press/micro1405.gd").new()
 g.add_child(micro1405)
 micro1405.setup(false)
 preserve_914_look=true
 vessel_throat=throat(g,Vector3(0,0,1.5),false)
 var wall:=StandardMaterial3D.new()
 wall.albedo_texture=preload("res://art/surface914/bark.jpg")
 wall.albedo_color=Color("69404c")
 wall.roughness=.69
 wall.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 wall.uv1_scale=Vector3(3.0,1.8,1.)
 for i in 52:
  var tor=TorusMesh.new()
  tor.inner_radius=4.4+sin(i*.46)*.6
  tor.outer_radius=7.
  tor.rings=25
  tor.ring_segments=12
  var node=prop(g,tor,Vector3(.20*sin(i*.36),.18*cos(i*.43),-i*1.4),wall)
  node.rotation=Vector3(PI/2+.033*cos(i*.41),.047*sin(i*.67),.081*sin(i*.88))
  spine.append(node)
  if i%7==2:
   glow(g,Vector3(2.2*sin(i*.6),2.1*cos(i*.6),-1.4*i),"db6869",1.58,8.8)
 var erythrocyte:=StandardMaterial3D.new()
 erythrocyte.albedo_color=Color("772830")
 erythrocyte.roughness=.71
 var disc:=red_disc()
 for j in 170:
  var cell=prop(g,disc,Vector3.ZERO,erythrocyte)
  cell.scale=Vector3(1.+.17*sin(j*2.7),.64,.94+.15*cos(j*2.73))
  blood.append(cell)
 var b=bug.duplicate()
 g.add_child(b)
 b.position=Vector3(0,-.94,-47.6)
 b.scale=Vector3.ONE*5.2
 b.rotation.x=.10
 vessel_louse=b
 vessel_head=b.get_child(head.get_index())
 # Real source texture already shipped with the vessel set; wrap it in
 # local coordinates so the grain follows every jaw and shell segment.
 var carapace:=StandardMaterial3D.new()
 carapace.albedo_texture=preload("res://art/surface914/bark.jpg")
 carapace.albedo_color=Color("a37971")
 carapace.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 carapace.uv1_triplanar=true
 carapace.uv1_scale=Vector3.ONE*5.2
 carapace.roughness=.72
 var edges:=carapace.duplicate() as StandardMaterial3D
 edges.albedo_color=Color("76545b")
 var eyes:=StandardMaterial3D.new()
 eyes.albedo_color=Color("341e27")
 eyes.roughness=.48
 for i in range(49):
  var surface=b.get_child(i) as MeshInstance3D
  if surface:surface.material_override=carapace if i%7<3 else edges
 for i in vessel_head.get_child_count():
  var surface=vessel_head.get_child(i) as MeshInstance3D
  if surface:surface.material_override=eyes if i in [1,4] else carapace
 glow(g,Vector3(-2.4,1.65,-44.9),"f2a791",1.95,6.6)
 glow(g,Vector3(1.7,-.34,-49.1),"775484",2.05,5.6)
 # A small recessed aperture behind its paired mouthparts, not another image.
 # The mouth is a receding tunnel, not a black sticker pasted on the head.
 var tunnel_material:=edges.duplicate() as StandardMaterial3D
 tunnel_material.albedo_color=Color("694349")
 tunnel_material.cull_mode=BaseMaterial3D.CULL_DISABLED
 tunnel_material.emission_enabled=true
 tunnel_material.emission=Color("4a2736")
 tunnel_material.emission_energy_multiplier=.24
 var rail:=SurfaceTool.new()
 rail.begin(Mesh.PRIMITIVE_TRIANGLES)
 var mouth_loops=[Vector3(.126,.071,.202),Vector3(.115,.065,.185),Vector3(.090,.051,.157),Vector3(.069,.048,.129)]
 for depth in range(mouth_loops.size()-1):
  for i in 16:
   for idx in [Vector2i(i,depth),Vector2i(i+1,depth),Vector2i(i+1,depth+1),Vector2i(i,depth),Vector2i(i+1,depth+1),Vector2i(i,depth+1)]:
    var angle=TAU*idx.x/16.
    var section:Vector3=mouth_loops[idx.y]
    var wave:=1.+.055*cos(angle*5.+idx.y*.64)
    rail.set_uv(Vector2(idx.x/16.,idx.y/3.))
    rail.add_vertex(Vector3(cos(angle)*section.x*wave,-.016+sin(angle)*section.y*wave,section.z+.006*cos(angle*3.1)*(1.-idx.y/4.)))
 rail.generate_normals()
 var gullet=prop(vessel_head,rail.commit(),Vector3.ZERO,tunnel_material)
 var back=orb(vessel_head,0,-.017,.120,.148,.111,.011,"120916")
 for n in [gullet,back]:n.set_meta("keep",true)
 back.material_override=ink(Color("160b16"))
 vessel_probe=grp(vessel_head,Vector3(0,-.015,.171))
 vessel_jaws=[vessel_head.get_child(3),vessel_head.get_child(6)]
 for jaw in vessel_jaws:vessel_jaw_base.append(jaw.position)
 vessel_scan=STONE_LOUSE.dress(b,"vessel",head.get_index())
 preserve_914_look=false
var gnawers=[]
var berlin_square:Node3D
func berlin(g):
 scavenger1405=preload("res://press/micro1405.gd").new()
 g.add_child(scavenger1405)
 scavenger1405.setup(true)
 # A solid door opens only after the camera enters the shadow of the passage.
 berlin_shutter=grp(g,Vector3(-1.11,1.49,8.48))
 box(berlin_shutter,1.09,0,0,2.18,2.98,.14,"483547","old_wood_floor")
 for i in 3:
  box(berlin_shutter,1.09,-.96+i*.96,.093,2.10,.14,.12,"533449","old_wood_floor")
 box(berlin_shutter,1.94,.04,.12,.17,.28,.14,"514939")
 # The mouth joins the shadow of a masonry passage. It does not open on a white horizon.
 for side in [-1,1]:
  box(g,1.43*side,1.52,9.70,.52,3.10,3.20,"34273b","mossy_brick")
  box(g,1.13*side,1.57,8.06,.31,3.19,.47,"514153","mossy_brick")
 box(g,0,3.13,9.69,3.41,.45,3.28,"30263a","mossy_brick")
 box(g,0,-.151,9.91,3.42,.28,4.0,"483747","stone_floor")
 for i in range(-9,10):
  for j in 9:
   var b=box(g,i*1.13+.56*(j%2),j*.52+.26,-4,1.117,.51,.51,["dec3a8","abb6be","ccc9b8"][posmod(i+j,3)],"mossy_brick")
   masonry.append([b,b.position])
   if abs(b.position.x)<4.03:
    var emulsion=StandardMaterial3D.new()
    emulsion.albedo_texture=preload("res://art/potsdam.jpg")
    emulsion.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    emulsion.uv1_scale=Vector3(1.117/8.5,.51/5.6667,1.)
    emulsion.uv1_offset=Vector3(.5+(b.position.x-.5585)/8.5,.5-(b.position.y+.255-2.34)/5.6667,0)
    panel(b,Vector3(0,0,.257),1.117,.51,emulsion)
 for i in 5:
  var moth=bug.duplicate()
  g.add_child(moth)
  moth.scale=Vector3.ONE*(.53+i*.06)
  gnawers.append(moth)
 for s in [-1,1]:glow(g,Vector3(s*3,2,-6),"ffc79a",2.2,7)
 berlin_square=preload("res://press/claude/berlin_square.gd").new()
 g.add_child(berlin_square)
 berlin_square.setup(gnawers,masonry)
 var folio_photo:=preload("res://art/dictionary915/hughes_1903_v2_scan-023.jpg")
 # A proper printed exhibit, then the same scan on the physical dictionary leaf.
 box(g,0,2.6,-16.10,3.35,4.64,.17,"644636","old_wood_floor")
 berlin_scan=panel(g,Vector3(0,2.6,-15.99),3.07,4.36,folio_mat(folio_photo))
var folio_maps=[]
var folio_turn: Node3D
var real_folio_materials: Array[Material]=[]
func folio_mat(image:Texture2D)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=image
 m.albedo_color=Color("f7e9d2")
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.roughness=1.
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 return m
func edition(g):
 # Boston Public Library scan; facing print pages 380 and 381.
 real_folio_materials=[
  folio_mat(preload("res://art/dictionary915/hughes_1903_v2_scan-021.jpg")),
  folio_mat(preload("res://art/dictionary915/hughes_1903_v2_scan-022.jpg")),
  folio_mat(preload("res://art/dictionary915/hughes_1903_v2_scan-023.jpg")),
  folio_mat(preload("res://art/dictionary915/hughes_1903_v2_scan-024.jpg"))]
 box(g,0,-.26,0,15,.52,20,"bc9066","old_wood_floor")
 for s in [-1,1]:
  box(g,s*1.61,.12,0,3.21,.2,4.58,"792838")
  box(g,s*1.61,.274,0,3.12,.19,4.4,"ffe9bf")
  var plane=panel(g,Vector3(s*1.61,.383,0),3.07,4.36,real_folio_materials[1 if s<0 else 2])
  plane.rotation.x=-PI/2
  if s==1:paper=plane
  var map_tex: Texture2D=preload("res://press/chart0.png") if s<0 else preload("res://press/chart1.png")
  var map_leaf=grp(g,Vector3(s*1.61,.392,0))
  var backing=panel(map_leaf,Vector3.ZERO,3.07,4.36,folio_mat(preload("res://press/grid3.png")))
  backing.rotation.x=-PI/2
  var atlas_mat:=folio_mat(map_tex)
  atlas_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  atlas_mat.alpha_scissor_threshold=.43
  var atlas_leaf=panel(map_leaf,Vector3(0,.014,0),3.07,4.36,atlas_mat)
  atlas_leaf.rotation.x=-PI/2
  map_leaf.hide()
  folio_maps.append(map_leaf)
 for i in 7:
  var leaf=grp(g,Vector3(0,.41+.003*i,0))
  var q=panel(leaf,Vector3(1.56,0,0),3.11,4.39,real_folio_materials[(i+2)%4])
  q.rotation.x=-PI/2
  leaves.append(leaf)
 folio_turn=grp(g,Vector3(0,.419,0))
 var final_leaf=panel(folio_turn,Vector3(1.558,0,0),3.108,4.365,real_folio_materials[2])
 final_leaf.rotation.x=-PI/2
 folio_turn.hide()
 glow(g,Vector3(-3,3,1),"ffb359",6,8)
var shreds=[]
var messages=[]
var vessel_louse: Node3D
var vessel_head: Node3D
var vessel_probe: Node3D
var vessel_jaws=[]
var vessel_jaw_base=[]
var leaves=[]
const CONTINUITY_915=preload("res://press/continuity915.gd")
const CAMERA_CONTACT=preload("res://press/physical14.gd")
func frame(p,aim,f=70.,roll=0.):
 eye.position=p
 eye.look_at(aim)
 eye.fov=f
 if started:
  var radius=.78 if timer<103.97 else (.12 if current_set==-5 else .28)
  eye.translate_object_local(Vector3(offset.x*radius,0,-offset.y*radius*.5))
  eye.rotate_object_local(Vector3.UP,-look.x)
  eye.rotate_object_local(Vector3.RIGHT,-look.y)
  eye.rotate_object_local(Vector3.BACK,roll)
 if timer>=103.97 and current_set>=0 and cutaways.has(current_set):
  eye.global_position=CAMERA_CONTACT.camera_clear(eye.global_position,cutaways[current_set].body)
func draw_take(t):
 # One clock for every shader: seeking to a moment always gives the same picture.
 RenderingServer.global_shader_parameter_set("ww360_time",t)
 # Preserve geometric contact at the lens instead of clipping the puddle
 # before the feet give way; the near plane restores for every other shot.
 eye.near=lerpf(.05,.014,smoothstep(8.87,9.12,t)*(1.-smoothstep(9.28,9.65,t)))
 if is_instance_valid(first_link1320) and (not started or t>=.67):first_link1320.stop()
 cue_audio(t)
 storm1240.contact_sound(t,started and voice.playing and not paused and not scanning and not gallery_mode)
 if is_instance_valid(bench_receiver):bench_receiver.sample(t,started and film and voice.playing)
 inserts.update_time(t)
 if pvz_reprise or (film and started and ((t>=141.86 and t<144.20) or (t>=935.35 and t<941.25))):
  if not pvz_reprise:
   pvz_reprise=preload("res://press/pvz_reprise.gd").new()
   add_child(pvz_reprise)
   pvz_reprise.setup()
  pvz_reprise.sample(t if film and started else 0.)
 # Water now lives in world-space fog and particles, not an overlay.
 undertow.hide()
 if t<9.24 or t>=17.80:sea_performance.stop_audio()
 if t>=103.97:
  sky_light.shadow_enabled=false
  long_take(t)
  if not is_instance_valid(snail):
   snail=preload("res://press/claude/snail_mail.gd").new()
   concert.add_child(snail)
   snail.setup()
  snail.sample(self,t)
  if started and not quick:PREHEAT.run(t)
  _clock_sound_sample(t)
  return
 _clock_sound_stop()
 restore_intro()
 dissolve(t,[.67,9.24,17.8,50.65,61.36,78.16,87.39])

 var n=-1 if t<0.67 else (0 if t<9.24 else (1 if t<17.8 else (2 if t<50.65 else (3 if t<61.36 else (4 if t<78.16 else (5 if t<87.39 else 6))))))
 var live=started and n==-1 and is_instance_valid(first_link1320)
 chunk.visible=n==-1
 field.visible=n>=0 or live
 for j in 7:setlist[j].visible=j==n or (j==0 and live)
 sky_light.shadow_enabled=n==2
 var env=eye.environment
 env.fog_enabled=n in [0,2,4,5]
 var c=Color(["101c39","5d7d99","8053bc","080621","500620","ee9b7a","23132c"][max(n,0)])
 var lightning=0.
 for stroke in [3.6,4.7,4.94,8.94,13.92,15.2,31.9]:
  lightning+=maxf(0.,1.-abs(stroke-t)*8.)
 if n==2:c=c.lerp(Color("363052"),smoothstep(49.48,50.65,t))
 if n==3:c=Color("363052").lerp(c,smoothstep(50.65,51.61,t))
 if n==5:c=Color("170d1b").lerp(Color("c9b6b4"),smoothstep(78.50,79.48,t))
 env.background_color=c.lerp(Color.WHITE,lightning*.73)
 env.fog_light_color=env.background_color
 env.fog_depth_end=22 if n==0 else 41
 sky_light.light_energy=.16 if live else ([.16,1.3,1.24,.5,.5,1.18,1.1][max(0,n)]+lightning*3)
 if n==5:sky_light.light_energy*=lerpf(.18,1.,smoothstep(78.30,79.20,t))
 env.ambient_light_energy=.18 if n==0 else .58
 physical_weather.submersion(env,sky_light,t,n)
 match n:
  -1:
   _sample_crt_pigeon(t)
   mouse_on=Rect2(202,124,65,33).has_point(pointer)
   crt.material_override=browser
   browser.albedo_texture=preload("res://art/desktop1414/crt-hover.png") if mouse_on else preload("res://art/desktop1414/crt-open.png")
   arrow.visible=t<.8
   arrow.position=crt.position+Vector3((pointer.x/512.-.5)*1.56+.033,(.5-pointer.y/360.)*1.12-.044,.009)
   var f=smoothstep(.03,1.2,t)
   if live:
    first_link1320.play(t,browser.albedo_texture,Vector3(-.57,1.56,5.1),Vector3(.35,1.17,-5.7))
    crt.material_override=first_link1320.mat
    arrow.visible=t<.21
    rainart.run(t)
    physical_weather.sample_rain(t,rain,eye.global_position)
    var through=smoothstep(.13,.652,t)
    var lookat=Vector3(-29,10.75,16.79).lerp(crt.global_position+Vector3(0,0,.72),through)
    frame(lookat,crt.global_position,lerpf(58.,54.,through))
   else:frame(Vector3(-29,10.75,16.79-f*.75),crt.position,58.-f*11.)
  0:
   _sample_crt_pigeon(1.)
   var late=setlist[0].get_node_or_null("BriefcaseAcrossRain")
   if late:late.sample(t)
   rainart.run(t)
   var comfort:=_wide_comfort and is_instance_valid(_wide_xr) and _wide_xr.has_method("is_active") and bool(_wide_xr.is_active())
   var fall:=storm1240.fall_shot(t,comfort)
   frame(fall[0],fall[1],fall[2],fall[3])
   storm1240.street(t)
   puddle917.set_shader_parameter("story",t)
   puddle917.set_shader_parameter("flare",.08*lightning)
   physical_weather.sample_rain(t,rain,eye.global_position)
  1:
   storm_shot(t,lightning)
   wake_lighthouse.sample(t)

  2:
   street(t)
   update_street(t)
   early_periphery.sample_street(t)
   var old_web=setlist[2].get_node_or_null("OldWebStreet")
   if old_web:old_web.seek(t)
  3:
   tunnel.run(t)
   falling_index.set_shader_parameter("story",t)
   var d: float=t-50.65
   for i in index_paving.size():
    var block:=index_paving[i]
    var theta:=i*2.39996
    var radius:=1.52+.58*(i%4)+d*4.4
    block.visible=d<1.38
    block.position=Vector3(cos(theta)*radius,-6.5-i*.43-5.3*d-8.6*d*d,sin(theta)*radius)
    block.rotation=Vector3(.34*sin(i)+d*sin(i),theta,.24*cos(i)-d*.9)
   var y=-4.-d*6.45
   var join:=smoothstep(.0,.93,d)
   var keep:=Vector3(0.,-4.-9.46*d,0.)
   var pos=keep.lerp(Vector3(1.13*cos(t),y,1.13*sin(t)),join)
   var look=(keep+Vector3(.18,-4.70,-.25)).lerp(Vector3(sin(t*.72)*4,y-6,cos(t*.72)*4),join)
   var throat_in:=smoothstep(59.36,61.20,t)
   frame(pos.lerp(throat_eye(index_throat,t),throat_in),look.lerp(throat_aim(index_throat,t),throat_in),lerpf(lerpf(69.,84.,join),61.,throat_in),lerpf(lerpf(.826,d*.25,join),.035,throat_in))
  4:
   var u=t-61.36
   var z=2-u*3.26
   var current=smoothstep(73.40,77.82,t)
   var mouth_arrival=smoothstep(76.13,78.158,t)
   vessel_head.rotation.y=.095*sin(t*2.35)*(1.-mouth_arrival)
   # It clings to the stone in the current and chews; then the stone face opens.
   vessel_scan.pose(t,t*.09+.05*sin(t*.9),0.,vessel_head.rotation.y,1.-smoothstep(75.6,76.6,t))
   vessel_scan.mouth(lerpf(.30+.16*maxf(0.,sin(t*5.1)),1.04,smoothstep(75.0,77.0,t)))
   for i in vessel_jaws.size():
    var side=-1. if i==0 else 1.
    vessel_jaws[i].position=vessel_jaw_base[i]+Vector3(side*.069*mouth_arrival,-.030*mouth_arrival,0.)
   var gate:=vessel_probe.global_position
   var approach=Vector3(1.25*sin(u*.8),.9*cos(u),maxf(-40.1,z))
   # Continue through the mouth plane in the final fraction of a second.
   var inside=smoothstep(77.73,78.158,t)
   var target=gate+Vector3(.008+.061*inside,.002+.039*inside,lerpf(.14,-.105,inside))
   var pos=approach.lerp(gate+Vector3(.04,.04,4.0),current)
   pos=pos.lerp(target,mouth_arrival)
   var throat_out:=1.-smoothstep(61.72,62.88,t)
   var view:=Vector3(.6*cos(u),-.3,z-9).lerp(gate+Vector3.FORWARD*.19,current)
   # Once the optical center is inside the aperture, look down its axis.
   # The near focal point would otherwise end up beside the camera and
   # rotate it 43 degrees immediately before the forward-facing next set.
   var tunnel_eyeline:=smoothstep(77.70,78.147,t)
   var far_aim:Vector3=pos+Vector3(.06,.03,-6.41).normalized()*1.65
   view=view.lerp(far_aim,tunnel_eyeline)
   frame(pos.lerp(throat_eye(vessel_throat,t),throat_out),view.lerp(throat_aim(vessel_throat,t),throat_out),lerpf(72.-13.*current,61.,throat_out),lerpf(.18*cos(u*.78)*(1.-current),.035,throat_out))
   micro1405.sample(t)
   for j in blood.size():
    var b=blood[j]
    var a=j*2.4+t*.6
    var radius=1.6+1.9*sin(j*3.77)*sin(j*3.77)
    b.position=Vector3(radius*cos(a),radius*sin(a),3.-fposmod(j*3.3-u*2.22,72))
    b.rotation=Vector3(t+j,a,t*.4)
   for j in spine.size():spine[j].scale=Vector3.ONE*(1.+.025*sin(u*5.6-j*.55))
  5:
   var u=t-78.16
   # Keep to the right-hand side of the breach: the people of 1989 stay standing on the left.
   var aside:=lerpf(lerpf(2.4*cos(.59*u),3.12,smoothstep(1.35,4.7,u)),1.15,smoothstep(5.7,7.5,u))
   var from=Vector3(aside,1.67+.12*sin(5*u)*(1.-.5*smoothstep(4.,5.5,u)),6-1.85*u)
   var aim=Vector3(0,2,-6-u)
   # Once the wall falls, its documentary panel is the next page, not another portal.
   var read=smoothstep(85.40,87.36,t)
   var emerge=smoothstep(.04,1.29,u)
   var en=Vector3(.08,1.51,10.96-u*2.15).lerp(from,emerge)
   var look=Vector3(.14,1.54,4.55-u*2.).lerp(aim,emerge)
   frame(en.lerp(Vector3(0,2.6,-14.471),read),look.lerp(Vector3(0,2.6,-15.99),read),lerpf(lerpf(59.,65.,emerge),58.,read))
   scavenger1405.sample(t)
   # The camera clears the masonry frame before the retained inner gate opens.
   berlin_shutter.rotation.y=1.48*smoothstep(.14,.74,u)
   berlin_shutter.visible=u<1.53
   berlin_square.sample(t)
   for a in masonry:
    var p=a[1]
    var f=smoothstep(1.5,4.6,u-.19*abs(p.x)-.24*p.y)
    a[0].position=p+Vector3((1 if p.x>0 else -1)*(3.1+sin(p.y*6))*f,-(p.y-.27)*f*f,-4*f)
    a[0].rotation.z=f*sin(p.x*3)*3
  6:
   var u=t-87.39
   early_periphery.sample_room(t)
   for j in leaves.size():
    var f=smoothstep(j*.46,j*.46+1.3,u)
    leaves[j].rotation.z=f*PI
    leaves[j].visible=f>.002 and f<.998
   paper.material_override=real_folio_materials[2 if t<96.70 else 3]
   var map_turn=smoothstep(101.85,103.12,t)
   folio_turn.rotation.z=PI*map_turn
   folio_turn.visible=t>=101.85 and t<103.06
   folio_maps[0].visible=t>=102.72
   folio_maps[1].visible=t>=101.85
   var f=smoothstep(10.,16.6,u)
   var from=Vector3(2.1*sin(u*.46),5.5-2*f,3.8-.17*u)
   var aim=Vector3(1.5*sin(u*.29-1.7),0,-f)
   var opening=1.-smoothstep(87.39,88.62,t)
   from=from.lerp(Vector3(1.61,1.900,.001),opening)
   aim=aim.lerp(Vector3(1.61,.381,0),opening)
   var handoff=smoothstep(102.15,103.96,t)
   from=from.lerp(Vector3(0,2.,-.3),handoff)
   aim=aim.lerp(Vector3(.026,.381,-.338),handoff)
   frame(from,aim,lerpf(62-11*f,58.,maxf(opening,handoff)),.11*sin(.62*u)*(1.-maxf(opening,handoff)))

func shared_fall(t:float)->Vector2:
 # Same pitch and roll either side of the change of world. Down is down.
 var tilt:=smoothstep(15.62,17.63,t)
 var recover:=smoothstep(18.83,19.67,t)
 var pitch:=lerpf(lerpf(.13,-1.34,tilt),-.13,recover)
 var roll:=.026*sin((t-15.)*3.)+.145*smoothstep(16.13,17.54,t)*(1.-smoothstep(18.25,19.32,t))
 return Vector2(pitch,roll)

func point_on_pitch(p:Vector3,pitch:float)->Vector3:
 return p+Vector3(0,sin(pitch),-cos(pitch))*6.

var aquarium_crt:Node3D
var submarine1534:Sprite3D
var sea_duck1414:Node3D
var sea_performance=preload("res://press/sea_performance1330.gd").new()
var storm1240=preload("res://press/storm1240.gd").new()
var sea_noise1414:Image
var wake1004:Node3D

func sea_noise_at1414(pos:Vector2)->float:
 var dims:=sea_noise1414.get_size()
 var uv:=Vector2(pos.x/256.,pos.y/256.)*Vector2(dims)-Vector2(.5,.5)
 var p:=Vector2i(floori(uv.x),floori(uv.y))
 var dx:=uv.x-floorf(uv.x)
 var dy:=uv.y-floorf(uv.y)
 var a:=sea_noise1414.get_pixel(posmod(p.x,dims.x),posmod(p.y,dims.y)).r
 var b:=sea_noise1414.get_pixel(posmod(p.x+1,dims.x),posmod(p.y,dims.y)).r
 var c:=sea_noise1414.get_pixel(posmod(p.x,dims.x),posmod(p.y+1,dims.y)).r
 var d:=sea_noise1414.get_pixel(posmod(p.x+1,dims.x),posmod(p.y+1,dims.y)).r
 return lerpf(lerpf(a,b,dx),lerpf(c,d,dx),dy)

func duck_surface1414(x:float,z:float,u:float)->float:
 var p:=Vector2(x,z+42.)
 var tick:=u*1.6
 var w:=.56*sin(p.x*.62+p.y*.85+tick)+.28*sin(p.x*1.12-p.y*.52+tick*1.3)
 return w+sea_performance.wave_body(Vector2(x,z),u)+.62*sea_noise_at1414(p*.82+Vector2(tick*.3,tick*.7))+.22*sea_noise_at1414(p*1.83-Vector2.ONE*tick*.52)

func storm_shot(t:float,lightning:float):
 aquarium_crt.sample(t)
 submarine1534.sample(t)
 var u:=t-9.24
 var reveal:=.48*exp(-pow((t-11.78)/.30,2.))+.84*exp(-pow((t-13.35)/.48,2.))+.25*exp(-pow((t-14.72)/.37,2.))
 var submerge:=maxf(1.-smoothstep(9.72,10.43,t),smoothstep(15.77,16.53,t))
 sea_performance.place(t)
 sea_performance.sample(t,reveal,submerge)
 var skull:Vector3=sea_performance.bone_at("Skull")
 var wrist:Vector3=sea_performance.bone_at("WristR")
 sea_performance.place_sound(t,voice.playing and not paused and not scanning and not gallery_mode,skull)
 sea_duck1414.visible=t>=14.82 and t<16.45
 if sea_duck1414.visible:
  var recoil:=smoothstep(15.45,16.07,t)
  var dx:=9.68+(t-14.82)*.36+.84*recoil
  var dz:=-10.80-(t-14.82)*.18+1.83*recoil
  sea_duck1414.position=Vector3(dx,duck_surface1414(dx,dz,u)-.095,dz)
  sea_duck1414.rotation=Vector3(.14*sin(u*3.),-1.11+.18*sin(u*1.5),-.11*sin(u*2.7+.3)+.58*recoil)
 var motion_traits:=shared_fall(t)
 var emerge:=smoothstep(9.24,10.36,t)
 var quiet_motion:=_wide_comfort and is_instance_valid(_wide_xr) and _wide_xr.has_method("is_active") and bool(_wide_xr.is_active())
 var platform:=.14*sin(u*1.42)+.08*sin(u*3.1)
 var above:=Vector3(.22*sin(u*.87),1.86+platform,2.-.54*u)
 above.y-=(1.34 if quiet_motion else 2.12)*(1.-emerge)
 above.y-=(.32 if quiet_motion else .88)*sin(PI*smoothstep(9.24,9.82,t))
 var hit:=smoothstep(15.49,15.72,t)
 var thrown:=smoothstep(15.63,16.16,t)
 var bridge:=smoothstep(16.52,17.79,t)
 var force:=.46 if quiet_motion else 1.
 # The bow of the oncoming swell bumps the viewer upward, then the
 # breaking face throws them aft. The resulting drop is monotonic.
 var lift:=.46*hit*(1.-smoothstep(15.73,15.93,t))
 var fall_from_crest:=smoothstep(15.65,16.02,t)
 above+=Vector3(.98*thrown,(lift-3.52*fall_from_crest),3.00*thrown)*force
 var d:=maxf(0.,t-15.69)
 var sink:=Vector3(1.13*(1.-bridge)*force,1.63-(2.70 if quiet_motion else 4.77)*d,-2.61-.50*(t-17.8)+2.35*(1.-bridge)*force)
 var p:=above.lerp(sink,smoothstep(16.04,16.36,t))
 var over_eye:=duck_surface1414(p.x,p.z,u)-p.y
 # Beer-Lambert look must follow water depth relative to the moving crest,
 # including the first moment when the camera is wet but still above y=0.
 var wet_lens:=smoothstep(-.040,.50,over_eye)*smoothstep(15.66,15.77,t)
 var lens_medium:=maxf(.86*(1.-smoothstep(9.33,9.98,t)),wet_lens)
 sea_performance.medium(maxf(submerge,wet_lens))
 for m in ocean:
  m.set_shader_parameter("time",u)
  m.set_shader_parameter("flash",(.026*lightning+.11*reveal)*(1.-.91*wet_lens))
  m.set_shader_parameter("under",lens_medium)
 wake1004.seek(t,p)
 var boat_x:=6.6+u*.36
 var boat_z:=-26.0+.19*u
 storm1240.storm(t,p,duck_surface1414(boat_x,boat_z,u),skull,wrist)
 var locate:=smoothstep(10.24,12.41,t)
 var reveal_view:=Vector3(-5.4,6.0,-71.).lerp(skull+Vector3(1.7,-8.8,.0),locate)
 if t<10.38:
  var reflected=p+(point_on_pitch(p,lerpf(-1.19,-.895,smoothstep(9.25,9.66,t)))-p).rotated(Vector3.UP,-.195)
  frame(p,reflected.lerp(p+p.direction_to(reveal_view)*6.,emerge),lerpf(66.,72.,emerge),.025*sin(u*2.62)*emerge)
  return
 var retreat:=smoothstep(15.32,15.89,t)
 var fall:=smoothstep(15.82,17.40,t)
 var near_wave:=Vector3(-3.65,1.9,-17.)
 var look:=reveal_view.lerp(near_wave,retreat).lerp(point_on_pitch(p,motion_traits.x),fall)
 var shock:=smoothstep(15.704,15.802,t)*(1.-smoothstep(15.91,16.29,t))
 var downstrike:=smoothstep(15.685,15.838,t)*(1.-smoothstep(16.09,16.83,t))
 var catch_axis:Vector3=(look-p).normalized().cross(Vector3.UP).normalized()
 look=p+(look-p).rotated(catch_axis,-.53*downstrike*force)
 var roll:=.014*sin(u*1.7)+force*.27*shock
 frame(p,look,lerpf(lerpf(72.,76.,locate),69.,fall),lerpf(roll,motion_traits.y,smoothstep(16.02,16.80,t)))

func street(t,market_walk:bool=false):
 var u=t-17.8
 var alive=17.8+walk_clock if market_walk else t
 page_migration.sample(alive-17.8)
 sky_light.shadow_enabled=true
 var z=3-2.27*min(u,14.)-.73*max(0.,u-14.)
 var p=Vector3(1.2*sin(u*.73),1.64+.052*sin(10*u),z)
 var aim=Vector3(0,2,z-9.)
 var roll=.025*sin(u*2.3)
 if t<22:aim.y+=4.2*(1.-smoothstep(17.8,22,t))
 var run=clampf((t-23.)/9.,0.,1.)
 pony.position=horse_path(t)
 pony.visible=t>=21.8 and (t<32. if market_walk else t<42.4)
 rider.frame=int(t*21.)%15

 if t>25 and t<32 and not dodge:
  p.x*=1.-run
  var carry=smoothstep(29.95,32.,t)
  var horse_aim=Vector3(pony.position.x*.63,1.36,pony.position.z)
  aim=horse_aim.lerp(Vector3(0.,.77,-33.1),carry)
 if t>=32:
  var f=smoothstep(32.,43.,t)
  bug.visible=true
  LOUSE_WALK.place(bug,street_scan,t)
  p=Vector3(1.83*cos(t*.91),1.74-f*.91,-28.3-f*6.6)
  aim=bug.position+Vector3.UP*.43
  if t<33.2:
   var meet=smoothstep(32.,33.2,t)
   p=Vector3(0.,1.64,-28.92).lerp(p,meet)
   aim=Vector3(0.,.77,-33.1).lerp(aim,meet)
  if t>35. and t<43.:
   var zoom=sin((t-35.)*PI/8.)
   p=p.lerp(bug.position+Vector3(1.63,.88,1.41),zoom*.74)
  if t>44.52:
   var v=smoothstep(44.52,49.12,t)
   var d=clampf(t-49.12,0.,1.53)
   p=Vector3(-1.82*(1-v),.86+v*.85-3.1*d*d,-34.9-2.5*v)
   aim=Vector3(.18,-v*3.-3.1*d*d,-37.5-1.14*v)
   roll+=d*.54
 else:
  if not market_walk:
   # The louse is already moving out of the mist on the same road. Keep
   # the timed camera discovery at 32.00, but do not switch on its body.
   bug.visible=true
   LOUSE_WALK.place(bug,street_scan,t)
  else:
   bug.visible=false
 # Debris belongs to this single event, even on a seek before the attacker arrives.
 louse_meal.sample(t)
 if t<19.52:
  var fall:=clampf(t-17.8,0.,1.05)
  var recovering:=smoothstep(18.92,19.52,t)
  var traits:=shared_fall(t)
  # Start at the depth velocity from the previous shot, then carry
  # consistently forward until the footfall and the standing stride join.
  var carry:float=1.77*u*pow(1.-clampf(u/1.72,0.,1.),2.)
  var drop:=Vector3(0.,8.34-4.85*fall-2.42*fall*fall,z+carry)
  if t>=18.85:
   drop.y=.58-.112*sin(PI*smoothstep(18.85,19.14,t))
  p=drop.lerp(p,recovering)
  aim=point_on_pitch(p,traits.x).lerp(aim,recovering)
  roll=lerpf(traits.y,roll,recovering)
 frame(p,aim,69.+run*5,roll)
 for a in slabs:
  var d=max(0.,t-48.84-a[1].distance_to(Vector3(.1,0,-38.8))*.094)
  a[0].position=a[1]+Vector3(0,-5.4*d*d,0)
  a[0].rotation.x=d*sin(a[1].x+1)*2.1
 bug.position.y-=5.4*pow(maxf(0,t-49.),2)
 for j in runners.size():
  var unit=runners[j]
  var dir=1 if j%2 else -1
  var kind=j%3
  var cycle=actors99[kind]
  var phase=alive*2.15+j*.36
  # These sprites are drawn head-on, not in side profile: they run out
  # of the distance and pass the observer rather than moonwalking away.
  var arrive=16.95+j*.79
  var pos=Vector3(dir*(2.99+.39*sin(j*12.3+(t-arrive)*.57)),0,-27.5+(t-arrive)*(2.12+float(j%4)*.26))
  if market_walk:
   var elapsed=walk_clock-(j*.92+.55)
   pos=Vector3(dir*(2.75+.28*sin(elapsed*.67+j)),0,-34.+elapsed*(1.85+float(j%4)*.29))
  if j<3 and not market_walk:
   var delta=t-[20.72,22.64,24.3][j]
   pos=Vector3(dir*(2.76-.62*sin(delta*.93)),0,[-7.8,-12.1,-16.3][j]+2.40*delta)
  # Stay on the street side of the stall and arch pier, including the sprite width.
  var stall=smoothstep(-17.2,-14.5,pos.z)*(1.-smoothstep(-10.0,-7.0,pos.z))
  var arch=smoothstep(-22.7,-20.4,pos.z)*(1.-smoothstep(-18.0,-15.8,pos.z))
  var clearance=2.28-.82*maxf(stall if dir==1 else 0.,arch)
  pos.x=dir*minf(absf(pos.x),clearance+.12*sin(j*3.1+t*.69))
  # No distance-based invisibility. The cast keeps their physical paths,
  # passes the viewer and exits along the rear road into its fog.
  if not market_walk:
   var aside:=1.-smoothstep(.85,2.4,absf(pos.z-p.z))
   var space:=minf(clearance+.17,maxf(absf(pos.x),absf(p.x)+.98)) if signf(pos.x)==signf(p.x) else absf(pos.x)
   pos.x=lerpf(pos.x,dir*space,aside)
  unit.visible=pos.z>(-49. if market_walk else -43.) and pos.z<(15. if market_walk else 20.7)
  if not unit.visible:continue
  var hop=pow(abs(sin(phase*PI)),1.6) if kind==0 else 0.
  unit.texture=cycle[2 if hop>.47 else int(phase*(11 if kind==2 else 2))%(11 if kind==2 else 2)]
  unit.flip_h=false
  unit.pixel_size=[1.43,1.04,1.68][kind]/unit.texture.get_height()
  unit.position=pos+Vector3.UP*(.5*unit.texture.get_height()*unit.pixel_size+.42*hop+.018)
 for j in messages.size():
  var drift=4.8*sin(j*2.399+alive*(.43+.13*(j%3))) if market_walk else fposmod(j*6.4+t*(2+j%3),17)-8.5
  messages[j].position=Vector3(drift,2.64+.57*sin(alive+j)+j%3,-j*3.1)
 for a in papers:
  a[0].position=a[1]+Vector3(sin(alive+a[1].z)*4,cos(alive+a[1].x)*1.42,sin(alive*.6)*4)
  a[0].rotation=Vector3(.22*sin(alive),.4*cos(alive+a[1].z),.13*cos(alive*2))
func build_reader():
 shade99=ColorRect.new()
 shade99.color=Color(.031,.043,.06,.82)
 shade99.size=Vector2(1280,720)
 add_child(shade99)
 shade99.hide()
 reader_chrome918=preload("res://press/reader_chrome918.gd").new()
 reader_chrome918.name="ReaderChrome"
 add_child(reader_chrome918)
 reader_chrome918.setup()
 poster.move_to_front()
 poster.position=Vector2(110,55)
 poster.size=Vector2(1060,561)
 poster.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 tag_text.move_to_front()
 tag_text.position=Vector2(123,631)
 var reader_status:=StyleBoxFlat.new()
 reader_status.bg_color=Color("202b33f5")
 reader_status.border_color=Color("506967")
 reader_status.set_border_width_all(1)
 for edge in [SIDE_LEFT,SIDE_RIGHT]:reader_status.set_content_margin(edge,9.)
 for edge in [SIDE_TOP,SIDE_BOTTOM]:reader_status.set_content_margin(edge,4.)
 tag_text.add_theme_stylebox_override("normal",reader_status)
 tag_text.remove_theme_constant_override("outline_size")
 tag_text.hide()
 highlight.move_to_front()
 highlight.text="Открыть"
 highlight.add_theme_constant_override("outline_size",0)
 arrow99=TextureRect.new()
 arrow99.texture=preload("res://press/arrow.png")
 arrow99.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 arrow99.size=Vector2(27,34)
 add_child(arrow99)
 arrow99.hide()
 for a in sheet_pool:a[0].set_meta("caption","Wikipedia")
 for obj in cityart.get_children():
  if obj.has_meta("caption"):sheet_pool.append([obj,0,1.])
var mini=false
var mini_until=0
var was_scanning=false
var article_title=""
func freeze_reader(state):
 mini=false
 scanning=state
 reading_page=false
 for track in stems+[voice,effect]+_authored_effects():track.stream_paused=state or gallery_mode
 poster.modulate.a=0.
 shade99.hide()
 tag_text.visible=state
 tag_text.text="Выбор страницы  ·  Esc: продолжить"
 layout_reader_status(false)
 arrow99.visible=state
 highlight.hide()
 if idle<=0:mouse_xy=Vector2(640,360)
 idle=1. if state else 0.
 sync_reader918()
func open_reader(obj):
 poster.texture=obj.material_override.albedo_texture
 if poster.texture.resource_path in ["res://art/cohl.jpg","res://art/silent.jpg"]:
  var still=AtlasTexture.new()
  still.atlas=poster.texture
  var cell=Vector2(poster.texture.get_size())/8.
  var uv=obj.material_override.uv1_offset
  still.region=Rect2(Vector2(floor(uv.x*8.),floor(uv.y*8.))*cell,cell)
  poster.texture=still
 article_title=obj.get_meta("caption","Архив")
 visited[poster.texture.get_instance_id()]=true
 preview()
func preview():
 mini=true
 mini_until=Time.get_ticks_msec()+8500
 var expand:=1.+.38*small_reader_window()
 poster.size=Vector2(265,154)*expand
 poster.position=Vector2(1259,694)-poster.size
 poster.modulate.a=1.
 sync_reader918()
func dismiss_preview():
 mini=false
 poster.modulate.a=0.
 highlight.hide()
 chosen=null
 sync_reader918()
func small_reader_window()->float:
 if DisplayServer.get_name()=="headless":return 0.
 var window_size:=Vector2(get_window().size)
 return clampf((960.-minf(window_size.x,window_size.y*16./9.))/480.,0.,1.)
func layout_reader_status(full:bool):
 tag_text.position=Vector2(123,627) if full else Vector2(26,656)
 tag_text.add_theme_font_size_override("font_size",roundi(16.+11.*small_reader_window()))
 tag_text.reset_size()
func sync_reader918():
 if is_instance_valid(reader_chrome918):
  reader_chrome918.present(poster.modulate.a>.5 and poster.texture!=null,reading_page,poster.get_rect(),article_title)
func refresh_reader():
 if reading_page:return
 if mini and not scanning and Time.get_ticks_msec()>mini_until:
  dismiss_preview()
 if mini and idle>0 and poster.get_rect().has_point(mouse_xy):
  arrow99.visible=true
  arrow99.position=mouse_xy
  highlight.hide()
  return
 arrow99.hide()
 arrow99.position=mouse_xy
 highlight.hide()
 if not scanning and idle<=0.:return
 chosen=pick_page(mouse_xy)
 if chosen==null:return
 arrow99.show()
 highlight.text="Увернуться" if chosen==rider else ("Привет!" if chosen is Sprite3D or chosen.has_meta("role") else "Открыть")
 highlight.position=(mouse_xy+Vector2(25,18)).min(Vector2(1110,611))
 highlight.show()
func pick_page(xy):
 if veil.visible:return null
 var ray=eye.project_ray_normal(xy)
 var best=48.
 var match99=null
 if timer>=103.97 and current_set>=0:
  for col in cutaways[current_set].body.get_children():
   if col.disabled or not col.shape is BoxShape3D:continue
   var local=col.to_local(eye.global_position)
   var size=col.shape.size
   var h=AABB(-size*.5,size).intersects_ray(local,col.global_basis.inverse()*ray)
   if h!=null:best=min(best,eye.global_position.distance_to(col.to_global(h))+.025)
 if timer>17.8 and timer<50.65:
  var face=eye.global_basis.z.slide(Vector3.UP).normalized()
  for guest in runners:
   if not guest.is_visible_in_tree():continue
   var intersect=Plane(face,guest.global_position).intersects_ray(eye.global_position,ray)
   if intersect==null:continue
   var relative=(intersect-guest.global_position)/guest.pixel_size
   var uv=Vector2(relative.dot(Vector3.UP.cross(face))*(-1 if guest.flip_h else 1),-relative.y)+guest.texture.get_size()*.5
   if Rect2(Vector2.ZERO,guest.texture.get_size()).has_point(uv) and guest_masks[guest.texture].get_pixelv(Vector2i(uv)).a>.5:
    if eye.global_position.distance_to(intersect)<best:
     best=eye.global_position.distance_to(intersect)
     match99=guest
 if timer>22. and timer<32. and mount.is_visible_in_tree():
  var normal=eye.global_basis.z.slide(Vector3.UP).normalized()
  var d=Plane(normal,rider.global_position).intersects_ray(eye.global_position,ray)
  if d!=null:
   var delta=d-rider.global_position
   var px=int(150+delta.dot(Vector3.UP.cross(normal))/rider.pixel_size)
   var py=int(100-delta.y/rider.pixel_size)
   if eye.global_position.distance_to(d)<best and px>=0 and px<300 and py>=0 and py<200 and horse_alpha.get_pixel(rider.frame*300+px,py).a>.5:
    best=eye.global_position.distance_to(d)
    if timer>26. and not dodge:match99=rider
 var studio=null
 if timer>=103.97 and current_set>=0:studio=cutaways[current_set].get_node("Studio")
 elif timer>=17.8 and timer<50.65:studio=cityart
 elif timer<9.24:studio=rainart
 if studio:
  var people=studio.get_children()
  if timer>=103.97 and current_set>=0:people.append_array(cutaways[current_set].get_node("Decor").get_children())
  for obj in people:
   if not obj.has_meta("role") or not obj.is_visible_in_tree():continue
   if not obj.get_meta("role").begins_with("Characters_") and obj.get_meta("role") not in ["worker","Rabbit-Low","Hawk","Pigeon","rat","butterfly","Horse"]:continue
   var h=obj.get_meta("height")
   var delta=obj.global_position+Vector3.UP*h*.52-eye.global_position
   var d=delta.dot(ray)
   if d<=0 or d>best:continue
   var err=delta-ray*d
   if abs(err.y)<h*.54 and err.slide(Vector3.UP).length()<h*.32:
    best=d
    match99=rider if obj==mount else obj
 for entry in (sheet_pool if timer<103.97 else sheets99):
  var o=entry[0] if entry is Array else entry
  if not o.is_visible_in_tree() or abs(o.global_basis.determinant())<.000001:continue
  var direction=o.global_basis.inverse()*ray
  if abs(direction.z)<.00001:continue
  if direction.z>0 and o.material_override.cull_mode==BaseMaterial3D.CULL_BACK:continue
  var local=o.to_local(eye.global_position)
  var d=-local.z/direction.z
  if d<.05 or d>=best:continue
  var hit=local+direction*d
  if abs(hit.x)<=o.mesh.size.x*.5 and abs(hit.y)<=o.mesh.size.y*.5:
   best=d
   match99=o
 return match99
func capture():
 var ts=[0.,3.,7.9,10.,14.,17.,19.,23.,29.6,31.4,34.,42.,47.,49.95,53.,63.,74.,79.,83.,89.,97.,103.]
 if "--movie" in OS.get_cmdline_user_args():
  ts.clear()
  for cut in [[0.,2.],[6.5,9.25],[12.,17.75],[27.,33.],[47.,52.],[63.,65.],[81.,84.],[95.,97.]]:
   for i in roundi((cut[1]-cut[0])*12):ts.append(cut[0]+i/12.)
 for i in ts.size():
  started=ts[i]>0
  draw_take(ts[i])
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_jpg("/tmp/take/%04d.jpg"%i,.91)
 get_tree().quit()
func verify():
 quick=false
 var click=InputEventMouseButton.new()
 click.button_index=1
 click.pressed=true
 pointer=Vector2(45,64)
 _input(click)
 print("MISSED ",not started)
 pointer=Vector2(235,141)
 _input(click)
 print("PLAYBACK ",voice.playing," ",voice.stream.get_length())
 var key=InputEventKey.new()
 key.pressed=true
 key.physical_keycode=KEY_ESCAPE
 _input(key)
 print("PAUSE ",voice.stream_paused)
 _input(key)
 var probe98=SphereShape3D.new()
 probe98.radius=.18
 var hits=0
 for i in 1040:
  timer=i*.1
  draw_take(timer)
  if not eye.global_transform.is_finite():print("BAD ",i)
  if pick_page(Vector2(640,360))!=null:hits+=1
 print("PAGE ",hits)
 key.physical_keycode=KEY_G
 _input(key)
 walk_market(.02)
 print("MARKET ",gallery_mode and voice.stream_paused and market_floor(Vector3(-8.,1.,-10.)))
 _input(key)
 key.physical_keycode=KEY_ESCAPE
 timer=238.
 draw_take(timer)
 mouse_xy=eye.unproject_position(cutaways[5].find_children("*","MeshInstance3D",true,false).filter(func(o):return o.get_meta("caption","").begins_with("После"))[0].global_position)
 idle=1.
 _input(click)
 print("MINI ",mini and not voice.stream_paused)
 var right_click=InputEventMouseButton.new()
 right_click.button_index=MOUSE_BUTTON_RIGHT
 right_click.pressed=true
 var look_before=look
 _input(right_click)
 var drag=InputEventMouseMotion.new()
 drag.button_mask=MOUSE_BUTTON_MASK_RIGHT
 drag.relative=Vector2(70,0)
 _input(drag)
 print("RIGHT_MINI_CLOSE ",not mini and poster.modulate.a==0. and not voice.stream_paused and look==look_before)
 right_click.pressed=false
 _input(right_click)
 _input(drag)
 print("RIGHT_CAMERA_RESTORED ",look!=look_before)
 look=look_before
 preview()
 idle=1.
 mouse_xy=Vector2(1060,579)
 _input(click)
 print("READ ",reading_page," ",voice.stream_paused," ",tag_text.text)
 _input(key)
 print("RETURN ",not scanning and not voice.stream_paused)
 mouse_xy=Vector2(1060,579)
 idle=1.
 _input(click)
 right_click.pressed=true
 _input(right_click)
 print("RIGHT_LARGE_CLOSE ",not reading_page and not mini and not voice.stream_paused)
 right_click.pressed=false
 _input(right_click)
 mouse_xy=Vector2(1,1)
 idle=1.
 _input(click)
 print("EMPTY ",not reading_page)
 key.physical_keycode=KEY_TAB
 _input(key)
 print("TAB ",scanning and voice.stream_paused)
 _input(key)
 print("UNFREEZE ",not scanning and not voice.stream_paused)
 key.physical_keycode=KEY_ESCAPE
 if scanning:freeze_reader(false)
 quick=true
 for row in rows:
  if row.start_ms<103970:continue
  for k in range(0,40):
   timer=lerpf(row.start_ms,row.end_ms,k*.025)*.001
   draw_take(timer)
   if not eye.global_transform.is_finite():print("BAD ",row.id)
   if current_set>=0:
    for col in cutaways[current_set].body.get_children():
     if not col.disabled and col.shape is BoxShape3D:
      var v=(col.global_transform.affine_inverse()*eye.position).abs()-col.shape.size*.5
      if v.x<.18 and v.y<.18 and v.z<.18:print("CLIP ",row.id," ",k," ",eye.position," ",col.position)
   else:
    var query=PhysicsShapeQueryParameters3D.new()
    query.shape=probe98
    query.transform=eye.global_transform
    query.collision_mask=1<<(8-current_set)
    if eye.get_world_3d().direct_space_state.intersect_shape(query,1).size():print("HIT ",row.id," ",k," ",eye.position)
  await get_tree().process_frame
 print("TIMELINE ",rows.size()," ",timer)
 jump_to(923.)
 await get_tree().create_timer(.2).timeout
 print("SEEK ",voice.get_playback_position())
 draw_take(0.)
 back(true)
 await get_tree().physics_frame
 for i in 60:move(Vector3.ZERO,1./60)
 listen(.6)
 test=true
 await get_tree().create_timer(.1).timeout
 print("ATLAS ",player.position," ",player.is_on_floor()," ",cue)
 voice.stop()
 effect.stop()
 await get_tree().create_timer(.2).timeout
 get_tree().quit()

func closeup(r,clock,zone,world):
 var u=clampf((clock*1000-r.start_ms)/(r.end_ms-r.start_ms),0,1)
 var move=vec(r.move)
 var ratio=1.0 if move.length()>.05 and zone not in [17,18,19,20] else clampf(move.length()/((r.end_ms-r.start_ms)*.001*1.75),.18,1)
 var eye=vec(r.eye)+move*smoothstep(0,ratio,u)
 var aim=vec(r.aim)
 var id=int(r.id)
 var custom_fov:float=-1.
 if id==0:
  eye=Vector3(-1,4,12).lerp(Vector3(0,1.65,8),smoothstep(0,.69,u))
  aim=Vector3(0,4.7,0).lerp(Vector3(0,3.2,0),smoothstep(0,.55,u))
 if id==547:eye.y=1.65
 if id==491 and u>.42:
  eye=eye.lerp(Vector3(0,15.65,-15),smoothstep(.42,1,u))
  aim=aim.lerp(Vector3(0,16,-24),smoothstep(.42,.72,u))
 if id==506 and u>.48:
  eye=eye.lerp(Vector3(0,15.65,-31.6),smoothstep(.48,.91,u))
  eye+=Vector3(0,-2,-2)*pow(smoothstep(.91,1,u),2)
  aim=aim.lerp(Vector3(0,7,-53),smoothstep(.48,.87,u))
 if id==432:
  eye=Vector3(0,15.65,-5.7)
  aim=Vector3(2.94,16.55,-11)
 if id==331:aim=Vector3(0,1.4,0)
 if id==491 and u>.42:aim=Vector3(2.94,16.55,-11).lerp(Vector3(0,16,-24),smoothstep(.42,.52,u))
 if id==432:
  eye=eye.lerp(Vector3(.29,15.72,-6.02),smoothstep(.0,1.,u))
 if id==433:
  eye=Vector3(.29,15.72,-6.02).lerp(Vector3(0,15.65,-5.),smoothstep(0,1,u))
  aim=Vector3(2.94,16.55,-11.).lerp(Vector3(-2,15,-11),smoothstep(.06,.87,u))
  custom_fov=62.
 if id==424:
  eye=Vector3(0,4.45,7.8).lerp(Vector3(0,15.65,-5),smoothstep(0,1,u))
  aim=eye+Vector3(2.4*(1-smoothstep(.35,.8,u)),1.6,-3)
 if id==501:aim.y+=6*(1-u)
 if id==284 or id==285:aim.y=2.3
 if id==515:aim.y=1.6
 if id==578:aim.y=1.85
 if move.length()<.05 and r.end_ms-r.start_ms>3000:
  eye.x+=.23*sin(u*PI)
  aim.y+=.08*sin(u*TAU)
 if zone==11:
  var shot=world.shot(clock)
  eye=shot[0]
  aim=shot[1]
 if id==543:
  var z=lerpf(20,6,u)
  eye=Vector3(2.2*sin((z-5.6)*.32/.94),1.65,z)
  aim=Vector3(2.2*sin((z-8.6)*.32/.94),1.48,z-3).lerp(Vector3(0,0,0),smoothstep(.75,1,u))
 if zone==0:
  var f=smoothstep(0,14.4,clock)
  eye=Vector3(-1.73,2.1,5.55).lerp(Vector3(.23,1.65,2.53),f)
  aim=Vector3(-1,2.1,.12).lerp(Vector3(0,1.79,.36),f)
  var g=smoothstep(14.4,26.,clock)
  eye=eye.lerp(Vector3(0,1.79,1.41),g)
  var h=smoothstep(26.,32.98,clock)
  eye=eye.lerp(Vector3(-.25,1.43,.49),h)
  aim=aim.lerp(Vector3(-.25,1.43,.36),h)
 if id==196:
  var f=smoothstep(330.95,333.88,clock)
  eye=Vector3(-.25,2.37,2.23).lerp(Vector3(.23,3.55,1.75),smoothstep(327.14,333,clock))
  aim=Vector3(-3.48,1.4,-7).lerp(Vector3(-.79,1.55,-2.7),smoothstep(328,330.8,clock))
  aim=aim.lerp(Vector3(6,3,-4.47),f)
 if id==272:
  eye=Vector3(-1.75+2.6*u,2.41,3.1)
  aim=Vector3(.34,2.21,.56)
 if id==261:
  aim.y=2.14+sin(PI*u*.8)*1.3
 if id==320:
  var lift=smoothstep(0,1,u)
  eye=Vector3(-4*sin(PI*u),2.1+15*lift,10-5*lift)
  aim=Vector3(0,5.6+9*lift,0)
 # The preparation has ended: look back toward the shared table and its
 # chandelier before crossing to the workshop, where the shot takes up that axis.
 if id==252 and clock>=429.6:
  var face_table=smoothstep(429.60,432.42,clock)
  eye=eye.lerp(Vector3(0.,1.65,6.),face_table)
  aim=aim.lerp(Vector3(0.,2.,0.),face_table)
  custom_fov=lerpf(64.-7.*sin(PI*u)+.8*sin(clock),63.2,face_table)
 if id==258:
  var approach=smoothstep(432.42,434.08,clock)
  eye=Vector3(0.,1.65,6.).lerp(eye,approach)
  custom_fov=lerpf(63.2,64.-7.*sin(PI*u)+.8*sin(clock),approach)
 if id in [242,244] and clock<416.3:
  var show_bird=smoothstep(410.42,411.06,clock)*(1.-smoothstep(414.22,416.27,clock))
  var small_push=smoothstep(410.72,413.78,clock)
  var landing:=1.-smoothstep(410.60,411.18,clock)
  eye=eye.lerp(Vector3(.17,1.82,2.88-.48*small_push),show_bird)
  aim=aim.lerp(Vector3(.015-.39*landing,1.67+.27*landing,.054),show_bird)
 if id==331:
  eye=Vector3(0,17.1,7.4).lerp(Vector3(3,19,1),u)
  aim=Vector3(0,14.6,0).lerp(Vector3(6,0,-13),smoothstep(0,.86,u))
 if id in [334,340,343,346]:
  var nadar=preload("res://press/nadar914.gd")
  if zone==13:nadar.focus_archive(world,clock)
  var nadar_view=nadar.shot(id,clock,eye,aim)
  eye=nadar_view[0]
  aim=nadar_view[1]
 if id==355:
  eye=Vector3(-.42*sin(u*TAU),1.6,6-6*u)
  aim=Vector3(2.74,1.51,eye.z-2.1).lerp(Vector3(0,1.76,-8),smoothstep(.65,1,u))
  # Tilt toward the original 3D skulls on the burial cue.
  var remains_weight=smoothstep(608.31,609.77,clock)*(1.-smoothstep(611.85,612.58,clock))
  aim=aim.lerp(Vector3(2.83,1.22,eye.z-2.45),remains_weight)
  var strata:=smoothstep(595.83,598.84,clock)*(1.-smoothstep(604.72,607.24,clock))
  eye=eye.lerp(Vector3(.81,1.62,3.98-.95*smoothstep(599.,604.65,clock)),strata)
  aim=aim.lerp(Vector3(3.08,1.59,2.31),strata)
  custom_fov=lerpf(62.,52.,strata)
 if id==361:
  var threshold:=smoothstep(616.55,620.74,clock)
  eye=eye.lerp(Vector3(-.14,1.68,-8.12),threshold)
  aim=aim.lerp(Vector3(-.12,2.10,-11.55),threshold)
  custom_fov=lerpf(63.,57.,threshold)
 if id==501:
  eye=Vector3(0,15.65,-15).lerp(Vector3(-3.5,15.65,-22),smoothstep(0,1,u))
  aim=Vector3(0,16,-75).lerp(Vector3(-46,24,-111),smoothstep(.06,.91,u))
 if id==506:
  eye=Vector3(-3.5,15.65,-22).lerp(Vector3(0,15.65,-31.6),smoothstep(0,.91,u))
  eye+=Vector3(0,-2,-2)*pow(smoothstep(.91,1,u),2)
  aim=Vector3(-46,24,-111).lerp(Vector3(0,7,-53),smoothstep(0,.89,u))
 if zone==25:
  var q=smoothstep(1024.6,1031.8,clock)
  eye=Vector3(-.84,1.91,3.18).lerp(Vector3(0,1.79,1.38),q)
  aim=Vector3(0,1.79,.36)
  var back=smoothstep(1035.8,1039.9,clock)
  eye=eye.lerp(Vector3(1,1.72,2.42),back)
  aim=aim.lerp(Vector3(1.38,1.16,.8),back)
 if id==145 or id==169 or id==142:
  var a=1.36+1.66*u+(1.4 if id==169 else 0.)
  eye=Vector3(cos(a)*4.5,2.1+.94*sin(PI*u),sin(a)*4.5)
  aim=Vector3(-1.56+u*3.,1.61,0)
 if id==134 or id==160:
  var side=-1 if id==134 else 1
  eye=Vector3(side*(3.25+1.33*sin(PI*u)),2.29,8-6*u)
  aim=Vector3(6.7*side,2.63,6-4*smoothstep(.43,.64,u))
 if zone==21:
  var a=(clock-888)*.26
  eye=Vector3(.46*sin(a),2+.23*sin(a*.6),3.49+.42*cos(a)+4*(1-smoothstep(888,896,clock)))
  aim=Vector3(0,2,.19)
 if id==320:
  eye.z+=4.4*sin(PI*u)+5.0*u
  aim.y+=.75*smoothstep(.57,1.,u)
  var aerial_pose=preload("res://press/aerostat_0926.gd").lens(clock,eye,aim)
  eye=aerial_pose[0]
  aim=aerial_pose[1]
  # Look over the port gunwale once the city is exposed; preserve the Laputa beat.
  var river_gaze=smoothstep(539.84,541.35,clock)*(1.-smoothstep(542.30,543.15,clock))
  aim+=Vector3(-1.20,-3.12,-2.36)*river_gaze
  eye+=Vector3(.32,.44,.0)*river_gaze
 if id==331:
  # Carry the ascent camera across the cue, then let its gaze fall onto the roofs.
  var tilt=smoothstep(543.15,546.32,clock)
  var drop=smoothstep(544.35,549.96,clock)
  eye=Vector3(0,17.1,10.).lerp(Vector3(-2.2,12.4,6.1),tilt).lerp(Vector3(-3.3,7.5,-4.8),drop)
  aim=Vector3(0,15.35,0).lerp(Vector3(-5.4,.75,-7.3),smoothstep(543.35,547.8,clock))
  aim=aim.lerp(Vector3(-5.9,1.8,-19.5),drop)

 if (zone==0 and clock>=29.6) or zone in [1,2,3,4]:
  var pos=world.inside.shot(clock)
  eye=pos[0]
  aim=pos[1]
  if zone==0:pass
 if zone==9 and clock>=383.34 and clock<389.88:
  var push=smoothstep(383.34,389.03,clock)
  var turn=smoothstep(387.26,389.32,clock)
  var sit=smoothstep(383.34,385.22,clock)
  eye=Vector3(.20,1.68,3.49).lerp(Vector3(.11,1.77,3.91),sit).lerp(Vector3(-.72,1.85,3.54),push)
  aim=Vector3(-.07,1.62,-.51).lerp(Vector3(-3.115,1.93,.17),turn*.69)
  custom_fov=lerpf(lerpf(53.,59.,sit),63.,turn)
 if zone==9 and clock>=389.03 and clock<410.51:
  # The inventor’s page stays in the room. Continue from it toward the empty table.
  var paper_at=Vector3(-3.115,1.94,.17)
  var approach=smoothstep(389.03,391.82,clock)
  var inspect=smoothstep(390.9,392.65,clock)
  var lean=smoothstep(392.0,393.0,clock)*(1.-smoothstep(394.5,397.0,clock))
  var leave=smoothstep(393.37,402.93,clock)
  var absent=smoothstep(404.24,409.86,clock)
  var reader=Vector3(-1.04,1.91,2.17).lerp(Vector3(-.86,1.96,.32+.43*lean),approach)
  reader.x-=.33*inspect
  var sweep=smoothstep(389.03,389.88,clock)
  var ease=(1.-smoothstep(410.16,410.51,clock))*sweep
  eye=eye.lerp(reader.lerp(Vector3(-.87,1.91,3.02),leave).lerp(Vector3(.13,1.86,2.70),absent),ease)
  aim=aim.lerp((paper_at+Vector3(0,.05*lean,-.16*lean)).lerp(Vector3(-.07,1.52,.04),leave),ease)
  custom_fov=lerpf(63.,49.,inspect*(1.-leave)*ease)


 if id==173 and clock>=300.5:
  var sweep=smoothstep(300.5,307.89,clock)
  eye=eye.lerp(Vector3(-2,1.65,7),sweep)+Vector3(-1.3*sin(PI*sweep),.92*sin(PI*sweep),0.)
  aim=aim.lerp(Vector3(-.84,1.61,1.75),sin(PI*sweep)*.74)
 if id==182:
  var a=smoothstep(307.89,310.31,clock)
  var b=smoothstep(310.31,314.93,clock)
  eye=Vector3(-2,1.65,7).lerp(Vector3(.92,1.95,6.47),a).lerp(Vector3(1.48,3.52,7.1),b)
  aim=Vector3(0,1.55,5).lerp(Vector3(.45,1.74,5.1),a).lerp(Vector3(2.,1.54,-1.16),b)
 if id==363:
  var a=smoothstep(620.75,626.75,clock)
  var b=smoothstep(626.75,629.9,clock)
  eye=Vector3(-.14,1.68,11.16).lerp(Vector3(1.34,2.66,7.57),a).lerp(Vector3(0,1.65,8),b)
  aim=Vector3(-.12,2.09,7.66).lerp(Vector3(2.,3.,6.),smoothstep(621.20,624.33,clock))
  custom_fov=lerpf(57.,64.,smoothstep(620.91,624.33,clock))
 if zone==15 and clock>=629.90:
  var hall=cinema_move(clock)
  eye=hall[0]
  aim=hall[1]
  var cinema=world.get_node_or_null("CinemaEnvironment")
  if cinema:
   var shot: Array=cinema.camera(clock)
   if not shot.is_empty():
    eye=shot[0]
    aim=shot[1]
  # The same excerpt is already on the projection surface. Move in
  # down the existing aisle and let the screen fill the composition.
  var screen=smoothstep(637.60,640.46,clock)*(1.-smoothstep(642.68,645.45,clock))
  if screen>.001:
   eye=eye.lerp(Vector3(-.77,1.90,1.06),screen*.95)
   aim=aim.lerp(Vector3(-1.,2.65,-5.63),screen)
   custom_fov=lerpf(64.-7.*sin(PI*u)+.8*sin(clock),36.,screen)
 if zone==18 and clock>=751.82 and clock<756.85:
  # See the lamp catch and then step to the screen, rather than snapping
  # to the desk for one cue and instantly back to the stairs.
  var study=smoothstep(751.82,753.65,clock)
  var retreat=smoothstep(754.67,756.84,clock)
  var here=Vector3(.02,15.67,-6.02)
  var aisle=Vector3(-1.28,15.75,-7.11)
  var desk=Vector3(-3.34,16.12,-8.97)
  var path=here.lerp(aisle,smoothstep(0.,.48,study)).lerp(desk,smoothstep(.35,1.,study))
  eye=path.lerp(aisle,smoothstep(0.,.61,retreat)).lerp(eye,smoothstep(.37,1.,retreat))
  aim=Vector3(-3.0,16.0,-11.).lerp(Vector3(-3.,15.69,-10.72),study).lerp(aim,retreat)
 if id==441 and clock>=756.85:
  # Lower towards the timber and rise to the same aisle used on the repair cue.
  var there:=smoothstep(756.85,758.90,clock)
  var out:=smoothstep(762.52,765.68,clock)
  eye=eye.lerp(Vector3(-2.39,15.23,-6.54),there).lerp(Vector3(-.19,16.97,-7.2),out)
  aim=aim.lerp(Vector3(-3.52,14.48,-8.25),there).lerp(Vector3(-2.18,16.13,-11.61),out)
  custom_fov=lerpf(lerpf(62.,53.,there),58.,out)
 if id==444:
  eye=Vector3(-4.+u*3.1,16.67,-9.65)
  aim=Vector3(-3.5+u*2.18,16.33,-11.3)
 if id==459 or id==461:
  var f=smoothstep(778.94,786.72,clock)
  eye=Vector3(1.85+1.5*f,16.42,-8.32)
  aim=Vector3(2.94,16.55,-11.2)
 if zone==19 and clock>=795. and clock<=851.66:
  var workshop=preload("res://press/workshop_camera642.gd")
  var blend:float=workshop.weight(clock)
  var path:Array=workshop.shot(clock)
  eye=eye.lerp(path[0],blend)
  aim=aim.lerp(path[1],blend)
  custom_fov=lerpf(64.-7*sin(PI*u)+.8*sin(clock),path[2],blend)
 if zone==21:
  eye.z+=1.55+.81*sin(.45*clock)
  aim.x+=1.17*sin(.54*clock)
 if id==562:
  eye=Vector3(0,1.5,4.27)
  aim=Vector3(0,1.,-2.)
 return [eye,aim,custom_fov]

# Unbroken camera geography: CCTV -> dog -> aisle -> screen -> cooker -> note.
# The path returns down the same aisle and only pans when the buffeteria is in view.
const CINEMA_MOVE=[
 [629.90,Vector3(0,1.65,8),Vector3(2,3,6)],
 [631.95,Vector3(.31,.77,7.24),Vector3(1.63,.37,6.56)],
 [634.13,Vector3(.31,.89,7.12),Vector3(1.63,.37,6.56)],
 [635.55,Vector3(.26,1.45,6.76),Vector3(-.84,2.45,-5.7)],
 [638.40,Vector3(-.46,1.66,4.52),Vector3(-1,2.65,-5.7)],
 [641.85,Vector3(-.66,1.63,2.48),Vector3(-1,2.65,-5.7)],
 [648.65,Vector3(-.71,1.60,.55),Vector3(-1,2.65,-5.7)],
 [651.16,Vector3(-.7,1.64,1.65),Vector3(-1,2.42,-5.7)],
 [652.41,Vector3(-.79,1.70,3.8),Vector3(-4.75,1.8,3.65)],
 [653.24,Vector3(-.8,1.73,5.2),Vector3(-1.78,1.79,8.94)],
 [655.48,Vector3(-1.78,1.92,7.09),Vector3(-3.60,1.8,9)],
 [658.73,Vector3(-2.08,2.32,7.27),Vector3(-3.60,1.82,9)],
 [659.62,Vector3(-1.54,1.85,6.85),Vector3(-5.20,1.96,6.73)],
 [660.44,Vector3(-.97,1.67,6.55),Vector3(-.95,2.33,-5.7)],
 [667.3,Vector3(-.71,1.65,-.8),Vector3(-1,2.6,-5.7)],
 [675.00,Vector3(-.91,1.65,-1.65),Vector3(-1,2.6,-5.7)],
 [681.56,Vector3(-.98,1.65,-1.65),Vector3(-1,2.6,-5.7)]]
func cinema_move(t):
 for j in range(1,CINEMA_MOVE.size()):
  var a=CINEMA_MOVE[j-1]
  var b=CINEMA_MOVE[j]
  if t<=b[0] or j==CINEMA_MOVE.size()-1:
   var f=smoothstep(a[0],b[0],t)
   return [a[1].lerp(b[1],f),a[2].lerp(b[2],f)]
 return [Vector3.ZERO,Vector3.FORWARD]

func _exit_tree():
 _clear_first_visits()
 for room in cutaways.values():
  if is_instance_valid(room) and not room.is_inside_tree():room.free()
 super()
var rider
var rows=[]
var zones=[]
var stems=[]
var music_bus:int=-1
var room_ambience:AudioStreamPlayer
var timetable
var cuts=[]
var veil
var wipe
var last_time=-1.
var concert
var undertow: ColorRect
var old_env
var stamp=-1
var current_set=-1
var cutaways={}
var segment=-1
var paused_end=false
var locs={}
var tag_text

var visited={}
var runmarks=[]
# Narrator sources shipped with this project are already the playback
# format: signed PCM mono, 24 kHz. Read their audio chunk without routing
# it through 59 temporary AudioStreamWAV instances and conversions.
func _narrator_pcm(path:String)->PackedByteArray:
 var file:=FileAccess.open("res://"+path+".wav",FileAccess.READ)
 if file and file.get_length()>=12 and file.get_buffer(4).get_string_from_ascii()=="RIFF":
  var riff_end:=mini(file.get_length(),int(file.get_32())+8)
  if file.get_buffer(4).get_string_from_ascii()=="WAVE":
   var pcm_ok:=false
   var data_offset:=-1
   var data_size:=0
   while file.get_position()+8<=riff_end:
    var tag:=file.get_buffer(4).get_string_from_ascii()
    var size:=int(file.get_32())
    var offset:=int(file.get_position())
    if offset+size>riff_end:break
    if tag=="fmt " and size>=16:
     var codec:=file.get_16()
     var channels:=file.get_16()
     var rate:=file.get_32()
     var byte_rate:=file.get_32()
     var align:=file.get_16()
     var bits:=file.get_16()
     pcm_ok=codec==1 and channels==1 and rate==24000 and byte_rate==48000 and align==2 and bits==16
    elif tag=="data":
     data_offset=offset
     data_size=size
    if pcm_ok and data_offset>=0 and data_size%2==0:
     file.seek(data_offset)
     var data:=file.get_buffer(data_size)
     if data.size()==data_size:return data
     break
    file.seek(offset+size+(size&1))
 # Keep the regular Godot path for noncanonical replacement assets.
 var source:AudioStreamWAV=wav(path)
 assert(source.mix_rate==24000 and not source.stereo)
 return source.data

func assemble():
 timetable=JSON.parse_string(FileAccess.get_file_as_string("res://timeline.json"))
 var samples=PackedByteArray()
 var seen={}
 for area in timetable.stations:
  for line in area.clips:
   assert(not seen.has(line.id))
   seen[line.id]=true
   assert(samples.size()==int(line.start_ms)*48)
   samples.append_array(_narrator_pcm("lines/"+str(int(line.id))))
 assert(samples.size()==int(timetable.duration_ms)*48 and seen.size()==59)
 clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=24000
 clip.data=samples
 rows=JSON.parse_string(FileAccess.get_file_as_string("res://press/route.json"))
 for r in rows:
  if r.trigger:
   zones.append(r.zone)
   if r.start_ms>=103970:cuts.append(r.start_ms*.001)
  r.stage=zones.size()-1
 var sound_names=["score","air","bits","foley","continuity","abyss"]
 if FileAccess.file_exists("res://sound/reactive.stream"):sound_names.append("reactive")
 if FileAccess.file_exists("res://sound/retro1358.stream"):sound_names.append("retro1358")
 if FileAccess.file_exists("res://sound/desk-icq1414.stream"):sound_names.append("desk-icq1414")
 for n in ["live_rooms","live_things","contact_mix","claude_foley"]:
  if FileAccess.file_exists("res://sound/"+n+".stream"):sound_names.append(n)
 for n in sound_names:
  var track=AudioStreamPlayer.new()
  add_child(track)
  if n in ["live_rooms","live_things","contact_mix"]:track.name=n
  if n=="live_rooms":room_ambience=track
  track.stream=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://sound/"+n+".stream"))
  stems.append(track)
  assert(abs(track.stream.get_length()-clip.get_length())<.05)
 for i in ["Narrator","Music","Location","VoiceFX","Actions"]:
  if AudioServer.get_bus_index(i)<0:
   AudioServer.add_bus()
   AudioServer.set_bus_name(AudioServer.bus_count-1,i)
 music_bus=AudioServer.get_bus_index("Music")
 voice.bus="Narrator"
 effect.bus="Actions"
 stems[0].bus="Music"
 stems[1].bus="Location"
 stems[2].bus="VoiceFX"
 stems[3].bus="Actions"
 stems[4].bus="Actions"
 stems[5].bus="Actions"
 for cue in stems.slice(6):cue.bus="Location" if cue.name=="live_rooms" else "Actions"
 var gains={"Music":-12.,"Location":-10.,"VoiceFX":-4.,"Actions":-10.}
 for bus in gains:AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),gains[bus])
 for span in crossings:
  cuts.append(span[0])
  cuts.append(span[1])
 cuts.append(281.6)
 cuts.sort()
 # Adjacent views of the same continuous route need no page turn.
 cuts.erase(183.63)
 while cuts.has(183.63):cuts.erase(183.63)

func _start_at_playhead(hold:bool=false)->void:
 voice.stream=clip
 if hold:
  # Arm every source at the new sample before releasing the mix as a group.
  for track in stems:
   track.stream_paused=true
   track.play(timer)
   track.stream_paused=true
  voice.stream_paused=true
  voice.play(timer)
  voice.stream_paused=true
 else:
  voice.play(timer)
  for track in stems:track.play(timer)
 cue_audio(timer)

func jump_to(t,start_audio:bool=true):
 _clock_sound_stop()
 mini=false
 sea_performance.stop_audio()
 storm1240.stop_contact_audio()
 # A one-shot from the previous location must not play in the sought scene.
 effect.stop()
 started=true
 timer=clampf(t,0.,clip.get_length()-.1)
 if start_audio:_start_at_playhead()
 else:
  voice.stop()
  for track in stems:track.stop()
 last_time=-1
 stamp=-1
 poster.modulate.a=0.
 look=Vector2.ZERO
 offset=Vector2.ZERO

func _clock_sound_stop()->void:
 if is_instance_valid(_clock_audio_source):_clock_audio_source.silence()
 _clock_audio_source=null

func _clock_sound_sample(t:float)->void:
 var clock:Node3D=null
 # Only the film location hosting the visible mechanism can emit it.
 if started and (voice.playing or (paused and is_instance_valid(_clock_audio_source))) and not scanning and not gallery_mode and t>=784.06 and t<787.17 and cutaways.has(current_set):
  clock=cutaways[current_set].clockwork_body
 if clock!=_clock_audio_source:_clock_sound_stop()
 if is_instance_valid(clock):
  _clock_audio_source=clock
  clock.sync_audio(t,paused or voice.stream_paused)

func _authored_effects()->Array[Node]:
 var fx:Array[Node]=sea_performance.audio.duplicate()
 if is_instance_valid(storm1240.contact_audio):fx.append(storm1240.contact_audio)
 if is_instance_valid(_clock_audio_source):fx.append(_clock_audio_source.latch)
 return fx

func cue_audio(t:float):
 if stems.size()<4:return
 # The long mechanical/tonal action cue fights the postal score here.
 # Leave the effects channel audible but subordinate in this overlap only.
 var focus=mix_window(t,298.4,299.45,312.58,313.38)
 # Keep the articulated bark, but seat its transient under the line.
 var cinema_bark=mix_window(t,630.98,631.24,631.91,632.32)
 # Keep the location machinery, but it must sit behind the softer syllables.
 var machinery=5.*mix_window(t,618.25,618.55,619.22,619.75)
 machinery+=4.*mix_window(t,655.24,655.68,658.70,659.34)
 # 2.17 and 3.02 kHz ringing from the legacy foley at 9.294,
 # not the narrator, wet bed or navigation chime elsewhere.
 var puddle_bell:=mix_window(t,9.213,9.244,9.461,9.545)
 stems[3].volume_db=-12.*focus-5.*cinema_bark-machinery-65.*puddle_bell
 # A recorded stereo fountain had reached within 5 dB of softer syllables.
 # Keep it audible under the phrase, original placement and Paris unchanged.
 if is_instance_valid(room_ambience):
  room_ambience.volume_db=-4.5*mix_window(t,250.90,252.00,260.30,261.72)
 # Fixed phrase rides, no envelope pumping; keep original cue entrances.
 var ride=0.
 for region in SCORE_RIDES:
  ride-=region[4]*mix_window(t,region[0],region[1],region[2],region[3])
 # The M toggle belongs to the player volume; the rides cannot unmute it.
 AudioServer.set_bus_volume_db(music_bus,-12.+ride)

const SCORE_RIDES=[
 [27.95,29.3,31.25,32.1,3.0], # plaza air wins over the pulse
 [123.2,125.0,139.55,144.1,3.5], # atlas, comparison and explanation
 [221.9,224.1,225.9,226.97,4.0], # encyclopedia date
 [244.9,246.35,258.45,261.45,4.5], # surfaces + fountain narration
 [260.45,261.35,269.95,272.6,4.0], # gallery text, retain the piano tail
 [519.85,520.6,521.7,523.5,2.0], # postcards
 [636.95,637.65,642.75,644.9,5.5], # the projected rag is present from its original entrance
 [643.7,645.0,649.95,651.1,4.0], # cinema: let its space carry us
 [692.93,693.47,698.65,700.0,3.8], # underground dialogue, before the projector handoff
 [870.2,873.0,884.9,888.0,5.0], # roofs: carry voice across the skyline
 [996.05,997.4,1000.2,1001.8,3.0], # path by the water
]
func mix_window(t:float,a:float,b:float,c:float,d:float)->float:
 return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func finish_show():
 _clock_sound_stop()
 for track in stems:track.stop()
 paused_end=true
 paused=true
 label.hide()
 _wide_audio_sample()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func portals():
 old_env=eye.environment
 concert=grp(self)
 veil=TextureRect.new()
 veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 veil.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 wipe=ShaderMaterial.new()
 wipe.shader=preload("res://portal.gdshader")
 wipe.set_shader_parameter("abyss",preload("res://art/deep.jpg"))
 veil.material=wipe
 veil.texture=sheets[0].albedo_texture
 add_child(veil)
 veil.hide()
 undertow=ColorRect.new()
 undertow.mouse_filter=Control.MOUSE_FILTER_IGNORE
 undertow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var wet:=ShaderMaterial.new()
 wet.shader=preload("res://undertow.gdshader")
 undertow.material=wet
 add_child(undertow)
 undertow.hide()
 tag_text=Label.new()
 tag_text.position=Vector2(56,604)
 tag_text.add_theme_font_size_override("font_size",17)
 tag_text.add_theme_color_override("font_color",Color("d7ddd0"))
 tag_text.add_theme_constant_override("outline_size",2)
 add_child(tag_text)
func dissolve(t,marks):
 if (t>=.66 and t<1.46) or (t>=8.07 and t<10.23) or (t>=15.60 and t<=19.42) or (t>=147.12 and t<147.78) or (t>=50.65 and t<51.58) or (t>=61.36 and t<62.28) or (t>=78.16 and t<78.67) or (t>=87.39 and t<87.70):
  last_time=t
  veil.hide()
  return
 var cut=-1.
 for at in marks:
  if at<=t:cut=at
  else:break
 var transit=t-cut
 var dive=0. # the early descent uses undertow, not a transparent atlas wipe
 var kind=0
 if cut in [87.39,103.97,147.2]:kind=11
 elif cut==281.6:kind=4
 elif cut in [9.24,17.8]:kind=1
 elif abs(cut-296.94)<.01:kind=5
 elif abs(cut-78.16)<.02 or abs(cut-50.65)<.02:kind=6
 elif cut>=516.47 and cut<583.:kind=6
 elif cut>=620.74 and cut<712.:kind=7
 elif cut>=712. and cut<863.:kind=8
 elif cut>=888. and cut<969.:kind=9
 elif cut>=969.:kind=10
 elif cut>1.:kind=2
 # Keep only motivated wipes in the long take: mail sort, through the slit,
 # then the old photographic chapter. A camera angle is not a new web page.
 var authored=int(round(cut*100.)) in [14720] # other long-take handoffs remain inside the sets
 if cut>=103. and not authored:
  last_time=t
  veil.hide()
  return
 var period=[.74,.81,.47,.42,1.53,.81,.42,.71,.67,.54,1.12,.13][kind]
 if kind==1:period=.67
 if cut>=0 and last_time<cut and last_time>=0 and t-last_time<.45 and DisplayServer.get_name()!="headless":
  var im=get_viewport().get_texture().get_image()
  if im and not im.is_empty():veil.texture=ImageTexture.create_from_image(im)
  stamp=cut
 last_time=t
 var blend=transit/period if stamp==cut and cut>=0 else 1.
 veil.visible=blend<1 or dive>0
 if veil.visible:
  wipe.set_shader_parameter("phase",blend)
  wipe.set_shader_parameter("when",t)
  wipe.set_shader_parameter("dive",dive)
  wipe.set_shader_parameter("style",kind)
func restore_intro():
 if not concert.visible:return
 if current_set>=0 and cutaways.has(current_set):concert.remove_child(cutaways[current_set])
 if current_set<=-2 and locs.has(-current_set-2):locs[-current_set-2].hide()
 concert.hide()
 eye.environment=old_env
 tag_text.hide()
 current_set=-1
 segment=-1
func close_show():
 _clock_sound_stop()
 _clear_first_visits()
 for track in stems:track.stop()
 concert.queue_free()
 veil.queue_free()
 undertow.queue_free()
 tag_text.queue_free()
 if is_instance_valid(reader_chrome918):reader_chrome918.queue_free()
 for world in cutaways.values():
  if not world.is_inside_tree():world.free()
 cutaways.clear()
# Establishing shots from the playable 09.7 geometry, keyed to voice time.
const crossings=[
 [179.15,183.63,0,"organ",.68,.99],
 [183.63,189.5,0,"east",.002,.96],
 [231.95,237.,1,"gallery",.03,.15],
 [315.,322.09,1,"gallery",.45,.59],
 [339.16,347.,1,"gallery",.69,.91],
 [355.74,361.,2,"pharmacy",.01,.54],

 [463.43,471.81,2,"loft",.52,.98],
 [549.99,553.42,3,"quarry",.015,.26],
 [712.88,734.92,4,"tower",.01,.51],
 [848.35,862.6,4,"roof",.025,.63],
 [888.01,893.,5,"pond",.02,.18],
 [944.77,957.6,5,"pond",.18,.54],
 [957.6,968.86,5,"pond",.54,.574],
 [968.86,977.5,5,"pond",.574,.79],
 [987.64,998.84,5,"bridge",.05,.96]]
func _build_film_room(id:int)->Node3D:
 var room=preload("res://press/world.gd").new()
 concert.add_child(room)
 room.build(id,zones)
 decorate(room,id)
 return room

func switch_set(id):
 if current_set==id:return
 if current_set>=0 and cutaways.has(current_set):
  concert.remove_child(cutaways[current_set])
 if current_set<=-2 and locs.has(-current_set-2):
  locs[-current_set-2].hide()
 current_set=id
 sheets99.clear()
 if id>=0:
  if not cutaways.has(id):
   if _first_visits.has(id):
    var prepared:Node3D=_first_visits[id]
    _first_visits.erase(id)
    concert.add_child(prepared)
    cutaways[id]=prepared
   else:cutaways[id]=_build_film_room(id)
  else:concert.add_child(cutaways[id])
  for obj in cutaways[id].find_children("*","MeshInstance3D",true,false):
   if obj.mesh is QuadMesh and obj.material_override is StandardMaterial3D and (obj.material_override.albedo_texture or obj.has_meta("deferred_atlas")):
    var tx:Texture2D=obj.material_override.albedo_texture
    var path:String=tx.resource_path if tx else ""
    if obj.has_meta("caption") or path.begins_with("res://press/article") or path.begins_with("res://press/photo") or path.begins_with("res://press/nad") or path.begins_with("res://press/kron") or path.begins_with("res://press/mainriver"):
     sheets99.append(obj)
  eye.environment=cutaways[id].env
  for num in cutaways.keys():
   if abs(num-id)>1:
    cutaways[num].free()
    cutaways.erase(num)
 else:
  var num=-id-2
  if not locs.has(num):
   var tmp=chunk
   chunk=grp(concert)
   if num==0:
    for s in ["Part1","Part4"]:chunk.add_child(tmp.get_node(s).duplicate())
   else:build_chunk(worlds[num],num,num==4)
   locs[num]=chunk
   chunk=tmp
   for s in ["Part1","Part4"]:locs[num].get_node(s).show()
   if locs[num].has_node("Part2"):locs[num].get_node("Part2").hide()
   for b in locs[num].find_children("*","StaticBody3D",true,false):b.collision_layer=(1<<(10+num)) if b.get_parent().visible else 0
   # These are fixed architectural objects, not effects produced by a camera visit.
   if num==1:preload("res://press/gallery_threshold812.gd").new().install(locs[num],Vector3(0.,7.53,7.63))
   if num==4:
    var tower_art=preload("res://press/tower912.gd")
    tower_art.install(self,locs[num])
    tower_art.install_dial(locs[num])
    materials[num].set_shader_parameter("story_clock_dial",true)
  locs[num].show()
  if num==1:
   for photo in locs[num].find_children("*","MeshInstance3D",true,false):
    if photo.has_meta("caption"):sheets99.append(photo)
  eye.environment=Environment.new()
  eye.environment.background_color=Color(HAZE[num])
func path_at(points,f):
 var distance=0.
 for j in range(1,points.size()):distance+=vec(points[j-1]).distance_to(vec(points[j]))
 var goal=f*distance
 for j in range(1,points.size()):
  var a=vec(points[j-1])
  var b=vec(points[j])
  var length=a.distance_to(b)
  if goal<=length or j==points.size()-1:return a.lerp(b,goal/maxf(.001,length))
  goal-=length
 return vec(points[-1])
# Location caches are shared by several film passages. The phase owns both
# rendering and processing of its additions, including light/physical children.
func _replay_set_active(node:Node3D,on:bool)->void:
 if not is_instance_valid(node):return
 node.visible=on
 node.process_mode=Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED

func _replay_pond_phase(loc:Node3D,t:float,span_start:float)->void:
 var landing:=is_equal_approx(span_start,888.01)
 var returning:=t>=944.77
 var serving:=returning and t<977.50
 var shoulder:=loc.get_node_or_null("QuietPondApproach") as Node3D
 if returning and not shoulder:
  shoulder=preload("res://press/pond_arrival.gd").new()
  loc.add_child(shoulder)
  shoulder.install()
 _replay_set_active(shoulder,returning)
 if is_instance_valid(shoulder):shoulder.sample(t)
 var landing_set:=loc.get_node_or_null("RoofLanding1118") as Node3D
 if landing and not landing_set:
  landing_set=preload("res://press/roof_landing1118.gd").new()
  loc.add_child(landing_set)
  landing_set.install()
 _replay_set_active(landing_set,landing)
 var arch:=loc.get_node_or_null("ArchiveReturnThreshold") as Node3D
 if returning and not arch:
  arch=preload("res://press/archive_return1054.gd").new()
  loc.add_child(arch)
  arch.install()
 _replay_set_active(arch,returning)
 var broken_tile:=loc.get_node_or_null("Return915") as Node3D
 if returning and not broken_tile:
  broken_tile=preload("res://press/return915.gd").new()
  broken_tile.prepare(loc,insect,head,stone,true)
 _replay_set_active(broken_tile,returning)
 var cook:=loc.get_node_or_null("LanternCameo917") as Node3D
 if serving and not cook:
  cook=preload("res://press/lantern_cameo917.gd").new()
  cook.prepare(loc)
 _replay_set_active(cook,serving)
 if serving:cook.sample(t)

func long_take(t):
 _leave_interlude(t)
 field.hide()
 chunk.hide()
 concert.show()
 highlight.hide()
 chosen=null
 dissolve(t,cuts)
 var i=0
 while i+1<rows.size() and rows[i+1].start_ms<=t*1000+.001:i+=1
 var r=rows[i]
 segment=i
 var id=int(r.stage)
 var shot=null
 for span in crossings:
  if span[0]<=t and t<span[1]:
   shot=span
   break
 var relative=(t*1000-r.start_ms)/(r.end_ms-r.start_ms)

 if shot:
  var n=shot[2]
  switch_set(-2-n)
  if n==5:
   var lane_proof=locs[n].get_node_or_null("EditorialLane1320")
   if not lane_proof:
    lane_proof=preload("res://press/edits1320/exterior.gd").new()
    lane_proof.mount(locs[n])
   lane_proof.sample(t)
  if n==1:
   var field:=locs[n].get_node_or_null("MailField") as Node3D
   if not field and t>=314.:
    field=preload("res://press/claude/mail_field.gd").new()
    locs[n].add_child(field)
    field.setup()
   if field:
    field.visible=t>=314.
    if field.visible:field.sample(t)
   var parade:=locs[n].get_node_or_null("PostParade") as Node3D
   if not parade and t>=338.:
    parade=preload("res://press/claude/post_parade.gd").new()
    locs[n].add_child(parade)
    parade.setup()
   if parade:
    parade.visible=t>=338.
    if parade.visible:parade.sample(t,eye.global_position)
  if n==5:
   _replay_pond_phase(locs[n],t,shot[0])
   var swans:=locs[n].get_node_or_null("TyreSwans") as Node3D
   if t>=987.0 and not swans:
    swans=preload("res://press/claude/pond_swans.gd").new()
    locs[n].add_child(swans)
    swans.setup(Vector3(7.,-.432,-1.),7.6,1.25)
   _replay_set_active(swans,t>=987.0)
   if swans and t>=987.0:swans.sample(t,eye.global_position)
  if n==1 and materials.has(n) and skies.has(n):
   var evening=smoothstep(314.75,315.25,t)
   skies[n].set_shader_parameter("dusk_photo",preload("res://press/day.jpg"))
   skies[n].set_shader_parameter("dusk_mix",.54*evening)
   skies[n].set_shader_parameter("sun_gain",1.-.56*evening)
   materials[n].set_shader_parameter("story_dusk",.56*evening)
  if n==2 and materials.has(n):
   materials[n].set_shader_parameter("story_threshold",.91*smoothstep(357.35,361.,t)*(1.-smoothstep(361.,361.03,t)))
  var pts=worlds[n][1][shot[3]]
  var u=(t-shot[0])/(shot[1]-shot[0])
  var f=lerpf(shot[4],shot[5],.54*u+.46*smoothstep(0.,1.,u))
  if shot[3]=="east":f=lerpf(shot[4],shot[5],.10*u+.90*smoothstep(0.,1.,u))
  var p=path_at(pts,f)
  var target=path_at(pts,f+minf(.21,1.6/pts.size()+.025))
  var forward=(target-p).normalized()
  var right=forward.cross(Vector3.UP).normalized()
  var pos=p+Vector3.UP*(1.63+.028*sin(10*t))+right*.14*sin(t*1.8)
  if shot[3]=="quarry":
   pos+=Vector3(-.69,0,-.96)*(1.-smoothstep(1.2,3.8,pos.distance_to(Vector3(-1.,1.24,-12.))))
  var aim=target+Vector3.UP*(1.69+.21*sin(u*PI))
  var tower_lens:=69.+4.*sin(u*PI)
  if n==4:
   preload("res://press/tower912.gd").sample_dial(locs[n],t)
  if shot[3]=="tower" and shot[0]==712.88:
   aim=preload("res://press/tower912.gd").compose(t,pos,aim)
   tower_lens=preload("res://press/tower912.gd").dial_lens(t,tower_lens)
  if shot[3]=="roof":aim=aim.lerp(Vector3(38,20,-21),.73*smoothstep(.35,1.,u))
  if shot[3]=="east":
   var carry=1.-smoothstep(.0,.13,u)
   aim=aim.lerp(pos+Vector3(2.9,-1.03,2.9),carry)
   aim=aim.lerp(Vector3(0,6,0),smoothstep(.47,.97,u))
  if n==5 and is_equal_approx(shot[0],888.01):
   # Carry the downward gaze from the Paris rooftop to the stone underfoot.
   # The camera rises back to the authored alley eyeline as the step settles.
   var landing=1.-smoothstep(888.01,889.48,t)
   pos+=Vector3.UP*(.30*landing)
   aim-=Vector3.UP*(1.59*landing)
  frame(pos,aim,tower_lens,.016*sin(u*TAU))
  if n==0:
   var existing=locs[n].get_node_or_null("DictionaryDispatch1350")
   if shot[3]=="organ":
    var dispatch=preload("res://press/dispatch1350.gd").attach(locs[n])
    dispatch.seek(t,true)
    var watch=(1.-smoothstep(179.70,181.85,t))*.81
    if watch>.001:frame(pos,aim.lerp(dispatch.focus(),watch),lerpf(eye.fov,61.,watch),0.)
   elif existing:existing.hide()
  if n==2 and is_equal_approx(shot[0],463.43):
   preload("res://press/flight_loft_threshold.gd").sample_on(locs[n],t,false)
   var desk=locs[n].get_node_or_null("Patent1350")
   if not desk:
    desk=preload("res://press/patent1350.gd").new()
    desk.name="Patent1350"
    locs[n].add_child(desk)
    var foot=path_at(pts,.81)
    var along=(path_at(pts,.84)-foot).normalized()
    desk.install(foot-along.cross(Vector3.UP).normalized()*1.34,along)
   desk.sample(t,pos)
   var examine=smoothstep(465.35,467.3,t)*(1.-smoothstep(469.8,471.75,t))
   frame(pos,aim.lerp(desk.global_position+Vector3.UP*1.14,examine*.96),lerpf(69.+4.*sin(u*PI),44.,examine),.012*sin(u*TAU))
   preload("res://press/optics_threshold.gd").sample_on(locs[n],t,true)
   # Leave the original proof and look through the next practical before we cut.
   if t>=470.87:
    var step:=smoothstep(470.87,471.81,t)
    var lead:Vector3=pos+Vector3(-.99860,-.151,-.04620)*4.0
    var patent_aim:Vector3=aim.lerp(desk.global_position+Vector3.UP*1.14,examine*.96)
    frame(pos,patent_aim.lerp(lead,step),lerpf(lerpf(69.+4.*sin(u*PI),44.,examine),54.,step),.012*sin(u*TAU)*(1.-step))

  elif n==2 and locs[n].has_node("Patent1350"):
   locs[n].get_node("Patent1350").hide()
   var old_optics=locs[n].get_node_or_null("OpticsThreshold")
   if old_optics:old_optics.hide()
   var old_air_gate=locs[n].get_node_or_null("FlightLoftThreshold")
   if old_air_gate:old_air_gate.hide()

  if shot[3]=="gallery" and t>=231.95 and t<234.25:preload("res://press/gallery_threshold812.gd").arrival(self,locs[n],t,pos,aim)
  if n==1 and t>=320.96 and t<322.09:
   var marker=smoothstep(320.96,322.08,t)
   frame(pos,aim.lerp(Vector3(22.,1.24,-8.),marker*.86),lerpf(69.+4.*sin(PI*u),61.,marker),0.)
  if n==2 and t>=359.97 and t<361.0:
   var lightward=smoothstep(359.97,361.,t)
   frame(pos,aim.lerp(Vector3(6.,3.1,1.),lightward*.90),lerpf(69.+4.*sin(PI*u),59.,lightward),0.)
  if n==1 and t>=339.16 and t<341.37:
   # The first glance through the cut follows another box in the same row.
   var focus=1.-smoothstep(339.45,341.36,t)
   frame(pos,aim.lerp(Vector3(21.,1.09,-2.),focus*.83),lerpf(69.+4.*sin(PI*u),61.,focus),.016*sin(u*TAU)*(1.-focus))
  if shot[3]=="tower" and shot[0]==712.88:preload("res://press/claude/pantheon_guests.gd").on_stairs(locs[n],t)
  elif n==4 and locs[n].has_node("PantheonGuests"):locs[n].get_node("PantheonGuests").hide()
  var simpler:=locs[n].get_node_or_null("SimplerWays") as Node3D
  if simpler and shot[3]!="roof":simpler.hide()
  if shot[3]=="roof":
   preload("res://press/claude/roof_clocks.gd").on_roof(locs[n],t,true)
   var gate=locs[n].get_node_or_null("RoofThreshold1658")
   if not gate:
    gate=preload("res://press/roof_threshold1658.gd").new()
    locs[n].add_child(gate)
    gate.setup()
   _replay_set_active(gate,true)
   gate.sample(t)
   var matched_roof:=preload("res://press/roof_match1422.gd").find_or_install(locs[n],true)
   _replay_set_active(matched_roof,true)
   matched_roof.sample(t)
   preload("res://press/eiffel_viewer.gd").sample_on(locs[n],t,true)
   _replay_set_active(locs[n].get_node_or_null("EiffelHandCrankViewer"),true)
  elif n==4:
   _replay_set_active(locs[n].get_node_or_null("RoofMatch1422"),false)
   _replay_set_active(locs[n].get_node_or_null("RoofThreshold1658"),false)
   _replay_set_active(locs[n].get_node_or_null("EiffelHandCrankViewer"),false)
  if shot[3]=="roof" and t<850.67:
   # The keeper looks towards the warm practical; the arcade continues
   # the gesture with another light before the path opens over Paris.
   var lead=1.-smoothstep(848.49,850.67,t)
   var lamp=Vector3(9.,19.5,0.)
   frame(pos,aim.lerp(lamp,lead),lerpf(69.+4.*sin(u*PI),53.,lead),.016*sin(u*TAU)*(1.-lead))
  if n==5 and t>=944.77:
   var pave=locs[n].get_node("Return915")
   if t>=957.6 and t<=968.86:pave.sample(self,t,true)
   else:pave.sample(self,t,true,false)
  if n==5 and is_equal_approx(shot[0],944.77):
   var notice=smoothstep(949.91,950.94,t)*(1.-smoothstep(952.32,953.62,t))
   if notice>.001:
    var land=Vector3(-1.91,1.73,-5.24)
    var step=Vector3(-.26,0.,-.16)*smoothstep(951.69,952.29,t)*(1.-smoothstep(952.85,953.64,t))
    frame(pos+step,aim.lerp(land,notice*.95),lerpf(69.+4.*sin(PI*u),61.,notice),.016*sin(u*TAU)*(1.-notice))
  if n==0:
   var air=locs[n].get_node_or_null("Part1/ArchiveAir")
   if air and air.has_method("seek"):air.seek(t)
  if n==2:
   for j in [0,1]:
    var hatch=locs[n].get_node_or_null("Part1/BalconyHatch%d"%j)
    if hatch:hatch.authored(eye.global_position,t)
  if n==4 and shot[0]==712.88:
   var rig=locs[n].get_node_or_null("ContinuityLift")
   if not rig:
    var origin=path_at(pts,shot[4])
    var direction=(path_at(pts,shot[4]+.075)-origin).normalized()
    rig=CONTINUITY_915.new()
    rig.prepare_lift(locs[n],origin,direction)
   rig.lift_frame(self,t,pos,aim,69.+4.*sin(u*PI),.016*sin(u*TAU))
  elif n==4 and locs[n].has_node("ContinuityLift"):
   locs[n].get_node("ContinuityLift").hide()

 else:
  switch_set(id)
  var w=cutaways[id]
  w.elapsed=t
  w.react(int(r.id),visited.size())
  var view=closeup(r,t,id,w)
  var from=view[0]
  var aim=view[1]
  var axis=(aim-from).normalized().cross(Vector3.UP).normalized()
  var sway=sin(PI*relative)
  if id==19:sway*=1.-preload("res://press/workshop_camera642.gd").weight(t)
  from+=axis*.23*sway*sin(t*.91)+Vector3.UP*.08*sway
  var lens_fov:float=view[2] if view[2]>0 else 64.-7*sway+.8*sin(t)
  if id==20:
   var matched_roof:=preload("res://press/roof_match1422.gd").find_or_install(w,false)
   matched_roof.sample(t)
   var continuity:float=1.-smoothstep(862.60,864.24,t)
   aim.y+=(aim-from).length()*.0205*continuity
   lens_fov=lerpf(lens_fov,69.,continuity)
  frame(from,aim,lens_fov,.012*sin(t*1.12))
  if id==3:
   var dispatch=w.get_node_or_null("DictionaryDispatch1350")
   if t>=175.60:
    dispatch=preload("res://press/dispatch1350.gd").attach(w)
    dispatch.seek(t,false)
    var watch=smoothstep(176.45,179.15,t)*.85
    if watch>.001:frame(from,aim.lerp(dispatch.focus(),watch),lerpf(eye.fov,61.,watch),0.)
   elif dispatch:dispatch.seek(t,false)
  w.tick(t,from-Vector3.UP*1.64)
  if id in [9,10]:
   var yard=w.get_node_or_null("WorkingDovecoteYard")
   if yard:yard.run(t-(379.0 if id==9 else 432.4))
  animate_room(w,id,r,t,relative)
  if id==20:
   preload("res://press/eiffel_viewer.gd").sample_on(w,t,false)
   preload("res://press/claude/roof_clocks.gd").on_roof(w,t,false)
   preload("res://press/claude/poorer_world.gd").on(w,t)
  if id==6 and t>=322.09 and t<327.14:
   var release=smoothstep(323.91,327.14,t)
   var view_box=Vector3(0.,1.56,5.48)
   var eye_box=Vector3(-1.66,1.91,8.25).lerp(Vector3(-.25,2.37,2.23),release)
   frame(eye_box,view_box.lerp(Vector3(-3.48,1.4,-7.),release),lerpf(61.,64.+.8*sin(327.14),release),0.)
  if id==6 and t>=336.95 and t<339.16:
   var attention=smoothstep(336.95,339.15,t)
   frame(from,aim.lerp(Vector3(3.50,1.59,-4.24),attention*.86),lerpf(eye.fov,57.,attention),.008*sin(t))
  if id==8 and t>=361.04 and t<383.34:w.get_node("Dovecote742").frame_bird(self,t)
  if id==8 and t>=361. and t<362.82:
   var reveal=smoothstep(361.22,362.81,t)
   var view_corridor:Vector3=eye.position
   var look_back:Vector3=view_corridor-eye.basis.z*5.
   frame(view_corridor,Vector3(0.,6.05,-10.73).lerp(look_back,reveal),lerpf(59.,eye.fov,reveal),0.)
  if id==8 and t>=366.:preload("res://press/claude/pigeonhole.gd").on(w,self,t)
  if id==15:
   var public:=w.get_node_or_null("CinemaPublic") as Node3D
   if not public and t<660.:
    public=preload("res://press/claude/cinema_public.gd").new()
    w.add_child(public)
    public.setup()
   if public:public.sample(t,eye.global_position)
  if w.has_node("Direction"):w.get_node("Direction").perform(self,t,int(r.id))
  if id==10:preload("res://press/optics_threshold.gd").sample_on(w,t,false)
  if id==16:
   var below:=w.get_node_or_null("Underground") as Node3D
   if not below:
    below=preload("res://press/claude/underground.gd").new()
    w.add_child(below)
    below.setup()
   below.sample(t)
  if id==16 and w.has_node("ContinuityReel"):w.get_node("ContinuityReel").reel_frame(self,t)
  if id in [9,10] and t>=412. and t<452.2:
   var panes:=w.get_node_or_null("PharmacyWindows") as Node3D
   if not panes:
    panes=preload("res://press/claude/pharmacy_windows.gd").new()
    w.add_child(panes)
    panes.setup()
   panes.sample(self,t)
  if id==21 and t>=893. and t<944.77:
   w.get_node("Revision915").stage(self,t)
   var crowd:=w.get_node_or_null("Editors") as Node3D
   if not crowd:
    crowd=preload("res://press/claude/editors.gd").new()
    w.add_child(crowd)
    crowd.setup(w)
   crowd.sample(self,t)
  if id==22:w.get_node("Return915").sample(self,t)
 _interlude(t)

func decorate(w,id):
 if id in [11,12]:preload("res://press/paris_more/rue_glass.gd").new().setup(w,id==11)
 var studio=preload("res://studio.gd").new()
 studio.name="Studio"
 w.add_child(studio)
 studio.populate(id,w)
 var set12=preload("res://scenery.gd").new()
 w.add_child(set12)
 set12.name="Decor"
 set12.dress(w,id)
 if id in [9,10]:early_periphery.dovecote(w,id)
 # A distant recurring observer, using the existing authentic GoldSrc asset.
 match id:
  4:preload("res://press/observer1414.gd").set_at(w,Vector3(1.13,.017,-6.76),-.88,.88)
  20:preload("res://press/observer1414.gd").set_at(w,Vector3(2.40,14.018,-29.52),-.46,.91)
  21:preload("res://press/observer1414.gd").set_at(w,Vector3(-.14,.017,-5.89),.30,.78)

 if id in [15,16,17,18,19]:
  var retro=preload("res://press/retrofx1358.gd").new()
  retro.name="RetroPracticalFX"
  w.add_child(retro)
  retro.setup(id)
 if id==12:
  var roof_turn=preload("res://press/paris8_cameos.gd").new()
  roof_turn.name="Paris8Cameos"
  w.add_child(roof_turn)
  roof_turn.setup()
  preload("res://press/paris_more/sky.gd").new().setup(w)
  preload("res://press/paris_more/window.gd").new().setup(w)
  var wing:=Sprite3D.new()
  wing.name="TyrianWingedPassage"
  wing.texture=preload("res://art/ready1405/tyrian/winged-passerby.png")
  wing.pixel_size=.029
  wing.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  wing.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  wing.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  w.add_child(wing)
  wing.hide()
 if id==8:preload("res://press/dovecote742.gd").new().setup(w)
 if id in [6,8,15]:preload("res://press/postal7/postal.gd").new().install(w,id)
 if id==7:preload("res://press/post_relay1235.gd").new().install(w)
 if id in [9,18]:preload("res://press/focal_light918.gd").new().setup(w,id)
 if id==16:CONTINUITY_915.new().prepare_reel(w)
 if id==22:preload("res://press/return915.gd").new().prepare(w,insect,head,stone)

 if id in [17,18,19,20]:
  w.env.ambient_light_energy=.26
  w.sun.light_energy=.24
  if id==20:
   preload("res://press/roof_apron1121.gd").new().install(w)
   # Read the profile of the immediately adjacent roof, not just distant windows.
   w.env.ambient_light_color=Color("aeb8db")
   w.env.ambient_light_energy=.44
   w.env.fog_density=.0048
   w.env.fog_light_color=Color("c68e86")
   w.sun.light_color=Color("f6c6a9")
   w.sun.rotation_degrees=Vector3(-17,-122,0)
   w.sun.light_energy=.59
  glow(w,Vector3(-2.51,16.9,-9.6),"ffab45",.84,4.)
  glow(w,Vector3(2.5,17.4,-9.9),"adcfff",1.3,4.)
  var lamp=grp(w,Vector3(-2.9,17.74,-10.7))
  bone(lamp,Vector3.ZERO,Vector3(0,3.26,0),.026,.03,"36253c")
  # The ceiling practical carries the same six-sided housing visible
  # over the arcade. Keep the fixture in place instead of an overlay.
  bone(lamp,Vector3(0,-.114,0),Vector3(0,.026,0),.145,.048,"3c302e")
  var glaze=bead(lamp,Vector3(0,-.246,0),Vector3(.182,.24,.182),"ffdc90")
  var glass_mesh=CylinderMesh.new()
  glass_mesh.radial_segments=6
  glass_mesh.top_radius=.087
  glass_mesh.bottom_radius=.074
  glass_mesh.height=.238
  glaze.mesh=glass_mesh
  glaze.scale=Vector3.ONE
  for j in 6:
   var theta=TAU*j/6.
   bone(lamp,Vector3(.086*cos(theta),-.132,.086*sin(theta)),Vector3(.074*cos(theta),-.365,.074*sin(theta)),.014,.014,"4d3938")
  bone(lamp,Vector3(0,-.458,0),Vector3(0,-.364,0),.026,.091,"3c302e")
  var screen=panel(w,Vector3(-3,15.68,-10.695),1.08,.72,print_material("wiki17","net"))
  screen.name="Relay"
  screen.set_meta("caption","Les UX")
  var doc=panel(w,Vector3(-2,15.06,-8.93),.71,.89,print_material("missing","net"))
  doc.rotation=Vector3(-PI/2,-.26,0)
  doc.name="Notice"
  for j in 3:
   var edge=grp(w,Vector3(-4.93,15.4,-6.8-2.7*j))
   edge.rotation.y=PI/2
   block(edge,Vector3.ZERO,Vector3(1.55,2.38,.05),"273451")
   for k in 6:
    block(edge,Vector3((k%2-.5)*.696,(k/2-1)*.73,.038),Vector3(.64,.65,.036),"efb277" if j==2 else "8189ca")
 if id in [14,15]:
  preload("res://press/quarry1042.gd").new().stage(w,id)
  preload("res://press/bonnie_arc.gd").new().install(w,id)
 if id==14:preload("res://press/half_life1550.gd").new().install(w)
 if id==14:preload("res://press/ossuary_skeleton0857.gd").new().install(w)
 if id==15:
  var lid=grp(w,Vector3(-3.6,2.19,9))
  lid.name="Valve"
  var cinema=preload("res://press/cinema_environment.gd").new()
  cinema.name="CinemaEnvironment"
  w.add_child(cinema)
  cinema.setup(w)
  for side in [-1,1]:
   box(lid,.55*side,-.17,0,.34,.079,.12,"242030")
  for j in 11:
   var vapor=bead(lid,Vector3.ZERO,Vector3(.1,.07,.092),"a49b9b")
   vapor.name="Puff"+str(j)
 if id==21:
  for j in 6:
   var bank=grp(w)
   bank.name="Library"+str(j)
   set12.fit("Bookcase_2",Vector3.ZERO,Vector3(2.45,3.84,.64)).reparent(bank)
   var card=panel(bank,Vector3(0,1.6,.34),2.,1.11,print_material("wiki"+str([14,15,2,4,0,10][j]),"net"))
   card.set_meta("caption","Wikipedia")
  var revision=preload("res://press/revision915.gd").new()
  revision.name="Revision915"
  w.add_child(revision)
  revision.prepare(w)
 if id==9:
  var order=grp(w,Vector3(-3.13,1.92,.17))
  order.name="Order"
  order.rotation.y=PI/2
  box(order,0,0,-.077,2.13,1.46,.14,"49362a","old_wood_floor")
  box(order,0,-.73,.014,2.16,.085,.23,"70543b","old_wood_floor")
  var front=panel(order,Vector3(0,0,.074),2.02,1.23,print_material("wiki15","net"))
  front.set_meta("caption","Julius Neubronner")
 if id in [5,6,10,11,18,19,24]:
  var director=preload("res://direction.gd").new()
  director.name="Direction"
  w.add_child(director)
  director.prepare(w,studio)
 if id in [23,24]:preload("res://press/pond_grounds0946.gd").authored(w,id)
 if id in [17,18,19]:
  preload("res://press/workshop_dress642.gd").new().setup(w,studio,w.get_node_or_null("Direction"))
func animate_room(w,id,r,t,u):
 if id in [18,19]:
  var shadows:=w.get_node_or_null("ShadowMen") as Node3D
  if not shadows:
   shadows=preload("res://press/claude/shadow_men.gd").new()
   w.add_child(shadows)
   shadows.setup()
  shadows.sample(t,eye.global_position)
 if id in [23,24]:
  var swans:=w.get_node_or_null("TyreSwans") as Node3D
  if not swans:
   swans=preload("res://press/claude/pond_swans.gd").new()
   w.add_child(swans)
   swans.setup(Vector3(.2,.115,-.3),2.75,.92)
  swans.sample(t,eye.global_position)
 if id in [11,12]:w.get_node("RueProjectionLectern").sample(t)
 if id in [14,15]:w.get_node("BonnieArc0807").sample(t)
 if id==14:w.get_node("UplinkProps1550").sample(t)
 if id==14:w.get_node("MojangSkeleton0857").sample(t)
 if id==14:
  var rear_turn:Node3D=w.get_node_or_null("OssuaryRearServiceReturn/OssuaryServiceTurn")
  if rear_turn:rear_turn.sample(t)
 var studio=w.get_node("Studio")
 studio.run(t)
 w.get_node("Decor").live(t)
 if w.has_node("RetroPracticalFX"):w.get_node("RetroPracticalFX").sample(t)
 if id==12:
  w.get_node("Paris8Cameos").sample(t)
  w.get_node("WinRARParcelBlimp").sample(t)
  w.get_node("ParisPlaybackWindow").sample(t)
  var wing=w.get_node("TyrianWingedPassage")
  # Keep the whole flight, including the distant approach and exit.
  # The old eased fraction started and ended suddenly over the city.
  var pass_by:float=(t-537.4)/3.15
  wing.visible=true
  wing.position=Vector3(24.-47.*pass_by,11.86+2.5*sin(PI*clampf(pass_by,0.,1.))+pow(maxf(absf(pass_by-.5)-.87,0.),2.)*4.,-21.-7.*pass_by-15.*pow(maxf(absf(pass_by-.5)-.48,0.),2.))
  wing.rotation.z=.20*sin(clampf(pass_by,0.,1.)*TAU)
 if id==8:w.get_node("Dovecote742").seek(t)
 if id in [6,8,15]:w.get_node("PostalCameos").seek(t)
 if id==7:w.get_node("PostalRoutePhotographReader").sample(t)
 if w.has_node("FocalLight918"):w.get_node("FocalLight918").sample(t)
 if id==15:
  w.projection.visible=false
  studio.get_node("Cohl").visible=t<645.5 or (t>=651.16 and t<659.44)
  w.get_node("CinemaEnvironment").play(t)
 if id in [17,18,19,20]:
  w.get_node("Relay").visible=t>=753.19
  if w.has_node("WorkshopDress642"):w.get_node("WorkshopDress642").sample(t)
  else:w.get_node("Notice").visible=t>=797.18 and t<820.
  for j in 3:
   w.gears[j].position.z=-11.6+(.58+j*.1)*(1.-smoothstep(765.68+j*2.7,771.+j*2.7,t))
 if id==15:
  for j in 11:
   var o=w.get_node("Valve/Puff"+str(j))
   var f=fposmod(t*1.42+j*.091,1.)
   o.position=Vector3(.09*sin(t*4+j),.185+f*.79,.09*cos(t*5+j))
   o.scale=Vector3.ONE*(.028+.078*f)
   o.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   o.material_override.albedo_color=Color(.84,.9,1.,.32*(1.-f))
 if id==21:
  for j in 6:
   var bank=w.get_node("Library"+str(j))
   var setback: float=1.09 if j%2==0 else .0
   bank.position=Vector3((-1 if j%2 else 1)*(4.61+setback),.08,-1.7-(j/2)*2.12+.37*cos(j*1.72))
   bank.rotation.y=(-1 if j%2==0 else 1)*.61

func proof():
 started=true
 for r in rows:
  var t=(r.start_ms+r.end_ms)*.0005
  draw_take(t)
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_jpg("/tmp/proof/%03d.jpg"%int(r.id),.88)
 get_tree().quit()
func key_fix(e):
 if e is InputEventKey and e.pressed:
  if e.physical_keycode==KEY_HOME:get_tree().reload_current_scene()
  elif e.physical_keycode==KEY_F:
   paused=false
   label.hide()
   label.text="ПАУЗА    /    Esc — продолжить"
   Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
   back(false)
 return true
func reel():
 started=true
 var count=0
 for cut in JSON.parse_string(FileAccess.get_file_as_string("res://reels.json")):
  last_time=-1
  stamp=-1
  for i in roundi(cut[1]*12):
   timer=cut[0]+i/12.
   draw_take(timer)
   await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_jpg("/tmp/reel99/%04d.jpg"%count,.92)
   count+=1
 print("REEL ",count)
 get_tree().quit()

func production():
 started=true
 var args=OS.get_cmdline_user_args()
 var begin=int(args[1])
 var end=int(args[2])
 var fps=float(args[3])
 var step=int(args[4])
 var folder=args[5]
 var frames=range(begin,end,step)
 if args.size()>6:frames=JSON.parse_string(FileAccess.get_file_as_string(args[6]))
 for j in frames:
  j=int(j)
  timer=j/fps
  draw_take(timer)
  await RenderingServer.frame_post_draw
  var img=get_viewport().get_texture().get_image()
  img.save_jpg(folder+"/%06d.jpg"%j,.984)
  if j%120==0:print("F ",j," ",Time.get_ticks_msec())
 print("DONE ",end)
 get_tree().quit()

var cityart
var rainart
var puddle917:ShaderMaterial
var seaart
var mount: Node3D
var horse_player: AnimationPlayer
var horse_rig: Skeleton3D
var horse_hooves: Array[int]=[]
var hoof_shadow: MeshInstance3D
var pea1358:Node3D
var habitat_cat1358:Sprite3D
var nyan_cameo:Sprite3D
var yume1414:Sprite3D
const YUME1414=[preload("res://art/yume1414/madotsuki-0.png"),preload("res://art/yume1414/madotsuki-1.png")]
var dvd_cameo:Sprite3D
var construct_cameo:Sprite3D
var web_pickup:Node3D
var page_puller1414:Node3D
var rick1414:Sprite3D
const HABITAT_CAT1358=[
 preload("res://art/habitat1358/cat-00.png"),
 preload("res://art/habitat1358/cat-01.png"),
 preload("res://art/habitat1358/cat-02.png")]
var street_floor=[]
var sidewall=[]
var note10
var rock_door
var visitor
var tunnel
var crt_pigeon_13:Node3D
var crt_pigeon_kit_13:Node3D
func _sample_crt_pigeon(t:float):
 if not crt_pigeon_13:
  if t>.5 or not crt.get_parent().has_node("OpeningArchives"):return
  crt_pigeon_kit_13=preload("res://studio.gd").new()
  crt.get_parent().add_child(crt_pigeon_kit_13)
  crt_pigeon_13=crt_pigeon_kit_13.cast("Pigeon",Vector3.ZERO,.21,.65,"Idle")
 crt_pigeon_13.visible=t<.30
 if crt_pigeon_13.visible:
  var drift=smoothstep(.145,.30,t)
  crt_pigeon_13.position=crt.position+Vector3(-1.23-.24*drift,.139+.13*drift,-.25-.27*drift)
  crt_pigeon_kit_13.run(t)

func detail_intro():
 var studio=preload("res://studio.gd")
 rainart=studio.new()
 setlist[0].add_child(rainart)
 rainart.cast("Pigeon",Vector3(.68,.53,-3.65),.37,-.63,"Idle")
 # Andrewsha's finished police box; no primitive stand-in.
 var police_box:Node3D=preload("res://art/storm1414/police-box.glb").instantiate()
 setlist[0].add_child(police_box)
 police_box.position=Vector3(-3.52,-.065,-6.8)
 police_box.rotation.y=.48
 police_box.scale=Vector3.ONE*.86
 
 rainart.cast("stone_archway",Vector3(0,0,-10.7),4.3)
 sea_performance.edge_alley(setlist[0],rainart)
 for side in [-1,1]:
  for j in 6:
   rainart.cast("vine_corner",Vector3(side*3.4,.04,-6*j+3.1),2.85,-side*1.57)
 # Real surf frames become the image in the puddle rather than a photograph laid on the street.
 puddle917=ShaderMaterial.new()
 puddle917.shader=preload("res://press/puddle917.gdshader")
 puddle917.set_shader_parameter("rain_grain",print_material("noise","net").albedo_texture)
 puddle917.set_shader_parameter("sea_film",preload("res://art/surf.jpg"))
 storm1240.install_street(setlist[0])
 var wet=PlaneMesh.new()
 wet.size=Vector2(3.43,3.54)
 prop(setlist[0],wet,Vector3(.19,.012,-2.58),puddle917)
 var sketch=rainart.print_at("Sketch.jpg",Vector3(1.02,.92,-3.22),.43,-.64)
 sketch.rotation.x=-.19
 seaart=studio.new()
 setlist[1].add_child(seaart)
 aquarium_crt=preload("res://press/aquarium_drift.gd").new()
 aquarium_crt.install(setlist[1])
 submarine1534=preload("res://press/submarine1534.gd").new()
 submarine1534.install(setlist[1])
 wake1004=preload("res://press/undertow1004.gd").new()
 wake1004.install(setlist[1])
 sea_duck1414=preload("res://art/storm1414/rubber-duck.glb").instantiate()
 setlist[1].add_child(sea_duck1414)
 sea_duck1414.scale=Vector3.ONE*2.35
 sea_duck1414.hide()
 sea_noise1414=print_material("noise","net").albedo_texture.get_image()
 var duck_fill:=OmniLight3D.new()
 duck_fill.light_color=Color("82a1d1")
 duck_fill.light_energy=.12
 duck_fill.omni_range=1.6
 sea_duck1414.add_child(duck_fill)
 duck_fill.position=Vector3(-.2,.46,.37)

 storm1240.install_ocean(setlist[1],seaart)
 # The storm backlights the silhouette; there is no stage light on its face.
 cityart=preload("res://scenery.gd").new()
 setlist[2].add_child(cityart)
 cityart.street_life()
 pea1358=preload("res://press/pea1358.gd").new()
 cityart.add_child(pea1358)
 pea1358.setup()
 pea1358.sample(0.)
 habitat_cat1358=Sprite3D.new()
 habitat_cat1358.name="HabitatCat1986"
 habitat_cat1358.texture=HABITAT_CAT1358[0]
 habitat_cat1358.pixel_size=.012
 habitat_cat1358.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 habitat_cat1358.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 habitat_cat1358.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 habitat_cat1358.modulate=Color(1.,1.,1.64)
 cityart.add_child(habitat_cat1358)
 habitat_cat1358.hide()
 nyan_cameo=preload("res://press/nyan_cameo.gd").new()
 cityart.add_child(nyan_cameo)
 nyan_cameo.setup()
 dvd_cameo=preload("res://press/dvd_cameo.gd").new()
 cityart.add_child(dvd_cameo)
 dvd_cameo.setup()
 construct_cameo=preload("res://press/construct_cameo.gd").new()
 cityart.add_child(construct_cameo)
 construct_cameo.setup()
 web_pickup=preload("res://press/web_pickup.gd").new()
 cityart.add_child(web_pickup)
 web_pickup.setup()
 page_puller1414=preload("res://press/cursor1414.gd").new()
 cityart.add_child(page_puller1414)
 page_puller1414.setup(sheets[7])
 var link_sign:=Label3D.new()
 link_sign.text="См. также  ↖"
 link_sign.font_size=36
 link_sign.pixel_size=.014
 link_sign.modulate=Color("f7c4a0")
 link_sign.outline_size=4
 link_sign.shaded=true
 cityart.add_child(link_sign)
 link_sign.position=Vector3(-5.09,2.44,-21.68)
 link_sign.rotation.y=1.07
 rick1414=Sprite3D.new()
 rick1414.name="RickBehindWindow"
 rick1414.texture=preload("res://art/rick1414/rickroll.jpg")
 rick1414.hframes=6
 rick1414.vframes=4
 rick1414.pixel_size=.0184
 rick1414.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 rick1414.modulate=Color(.88,.85,.92)
 rick1414.rotation.y=-1.05
 cityart.add_child(rick1414)
 rick1414.position=Vector3(4.93,4.23,-18.48)
 rick1414.hide()
 preload("res://press/window_close1619.gd").new().install(rick1414)
 var buttons1414=[
  [preload("res://art/badges1414/anybrowser3.png"),Vector3(-4.52,1.43,-19.35)],
  [preload("res://art/badges1414/anybrowser-generic.png"),Vector3(-4.58,1.13,-19.16)]
 ]
 for row in buttons1414:
  var button:=Sprite3D.new()
  button.texture=row[0]
  button.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  button.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  button.pixel_size=.0076
  button.shaded=false
  button.modulate=Color(.86,.78,.88)
  button.rotation.y=1.13
  cityart.add_child(button)
  button.position=row[1]
 yume1414=Sprite3D.new()
 yume1414.name="MadotsukiSeated"
 yume1414.texture=YUME1414[0]
 yume1414.pixel_size=.057
 yume1414.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 yume1414.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 yume1414.modulate=Color(.90,.80,.96)
 yume1414.rotation.y=.35
 cityart.add_child(yume1414)
 yume1414.position=Vector3(-3.71,.818,-30.83)
 yume1414.hide()
 preload("res://press/observer1414.gd").set_at(cityart,Vector3(-5.25,3.435,-17.35),.49,1.24)
 mount=cityart.cast("Horse",Vector3.ZERO,2.77,0.,"Gallop")
 var shadow_mesh:=PlaneMesh.new()
 shadow_mesh.size=Vector2(1.86,3.8)
 var shadow_mat:=ShaderMaterial.new()
 shadow_mat.shader=preload("res://press/hoof_shadow1112.gdshader")
 hoof_shadow=prop(setlist[2],shadow_mesh,Vector3.ZERO,shadow_mat)
 var players:=mount.find_children("*","AnimationPlayer",true,false)
 if not players.is_empty():horse_player=players[0] as AnimationPlayer
 var rigs:=mount.find_children("*","Skeleton3D",true,false)
 if not rigs.is_empty():
  horse_rig=rigs[0] as Skeleton3D
  for i in horse_rig.get_bone_count():
   if "LowerLeg" in horse_rig.get_bone_name(i) and horse_rig.get_bone_name(i).ends_with("_end"):horse_hooves.append(i)
 var arch=cityart.cast("stone_archway",Vector3(0,-.1,-19),8.65)
 arch.scale.x*=1.24
 for side in [-1,1]:
  for j in 10:
   var z=2.-j*4
   if side>0 or j not in [3,6]:
    cityart.cast("window_rounded",Vector3(side*5.48,1.,z+1.),2.33,-side*1.57)
    cityart.cast("flower_box",Vector3(side*5.32,.56,z+1.),.66,-side*1.57)
    if j%2==1:cityart.cast("vine_corner",Vector3(side*5.29,3.8,z),2.16,-side*1.57)
  cityart.print_at("rue.jpg" if side==1 else "Sidewalk.png",Vector3(side*5.27,5.6,-7.8),6.2,-side*1.4,8 if side==1 else 4)
  cityart.print_at("Bulldozer.png",Vector3(side*4.85,3.62,-32),6.,-side*1.23,4,6.6)
 for z in [-10,-22]:
  cityart.cast("stone_archway",Vector3(-7.65,0,z),3.38,PI/2)
  glow(cityart,Vector3(-8.1,2.54,z),"f6843a",3.1,6.5)
  box(cityart,-7.8,-.165,z,4.52,.32,4.04,"c1a8bc","stone_floor")
  box(cityart,-7.7,7.88,z,4.2,9.,4.,"4d477e","mossy_brick")
 for j in 9:
  var z=-8-j*2
  box(cityart,-12.1,-.164,z,4.6,.32,1.998,"947994","stone_floor")
  box(cityart,-14.5,2.3,z,.21,4.6,2.,"515266","mossy_brick")
  if j%2==0:
   cityart.cast("window_rounded",Vector3(-14.18,.32,z),2.4,PI/2)
   cityart.cast("flower_box",Vector3(-13.91,.12,z),.7,PI/2)
  if j==0 or j==8:box(cityart,-12.13,1.8,z+(1 if j==0 else -1),4.69,3.6,.25,"3e314f","mossy_brick")
 cityart.cast("market_stall_blue",Vector3(-12.2,0,-8.1),2.56,PI)
 cityart.cast("Rabbit-Low",Vector3(-13.43,0,-14.5),1.68,1.44)
 cityart.cast("Desktop",Vector3(-13.12,0,-21.96),1.4,1.43)
 cityart.print_at("Wiki2002.png",Vector3(-14.15,2.5,-21.5),3.45,PI/2)
 glow(cityart,Vector3(-12.35,2.88,-16.3),"005eff",4,9.)
 cityart.cast("car2-trb1-2008",Vector3(3.84,.01,-12.25),1.31,-.17)
 var repairs=cityart.cast("worker",Vector3(-3.91,.01,-35.6),1.78,1.12,"build")
 # Protect one shoulder of the damaged stretch; leave the centre open for the horse and fall.
 for z in [-32.91,-34.53,-36.15,-37.72]:
  box(cityart,-3.15,.048,z,.40,.093,.37,"655064","stone_floor").set_meta("market_contact",true)
  box(cityart,-3.15,.32,z,.079,.55,.084,"806358","old_wood_floor").set_meta("market_contact",true)
 for z in [-33.72,-35.34,-36.935]:
  box(cityart,-3.15,.54,z,.083,.15,1.61,"93745b","old_wood_floor").set_meta("market_contact",true)
 glow(cityart,Vector3(-3.28,1.62,-35.48),"f5af67",.67,4.0)
 cityart.print_at("Work.png",Vector3(-3.33,2.54,-35.6),1.48,.67,4)
 cityart.print_at("Earth.png",Vector3(0,7.25,-14),3.4,0,4)
 cityart.pass_by("Hawk",Vector3(10,6,-13),Vector3(-10,4,-5),.64,5.24,"","fly")
 visitor=cityart.cast("worker",Vector3.ZERO,1.87,-1.57,"walk")
 cityart.cast("Rabbit-Low",Vector3(-4.81,0,-9.17),1.81,1.01)
 tunnel=studio.new()
 setlist[3].add_child(tunnel)
 for i in 12:
  var a=i*1.61
  tunnel.print_at(["Wiki2002.png","Earth.png","Steinlaus.png","Work.png"][i%4],Vector3(3.64*sin(a),-6.*i,3.64*cos(a)),3.45,a+PI,4 if i%2 else 1)
 var hospital=studio.new()
 hospital.keep_original_materials=true
 setlist[4].add_child(hospital)
 hospital.cast("Desktop",Vector3(2,.05,-6),1.84,-.71)
 hospital.cast("worker",Vector3(-2,.02,-8.1),1.78,1.01,"idle")
 var berlin_stage=studio.new()
 setlist[5].add_child(berlin_stage)
 berlin_stage.cast("stone_archway",Vector3(0,0,-12.8),4.8)
 berlin_stage.cast("car2-trb1-2008",Vector3(4.,0,-14.8),1.5,-.87)
 for side in [-1,1]:
  for j in 3:
   berlin_stage.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(5.2*side,0,-6.79-j*3.1),4.98,-side*PI/2)
  berlin_stage.cast("FireHydrant",Vector3(side*4.92,0,-2.61),.83)
 var bookshop=studio.new()
 setlist[6].add_child(bookshop)
 bookshop.cast("Rabbit-Low",Vector3(-4.83,.02,-1.25),1.48,.94)
 for s in [-1,1]:
  for j in 3:
   bookshop.cast("Bookcase_2",Vector3(6.1*s,0,3.33-3.41*j),5.87,-s*PI/2)
   bookshop.cast("Book_Stack_2",Vector3((4.30+.24*sin(j*4))*s,0,2.6-2.7*j),.88+.23*j,.54*j)
  bookshop.cast("CandleStick_Triple",Vector3(s*3.62,0,-2.48),1.59)
  glow(bookshop,Vector3(s*3.62,1.71,-2.48),"ff954a",2.4,4.8)
 bookshop.cast("Scroll_1",Vector3(-.8,0,-2.87),.54,.07)
func horse_path(t:float)->Vector3:
 var f:=clampf((t-21.8)/10.2,0.,1.)
 var pass_by:=smoothstep(28.8 if dodge else 29.60,32.20,t)
 var route:=Vector3(-.84+.82*sin(f*PI*.76)+pass_by*(3.28 if dodge else 2.92),0.,-68.5+42.2*(.32*f+.68*pow(f,1.38)))
 if t>32.0 and film:
  var tail:=t-32.
  # The existing gallop and hoof contact correction continue as the
  # horse clears the far arch and exits into the rear mist.
  route.x=lerpf(route.x,1.69,smoothstep(.03,2.56,tail))
  route.z+=4.75*tail-.74*smoothstep(.03,2.6,tail)
 return route

func update_street(t,market_walk:bool=false):
 pea1358.sample(t if film and not market_walk else 0.)
 nyan_cameo.sample(t if film and not market_walk else 0.)
 # She is already seated around the corner; only the hand pose changes.
 yume1414.visible=film
 if yume1414.visible:yume1414.texture=YUME1414[0 if t<28.42 else 1]
 dvd_cameo.sample(t if film and not market_walk else 0.)
 construct_cameo.sample(t if film and not market_walk else 0.)
 web_pickup.sample(t if film and not market_walk else 0.)
 page_puller1414.sample(t if film and not market_walk else 0.)
 rick1414.visible=film and not market_walk
 if rick1414.visible:rick1414.frame=posmod(maxi(0,int((t-21.35)*10.)),22)
 var shutter=cityart.get_node_or_null("WindowClose1619")
 if shutter:shutter.sample(t,film and not market_walk)
 habitat_cat1358.visible=not market_walk
 if habitat_cat1358.visible:
  # It crosses from the doorway and stops by the opposite frontage;
  # no spawn in the lane or reset at the last sprite frame.
  var stride0:float=6.89*smoothstep(18.64,23.24,t)
  var walk:bool=t>18.72 and t<23.14
  habitat_cat1358.texture=HABITAT_CAT1358[posmod(floori(stride0*3.1),3) if walk else 0]
  habitat_cat1358.position=Vector3(3.21-stride0,habitat_cat1358.texture.get_height()*.006+.021,-6.84-.19*stride0)
 if market_walk:
  cityart.chase(19.+walk_clock)
  mount.visible=walk_clock<14.18 and pony.visible
  cityart.run(walk_clock)
 else:
  cityart.run(t)
  cityart.chase(t)
  mount.visible=pony.visible
 hoof_shadow.visible=mount.visible
 if mount.visible:
  var p:=horse_path(t)
  var d:=horse_path(t+.036)-horse_path(t-.036)
  var yaw:=atan2(d.x,maxf(.005,d.z))
  var lean:=clampf((horse_path(t+.066)-2.*p+horse_path(t-.066)).x*-.86,-.14,.14)
  mount.position=p+Vector3.UP*.012
  mount.rotation=Vector3(0.,yaw,lean)
  hoof_shadow.position=p+Vector3.UP*.009
  hoof_shadow.rotation.y=yaw
  if horse_player and horse_player.has_animation("Gallop"):
   var period:=horse_player.get_animation("Gallop").length
   var travelled:float=p.z+68.5+.26*abs(p.x+.84)
   horse_player.seek(fposmod(travelled/4.15*period,period),true)
  if horse_rig:
   horse_rig.force_update_all_bone_transforms()
   var lowest:=10.
   for h in horse_hooves:
    var height:float=horse_rig.to_global(horse_rig.get_bone_global_pose(h).origin).y
    lowest=minf(height,lowest)
   mount.position.y+=clampf(-lowest+.018,.0,.22)

 var across=smoothstep(18.64,23.36,t)
 var turn=smoothstep(22.65,26.35,t)
 visitor.position=Vector3(3.90-7.66*across,0,-10.15-4.1*turn)
 visitor.rotation.y=lerpf(-1.57,-PI,turn)
 visitor.visible=t<26.35
func reaction(o):
 if gallery_mode and o.get_meta("role","") in ["worker","Rabbit-Low"] and o!=visitor:
  if not o.has_meta("rest"):o.set_meta("rest",o.rotation)
  var towards:Vector3=eye.global_position-o.global_position
  var rest:Vector3=o.get_meta("rest")
  var yaw:=wrapf(atan2(towards.x,towards.z)-rest.y,-PI,PI)
  o.set_meta("face_viewer",clampf(yaw,-1.15,1.15))
  o.set_meta("react",Time.get_ticks_msec())
  if not reactions.has(o):reactions.append(o)
  chime()
  return
 if o.get_meta("role","").begins_with("Characters_"):
  o.set_meta("greet",Time.get_ticks_msec())
  chime()
  return
 if not o.has_meta("rest"):o.set_meta("rest",o.rotation)
 o.set_meta("react",Time.get_ticks_msec())
 if not reactions.has(o):reactions.append(o)
 chime()
var reactions=[]
func respond():
 for o in reactions.duplicate():
  if not is_instance_valid(o):
   reactions.erase(o)
   continue
  var u=clampf((Time.get_ticks_msec()-o.get_meta("react"))*.0012,0,1)
  if o.has_meta("face_viewer"):
   var gain:=smoothstep(0.,.26,u)*(1.-smoothstep(.66,1.,u))
   o.rotation=o.get_meta("rest")+Vector3(-.055*sin(PI*u),float(o.get_meta("face_viewer"))*gain,0.)
  else:o.rotation=o.get_meta("rest")+Vector3(.21*sin(u*TAU),TAU*u,.28*sin(u*TAU))
  if u>=1:
   o.rotation=o.get_meta("rest")
   if o.has_meta("face_viewer"):o.remove_meta("face_viewer")
   reactions.erase(o)

var gallery_mode=false
var saved_timer=0.
var walk_clock=0.
var lane=Vector3.ZERO
var heading=Vector2.ZERO
var stride=0.
var market_blocks=[]
func toggle_market():
 gallery_mode=not gallery_mode
 freeze_reader(false)
 last_time=-1
 if gallery_mode:
  saved_timer=timer
  timer=20.
  draw_take(timer)
  lane=Vector3(0,1.63,3.)
  market_blocks=CAMERA_CONTACT.market_shapes(cityart)
  heading=Vector2.ZERO
  inserts.hide()
  veil.hide()
 else:
  timer=saved_timer
  inserts.show()
  draw_take(timer)
func market_floor(p):
 if p.x>=-4.75 and p.x<4.75 and p.z>=-43. and p.z<=5.7:
  if p.x>2.42 and p.z< -9.6 and p.z> -14.8:return false
  if abs(p.z+19.)<1.38 and abs(p.x)>3.2:return false
  if p.distance_to(Vector3(-3.28,1.63,-35.6))<.8:return false
  return true
 if p.x< -13.1 or p.x>=-4.75:return false
 if p.x< -12.1 and abs(p.z+21.96)<.93:return false
 if p.x< -10.24:return p.z>=-24.4 and p.z< -9.85
 return abs(p.z+10.)<1.03 or abs(p.z+22.)<1.03
func walk_market(dt):
 walk_clock+=dt
 var t=17.8+minf(walk_clock,14.18)
 street(t,true)
 update_street(t,true)
 var delta=Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,heading.x)*dt*(6.6 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.6)
 var old=lane
 step_market(delta)
 stride+=lane.distance_to(old)*2.8
 eye.position=lane+Vector3.UP*.044*sin(stride)
 eye.rotation=Vector3(heading.y,heading.x,0)
 eye.fov=73
func step_market(movement:Vector3):
 var steps:=maxi(1,ceili(movement.length()/.12))
 var delta=movement/steps
 for i in steps:market_substep(delta)
func market_substep(delta:Vector3):
 var candidate=lane+Vector3.RIGHT*delta.x
 if market_floor(candidate) and CAMERA_CONTACT.market_clear(lane,candidate,market_blocks):lane.x=candidate.x
 candidate=lane+Vector3.BACK*delta.z
 if market_floor(candidate) and CAMERA_CONTACT.market_clear(lane,candidate,market_blocks):lane.z=candidate.z

# Separate playback views: the author camera remains the deterministic master.
func _wide_make_menu()->void:
 if is_instance_valid(_wide_menu):return
 _wide_menu=preload("res://press/view360_menu.gd").new()
 add_child(_wide_menu)
 _wide_menu.build(navigation.nav_theme())
 var config:=ConfigFile.new()
 if config.load("user://wikiwalk360.cfg")==OK:
  _wide_sensitivity=clampf(float(config.get_value("view","sensitivity",1.)),.25,2.50)
  _wide_height=clampf(float(config.get_value("xr","height",1.68)),1.10,2.05)
  _wide_comfort=bool(config.get_value("xr","comfort",true))
  _wide_preference_follow=bool(config.get_value("view","follow",false))
 _wide_menu.sensitivity.set_value_no_signal(_wide_sensitivity)
 _wide_menu.height.set_value_no_signal(_wide_height)
 _wide_menu.follow.set_pressed_no_signal(_wide_preference_follow)
 _wide_menu.comfort.set_pressed_no_signal(_wide_comfort)
 _wide_menu.action.connect(_wide_select)
 _wide_menu.sensitivity_changed.connect(func(value):
  _wide_sensitivity=value
  if is_instance_valid(_wide_view):_wide_view.sensitivity=value
  _wide_save())
 _wide_menu.follow_changed.connect(_wide_follow)
 _wide_menu.height_changed.connect(func(value):
  _wide_height=value
  if is_instance_valid(_wide_xr):_wide_xr.set_eye_height(value)
  _wide_save())
 _wide_menu.comfort_changed.connect(func(on):
  _wide_comfort=on
  _wide_set_comfort()
  _wide_save())

func _wide_save()->void:
 var config:=ConfigFile.new()
 config.set_value("view","sensitivity",_wide_sensitivity)
 config.set_value("view","follow",_wide_preference_follow)
 config.set_value("xr","height",_wide_height)
 config.set_value("xr","comfort",_wide_comfort)
 config.save("user://wikiwalk360.cfg")

func _wide_set_comfort()->void:
 if is_instance_valid(_wide_xr) and _wide_xr.has_method("set_comfort_mode"):
  _wide_xr.call("set_comfort_mode",_wide_comfort)

func _wide_open_menu(note: String="")->void:
 if not is_instance_valid(navigation):return
 _wide_make_menu()
 _wide_menu.show_panel(note)

func _wide_leave()->void:
 if is_instance_valid(_wide_view) and _wide_view.enabled:_wide_view.stop()
 if is_instance_valid(_wide_xr) and _wide_xr.is_active():_wide_xr.stop_xr()
 if _wide_audio and _wide_audio.has_method("stop"):_wide_audio.stop()
 _wide_mode="author"

func _wide_restore_note(note:String)->void:
 _wide_leave()
 open_navigation()
 navigation.set_notice(note)

func _wide_xr_exit()->void:
 _wide_leave()
 open_navigation()

func _wide_xr_pause()->void:
 paused=not paused
 for track in stems+[voice,effect]+_authored_effects():track.stream_paused=paused
 _wide_audio_sample()

func _wide_select(which:String)->void:
 if which=="settings":
  _wide_open_menu()
  return
 if which=="exit":
  get_tree().quit()
  return
 if which=="back":
  if is_instance_valid(_wide_menu):_wide_menu.hide_panel()
  if is_instance_valid(navigation):navigation.sphere_button.grab_focus()
  return
 if which=="reset":
  _wide_reset()
  if is_instance_valid(_wide_menu):_wide_menu.set_feedback("Взгляд возвращён к действию.")
  return
 if which=="export":
  var export_script=load("res://tools/wikiwalk360/export_panel.gd") if ResourceLoader.exists("res://tools/wikiwalk360/export_panel.gd") else null
  if export_script:
   if is_instance_valid(_wide_menu):_wide_menu.hide_panel()
   export_script.open(self)
  else:navigation.set_notice("Модуль записи недоступен в этой сборке.")
  return
 if which=="walk":
  if is_instance_valid(_wide_menu):_wide_menu.hide_panel()
  if navigation_atlas:nav_resume()
  else:nav_atlas()
  return
 if navigation_atlas:
  get_tree().set_meta("wikiwalk_nav_mode",which)
  nav_atlas_return(nav_return_time)
  return
 if gallery_mode:toggle_market()
 look=Vector2.ZERO
 offset=Vector2.ZERO
 if which=="author":
  _wide_leave()
 elif which=="panorama" and _wide_mode!="panorama":
  _wide_leave()
  if not is_instance_valid(_wide_view):
   _wide_view=preload("res://press/view360.gd").new()
   add_child(_wide_view)
   _wide_view.setup(eye)
  _wide_mode="panorama"
  _wide_view.sensitivity=_wide_sensitivity
  _wide_follow(false)
  _wide_view.start(timer)
  _wide_audio_start(_wide_view.camera)
 elif which=="xr" and _wide_mode!="xr":
  if not is_instance_valid(_wide_xr):
   if ResourceLoader.exists("res://press/wikiwalk_xr.gd"):
    _wide_xr=load("res://press/wikiwalk_xr.gd").new()
    add_child(_wide_xr)
    _wide_xr.exit_requested.connect(_wide_xr_exit)
    _wide_xr.pause_requested.connect(_wide_xr_pause)
    _wide_xr.session_failed.connect(_wide_restore_note)
   else:
    navigation.set_notice("OpenXR недоступен: модуль шлема не установлен.")
    return
  var issue:String=_wide_xr.start_xr(get_viewport(),eye)
  if not issue.is_empty():
   if _wide_mode=="panorama":_wide_view.camera.make_current()
   navigation.set_notice(issue)
   return
  if _wide_mode=="panorama":_wide_view.stop(false)
  if _wide_audio and _wide_audio.has_method("stop"):_wide_audio.stop()
  _wide_mode="xr"
  _wide_xr.set_eye_height(_wide_height)
  _wide_set_comfort()
  _wide_audio_start(_wide_xr.get_tracking_camera())
 if is_instance_valid(_wide_menu):_wide_menu.hide_panel()
 if paused_end or not started:
  paused_end=false
  jump_to(timer if started and timer<clip.get_length()-1. else 0.)
 draw_take(timer)
 _wide_update(0.)
 nav_resume()

func _wide_follow(on:bool)->void:
 _wide_preference_follow=on
 if is_instance_valid(_wide_view):_wide_view.use_follow(on)
 if is_instance_valid(_wide_menu):_wide_menu.follow.set_pressed_no_signal(on)
 _wide_save()

func _wide_reset()->void:
 if _wide_mode=="panorama":
  _wide_view.reset_view()
  _wide_view.sample(timer,0.,false)
 if _wide_mode=="xr":_wide_xr.recenter()

func _wide_audio_start(camera:Camera3D)->void:
 if not is_instance_valid(camera):return
 if not _wide_audio:_wide_audio=preload("res://press/wikiwalk_spatial.gd").new()
 _wide_audio.start(self,camera)

func _wide_audio_sample()->void:
 if _wide_audio and _wide_mode!="author":
  _wide_audio.sample(timer,self)

func _wide_update(dt:float)->void:
 if _wide_mode=="author":return
 if _wide_mode=="panorama":_wide_view.sample(timer,dt,not paused and dt>0.)
 if _wide_mode=="xr":_wide_xr.sample_route()
 _wide_audio_sample()
 for panel in [inserts,veil,undertow,tag_text,poster,shade99,arrow99,highlight,reader_chrome918]:
  if is_instance_valid(panel):panel.hide()

func _wide_input(event:InputEvent)->bool:
 var k:int=event.physical_keycode if event is InputEventKey and event.pressed and not event.echo else 0
 if is_instance_valid(_wide_menu) and _wide_menu.is_open():
  if k==KEY_ESCAPE:
   _wide_select("back")
   return true
  return false
 if _wide_mode=="author":return false
 if is_instance_valid(navigation) and navigation.overlay.visible:return false
 var b:int=event.button_index if event is InputEventJoypadButton and event.pressed else -1
 if _wide_mode=="xr":
  if k in [KEY_ESCAPE,KEY_F8]:
   _wide_xr_exit()
   return true
  if k==KEY_F10:
   _wide_xr.toggle_menu()
   return true
  if k==KEY_R:
   _wide_reset()
   return true
  if not paused and k in [KEY_PAGEUP,KEY_PAGEDOWN]:
   nav_jump(timer+(-10. if k==KEY_PAGEUP else 10.))
   return true
  return k!=0 or event is InputEventMouseButton or event is InputEventMouseMotion
 if event is InputEventMouseMotion and not paused:
  _wide_view.rotate_input(event.screen_relative*.0031*_wide_sensitivity)
  return true
 if k==KEY_ESCAPE or b==JOY_BUTTON_START:
  open_navigation()
  return true
 if k==KEY_R or b==JOY_BUTTON_RIGHT_STICK:
  _wide_reset()
  return true
 if k==KEY_V or b==JOY_BUTTON_Y:
  _wide_follow(not _wide_preference_follow)
  return true
 if k==KEY_SPACE:
  playback_pause_toggle()
  return true
 if k in [KEY_LEFT,KEY_RIGHT,KEY_PAGEUP,KEY_PAGEDOWN]:
  playback_seek(-10. if k in [KEY_LEFT,KEY_PAGEUP] else 10.)
  return true
 # In free-look mode clicks and walking keys never drive the authored route.
 return k!=0 or b>=0 or event is InputEventMouseButton
