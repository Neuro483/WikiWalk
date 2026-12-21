extends Node3D
## Optional PCVR session. The authored track supplies position only;
## OpenXR owns the eye poses, projection, and all live head rotation.
signal exit_requested
signal pause_requested
signal menu_requested
signal session_failed(reason: String)

const DEFAULT_EYE_HEIGHT := 1.68
const BOOT_LIMIT_MS := 8000
const LABELS := ["Пауза / продолжить", "Центрировать", "Опустить взгляд", "Поднять взгляд", "Закрыть панель", "Выйти из VR"]
const ROW_TOP := .169
const ROW_STEP := .073

var _viewport: Viewport
var _route_camera: Camera3D
var _old_camera: Camera3D
var _interface: OpenXRInterface
var _old_primary: XRInterface
var _old_origin := Transform3D.IDENTITY
var _old_use_xr := false
var _owned := false
var _origin: XROrigin3D
var _camera: XRCamera3D
var _hands: Array[XRController3D] = []
var _panel: Node3D
var _rows: Array[Label3D] = []
var _height_readout: Label3D
var _active := false
var _selection := 0
var _trigger_down := [false, false]
var _stick_was_down := [false, false]
var _last_accept_ms := -1000
var _start_ms := 0
var _session_ready := false
var _calibrate_pending := false
var _calibration_frames := 0
var _tracking_offset := Vector3.ZERO
var _heading := Basis.IDENTITY
var _height := DEFAULT_EYE_HEIGHT
var _smooth_height := DEFAULT_EYE_HEIGHT
var _comfort := true
var _previous_anchor := Vector3.ZERO
var _filtered_y := 0.0
var _tearing_down := false

func _ready() -> void:
 process_mode = Node.PROCESS_MODE_ALWAYS
 set_process(false)
 set_process_unhandled_input(false)

func get_tracking_camera() -> XRCamera3D:
 # For the optional VR positional-audio layer, not a second listener.
 return _camera if _active else null

func is_active() -> bool:
 return _active

func set_comfort_mode(enabled: bool) -> void:
 _comfort = enabled
 if _active and is_instance_valid(_route_camera):
  _previous_anchor = _route_camera.global_position
  _filtered_y = _previous_anchor.y
  _place_origin()

static func comfort_ordinate(y: float, previous_y: float, cut: bool, delta: float) -> float:
 if cut:
  return y
 return clampf(lerpf(previous_y,y,1. - exp(-10.0 * clampf(delta,0.,.10))),y - .08,y + .08)

func get_eye_height() -> float:
 return _height

func set_eye_height(value: float) -> void:
 if not is_finite(value):
  return
 _height = clampf(value, 1.10, 2.05)
 if not _active:
  _smooth_height = _height
 if is_instance_valid(_height_readout):
  _height_readout.text = "Высота  %.2f м" % _height

static func route_heading(basis: Basis) -> Basis:
 # The initial/recentered view can face the authored azimuth, never its
 # pitch/roll. Looking directly up/down has no stable authored yaw.
 var front := -basis.z
 front.y = 0.0
 if front.length_squared() < .000001:
  return Basis.IDENTITY
 return Basis.looking_at(front.normalized(), Vector3.UP)

static func route_pose(anchor: Vector3, heading: Basis, eye_height: float) -> Transform3D:
 # After initial recenter, anchor is the tracked eye position. The
 # local reference space is deliberately used instead of room corners.
 return Transform3D(heading, anchor + Vector3.UP * (eye_height - DEFAULT_EYE_HEIGHT))

func start_xr(viewport: Viewport, route_camera: Camera3D) -> String:
 if _active:
  return ""
 if not is_inside_tree() or not is_instance_valid(viewport) or not is_instance_valid(route_camera):
  return "Камера маршрута недоступна."
 if not route_camera.is_inside_tree() or route_camera.get_viewport() != viewport or get_viewport() != viewport:
  return "Камера и VR-модуль должны быть в одном окне."
 if DisplayServer.get_name() == "headless":
  return "VR недоступен без графического окна. Обычный и панорамный режимы работают."
 if not bool(ProjectSettings.get_setting("xr/shaders/enabled", false)):
  return "Стереоскопические шейдеры не включены в настройках проекта."
 var oxr := XRServer.find_interface("OpenXR") as OpenXRInterface
 if oxr == null:
  return "Модуль OpenXR недоступен в этом Godot. Обычный и панорамный режимы работают."
 if viewport.use_xr:
  return "В этом окне уже открыт сеанс XR."
 var prior: XRInterface = XRServer.primary_interface
 var saved_origin := XRServer.world_origin
 var already_running := oxr.is_initialized()
 if not already_running and not oxr.initialize():
  # Some backends bind primary before initialization has fully returned.
  XRServer.primary_interface = prior
  XRServer.world_origin = saved_origin
  return "Не удалось запустить OpenXR. Подключи шлем и запусти активный OpenXR Runtime."
 if not oxr.is_initialized():
  XRServer.primary_interface = prior
  XRServer.world_origin = saved_origin
  return "Среда OpenXR не готова. Обычный и панорамный режимы работают."

 _viewport = viewport
 _route_camera = route_camera
 _interface = oxr
 _owned = not already_running
 _old_primary = prior
 _old_origin = saved_origin
 _old_camera = viewport.get_camera_3d()
 _old_use_xr = viewport.use_xr
 _session_ready = already_running
 _calibrate_pending = true
 _start_ms = Time.get_ticks_msec()
 _heading = route_heading(route_camera.global_transform.basis)
 _tracking_offset = Vector3.ZERO
 _calibration_frames = 2
 _smooth_height = _height
 _previous_anchor = route_camera.global_position
 _filtered_y = _previous_anchor.y
 _active = true
 XRServer.primary_interface = oxr
 _interface.session_begun.connect(_on_session_begun)
 _interface.session_focussed.connect(_on_session_begun)
 _interface.session_loss_pending.connect(_on_session_lost)
 _interface.session_stopping.connect(_on_session_lost)
 _interface.pose_recentered.connect(_on_native_recenter)
 _interface.instance_exiting.connect(_on_session_lost)
 _make_rig()
 _place_origin()
 _camera.make_current()
 viewport.use_xr = true
 set_process(true)
 set_process_unhandled_input(true)
 return ""

func stop_xr() -> void:
 if not _active:
  return
 _active = false
 set_process(false)
 set_process_unhandled_input(false)
 if is_instance_valid(_viewport):
  _viewport.use_xr = _old_use_xr
 if is_instance_valid(_old_camera) and _old_camera.is_inside_tree():
  _old_camera.make_current()
 elif is_instance_valid(_route_camera) and _route_camera.is_inside_tree():
  _route_camera.make_current()

 if is_instance_valid(_interface):
  _interface.session_begun.disconnect(_on_session_begun)
  _interface.session_focussed.disconnect(_on_session_begun)
  _interface.session_loss_pending.disconnect(_on_session_lost)
  _interface.session_stopping.disconnect(_on_session_lost)
  _interface.pose_recentered.disconnect(_on_native_recenter)
  _interface.instance_exiting.disconnect(_on_session_lost)
  if _owned and _interface.is_initialized():
   # Keep the loader alive until the viewport and current camera have
   # already been restored. Do not stop a session started by another owner.
   _interface.uninitialize()
 XRServer.primary_interface = _old_primary
 _drop_node(_panel)
 _drop_node(_origin)
 XRServer.world_origin = _old_origin
 _rows.clear()
 _hands.clear()
 _panel = null
 _height_readout = null
 _origin = null
 _camera = null
 _old_camera = null
 _route_camera = null
 _viewport = null
 _interface = null
 _old_primary = null
 _owned = false
 _session_ready = false
 _calibrate_pending = false
 _trigger_down = [false, false]
 _stick_was_down = [false, false]
 _last_accept_ms = -1000

func _drop_node(node: Node) -> void:
 if not is_instance_valid(node):
  return
 if not _tearing_down:
  remove_child(node)
 node.queue_free()

func _exit_tree() -> void:
 _tearing_down = true
 stop_xr()

func sample_route() -> void:
 if not _active:
  return
 if not is_instance_valid(_route_camera) or not _route_camera.is_inside_tree():
  _fallback.call_deferred("Камера маршрута закрыта. Возвращаю обычный экран.")
  return
 _place_origin()

func recenter() -> void:
 if not _active or not _session_ready:
  return
 if not is_instance_valid(_route_camera):
  return
 # Local tracking space belongs to the runtime. Reanchor only the game
 # origin; calling XRServer.center_on_hmd here would also shift the native
 # reference frame. Capture live pose once so crouch and lean still work.
 var local_eye := _camera.transform
 var authored := route_heading(_route_camera.global_transform.basis)
 _heading = authored * route_heading(local_eye.basis).inverse()
 _tracking_offset = -(_heading * local_eye.origin)
 _place_origin()
 if _panel.visible:
  _place_panel()

func _place_origin() -> void:
 var anchor := _route_camera.global_position
 if _comfort and absf(anchor.y - _filtered_y) <= .081:
  anchor.y = _filtered_y
 _origin.global_transform = route_pose(anchor + _tracking_offset, _heading, _smooth_height)
 _camera.near = maxf(.055, _route_camera.near)
 _camera.far = _route_camera.far

func _on_session_begun() -> void:
 _session_ready = true

func _on_native_recenter() -> void:
 _calibrate_pending = true
 _calibration_frames = 2

func _on_session_lost() -> void:
 # Avoid mutating the server/scene while the OpenXR signal is being sent.
 _fallback.call_deferred("OpenXR завершил сеанс. Камера возвращена на обычный экран.")

func _fallback(reason: String) -> void:
 if not _active:
  return
 stop_xr()
 session_failed.emit(reason)

func _make_rig() -> void:
 _origin = XROrigin3D.new()
 _origin.name = "WikiWalkTrackingOrigin"
 add_child(_origin)
 _camera = XRCamera3D.new()
 _camera.name = "TrackedEyes"
 _camera.cull_mask = _route_camera.cull_mask
 _origin.add_child(_camera)
 for side in [&"left_hand", &"right_hand"]:
  var hand := XRController3D.new()
  hand.name = str(side).capitalize().replace(" ", "")
  hand.tracker = side
  hand.pose = &"aim"
  _origin.add_child(hand)
  _hands.append(hand)
  hand.button_pressed.connect(_on_button.bind(_hands.size() - 1))
 _make_panel()

func _make_panel() -> void:
 _panel = Node3D.new()
 _panel.name = "WikiWalkControlPlaque"
 add_child(_panel)
 var title := _label("ПРОГУЛКА / VR", Vector3(0, .267, .024), 32, .00155)
 title.modulate = Color("eee3cb")
 _height_readout = _label("Высота  %.2f м" % _height, Vector3(0, -.300, .024), 23, .0014)
 _height_readout.modulate = Color("c2d4d7")
 _plaque(Vector3(0.,-.015,-.006), Vector3(.76,.668,.042), Color("52452e"))
 _plaque(Vector3(0.,-.014,.015), Vector3(.729,.636,.011), Color("18272b"))
 for i in LABELS.size():
  _rows.append(_label(LABELS[i], Vector3(0, ROW_TOP - i * ROW_STEP, .029), 29, .0014))
 _refresh_labels()
 _panel.hide()

func _plaque(at: Vector3, size: Vector3, tint: Color) -> void:
 var ob := MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = size
 ob.mesh = box
 var mat := StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color = tint
 ob.material_override = mat
 _panel.add_child(ob)
 ob.position = at

func _label(words: String, at: Vector3, body_size: int, psize: float) -> Label3D:
 var item := Label3D.new()
 item.text = words
 item.font_size = body_size
 item.pixel_size = psize
 item.outline_size = 1
 _panel.add_child(item)
 item.position = at
 return item

func toggle_menu() -> void:
 if not _active:
  return
 if _panel.visible:
  close_menu()
  return
 _place_panel()
 _selection = 0
 _refresh_labels()
 _panel.show()
 menu_requested.emit()

func close_menu() -> void:
 if is_instance_valid(_panel):
  _panel.hide()

func _place_panel() -> void:
 # One world-space plaque per invocation, not a head-locked HUD.
 var facing := route_heading(_camera.global_basis)
 var head := _camera.global_position
 var offset := -facing.z * 1.42
 _panel.global_transform = Transform3D(facing, head + offset + Vector3.DOWN * .12)

func _refresh_labels() -> void:
 for i in _rows.size():
  _rows[i].text = ("›   " if i == _selection else "") + LABELS[i]
  _rows[i].modulate = Color("ffe28a") if i == _selection else Color("deebea")

func _move_selection(step: int) -> void:
 _selection = posmod(_selection + step, LABELS.size())
 _refresh_labels()

func _pick_from_ray(ray: Node3D) -> int:
 if not is_instance_valid(ray):
  return -1
 var from := _panel.to_local(ray.global_position)
 var aim := _panel.to_local(ray.global_position - ray.global_basis.z)
 var direction := aim - from
 if from.z <= .02 or direction.z >= -.001:
  return -1
 var distance := (.028 - from.z) / direction.z
 if distance < 0. or distance > 4.:
  return -1
 var at := from + direction * distance
 var row := roundi((ROW_TOP - at.y) / ROW_STEP)
 if absf(at.x) > .34 or row < 0 or row >= LABELS.size():
  return -1
 return row if absf(at.y - (ROW_TOP - row * ROW_STEP)) < .033 else -1

func _accept(hand: int = -1) -> void:
 var now := Time.get_ticks_msec()
 # Boolean action and analog trigger thresholds can report the same input.
 if now - _last_accept_ms < 220:
  return
 _last_accept_ms = now
 if not _panel.visible:
  toggle_menu()
  return
 if hand >= 0 and hand < _hands.size() and _hands[hand].get_has_tracking_data():
  var row := _pick_from_ray(_hands[hand])
  if row >= 0:
   _selection = row
   _refresh_labels()
  else:
   var gaze := _pick_from_ray(_camera)
   if gaze >= 0:
    _selection = gaze
    _refresh_labels()
   # If neither ray hits, confirm the highlighted thumbstick choice.
 match _selection:
  0: pause_requested.emit()
  1: recenter()
  2: set_eye_height(_height - .05)
  3: set_eye_height(_height + .05)
  4: close_menu()
  5: exit_requested.emit()

func _on_button(action: String, hand: int) -> void:
 if not _active:
  return
 match action:
  "menu_button", "by_button":
   toggle_menu()
  "ax_button", "trigger_click", "select":
   _accept(hand)

func _process(delta: float) -> void:
 if not _active:
  return
 if not _session_ready:
  if Time.get_ticks_msec() - _start_ms > BOOT_LIMIT_MS:
   _fallback.call_deferred("Шлем не подтвердил запуск сеанса OpenXR. Продолжаем на обычном экране.")
  return
 if _calibrate_pending:
  if _calibration_frames > 0:
   _calibration_frames -= 1
  else:
   _calibrate_pending = false
   recenter()
 if _panel.visible and _panel.global_position.distance_squared_to(_camera.global_position) > 9.:
  close_menu()
 _smooth_height = move_toward(_smooth_height, _height, .28 * minf(delta, .10))
 if is_instance_valid(_route_camera):
  var raw := _route_camera.global_position
  var cut := raw.distance_squared_to(_previous_anchor) > 2.25 or absf(raw.y - _previous_anchor.y) > .45
  _filtered_y = comfort_ordinate(raw.y, _filtered_y, cut, delta) if _comfort else raw.y
  _previous_anchor = raw
 sample_route()
 for i in _hands.size():
  var hand := _hands[i]
  if not hand.get_has_tracking_data():
   _trigger_down[i] = false
   _stick_was_down[i] = false
   continue
  var trigger := hand.get_float(&"trigger")
  if trigger >= .72 and not _trigger_down[i]:
   _trigger_down[i] = true
   _accept(i)
   if not _active:
    return
  elif trigger <= .35:
   _trigger_down[i] = false
  if not _panel.visible:
   continue
  var thumb := hand.get_vector2(&"primary").y
  if absf(thumb) > .65 and not _stick_was_down[i]:
   _move_selection(-1 if thumb > 0 else 1)
   _stick_was_down[i] = true
  elif absf(thumb) < .35:
   _stick_was_down[i] = false

func _unhandled_input(event: InputEvent) -> void:
 if not _active or not event is InputEventKey or not event.pressed or event.echo:
  return
 match event.keycode:
  KEY_F10: toggle_menu()
  KEY_UP:
   if not _panel.visible: return
   _move_selection(-1)
  KEY_DOWN:
   if not _panel.visible: return
   _move_selection(1)
  KEY_ENTER, KEY_KP_ENTER:
   if not _panel.visible: return
   _accept()
  _:
   return
 get_viewport().set_input_as_handled()
