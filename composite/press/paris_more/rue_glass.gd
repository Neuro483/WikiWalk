extends Node3D
## A Paris motion-glass mounted on two matched scenic lecterns, not on the viewer.
## The two fixed mounts bridge the original lab→Paris hard cut.
var hinge:Node3D
var housing:Node3D
var lamp:OmniLight3D
var film:ShaderMaterial
var is_departure:bool
var film_size:Vector2

func setup(room:Node3D,lab:bool)->void:
 name="RueProjectionLectern"
 room.add_child(self)
 is_departure=lab
 position=Vector3(.32,4.14,-7.76) if lab else Vector3(-1.28,.47,2.38)
 rotation.y=-.078 if lab else -.41
 film_size=Vector2(2.42,1.815) if lab else Vector2(2.42,1.815)
 var w:=film_size.x
 var h:=film_size.y
 var wood:=preload("res://art/surface914/wood.jpg")
 var pale:=preload("res://press/paris1627/limestone.jpg")
 var height:=position.y-.04
 for fl in [-1.,1.]:
  stick(room,Vector3(fl*(w*.43),-.5*height,-.16),Vector3(.15,height,.20),"5e4440",wood)
  stick(room,Vector3(fl*(w*.43),-height,-.33),Vector3(.43,.11,.80),"75605d",wood)
  stick(room,Vector3(fl*(w*.43),-.068,-.16),Vector3(.27,.18,.35),"a9916c",pale)
  if lab:
   var brace:=stick(room,Vector3(fl*(w*.43),-.5*height,-.95),Vector3(.13,height*1.10,.14),"69504b",wood)
   brace.rotation.x=.39
 stick(room,Vector3(0.,-.13,-.161),Vector3(w+.20,.16,.28),"664e46",wood)
 hinge=Node3D.new()
 add_child(hinge)
 housing=Node3D.new()
 hinge.add_child(housing)
 stick(room,Vector3(0.,h*.5,-.085),Vector3(w+.18,h+.17,.128),"303338",wood,housing)
 for fl in [-1.,1.]:
  stick(room,Vector3(fl*(w+.07)*.5,h*.5,.014),Vector3(.089,h+.16,.112),"76604e",wood,housing)
  stick(room,Vector3(0.,h*.5+fl*(h+.055)*.5,.014),Vector3(w+.13,.088,.11),"886e57",wood,housing)
 for fl in [-1.,1.]:
  stick(room,Vector3(fl*.54,h*.43,-.159),Vector3(.12,h*.76,.062),"654d42",wood,housing)
 var m:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=film_size
 m.mesh=q
 m.position=Vector3(0.,h*.5,.034)
 film=ShaderMaterial.new()
 film.shader=preload("res://press/paris_more/rue.glass.gdshader")
 film.set_shader_parameter("reel",preload("res://art/rue.jpg"))
 m.material_override=film
 housing.add_child(m)
 lamp=OmniLight3D.new()
 housing.add_child(lamp)
 lamp.position=Vector3(.02,h*.45,.41)
 lamp.light_color=Color("f7c596")
 lamp.omni_range=1.39
 sample(528.66 if lab else 530.36)

func stick(room:Node3D,p:Vector3,s:Vector3,t:String,tex:Texture2D,where:Node3D=self)->MeshInstance3D:
 var mesh:MeshInstance3D=room.part(where,p,s,t)
 mesh.material_override.albedo_texture=tex
 return mesh

func sample(t:float)->void:
 # Unfold the screen on the outgoing end of the lab route; fold it into
 # its display box before the lift leaves the rooftop, no animated alpha.
 var open:=smoothstep(527.79,529.02,t) if is_departure else (1.-smoothstep(531.15,532.48,t))
 hinge.rotation.x=lerpf(-1.56,0.,open)
 film.set_shader_parameter("frame_i",float(clampi(floori((t-528.66)*8.),0,24)))
 lamp.light_energy=.34*open
