extends RefCounted

## Yard face of the threshold. In front the camera sees the existing dovecote.
## In reverse, the interior runner ends at a garden arch laid in the same axis.
func assemble(d:Node3D)->void:
 var root:=Node3D.new()
 root.name="PharmacyGardenExit"
 d.add_child(root)
 var hull:=StaticBody3D.new()
 root.add_child(hull)
 var stone:StandardMaterial3D=d.surface("897984",preload("res://press/rock_wall_02.png"))
 var wood:StandardMaterial3D=d.surface("6f514d",preload("res://press/old_wood_floor.png"))
 var paving:StandardMaterial3D=d.surface("a4958c",preload("res://art/paving.jpg"))
 paving.uv1_scale=Vector3(2.,2.,1.)
 var brick:StandardMaterial3D=d.surface("815953",preload("res://art/surface914/brick.jpg"))
 d.box(root,Vector3(0,.026,8.35),Vector3(9.3,.014,6.65),paving)
 for i in 12:
  d.box(root,Vector3(0,.037,5.25+.46*i),Vector3(1.70,.022,.438),brick)
 for side in [-1,1]:
  var x:=float(side)
  d.yard_collision(hull,d.box(root,Vector3(x*1.14,1.43,9.78),Vector3(.34,2.86,.8),stone))
  d.box(root,Vector3(x*1.14,.20,9.78),Vector3(.53,.4,.91),stone)
  d.box(root,Vector3(x*1.14,2.55,9.78),Vector3(.51,.21,.97),stone)
  d.yard_collision(hull,d.box(root,Vector3(x*3.00,1.72,9.89),Vector3(3.43,3.44,.55),stone))
  d.box(root,Vector3(x*2.67,1.65,9.58),Vector3(.95,1.26,.092),wood)
  for i in 6:
   d.box(root,Vector3(x*2.67,1.14+.2*i,9.51),Vector3(.84,.043,.063),wood)
  d.box(root,Vector3(x*2.67,1.02,9.50),Vector3(1.15,.12,.25),stone)
 for i in 9:
  var a:=PI*float(i)/8.
  var voussoir:MeshInstance3D=d.box(root,Vector3(cos(a)*1.12,2.59+sin(a)*.95,9.8),Vector3(.44,.33,.79),stone)
  voussoir.rotation.z=a
 d.yard_collision(hull,d.box(root,Vector3(0,3.81,9.88),Vector3(9.47,.47,.68),stone))
 d.box(root,Vector3(0,4.10,9.93),Vector3(9.55,.14,1.14),wood)
 d.box(root,Vector3(0,3.33,10.52),Vector3(2.15,.19,1.46),wood)
 var back_fill:OmniLight3D=d.room.light(Vector3(-.84,2.21,9.23),"ffb579",.60,2.5)
 back_fill.omni_attenuation=1.6
