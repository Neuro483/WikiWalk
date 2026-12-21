extends Node3D
## A second working route above the original archive. Everything here is
## scenery around the existing staging; the reader and bridge still play it.
const SKINS=preload("res://art/surface914/surfaces.gd")
const STUD=preload("res://studio.gd")
const SOURCE=preload("res://art/references916/kronberg-aerial.jpg")
var room
var wells
var wood:StandardMaterial3D
var stone:StandardMaterial3D
var iron:StandardMaterial3D
var glass:StandardMaterial3D
var queue:Dictionary={}
var kit:Node3D
var stair_walker:Node3D
var sorter:Node3D
var operator:Node3D
var press_handle:Node3D
var carriage:Node3D
var switch_handle:Node3D
var hoist_wheel:Node3D
var hoist_glass:StandardMaterial3D
var hoist_light:OmniLight3D
var rear_light:OmniLight3D
var delivery_run:Node3D
var walk_length:=1.

func mat(color:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 SKINS.apply(m,role,.81,true)
 return m

func box(parent:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var b:=BoxMesh.new()
 b.size=s
 n.mesh=b
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n

func group(p:Vector3,s:Vector3,m:Material,rot:=Vector3.ZERO)->void:
 if not queue.has(m):
  var surface:=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  surface.set_material(m)
  queue[m]=surface
 var cube:=BoxMesh.new()
 cube.size=s
 queue[m].append_from(cube,0,Transform3D(Basis.from_euler(rot),p))

func flush()->void:
 for material in queue:
  var n:=MeshInstance3D.new()
  n.mesh=queue[material].commit()
  add_child(n)
 queue.clear()

func light(p:Vector3,color:String,level:float,radius:float)->OmniLight3D:
 var lamp:OmniLight3D=room.light(p,color,level,radius)
 lamp.shadow_enabled=false
 return lamp

func lamp(p:Vector3,color:String,level:float,radius:float)->OmniLight3D:
 group(p+Vector3(0,.15,0),Vector3(.32,.08,.28),iron)
 group(p+Vector3(0,-.15,0),Vector3(.29,.067,.25),iron)
 group(p,Vector3(.20,.24,.18),glass)
 return light(p+Vector3(0,-.05,0),color,level,radius)

func roof_radius(z:float)->float:
 return lerpf(5.10,4.52,smoothstep(-5.4,4.9,z))

func roof_base(z:float)->float:
 return lerpf(7.23,5.81,smoothstep(-5.4,4.9,z))

func arch(a:float,z:float)->Vector3:
 return Vector3(11.94*cos(a),roof_base(z)+roof_radius(z)*sin(a),z)

func close_vault()->void:
 var ceiling=mat("4c4a58","wood")
 ceiling.cull_mode=BaseMaterial3D.CULL_DISABLED
 var lining=mat("62555d","stone")
 lining.cull_mode=BaseMaterial3D.CULL_DISABLED
 var strip=mat("575b6e","metal")
 strip.cull_mode=BaseMaterial3D.CULL_DISABLED
 var faint=StandardMaterial3D.new()
 faint.cull_mode=BaseMaterial3D.CULL_DISABLED
 faint.albedo_color=Color("4b516b")
 faint.emission_enabled=true
 faint.emission=Color("63719d")
 faint.emission_energy_multiplier=.16
 var builders:=[SurfaceTool.new(),SurfaceTool.new(),SurfaceTool.new()]
 var palette:=[ceiling,lining,faint]
 for i in builders.size():
  builders[i].begin(Mesh.PRIMITIVE_TRIANGLES)
  builders[i].set_material(palette[i])
 for k in 21:
  var z:float=-29.50+2.035*k
  var tz:float=z+2.035
  for j in 18:
   var a:=PI*float(j)/18.
   var b:=PI*float(j+1)/18.
   var vertex=[arch(a,z),arch(b,z),arch(b,tz),arch(a,tz)]
   var tray:=2 if j in [5,6] and k in [14,15,16,17] else (1 if j in [2,3,14,15] else 0)
   var roof:SurfaceTool=builders[tray]
   for idx in [0,2,1,0,3,2]:
    var v:Vector3=vertex[idx]
    roof.set_uv(Vector2(v.x*.77,v.z*.83))
    roof.add_vertex(v)
   if tray==2:
    var take_a:=arch(a,z).lerp(arch(a,tz),.5)
    var take_b:=arch(b,z).lerp(arch(b,tz),.5)
    for v:Vector3 in [take_a,take_b]:
     group(v-Vector3.UP*.15,Vector3(.11,.14,2.067),strip)
 for builder:SurfaceTool in builders:
  builder.generate_normals()
  var node:=MeshInstance3D.new()
  node.mesh=builder.commit()
  add_child(node)
 # No open sliver at the eaves or above the north and south masonry.
 for s in [-1,1]:
  group(Vector3(s*11.76,8.0,-13.1),Vector3(.39,2.45,32.9),stone)
  group(Vector3(s*11.76,7.46,7.50),Vector3(.39,3.8,11.2),stone)
 group(Vector3(0,10.43,12.86),Vector3(24.,1.45,.44),stone)
 group(Vector3(0,11.84,-29.3),Vector3(23.95,2.44,.55),stone)
 # Three sparse lights belong to the vault rather than floating loose.
 for pos:Vector3 in [Vector3(-3.9,6.69,2.80),Vector3(2.49,6.17,6.60),Vector3(-5.55,7.23,-5.22)]:
  var high:=roof_base(pos.z)+roof_radius(pos.z)*sqrt(1.-pow(pos.x/11.94,2.))
  group(Vector3(pos.x,(pos.y+high)*.5,pos.z),Vector3(.026,high-pos.y,.026),iron)
  group(pos+Vector3(0,-.07,0),Vector3(.67,.068,.51),wood)
  var shade:=pos-Vector3.UP*.15
  lamp(shade,"f1c48f",.59,3.8)

func rails(ax:Vector3,bx:Vector3,divisions:int)->void:
 var delta:=bx-ax
 var slope:=atan2(delta.y,Vector2(delta.x,delta.z).length())
 var heading:=atan2(delta.x,delta.z)
 for part in [.0,.49]:
  var pos:Vector3=(ax+bx)*.5+Vector3.UP*part
  group(pos,Vector3(.061,.074,delta.length()),iron,Vector3(-slope,heading,0))
 for j in divisions+1:
  var at:Vector3=ax.lerp(bx,float(j)/divisions)
  group(at+Vector3.UP*.21,Vector3(.064,.63,.062),iron)

func stairs_and_gantry()->void:
 # Parallel route: lower service court -> real stair tread -> upper landing
 # -> west gallery. Walkable ramp is recessed below visible oak nosings.
 for i in 20:
  var y:=.21*float(i+1)
  var z:=4.88+.311*float(i)
  group(Vector3(7.50,y-.116,z),Vector3(1.47,.226,.313),stone)
  group(Vector3(7.50,y-.019,z-.140),Vector3(1.5,.043,.115),wood)
 for z in [6.22,8.60,10.85]:
  var y:=.21*(1.+roundf((z-4.88)/.311))
  group(Vector3(6.91,y*.5,z),Vector3(.19,y,.21),iron)
  group(Vector3(8.09,y*.5,z),Vector3(.19,y,.21),iron)
 for s in [-1,1]:
  rails(Vector3(7.5+s*.72,.45,4.74),Vector3(7.5+s*.72,4.48,10.94),10)
 var rise:=4.21
 var run:=6.22
 room.solid(7.50,2.08,7.93,1.44,.12,sqrt(run*run+rise*rise),"",-atan2(rise,run))
 room.solid(7.50,4.16,11.10,1.48,.24,.73,"")
 for x in [-8.45,6.83]:
  var z:=11.42
  group(Vector3(x,4.24,z),Vector3(2.42,.15,1.64),wood)
  room.solid(x,4.24,z,2.37,.14,1.6,"")
 group(Vector3(-8.44,4.20,3.49),Vector3(2.25,.25,15.81),stone)
 group(Vector3(-8.44,4.333,3.49),Vector3(2.25,.029,15.81),wood)
 room.solid(-8.44,4.23,3.49,2.25,.23,15.82,"")
 rails(Vector3(-7.31,4.67,-4.40),Vector3(-7.31,4.67,11.41),23)
 for z in [-3.76,1.21,6.18,10.68]:
  group(Vector3(-7.36,2.13,z),Vector3(.38,4.27,.36),stone)
  group(Vector3(-9.48,3.68,z),Vector3(.86,.21,.70),iron)
  lamp(Vector3(-7.81,5.23,z),"e5bb8c",.91,3.47)
 # Wide rear landing is architectural rather than an inaccessible thin face.
 group(Vector3(-.72,4.205,11.63),Vector3(15.54,.23,1.53),wood)
 room.solid(-.72,4.205,11.63,15.54,.23,1.53,"")
 for x in [-5.7,-2.36,1.02,4.39]:
  group(Vector3(x,2.07,12.16),Vector3(.32,4.14,.36),stone)
 var steps_light:=lamp(Vector3(7.53,5.03,9.23),"f8ba87",1.24,4.04)
 steps_light.shadow_enabled=false
 lamp(Vector3(-2.87,5.98,12.12),"ecc497",1.68,5.1)
 lamp(Vector3(3.84,5.77,12.12),"fea775",1.12,3.8)

func proof_pass()->void:
 # Another workbench has its own employee and feed gate, not a second
 # giant projection. All surfaces are native material or the original print.
 var desk=STUD.new()
 add_child(desk)
 desk.keep_original_materials=true
 var at:=Vector3(-4.33,0.,6.54)
 desk.cast("table_prebuild",at,1.00,-.05)
 desk.cast("Book_Stack_2",at+Vector3(-.52,1.036,.02),.23,.14)
 desk.cast("Stool",at+Vector3(.86,0,.37),.50,.95)
 var base:=at+Vector3(.30,1.064,.04)
 group(base,Vector3(.66,.09,.43),iron)
 group(base+Vector3(.0,.071,.188),Vector3(.63,.08,.045),wood)
 group(base+Vector3(.0,.071,-.183),Vector3(.63,.08,.044),wood)
 press_handle=Node3D.new()
 add_child(press_handle)
 press_handle.position=base+Vector3(.316,.07,-.12)
 box(press_handle,Vector3(0,.129,.15),Vector3(.039,.071,.295),iron)
 box(press_handle,Vector3(0,.132,.322),Vector3(.13,.05,.083),wood)
 carriage=Node3D.new()
 add_child(carriage)
 carriage.position=base+Vector3(.0,.056,-.014)
 box(carriage,Vector3.ZERO,Vector3(.405,.038,.264),wood)
 var photo:=MeshInstance3D.new()
 var geom:=QuadMesh.new()
 geom.size=Vector2(.382,.233)
 photo.mesh=geom
 var paper:=StandardMaterial3D.new()
 paper.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 paper.albedo_texture=SOURCE
 paper.albedo_color=Color("bfb4a6")
 photo.material_override=paper
 carriage.add_child(photo)
 photo.position.y=.024
 photo.rotation.x=-PI*.5
 sorter=kit.cast("worker",at+Vector3(-.19,.015,.71),1.72,PI,"build")
 rear_light=lamp(at+Vector3(-.20,1.82,-.36),"ffca8d",1.91,4.04)

func lift_controls()->void:
 # Connect the extant travelling cabin to its own winch and operator.
 var at:=Vector3(4.46,0.,-4.04)
 var control:=at+Vector3(.08,.98,.14)
 group(at+Vector3(.13,.52,.11),Vector3(.35,1.03,.30),stone)
 group(control,Vector3(.46,.13,.35),iron)
 switch_handle=Node3D.new()
 add_child(switch_handle)
 switch_handle.position=control+Vector3(0,.092,.03)
 box(switch_handle,Vector3(0,.055,.01),Vector3(.043,.16,.057),iron)
 box(switch_handle,Vector3(0,.137,.015),Vector3(.13,.085,.098),wood)
 hoist_glass=glass.duplicate() as StandardMaterial3D
 hoist_glass.albedo_color=Color("6f665c")
 box(self,control+Vector3(.163,.088,.10),Vector3(.087,.044,.052),hoist_glass)
 hoist_light=light(control+Vector3(0,.44,.28),"ffd088",.37,2.08)
 operator=kit.cast("Characters_Matt",at+Vector3(-.34,.011,-.54),1.74,.47,"Idle")
 hoist_wheel=Node3D.new()
 add_child(hoist_wheel)
 hoist_wheel.position=Vector3(7.,1.957,-2.65)
 var cylinder:=CylinderMesh.new()
 cylinder.radial_segments=12
 cylinder.top_radius=.271
 cylinder.bottom_radius=.271
 cylinder.height=.195
 var n:=MeshInstance3D.new()
 n.mesh=cylinder
 n.material_override=iron
 n.rotation.x=PI*.5
 hoist_wheel.add_child(n)
 for i in 6:
  var a:=float(i)*TAU/6.
  box(hoist_wheel,Vector3(.183*cos(a),.183*sin(a),.112),Vector3(.040,.059,.030),wood).rotation.z=a
 group(Vector3(6.51,1.88,-2.65),Vector3(.097,1.39,.14),iron)
 group(Vector3(7.49,1.88,-2.65),Vector3(.097,1.39,.14),iron)
 group(Vector3(7.0,2.21,-2.69),Vector3(.98,.07,.07),iron)
 lamp(Vector3(7.05,1.72,-2.25),"ebbd87",.82,3.21)

func prepare(w,old)->void:
 room=w
 wells=old
 name="WorkingArchiveGallery"
 wood=mat("795747","wood")
 stone=mat("62586a","brick")
 iron=mat("61565a","metal")
 glass=StandardMaterial3D.new()
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glass.albedo_color=Color("e1ab72")
 kit=STUD.new()
 add_child(kit)
 kit.keep_original_materials=true
 # These generic floating tiles were previous decor, not any source or
 # article: the actual reader, presses and upstairs route replace them.
 for entry:Array in room.movers:
  if entry[2]=="paper":entry[0].hide()
 close_vault()
 stairs_and_gantry()
 proof_pass()
 lift_controls()
 delivery_run=preload("res://press/archive_delivery1121.gd").new()
 add_child(delivery_run)
 delivery_run.setup(w)
 stair_walker=kit.cast("Characters_Lis",Vector3(7.50,.01,3.55),1.69,0.,"Walk")
 walk_length=1.36
 flush()
 sample(893.)

func walking(t:float)->void:
 var approach:=smoothstep(898.1,903.5,t)
 var climb:=smoothstep(903.5,917.1,t)
 var turn:=smoothstep(917.1,920.5,t)
 var rear_cross:=smoothstep(920.5,931.3,t)
 var down_west:=smoothstep(931.3,942.45,t)
 var foot:=Vector3(7.50,.015,lerpf(3.55,4.73,approach))
 foot.y+=4.30*climb
 foot.z+=6.43*climb+.43*turn
 foot.x-=15.92*rear_cross
 foot.z-=8.23*down_west
 var angle:float=-PI*.5*turn-PI*.5*smoothstep(931.0,932.16,t)
 stair_walker.position=foot
 stair_walker.rotation.y=angle
 var length:=1.18*approach+7.61*climb+.43*turn+15.92*rear_cross+8.23*down_west
 stair_walker.set_meta("stride_cycles",length/walk_length)
 stair_walker.set_meta("route_clock",maxf(0.,t-898.1))
 stair_walker.set_meta("route_idle",&"Idle" if t<=898.13 or t>=942.41 else &"")

func reach_control(weight:float)->void:
 if weight<.002:return
 var bones:=operator.find_children("*","Skeleton3D",true,false)
 if bones.is_empty():return
 var rig:=bones[0] as Skeleton3D
 rig.force_update_all_bone_transforms()
 var upper:=rig.find_bone("UpperArm.L")
 var fore:=rig.find_bone("LowerArm.L")
 var fingers:=rig.find_bone("Middle1.L")
 if mini(upper,mini(fore,fingers))<0:return
 var shoulder:=rig.get_bone_global_pose(upper)
 var elbow:=rig.get_bone_global_pose(fore)
 var hand:=rig.get_bone_global_pose(fingers)
 var grab:=rig.to_local(switch_handle.to_global(Vector3(0.,.137,.019)))
 var target:=hand.origin.lerp(grab,weight)
 var u:=elbow.origin-shoulder.origin
 var v:=hand.origin-elbow.origin
 var span:=target-shoulder.origin
 if span.length()<.05 or minf(u.length(),v.length())<.01:return
 var axis:=span.normalized()
 var d:=clampf(span.length(),absf(u.length()-v.length())+.014,u.length()+v.length()-.014)
 var reach:=shoulder.origin+axis*d
 var h:=(u.length_squared()-v.length_squared()+d*d)/(2.*d)
 var r:=sqrt(maxf(0.,u.length_squared()-h*h))
 var bend:=u.slide(axis)
 if bend.length()<.005:bend=Vector3.DOWN.slide(axis)
 var hinge:=shoulder.origin+axis*h+bend.normalized()*r
 shoulder.basis=Basis(Quaternion(u.normalized(),(hinge-shoulder.origin).normalized()))*shoulder.basis
 elbow.basis=Basis(Quaternion(v.normalized(),(reach-hinge).normalized()))*elbow.basis
 elbow.origin=hinge
 rig.set_bone_global_pose(upper,shoulder)
 rig.force_update_all_bone_transforms()
 rig.set_bone_global_pose(fore,elbow)

func sample(t:float)->void:
 walking(t)
 delivery_run.seek(t)
 var grip:=smoothstep(902.8,904.31,t)*(1.-smoothstep(906.03,907.1,t))
 var extra:=smoothstep(921.,922.4,t)*(1.-smoothstep(923.36,924.48,t))
 var weight:=maxf(grip,extra)
 press_handle.rotation.x=-1.05*weight+.10*sin(weight*TAU)
 carriage.position.z=6.54+.04-.014+.16*weight
 rear_light.light_energy=1.72+.65*weight
 sorter.set_meta("route_clock",clampf(t-900.6,0.,34.26))
 sorter.set_meta("route_idle",&"idle" if t<901.6 or (t>907.5 and t<920.3) or t>926.1 else &"")
 var press:=smoothstep(934.65,935.47,t)
 var rest:=smoothstep(942.2,943.25,t)
 switch_handle.rotation.x=.83*(press-rest)
 operator.rotation.y=lerpf(.47,-1.05,smoothstep(935.48,937.2,t))
 hoist_wheel.rotation.z=(.03-wells.cabin.position.y)/.246
 hoist_glass.albedo_color=Color("6f665c").lerp(Color("ffd088"),press-rest)
 hoist_light.light_energy=.34+1.12*(press-rest)
 kit.run(t-893.)
 reach_control(smoothstep(934.28,935.04,t)*(1.-smoothstep(935.84,936.25,t)))
