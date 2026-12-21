extends Node3D
## Archive masonry: the walking surface has weight; the suspended part doesn't.
## The original baked columns and vaults are intentionally left where they are.
const SURFACE=preload("res://art/surface914/surfaces.gd")
var particles:Array[MeshInstance3D]=[]
var homes:Array[Vector3]=[]
var lanterns:Array[OmniLight3D]=[]

func trim(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 SURFACE.apply(m,role,1.08)
 m.emission_enabled=true
 m.emission=Color(tint)
 m.emission_energy_multiplier=.24
 return m

func box(p:Vector3,s:Vector3,material:Material)->MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=s
 var n:=MeshInstance3D.new()
 n.mesh=b
 add_child(n)
 n.position=p
 n.material_override=material
 return n

func install(parent:Node3D)->void:
 name="ArchiveAir"
 parent.add_child(self)
 var stone:=trim("8e8691","stone")
 var brass:=trim("8b6c58","metal")
 var glass:=StandardMaterial3D.new()
 glass.albedo_color=Color("f1c291")
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var start:=Vector3(10,11,-24)
 var end:=Vector3(26,5,-8)
 var edge:=Vector3(1,0,-1).normalized()*2.68
 for i in [3,9,16,22]:
  var p:=start.lerp(end,(float(i)+.3)/23.)+edge
  var base=box(p+Vector3.UP*.15,Vector3(.32,.33,.32),stone)
  base.rotation.y=PI*.25
  box(p+Vector3.UP*.49,Vector3(.091,.70,.091),brass)
  box(p+Vector3.UP*.86,Vector3(.24,.23,.24),glass)
  box(p+Vector3.UP*.99,Vector3(.34,.064,.34),brass).rotation.y=PI*.25
  var warm:=OmniLight3D.new()
  add_child(warm)
  warm.position=p+Vector3.UP*1.08
  warm.light_color=Color("f1ad6d")
  warm.light_energy=1.29
  warm.omni_range=5.1
  lanterns.append(warm)
 # Backfill the walkway's isolated end only. The far column-shaped masses
 # above this sill stay visibly suspended, with material on their undersides.
 for i in range(-4,6):
  var angle:=float(i)*PI/20.
  var radial:=Vector3(cos(angle),0,sin(angle))
  var position:=radial*38.65
  var foundation=box(position+Vector3.UP*(-6.95),Vector3(5.96,12.1,.81),stone)
  foundation.rotation.y=PI*.5-angle
  var cap=box(position+Vector3.UP*(-.88),Vector3(6.13,.22,1.04),brass)
  cap.rotation.y=foundation.rotation.y
 var fleck:=StandardMaterial3D.new()
 fleck.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 fleck.albedo_color=Color("a499b9")
 for i in 28:
  var f:=float(i)/27.
  var p:=Vector3(30.9+6.84*f,4.2+5.73*sin(i*.88)*sin(i*.88),-11.18+17.1*f+1.53*sin(i*2.7))
  homes.append(p)
  var o=box(p,Vector3.ONE*(.033+.067*pow(sin(i*1.42),2.)),fleck if i%4 else brass)
  particles.append(o)
 seek(0.)

func seek(t:float)->void:
 for i in particles.size():
  var rise:=fposmod(t*.34+float(i)*.416,3.8)
  particles[i].position=homes[i]+Vector3(.26*sin(t*.71+i),rise,.32*cos(t*.46+i))
  particles[i].rotation=Vector3(t*.55+i,t*.28+i,t*.24)
 for i in lanterns.size():
  lanterns[i].light_energy=1.22+.16*sin(t*4.76+i*2.1)
