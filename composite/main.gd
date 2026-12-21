extends Node
const GROUNDED_LINKS=preload("res://press/door_ground915.gd")
const BALCONY_PEEK=preload("res://press/door_peek915.gd")
const POND_TREES=preload("res://press/pond_trees1312.gd")
const MAIL_TREES=preload("res://press/mail_trees.gd")
const ARCHIVE_AIR=preload("res://press/archive_air.gd")
const SURFACES_914=preload("res://art/surface914/surfaces.gd")
var preserve_914_look=false
var player=CharacterBody3D.new()
var eye=Camera3D.new()
var routes={}
var safe=Vector3(-23.2,9.1,8.7)
var bob=0.0
var paused=false
var label=Label.new()
var test=false
var worlds
var index=0
var chunk=Node3D.new()
var target_exit
var cache={}
var switching=false
var tiles=Texture2DArray.new()
var skies={}
# Baked route files already store tightly packed little-endian float32 XYZ.
# Derive the Variant header from this engine and use its bulk conversion.
var route_vector_header:=var_to_bytes(PackedVector3Array())
var route_vector_float32:=var_to_bytes(PackedVector3Array([Vector3.ONE])).size()==20
func read_route_vectors(reader:FileAccess,count:int)->PackedVector3Array:
 if count==0:return PackedVector3Array()
 var raw:=reader.get_buffer(12*count)
 if route_vector_float32 and route_vector_header.size()==8 and raw.size()==12*count:
  var packed:=route_vector_header.duplicate()
  packed.encode_u32(4,count)
  packed.append_array(raw)
  var decoded:Variant=bytes_to_var(packed)
  if decoded is PackedVector3Array and decoded.size()==count:return decoded
 # Compatibility path for custom double-precision editor builds.
 var floats:=raw.to_float32_array()
 var vectors:=PackedVector3Array()
 vectors.resize(count)
 for i in count:
  vectors[i]=Vector3(floats[3*i],floats[3*i+1],floats[3*i+2])
 return vectors
func _ready():
 var src=FileAccess.get_file_as_bytes("res://light/tiles.bin")
 var images:Array[Image]=[]
 for j in 8:
  var pixels=src.slice(j*4096,(j+1)*4096)
  for i in 4096:pixels[i]*=17
  var img=Image.create_from_data(64,64,false,Image.FORMAT_L8,pixels)
  img.generate_mipmaps()
  images.append(img)
 tiles.create_from_images(images)
 worlds=JSON.parse_string(FileAccess.get_file_as_string("res://light/routes.json"))
 worlds[0][1].loggia[2]=[4.03,12.,-12.58] # visibly solid column at the bend
 chunk.free()
 chunk=Node3D.new()
 cache[0]=chunk
 build_chunk(worlds[0],0)
 setup()
 add_child(voice)
 add_child(effect)
 voice.finished.connect(next_line)
 enter(0)
 if "--test" in OS.get_cmdline_user_args():
  test=true
  run_test()
 if "--shots" in OS.get_cmdline_user_args():
  test=true
  shots()
func enter(id):
 switching=false
 if chunk.is_inside_tree():remove_child(chunk)
 index=posmod(id,worlds.size())
 # Only the current environment and the live view through its link stay resident.
 for key in cache.keys():
  if key!=index and key!=(index+1)%worlds.size():
   cache[key].free()
   cache.erase(key)
   skies.erase(key)
   materials.erase(key)
 var info=worlds[index]
 if not cache.has(index):
  chunk=Node3D.new()
  cache[index]=chunk
  build_chunk(info,index)
 chunk=cache[index]
 add_child(chunk)
 routes=info[1]
 safe=vec(info[3])
 target_exit=vec(info[4])
 var env=eye.environment
 env.background_color=Color(HAZE[index])
 get_window().title="WikiWalk 09.9   /   "+info[2]
 init_revision()
 flip=0.0
 reset()
 reset_voice()
 if not OS.get_cmdline_user_args().has("--test"):window_on_next()
func _exit_tree():
 for child in cache.values():
  if not child.is_inside_tree():child.free()
const SKY_TOP=["172369","51327f","0a0929","140e20","382260","273473"]
const HAZE=["a597c9","ffb778","282571","090d21","ff915f","daa6a2"]
const RANGE=[64.,53.,56.,24.,67.,42.]
const SUN=[Vector3(.32,1,-.28),Vector3(.82,.48,-.32),Vector3(-.55,.74,-.3),Vector3.DOWN,Vector3(.96,.29,-.29),Vector3(-.3,.64,-.9)]
var materials={}
func rgb(hex):
 var c=Color(hex)
 return Vector3(c.r,c.g,c.b)
func sky_for(node,id):
 var sky=MeshInstance3D.new()
 sky.mesh=QuadMesh.new()
 sky.mesh.size=Vector2(2,2)
 sky.extra_cull_margin=180
 var m=ShaderMaterial.new()
 m.shader=preload("res://horizon.gdshader")
 if id==2:
  var n=Image.create_from_data(256,256,false,Image.FORMAT_L8,FileAccess.get_file_as_bytes("res://light/clouds.bin"))
  n.generate_mipmaps()
  m.set_shader_parameter("clouds",ImageTexture.create_from_image(n))
  m.set_shader_parameter("night",true)
 m.set_shader_parameter("high",rgb(SKY_TOP[id]))
 m.set_shader_parameter("low",rgb(HAZE[id]))
 m.set_shader_parameter("sun",SUN[id])
 if id==4:
  m.set_shader_parameter("dusk_photo",preload("res://press/sky.jpg"))
  m.set_shader_parameter("dusk_mix",.59)
  m.set_shader_parameter("sun_gain",.43)
 sky.material_override=m
 m.render_priority=-127
 skies[id]=m
 node.add_child(sky)
const ROOF_POST_REBATE=preload("res://press/roof_post_rebate.gd")
func build_chunk(data,id,cinematic_roof:=false):
 var collisions=FileAccess.open("res://light/%d.colbin"%id,FileAccess.READ)
 var reader=FileAccess.open("res://light/%d.bin"%id,FileAccess.READ)
 var material=ShaderMaterial.new()
 material.shader=preload("res://press/quarry_light917.gdshader") if id==3 else preload("res://shade.gdshader")
 material.set_shader_parameter("night",id==2)
 material.set_shader_parameter("range_m",RANGE[id])
 material.set_shader_parameter("mist",rgb(HAZE[id]))
 materials[id]=material
 material.set_shader_parameter("tiles",tiles)
 for pair in [[0,1],[8,4],[9,2]]:
  var layer=pair[1]
  var section=Node3D.new()
  section.name="Part"+str(layer)
  chunk.add_child(section)
  if layer==1:
   sky_for(section,id)
   if id==3:preload("res://press/quarry_return360.gd").new().install(section)
   if id==0:
    study(section)
    loggia_collision(section)
    ARCHIVE_AIR.new().install(section)
   if id==2:dispensary(section)
   if id==5:
    POND_TREES.new().install(section)
    preload("res://press/pond_grounds0946.gd").playable(section,material,skies[id])
   if id==4:
    preload("res://press/roof_approach642.gd").new().install(section,cinematic_roof)
    preload("res://press/eiffel_landmark.gd").mount(section,true)
   if id==1:
    MAIL_TREES.new().install(section)
    GROUNDED_LINKS.new().install_gallery(section)
    for side in [-1,1]:
     for j in 5:
      if side>0 and j%2==1:continue
      var idx=j+(5 if side>0 else 0)
      var mat=StandardMaterial3D.new()
      mat.albedo_texture=load("res://press/photo%d.jpg"%idx)
      mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
      var size99=Vector2(mat.albedo_texture.get_size())
      size99*=min(1.86/size99.x,2.4/size99.y)
      var photo=panel(section,Vector3(side*3.16,7.77,8-j*4),size99.x,size99.y,mat)
      photo.rotation.y=-side*PI/2
      photo.set_meta("caption",preload("res://press/world.gd").captions99[idx]+"   /   Wikimedia Commons")
   var bulbs=JSON.parse_string(FileAccess.get_file_as_string("res://light/lamps.json"))[id]
   var glow=ShaderMaterial.new()
   glow.shader=preload("res://halo.gdshader")
   for point in bulbs:
    var sprite=MeshInstance3D.new()
    sprite.position=vec(point)
    sprite.mesh=QuadMesh.new()
    sprite.mesh.size=Vector2(2.4,2.4)
    sprite.material_override=glow
    sprite.visibility_range_end=RANGE[id]*.55
    section.add_child(sprite)
  for cell in reader.get_32():
   var count=reader.get_32()
   var arr=[]
   arr.resize(Mesh.ARRAY_MAX)
   var positions=read_route_vectors(reader,count)
   if cinematic_roof and id==4 and layer==1 and cell in [62,80]:
    positions=ROOF_POST_REBATE.seat(positions,22 if cell==62 else 26)
   if id==1 and layer==1:
    positions=MAIL_TREES.without_mail(MAIL_TREES.without_cones(positions),false)
   if id==5 and layer==1:
    positions=POND_TREES.without_ring(positions)
   arr[Mesh.ARRAY_VERTEX]=positions
   arr[Mesh.ARRAY_COLOR]=decode_tiles(reader,count)
   for ch in 4:arr[Mesh.ARRAY_CUSTOM0+ch]=reader.get_buffer(4*count)
   var mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
   var obj=MeshInstance3D.new()
   obj.mesh=mesh
   obj.material_override=material
   obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   obj.visibility_range_end=RANGE[id]+16.
   section.add_child(obj)
  var size=collisions.get_32()
  var polys=read_route_vectors(collisions,size)
  if cinematic_roof and id==4 and layer==1:
   polys=ROOF_POST_REBATE.seat(polys,42)
  if id==1 and layer==1:polys=MAIL_TREES.without_mail(polys,true)
  if not polys.is_empty():
   var ground=StaticBody3D.new()
   ground.collision_layer=layer
   ground.collision_mask=0
   chunk.add_child(ground)
   var col=CollisionShape3D.new()
   var conc=ConcavePolygonShape3D.new()
   conc.backface_collision=true
   conc.set_faces(polys)
   col.shape=conc
   ground.add_child(col)
 collisions.close()
 reader.close()
 if id in [4,5]:reinstated_bridge_rails(chunk,data[1].revision,id)
 GROUNDED_LINKS.new().install(chunk.get_node("Part1"),int(id),vec(data[4]))
 if id==2:
  for i in [0,1]:BALCONY_PEEK.new().install(chunk.get_node("Part1"),i)
# The baked historical version drew posts and a top bar without putting
# them in the physics mesh. Restore only those real sides, never a barrier
# at the unrailed joins; recent mode keeps this collision disabled.
func reinstated_bridge_rails(parent:Node3D,points:Array,id:int):
 var bridge:=StaticBody3D.new()
 bridge.name="RestoredBridgeRailContact"
 bridge.collision_layer=2
 bridge.collision_mask=0
 parent.add_child(bridge)
 var offset: float=1.02 if id==4 else 1.14 # match build.py: rail at deck width - 0.08
 for j in range(1,points.size()-2):
  var a: Vector3=vec(points[j])
  var b: Vector3=vec(points[j+1])
  var delta: Vector3=b-a
  var axis: Vector3=Vector3(delta.x,0.,delta.z).normalized()
  var right: Vector3=Vector3(-axis.z,0.,axis.x)
  for side in [-1,1]:
   var rail:=CollisionShape3D.new()
   var shape:=BoxShape3D.new()
   shape.size=Vector3(.079,.095,delta.length()+.045)
   rail.shape=shape
   bridge.add_child(rail)
   rail.position=a.lerp(b,.5)+right*(side*offset)+Vector3.UP*.83
   rail.basis=Basis.looking_at(delta.normalized())
func loggia_collision(parent):
 var column=StaticBody3D.new()
 column.name="ArchiveLoggiaColumn"
 column.collision_layer=1
 column.collision_mask=0
 parent.add_child(column)
 column.position=Vector3(2.804,15.5,-12.284)
 var shape=CollisionShape3D.new()
 shape.shape=CylinderShape3D.new()
 shape.shape.radius=.526
 shape.shape.height=7.
 column.add_child(shape)
func decode_tiles(reader,count):
 var raw=reader.get_buffer(4*count)
 var tags=PackedColorArray()
 tags.resize(count)
 for j in range(0,count,3):
  var value=Color8(raw[j*4],raw[j*4+1],raw[j*4+2],255)
  tags[j]=value
  tags[j+1]=value
  tags[j+2]=value
 return tags
func setup():
 var col
 eye.environment=Environment.new()
 add_child(player)
 col=CollisionShape3D.new()
 col.shape=CapsuleShape3D.new()
 col.shape.radius=.31
 col.shape.height=1.76
 col.position.y=.89
 player.add_child(col)
 player.floor_snap_length=.4
 player.floor_max_angle=deg_to_rad(49)
 player.floor_constant_speed=true
 player.add_child(eye)
 eye.position.y=1.61
 eye.fov=71
 add_child(label)
 label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.text="ПАУЗА    /    Esc — продолжить"
 label.add_theme_color_override("font_shadow_color",Color.BLACK)
 label.add_theme_font_size_override("font_size",26)
 label.hide()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func reset():
 player.position=safe
 player.velocity=Vector3.ZERO
 player.rotation.y=worlds[index][3][3]
 eye.rotation.x=worlds[index][3][4]
func _input(e):
 if test:return
 if e.is_action_pressed("ui_cancel"):
  paused=!paused
  label.visible=paused
  voice.stream_paused=paused or faded
  effect.stream_paused=paused
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
 if paused:return
 if (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_E) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and index==0 and on_link and nearby()==0):
  interact()
 if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_V and current>=0:begin(current,part)
 if e is InputEventMouseMotion:
  player.rotate_y(-e.relative.x*.0022)
  eye.rotation.x=clamp(eye.rotation.x-e.relative.y*.0022,-1.49,1.49)
 if e is InputEventKey and e.pressed:
  if e.physical_keycode==KEY_R and not e.echo:
   pending=not pending
   try_swap()
  if e.physical_keycode==KEY_HOME:
   enter(index)
  if e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_6:
   enter(e.physical_keycode-KEY_1)
  if e.physical_keycode==KEY_LEFT:enter(index-1)
  if e.physical_keycode==KEY_RIGHT:enter(index+1)
  if e.physical_keycode in [KEY_SPACE,KEY_J] and player.is_on_floor():player.velocity.y=5
func move(d,dt):
 player.velocity.x=d.x
 player.velocity.z=d.z
 player.velocity.y-=17*dt
 player.move_and_slide()
func _physics_process(dt):
 if paused or test:return
 if pending:try_swap()
 var axis=func(a,b):return float(Input.is_physical_key_pressed(a))-float(Input.is_physical_key_pressed(b))
 var d=player.basis*Vector3(axis.call(KEY_D,KEY_A),0,axis.call(KEY_S,KEY_W)).normalized()
 move(d*(6.8 if Input.is_key_pressed(KEY_SHIFT) else 3.65),dt)
 if player.is_on_floor():
  bob+=player.get_position_delta().length()*3.8
  if not past and player.position.y> -2.4 and player.get_floor_normal().y>.96:safe=player.position+Vector3.UP*.1
 eye.position.y=lerp(eye.position.y,1.61+.028*sin(bob)*minf(d.length(),3.8),min(1.,dt*14))
 if player.position.y< -5 or (index==4 and player.position.y< -1):
  set_revision(false)
  reset()
 check_exit()
func check_exit():
 if player.position.distance_to(target_exit)<1.32 and not switching:
  switching=true
  enter.call_deferred(index+1)
func vec(p):return Vector3(p[0],p[1],p[2])
func run_test():
 for id in worlds.size():
  enter(id)
  await get_tree().physics_frame
  await get_tree().physics_frame
  if id==2:
   for direction in [-1,1]:
    for z in [9.,11.,14.,16.]:
     player.position=Vector3(6,.1,z)
     player.velocity=Vector3.ZERO
     for step in 95:move(Vector3.RIGHT*direction*3.65,1./60)
     var offset=abs(player.position.x-6.)
     if offset>2.44 or offset<1.9 or not player.is_on_floor():print("BLOCK shelf ",player.position)
     else:print("SHELF ",player.position)
  if id==0:
   var clips=0
   var length=0.
   for group in areas:
    for area in group:
     for line in area[1]:
      length+=wav("lines/"+str(line)).get_length()
      clips+=1
   print("VOICE ",clips," ",length)
   begin(0,0)
   await get_tree().physics_frame
   print("PLAY ",voice.playing)
   player.position=Vector3(-29,9,5)
   listen(.1)
   print("FADE " if voice.stream_paused and voice.volume_db<-65 else "BLOCK fade ",voice.volume_db)
   reset()
   listen(.1)
   print("RESUME " if voice.playing and not voice.stream_paused else "BLOCK resume ",voice.volume_db)
   listen(.5)
   player.position=Vector3(-27,7,0)
   listen(.1)
   print("ARTICLE " if cue==10 and bookmarks.has(0) else "BLOCK article ",cue)
   reset()
   listen(.1)
   print("RETURN " if cue==0 and bookmarks.has(1) else "BLOCK return ",cue)
   voice.stop()
   for step in 155:move(Vector3.FORWARD*6.8,1./60)
   print("DESK " if player.is_on_floor() and player.position.z>15.9 and player.position.z<16.4 else "BLOCK desk ",player.position)
   var forward=Vector3(12,0,-7.36).normalized()
   for off in [-.88,0.,.88]:
    player.position=Vector3(-18,9.12,10.36)+forward.cross(Vector3.UP)*off
    player.velocity=Vector3.ZERO
    for step in 170:
     move(forward*6.8,1./60)
     if player.position.x>=-6.3:break
    print("EDGE " if player.position.x>=-6.3 and abs(player.position.y)<.8 else "BLOCK edge ",player.position)
  await traverse(worlds[id][7])
  player.position=vec(routes.revision[0])+Vector3.UP*.32
  player.velocity=Vector3.ZERO
  for i in 45:move(Vector3.ZERO,1./60)
  pending=true
  try_swap()
  if not past:print("BLOCK activation ",id)
  set_revision(true)
  player.position=anchor+Vector3.UP*.32
  player.velocity=Vector3.ZERO
  for i in 48:move(Vector3.ZERO,1./60)
  pending=true
  try_swap()
  if not pending or not past or not player.is_on_floor():print("BLOCK support ",id," ",player.position)
  else:print("HOLD ",id+1)
  player.position=safe
  player.velocity=Vector3.ZERO
  for i in 48:move(Vector3.ZERO,1./60)
  try_swap()
  if pending or past:print("BLOCK restore ",id)
  set_revision(true)
  await traverse([["revision"]])
  set_revision(false)
  var route=routes[["spillway","gallery","photos","screen","roof","pond"][id]]
  player.position=vec(route[-2])+Vector3.UP*.15
  player.velocity=Vector3.ZERO
  for i in 350:
   if i%16==0:await get_tree().physics_frame
   var d=target_exit-player.position
   d.y=0
   move(d.normalized()*3.65,1./60)
   check_exit()
   if switching:break
  await get_tree().physics_frame
  await get_tree().physics_frame
  for i in range(60):move(Vector3.ZERO,1./60)
  if index==(id+1)%worlds.size() and player.is_on_floor() and player.position.distance_to(safe)<.6:
   print("LINK ",id+1," -> ",index+1)
  else:
   print("BLOCK link ",id+1, " ", player.position, " expected ",safe)
 get_tree().quit()
func traverse(cases):
 for names in cases:
  var points=[]
  for name in names:points.append_array(routes[name])
  for rev in 2:
   if rev:points.reverse()
   player.position=vec(points[0])+Vector3.UP*.32
   player.velocity=Vector3.ZERO
   for p in points:
    var target=vec(p)
    var ok=false
    for i in 440:
     if i%20==0:await get_tree().physics_frame
     var delta=target-player.position
     delta.y=0
     move(delta.normalized()*3.65,1./60)
     if delta.length()<.24 and abs(player.position.y-target.y)<.62:
      ok=true
      break
    if !ok:
     print("BLOCK ",names," ",rev," at ",player.position," goal ",target)
     break
    if p==points.back():print("OK ",names," ",rev)
func shots():
 eye.reparent(self)
 var views=[[[-29,10.61,18.55,-29,10.69,15.4],[-29,10.62,16.35,-29,10.71,15.4],[-26.5,10.61,16.1,-28.6,10.95,12],[-29,10.61,9.65,-27,8,-2],[-28.2,8.7,.1,-26.3,8.35,-1],[-19.8,10.61,11.46,-6,2,3],[-27.53,8.61,-.58,-26.3,8.23,-1],[-20,7.61,-10,-22.3,7.45,-13],[-20.8,7.61,-12,-22.3,7.45,-13]]]
 for id in [0]:
  enter(id)
  print("resident ",cache.keys())
  for i in views[id].size()+1:
   linked=i>=2
   stage([-1,5,5,5,10,10,10,30,50,50][i],13. if i!=7 else 2.,1.)
   if i==views[id].size():
    set_revision(true)
    flip=0.0
    eye.position=vec(routes.revision[0])+Vector3.UP*1.62
    eye.look_at(anchor+Vector3.UP*.48)
   else:
    var a=views[id][i]
    eye.position=vec(a)
    eye.look_at(Vector3(a[3],a[4],a[5]))
   await RenderingServer.frame_post_draw
   await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png("/tmp/w96-%s-%s.png"%[id,i])
 enter(0)
 await RenderingServer.frame_post_draw
 get_tree().quit()

var pane:MeshInstance3D
var viewport:SubViewport
var lens:Camera3D
var start_view:Vector3
var focus:Vector3
var normal:Vector3
func window_on_next():
 if viewport:
  viewport.queue_free()
  pane.queue_free()
 var next=(index+1)%worlds.size()
 if not cache.has(next):
  var old=chunk
  chunk=Node3D.new()
  cache[next]=chunk
  build_chunk(worlds[next],next)
  chunk=old
 viewport=SubViewport.new()
 viewport.size=Vector2i(528,608)
 viewport.own_world_3d=true
 viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
 add_child(viewport)
 for part in ["Part1","Part4"]:
  var model=cache[next].get_node(part).duplicate()
  model.visible=true
  viewport.add_child(model)
 materials[next].set_shader_parameter("blend",0.)
 lens=Camera3D.new()
 viewport.add_child(lens)
 lens.environment=Environment.new()
 lens.environment.background_color=Color(HAZE[next])
 skies[next].set_shader_parameter("phase",0.)
 var view=[
 [0,7.61,5,0,7,-10],
 [6,1.8,12,6,5,0],
 [0,5.61,11,0,3,2],
 [5,18.61,0,-6,17,0],
 [16,2.1,-9,9,4,0],
 [5,1.61,3,0,4,0]][index]
 start_view=vec(view)
 focus=Vector3(view[3],view[4],view[5])
 normal=[Vector3.RIGHT,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.LEFT,Vector3.FORWARD][index]
 pane=MeshInstance3D.new()
 pane.mesh=QuadMesh.new()
 pane.mesh.size=Vector2(3.09,3.54)
 pane.position=target_exit+Vector3.UP*(1.765+GROUNDED_LINKS.pane_drop(index))+normal*.037
 pane.rotation.y=atan2(normal.x,normal.z)
 var material=StandardMaterial3D.new()
 material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 material.albedo_texture=viewport.get_texture()
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 material.disable_fog=true
 pane.material_override=material
 add_child(pane)
 _process(0.)
func _process(_dt):
 if paused:return
 if index==0 and chunk.is_inside_tree():
  var air=chunk.get_node_or_null("Part1/ArchiveAir")
  if air and air.has_method("seek"):air.seek(Time.get_ticks_msec()*.001)
 if index==2 and chunk.is_inside_tree() and eye.is_inside_tree():
  for i in [0,1]:
   var hatch=chunk.get_node_or_null("Part1/BalconyHatch%d"%i)
   if hatch:hatch.nearby_eye(eye.global_position,_dt,float(Time.get_ticks_msec())*.001)
 if not test:listen(_dt)
 if flip>0:
  flip=maxf(0,flip-5*_dt)
  var blend=smoothstep(0.,1.,1.-flip)
  if not past:blend=1.-blend
  apply_mix(blend)
 if past and not test:
  if player.position.distance_to(anchor)<1.86 and not read_links.has(index):
   read_links[index]=true
   for node in traces.get_children():
    if node is Label3D:node.modulate=Color("cca5fc")
    else:node.material_override=ink(Color("9256bc"))
   color_note()
  if pending:
   footnote.text="↶  На твёрдой земле"
  else:color_note()
 if not lens:return
 var local=eye.global_position-pane.position
 var depth=maxf(.1,local.dot(normal))
 var side=clampf(local.dot(Vector3.UP.cross(normal))/depth,-.85,.85)
 var right=(focus-start_view).cross(Vector3.UP).normalized()
 lens.position=start_view+right*side*.85+Vector3.UP*clampf(local.y/depth,-.45,.45)
 lens.look_at(focus-right*side*1.6)
 lens.fov=clampf(51+depth*.9,53,70)

var past=false
var pending=false
var traces:Node3D
var read_links={}
var marker:Node3D
var footnote:Label3D
var anchor:Vector3
var flip=0.0
const notes=[
 "См. также → Шо",
 "См. также → Голубиная почта",
 "См. также → Аэрофотосъёмка",
 "См. также → Подземный кинотеатр",
 "См. также → Ремонт часов",
 "См. также → Прогулка"]
const edits=["Балкон органа","Доставка напрямую","Лётный коридор","Служебный ход","Часовой мост","Старая пристань"]
func init_revision():
 if traces:traces.queue_free()
 if marker:marker.queue_free()
 traces=Node3D.new()
 add_child(traces)
 var pts=routes.revision
 for j in range(pts.size()-1):
  var a=vec(pts[j])
  var b=vec(pts[j+1])
  var right=(b-a).cross(Vector3.UP).normalized()
  for i in range(ceili(a.distance_to(b)/.92)):
   for signum in [-1,1]:
    var dash=MeshInstance3D.new()
    dash.mesh=BoxMesh.new()
    dash.mesh.size=Vector3(.06,.046,.46)
    traces.add_child(dash)
    dash.position=a.lerp(b,(i+.5)/ceili(a.distance_to(b)/.92))+right*signum*.82+Vector3.UP*.13
    dash.look_at(dash.position+b-a)
    dash.material_override=ink(Color("9256bc") if read_links.has(index) else Color("d25f43"))
 for end in [0,-1]:
  var a=vec(pts[end])
  var d=vec(pts[1 if end==0 else -2])-a
  d.y=0
  var signpost=Label3D.new()
  signpost.text="[ R ]  "+edits[index]
  signpost.font_size=42
  signpost.pixel_size=.00135 if index==3 and end==0 else .0026
  signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  signpost.modulate=Color("ffce9d") if not read_links.has(index) else Color("cca5fc")
  signpost.outline_size=11
  signpost.visibility_range_end=12
  signpost.visibility_range_end_margin=3
  signpost.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
  traces.add_child(signpost)
 marker=Node3D.new()
 add_child(marker)
 var j0=(pts.size()-1)/2
 anchor=vec(pts[j0]).lerp(vec(pts[j0+1]),.5 if pts.size()%2==0 else .0)
 var tangent=vec(pts[j0+1])-vec(pts[j0-1])
 marker.position=anchor+tangent.cross(Vector3.UP).normalized()*.92
 footnote=Label3D.new()
 marker.add_child(footnote)
 footnote.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 footnote.pixel_size=.0025
 footnote.font_size=42
 footnote.outline_size=12
 footnote.position=Vector3.UP*1.69
 footnote.visibility_range_end=13
 footnote.visibility_range_end_margin=3
 footnote.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
 var pin=MeshInstance3D.new()
 pin.mesh=CylinderMesh.new()
 pin.mesh.top_radius=.018
 pin.mesh.bottom_radius=.036
 pin.mesh.height=1.6
 pin.position=Vector3.UP*.38
 pin.material_override=ink(Color("ffe7aa"))
 marker.add_child(pin)
 color_note()
 set_revision(false)
func color_note():
 footnote.text=notes[index] if read_links.has(index) else "[%d]"%(index+1)
 footnote.modulate=Color("dfbaff") if read_links.has(index) else Color("fff0b0")
func ink(c):
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color=c
 return m
func set_revision(state):
 pending=false
 past=state
 player.collision_mask=3 if state else 5
 chunk.get_node("Part2").visible=state
 if chunk.has_node("Part4"):chunk.get_node("Part4").visible=not state
 traces.visible=not state
 marker.visible=state
 flip=1.0
 apply_mix(1.0 if state else 0.0)
func apply_mix(b):
 materials[index].set_shader_parameter("blend",b)
 skies[index].set_shader_parameter("phase",b)
func try_swap():
 if not player.is_on_floor():return
 var space=player.get_world_3d().direct_space_state
 var p=player.global_position
 var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.19,p-Vector3.UP*.24,1,[player.get_rid()]))
 if not floor_hit:return
 var probe=PhysicsShapeQueryParameters3D.new()
 probe.shape=player.get_child(0).shape
 probe.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.15)
 probe.collision_mask=4 if past else 2
 if not space.intersect_shape(probe,1).is_empty():return
 set_revision(not past)

func print_material(file,folder="light"):
 var im=Image.new()
 im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://"+folder+"/"+file+".raw"))
 im.generate_mipmaps()
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=ImageTexture.create_from_image(im)
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 mat.alpha_scissor_threshold=.45
 return mat

func dispensary(node):
 var plates=SurfaceTool.new()
 plates.begin(Mesh.PRIMITIVE_TRIANGLES)
 for item in JSON.parse_string(FileAccess.get_file_as_string("res://light/bottles.json")):
  var v=vec(item)
  var n=int(item[6])
  for j in [-1,0]:
   for pt in [Vector2(0,0),Vector2(0,1),Vector2(1,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]:
    var ang=(j+pt.x)*PI/4.
    var pos=v+Vector3(-cos(ang),0,sin(ang))*item[5]*(item[3]+.006)+Vector3.UP*item[4]*(.525-pt.y*.32)
    plates.set_uv(Vector2((n%2+.5+(j+pt.x)*.493)/2.,(floor(n/2.)+.015+pt.y*.97)/4.))
    plates.add_vertex(pos)
 var obj=MeshInstance3D.new()
 obj.mesh=plates.commit()
 obj.material_override=print_material("type")
 obj.material_override.albedo_color=Color("caa079")
 node.add_child(obj)
 var crest=MeshInstance3D.new()
 crest.mesh=QuadMesh.new()
 crest.mesh.size=Vector2(2.76,.92)
 crest.position=Vector3(6,4.45,8.44)
 crest.material_override=print_material("seal")
 node.add_child(crest)

# Spatial playlists. One voice, a separate cursor for every listening point.
var areas=[
 [[Vector3(-29,9,16),[0,5],7],[Vector3(-27,7,0),[10,20],5.5],[Vector3(-20,6,-12),[30,50],6],[Vector3(0,11,-26),[56],10],[Vector3(18,8,-16),[73,100],10],[Vector3(0,0,0),[108,130],8]],
 [[Vector3(0,6,0),[134,142,160,169],11],[Vector3(20,1,-14),[173,190],9],[Vector3(24,0,3),[199],8]],
 [[Vector3(6,0,14),[208,216,218,234,241,252],6],[Vector3(0,6,0),[258,264,272],8],[Vector3(13,12,-8),[283,296],9],[Vector3(26,12,-4),[320],6]],
 [[Vector3(0,4,9),[334,346],8],[Vector3(-4,0,-10),[355,361],10],[Vector3(17,-1,-5),[363,376,379,389,404,409],13]],
 [[Vector3(0,2,0),[412,424],7],[Vector3(0,12,0),[433,441,459,465,474,483],8],[Vector3(20,18,3),[501,506],9]],
 [[Vector3(0,4,16),[509,518,528,538],7],[Vector3(-3,1,-5),[543,553],9],[Vector3(17,1,4),[557,566,571],8]]]
var voice=AudioStreamPlayer.new()
var effect=AudioStreamPlayer.new()
var current=-1
var part=0
var cue=-1
var bookmarks={}
var faded=false
var linked=false
var gate_open=0.
var age=0.
func wav(path):
 var file="res://"+path+".wav"
 if FileAccess.file_exists(file):return AudioStreamWAV.load_from_buffer(FileAccess.get_file_as_bytes(file))
 return load(file)
func reset_voice():
 voice.stop()
 effect.stop()
 current=-1
 cue=-1
 part=0
 bookmarks.clear()
 faded=false
 linked=false
 gate_open=0.
 age=0.
 if index==0:stage(-1,0.,0.)
func begin(id,n,start=0.):
 current=id
 part=n
 cue=areas[index][id][1][n]
 bookmarks.erase(id)
 voice.stream=wav("lines/"+str(cue))
 voice.volume_db=0
 faded=false
 voice.stream_paused=false
 voice.play(start)
func next_line():
 if current<0:return
 if part+1<areas[index][current][1].size():begin(current,part+1)
 else:
  bookmarks[current]=[]
  if index==0 and current==0:open_link()
func distance_ratio(id):
 var a=areas[index][id]
 return player.position.distance_to(a[0])/a[2]
func nearby():
 var best=1.
 var choice=-1
 for id in areas[index].size():
  var r=distance_ratio(id)
  if r<best:
   best=r
   choice=id
 return choice
func interact():
 var id=nearby()
 if id<0:return
 if index==0 and id==0:
  if not linked:open_link()
  elif not voice.playing:begin(0,0)
  return
 begin(id,0)
func open_link():
 linked=true
 effect.stream=wav("link")
 effect.volume_db=-14
 effect.play()
func listen(dt):
 age+=dt
 var id=nearby()
 if current>=0 and (voice.playing or faded):
  var r=distance_ratio(current)
  var gain=1.-smoothstep(.76,1.31,r)
  voice.volume_db=linear_to_db(max(.0001,gain))
  faded=r>=1.31
  voice.stream_paused=faded
 if id>=0 and id!=current and age>.42 and (current<0 or distance_ratio(current)>1.16 or not voice.playing):
  var entry=bookmarks.get(id,[0,0.])
  if entry.size():
   if current>=0 and (voice.playing or faded):bookmarks[current]=[part,voice.get_playback_position()]
   begin(id,entry[0],entry[1])
 if index==0:
  if not linked and player.position.z<14.29:open_link()
  stage(cue,voice.get_playback_position() if voice.playing or faded else (voice.stream.get_length() if voice.stream else 0.),dt)
var door_title
var front
var arrow
var on_link=false
var wall_parts=[]
var book
var editions=[]
var fork_sign
var crt
var pages=[]
var gates=[]
var insect
var head
var chips=[]
var stone
var halves=[]
var plaque
var captions=[]
func prop(root,mesh,pos,mat):
 var obj=MeshInstance3D.new()
 obj.mesh=mesh
 obj.material_override=mat
 obj.position=pos
 root.add_child(obj)
 return obj
func panel(root,pos,w,h,mat):
 var q=QuadMesh.new()
 q.size=Vector2(w,h)
 return prop(root,q,pos,mat)
func block(root,pos,size,col):
 var box=BoxMesh.new()
 box.size=size
 var mat=ink(Color(col))
 if not preserve_914_look and col not in SURFACES_914.LIGHT:SURFACES_914.apply(mat,SURFACES_914.category(col),1.25)
 return prop(root,box,pos,mat)
func bead(root,pos,size,col):
 var mesh=SphereMesh.new()
 mesh.radial_segments=7
 mesh.rings=3
 var mat=ink(Color(col))
 if not preserve_914_look and col not in SURFACES_914.LIGHT:SURFACES_914.apply(mat,SURFACES_914.category(col,1),.83)
 var o=prop(root,mesh,pos,mat)
 o.scale=size
 return o
func rod(root,a,b,w,col):
 var o=block(root,(a+b)*.5,Vector3(w,w,a.distance_to(b)+w*.35),col)
 o.basis=Basis.looking_at(b-a,Vector3.UP)
func study(root):
 pages.clear()
 gates.clear()
 chips.clear()
 captions.clear()
 for i in [0,1,2,4]:pages.append(print_material("wiki"+str(i),"net"))
 for i in 8:captions.append(print_material("sign"+str(i),"net"))
 crt=panel(root,Vector3(-29,10.715,15.407),1.562,1.122,pages[0])
 var door=print_material("gate","net")
 for side in [-1,1]:
  var o=panel(root,Vector3(-29+side,10.96,11.8),2.01,3.92,door)
  if side==1:o.rotation.y=PI
  gates.append(o)
 block(root,Vector3(-29,13.55,11.78),Vector3(4,1.3,.14),"29182b")
 block(root,Vector3(-29,13.55,12.05),Vector3(3.5,1.02,.37),"311d24")
 door_title=panel(root,Vector3(-29,13.55,12.241),3.48,1.,captions[0])
 front=print_material("front","net")
 arrow=panel(root,Vector3.ZERO,.073,.098,print_material("arrow","net"))
 arrow.hide()
 fork(root)
 block(root,Vector3(-26.3,8.05,-1.05),Vector3(1.05,.025,1.25),"482a29").rotation.y=-.117
 plaque=panel(root,Vector3(-26.843,7.83,-1.108),1.21,.35,captions[1])
 plaque.rotation.y=-1.688
 preserve_914_look=true
 insect=Node3D.new()
 root.add_child(insect)
 insect.position=Vector3(-26.3,8.065,-1.14)
 for j in 7:
  var z=-.34+j*.094
  var r=.19+.26*sin(j*.47)
  bead(insect,Vector3(0,.122,z),Vector3(r,.25,.246),"443448")
  bead(insect,Vector3(0,.152,z),Vector3(r,.24,.202),"8a7780" if j%2 else "b09c91")
  bead(insect,Vector3(-.04,.264,z),Vector3(.1,.027,.063),"eacda9")
  for s in [-1,1]:
   var knee=Vector3(s*(r*.5+.088),.141,z-.044)
   rod(insect,Vector3(0,.083,z),knee,.034,"b37548")
   rod(insect,knee,Vector3(knee.x+s*.082,.011,z+.035),.027,"734640")
 head=Node3D.new()
 insect.add_child(head)
 head.position=Vector3(0,.121,.314)
 bead(head,Vector3.ZERO,Vector3(.327,.23,.25),"5e4750")
 for s in [-1,1]:
  bead(head,Vector3(.114*s,.045,.066),Vector3(.068,.063,.071),"ffd876")
  rod(head,Vector3(.066*s,.05,.058),Vector3(.18*s,.204,.186),.018,"d6a05d")
  rod(head,Vector3(.105*s,-.013,.044),Vector3(.042*s,-.052,.168),.051,"e4b776")
 stone=block(insect,Vector3(0,.071,.54),Vector3(.31,.14,.15),"928ba1")
 halves.clear()
 for side in [-1,1]:
  var half=Node3D.new()
  insect.add_child(half)
  halves.append(half)
  block(half,Vector3.ZERO,Vector3(.144,.16,.154),"83778a")
  for k in 3:
   bead(half,Vector3(-side*(.074+.005*k),0,0),Vector3(.013,.15-k*.041,.152-k*.041),["e4b66f","a05c49","ffd993"][k])
 for j in 12:chips.append(block(insect,Vector3.ZERO,Vector3.ONE*(.019+j*.002),"d9bfb0"))
 stone_louse_surfaces()
 preserve_914_look=false

func stone_louse_surfaces():
 # Existing real rock scans, wrapped in model space so the grain moves
 # with each animated shell segment. Eyes stay distinct from the material.
 var grab: Texture2D=preload("res://press/rock_wall_02.png")
 var seams: Texture2D=preload("res://art/surface914/bark.jpg")
 var local_stone: Texture2D=preload("res://press/stone_floor.png")
 for i in insect.get_child_count():
  var m=insect.get_child(i) as MeshInstance3D
  if not m:continue
  var is_shell:bool=i<49 and i%7<3
  var is_leg:bool=i<49 and i%7>=3
  var mat:=m.material_override.duplicate() as StandardMaterial3D
  mat.albedo_texture=grab if is_shell else (seams if is_leg else local_stone)
  mat.albedo_color=mat.albedo_color.lerp(Color("dec4aa"),.38 if is_shell else .17)
  mat.uv1_triplanar=true
  mat.uv1_scale=Vector3.ONE*(1.63 if is_shell else 2.17)
  mat.roughness=.91
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
  m.material_override=mat
 for j in [0,2,3,5,6]:
  if j>=head.get_child_count():continue
  var m=head.get_child(j) as MeshInstance3D
  if not m:continue
  var mat:=m.material_override.duplicate() as StandardMaterial3D
  mat.albedo_texture=grab if j==0 else seams
  mat.albedo_color=mat.albedo_color.lerp(Color("c3a898"),.39 if j==0 else .19)
  mat.uv1_triplanar=true
  mat.uv1_scale=Vector3.ONE*1.32
  mat.roughness=.94
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
  m.material_override=mat
func stage(line,t,dt):
 crt.material_override=pages[3 if linked else (2 if line==5 else (1 if line==0 and t>=14.37 else 0))]
 door_title.material_override=captions[0] if linked or line==5 else front
 if not test:
  var dir=-eye.global_basis.z
  arrow.hide()
  on_link=false
  if dir.z<-.1 and eye.global_position.z>15.45 and eye.global_position.distance_to(crt.position)<4.4:
   var hit=eye.global_position+dir*((15.42-eye.global_position.z)/dir.z)
   if abs(hit.x+29)<.71 and abs(hit.y-10.715)<.5:
    arrow.position=hit+Vector3(.034,-.045,0)
    arrow.show()
    on_link=not linked and Rect2(202,124,65,33).has_point(Vector2(((hit.x+29)/1.562+.5)*512,(.5-(hit.y-10.715)/1.122)*360))
 var reading=line==50
 fork_sign.material_override=captions[4 if reading else 3]
 book.visible=reading
 book.material_override=editions[1 if t>8.6 else 0]
 for j in wall_parts.size():
  var item=wall_parts[j]
  var u=clampf((t-2.8-j*.122)*1.5,0,1) if line==30 else float(reading)
  item[0].position=item[1]+Vector3(.09*sin(j*4)*u,-(item[1].y-.13)*u*u,.12*cos(j*5)*u)
  item[0].rotation.z=u*sin(9*j)*.72
 gate_open=move_toward(gate_open,float(linked),dt*3.8)
 for j in 2:
  gates[j].position.x=-29+(2*j-1)*(1.+2.*gate_open)
  gates[j].visible=gate_open<.999
 plaque.material_override=captions[2 if line==20 else 1]
 var biting=line==10 and t>=11.44
 var phase=fposmod(t-11.44,.68)/.68
 head.rotation.x=.45*cos(phase*TAU) if biting else .1*sin(age*3.)
 head.rotation.y=.17*sin(age*2.1)
 stone.visible=line!=20
 for k in 2:
  var side=2*k-1
  var f=smoothstep(.35,3.8,t)
  halves[k].visible=line==20
  halves[k].position=Vector3(side*(.075+.211*f),.081,.528)
  halves[k].rotation.z=-side*f*1.54
 stone.scale.x=maxf(.12,1.-(t-11.44)*.077) if biting else 1.
 for j in chips.size():
  var piece=chips[j]
  piece.visible=biting
  if biting:
   var u=clampf(phase*(1.3+j*.05),0,1)
   piece.position=Vector3(sin(17*j)*.4*u,.02+.12*(1.-u)+.73*u*(1.-u),.51-.25*u*abs(cos(7*j)))
   piece.rotation.x=j*u
func fork(root):
 var stand=Node3D.new()
 root.add_child(stand)
 stand.position=Vector3(-22.36,7.16,-13)
 stand.rotation.y=.93
 block(stand,Vector3(0,-1.,0),Vector3(2.12,1.98,.86),"492b31")
 block(stand,Vector3.ZERO,Vector3(2.22,.1,.97),"a17849")
 var body=StaticBody3D.new()
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(2.22,2.1,.97)
 shape.position.y=-.98
 body.add_child(shape)
 stand.add_child(body)
 fork_sign=panel(stand,Vector3(0,-.34,.434),1.85,.54,captions[3])
 editions=[print_material("missing","net"),print_material("restored","net")]
 book=panel(stand,Vector3(0,.71,.29),1.68,1.13,editions[0])
 book.rotation.x=-.14
 book.hide()
 wall_parts.clear()
 for y in 5:
  for x in 6:
   var pos=Vector3((x-2.5)*.323+.12*(y%2)-.06,1.04-.218*y,0)
   var brick=block(stand,pos,Vector3(.312,.21,.23),["9c7677","71586b","866571","ab8480"][(x+3*y)%4])
   wall_parts.append([brick,pos])
