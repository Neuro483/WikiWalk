extends Node3D
## Service cloister belongs to the first exhibition only. Its structures
## stand behind the camera route and out of the retracting photograph wall.
const STONE=preload("res://art/paving.jpg")
const TIMBER=preload("res://press/plank_flooring_04.png")
const MASONRY=preload("res://press/rock_wall_02.png")
var world
var kit:Node3D
var deck:StandardMaterial3D
var joints:StandardMaterial3D
var foundation:StandardMaterial3D
func block(at:Vector3,s:Vector3,col:StandardMaterial3D)->MeshInstance3D:
 var box:=BoxMesh.new()
 box.size=s
 var item:=MeshInstance3D.new()
 item.mesh=box
 item.material_override=col
 add_child(item)
 item.position=at
 return item
func texture(tex:Texture2D,color:String,density:float)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 m.albedo_texture=tex
 m.roughness=.91
 m.uv1_triplanar=true
 m.uv1_world_triplanar=true
 m.uv1_scale=Vector3.ONE*density
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 return m
func install(w) -> void:
 world=w
 name="MountServiceCloister1041"
 kit=preload("res://scenery.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 deck=texture(STONE,"a29a8d",.93)
 joints=texture(TIMBER,"81726c",1.33)
 foundation=texture(MASONRY,"928883",.85)
 # Paved returns hide the straight cut-off of the old ruled floor at
 # oblique angles. The paper-blue ground remains in the exhibit itself.
 block(Vector3(0.,-.13,12.65),Vector3(24.,.25,10.05),deck)
 block(Vector3(0.,.042,7.27),Vector3(14.98,.103,2.16),deck)
 block(Vector3(0.,.007,5.08),Vector3(13.71,.054,4.72),deck)
 var edging:=texture(MASONRY,"8d8174",1.14)
 for i in 12:
  var x:float=(float(i)-5.5)*1.12
  var j:=block(Vector3(x,.027,2.68),Vector3(1.09,.055,.244),edging)
  j.rotation.y=.019*sin(float(i)*2.1)
 block(Vector3(.43,.58,17.92),Vector3(5.55,1.18,.44),foundation)
 block(Vector3(.43,1.16,17.91),Vector3(5.57,.14,.56),edging)

 for s in [-1,1]:
  block(Vector3(s*7.26,.04,4.84),Vector3(2.76,.103,8.52),deck)
  block(Vector3(s*8.46,-.07,5.63),Vector3(3.21,.16,9.3),deck)
  for j in 3:
   var z:float=1.28+j*2.88
   if j!=1:bay(Vector3(s*8.0,0.,z),-s*PI/2.,false)
   else:bay(Vector3(s*8.15,0.,z),-s*PI/2.,true)
  for z in [-1.58,-4.40,-7.22,-10.04]:
   bay(Vector3(s*8.15,0.,z),-s*PI/2.,z==-7.22)
  block(Vector3(s*8.61,-.08,-5.27),Vector3(4.54,.18,12.7),deck)
  kit.cast("TwistedTree_3",Vector3(s*11.05,-.35,-3.86),7.1,s*.63)
  kit.cast("CommonTree_1",Vector3(s*11.73,-.22,-8.70),7.7,s*.72)
  bay(Vector3(s*4.68,0.,8.77),PI,false)
  bay(Vector3(s*7.47,0.,8.77),PI,false)
  kit.cast("CommonTree_1",Vector3(s*11.52,-.54,8.68),6.30,.55*s)
  kit.cast("TwistedTree_3",Vector3(s*7.35,-.35,14.9),7.25,-.6*s)
  kit.cast("CommonTree_1",Vector3(s*4.73,-.26,16.9),5.87,s*1.1)
  kit.cast("Bush_Common_Flowers",Vector3(s*3.48,.02,11.92),1.37,s*.23)
  kit.cast("Bush_Common_Flowers",Vector3(s*11.38,-.16,11.18),2.77,s*.72)
 for s in [-1,1]:
  for x in [2.28,5.08,7.88]:
   bay(Vector3(s*x,0.,-13.75),0.,false)
 north_exit()
 kit.cast("TwistedTree_3",Vector3(-4.3,-.25,-17.07),7.80,.65)
 kit.cast("CommonTree_1",Vector3(5.52,-.30,-18.48),7.52,-1.1)
 block(Vector3(0.,-.17,-14.12),Vector3(23.,.28,6.17),deck)
 kit.cast("stone_archway",Vector3(0.,.026,9.15),4.45,PI)
 kit.cast("Wall_Arch",Vector3(0.,.01,16.18),4.13,PI)
 var light_pool:OmniLight3D=world.light(Vector3(-5.3,2.9,6.12),"f1ca9a",.62,3.8)
 light_pool.omni_attenuation=1.36
 var rim:OmniLight3D=world.light(Vector3(6.7,2.8,5.84),"b9c9e6",.39,3.6)
 rim.omni_attenuation=1.42

func bay(point:Vector3,yaw:float,open:bool):
 var frame:=Node3D.new()
 frame.position=point
 frame.rotation.y=yaw
 add_child(frame)
 var c:MeshInstance3D=block(Vector3(0,.15,0),Vector3(2.71,.30,.68),foundation)
 c.reparent(frame,false)
 var head:MeshInstance3D=block(Vector3(0,3.67,-.045),Vector3(2.85,.22,.71),joints)
 head.reparent(frame,false)
 for s in [-1,1]:
  var jamb:=block(Vector3(s*1.28,1.97,-.01),Vector3(.188,3.8,.58),foundation)
  jamb.reparent(frame,false)
 var wall:Node3D
 if open:
  wall=kit.fit("Wall_Arch",Vector3(0.,.24,-.11),Vector3(2.41,3.29,.34))
 else:
  wall=kit.fit("Wall_UnevenBrick_Window_Wide_Round",Vector3(0.,.29,-.10),Vector3(2.67,3.29,.43))
  var infill:Node3D=kit.fit("Window_Wide_Round1",Vector3(0.,.99,.052),Vector3(1.47,1.78,.42))
  infill.reparent(frame,false)
 wall.reparent(frame,false)
 var canopy:Node3D=kit.fit("Roof_RoundTiles_6x6",Vector3(0.,3.59,-.57),Vector3(2.94,1.08,1.70))
 canopy.reparent(frame,false)


func north_exit()->void:
 # Fill the central break in the repeated bays, not the viewer's frame.
 # The original Flag Up optional trigger remains at its authored point.
 var z:=-13.71
 var lintel:=texture(MASONRY,"8c7d72",1.24)
 var cap:=texture(TIMBER,"755955",1.13)
 var enamel:=texture(TIMBER,"30496b",1.60)
 var footing:=texture(STONE,"9b8e82",1.14)
 block(Vector3(0.,-.025,z),Vector3(1.86,.125,1.22),footing)
 for side in [-1,1]:
  block(Vector3(side*.854,1.34,z),Vector3(.228,2.68,.64),foundation)
  block(Vector3(side*.85,.17,z),Vector3(.269,.34,.75),footing)
  world.solid(side*.854,1.34,z,.216,2.68,.61,"")
 for j in 9:
  var angle:=PI*(float(j)+.5)/9.
  var voussoir:=block(Vector3(.835*cos(angle),2.57+.70*sin(angle),z),Vector3(.312,.215,.64),lintel)
  voussoir.rotation.z=angle-PI*.5
 var beam:=block(Vector3(0.,3.43,z),Vector3(1.89,.23,.72),cap)
 block(Vector3(0.,3.57,z-.09),Vector3(1.97,.085,.91),foundation)
 var plaque:=block(Vector3(0,3.407,z+.386),Vector3(.83,.176,.035),enamel)
 var mark:=Label3D.new()
 plaque.add_child(mark)
 mark.position.z=.024
 mark.font_size=42
 mark.pixel_size=.00245
 mark.outline_size=0
 mark.modulate=Color("f7eccb")
 mark.no_depth_test=false
 mark.text="Flags Up!"
