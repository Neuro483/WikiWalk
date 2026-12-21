extends Node3D
## Service turn, built as walkable-depth geometry rather than a rear plate.
var base_script:Script
const ROCK=preload("res://press/rock_wall_02.png")
const STONE=preload("res://art/surface914/stone.jpg")
const METAL=preload("res://art/surface914/metal.jpg")
const PAVE=preload("res://art/paving.jpg")
const WOOD=preload("res://press/old_wood_floor.png")
var lantern:Node3D
var wick:OmniLight3D
var bounce:SpotLight3D

func piece(p:Vector3,s:Vector3,mat:Material)->MeshInstance3D:
 return base_script.block(self,p,s,mat)

func brace(a:Vector3,b:Vector3,r:float,mat:Material)->void:
 var part:=piece((a+b)*.5,Vector3(r,r,a.distance_to(b)),mat)
 part.look_at(b,Vector3.UP)

func build(parent3d:Node3D,room:Node3D)->void:
 parent3d.add_child(self)
 base_script=load("res://press/ossuary_return1045.gd")
 name="OssuaryServiceTurn"
 var limestone:=[base_script.material(ROCK,"8b8679",.71),base_script.material(STONE,"898177",.68),base_script.material(ROCK,"797368",.69)]
 var rock:StandardMaterial3D=base_script.material(ROCK,"71645a",.79)
 var wet:StandardMaterial3D=base_script.material(ROCK,"514d44",1.01)
 wet.roughness=.38
 wet.metallic_specular=.36
 var floor:StandardMaterial3D=base_script.material(PAVE,"756d61",.74)
 var gutter:StandardMaterial3D=base_script.material(PAVE,"564d40",1.32)
 gutter.roughness=.38
 var iron:StandardMaterial3D=base_script.material(METAL,"674e40",1.26)
 var oak:StandardMaterial3D=base_script.material(WOOD,"615245",.91)
 # Long irregular quoin blocks like the cut at Port St Philipe, not a grid
 # of tiny uniform red bricks. Backing is set behind the sawn joints.
 var quarried:=base_script.material(STONE,"8d8270",.53) as StandardMaterial3D
 var undercut:=base_script.material(ROCK,"9b8a78",.61) as StandardMaterial3D
 for side in [-1,1]:
  piece(Vector3(side*2.445,2.,12.43),Vector3(2.31,8.0,.38),rock)
  for row in 6:
   var y:=.23+float(row)*.48
   var split:=.81+.22*sin(row*1.95)
   var inner:=piece(Vector3(side*(1.31+split*.5),y,12.104),Vector3(split-.034,.429,.33),undercut if row%3==0 else quarried)
   inner.rotation.z=.024*sin(row*1.6+side)
   var outer_w:=2.24-split
   piece(Vector3(side*(1.31+split+outer_w*.5),y+.042*sin(row*3.1),12.128),Vector3(outer_w-.04,.453,.32),limestone[(row+side+3)%3])
 piece(Vector3(0.,4.51,12.43),Vector3(2.58,2.62,.35),rock)
 for j in 9:
  var a:float=(float(j)+.5)*PI/9.0
  var crown:=piece(Vector3(1.37*cos(a),1.98+1.33*sin(a),12.112),Vector3(.32,.43,.38),quarried if j%3 else undercut)
  crown.rotation.z=a+PI/2.
 var header:OmniLight3D=room.light(Vector3(-.84,2.56,11.56),"dfcdb1",.43,3.54)
 header.omni_attenuation=1.24
 # Offset courses, weakly punched natural limestone and a continuous damp foot.
 for s in [-1,1]:
  for j in 6:
   var z:=12.84+.81*j
   if s>0 and z>15.6:continue
   for row in 5:
    var x:float=s*(1.482+.043*sin(j*2.9+row*1.12))
    var ashlar:=piece(Vector3(x,.23+.49*row,z+.12*(row%2)),Vector3(.32,.43+.033*cos(j+row*1.9),.77+.041*cos(row+j*2.2)),wet if row==0 else limestone[(j+row*2)%3])
    ashlar.rotation=Vector3(.017*sin(j+row),.048*cos(j*2.1+row),.023*sin(row*2.0+j))
  for j in 5:
   var z:=13.04+j*.88
   if s>0 and z>15.63:continue
   var voussoir:=piece(Vector3(1.34*s,2.77,z),Vector3(.47,.35,.82),limestone[(j+1)%3])
   voussoir.rotation.z=.55*s
 for j in 6:
  var fx:=-1.24+j*.53
  var edge:=piece(Vector3(fx,.029,15.92+.094*sin(j*2.41)),Vector3(.49,.12,.43),rock)
  edge.rotation.y=.041*sin(j*4.)
 # A branch is visible at right through two different occlusion planes.
 piece(Vector3(2.94,-.17,16.75),Vector3(3.55,.34,2.3),floor)
 piece(Vector3(3.23,1.52,15.53),Vector3(3.85,3.04,.28),rock)
 piece(Vector3(3.26,1.51,17.90),Vector3(3.82,3.05,.26),wet)
 piece(Vector3(3.04,3.07,16.74),Vector3(3.83,.31,2.62),rock)
 var bend:=piece(Vector3(4.79,1.52,16.64),Vector3(.37,3.15,2.46),rock)
 bend.rotation.y=-.16
 for j in 5:
  for row in 5:
   var shard:=piece(Vector3(-1.28+.57*j,.24+.53*row,17.426+.07*sin(j*2.9+row)),Vector3(.52+.06*sin(row+j),.47,.24),wet if row<2 else limestone[(j+row)%3])
   if j>=4 and row<4:shard.position.z+=.10
   shard.rotation.y=.09*cos(j+row*1.9)
 var heading:=piece(Vector3(1.54,1.55,15.80),Vector3(.37,3.1,.42),limestone[1])
 heading.rotation.z=.055
 # There is a reason for the rail and footpath: dry strip next to an old drain.
 piece(Vector3(-.38,.006,15.24),Vector3(.29,.012,4.35),gutter)
 for j in 6:
  piece(Vector3(-.55,.062,13.63+j*.57),Vector3(.075,.07,.50),limestone[j%3])
 for j in 4:
  brace(Vector3(-1.36,1.85,13.13+j*.81),Vector3(-1.34,1.87,13.98+j*.81),.046,iron)
 for j in 3:
  var z:=14.02+j*1.09
  piece(Vector3(-1.295,1.858,z),Vector3(.07,.101,.061),iron)
 # Repair crib and scattered angular chips stay behind the grate.
 for dx in [-.33,.33]:
  var bar:=piece(Vector3(.85+dx,.83,17.075),Vector3(.105,1.61,.12),oak)
  bar.rotation.z=.19
 for y in [.31,.84,1.35]:
  piece(Vector3(.86,y,17.065),Vector3(.80,.058,.099),oak)
 for j in 12:
  var f:=float(j)
  var chip:=piece(Vector3(-1.12+.55*abs(sin(f*2.583)),.046+.023*cos(f*1.5),14.97+.16*f),Vector3(.15+.05*sin(f*1.7),.12,.14),limestone[j%3])
  chip.rotation=Vector3(.17*f,.8*f,.21*f)
 # Edge light rakes the stone from a lower buried practical, not the camera.
 var recess:OmniLight3D=room.light(Vector3(2.62,1.42,16.82),"cbb58e",.38,4.30)
 recess.omni_attenuation=1.28
 lantern=Node3D.new()
 lantern.name="PassingServiceLantern"
 add_child(lantern)
 base_script.box_fixture(lantern,iron)
 wick=OmniLight3D.new()
 wick.light_color=Color("f4bd7d")
 wick.omni_range=3.10
 wick.omni_attenuation=1.34
 lantern.add_child(wick)
 bounce=SpotLight3D.new()
 bounce.light_color=Color("edbc86")
 bounce.spot_range=4.78
 bounce.spot_angle=37.
 add_child(bounce)
 sample(-1.)

func sample(t:float)->void:
 var u:=smoothstep(583.85,586.38,t)
 var glow:=smoothstep(583.89,584.11,t)*(1.-smoothstep(586.06,586.39,t))
 lantern.visible=glow>.01
 lantern.position=Vector3(.06+3.46*u,1.34+.05*sin(u*PI*7.),16.51+.16*sin(u*PI))
 lantern.rotation.z=.115*sin(u*18.)
 wick.light_energy=1.62*glow
 bounce.position=lantern.position+Vector3(.13,-.09,.14)
 bounce.look_at(bounce.global_position+Vector3(.81,-.29,.33),Vector3.UP)
 bounce.light_energy=1.15*glow
