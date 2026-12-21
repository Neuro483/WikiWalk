extends Node3D
const CENTERS=[Vector2(6,-9),Vector2(13,-11),Vector2(17,-6),Vector2(12.5,6.6),Vector2(30,6),Vector2(26,14),Vector2(7,19),Vector2(28,-17)]
const CROWN=[3.,4.,9.,14.]
const TRUNK=[-8.,-7.78,-7.61,-7.5,6.48,6.65,7.]
static func match_y(y:float,ys:Array)->bool:
 for level in ys:
  if absf(y-level)<.012:return true
 return false
static func without_cones(v:PackedVector3Array)->PackedVector3Array:
 for i in range(0,v.size(),3):
  var a=v[i]
  var b=v[i+1]
  var c=v[i+2]
  var upper=match_y(a.y,CROWN) and match_y(b.y,CROWN) and match_y(c.y,CROWN)
  var lower=match_y(a.y,TRUNK) and match_y(b.y,TRUNK) and match_y(c.y,TRUNK)
  if not (upper or lower):continue
  var r=2.42 if upper else .62
  for p in CENTERS:
   if Vector2(a.x,a.z).distance_to(p)>r or Vector2(b.x,b.z).distance_to(p)>r or Vector2(c.x,c.z).distance_to(p)>r:continue
   v[i+1]=a
   v[i+2]=a
   break
 return v
static func without_mail(v:PackedVector3Array,collision:bool)->PackedVector3Array:
 var out=PackedVector3Array()
 for i in range(0,v.size(),3):
  var a=v[i]
  var b=v[i+1]
  var c=v[i+2]
  var hide=false
  if minf(a.x,minf(b.x,c.x))>16.47 and maxf(a.x,maxf(b.x,c.x))<23.:
   for j in 8:
    var t=float(j)/8.
    var p=Vector3(16.9+5.*sin(t*PI/2.),1.-t,-13.+16.*t)
    if in_mail(a,p) and in_mail(b,p) and in_mail(c,p):
     hide=true
     break
  if not hide:out.append_array([a,b,c])
  elif not collision:out.append_array([a,a,a])
 return out
static func in_mail(a:Vector3,p:Vector3)->bool:
 return a.x>=p.x-.18 and a.x<=p.x+1.09 and a.z>=p.z-1.002 and a.z<=p.z+1.002 and a.y>=p.y-10.001 and a.y<=p.y+2.45
func install(section:Node3D):
 section.add_child(self)
 if not is_inside_tree():
  tree_entered.connect(func(): _plant.call_deferred(),CONNECT_ONE_SHOT)
 else:_plant()
func _plant():
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 for i in CENTERS.size():
  var p=CENTERS[i]
  var tree=kit.cast("TwistedTree_3" if i in [1,3,6] else "CommonTree_1",Vector3(p.x,-2.14,p.y),[6.1,7.2,6.2,7.7,6.15,8.5,6.9,8.15][i],i*1.03)
  for m in tree.find_children("*","MeshInstance3D",true,false):
   for j in m.mesh.get_surface_count():
    var src=m.get_active_material(j)
    if not src is StandardMaterial3D or not src.albedo_texture:continue
    var mtl=src.duplicate()
    mtl.emission_enabled=true
    mtl.emission_texture=src.albedo_texture
    mtl.emission=Color("aba778" if i%2 else "96aba0")
    mtl.emission_energy_multiplier=.24
    mtl.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    m.set_surface_override_material(j,mtl)
  # Seats measured against the actual gallery collision surface (x,y,z),
 # outside the camera and walking lane. A ray from above could hit the
 # upper arcade or a different active chunk and leave a mailbox suspended.
 _place_boxes()
func _place_boxes():
 var seats=[Vector3(18.,1.001,-12.),Vector3(22.,.161,-8.),Vector3(21.,.004,-2.)]
 for i in seats.size():
  var top=Node3D.new()
  add_child(top)
  top.position=seats[i]
  top.rotation.y=1.1+i*.12
  var post=BoxMesh.new()
  post.size=Vector3(.128,.97,.135)
  _box_part(top,post,Vector3(0,.485,0),preload("res://press/plank_flooring_04.png"),"806443")
  var body=MeshInstance3D.new()
  top.add_child(body)
  body.mesh=preload("res://press/mail.obj")
  body.rotation.x=-PI/2
  body.scale=Vector3.ONE*.65
  body.position=Vector3(0,1.08,0)
  body.material_override=_finish(preload("res://press/cobalt.png"),"c9e2ff")
  var slit=BoxMesh.new()
  slit.size=Vector3(.38,.042,.032)
  _box_part(top,slit,Vector3(0,1.127,.329),null,"171925")
  var flange=BoxMesh.new()
  flange.size=Vector3(.41,.036,.057)
  _box_part(top,flange,Vector3(0,1.160,.331),null,"b9a372")
  var solid=StaticBody3D.new()
  top.add_child(solid)
  var shape=CollisionShape3D.new()
  var block=BoxShape3D.new()
  block.size=Vector3(.58,.42,.66)
  shape.shape=block
  shape.position.y=1.13
  solid.add_child(shape)
  var leg=CollisionShape3D.new()
  var timber=BoxShape3D.new()
  timber.size=post.size
  leg.shape=timber
  leg.position.y=.485
  solid.add_child(leg)
func _box_part(parent:Node3D,geom:Mesh,p:Vector3,tex:Texture2D,color:String):
 var m=MeshInstance3D.new()
 parent.add_child(m)
 m.mesh=geom
 m.position=p
 m.material_override=_finish(tex,color)
func _finish(tex:Texture2D,color:String)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.albedo_color=Color(color)
 m.roughness=.82
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 return m
