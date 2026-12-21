extends SceneTree
## Runs without a headset. GUI part requires XR_RUNTIME_JSON to point to a
## missing runtime so it cannot attach to another test's real device.
const XR_MODULE=preload("res://press/wikiwalk_xr.gd")

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var route := Camera3D.new()
 root.add_child(route)
 route.rotation = Vector3(.3, 1.1, -.2)
 route.global_position = Vector3(3.0, 4.0, -6.0)
 route.make_current()
 var xr := XR_MODULE.new()
 root.add_child(xr)
 var old_primary := XRServer.primary_interface
 var old_origin := XRServer.world_origin
 var old_pose := route.global_transform
 var issued := XR_MODULE.route_heading(route.global_basis)
 var passed := issued.y.is_equal_approx(Vector3.UP)
 passed = passed and issued.z.is_equal_approx(Vector3(route.global_basis.z.x,0.,route.global_basis.z.z).normalized())
 var default_pose := XR_MODULE.route_pose(route.global_position,issued,1.68)
 var crouched_pose := XR_MODULE.route_pose(route.global_position,issued,1.28)
 passed = passed and default_pose.origin.is_equal_approx(route.global_position)
 passed = passed and crouched_pose.origin.is_equal_approx(Vector3(3.,3.60,-6.))
 passed = passed and crouched_pose.basis.is_equal_approx(issued)
 xr.set_eye_height(-10.)
 passed = passed and is_equal_approx(xr.get_eye_height(),1.1)
 xr.set_eye_height(23.)
 passed = passed and is_equal_approx(xr.get_eye_height(),2.05)
 passed = passed and is_equal_approx(XR_MODULE.comfort_ordinate(4.,2.,true,.016),4.)
 passed = passed and absf(XR_MODULE.comfort_ordinate(4.,3.8,false,.016)-4.) <= .080001
 xr.set_comfort_mode(false)
 xr.set_comfort_mode(true)
 var result_a: String = xr.start_xr(root,route)
 xr.stop_xr()
 var result_b: String = xr.start_xr(root,route)
 var after := is_instance_valid(route) and root.get_camera_3d() == route and not root.use_xr and not xr.is_active()
 passed = passed and after and not result_a.is_empty() and result_a == result_b
 passed = passed and XRServer.primary_interface == old_primary
 passed = passed and XRServer.world_origin.is_equal_approx(old_origin)
 passed = passed and route.global_transform.is_equal_approx(old_pose)
 print("XR_FALLBACK_DISPLAY=", DisplayServer.get_name())
 print("XR_FALLBACK_REJECT_1=", result_a)
 print("XR_FALLBACK_REJECT_2=", result_b)
 print("XR_FALLBACK_CAMERA_RESTORED=", after)
 print("XR_FALLBACK_TRACK_POSE_UNCHANGED=", route.global_transform.is_equal_approx(old_pose))
 print("XR_FALLBACK_TEST=", "PASS" if passed else "FAIL")
 quit(0 if passed else 1)
