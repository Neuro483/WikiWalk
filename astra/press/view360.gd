extends Node3D
## A second camera follows the authored position, not authored mouse/turn input.
const THRESHOLDS=preload("res://tools/wikiwalk360/seams_bat.gd")
const LIMIT:=PI/2.-.018
var camera:Camera3D
var thresholds:Node3D
var source:Camera3D
var yaw:=0.
var pitch:=0.
var route_heading:=0.
var have_heading:=false
var follow:=false
var sensitivity:=1.
var pad:=-1
var enabled:=false
func setup(src:Camera3D)->void:
 source=src
 camera=Camera3D.new()
 camera.name="PanoramaEye"
 add_child(camera)
 thresholds=THRESHOLDS.new()
 add_child(thresholds)
 thresholds.hide()
func start(t:float)->void:
 enabled=true
 thresholds.show()
 have_heading=false
 reset_view()
 sample(t,0.,false)
 camera.make_current()
func stop(restore:=true)->void:
 enabled=false
 thresholds.hide()
 pad=-1
 if restore and is_instance_valid(source):source.make_current()
func reset_view()->void:
 if not is_instance_valid(source):return
 yaw=0.
 pitch=asin(clampf(-source.global_basis.z.y,-1.,1.))
func use_follow(on:bool)->void:
 if not on and follow:reset_view()
 follow=on
func rotate_input(delta:Vector2)->void:
 if not enabled or follow:return
 yaw=wrapf(yaw-delta.x,-PI,PI)
 pitch=clampf(pitch-delta.y,-LIMIT,LIMIT)
func read_pad(dt:float)->void:
 var all:=Input.get_connected_joypads()
 if pad<0 or not pad in all:pad=-1 if all.is_empty() else all.front()
 if pad<0:return
 stick_input(Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y)),dt)
func stick_input(v:Vector2,dt:float)->void:
 var mag:=v.length()
 if mag>.20:rotate_input(v.normalized()*pow(clampf((mag-.20)/.80,0.,1.),1.35)*dt*2.7*sensitivity)
func sample(t:float,dt:float,controls:bool)->void:
 if not enabled or not is_instance_valid(source):return
 if controls:read_pad(dt)
 var src:=source.global_transform
 var authored:Transform3D=thresholds.sample(t,src)
 var d:=-authored.basis.z
 var r:=Vector2(-d.x,-d.z)
 if r.length_squared()>.0002:
  var heading:=atan2(r.x,r.y)
  route_heading=unwrap(heading)
  have_heading=true
 var target:=Basis(Vector3.UP,route_heading+yaw)*Basis(Vector3.RIGHT,pitch)
 if follow:target=src.basis.orthonormalized()
 camera.global_transform=Transform3D(target,src.origin)
 camera.environment=source.environment
 camera.attributes=source.attributes
 camera.fov=source.fov if follow else 72.
 camera.near=source.near
 camera.far=source.far
 camera.cull_mask=source.cull_mask
func unwrap(angle:float)->float:
 return route_heading+wrapf(angle-route_heading,-PI,PI) if have_heading else angle
