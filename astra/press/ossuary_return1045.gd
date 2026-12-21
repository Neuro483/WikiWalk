extends RefCounted
## Rear utility access shared by the archive and the ossuary.
## It is a real bent space, not a bright plaque or a new editorial shot.
const LIMESTONE=preload("res://art/surface914/stone.jpg")
const WORN=preload("res://press/rock_wall_02.png")
const IRON=preload("res://art/surface914/metal.jpg")
const PAVING=preload("res://art/paving.jpg")

static func material(tex:Texture2D,c:String,scale_:float)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.albedo_color=Color(c)
 m.uv1_triplanar=true
 m.uv1_world_triplanar=true
 m.uv1_scale=Vector3.ONE*scale_
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.91
 return m

static func block(p:Node3D,at:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var box:=BoxMesh.new()
 box.size=s
 var n:=MeshInstance3D.new()
 n.mesh=box
 n.material_override=m
 p.add_child(n)
 n.position=at
 return n

static func mount(room:Node3D) -> void:
 var n:=Node3D.new()
 n.name="OssuaryRearServiceReturn"
 room.add_child(n)
 # Companion passage beyond the rear opening (+Z), not the active
 # service door in the opposite direction. A genuine floor and collision
 # continue under the arch but the locked grille bounds the playable side.
 var old:=material(WORN,"918377",.81)
 var patch:=material(LIMESTONE,"797c75",.80)
 var floor:=material(PAVING,"77736c",1.20)
 var soot:=material(WORN,"5b5350",.84)
 var iron:=material(IRON,"6e625d",1.37)
 var rust:=material(IRON,"6d5041",1.28)
 block(n,Vector3(0.,-.18,15.10),Vector3(3.21,.36,5.86),floor)
 room.solid(0.,-.28,15.14,3.21,.56,5.88,"")
 block(n,Vector3(-1.64,1.63,15.10),Vector3(.32,3.26,5.87),old)
 block(n,Vector3(1.64,1.63,13.91),Vector3(.32,3.26,3.49),soot)
 room.solid(-1.64,1.64,15.20,.32,3.27,5.96,"")
 room.solid(1.64,1.64,15.20,.32,3.27,5.96,"")
 block(n,Vector3(.016,3.24,15.16),Vector3(3.45,.26,6.12),soot)
 room.solid(0.,3.24,15.16,3.45,.26,6.12,"")
 # Angled old end wall makes the eye follow the only shallow turn.
 # Concealed backing closes the +Z side and the top of the bend. The
 # opening reveals another arm of rock, not a slit onto the default sky.
 block(n,Vector3(0.,1.61,18.13),Vector3(3.66,3.28,.34),soot)
 block(n,Vector3(0.,3.12,17.74),Vector3(3.54,.48,1.09),soot)
 block(n,Vector3(-1.08,1.32,17.85),Vector3(.68,2.66,.29),soot)
 for s in [-1,1]:
  for j in 5:
   block(n,Vector3(s*(1.27+.016*sin(j*2.7)),.18+j*.39,12.41),Vector3(.27,.383,.61),old if (j+s)%3 else patch)
 for i in 11:
  var a:float=(float(i)+.5)*PI/11.
  var rib:=block(n,Vector3(1.25*cos(a),1.99+1.23*sin(a),12.43),Vector3(.278,.346,.68),old if i%4>0 else patch)
  rib.rotation.z=a+PI/2.
 # The grille ends at the jambs and casts patterned shadows onto the
 # next recess. There is no luminous card at the end of the passage.
 for s in [-1,1]:
  block(n,Vector3(s*1.14,1.13,14.24),Vector3(.095,2.26,.092),iron)
  block(n,Vector3(s*1.17,.085,14.25),Vector3(.17,.18,.18),rust)
 for i in 10:
  var x:float=(float(i)-4.5)*.223
  block(n,Vector3(x,1.18,14.26),Vector3(.031,2.26,.046),iron if i%3 else rust)
 for y in [.18,1.09,2.28]:
  block(n,Vector3(0.,y,14.26),Vector3(2.38,.064,.071),iron)
 block(n,Vector3(0.,2.46,14.29),Vector3(2.40,.26,.23),patch)
 room.solid(0.,1.24,14.26,2.41,2.48,.10,"")
 var fixture:=Node3D.new()
 n.add_child(fixture)
 fixture.position=Vector3(-1.22,2.13,16.40)
 box_fixture(fixture,iron)
 var warm:OmniLight3D=room.light(fixture.position+Vector3(.12,-.07,-.12),"e0ae79",.71,2.55)
 warm.omni_attenuation=1.27
 var cool:=SpotLight3D.new()
 n.add_child(cool)
 cool.position=Vector3(-.84,2.73,17.30)
 cool.look_at(Vector3(-.05,.51,14.77),Vector3.UP)
 cool.light_color=Color("91aeb4")
 cool.light_energy=.78
 cool.spot_angle=34.
 cool.spot_range=4.62
 cool.spot_attenuation=1.14
 var branch:=preload("res://press/ossuary_reach.gd").new()
 branch.build(n,room)

static func box_fixture(parent:Node3D,iron:StandardMaterial3D) -> void:
 var light:=StandardMaterial3D.new()
 light.albedo_color=Color("b38a60")
 light.emission_enabled=true
 light.emission=Color("c29161")
 light.emission_energy_multiplier=.70
 block(parent,Vector3(0.,.161,0.),Vector3(.235,.051,.19),iron)
 block(parent,Vector3(0.,-.159,0.),Vector3(.235,.049,.19),iron)
 block(parent,Vector3(0.,0.,0.),Vector3(.169,.281,.132),light)
 for x in [-.10,.10]:
  block(parent,Vector3(x,0.,-.073),Vector3(.028,.29,.031),iron)
