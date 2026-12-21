extends Node3D
## A page stays in the archive; undo physically restores the route under it.
const Surface=preload("res://art/surface914/surfaces.gd")
const RESTORE=931.03
const REFERENCES = preload("res://art/references916/references.jpg")
const PATENT = preload("res://art/references916/neubronner-de204721.jpg")
const CAMERAS = preload("res://art/references916/neubronner-cameras.jpg")
const DOVECOTE = preload("res://art/references916/neubronner-dovecote.jpg")
const AERIAL = preload("res://art/references916/kronberg-aerial.jpg")
const RUSSIAN = preload("res://art/references916/ru-edition.jpg")
const WIKI_2002 = preload("res://art/Wiki2002.png")
const EDIT_HISTORY = preload("res://art/references916/edit-history.jpg")
var room
var screen:MeshInstance3D
var lever:Node3D
var switch_light:OmniLight3D
var arch_light:OmniLight3D
var lamp_glass:StandardMaterial3D
const SWITCH=Vector3(.32,1.51,-.34)
var planks:Array[StaticBody3D]=[]
var letter:Node3D
var wood:StandardMaterial3D
var iron:StandardMaterial3D
var old_fiche:MeshInstance3D
var carriage:Node3D
var reading_lamp:OmniLight3D
var fiche_at:Vector3
var delivery:Node3D
var delivery_print:MeshInstance3D
var translator:Node3D
var session_authors:Node3D
var lower_hall:Node3D
var gallery_work:Node3D
var photo_pass:Node3D
var proof:Node3D
var seasons:Node3D
var threshold_lamp:OmniLight3D
var threshold_glass:StandardMaterial3D
var locking_doors:Array[Node3D]=[]
const AUTHENTIC_DIFF=preload("res://press/edits1320/real-diff.jpg")
const TRACK=[
 [896.68,-1.62,2.24,2.80,56.],
 [898.47,-1.05,2.29,1.94,58.],
 [900.14,-1.28,2.11,2.02,56.],
 [904.88,-1.97,2.31,2.47,55.],
 [908.09,-1.02,2.43,2.20,52.],
 [911.76,-1.83,2.06,2.66,54.],
 [917.05,-1.43,2.13,2.01,56.],
 [922.04,-.99,2.12,2.54,57.],
 [924.27,-1.34,2.17,2.24,56.],
 [926.65,-1.42,2.19,2.03,54.],
 [927.71,-1.36,2.15,2.28,56.]
]

func material(tint:String,kind:String)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.roughness=.91
 Surface.apply(m,kind,.9,true)
 return m

func slab(p:Node3D,where:Vector3,size:Vector3,m:Material)->MeshInstance3D:
 var node=MeshInstance3D.new()
 var geom=BoxMesh.new()
 geom.size=size
 node.mesh=geom
 node.material_override=m
 p.add_child(node)
 node.position=where
 return node

func rod(a:Vector3,b:Vector3,r:float,m:Material):
 var length:=a.distance_to(b)
 var section:=slab(self,(a+b)*.5,Vector3(r,r,length),m)
 section.look_at(b,Vector3.FORWARD if absf((b-a).normalized().y)>.98 else Vector3.UP)

func build_switch():
 # An envelope physically throws the spring-loaded lever, making the edit diegetic.
 var mount:=slab(self,SWITCH-Vector3(0,0,.045),Vector3(.34,.62,.22),iron)
 mount.rotation.y=-.12
 var latch:=material("70685a","metal")
 slab(self,SWITCH+Vector3(0,-.045,.079),Vector3(.12,.21,.036),latch)
 lever=Node3D.new()
 add_child(lever)
 lever.position=SWITCH+Vector3(0,-.08,.14)
 slab(lever,Vector3(0,.098,.053),Vector3(.065,.25,.075),latch)
 slab(lever,Vector3(0,.226,.069),Vector3(.178,.105,.15),wood)
 lamp_glass=StandardMaterial3D.new()
 lamp_glass.albedo_color=Color("633b2c")
 lamp_glass.emission_enabled=true
 lamp_glass.emission=Color("ffd184")
 lamp_glass.emission_energy_multiplier=0.
 var lamp:=slab(self,SWITCH+Vector3(0,.225,.093),Vector3(.11,.092,.057),lamp_glass)
 lamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 switch_light=room.light(SWITCH+Vector3(.1,.24,.48),"ffd184",0.,2.52)
 rod(SWITCH+Vector3(0,-.28,-.04),Vector3(.32,.23,-.38),.044,latch)
 rod(Vector3(.32,.23,-.38),Vector3(.57,.085,-.38),.044,latch)
 rod(Vector3(.57,.085,-.38),Vector3(1.11,.085,-.22),.044,latch)

func prepare(w:Node3D):
 room=w
 library_depth()
 lower_hall=preload("res://press/archive_depth1030.gd").new()
 add_child(lower_hall)
 lower_hall.prepare(w)
 gallery_work=preload("res://press/archive_working1054.gd").new()
 add_child(gallery_work)
 gallery_work.prepare(w,lower_hall)
 # Suppress the old backing sheet without touching the parent archive.
 for obj in w.get_children():
  if obj is MultiMeshInstance3D:
   for j in obj.multimesh.instance_count:
    var mm:Transform3D=obj.multimesh.get_instance_transform(j)
    var center:=mm.origin
    if absf(center.x)<.001 and absf(center.z)<.2 and absf(center.y-2.)<.16 and mm.basis.x.length()>4.5:
     mm.origin.y-=100.
     obj.multimesh.set_instance_transform(j,mm)
 for obj in w.get_node("Decor").get_children():
  if obj is Node3D and is_equal_approx(obj.position.z,-4.) and absf(obj.position.x)<6.:
   obj.position.x+=(-2. if obj.position.x<0. else 4.1)
 wood=material("a17552","wood")
 iron=material("66545f","metal")
 screen=w.display
 screen.position=Vector3(-1.43,2.1,-.38)
 screen.mesh=screen.mesh.duplicate()
 screen.mesh.size=Vector2(3.1,1.9)
 # Move the old support hull with its screen: invisible collision must not
 # straddle the new bridge lane at x=2.06, z=0.
 for hull in w.body.get_children():
  if hull is CollisionShape3D and hull.shape is BoxShape3D and hull.position.is_equal_approx(Vector3(0,2,0)) and hull.shape.size.is_equal_approx(Vector3(5.4,3.,.2)):
   hull.position=screen.position-Vector3(0,0,.13)
   hull.shape=hull.shape.duplicate()
   hull.shape.size=Vector3(3.19,2.33,.22)
   break

 fiche_at=screen.position
 session_authors=preload("res://press/monika1428.gd").authors(self)
 session_authors.hide()
 var body=material("756354","wood")
 var edge=material("5d594e","metal")
 var fastener=material("afa486","metal")
 slab(self,screen.position-Vector3(0,0,.13),Vector3(3.24,2.31,.22),body)
 # Brass guide rails and a travelling shoe belong to the same reader,
 # rather than making the reference list a full-screen insert.
 for y in [-.984,.985]:
  slab(self,fiche_at+Vector3(0,y,-.021),Vector3(3.23,.035,.045),edge)
 for x in [-1.57,1.57]:
  slab(self,fiche_at+Vector3(x,.0,-.013),Vector3(.028,1.99,.052),edge)
  for y in [-1.055,1.055]:
   slab(self,fiche_at+Vector3(x,y,-.007),Vector3(.052,.026,.038),fastener)
 old_fiche=MeshInstance3D.new()
 old_fiche.mesh=screen.mesh
 old_fiche.material_override=screen.material_override.duplicate()
 add_child(old_fiche)
 old_fiche.hide()
 carriage=Node3D.new()
 add_child(carriage)
 slab(carriage,Vector3.ZERO,Vector3(.16,.10,.118),edge)
 slab(carriage,Vector3(.0,.053,.028),Vector3(.075,.026,.10),fastener)
 var arm=Vector3(-2.01,3.54,-.58)
 rod(arm,Vector3(-2.69,3.01,-.62),.045,edge)
 rod(Vector3(-2.69,3.01,-.62),Vector3(-2.69,2.92,-.62),.052,edge)
 var shade=slab(self,arm+Vector3(.16,-.036,.1),Vector3(.65,.097,.25),edge)
 shade.rotation.z=-.13
 var bulb=material("edce98","metal")
 bulb.emission_enabled=true
 bulb.emission=Color("efd9a5")
 bulb.emission_energy_multiplier=.5
 slab(self,arm+Vector3(.16,-.091,.15),Vector3(.50,.018,.12),bulb)
 reading_lamp=w.light(Vector3(-1.91,3.11,.12),"f4d0a1",.46,3.3)
 w.light(Vector3(-3.02,2.52,3.18),"98b2dc",.48,4.6)
 for x in [-2.46,-.41]:
  slab(self,Vector3(x,.75,-.53),Vector3(.10,1.52,.1),iron)
 source_feed()
 proof=preload("res://press/edits1320/proof_desk.gd").new()
 add_child(proof)
 proof.install(w)
 seasons=preload("res://press/edits1320/years.gd").new()
 add_child(seasons)
 seasons.install(w)
 preload("res://press/oldweb1550.gd").new().archive_corner(w)
 preload("res://press/paris_more/contact.gd").setup(w)
 preload("res://press/archive12/archive.gd").new().setup(w)
 translator=preload("res://press/translation1350.gd").new()
 add_child(translator)
 translator.setup(w)
 build_switch()
 var void_mat=StandardMaterial3D.new()
 void_mat.albedo_color=Color("2a163a")
 void_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 slab(self,Vector3(2.06,.08,-2.61),Vector3(2.25,.13,4.7),void_mat)
 for z in [-.05,-5.18]:
  slab(self,Vector3(2.06,.19,z),Vector3(2.34,.35,.55),wood)
  for x in [1.01,3.11]:
   slab(self,Vector3(x,.61,z),Vector3(.12,.95,.12),iron)
 for j in 9:
  var board=StaticBody3D.new()
  board.name="RevisionBoard%02d"%j
  add_child(board)
  var size=Vector3(2.08,.12,.454)
  slab(board,Vector3.ZERO,size,wood)
  var hull=CollisionShape3D.new()
  var box=BoxShape3D.new()
  box.size=size
  hull.shape=box
  board.add_child(hull)
  planks.append(board)
  if j%2==0:
   for x in [-.91,.91]:slab(board,Vector3(x,.066,0),Vector3(.068,.023,.069),iron)
 var paper=StandardMaterial3D.new()
 paper.albedo_color=Color("fff1bf")
 paper.roughness=.86
 paper.emission_enabled=true
 paper.emission=Color("f9b561")
 paper.emission_energy_multiplier=.29
 letter=Node3D.new()
 add_child(letter)
 slab(letter,Vector3.ZERO,Vector3(.33,.041,.22),paper)
 var seam=slab(letter,Vector3(0,.026,0),Vector3(.19,.012,.013),iron)
 seam.rotation.y=.42
 photo_pass=preload("res://press/archive_photo1041.gd").new()
 add_child(photo_pass)
 photo_pass.prepare(w,letter)
 for j in 6:
  var bank=w.get_node("Library"+str(j))
  # No competing floating articles in the focal plane; keep the shelves.
  for obj in bank.get_children():
   if obj.has_meta("caption"):obj.hide()
 # The restored deck leads to an actual door-shaped opening, not empty sky.
 var arch=material("947c77","brick")
 for side in [-1,1]:
  for j in 4:
   slab(self,Vector3(2.06+1.06*side,.60+j*.43,-5.96),Vector3(.34,.42,.49),arch)
 for j in 11:
  var a:=PI*j/10.
  var voussoir:=slab(self,Vector3(2.06+1.05*cos(a),2.20+1.05*sin(a),-5.96),Vector3(.32,.33,.52),arch)
  voussoir.rotation.z=a
 var paver=material("c2ae94","tile")
 paver.uv1_scale=Vector3.ONE*.60
 paver.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 var side_stone=material("536271","brick")
 # The entry apron borrows the blue side masonry and warm practical
 # of the pond lane. Keep an actual depth reveal beyond it.
 slab(self,Vector3(2.06,.28,-6.53),Vector3(2.10,.17,3.95),paver)
 for side in [-1,1]:
  slab(self,Vector3(2.06+side*1.12,1.58,-6.66),Vector3(.32,2.7,2.85),arch)
  slab(self,Vector3(2.06+1.12*side,1.57,-9.50),Vector3(.32,2.7,3.0),side_stone)
 slab(self,Vector3(2.06,2.97,-7.55),Vector3(2.35,.35,4.90),side_stone)
 slab(self,Vector3(2.06,.26,-10.65),Vector3(2.29,.19,6.12),paver)
 var pale:=StandardMaterial3D.new()
 pale.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 pale.albedo_color=Color("c89c9a")
 slab(self,Vector3(2.06,2.1,-13.75),Vector3(5.,4.7,.045),pale)
 for side in [-1,1]:
  slab(self,Vector3(2.06+side*1.14,1.66,-12.1),Vector3(.45,3.0,1.75),side_stone)
 for j in 9:
  var a=PI*j/8.
  var stone=slab(self,Vector3(2.06+1.02*cos(a),1.85+1.00*sin(a),-11.54),Vector3(.30,.39,.33),arch)
  stone.rotation.z=a
 var practical=Vector3(1.61,1.77,-8.13)
 var lantern=Node3D.new()
 add_child(lantern)
 lantern.position=practical
 var warm_glass:=StandardMaterial3D.new()
 warm_glass.albedo_color=Color("ffd37a")
 warm_glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var lantern_cap=material("313038","stone")
 rod(practical+Vector3.UP*.17,practical+Vector3.UP*.82,.023,lantern_cap)
 lantern_piece(lantern,Vector3.ZERO,.14,.12,.32,warm_glass)
 lantern_piece(lantern,Vector3.UP*.209,.035,.188,.095,lantern_cap)
 lantern_piece(lantern,Vector3.DOWN*.205,.15,.035,.095,lantern_cap)
 for j in 6:
  var a=TAU*float(j)/6.
  slab(lantern,Vector3(.14*cos(a),0,.14*sin(a)),Vector3(.021,.34,.021),lantern_cap)
 threshold_lamp=w.light(practical+Vector3(.08,-.14,.28),"ffd092",0.,4.06)
 threshold_glass=warm_glass
 for side in [-1,1]:
  var door:=Node3D.new()
  add_child(door)
  locking_doors.append(door)
  door.position=Vector3(2.06+1.01*side,1.10,-6.25)
  slab(door,Vector3(-.48*side,.02,0),Vector3(.96,1.98,.074),wood)
  for y in [-.60,.56]:slab(door,Vector3(-.46*side,y,.045),Vector3(.90,.066,.059),iron)
 w.light(Vector3(2.00,1.77,-11.11),"f3ae88",.61,2.7)
 var threshold=StaticBody3D.new()
 add_child(threshold)
 threshold.position=Vector3(2.06,.28,-6.53)
 var floor_shape=CollisionShape3D.new()
 var floor_box=BoxShape3D.new()
 floor_box.size=Vector3(2.10,.17,3.95)
 floor_shape.shape=floor_box
 threshold.add_child(floor_shape)
 var guide=w.light(Vector3(2.1,2.,-3.85),"ed9d61",2.5,6.1)
 guide.shadow_enabled=false
 arch_light=w.light(Vector3(2.06,2.52,-5.58),"ffd184",0.,4.25)
 arch_light.shadow_enabled=false

# Build the final material batches directly. The old implementation inserted
# each book, rib and board into the live tree, only to remove it during batching.
func _batch_archive_slab(batches:Dictionary,meshes:Dictionary,p:Vector3,s:Vector3,mat:Material,roll:float=0.)->void:
 if not batches.has(mat):
  var joined:=SurfaceTool.new()
  joined.begin(Mesh.PRIMITIVE_TRIANGLES)
  joined.set_material(mat)
  batches[mat]=joined
 if not meshes.has(s):
  var geom:=BoxMesh.new()
  geom.size=s
  meshes[s]=geom
 var local:=Transform3D(Basis.from_euler(Vector3(0.,0.,roll)) if roll!=0. else Basis.IDENTITY,p)
 var joined:SurfaceTool=batches[mat]
 joined.append_from(meshes[s],0,local)

func library_depth():
 # The reader is on the raised centre of a stack hall. Leave the existing
 # carrier, bridge, shelves and portal in front; build a real room behind.
 var batches:Dictionary={}
 var meshes:Dictionary={}
 var masonry=material("454454","brick")
 var bedding=material("3b3e50","stone")
 var oak=material("53413e","wood")
 var spine=[material("6b4c43","leather"),material("434c60","leather"),material("715b45","leather")]
 var ironwork=material("4f4a54","metal")
 var glass=StandardMaterial3D.new()
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glass.albedo_color=Color("a9885f")
 _batch_archive_slab(batches,meshes,Vector3(0,3,-29.3),Vector3(24.,22.,.68),masonry)
 for side in [-1,1]:
  var x:float=11.8*side
  _batch_archive_slab(batches,meshes,Vector3(x,3,-13.6),Vector3(.51,22.,31.3),masonry)
  for level in [-1,0,1,2]:
   var y:float=level*3.86
   _batch_archive_slab(batches,meshes,Vector3(x-1.20*side,y,-14.5),Vector3(2.42,.25,28.8),bedding)
   _batch_archive_slab(batches,meshes,Vector3(x-2.37*side,y+.96,-14.5),Vector3(.10,.10,28.8),ironwork)
   for i in 12:
    var z:float=-.9-2.40*i
    _batch_archive_slab(batches,meshes,Vector3(x-2.37*side,y+.50,z),Vector3(.085,1.,.085),ironwork)
    if i%2==1:continue
    for k in 3:
     var sy:float=y+.61+.69*k
     _batch_archive_slab(batches,meshes,Vector3(x-.36*side,sy,z-1.16),Vector3(.40,.092,2.14),oak)
     for b in 5:
      var h:float=.29+.18*fposmod(float(i+b*k)*.83,1.)
      _batch_archive_slab(batches,meshes,Vector3(x-.39*side,sy+.048+h*.5,z-.38-.38*b),Vector3(.25,h,.25+.065*sin(b*4.2)),spine[(i+b+k+level+1)%3])
   for z in [-6.,-15.6,-25.2]:
    _batch_archive_slab(batches,meshes,Vector3(x-2.15*side,y+2.42,z),Vector3(.24,.38,.29),ironwork)
    _batch_archive_slab(batches,meshes,Vector3(x-2.29*side,y+2.42,z),Vector3(.061,.25,.19),glass)
    if level>=0:
     var pool=room.light(Vector3(x-2.63*side,y+2.43,z),"e9b282",.82,5.1)
     pool.shadow_enabled=false
  for z in [-1.,-10.2,-19.4,-28.6]:
   _batch_archive_slab(batches,meshes,Vector3(x-3.20*side,3.8,z),Vector3(.57,20.,.63),bedding)
   _batch_archive_slab(batches,meshes,Vector3(x-3.20*side,7.85,z),Vector3(.81,.20,.88),oak)
 # Irregular silhouettes of high ribs read even behind the rolling fiche.
 for z in [-7.2,-15.4,-25.9]:
  for j in 17:
   var theta=PI*(j+.5)/17.
   _batch_archive_slab(batches,meshes,Vector3(8.6*cos(theta),7.44+5.25*sin(theta),z),Vector3(1.47,.40,.48),bedding,atan2(5.25*cos(theta),-8.6*sin(theta)))
  for x in [-4.7,4.7]:
   _batch_archive_slab(batches,meshes,Vector3(x,8.34,z),Vector3(.048,3.8,.048),ironwork)
   _batch_archive_slab(batches,meshes,Vector3(x,6.42,z),Vector3(.30,.064,.30),ironwork)
   _batch_archive_slab(batches,meshes,Vector3(x,6.22,z),Vector3(.19,.35,.19),glass)
   _batch_archive_slab(batches,meshes,Vector3(x,6.02,z),Vector3(.26,.061,.26),ironwork)
   var amber=room.light(Vector3(x,6.23,z+.11),"d6ac80",.68,5.25)
   amber.shadow_enabled=false
 _batch_archive_slab(batches,meshes,Vector3(0,-5.3,-13.6),Vector3(23.,.40,31.5),bedding)
 # The north gallery catches white sky from a high interior window.
 var ledge=material("827e91","stone")
 ledge.emission_enabled=true
 ledge.emission=Color("65728a")
 ledge.emission_energy_multiplier=.19
 for side in [-1,1]:
  _batch_archive_slab(batches,meshes,Vector3(9.43*side,3.98,-14.5),Vector3(.18,.12,28.6),ledge)
  _batch_archive_slab(batches,meshes,Vector3(9.43*side,4.85,-23.4),Vector3(.09,.105,10.6),ledge)
 _batch_archive_slab(batches,meshes,Vector3(0,4.05,-28.71),Vector3(23.,.18,.34),ledge)
 _batch_archive_slab(batches,meshes,Vector3(0,4.9,-28.81),Vector3(21.3,.09,.13),ledge)
 var fill=room.light(Vector3(-.6,6.6,-19.4),"a9b5e3",1.4,13.8)
 fill.shadow_enabled=false
 var second=room.light(Vector3(1.7,1.8,-19.9),"d3a17a",1.22,10.)
 second.shadow_enabled=false
 for mat in batches:
  var strip:=MeshInstance3D.new()
  strip.mesh=batches[mat].commit()
  strip.material_override=mat
  add_child(strip)

func source_feed():
 # Two storage trays feed the central reading stand; old film stock
 # is carried upright to stay visible just below the displayed source.
 var dark=material("594743","wood")
 var bronze=material("866b58","metal")
 for x in [-2.67,-.29]:
  slab(self,Vector3(x,.84,-.32),Vector3(.58,.13,.43),dark)
  for z in [-.48,-.17]:
   slab(self,Vector3(x,.908,z),Vector3(.55,.025,.025),bronze)
 for z in [-.23,-.09]:
  slab(self,Vector3(-1.43,.88,z),Vector3(2.89,.038,.031),bronze)
 delivery=Node3D.new()
 add_child(delivery)
 slab(delivery,Vector3(0,.026,-.058),Vector3(.54,.088,.14),dark)
 slab(delivery,Vector3(0,.19,-.026),Vector3(.47,.30,.046),bronze)
 delivery_print=MeshInstance3D.new()
 var q=QuadMesh.new()
 q.size=Vector2(.44,.265)
 delivery_print.mesh=q
 delivery_print.material_override=screen.material_override.duplicate()
 delivery_print.position=Vector3(0,.19,.004)
 delivery.add_child(delivery_print)
 delivery.hide()

func lantern_piece(parent:Node3D,at:Vector3,top:float,bottom:float,height:float,m:Material):
 var mesh=CylinderMesh.new()
 mesh.top_radius=top
 mesh.bottom_radius=bottom
 mesh.height=height
 mesh.radial_segments=6
 var instance=MeshInstance3D.new()
 instance.mesh=mesh
 instance.material_override=m
 parent.add_child(instance)
 instance.position=at

func stage(cam,t:float):
 # Keep the original display and all of its archived material, but move
 # this single case onto the service landing, off the sightline and shaft.
 var case_for_lift:=room.get_node_or_null("Library0") as Node3D
 if case_for_lift:
  case_for_lift.position=Vector3(8.06,.08,2.52)
  case_for_lift.rotation.y=-.83
 lower_hall.sample(t)
 gallery_work.sample(t)
 for stale in room.get_node("Decor").actors12:stale.hide()
 var begin=smoothstep(893.,897.2,t)
 var reveal=smoothstep(RESTORE-.37,RESTORE+1.72,t)
 var watch=smoothstep(RESTORE-2.55,RESTORE-.44,t)
 var follow=smoothstep(RESTORE+2.25,941.4,t)
 var handoff=smoothstep(940.9,944.77,t)
 var crossing=smoothstep(941.37,944.77,t)
 # Retain exact source boundaries, make the exchange visible around them.
 var reading=smoothstep(895.8,897.48,t)*(1.-smoothstep(926.3,929.38,t))
 reader_step(t,reading)
 room.get_node("ArchiveCameos").seek(t)
 var translator_focus:float=translator.sample(t)
 var push=smoothstep(RESTORE-.16,RESTORE+.03,t)
 var spring=smoothstep(RESTORE+.06,RESTORE+.45,t)
 lever.rotation.x=-.19+1.04*(push-spring)+.12*sin((t-RESTORE)*32.)*spring*(1.-smoothstep(RESTORE+.45,RESTORE+.72,t))
 var power=smoothstep(RESTORE,RESTORE+.12,t)
 lamp_glass.albedo_color=Color("633b2c").lerp(Color("ffd184"),power)
 lamp_glass.emission_energy_multiplier=1.62*power
 switch_light.light_energy=2.3*power
 arch_light.light_energy=3.0*smoothstep(RESTORE+.34,RESTORE+1.48,t)
 var lantern_live:=smoothstep(935.06,936.42,t)
 threshold_lamp.light_energy=1.56*lantern_live
 threshold_glass.albedo_color=Color("694d43").lerp(Color("ffd37a"),lantern_live)
 var unlatch:=smoothstep(937.35,939.33,t)
 for i in locking_doors.size():locking_doors[i].rotation.y=(1-2*i)*1.59*unlatch
 for j in planks.size():
  var board=planks[j]
  var amount=smoothstep(RESTORE-.11+j*.105,RESTORE+.31+j*.105,t)
  board.visible=amount>.005
  board.position=Vector3(2.06+(.75 if j%2==0 else -.75)*(1.-amount),.32-1.6*(1.-amount),-.65-j*.484)
  board.rotation=Vector3(.49*(1.-amount),(.44 if j%2==0 else -.44)*(1.-amount),0)
  board.get_child(1).disabled=amount<.98
 var approach=smoothstep(RESTORE-1.42,RESTORE,t)
 var return_to_deck=smoothstep(RESTORE+.07,RESTORE+1.30,t)
 var waiting=Vector3(2.06,.434,.24)
 var hit=SWITCH+Vector3(0,.10,.27)
 letter.position=waiting.lerp(hit,approach).lerp(waiting,return_to_deck)
 letter.position+=Vector3(0,.11*sin(approach*PI)+.17*sin(return_to_deck*PI),0)
 letter.position+=Vector3(0,.048*absf(sin(follow*32.)),-5.68*follow)
 letter.rotation=Vector3(.05*sin(follow*36.),.26*sin(follow*25.),.09*sin(follow*44.)-.24*sin(approach*PI))
 var p=Vector3(-.1,1.83,6.91).lerp(Vector3(-1.44,2.15,3.06),begin)
 var a=Vector3(-1.43,2.13,-.37)
 var profile=reader_camera(t)
 p=p.lerp(Vector3(profile.x,profile.y,profile.z),reading)
 a=a.lerp(Vector3(-1.43,2.12,-.38),reading)
 p=p.lerp(Vector3(.10,1.90,2.19),watch)
 a=a.lerp(SWITCH+Vector3(.14,-.07,0),watch)
 p=p.lerp(Vector3(1.11,2.18,3.38),reveal)
 a=a.lerp(Vector3(2.02,.54,-1.62),reveal)
 p=p.lerp(Vector3(2.09,1.74,follow*-4.11+2.79),follow)
 a=a.lerp(Vector3(2.06,1.02,-5.51),follow)
 p=p.lerp(Vector3(2.09,1.69,-2.53),handoff)
 p.z-=3.20*crossing
 a=a.lerp(Vector3(2.06,1.39,-9.17),crossing)
 if translator_focus>.001:
  var close:=smoothstep(915.66,917.17,t)
  p=p.lerp(Vector3(-2.44,1.92,2.50).lerp(Vector3(-3.03,1.90,1.99),close),translator_focus)
  a=a.lerp(Vector3(-3.57,1.13,.53),translator_focus)
  # A short look square to the two hands; the page switch keeps its old cues.
  var shared:=smoothstep(914.38,914.93,t)*(1.-smoothstep(915.51,916.20,t))
  p=p.lerp(Vector3(-3.67,1.99,2.38),shared*.78)
  a=a.lerp(Vector3(-3.65,1.18,.59),shared*.78)
 var fov=lerpf(lerpf(lerpf(58.,profile.w,reading),62.,reveal),48.,translator_focus)
 var examining:float=proof.sample(t)
 p=p.lerp(Vector3(-.87,2.13,2.51),examining*.86)
 a=a.lerp(Vector3(.18,1.44,-.58),examining*.92)
 fov=lerpf(fov,54.,examining*.80)
 var feel_time:float=seasons.sample(t)
 p=p.lerp(Vector3(-.50,2.33,2.70),feel_time*.76)
 a=a.lerp(Vector3(-.79,2.25,-.53),feel_time*.76)
 fov=lerpf(fov,61.,feel_time*.80)
 var guided:Array=photo_pass.sample(t,p,a,fov)
 cam.frame(guided[0],guided[1],guided[2],0.)

func reader_step(t:float,reading:float):
 var pages=[room.articles[0],REFERENCES,PATENT,CAMERAS,DOVECOTE,AERIAL,room.articles[0],RUSSIAN,AUTHENTIC_DIFF,WIKI_2002,EDIT_HISTORY,room.articles[4]]
 var cuts=[893.,896.68,898.47,900.14,904.88,908.09,911.76,917.05,922.04,924.27,927.71,931.03]
 var i:=0
 for j in range(1,cuts.size()):
  if t>=cuts[j]:i=j
 var next:=i+1
 var from_side:float=-1. if next%2!=0 else 1.
 var draw_folio:bool=next<pages.size() and next<=10
 var advance:=0.
 if draw_folio:
  var begin:=float(cuts[next])-.86
  advance=smoothstep(begin,begin+.78,t)
  delivery.visible=t>=begin
  if delivery.visible:
   delivery.position=Vector3(-1.43+from_side*1.24*(1.-advance),.89+.10*sin(advance*PI),-.035)
   delivery.rotation.z=-from_side*.18*(1.-advance)
   delivery_print.material_override.albedo_texture=pages[next]
 else:delivery.hide()
 var u:=smoothstep(0.,.31,t-float(cuts[i])) if i>0 else 1.
 var swiping:=u<.81
 session_authors.visible=i==10 and u>.90
 screen.material_override.albedo_texture=pages[i]
 screen.position=fiche_at+Vector3(-.22*(1.-u),.26*(1.-u),.088*(1.-u))
 screen.rotation.z=-.095*(1.-u)
 screen.rotation.y=0.
 old_fiche.visible=swiping
 if swiping:
  old_fiche.material_override.albedo_texture=pages[i-1]
  old_fiche.position=fiche_at+Vector3(.12*u,-.47*u,.006)
  old_fiche.rotation.y=0.
  old_fiche.rotation.z=.019*u
  # The outgoing fiche returns under the face of the rack.
  old_fiche.material_override.albedo_color=Color("ffffff").lerp(Color("a19273"),u)
 carriage.position=fiche_at+Vector3(-1.27+.33*sin(.89*i)+.32*sin(u*PI),-1.024,.047)
 reading_lamp.light_energy=.34+.56*reading+.22*sin(u*PI)+.17*sin(advance*PI)

func reader_camera(t:float)->Vector4:
 var a:int=0
 var b:int=0
 for j in TRACK.size():
  if TRACK[j][0]<=t:a=j
 b=mini(a+1,TRACK.size()-1)
 var left:Array=TRACK[a]
 var right:Array=TRACK[b]
 var f:=smoothstep(float(left[0]),float(right[0]),t) if a!=b else 0.
 return Vector4(left[1],left[2],left[3],left[4]).lerp(Vector4(right[1],right[2],right[3],right[4]),f)
