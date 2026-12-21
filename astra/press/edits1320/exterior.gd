extends Node3D
## One street station, installed once. Explicit seekable transforms allow
## the same courier and lamplit window in the approach and the return.
const ROOT:=Vector3(-1.48,4.0,12.77)
const SURF=preload("res://art/surface914/surfaces.gd")
const PHOTO=preload("res://art/references916/neubronner-dovecote.jpg")
var worker:Node3D
var kit:Node3D
var player:AnimationPlayer
var envelope:Node3D
var hatch:Node3D
var window_glass:StandardMaterial3D
var light:OmniLight3D
func mat(c:String,k:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.92
 SURF.apply(m,k,.86,true)
 return m
func box(node:Node3D,p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var q:=MeshInstance3D.new()
 var b:=BoxMesh.new()
 b.size=s
 q.mesh=b
 q.material_override=m
 node.add_child(q)
 q.position=p
 return q
func mount(stage:Node3D)->void:
 name="EditorialLane1320"
 stage.add_child(self)
 position=ROOT
 rotation.y=PI*.46
 var plaster:=mat("74636c","plaster")
 var brick:=mat("765a51","brick")
 var wood:=mat("614944","wood")
 var brass:=mat("a18a69","metal")
 var paper:=mat("e4ccb2","plaster")
 # A modest shop bay beside, not across, the existing paving.
 for s in [-1.,1.]:
  box(self,Vector3(s*.82,1.,-.66),Vector3(.32,2.0,.22),brick)
  box(self,Vector3(s*.87,1.31,-.99),Vector3(.22,2.61,.71),plaster)
 box(self,Vector3(0,2.12,-.66),Vector3(1.95,.32,.28),wood)
 box(self,Vector3(0,2.45,-.76),Vector3(2.42,.51,.51),plaster)
 box(self,Vector3(0,.044,-.52),Vector3(1.96,.14,1.13),brick)
 box(self,Vector3(0,1.02,-1.34),Vector3(1.66,2.,.18),brick)
 hatch=Node3D.new()
 add_child(hatch)
 hatch.position=Vector3(-.69,.99,-.67)
 box(hatch,Vector3(.47,0,0),Vector3(.98,1.87,.11),wood)
 for y in [-.42,.53]:
  box(hatch,Vector3(.45,y,.066),Vector3(.88,.07,.07),brass)
 box(hatch,Vector3(.82,.05,.083),Vector3(.085,.062,.07),brass)
 box(self,Vector3(.51,1.22,-.54),Vector3(.50,.60,.09),wood)
 window_glass=mat("cf9969","plaster")
 window_glass.emission_enabled=true
 window_glass.emission=Color("f6c887")
 box(self,Vector3(.51,1.22,-.482),Vector3(.41,.49,.032),window_glass)
 for x in [.42,.59]:
  box(self,Vector3(x,1.22,-.435),Vector3(.026,.54,.041),brass)
 box(self,Vector3(.51,1.22,-.427),Vector3(.46,.036,.023),brass)
 light=OmniLight3D.new()
 add_child(light)
 light.position=Vector3(.68,1.47,-.09)
 light.omni_range=2.61
 light.light_color=Color("f2b87d")
 light.shadow_enabled=false
 var ledge:=Vector3(1.30,.64,.18)
 box(self,ledge,Vector3(.54,.066,.30),wood)
 box(self,ledge+Vector3(-.18,-.34,-.037),Vector3(.065,.64,.086),brass)
 box(self,ledge+Vector3(.18,-.34,-.037),Vector3(.065,.64,.086),brass)
 envelope=Node3D.new()
 add_child(envelope)
 box(envelope,Vector3.ZERO,Vector3(.43,.303,.019),paper)
 var picture:=MeshInstance3D.new()
 var mesh:=QuadMesh.new()
 mesh.size=Vector2(.404,.278)
 picture.mesh=mesh
 var printed:=StandardMaterial3D.new()
 printed.albedo_texture=PHOTO
 printed.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 picture.material_override=printed
 envelope.add_child(picture)
 picture.position.z=.013
 var cite:=Label3D.new()
 envelope.add_child(cite)
 cite.text="[1]"
 cite.font_size=42
 cite.pixel_size=.0033
 cite.outline_size=0
 cite.modulate=Color("584440")
 cite.position=Vector3(.125,-.070,-.012)
 cite.rotation.y=PI
 kit=preload("res://studio.gd").new()
 add_child(kit)
 worker=kit.cast("worker",Vector3.ZERO,1.72,0.,"walk")
 var a:=worker.find_children("*","AnimationPlayer",true,false)
 if not a.is_empty():player=a[0] as AnimationPlayer
 sample(888.01)
func sample(t:float)->void:
 var return_stage:=t>=944.77
 var approach:=smoothstep(888.12,890.26,t)
 var door_walk:=smoothstep(890.29,892.48,t)
 var return_walk:=smoothstep(944.77,947.28,t)
 var carry_from:=Vector3(1.63,.023,1.64)
 var take_at:=Vector3(1.39,.023,.34)
 var go_inside:=Vector3(-.34,.023,-1.12)
 worker.position=carry_from.lerp(take_at,approach).lerp(go_inside,door_walk)
 if return_stage:worker.position=go_inside.lerp(Vector3(1.05,.023,.14),return_walk)
 worker.rotation.y=lerp_angle(PI,-2.14,door_walk)
 if return_stage:worker.rotation.y=.56
 if player:
  var clip:="walk" if (approach>.02 and door_walk<.999 and not return_stage) or (return_stage and return_walk<.999) else "idle"
  if player.has_animation(clip):
   if player.assigned_animation!=clip:player.play(clip)
   var distance:=lerpf(0.,1.38,approach)+2.21*door_walk if not return_stage else 2.06*return_walk
   player.seek(fposmod(distance*.77,player.get_animation(clip).length),true)
 var lift:=smoothstep(889.99,890.40,t)
 var gust:=smoothstep(888.62,889.13,t)*(1.-smoothstep(889.66,890.00,t))
 envelope.position=Vector3(1.30,.672,.18).lerp(worker.position+Vector3(-.18,1.05,.22),lift)
 envelope.rotation=Vector3(-1.48+gust*1.14+.11*sin(t*16.)*gust,-PI*.24+gust*2.9,.05*gust)
 if return_stage:
  envelope.position=Vector3(.54,1.41,-.398)
  envelope.rotation=Vector3.ZERO
 var opening:=smoothstep(890.90,891.62,t)*(1.-smoothstep(892.4,893.0,t))
 if return_stage:opening=1.-smoothstep(946.14,947.58,t)
 hatch.rotation.y=.98*opening
 var on:=.37 if not return_stage else 1.
 window_glass.emission_energy_multiplier=on
 light.light_energy=.34+on*.68
