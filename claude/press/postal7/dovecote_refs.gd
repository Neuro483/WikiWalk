extends Node3D
var pig:MeshInstance3D
var camera_bird:Node3D
var holder:Node3D
func install(w:Node3D):
 name="DovecoteRefs"
 w.add_child(self)
 var decor=w.get_node("Decor")
 # Original Rovio image peeks above a real wooden crate, not a second HUD.
 var crate:Node3D=decor.cast("Crate_Wooden",Vector3(-1.83,.012,-.29),.72,-.09)
 crate.reparent(self)
 var top_crate:Node3D=decor.cast("Crate_Wooden",Vector3(-1.83,.72,-.29),.43,-.14)
 top_crate.reparent(self)
 pig=picture(w,preload("res://press/postal7/rovio-pig.png"),Vector3(-1.83,.33,-.60),Vector2(.543,.534),true)
 pig.rotation.y=.27
 pig.hide()
 holder=Node3D.new()
 add_child(holder)
 holder.position=Vector3(-1.13,1.411,-.742)
 holder.rotation.y=.33
 holder.rotation.x=-.14
 var backing=w.part(holder,Vector3(0.,-.015,-.017),Vector3(.58,.407,.035),"765246")
 backing.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 w.part(holder,Vector3(0.,-.18,.014),Vector3(.57,.034,.054),"675341")
 var shot=picture(w,preload("res://press/postal7/sunrise-pigeon.jpg"),Vector3.ZERO,Vector2(.544,.335))
 shot.reparent(holder,false)
 shot.position.z=.006
 var clip:MeshInstance3D=w.part(holder,Vector3(0.,.171,.015),Vector3(.11,.04,.038),"ae9576")
 clip.material_override.albedo_texture=preload("res://press/patina.png")
 # A second, smaller already licensed 3D bird, separated from the hero
 # bird; its accessory is custom prop geometry, not an asserted brand.
 var stool:Node3D=decor.cast("Stool",Vector3(1.81,.008,-.25),.82,.15)
 stool.reparent(self)
 camera_bird=decor.cast("Pigeon",Vector3(1.81,.83,-.25),.410,.90,"CharacterArmature|Idle")
 camera_bird.reparent(self)
 var harness=Node3D.new()
 add_child(harness)
 harness.position=Vector3(1.89,1.002,-.04)
 harness.rotation.y=.57
 w.part(harness,Vector3.ZERO,Vector3(.215,.12,.157),"372925")
 var case=w.part(harness,Vector3(0.,.012,.045),Vector3(.197,.155,.091),"806c67")
 case.material_override.albedo_texture=preload("res://press/bakelite.png")
 round_case(harness,Vector3(.045,.018,.12),.050,.093,Color("28232b"))
 round_case(harness,Vector3(.045,.018,.170),.034,.009,Color("93b7bc"))
 w.part(harness,Vector3(-.06,.045,.099),Vector3(.043,.029,.012),"ad9980")
func picture(w:Node3D,tex:Texture2D,p:Vector3,d:Vector2,alpha:=false)->MeshInstance3D:
 var face:MeshInstance3D=w.picture(tex,p,d)
 face.reparent(self)
 var m:StandardMaterial3D=face.material_override
 if alpha:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  m.alpha_scissor_threshold=.43
 m.albedo_color=Color("dfd3bf")
 return face
func round_case(parent:Node3D,p:Vector3,r:float,h:float,col:Color):
 var i=MeshInstance3D.new()
 var shape=CylinderMesh.new()
 shape.top_radius=r
 shape.bottom_radius=r
 shape.height=h
 shape.radial_segments=9
 i.mesh=shape
 i.material_override=StandardMaterial3D.new()
 i.material_override.albedo_color=col
 parent.add_child(i)
 i.position=p
 i.rotation.x=PI/2.
func seek(t:float):
 var peek=smoothstep(376.9,377.65,t)*(1.-smoothstep(379.6,380.4,t))
 pig.visible=peek>.01
 pig.position.y=.72+.68*peek
 pig.rotation.z=-.12*(1.-peek)+.047*sin((t-376.)*4.)
