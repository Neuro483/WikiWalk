extends Node3D
## A window gives the archive a literal view onto the landing experiment.
const TEX=preload("res://art/references916/neubronner-dovecote.jpg")
const SURF=preload("res://art/surface914/surfaces.gd")
const SILL:=Vector3(.68,1.58,-.59)
var room:Node3D
var latch:Node3D
var sill:Node3D
var flyer:Node3D
var rig:Skeleton3D
var wing_l:int
var wing_r:int
var rest_l:Quaternion
var rest_r:Quaternion
var bulb:MeshInstance3D
var source_stamp:Node3D
var stamp_tip:Node3D
var pool:OmniLight3D
var season:OmniLight3D
var shutters:Array[Node3D]=[]
var lever:Node3D
var shell:Node3D

func paint(c:String,kind:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.92
 SURF.apply(m,kind,.94,true)
 return m

func box(p:Node3D,at:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var q:=MeshInstance3D.new()
 var a:=BoxMesh.new()
 a.size=s
 q.mesh=a
 q.material_override=m
 p.add_child(q)
 q.position=at
 return q

func paper(p:Node3D,at:Vector3,s:Vector2,img:Texture2D)->MeshInstance3D:
 var q:=MeshInstance3D.new()
 var a:=QuadMesh.new()
 a.size=s
 q.mesh=a
 var m:=StandardMaterial3D.new()
 m.albedo_texture=img
 m.albedo_color=Color("f9e5cd")
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 q.material_override=m
 p.add_child(q)
 q.position=at
 return q

func install(w:Node3D)->void:
 room=w
 name="EditProofDovecote1320"
 var oak:=paint("856557","wood")
 var brick:=paint("665c68","brick")
 var plate:=paint("8c7c66","metal")
 var card:=paint("e4cba7","plaster")
 shell=Node3D.new()
 add_child(shell)
 # The small bay is bounded and open round the back; no stage-wide card.
 var x:=1.00
 var d:=-.86
 for side in [-1.,1.]:
  box(shell,Vector3(x+side*.66,1.12,d),Vector3(.12,2.25,.25),oak)
  box(shell,Vector3(x+side*.71,1.44,d-.11),Vector3(.14,1.61,.39),brick)
  box(shell,Vector3(x+side*.52,.91,d-.19),Vector3(.075,1.80,.08),plate)
 box(shell,Vector3(x,2.11,d),Vector3(1.48,.20,.30),oak)
 box(shell,Vector3(x,.80,d),Vector3(1.42,.12,.33),oak)
 box(shell,Vector3(x,1.40,d-.49),Vector3(1.32,1.19,.11),brick)
 box(shell,Vector3(x,1.74,d-.423),Vector3(.62,.44,.03),oak)
 bulb=box(shell,Vector3(x,1.74,d-.399),Vector3(.49,.33,.021),card.duplicate())
 var glass:StandardMaterial3D=bulb.material_override
 glass.emission_enabled=true
 glass.emission=Color("ffd08d")
 glass.emission_energy_multiplier=0.
 for divider in [-.11,.11]:
  box(shell,bulb.position+Vector3(divider,0,.017),Vector3(.031,.37,.018),oak)
 box(shell,bulb.position+Vector3(0,0,.019),Vector3(.50,.029,.018),oak)
 var spot:=Vector3(x,1.70,d-.22)
 pool=w.light(spot,"ffc58c",0.,3.12)
 season=w.light(Vector3(x,1.30,d+.17),"c1d5e7",.60,2.24)
 pool.shadow_enabled=false
 season.shadow_enabled=false
 sill=Node3D.new()
 shell.add_child(sill)
 sill.position=SILL+Vector3(.32,-.17,-.05)
 box(sill,Vector3(0,-.024,.16),Vector3(.91,.065,.51),oak)
 box(sill,Vector3(.0,-.018,.397),Vector3(.94,.048,.052),plate)
 latch=Node3D.new()
 shell.add_child(latch)
 latch.position=sill.position+Vector3(.39,-.06,.08)
 box(latch,Vector3(0,-.079,0),Vector3(.078,.19,.075),plate)
 box(latch,Vector3(-.04,-.10,.05),Vector3(.166,.054,.09),oak)
 for i in 5:
  box(shell,sill.position+Vector3(-.28,-.056-.022*i,.075+float(i)*.037),Vector3(.077,.021,.082),plate)
 # Paired record photograph and a real as-built reference at the station.
 var backing:=box(shell,Vector3(.56,1.041,-.240),Vector3(.58,.429,.073),card)
 backing.rotation.x=-.31
 var mount:=paper(backing,Vector3(0,.01,.046),Vector2(.556,.400),TEX)
 mount.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 source_stamp=Node3D.new()
 shell.add_child(source_stamp)
 source_stamp.position=Vector3(.72,.847,-.202)
 box(source_stamp,Vector3(0.,-.013,0),Vector3(.49,.027,.20),card)
 var mark:=Label3D.new()
 source_stamp.add_child(mark)
 mark.text="[1]  Feldhaus, 1910"
 mark.font_size=42
 mark.pixel_size=.0037
 mark.modulate=Color("493426")
 mark.outline_size=0
 mark.position=Vector3(0,.036,.103)
 mark.rotation.x=-.60
 stamp_tip=Node3D.new()
 shell.add_child(stamp_tip)
 stamp_tip.position=Vector3(.74,1.14,-.25)
 box(stamp_tip,Vector3.ZERO,Vector3(.082,.27,.078),oak)
 box(stamp_tip,Vector3(0,-.143,0),Vector3(.18,.077,.115),plate)
 var kit=preload("res://studio.gd").new()
 shell.add_child(kit)
 kit.cast("Book_Stack_2",Vector3(1.45,.876,-.231),.25,-.162)
 flyer=kit.cast("cast914/bird",Vector3.ZERO,.40,-.4)
 flyer.reparent(sill,false)
 var list:=flyer.find_children("*","Skeleton3D",true,false)
 if not list.is_empty():
  rig=list[0] as Skeleton3D
  wing_l=rig.find_bone("wing_root.L")
  wing_r=rig.find_bone("wing_root.R")
  rest_l=rig.get_bone_pose_rotation(wing_l)
  rest_r=rig.get_bone_pose_rotation(wing_r)
 # Support pivots have left/right coverage, not a flat iris.
 for side in [-1.,1.]:
  var door:=Node3D.new()
  shell.add_child(door)
  door.position=Vector3(x+side*.58,1.20,d+.13)
  box(door,Vector3(-side*.24,.01,0),Vector3(.49,.71,.040),oak)
  for y in [-.26,.29]:
   box(door,Vector3(-side*.07,y,.025),Vector3(.16,.06,.062),plate)
  shutters.append(door)

func sample(t:float)->float:
 var src:=smoothstep(898.65,899.44,t)
 var stamp:=smoothstep(898.78,899.10,t)*(1.-smoothstep(899.14,899.41,t))
 stamp_tip.position.y=1.14-.125*stamp
 source_stamp.visible=src>.98
 var power:=smoothstep(899.11,899.83,t)
 var glass:StandardMaterial3D=bulb.material_override
 glass.albedo_color=Color("745666").lerp(Color("ffd092"),power)
 glass.emission_energy_multiplier=.86*power
 pool.light_energy=.15+1.11*power
 var time_bias:=smoothstep(923.20,925.40,t)-.71*smoothstep(926.36,928.28,t)
 season.light_color=Color("a7c3e6").lerp(Color("eba573"),time_bias)
 season.light_energy=.22+.53*time_bias
 var read:=smoothstep(902.15,905.42,t)*(1.-smoothstep(910.95,913.12,t))
 var open:=smoothstep(902.02,904.15,t)
 for i in shutters.size():shutters[i].rotation.y=(2*i-1)*1.58*open
 var loosen:=smoothstep(907.20,907.55,t)
 latch.rotation.x=-.77*loosen
 var dt:=maxf(t-907.44,0.)
 var bend:=loosen*.29*sin(dt*16.8)*exp(-dt*2.15)
 sill.rotation.x=bend
 var land:=smoothstep(904.2,905.96,t)
 var leave:=smoothstep(912.62,914.93,t)
 flyer.position=Vector3(1.72,.98,-.66).lerp(Vector3(-.08,.015,.255),land).lerp(Vector3(-1.80,1.41,-1.23),leave)
 flyer.rotation.y=lerpf(1.56,-.39,smoothstep(904.95,905.94,t))
 flyer.rotation.x=-.34*(1.-land)+.19*loosen*sin(dt*13.)*exp(-dt*2.8)
 if rig:
  var flight:=maxf(1.-land,leave)
  var wing:=lerpf(.88,.73*sin(t*34.)+.063*sin(dt*14.),flight)
  rig.set_bone_pose_rotation(wing_l,rest_l*Quaternion(Vector3.FORWARD,wing))
  rig.set_bone_pose_rotation(wing_r,rest_r*Quaternion(Vector3.FORWARD,-wing))
 return read
