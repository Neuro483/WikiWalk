extends Node3D
## Same timber aperture on either side of the change of sets.
const CUT=231.95
func install(parent:Node3D,p:Vector3):
 name="GalleryThreshold812"
 parent.add_child(self)
 position=p
 var oak=StandardMaterial3D.new()
 oak.albedo_color=Color("735143")
 oak.albedo_texture=preload("res://art/surface914/wood.jpg")
 oak.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 oak.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var lit=oak.duplicate()
 lit.albedo_color=Color("ad8768")
 for s in [-1,1]:
  board(Vector3(1.02*s,0,0),Vector3(.32,3.8,.47),oak)
  board(Vector3(.859*s,0,.065),Vector3(.042,3.7,.50),lit)
  board(Vector3(0,1.77*s,0),Vector3(2.31,.27,.46),oak)
 for s in [-1,1]:
  board(Vector3(1.02*s,.84,.259),Vector3(.19,.084,.023),lit)
func board(p:Vector3,dim:Vector3,mat:StandardMaterial3D):
 var mesh=BoxMesh.new()
 mesh.size=dim
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=mat
 add_child(n)
 n.position=p
static func arrival(cam:Node,parent:Node3D,t:float,pos:Vector3,aim:Vector3):
 var rig=parent.get_node_or_null("GalleryThreshold812")
 if not rig:
  rig=load("res://press/gallery_threshold812.gd").new()
  rig.install(parent,Vector3(0.,7.53,7.63))
 rig.show()
 var f:=smoothstep(CUT,234.25,t)
 var p:=Vector3(0.,7.65,8.48-2.25*f)
 cam.frame(p.lerp(pos,f),Vector3(0.,7.58,2.0).lerp(aim,f),lerpf(64.,cam.eye.fov,f),0.)
