extends RefCounted
## Analytic (fixed 120 Hz) collision playback for story-time props.
## Caches do not depend on frame order, seek direction, or playback speed.

const STEP := 1.0 / 120.0
const EDGE := 12.8
const CAMERA_PAD := .205

static func floor_height(x: float, z: float, road_x: float) -> float:
 if absf(x-road_x)<1.8 and z>=-12. and z<=12.:
  return .115
 return .016

static func support_y(rotation_: Vector3, half: Vector3) -> float:
 var r := Basis.from_euler(rotation_)
 return absf(r.x.y)*half.x + absf(r.y.y)*half.y + absf(r.z.y)*half.z

static func trajectory(start: Vector3, initial_v: Vector3, initial_spin: Vector3, half: Vector3, road_x: float, is_paper: bool) -> Array[Transform3D]:
 var poses: Array[Transform3D]=[]
 var p := start
 var velocity := initial_v
 var spin := initial_spin
 var angles := Vector3.ZERO
 var gravity := 5.4 if is_paper else 8.2
 var air := 1.32 if is_paper else .23
 var restitution := .17 if is_paper else .33
 for i in 541:
  poses.append(Transform3D(Basis.from_euler(angles),p))
  var old_y := p.y
  var old_rotation := angles
  if is_paper:
   velocity.y -= gravity*STEP
   velocity.y *= exp(-STEP*.47)
   velocity.x += cos(i*STEP*8.+start.x+initial_spin.x)*STEP*.91
   velocity.z += sin(i*STEP*7.+initial_spin.z)*STEP*.67
  else:
   velocity.y-=gravity*STEP
  velocity.x *= exp(-STEP*air)
  velocity.z *= exp(-STEP*air)
  p+=velocity*STEP
  angles+=spin*STEP
  for axis in [0,2]:
   if absf(p[axis])>EDGE-half[axis]:
    p[axis]=signf(p[axis])*(EDGE-half[axis])
    velocity[axis]*=-.23
  var floor := floor_height(p.x,p.z,road_x)
  var extent := support_y(angles,half)
  if p.y-extent < floor:
   # Hit the visible surface with the lowest point of today's orientation,
   # not with the object's pivot; friction dissipates motion at the contact.
   var just_hit := old_y-support_y(old_rotation,half)>floor+.008
   p.y = floor + extent + .002
   if just_hit and velocity.y < -.76:
    velocity.y *= -restitution
    spin *= .58 if is_paper else .71
    velocity.x *= .75
    velocity.z *= .75
   else:
    velocity.y=0.
    velocity.x *= exp(-STEP*8.)
    velocity.z *= exp(-STEP*8.)
    spin *= exp(-STEP*10.)
    var rest_x := snappedf(angles.x,PI)
    var rest_z := snappedf(angles.z,PI if is_paper else PI/2.)
    angles.x=lerpf(angles.x,rest_x,1.-exp(-STEP*7.))
    angles.z=lerpf(angles.z,rest_z,1.-exp(-STEP*7.))
    p.y = floor+support_y(angles,half)+.002
 return poses

static func at(poses: Array[Transform3D], time: float, half: Vector3, road_x: float) -> Transform3D:
 var k := clampf(time/STEP,0.,float(poses.size()-1))
 var i := floori(k)
 var blend := poses[i].interpolate_with(poses[mini(i+1,poses.size()-1)],k-i)
 var y_extent := support_y(blend.basis.get_euler(),half)
 blend.origin.y=maxf(blend.origin.y,floor_height(blend.origin.x,blend.origin.z,road_x)+y_extent+.001)
 return blend

static func camera_clear(point: Vector3, body: Node3D) -> Vector3:
 var out := point
 for iteration in 4:
  var moved := false
  for thing in body.get_children():
   var shape := thing as CollisionShape3D
   if shape==null or shape.disabled or not shape.shape is BoxShape3D:
    continue
   var local := shape.to_local(out)
   var extent: Vector3 = shape.shape.size*.5+Vector3.ONE*CAMERA_PAD
   var clearance := extent-local.abs()
   if clearance.x<=0. or clearance.y<=0. or clearance.z<=0.:
    continue
   var axis := 0 if clearance.x<=clearance.z else 2
   if clearance.y<clearance[axis]:
    axis=1
   local[axis] = (-1. if local[axis]<0. else 1.)*extent[axis]
   out=shape.to_global(local)
   moved=true
  if not moved:
   break
 return out

# Tangible objects in the optional walkable market. Distant façades,
# pictures, lights overhead and soft plants are deliberately not blockers.
static func market_shapes(group: Node3D) -> Array:
 var parts=[]
 var roles = ["StreetLights","FireHydrant","Prop_Wagon","Crate_Wooden","car2-trb1-2008",
   "market_stall_blue","Desktop","Rabbit-Low","worker","Horse"]
 for root in group.get_children():
  # Structural pieces at foot height only. Their own bounds leave the
  # access points clear and match the actual geometry in the 360 walk.
  if root is MeshInstance3D and root.get_meta("market_contact",false):
   parts.append([root,root.get_aabb()])
   continue
  var role: String = root.get_meta("role","")
  if role not in roles and not role.begins_with("Characters_"):
   continue
  var bound := AABB()
  var first := true
  for mesh in root.find_children("*","MeshInstance3D",true,false):
   var local_box: AABB = (root.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
   bound=local_box if first else bound.merge(local_box)
   first=false
  if not first and bound.size.x>.001 and bound.size.z>.001:
   parts.append([root,bound])
 return parts

static func edge_depth(box: Rect2, point: Vector2) -> float:
 if not box.has_point(point):
  return -1.
 return minf(minf(point.x-box.position.x,box.end.x-point.x),minf(point.y-box.position.y,box.end.y-point.y))

static func market_clear(previous: Vector3, point: Vector3, objects: Array) -> bool:
 for item in objects:
  var root: Node3D=item[0]
  if not is_instance_valid(root) or not root.is_visible_in_tree() or absf(root.global_position.x-point.x)>9. or absf(root.global_position.z-point.z)>9.:
   continue
  var box: AABB=item[1]
  var a := root.to_local(previous)
  var b := root.to_local(point)
  # Player radius in the object's local unit system, kept separate from visual scale.
  var radius := .23/maxf(.001,minf(root.global_basis.x.length(),root.global_basis.z.length()))
  var compensated := Vector3.DOWN*1.5
  if root.to_local(point+compensated).y>box.end.y or b.y+.08 < box.position.y:
   continue
  var rect := Rect2(Vector2(box.position.x,box.position.z),Vector2(box.size.x,box.size.z)).grow(radius)
  var new_depth := edge_depth(rect,Vector2(b.x,b.z))
  if new_depth<0.:
   continue
  # If an actor arrived while the camera stood still, always allow escape.
  if new_depth>edge_depth(rect,Vector2(a.x,a.z))+.00001:
   return false
 return true
