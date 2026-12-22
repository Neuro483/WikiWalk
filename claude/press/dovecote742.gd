extends Node3D
## An outdoor landing board whose surface stays at the bird's existing foot height.
var panel:Node3D
var latch:MeshInstance3D
var warmth:OmniLight3D
var room:Node3D
var wood:StandardMaterial3D
var end_grain:StandardMaterial3D
var metal:StandardMaterial3D
func setup(w:Node3D):
 room=w
 name="Dovecote742"
 room.add_child(self)
 wood=surface("766a5e",preload("res://press/plank_flooring_04.png"))
 end_grain=surface("665a50",preload("res://press/old_wood_floor.png"))
 metal=surface("66594a",preload("res://press/patina.png"))
 sheltered_yard()
 if room.level==8:preload("res://press/pharmacy_return1116.gd").new().assemble(self)
 # Parallel boards and lower shelf have thickness without replacing the
 # original support hull or the animated route used by the bird's feet.
 for i in 8:
  var x:float=(i-3.5)*.371
  box(self,Vector3(x,1.173,0),Vector3(.366,.097,1.94),wood)
  if i not in [3,4]:
   for z in [-.83,.83]:
    box(self,Vector3(x,1.224,z),Vector3(.023,.007,.023),metal)
 for x in [-1.25,1.25]:
  for z in [-.82,.82]:
   box(self,Vector3(x,.575,z),Vector3(.14,1.15,.14),end_grain)
   box(self,Vector3(x,.072,z),Vector3(.158,.108,.16),metal)
  box(self,Vector3(x,.37,0),Vector3(.12,.10,1.72),end_grain)
 for z in [-.79,.79]:
  box(self,Vector3(0,1.06,z),Vector3(2.56,.19,.096),end_grain)
  box(self,Vector3(0,.37,z),Vector3(2.55,.092,.078),end_grain)
 # A small dovecote fitted at the far end, out of the principal landing.
 var h:=Vector3(1.05,1.22,-.62)
 box(self,h+Vector3(0,.19,-.23),Vector3(.74,.37,.075),end_grain)
 for side in [-1,1]:
  box(self,h+Vector3(side*.337,.19,0),Vector3(.065,.38,.50),wood)
 var awning:=box(self,h+Vector3(0,.442,.00),Vector3(.82,.058,.61),wood)
 awning.rotation.x=.12
 box(self,h+Vector3(0,.018,.021),Vector3(.785,.062,.61),wood)
 panel=Node3D.new()
 add_child(panel)
 panel.position=h+Vector3(0,.03,.225)
 for i in 5:
  box(panel,Vector3((i-2)*.123,.164,0),Vector3(.118,.327,.029),wood)
 box(panel,Vector3(0,.077,.022),Vector3(.651,.034,.027),metal)
 latch=box(panel,Vector3(.19,.254,.027),Vector3(.076,.036,.027),metal)
 warmth=room.light(h+Vector3(.03,.52,.45),"f6c491",0.,1.62)
 warmth.omni_attenuation=1.46

func seek(t:float):
 # A spring door responds when the bird loops past the landing, then
 # comes to rest. Avoid continuous looping background motion.
 var open:=smoothstep(366.7,368.05,t)
 var returned:=smoothstep(378.60,379.2,t)
 var swing:=open-returned
 panel.rotation.x=1.45*swing+.07*sin((t-378.65)*23.)*returned*(1.-smoothstep(379.17,379.48,t))
 warmth.light_energy=.17+.39*swing

func surface(c:String,tex:Texture2D)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.91
 return m
func box(parent:Node3D,p:Vector3,s:Vector3,m:StandardMaterial3D)->MeshInstance3D:
 var b=BoxMesh.new()
 b.size=s
 var n=MeshInstance3D.new()
 n.mesh=b
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n

func frame_bird(cam:Node,t:float):
 # From threshold, step up to inspection distance. Follow the actual
 # actor on her loop, not an empty tabletop between movements.
 var approach:=smoothstep(361.05,364.72,t)
 var launch:=smoothstep(366.31,368.15,t)
 var return_to_perch:=smoothstep(370.10,371.49,t)
 var orbit:=smoothstep(372.18,379.40,t)
 var departure:=smoothstep(380.1,383.33,t)
 var previous:Vector3=cam.eye.position
 var source_aim:Vector3=previous-cam.eye.global_basis.z*4.8
 var p:=Vector3(-.84,1.81,3.54).lerp(Vector3(-.63,2.01,3.19),launch-return_to_perch)
 p=p.lerp(Vector3(1.13,1.67,3.57),orbit)
 var target:Vector3=room.messenger.position+Vector3(0.,.20,-.26)
 target=target.lerp(Vector3(0.,1.59,-.44),departure)
 p=p.lerp(Vector3(.21,1.68,3.55),departure)
 var f:=lerpf(50.,61.,launch-return_to_perch)+departure*2.7
 cam.frame(previous.lerp(p,approach),source_aim.lerp(target,approach),lerpf(cam.eye.fov,f,approach),0.)

func sheltered_yard() -> void:
 # A drained, swept stone apron belongs to the coop; the countryside starts
 # beyond its reclaimed curb. Keep the existing table/crossing hulls.
 var apron:=surface("969380",preload("res://art/paving.jpg"))
 apron.uv1_scale=Vector3(3.2,3.8,1.)
 var curbs:=surface("81796b",preload("res://press/rock_wall_02.png"))
 var drain:=surface("514d47",preload("res://press/patina.png"))
 box(self,Vector3(0,.026,-2.14),Vector3(10.24,.014,14.4),apron)
 for side in [-1,1]:
  for i in 12:
   var z:float=-8.68+i*1.17
   var edge:=box(self,Vector3(side*5.16,.037,z),Vector3(.228,.060,1.145),curbs)
   edge.rotation.y=.013*sin(i*7.+side)
 # Staggered joints run from the shelter downhill to its iron drain.
 for i in 6:
  box(self,Vector3(-3.17,.040,-5.56+i*1.25),Vector3(.226,.023,1.23),drain)
 for i in 14:
  box(self,Vector3(-3.17,.055,-1.23+i*.039),Vector3(.20,.018,.017),metal)
 var root:=Node3D.new()
 root.name="ServiceLeanTo"
 add_child(root)
 root.position=Vector3(-4.22,0,-4.28)
 root.rotation.y=.19
 var hull:=StaticBody3D.new()
 hull.name="ShelterHull"
 root.add_child(hull)
 var slate:=surface("594c47",preload("res://art/surface914/roof.jpg"))
 var cut_stone:=surface("867465",preload("res://press/rock_wall_02.png"))
 var niche:=surface("342f2b",preload("res://press/old_wood_floor.png"))
 var threshold:=box(root,Vector3(0,.088,.05),Vector3(2.84,.177,1.34),cut_stone)
 threshold.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 yard_collision(hull,threshold)
 # Side returns and four recessed nesting boxes make one constructed shelter.
 yard_collision(hull,box(root,Vector3(0,.89,-.51),Vector3(2.81,1.56,.16),end_grain))
 for x in [-1.34,1.34]:
  yard_collision(hull,box(root,Vector3(x,.91,-.054),Vector3(.132,1.50,.97),end_grain))
  box(root,Vector3(x,.214,.43),Vector3(.186,.210,.217),cut_stone)
  yard_collision(hull,box(root,Vector3(x,1.09,.49),Vector3(.146,1.84,.145),wood))
  var brace:=box(root,Vector3(x,1.60,.246),Vector3(.08,.62,.082),wood)
  brace.rotation.x=-.64
 for col in 4:
  var cx:float=(col-1.5)*.64
  box(root,Vector3(cx,.91,-.318),Vector3(.554,.64,.08),niche)
  box(root,Vector3(cx,.602,.055),Vector3(.586,.051,.716),wood)
  box(root,Vector3(cx-.298,.922,-.087),Vector3(.064,.63,.54),wood)
  box(root,Vector3(cx,.918,.376),Vector3(.569,.048,.045),wood)
 box(root,Vector3(0,1.25,.04),Vector3(2.72,.078,.953),wood)
 box(root,Vector3(0,1.796,.455),Vector3(2.903,.113,.124),wood)
 var awning:=box(root,Vector3(0,1.94,.075),Vector3(3.10,.110,1.51),slate)
 awning.rotation.x=.225
 yard_collision(hull,awning)
 for row in 4:
  var d:float=-.49+row*.337
  var fascia:=box(root,Vector3(0,2.01-.227*d,d),Vector3(3.11,.048,.225),slate)
  fascia.rotation.x=.225
 var lamp:OmniLight3D=room.light(root.position+Vector3(.55,1.38,.69),"ffd3a6",.48,2.08)
 lamp.omni_attenuation=1.60
 # An off-axis cool bounce breaks the flat midday texture without replacing
 # the existing hero, clock and hatch lights or shifting exposure for the world.
 var bounce:OmniLight3D=room.light(Vector3(-3.85,3.38,-1.70),"9bbdef",1.01,5.25)
 bounce.omni_attenuation=1.54

func yard_collision(hull:StaticBody3D,part:MeshInstance3D) -> void:
 var collider:=CollisionShape3D.new()
 var profile:=BoxShape3D.new()
 profile.size=(part.mesh as BoxMesh).size
 collider.shape=profile
 collider.transform=part.transform
 hull.add_child(collider)
