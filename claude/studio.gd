extends Node3D
var keep_original_materials=false
var motion=[]
var movies=[]
var walkers: Array[Dictionary]=[]
var route_stage:=-1
var file_cache={}
var ending_meal:Node3D
var ending_lamp:OmniLight3D
func asset(n):
 if not file_cache.has(n):file_cache[n]=load("res://art/"+n)
 return file_cache[n]
func cast(n,p,h,angle=0.,clip=""):
 var anchor=Node3D.new()
 add_child(anchor)
 anchor.position=p
 anchor.rotation.y=angle
 var child=asset(n+(".gltf" if ResourceLoader.exists("res://art/"+n+".gltf") else ".glb")).instantiate()
 anchor.add_child(child)
 if not keep_original_materials:preload("res://art/surface914/surfaces.gd").touch_imports(child,n)
 var bb=AABB()
 var init=false
 for m in child.find_children("*","MeshInstance3D",true,false):
  var box=anchor.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
  bb=bb.merge(box) if init else box
  init=true
 var sc=h/maxf(.001,bb.size.y)
 var pivot=Vector3(bb.get_center().x,bb.position.y,bb.get_center().z)
 if n=="rat":
  sc=h/.258
  pivot=Vector3.ZERO
 if n in ["Horse","Pigeon","worker","Rabbit","Tentacle"]:pivot=Vector3.ZERO
 child.position-=pivot
 anchor.scale=Vector3.ONE*sc
 anchor.set_meta("height",h)
 anchor.set_meta("scale0",sc)
 anchor.set_meta("role",n)
 if clip!="":
  var players=child.find_children("*","AnimationPlayer",true,false)
  if players.is_empty():return anchor
  var player=players[0]
  player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
  for a in player.get_animation_list():
   if a==clip or (not player.has_animation(clip) and (a.ends_with(clip) or clip in a)):
    player.play(a)
    motion.append([player,player.get_animation(a).length,anchor,a])
    break
 return anchor
func print_at(n,p,width,ry=0.,grid=1,aspect=0.,defer_atlas:bool=false):
 var q=MeshInstance3D.new()
 add_child(q)
 q.position=p
 q.rotation.y=ry
 q.mesh=QuadMesh.new()
 var m=StandardMaterial3D.new()
 var tex:Texture2D=null if defer_atlas and aspect>0. else asset(n)
 m.albedo_texture=tex
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.alpha_scissor_threshold=.4
 q.material_override=m
 q.mesh.size=Vector2(width,width/(aspect if aspect>0 else float(tex.get_width())/tex.get_height()))
 if grid>1:
  m.uv1_scale=Vector3(.997/grid,.997/grid,1.)
  movies.append([m,grid])
 else:q.set_meta("caption",n.get_basename())
 return q
func pass_by(n,p,end,h,speed,clip="",mode="walk"):
 var o=cast(n,p,h,0,clip)
 # Rendered yaw-zero profile: Hawk, rat and butterfly face -Z.
 var yaw_offset:=PI if n in ["Hawk","rat","butterfly"] else 0.
 var start:=0.
 var mid:Vector3=p.lerp(end,.5)
 var duration:float=speed
 var idle:StringName=&"Idle"
 match n:
  "Hawk":
   start={-1:17.2,2:108.4,3:151.6,6:300.7,12:533.4,20:866.4}.get(route_stage,0.)
   # Keep both ends well off the set. Extend linearly as the bird leaves,
   # rather than jumping back to its first visible point every few seconds.
   duration=maxf(duration,8.0)
   if route_stage==3:
    p=Vector3(13.6,6.45,-4.55)
    end=Vector3(-14.6,5.63,-.69)
    duration=9.65
  "butterfly":
   start=978.9
   p=Vector3(-3.2,.05,2.52)
   mid=Vector3(-1.04,1.96,.38)
   end=Vector3(3.21,.06,-1.47)
   idle=&""
  "Pigeon":
   idle=&"CharacterArmature|Idle"
   start=384.05 if route_stage==9 else 435.15
   p=Vector3(-2.87,.091,2.62)
   mid=Vector3(-1.21,.091,3.54)
   end=Vector3(1.55,.091,3.05)
   duration=5.8
   if route_stage==10:
    p=Vector3(2.82,.091,3.83)
    mid=Vector3(1.76,.091,4.14)
    end=Vector3(.34,.091,3.65)
    duration=4.64
  "rat":
   start=588.55
   p=Vector3(-1.48,.038,-1.86)
   mid=Vector3(-.72,.038,-2.62)
   end=Vector3(1.47,.038,-3.39)
   duration=3.0
   idle=&"rat_idle"
  "Characters_GermanShepherd":
   start=357.4
   p=Vector3(-5.84,.045,-7.35)
   mid=Vector3(-.95,.045,-6.76)
   end=Vector3(5.41,.045,-6.22)
 var route={"actor":o,"from":p,"mid":mid,"to":end,"start":start,"duration":duration,"mode":mode,"yaw":yaw_offset,"idle":idle}
 if n in ["rat","Pigeon"]:
  # Play the stride by ground distance, not time; flight ease no longer
  # leaves legs churning at the first and last footprint.
  route["stride"]=.78 if n=="rat" else .89
 if n=="butterfly":
  var rigs=o.find_children("*","Skeleton3D",true,false)
  if not rigs.is_empty():
   var rig:Skeleton3D=rigs[0]
   var rest=[]
   for name99 in ["bl1","br1"]:
    var j=rig.find_bone(name99)
    if j>=0:rest.append([j,rig.get_bone_global_pose(j)])
   route["rig"]=rig
   route["wings"]=rest
 walkers.append(route)
 o.position=p
 return o

func _walk_point(route:Dictionary,t:float)->Vector3:
 var f=(t-float(route.start))/float(route.duration)
 var p:Vector3=route.from
 var q:Vector3=route.to
 if route.mode=="fly":
  var at:=p.lerp(q,clampf(f,-4.,5.))
  at.y=lerpf(p.y,q.y,clampf(f,0.,1.))+.38*sin(t*2.1)
  # Cross below the skyline only over the open street. Outside it,
  # arc above the eaves instead of following the chord through façades.
  if route_stage in [-1,6]:
   var sky:=smoothstep(4.8,11.8,absf(at.x))
   at.y=lerpf(at.y,16.3,sky)
  return at
 var u:=smoothstep(0.,1.,f)
 var m:Vector3=route.mid
 var at:=p.lerp(m,u).lerp(m.lerp(q,u),u)
 if route.mode=="insect":
  # Its original rig folds on landing; the flight has one ascent,
  # a small hover and an approach to a leaf instead of scraping the ground.
  at.y+=.50*sin(PI*u)*(.58+.42*sin(t*5.2))
 return at

func _walkers_at(t:float):
 for route in walkers:
  var o:Node3D=route.actor
  var p:=_walk_point(route,t)
  var span:=float(route.duration)
  var f:=(t-float(route.start))/span
  # Tangent remains well defined while standing on the first or final footprint.
  var evaluated:=clampf(t,float(route.start)+.07,float(route.start)+span-.07)
  var direction:=_walk_point(route,evaluated+.032)-_walk_point(route,evaluated-.032)
  o.position=p
  o.rotation.y=atan2(direction.x,direction.z)+float(route.yaw)
  o.rotation.z=0.
  o.rotation.x=0.
  if route.mode=="fly":
   var wing_load:=sin(t*1.41+route_stage*1.12)
   o.rotation.z=.105*wing_load
   o.rotation.x=-.14*direction.normalized().y

  o.set_meta("route_clock",clampf(t-float(route.start),0.,span))
  if route.has("stride"):
   var sailed:=0.
   var prev:Vector3=route.from
   for j in range(1,7):
    var next:=_walk_point(route,lerpf(float(route.start),clampf(t,float(route.start),float(route.start)+span),j/6.))
    sailed+=prev.distance_to(next)
    prev=next
   o.set_meta("stride_cycles",sailed/float(route.stride))

  o.set_meta("route_idle",route.idle if f<=.015 or f>=.985 else &"")
  if route.mode=="insect":
   var wing:=sin(PI*smoothstep(.03,.97,f))
   o.rotation.z=.17*sin(t*4.8)*wing
   if route.has("rig"):
    var rig:Skeleton3D=route.rig
    var axis:=rig.global_basis.inverse()*o.global_basis.z.normalized()
    var angle:float=(.62+.51*sin(t*TAU*(7.75+.27*sin(t*4.))))*wing
    for j in route.wings.size():
     var saved:Transform3D=route.wings[j][1]
     saved.basis=Basis(axis.normalized(),angle*(1. if j==0 else -1.))*saved.basis
     rig.set_bone_global_pose(route.wings[j][0],saved)

  # No scaling or visibility toggle at either endpoint. Land/idle in place,
  # or leave the sky geographically and remain outside the shot.
func run(t):
 if is_instance_valid(ending_meal):
  ending_lamp.light_energy=.94*smoothstep(1035.63,1038.7,t)
 for v in movies:
  var k=int(t*8)%(v[1]*v[1])
  v[0].uv1_offset=Vector3(float(k%v[1])+.001,float(k/v[1])+.001,0)/v[1]
 _walkers_at(t)
 for a in motion:
  if not a[2].is_visible_in_tree():continue
  if a[2].has_meta("greet"):
   var age=(Time.get_ticks_msec()-a[2].get_meta("greet"))*.001
   var salute="Wave" if a[0].has_animation("Wave") else "Idle_2_HeadLow"
   if a[0].has_animation(salute) and age<minf(a[0].get_animation(salute).length,1.64):
    if a[0].current_animation!=salute:a[0].play(salute)
    a[0].seek(age,true)
    continue
   a[0].play(a[3])
   a[2].remove_meta("greet")
  var source_time:float=t
  var clip:StringName=a[3]
  if a[2].has_meta("route_clock"):
   source_time=float(a[2].get_meta("route_clock"))
   var idle:StringName=a[2].get_meta("route_idle")
   if idle!=&"" and a[0].has_animation(idle):
    clip=idle
    source_time=t
  if a[0].assigned_animation!=clip:a[0].play(clip)
  var rate:=1.46 if a[2].get_meta("role")=="Horse" else 1.
  var period:=maxf(.01,a[0].get_animation(clip).length)
  if clip==a[3] and a[2].has_meta("stride_cycles"):source_time=period*float(a[2].get_meta("stride_cycles"))
  a[0].seek(fposmod(source_time*rate,period),true)
func populate(z,w):
 route_stage=z
 if z==25:dress_ending_meal(w)
 if z in [2,3]:
  if z==2:
   print_at("Earth.png",Vector3(-6.02,5.28,-7.75),1.97,.91,4)
  else:
   print_at("Work.png",Vector3(5.22,5.06,-6.8),1.95,-.89,4)
  pass_by("Hawk",Vector3(-12,6,-1),Vector3(12,5,-4),.53,7.,"","fly")
 if z in [4,5,23,24]:
  for side in [-1,1]:
   for j in 5:
    # the open bank has no colonnade: vines there used to hang in the empty sky
    if z!=24:cast("vine_corner",Vector3(side*6.92,4.23,7.5-j*4),1.63,side*1.57)
    cast("flower_box",Vector3(side*6.36,.06,7.8-j*4),.72,-side*1.57)
  if z==23:
   pass_by("butterfly",Vector3(-3,.74,2.65),Vector3(3,1.08,-1.62),.19,7.65,"","insect")
  if z==5:
   print_at("Bus.jpg",Vector3(4.88,2.7,-5.7),2.5,-.4)
 if z in [6,7,8]:
  cast("market_stall_blue",Vector3(6,.02,-4.2),3.7,-.64)
  for j in 4:
   cast(["barrel_open","crate_apples_angled","jutesack_open"][j%3],Vector3(4.3+j*.92,.05,-1.7),.83 if j!=1 else .42,.27*j)
  if z==7:cast("car2-trb1-2008",Vector3(-8.57,.026,-.75),1.13,.09)
  if z==6:pass_by("Hawk",Vector3(-14,5.74,-9),Vector3(13,3.8,2),.44,7.7,"","fly")
 if z in [9,10]:
  for i in 3:
   # Store sacks by the entryway, not against the actor's arms at the worktop.
   var aisle_z:float=(5.18-i*.57) if z==9 else (3.4-i*.93)
   cast("jutesack_open",Vector3(3.75,.02,aisle_z),.87,.6*i)
  var photo=print_at("Neubronner.jpg",Vector3(2.28,2.46,-4.81),2.65,-.27)
  if z==9:mount_pharmacy_print(photo)
  pass_by("Pigeon",Vector3(3.3,.09,1.9),Vector3(-3.3,.09,2.5),.51,7.4,"Walk")
 if z==12:
  pass_by("Hawk",Vector3(-25,16.,-34),Vector3(26,10.8,-29),.65,9.1,"","fly")
 if z in [13,14,15,16]:
  if z==14:
   pass_by("rat",Vector3(-1.85,.04,-2.9),Vector3(1.77,.04,-4.75),.29,5.1,"run")
  if z==15:
   w.projection.hide()
   print_at("cohl.jpg",Vector3(-1,2.65,-5.63),4.61,0,8).name="Cohl"
   cast("barrel_open",Vector3(-4.81,.03,6.17),1.1)
  else:
   for s in [-1,1]:
    for j in 4:cast("barrel_open" if j%2 else "jutesack_open",Vector3(2.33*s,.04,6-j*4+.24*s),.62+j*.13,.5*j)
 if z in [17,18,19]:
  print_at("Dome.jpg",Vector3(-4.8,16.54,-8.45),2.19,PI/2)
  print_at("Pantheon.png",Vector3(4.85,16.59,-8.9),2.4,-PI/2)
  cast("Desktop",Vector3(-3.73,15.06,-10.51),.83,.21)
  if z in [18,19]:cast("worker",Vector3(-1.51,14.04,-11.65),1.73,1.2,"build")
  for j in 4:
   for s in [-1,1]:
    cast("window_rounded",Vector3(s*3.43,3.4+j*3,9.5-j*3.6),2.42,-s*PI/2)
 if z==20:
  # Someone has kept a rooftop garden and their first computer alive.
  for i in 6:
   var pot=cast("flower_box",Vector3(-4.75,14.93,-18.-i*2.52),.61,PI/2)
   if i in [0,2,4]:cast("vine_corner",Vector3(-4.82,13.43,-18.48-i*2.52),1.58,PI/2)
  cast("table_prebuild",Vector3(-3.23,14.035,-25.97),.9,.45)
  cast("Desktop",Vector3(-3.26,14.918,-26.02),.87,.55)
  cast("barrel_open",Vector3(-4.,14.02,-27.44),1.01,.22)
  cast("flower_box",Vector3(-4.,14.94,-27.44),.5,.9)
  pass_by("Hawk",Vector3(-26.,18.7,-45.),Vector3(24.,22.1,-34.),.54,14.1,"","fly")
  for s in [-1,1]:
   for j in 5:cast("roof_red_dormer_window",Vector3(s*6.6,13.,-18-j*3.2),2.6,-s*1.57)
 if z==21:
  for i in 4:print_at("Bulldozer.png",Vector3(-5.4+3.6*i,5.41,-5.46),3.5,0,4,7.)


func mount_pharmacy_print(photo:MeshInstance3D):
 # The same authentic portrait is a physical shop exhibit, not a second insert.
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("645344")
 mat.albedo_texture=preload("res://press/plank_flooring_04.png")
 mat.roughness=.92
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 var size:Vector2=photo.mesh.size
 for p in [[Vector3(0,0,-.045),Vector3(size.x+.12,size.y+.12,.073)],
     [Vector3(-.84,-1.34,-.16),Vector3(.085,2.22,.11)],
     [Vector3(.84,-1.34,-.16),Vector3(.085,2.22,.11)],
     [Vector3(0,-.5*size.y-.07,-.012),Vector3(size.x+.15,.065,.104)]]:
  var shape=BoxMesh.new()
  shape.size=p[1]
  var n=MeshInstance3D.new()
  n.mesh=shape
  n.material_override=mat
  photo.add_child(n)
  n.position=p[0]

func dress_ending_meal(w:Node3D):
 # The dish shares the real desk surface, without touching or moving the CRT.
 ending_meal=Node3D.new()
 ending_meal.name="EndingMeal"
 add_child(ending_meal)
 for record in w.movers:
  if record[2]=="food":
   var object:MeshInstance3D=record[0]
   object.position+=Vector3(.32,-.088,0.)
   record[1]=object.position
   if object.mesh is CylinderMesh:
    object.material_override.albedo_color=Color("f7e5cd")
    object.material_override.albedo_texture=preload("res://press/stoneware.png")
    object.material_override.roughness=.53
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("735641")
 mat.albedo_texture=preload("res://art/surface914/wood.jpg")
 mat.roughness=.91
 var trivet=BoxMesh.new()
 trivet.size=Vector3(.68,.034,.51)
 meal_piece(trivet,Vector3(1.72,.942,.763),mat).rotation.y=-.12
 var silver=StandardMaterial3D.new()
 silver.albedo_color=Color("b8a799")
 silver.albedo_texture=preload("res://press/patina.png")
 silver.metallic=.46
 silver.roughness=.47
 var spoon=SphereMesh.new()
 spoon.radial_segments=9
 spoon.rings=4
 meal_piece(spoon,Vector3(2.126,.938,.909),silver).scale=Vector3(.089,.018,.137)
 var handle=BoxMesh.new()
 handle.size=Vector3(.034,.009,.235)
 meal_piece(handle,Vector3(2.17,.937,.741),silver).rotation.y=-.25
 ending_lamp=w.light(Vector3(1.65,1.98,1.81),"ffc393",0.,2.15)
 ending_lamp.omni_attenuation=1.38

func meal_piece(mesh:Mesh,p:Vector3,m:Material)->MeshInstance3D:
 var part=MeshInstance3D.new()
 part.mesh=mesh
 part.material_override=m
 ending_meal.add_child(part)
 part.position=p
 return part
