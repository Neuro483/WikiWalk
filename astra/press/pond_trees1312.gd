extends Node3D
# Original ring coordinates from build.py; only these exact baked profiles are masked.
const RING=[
 Vector3(26.1458,10.1612,-1.0000),
 Vector3(26.5668,13.9700,3.1821),
 Vector3(26.6070,10.1119,7.0187),
 Vector3(22.3509,15.3345,10.8730),
 Vector3(19.6835,11.4668,13.1562),
 Vector3(16.2344,11.4030,19.3257),
 Vector3(12.0252,10.7248,17.4129),
 Vector3(7.0000,11.7317,19.9830),
 Vector3(-15.6784,13.9782,-1.0000),
 Vector3(-15.3165,9.2965,-5.2493),
 Vector3(-9.7833,12.9190,-10.4832),
 Vector3(-9.8458,9.8863,-15.2558),
 Vector3(-6.0769,12.2563,-17.0217),
 Vector3(-1.8933,14.4435,-19.6908),
 Vector3(2.4218,11.4605,-22.5461),
 Vector3(7.0000,13.8461,-21.8912),
 Vector3(11.5663,12.1651,-21.9429),
 Vector3(16.3262,9.0824,-20.9239),
 Vector3(19.6780,9.5273,-16.3341),
 Vector3(21.2961,9.2524,-14.5308),
 Vector3(26.1882,10.1662,-8.9365),
 Vector3(26.7268,13.9442,-5.8087),
]
static func is_tree_point(v:Vector3,c:Vector3)->bool:
 var radius=Vector2(v.x-c.x,v.z-c.z).length()
 var y=v.y+5.
 if radius<.65 and y>=-.002 and y<=c.y+.002:return true
 for pair in [[c.y-3.,0.],[c.y,3.9],[c.y+4.,2.5],[c.y+6.,0.],[0.,.594],[.22,.594],[.39,.44],[.50,.3784],[c.y-.52,.3388],[c.y-.35,.5104],[c.y,.5104],[c.y,0.]]:
  if absf(y-pair[0])<.002 and absf(radius-pair[1])<.002:return true
 return false
static func without_ring(v:PackedVector3Array)->PackedVector3Array:
 for i in range(0,v.size(),3):
  var a=v[i]
  for c in RING:
   if absf(c.x-a.x)>4. or absf(c.z-a.z)>4. or not is_tree_point(a,c):continue
   if not is_tree_point(v[i+1],c) or not is_tree_point(v[i+2],c):continue
   v[i+1]=a
   v[i+2]=a
   break
 return v
func install(section:Node3D):
 section.add_child(self)
 name="PondCopse"
 if is_inside_tree():plant()
 else:tree_entered.connect(func():plant.call_deferred(),CONNECT_ONE_SHOT)
func plant():
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 # Group trees around open water and break up the perfectly even height line.
 for i in RING.size():
  if i in [3,6,9,13,16,19]:continue
  var c=RING[i]
  var tall=[11.6,15.2,12.7,9.7,13.8][i%5]
  var crown=kit.cast("TwistedTree_3" if i%4 in [1,2] else "CommonTree_1",Vector3(c.x,-5.12,c.z),tall,i*1.63)
  crown.scale.x*=.84+.16*sin(i*2.7)
  crown.scale.z*=1.08+.18*cos(i*2.1)
  for part in crown.find_children("*","MeshInstance3D",true,false):
   for j in part.mesh.get_surface_count():
    var source=part.get_active_material(j)
    if not source is StandardMaterial3D or not source.albedo_texture:continue
    var m=source.duplicate() as StandardMaterial3D
    m.emission_enabled=true
    m.emission_texture=source.albedo_texture
    m.emission=Color("acc291" if i%2 else "8fa198")
    m.emission_energy_multiplier=.45 if i%3==0 else .30
    m.albedo_color=Color("d4debd" if i%3==0 else "b4c6b8")
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    part.set_surface_override_material(j,m)
