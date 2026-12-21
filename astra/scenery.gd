extends "res://studio.gd"
var film
const CINEMA_ATLAS:="res://art/silent.jpg"
static var cinema_atlas_requested:=false

func _prepare_cinema_atlas(must_show:bool)->void:
 var mat:StandardMaterial3D=film.material_override
 if mat.albedo_texture:return
 if not cinema_atlas_requested and not must_show:
  cinema_atlas_requested=ResourceLoader.load_threaded_request(CINEMA_ATLAS,"Texture2D")==OK
 if cinema_atlas_requested:
  var status:=ResourceLoader.load_threaded_get_status(CINEMA_ATLAS)
  if status==ResourceLoader.THREAD_LOAD_LOADED or (must_show and status==ResourceLoader.THREAD_LOAD_IN_PROGRESS):
   mat.albedo_texture=ResourceLoader.load_threaded_get(CINEMA_ATLAS) as Texture2D
   cinema_atlas_requested=false
  elif status==ResourceLoader.THREAD_LOAD_FAILED or status==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
   cinema_atlas_requested=false
 if must_show and not mat.albedo_texture:
  mat.albedo_texture=load(CINEMA_ATLAS) as Texture2D
var projector
var notice_blackout: MeshInstance3D
var dog
var attendant
var pressure
var counter_mugs:Array[Node3D]=[]
var counter_bottle:Node3D
var actors12=[]
var population914: Node3D
var night_story:Node3D
func fit(n,p,d,angle=0.):
 var o=cast(n,p,1.,angle)
 var b=AABB()
 for m in o.find_children("*","MeshInstance3D",true,false):
  b=b.merge(o.global_transform.affine_inverse()*m.global_transform*m.get_aabb())
 o.scale=d/b.size
 return o

func street_life():
 for s in [-1,1]:
  for j in 5:
   var z=-4.-j*9.
   if s<0 and j<2:continue
   cast("StreetLights",Vector3(4.63*s,0,z),4.34,-s*PI/2)
   if j%2==1:cast("FireHydrant",Vector3(4.61*s,0,z+1.23),.85,.35)
   cast("Balcony_Cross_Straight",Vector3(5.18*s,3.54,z),1.28,-s*PI/2)
  cast("Roof_Dormer_RoundTile",Vector3(6.6*s,6.6,-22.),3.,-s*PI/2)
 # A delivery is interrupted. The dog reaches the passage long before its owner.
 dog=cast("Characters_Pug",Vector3.ZERO,.45,-PI/2,"Run")
 attendant=cast("Characters_Lis",Vector3.ZERO,1.76,-PI/2,"Run")
 cast("Characters_Sam",Vector3(4.6,0,-13.8),1.72,-1.14,"Wave")
 cast("Prop_Wagon",Vector3(-4.27,0,-25.),1.56,.04)
 cast("Crate_Wooden",Vector3(-4.31,0,-22.3),.87,.17)
func chase(t):
 for j in 2:
  var actor=[dog,attendant][j]
  var u=clampf((t-19.31-j*1.03)/(3.5+j*.41),0.,1.)
  actor.visible=u>0. and u<1.
  actor.position=Vector3(5.78-14.52*u,.01,-8.79+.65*sin(u*PI))
  actor.rotation.y=atan2(-14.52,2.04*cos(u*PI))

func facade(x,z,yaw):
 var kind=posmod(roundi((x+z)/6.6)+roundi(yaw*2.),5)
 var house=Node3D.new()
 add_child(house)
 for side in [-1,1]:
  for j in 2:
   var xx=side*1.48
   var window=j==0 or kind in [0,2,4]
   fit("Wall_UnevenBrick_Window_Wide_Round" if window else "Wall_Plaster_WoodGrid",Vector3(xx,j*3.47,0),Vector3(2.98,3.5,.51)).reparent(house)
   if window:fit("Window_Wide_Round1",Vector3(xx,.69+3.47*j,.07),Vector3(1.7,2.13,.53)).reparent(house)
  fit("Wall_UnevenBrick_Straight",Vector3(side*2.75,0,-2.61),Vector3(5.5,7,.42),PI/2).reparent(house)
 fit("Roof_RoundTiles_6x6",Vector3(0,6.82,-2.55),Vector3(6.56,3.7,6.36)).reparent(house)
 fit("Roof_Front_Brick6",Vector3(0,6.82,0),Vector3(5.97,3.41,.4)).reparent(house)
 cast("Prop_Chimney",Vector3(1.27,8.35,-3.1),3.1).reparent(house)
 if kind in [0,3]:
  cast("Prop_Vine1",Vector3(-2.31,.04,.32),4.77).reparent(house)
 if kind in [2,4]:
  fit("Balcony_Cross_Straight",Vector3(0,3.54,.56),Vector3(5.77,1.29,.68)).reparent(house)
  for side in [-1,1]:cast("flower_box",Vector3(side*1.42,3.54,.88),.51).reparent(house)
 if kind in [1,3]:
  cast("door_wood_rounded",Vector3(0,0,.33),2.93).reparent(house)
 if kind==1:
  cast("Roof_Dormer_RoundTile",Vector3(0,7.36,-.84),2.63).reparent(house)
 house.scale.y=[.83,1.27,.97,.72,1.12][kind]
 house.position=Vector3(x,0,z)
 house.rotation.y=yaw
 return house

# Only batch the existing opaque, unanimated facade geometry. Preserve the
# full transforms, collision children, material slots, shadow mode and layers.
func batch_facades(houses:Array)->void:
 var groups:Dictionary={}
 for house:Node3D in houses:
  for child in house.find_children("*","MeshInstance3D",true,false):
   var part:=child as MeshInstance3D
   if not part.visible or not part.mesh or part.skin or part.material_overlay:continue
   var can_batch:=true
   for i in part.mesh.get_surface_count():
    var mat:=part.get_active_material(i) as StandardMaterial3D
    if not mat or mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED or part.get_surface_override_material(i):
     can_batch=false
     break
   if not can_batch:continue
   var mat_id:=part.material_override.get_instance_id() if part.material_override else 0
   var key:="%d:%d:%d:%d"%[part.mesh.get_instance_id(),mat_id,part.layers,part.cast_shadow]
   if not groups.has(key):groups[key]=[]
   groups[key].append(part)
 var inv:=global_transform.affine_inverse()
 for key in groups:
  var items:Array=groups[key]
  if items.size()<2:continue
  var first:MeshInstance3D=items[0]
  var batch:=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.mesh=first.mesh
  batch.instance_count=items.size()
  var inst:=MultiMeshInstance3D.new()
  inst.material_override=first.material_override
  inst.layers=first.layers
  inst.cast_shadow=first.cast_shadow
  inst.multimesh=batch
  add_child(inst)
  for i in items.size():
   var part:MeshInstance3D=items[i]
   batch.set_instance_transform(i,inv*part.global_transform)
   part.hide()

# Three consecutive sets use the same static street blocks. Keep only the
# visible render data, not parked Node3Ds, running animations or room state.
# A cold direct seek still builds from the authored source on first use.
static var postal_fronts:Array[Dictionary]=[]
const POSTAL_GEOMETRY_PROPS:=[
 "material_override","material_overlay","cast_shadow","layers",
 "extra_cull_margin","custom_aabb","lod_bias","ignore_occlusion_culling",
 "gi_mode","lightmap_scale","visibility_range_begin","visibility_range_end",
 "visibility_range_begin_margin","visibility_range_end_margin",
 "visibility_range_fade_mode","transparency","sorting_offset","sorting_use_aabb_center"
]

func _postal_fronts()->void:
 if not postal_fronts.is_empty():
  for item in postal_fronts:
   var mesh:GeometryInstance3D
   if item.batched:
    mesh=MultiMeshInstance3D.new()
    mesh.multimesh=item.res
   else:
    mesh=MeshInstance3D.new()
    mesh.mesh=item.res
    for i in item.overrides.size():
     if item.overrides[i]:mesh.set_surface_override_material(i,item.overrides[i])
   mesh.name=item.label
   mesh.transform=item.pose
   for key in item.settings:mesh.set(key,item.settings[key])
   add_child(mesh,true)
  return
 var begin:=get_child_count()
 var banks:Array=[[],[],[]]
 for j in 4:
  banks[0].append(facade(-9.65,8.9-j*6.63,PI/2))
  banks[1].append(facade(9.65,8.9-j*6.63,-PI/2))
  banks[2].append(facade(-9.9+j*6.6,-12.67,0.))
 for bank in banks:batch_facades(bank)
 var inverse:=global_transform.affine_inverse()
 var references:Array[Dictionary]=[]
 for root_idx in range(begin,get_child_count()):
  var root:=get_child(root_idx)
  var geometry:Array[Node]=root.find_children("*","GeometryInstance3D",true,false)
  if root is GeometryInstance3D:geometry.push_front(root)
  for m:GeometryInstance3D in geometry:
   if not m.is_visible_in_tree():continue
   var is_batched:bool=m is MultiMeshInstance3D
   if not is_batched and not m is MeshInstance3D:return
   var overrides:Array[Material]=[]
   var res:Resource=m.multimesh if is_batched else m.mesh
   if not is_batched:
    if m.skin or m.mesh.get_blend_shape_count()>0:return
    for i in m.get_surface_override_material_count():overrides.append(m.get_surface_override_material(i))
   var settings:Dictionary={}
   for key in POSTAL_GEOMETRY_PROPS:settings[key]=m.get(key)
   references.append({"pose":inverse*m.global_transform,"res":res,"batched":is_batched,"label":m.name,"overrides":overrides,"settings":settings})
 postal_fronts=references

func dress(w,id):
 margins12(id)
 if id in [13,14,16]:ossuary(id==16,id==13)
 if id in [6,7,8]:
  _postal_fronts()
  for j in 9:
   cast("TwistedTree_3" if j%2 else "CommonTree_1",Vector3(-23.+5.7*j,-1.,-23.-3.*sin(j)),13.+3.7*sin(j*1.8),j)
  cast("stone_archway",Vector3(0,0,-12.02),7.4)
  cast("door_wood_rounded",Vector3(0,0,-11.89),5.58)
  var dial_pos=Vector3(0,6.09,-10.73)
  var casing=CylinderMesh.new()
  casing.top_radius=.77
  casing.bottom_radius=.77
  casing.height=.20
  casing.radial_segments=24
  var clock_case=MeshInstance3D.new()
  clock_case.mesh=casing
  clock_case.rotation.x=PI/2
  clock_case.position=dial_pos+Vector3.BACK*.06
  var bronze=StandardMaterial3D.new()
  bronze.albedo_color=Color("423633")
  bronze.roughness=.76
  clock_case.material_override=bronze
  add_child(clock_case)
  var dial=print_at("clock_cut.png",dial_pos+Vector3.BACK*.174,1.42)
  dial.set_meta("caption","Panthéon · Paris")
  for i in 2:
   var pivot=Node3D.new()
   add_child(pivot)
   pivot.position=dial_pos+Vector3.BACK*.201
   pivot.rotation.z=[1.06,-.67][i]
   var hand=MeshInstance3D.new()
   hand.mesh=BoxMesh.new()
   hand.mesh.size=Vector3(.059 if i==0 else .036,.32 if i==0 else .48,.019)
   hand.position.y=hand.mesh.size.y*.42
   var gold=StandardMaterial3D.new()
   gold.albedo_color=Color("e6c995")
   gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   hand.material_override=gold
   pivot.add_child(hand)
  w.light(Vector3(0,5.4,-9.6),"ffac53",3.7,7.)
  for x in [-7.2,7.44]:
   cast("CommonTree_1",Vector3(x,.02,-8.71),7.4)
   cast("Bush_Common_Flowers",Vector3(x,.03,-8.06),1.39)
  cast("Prop_Wagon",Vector3(7.7,.02,3.4),1.58,-.32)
  if id==6:
   cast("Characters_Lis",Vector3(5.2,.04,-3.24),1.73,-.6,"Idle")
  elif id==8:
   pass_by("Characters_GermanShepherd",Vector3(-6.34,.04,-6.8),Vector3(6.34,.04,-6.8),.88,6.85,"Run")
  w.env.fog_density=.013
  w.env.fog_light_color=Color("82a5d6")
  w.sun.light_color=Color("ffcc94")
  w.sun.light_energy=.94
  w.env.ambient_light_energy=.42
  if id in [6,7]:
   # Keep the clock practical, but give the approach grazing afternoon light
   # and soft shade from the facades instead of lighting every plane equally.
   w.sun.rotation_degrees=Vector3(-30.,-47.,0.)
   w.sun.light_energy=.82
   w.sun.light_color=Color("f4d2b2")
   w.sun.shadow_enabled=true
   w.sun.directional_shadow_max_distance=29.
   w.sun.shadow_opacity=.76
   w.env.ambient_light_color=Color("c4cbd7")
   w.env.ambient_light_energy=.54
   for z in [2.28,-4.35]:
    var porch:OmniLight3D=w.light(Vector3(-8.52,1.97,z),"ffcf96",1.20,2.52)
    porch.omni_attenuation=1.48
  for x in [-6.6,0.,6.6]:
   cast("Prop_Wagon" if x==0. else "Bush_Common_Flowers",Vector3(x,.02,-10.65),1.44,.35)
 if id in [9,10]:
  for side in [-1,1]:
   var yaw=-side*PI/2
   for j in 5:
    var z=5.56-j*2.78
    fit("Cabinet",Vector3(4.34*side,.02,z),Vector3(2.74,1.25,1.05),yaw)
    for k in 2:
     if id==9 and side<0 and j==2 and k==0:
      # The order window takes one shelf bay. A shallow sill and modest
      # volumes on either cheek frame the document, not another bottle grid.
      var sill=w.part(self,Vector3(-3.64,1.285,z),Vector3(1.05,.095,2.50),"694733")
      sill.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
      cast("Book_Stack_2",Vector3(-3.58,1.334,z-.97),.264,yaw+.13)
      cast("Bottle_1",Vector3(-3.67,1.334,z+.97),.325,yaw-.15)
      continue
     var shelf_depth=4.51 if id==10 else 4.37
     var cabinet=fit("Shelf_Small_Bottles",Vector3(shelf_depth*side,1.28+k*1.46,z),Vector3(2.72 if id==10 else 2.64,1.43,.68),yaw)
     if id==9:
      var stain:Color=[Color("b1a69a"),Color("c5af95"),Color("8b9b9d"),Color("b9a17c")][posmod(j*3+k+int(side+1),4)]
      for m in cabinet.find_children("*","MeshInstance3D",true,false):
       for si in m.mesh.get_surface_count():
        var mat=m.get_active_material(si)
        if mat is StandardMaterial3D:
         var finish=mat.duplicate() as StandardMaterial3D
         finish.albedo_color=finish.albedo_color*stain
         m.set_surface_override_material(si,finish)
    if j%2==0 and not (id==9 and side<0 and j==2):cast("SmallBottles_1",Vector3(4.*side,1.27,z+.42),.34,yaw)
   cast("CandleStick_Triple",Vector3(4.01*side,1.27,-1.),.69,yaw)
   w.light(Vector3(3.43*side,2.04,-1.),"ff9d38",1.82,3.9)
   fit("Wall_Arch",Vector3(side*2.39,.02,-6.64),Vector3(4.77,5.25,.33))
   cast("TwistedTree_3",Vector3(side*3.7,0,-10.9),8.)
  cast("Chandelier",Vector3(0,3.85,-3),1.39)
  fit("Workbench",Vector3(0,.02,0),Vector3(3.,1.2,1.88))
  cast("Book_Stack_2",Vector3(-.94,1.22,.19),.38,-.3)
  cast("Cage_Small",Vector3(1.12,1.22,-.63),.68,.37)
  cast("Potion_2",Vector3(1.03,1.22,.44),.35)
  cast("Potion_1",Vector3(.74,1.22,.54),.24)
  cast("Scroll_1",Vector3(-.53,1.22,.69),.15,.32)
  if id==10:cast("Characters_Matt",Vector3(-1.41,.03,-1.67),1.81,.25,"Idle")
  w.env.fog_density=.009
  w.env.fog_light_color=Color("643553")
  w.env.ambient_light_energy=.33
  w.light(Vector3(-.2,2.19,1.8),"ffe9b5",.91 if id==9 else 1.33,4.4)
  if id==9:w.light(Vector3(-3.18,1.97,-.72),"e0a96c",.55,2.25)
  w.light(Vector3(0,3.42,-3),"ffab51",2.,5.)
  w.light(Vector3(0,2.64,-6.4),"68beff",2.4,6.)
 if id==11:
  for j in 3:
   fit("Cabinet",Vector3(-7.24,.05,4.8-j*2.7),Vector3(2.69,1.15,.94),PI/2)
   for k in 2:
    fit("Shelf_Small_Bottles",Vector3(-7.45,1.2+1.33*k,4.8-j*2.7),Vector3(2.69,1.32,.68),PI/2)
  fit("Workbench_Drawers",Vector3(-4.3,.045,-2.46),Vector3(4.44,.97,1.13))
  cast("Bottle_1",Vector3(-6.18,1.12,-2.45),.61)
  cast("SmallBottles_1",Vector3(-5.71,1.12,-2.43),.34)
  fit("Cabinet",Vector3(0,.04,-1.62),Vector3(1.7,1.29,1.15))
  cast("Book_Stack_2",Vector3(-.57,1.43,-1.7),.33,.16)
  cast("Cage_Small",Vector3(1.8,.05,-2.14),1.37,.4)
  for i in 4:
   cast("Roof_Dormer_RoundTile",Vector3(2.74+i*3,-1.4,-8.8),3.12)
  cast("Prop_Chimney",Vector3(5.,-1.5,-8.91),4.7)
 if id in [13,14,15,16]:
  for s in [-1,1]:
   for i in 3:
    fit("Pipes",Vector3(s*(5.17 if id==15 else 2.67),2.72,8.-i*8.),Vector3(.62,.67,8.02))
  if id!=15:fit("Wall_Arch",Vector3(0,0,-10.9),Vector3(5.71,4.14,.36))
 if id==13:
  for s in [-1,1]:
   var dummy=cast("Characters_Matt" if s==1 else "Characters_Lis",Vector3(s*1.74,.03,0),1.91,-.44*s,"Idle")
   motion.pop_back()[0].seek(.56,true)
   cast("Lantern_Wall",Vector3(s*2.25,1.8,-.25),.65,-s*PI/2)
   w.light(Vector3(s*1.81,2.34,.66),"ffbf79",1.56,3.3)
 if id==15:
  for j in 4:
   for x in [-3.6,-2.5,1.8,2.9]:
    fit("Chair_1",Vector3(x,.03,1.7*j),Vector3(.94,1.45,.99),PI+sin(j+x)*.06)
  var lens=print_at("cctv.png",Vector3(2.,2.97,6.),1.48,-.42)
  lens.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  lens.material_override.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
  lens.set_meta("caption","Habitat · 1985")
  cast("Couch",Vector3(3.1,.03,7.64),1.26,-2.91)
  dog=cast("Characters_Pug",Vector3(1.65,.03,6.53),.53,-1.24,"Idle")
  w.light(Vector3(1.73,1.52,6.24),"9cbdff",2.,3.4)
  fit("Workbench_Drawers",Vector3(-3.8,.03,9),Vector3(3.,1.37,1.6))
  cast("Pot_1",Vector3(-3.6,1.4,9),.43)
  pressure=fit("Pot_1_Lid",Vector3(-3.6,1.81,9),Vector3(.87,.23,.87))
  for j in 3:
   counter_mugs.append(cast("Mug",Vector3(-4.48+.38*j,1.4,9.52),.22,.83*j))
  cast("Table_Plate",Vector3(-4.72,1.4,8.8),.034)
  counter_bottle=cast("Bottle_1",Vector3(-2.77,1.4,8.72),.52)
  cast("Stool",Vector3(-2.51,.03,8.02),.78)
  w.light(Vector3(-3.34,2.92,8.53),"ff9940",2.7,4.1)
  projector=w.light(Vector3(-1,2.3,-4.78),"c2edff",1.,5.)
  notice_blackout=MeshInstance3D.new()
  notice_blackout.mesh=QuadMesh.new()
  notice_blackout.mesh.size=Vector2(5.83,3.54)
  var shade:=StandardMaterial3D.new()
  shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  shade.albedo_color=Color(.075,.064,.071,0.)
  notice_blackout.material_override=shade
  add_child(notice_blackout)
  notice_blackout.position=Vector3(-1,2.65,-5.698)
  notice_blackout.hide()

  film=print_at("silent.jpg",Vector3(-1,2.65,-5.64),4.61,0,8,1.33333,true)
  film.hide()
  film.set_meta("deferred_atlas",true)
  film.set_meta("caption","Bugologist · 1916")
 if id in [17,18,19,20]:
  fit("Chair_1",Vector3(-2,14.,-9.),Vector3(1.13,2.07,1.14),.12)
  fit("Workbench_Drawers",Vector3(-3.,14.,-11.),Vector3(3.5,1.03,1.4))
  cast("Book_Stack_2",Vector3(-4.18,15.03,-10.67),.36,.19)
  cast("Mug",Vector3(-1.63,15.03,-10.62),.19,.82)
  cast("Stool",Vector3(-3.86,14.,-9.17),.86)
  cast("Cabinet",Vector3(4.16,14,-7.2),1.71,-PI/2)
  cast("CandleStick_Triple",Vector3(4.13,15.71,-7.34),.75,PI/2)
 if id==21:
  for j in 5:
   var leaf=w.picture(w.articles[j],Vector3(0,2,.22),Vector2(5.42,3.98))
   leaf.set_meta("caption","Wikipedia · "+str(j+1))
   actors12.append(leaf)
  for i in 4:fit("Bookcase_2",Vector3(-5+i*3,0,-4),Vector3(2.99,4.38,.98))
  for s in [-1,1]:
   for j in 6:fit("Bookcase_2",Vector3(10*s,0,-10+j*4),Vector3(3.94,7.54,1.32),-s*PI/2)
 if id in [23,24]:
  # An uneven bank, not a row of equally tall autumn crowns.
  # Each group alternates a high canopy, bare angular forks and breathing room.
  var bank=[
   [7.9,-2.5,4.2,0,.81,.76,.35],[9.3,-4.8,7.4,1,.80,.83,1.51],
   [5.0,-7.2,4.7,1,1.14,.91,2.1],[3.3,-9.6,6.7,0,1.31,.91,.85],
   [.2,-9.8,4.3,1,.83,1.03,4.3],[-1.45,-8.4,6.1,1,.74,1.12,2.75],
   [-4.6,-9.0,7.6,0,1.08,.96,1.2],[-7.6,-5.7,5.9,1,1.22,.91,.77],
   [-9.9,-4.6,6.9,0,.88,1.27,3.8],[-8.9,-2.7,4.0,1,.74,.72,2.2]]
  for i in bank.size():
   var d=bank[i]
   var p=Vector3(d[0],.016,d[1])
   var tree=cast("TwistedTree_3" if d[3] else "CommonTree_1",p,d[2],d[6])
   tree.scale*=Vector3(d[4],1.,d[5])
   for mesh in tree.find_children("*","MeshInstance3D",true,false):
    for k in mesh.mesh.get_surface_count():
     var mat=mesh.get_active_material(k)
     if mat is StandardMaterial3D:
      var tint=mat.duplicate() as StandardMaterial3D
      # Keep the original texture and alpha; tree trunks and leaves do not
      # share the same orange tint anymore.
      if str(mat.resource_name).begins_with("Bark"):
       tint.albedo_color=Color("c3a997")
      else:
       tint.albedo_color=Color(["e1b385","d5c795","b9bd93","d8aa83"][i%4])
      mesh.set_surface_override_material(k,tint)
   var q=Vector3(d[0]*.78,.024,d[1]*.78)
   cast("Fern_1",q,.32+.24*absf(sin(i*1.6)),.86*i)
   if i in [1,3,7,9]:
    cast("Grass_Wispy_Tall",q+Vector3(.34,0.,-.19),.54,.57*i)
  # Low undergrowth hides the dead terrain edge without closing the windows of sky.
  for d in [[2.3,-10.65,2.1,1.3],[4.4,-10.45,1.46,2.8],[5.35,-9.6,1.82,.4],[-3.9,-10.8,1.45,2.42]]:
   cast("Bush_Common_Flowers",Vector3(d[0],.017,d[1]),d[2],d[3])
  for i in 48:
   var a=TAU*i/48
   cast("Rock_Medium_1",Vector3(5*cos(a),-.13,5*sin(a)),.52+.08*sin(i),i)
  fit("Bench",Vector3(-3,0,6.37),Vector3(3.17,.73,.77))
 if id in [7,9,15,16,21,24]:
  population914=preload("res://population914.gd").new()
  add_child(population914)
  population914.prepare(self,w,id)
 if id in [6,8,9]:
  night_story=preload("res://press/night_story.gd").new()
  add_child(night_story)
  night_story.attach(w)
func live(t):
 if night_story:night_story.sample(t)
 motion12(t)
 if population914:population914.sample(t)
 for j in actors12.size():
  var a=actors12[j]
  var u=smoothstep(.0,1.51,t-[902.52,911.76,922.04,931.03,944.77][j])
  var side=1 if j%2 else -1
  a.visible=u>0. and u<1.
  a.position=Vector3(side*3.65*u,2.+sin(PI*u)*.58,.24+1.29*sin(PI*u)-1.51*u)
  a.rotation=Vector3(.23*sin(u*PI),-side*1.29*u,-side*.1*sin(PI*u))
  a.scale=Vector3.ONE*(1.-.72*u)
 run(t)
 if film:
  dog.rotation.y=-1.24+.56*smoothstep(631.2,632.12,t)-.51*smoothstep(633.15,634.2,t)
  var reel_visible:bool=t>=645.5 and t<651.16
  # Prebuffer only once the destination is settled; the reel is hidden until 645.50.
  if (t>=628. and t<645.5) or reel_visible:_prepare_cinema_atlas(reel_visible)
  film.visible=reel_visible
  projector.light_energy=1.28+.21*sin(t*53) if t<659.44 else .04
  if t>=670.72:
   # The notice leaves a hanging second before the flat CRT text returns.
   var glowback:=smoothstep(675.50,675.85,t)*(1.-smoothstep(680.08,680.26,t))
   projector.light_energy=(.93+.09*sin(t*43.))*(1.-smoothstep(674.16,674.28,t))+.57*glowback+.035
  var matte:=.94*smoothstep(674.21,674.42,t)*(1.-smoothstep(675.09,675.30,t))
  notice_blackout.visible=matte>.002
  notice_blackout.material_override.albedo_color=Color(.075,.064,.071,matte)


  # A single pressure release where the camera actually visits the cooker.
  # The lid rocks first; the closest mug responds after the contact with the counter.
  var heat:=smoothstep(654.88,656.59,t)*(1.-smoothstep(658.10,659.07,t))
  var lift:=.12*(smoothstep(657.12,657.46,t)-smoothstep(657.55,658.18,t))
  var knock:=smoothstep(658.02,658.18,t)*(1.-smoothstep(658.34,658.93,t))
  pressure.position.y=1.81+.027*absf(sin(t*29.))*heat+lift
  pressure.rotation.z=.107*sin(t*25.)*heat+.14*lift
  pressure.rotation.x=.066*sin(t*21.)*heat
  counter_bottle.position.x=-2.77+.039*smoothstep(658.10,658.43,t)
  counter_bottle.rotation.z=-.143*knock*sin((t-657.98)*19.)
  for j in counter_mugs.size():
   var cup:=counter_mugs[j]
   var near:=float(j)/2.
   cup.position.x=-4.48+.38*j-.047*near*smoothstep(658.03,658.40,t)
   cup.rotation.z=.125*pow(near,2.)*knock*sin((t-657.98)*28.)

# The two dictionary performers follow the actual animated key faces.
var skippers=[]
var cartography=[]
func margins12(id):
 if id==2:
  cast("Environment_PalmTree_1",Vector3(-5.41,.03,3.54),3.04,.79)
  cast("Prop_Chest_Closed",Vector3(-3.64,.02,3.17),.68,-.70)
  cast("Book_Stack_2",Vector3(4.59,.01,1.51),.83,.21)
  cast("Lantern_Wall",Vector3(5.63,2.38,1.0),.67,-PI/2)
  var chart=print_at("draco.jpg",Vector3(6.75,3.48,-4.08),2.72,-1.11)
  chart.set_meta("caption","Peter Apian · Astronomicum Caesarium · 1540")
  cartography.append(cast("Ship_Small",Vector3.ZERO,1.05,.31))

 if id==3:
  var music=print_at("singing.jpg",Vector3(-5.3,4.91,-5.62),2.46,.63)
  music.set_meta("caption","Singing of Birds · 1871")
  for s in [-1,1]:
   var player=cast("Characters_Skeleton" if s<0 else "cast914/frankie",Vector3.ZERO,1.04 if s<0 else .81,-s*1.36,"Run" if s<0 else "Frankie_Run")
   skippers.append(player)
func motion12(t):
 if not skippers.is_empty():
  # Inside.animate() has already sampled the rigid keys for this exact frame.
  var keys:Array=get_parent().inside.actors
  for j in skippers.size():
   var a:Node3D=skippers[j]
   var dir:=j*2-1
   var raw:=maxf(0.,(t-147.2)*2.22+5.23*j)
   # End the take on key S, before the closed side cabinet. No periodic return.
   var brake:=clampf((raw-17.)/2.,0.,1.)
   var x:=raw if raw<17. else 17.+brake*(2.-brake)
   var i:=floori(x)
   var f:=x-float(i)
   var key_node:MeshInstance3D=keys[j*26+i][0]
   var next_node:MeshInstance3D=keys[j*26+i+1][0]
   var key:=key_node.position.y+key_node.mesh.get_aabb().end.y
   var next:=next_node.position.y+next_node.mesh.get_aabb().end.y
   var clearance:=maxf(key,next)+.13
   var foot:=lerpf(key,clearance,smoothstep(.04,.40,f)) if f<.5 else lerpf(clearance,next,smoothstep(.60,.96,f))
   a.position=Vector3(dir*3.94,foot+.035+.27*sin(PI*f),12.-.92*x)
   a.rotation.y=PI+dir*(.21+.34*brake)
   a.set_meta("route_clock",x*.45)
   a.set_meta("route_idle",(&"Idle" if j==0 else &"Frankie_Idle1") if brake>=1. else &"")
 for j in cartography.size():
  var ship=cartography[j]
  var dir=1.-j*2.
  var u=smoothstep(110.5+23*j,121.95+10*j,t)
  ship.position=Vector3(dir*(u*16.-8.),.11+.074*sin(t*3.4),-1.42+.76*sin(PI*u))
  ship.rotation.z=.084*sin(t*3.)
  ship.visible=u>0. and u<1.
func ossuary(working_gallery:bool=false,archive_mount:bool=false):
 var bone=cast("Prop_Skull",Vector3.ZERO,.285)
 # Cache each profile's supporting vertices in the display's coordinates.
 # Exact lowest point, rather than a tilted AABB corner, rests on the shelf.
 var skin_parts:Array=[]
 var support:Array=[PackedVector3Array(),PackedVector3Array(),PackedVector3Array()]
 for part in bone.find_children("*","MeshInstance3D",true,false):
  var local:Transform3D=global_transform.affine_inverse()*part.global_transform
  var forms:Array[Mesh]=[part.mesh,skull_profile(part.mesh,1),skull_profile(part.mesh,2)]
  skin_parts.append([part,local,forms])
  for form in 3:
   var mesh:Mesh=forms[form]
   for surface in mesh.get_surface_count():
    var vertices:PackedVector3Array=mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
    for v in vertices:support[form].append(local*v)
 var transforms=[[],[],[]]
 var colors=[[],[],[]]
 var ageing=[Color("e9d8bd"),Color("c4aa8d"),Color("b8a074"),Color("f1e7d3"),Color("826546"),Color("ad947b")]
 for i in 25:
  if i%4==0:continue
  for s in [-1,1]:
   for k in 2:
    for m in 3:
     var seed=posmod(i*187+s*17+k*213+m*113,127)
     if seed%10<2:continue
     # Later working rooms retain uneven groups beside the utilities;
     # don't repeat the evenly stocked ossuary on both walls.
     if working_gallery and (s==1 and i in [6,7,9,10,11] or (i+2*m+3*k+int(s))%8<3):continue
     var r=float(seed)/126.
     var z_pos:float=i-12.+m*.311-.31+.038*sin(seed*3.)
     if archive_mount and i==9:z_pos=lerpf(-3.02,-2.61,float(m)/2.)+.014*sin(seed*3.)
     var p=Vector3(s*(2.83+.064*sin(seed)),.905+k*.915,z_pos)
     var yaw=-s*PI/2+lerpf(-1.3,1.3,r)
     var basis=Basis.from_euler(Vector3(.21*sin(seed*2.7),yaw,.14*cos(seed*1.3)))
     var size=lerpf(.72,1.08,r)
     basis=basis.scaled_local(Vector3(size*(.88+.20*sin(seed)),size*(.94+.14*cos(seed)),size*(.86+.25*sin(seed*1.3))))
     var form=seed%3
     # The y component of basis * v is the projection onto this signed axis.
     var vertical:=Vector3(basis.x.y,basis.y.y,basis.z.y)
     var bottom:=INF
     for v:Vector3 in support[form]:bottom=minf(bottom,vertical.dot(v))
     p.y+=.0015-bottom
     transforms[form].append(Transform3D(basis,p))
     colors[form].append(ageing[seed%ageing.size()])
 for data in skin_parts:
  var part:MeshInstance3D=data[0]
  for form in 3:
   var row=MultiMeshInstance3D.new()
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.use_colors=true
   mm.mesh=data[2][form]
   if part.mesh.get_surface_count()==1 and part.get_active_material(0) is StandardMaterial3D:
    var mat=part.get_active_material(0).duplicate()
    mat.vertex_color_use_as_albedo=true
    mat.roughness=.91
    row.material_override=mat
   mm.instance_count=transforms[form].size()
   var local:Transform3D=data[1]
   for j in transforms[form].size():
    mm.set_instance_transform(j,transforms[form][j]*local)
    mm.set_instance_color(j,colors[form][j])
   row.multimesh=mm
   add_child(row)
 bone.free()
func skull_profile(base:Mesh,form:int)->ArrayMesh:
 var out=ArrayMesh.new()
 for i in base.get_surface_count():
  var parts=base.surface_get_arrays(i)
  var pts:PackedVector3Array=parts[Mesh.ARRAY_VERTEX]
  for j in pts.size():
   var p=pts[j]
   var crown=smoothstep(-.06,.22,p.y)
   var jaw=1.-smoothstep(-.24,-.05,p.y)
   if form==1:
    p.x*=1.+.18*crown-.28*jaw
    p.y+=.045*crown
    p.z*=1.-.17*jaw
   else:
    p.x*=.86+.25*jaw
    p.y-=.034*crown
    p.z*=1.+.19*crown
   pts[j]=p
  parts[Mesh.ARRAY_VERTEX]=pts
  out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,parts)
  out.surface_set_material(i,base.surface_get_material(i))
 return out
