extends SceneTree
var failures:=0
func _initialize():call_deferred("run")
func ck(ok:bool,case:String)->void:
 if ok:print("PASS ",case)
 else:
  printerr("FAIL ",case)
  failures+=1
func key(what:Key)->InputEventKey:
 var e:=InputEventKey.new()
 e.pressed=true
 e.physical_keycode=what
 return e
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.set_process(false)
 g.set_physics_process(false)
 ck(root.get_camera_3d()==g.eye,"original author camera")
 ck(not g.started,"no autoplay before a choice")
 g.open_navigation()
 ck(g.navigation.overlay.visible,"main menu opens")
 for n in ["walk","author","panorama","xr","export","settings","exit"]:
  ck(g.navigation.find_child("Mode_"+n,true,false)!=null,"main menu button "+n)
 g.navigation.sphere_button.pressed.emit()
 ck(g.started and g._wide_mode=="panorama" and root.get_camera_3d()==g._wide_view.camera,"mode selects panoramic camera")
 ck(g.voice.playing and absf(g.clip.get_length()-1040.65)<.002,"original soundtrack and duration")
 var p:Node3D=g._wide_view
 var initial:float=p.yaw
 p.rotate_input(Vector2(TAU+.42,.37))
 ck(absf(p.yaw-initial+.42)<.0002,"full horizontal wrap")
 p.rotate_input(Vector2(0,100.))
 ck(p.pitch<=1.56 and p.pitch>=-1.56,"pitch limit protects poles")
 p.stick_input(Vector2(.12,0.),.1)
 ck(absf(p.yaw-initial+.42)<.0002,"right-stick deadzone")
 p.stick_input(Vector2(.8,0.),.1)
 ck(p.yaw<initial-.42,"right-stick turn")
 g._wide_reset()
 p.rotate_input(Vector2(-1.32,-.22))
 var yaw:float=p.yaw
 var pitch:float=p.pitch
 for t in [355.73,355.75,712.87,712.89,862.55,862.65,548.02,1040.30]:
  g.nav_jump(t)
  ck(absf(g.timer-t)<.0002 and absf(p.yaw-yaw)<.0002 and absf(p.pitch-pitch)<.0002,"seek / held relative view "+str(t))
  ck(p.camera.global_position.distance_to(g.eye.global_position)<.001,"authored origin "+str(t))
  ck(not g.inserts.visible and not g.veil.visible and not g.undertow.visible,"no story screen overlays "+str(t))
 g._wide_follow(true)
 p.sample(g.timer,0.,false)
 ck(p.camera.global_basis.is_equal_approx(g.eye.global_basis),"director follow switch")
 g._wide_follow(false)
 g._wide_reset()
 ck(absf(p.yaw)<.0002,"reset to action")
 g._wide_input(key(KEY_ESCAPE))
 ck(g.paused and g.voice.stream_paused and g.navigation.overlay.visible,"escape pauses")
 g._input(key(KEY_ESCAPE))
 ck(not g.paused and not g.voice.stream_paused and not g.navigation.overlay.visible,"escape resumes")
 g._wide_input(key(KEY_SPACE))
 ck(g.paused and not g.navigation.overlay.visible and g.voice.stream_paused,"space pauses with no UI")
 g._wide_input(key(KEY_LEFT))
 ck(g.paused and absf(g.timer-1030.3)<.001 and g.voice.stream_paused,"arrows seek while paused")
 g._wide_input(key(KEY_SPACE))
 ck(not g.paused and not g.voice.stream_paused,"space resumes")
 g.open_navigation()
 g.navigation.find_child("Mode_xr",true,false).pressed.emit()
 ck(g._wide_mode=="panorama" and g.navigation.overlay.visible and g.navigation.notice.visible,"no headset leaves panorama usable")
 g._wide_select("author")
 ck(root.get_camera_3d()==g.eye and g._wide_mode=="author" and not g._wide_view.enabled,"author returns cleanly")
 print("RESULT ",failures)
 quit(failures)
