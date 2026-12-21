extends Node3D
const PATENT=preload("res://art/references916/neubronner-de204721.jpg")
const PRINT=preload("res://art/references916/kronberg-aerial.jpg")
const MICHEL=preload("res://art/Patent.png")
var tray:Node3D
var stamp:MeshInstance3D
var splash:Sprite3D
const CIRCLES=[preload("res://art/ready1405/dink/circl-01.png"),
 preload("res://art/ready1405/dink/circl-02.png"),
 preload("res://art/ready1405/dink/circl-03.png"),
 preload("res://art/ready1405/dink/circl-04.png"),
 preload("res://art/ready1405/dink/circl-05.png"),
 preload("res://art/ready1405/dink/circl-06.png")]
var grip:MeshInstance3D
var cards:Array[MeshInstance3D]=[]
func block(parent:Node3D,p:Vector3,s:Vector3,c:String,wood:bool=false)->MeshInstance3D:
 var mesh=BoxMesh.new()
 mesh.size=s
 var n=MeshInstance3D.new()
 n.mesh=mesh
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.88
 if wood:m.albedo_texture=preload("res://press/old_wood_floor.png")
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n
func card(tex:Texture2D,p:Vector3,size:Vector2):
 var n=block(tray,p,Vector3(size.x,size.y,.024),"a19682")
 var q=QuadMesh.new()
 q.size=size
 n.mesh=q
 n.material_override.albedo_color=Color("c4b8a2")
 n.material_override.albedo_texture=tex
 n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 cards.append(n)
func install(at:Vector3,along:Vector3):
 global_position=at
 look_at(at+Vector3(along.x,0,along.z),Vector3.UP)
 block(self,Vector3(0,.91,0),Vector3(1.33,.11,.73),"796253",true)
 block(self,Vector3(0,.64,-.24),Vector3(1.05,.48,.15),"554050",true)
 for x in [-.42,.42]:
  block(self,Vector3(x,.47,-.25),Vector3(.09,.76,.14),"5a473e",true)
 tray=Node3D.new()
 add_child(tray)
 tray.position=Vector3(0,1.22,.17)
 tray.rotation.x=-.26
 block(tray,Vector3(0,0,-.055),Vector3(.94,.56,.046),"776156",true)
 card(PATENT,Vector3(-.21,0,0),Vector2(.36,.46))
 card(MICHEL,Vector3(.22,.02,.004),Vector2(.34,.44))
 card(PRINT,Vector3(.20,-.20,.029),Vector2(.43,.285))
 stamp=block(tray,Vector3(-.24,.30,.045),Vector3(.21,.105,.055),"823938")
 block(tray,Vector3(-.44,.095,.07),Vector3(.038,.63,.055),"554450")
 block(tray,Vector3(-.34,.40,.07),Vector3(.23,.051,.056),"554450")
 grip=block(stamp,Vector3(0,.17,.026),Vector3(.039,.34,.037),"37231b")
 splash=Sprite3D.new()
 splash.pixel_size=.0037
 splash.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 splash.shaded=false
 tray.add_child(splash)
 splash.position=Vector3(-.219,-.051,.045)
 splash.hide()
 var lamp=OmniLight3D.new()
 add_child(lamp)
 lamp.position=Vector3(.25,1.64,.42)
 lamp.light_color=Color("f7c58d")
 lamp.light_energy=1.6
 lamp.omni_range=2.7
func sample(t:float, eye:Vector3):
 show()
 var feed=smoothstep(466.26,467.17,t)
 var returned=smoothstep(468.16,468.69,t)
 tray.position.z=-.42+.59*feed-.22*returned
 var world_sight=to_local(eye)-tray.position
 tray.rotation.y=atan2(world_sight.x,world_sight.z)
 tray.rotation.x=clampf(-atan2(world_sight.y,Vector2(world_sight.x,world_sight.z).length()),-.55,.40)
 stamp.position.y=.30-.24*(smoothstep(467.25,467.63,t)-smoothstep(467.68,468.08,t))
 splash.visible=t>=467.62 and t<468.02
 if splash.visible:splash.texture=CIRCLES[mini(5,int((t-467.62)*15.))]
 var proof=smoothstep(468.69,470.0,t)
 cards[2].visible=proof>.001
 cards[2].position.y=-.28+.32*proof
