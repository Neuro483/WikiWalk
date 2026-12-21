extends Node3D
## Imports the original Mojang Bedrock skeleton bone hierarchy, cubes and texture atlas.
const SOURCE="res://art/minecraft_skeleton0857/"
const ATLAS=preload(SOURCE+"skeleton.png")
const PATINA=preload("res://press/patina.png")
var head:Node3D
var right_arm:Node3D
var left_arm:Node3D

func install(w:Node3D)->void:
 name="MojangSkeleton0857"
 w.add_child(self)
 position=Vector3(-2.13,.016,-4.65)
 var skeleton:=Node3D.new()
 var texture:=StandardMaterial3D.new()
 texture.albedo_texture=ATLAS
 texture.albedo_color=Color("c8c0b9")
 texture.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 texture.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 texture.roughness=1.
 add_child(skeleton)
 skeleton.position=Vector3(0,0,-.45)
 skeleton.rotation.y=3.63
 var document:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"skeleton.geo.json"))
 var bones:Array=document["geometry.skeleton.v1.8"]["bones"]
 var branches:Dictionary={}
 for bone:Dictionary in bones:
  if bone.get("neverRender",false):continue
  var branch:=Node3D.new()
  branch.name=bone["name"]
  branches[bone["name"]]=branch
  branch.set_meta("pivot",xyz(bone["pivot"]))
 for bone:Dictionary in bones:
  if not branches.has(bone["name"]):continue
  var part:Node3D=branches[bone["name"]]
  var parent:Node3D=branches.get(bone.get("parent",""),skeleton)
  parent.add_child(part)
  part.position=part.get_meta("pivot")-parent.get_meta("pivot",Vector3.ZERO)
  for cube:Dictionary in bone.get("cubes",[]):
   var d:Array=cube["size"]
   var uv:Array=cube["uv"]
   var geometry:=MeshInstance3D.new()
   geometry.mesh=bone_mesh(xyz(cube["origin"])-part.get_meta("pivot"),xyz(d),Vector2(d[0],d[1]),d[2],Vector2(uv[0],uv[1]),bone.get("mirror",false))
   geometry.material_override=texture
   part.add_child(geometry)
 head=branches["head"]
 right_arm=branches["rightArm"]
 left_arm=branches["leftArm"]
 var iron:=StandardMaterial3D.new()
 iron.albedo_color=Color("676366")
 iron.albedo_texture=PATINA
 iron.roughness=.95
 # The adjacent alcove carries a small iron grille, not a game UI.
 for x in [-.53,.53]: rod(Vector3(x,1.04,0),Vector3(.069,2.095,.071),iron)
 for y in [.08,1.068,2.065]: rod(Vector3(0,y,0),Vector3(1.09,.058,.061),iron)
 for x in [-.39,-.195,0.,.195,.39]:rod(Vector3(x,1.04,0),Vector3(.03,2.01,.03),iron)
 w.light(position+Vector3(.19,1.76,.46),"cbd7f1",.46,1.91)

func sample(t:float)->void:
 var turn:=smoothstep(615.83,617.58,t)*(1.-smoothstep(618.45,619.52,t))
 if head:head.rotation=Vector3(.035-.10*turn,-.27+.54*turn,.032)
 if right_arm:right_arm.rotation.x=-.13-.14*turn
 if left_arm:left_arm.rotation.x=.10+.04*turn

func rod(p:Vector3,s:Vector3,m:Material)->void:
 var mesh:=BoxMesh.new()
 mesh.size=s
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 add_child(n)
 n.position=p

static func xyz(a:Array)->Vector3:
 return Vector3(a[0],a[1],a[2])/16.

static func bone_mesh(o:Vector3,s:Vector3,wh:Vector2,depth:float,uv:Vector2,mirror:bool)->ArrayMesh:
 var x:=wh.x
 var y:=wh.y
 var z:=depth
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var a:=o
 var b:=o+s
 var faces:Array=[
  [[Vector3(a.x,b.y,a.z),Vector3(b.x,b.y,a.z),Vector3(b.x,a.y,a.z),Vector3(a.x,a.y,a.z)],Vector3.FORWARD,Vector2(z,z),Vector2(x,y)],
  [[Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z),Vector3(a.x,a.y,b.z),Vector3(b.x,a.y,b.z)],Vector3.BACK,Vector2(2*z+x,z),Vector2(x,y)],
  [[Vector3(a.x,b.y,b.z),Vector3(a.x,b.y,a.z),Vector3(a.x,a.y,a.z),Vector3(a.x,a.y,b.z)],Vector3.LEFT,Vector2(0,z),Vector2(z,y)],
  [[Vector3(b.x,b.y,a.z),Vector3(b.x,b.y,b.z),Vector3(b.x,a.y,b.z),Vector3(b.x,a.y,a.z)],Vector3.RIGHT,Vector2(z+x,z),Vector2(z,y)],
  [[Vector3(a.x,b.y,b.z),Vector3(b.x,b.y,b.z),Vector3(b.x,b.y,a.z),Vector3(a.x,b.y,a.z)],Vector3.UP,Vector2(z,0),Vector2(x,z)],
  [[Vector3(a.x,a.y,a.z),Vector3(b.x,a.y,a.z),Vector3(b.x,a.y,b.z),Vector3(a.x,a.y,b.z)],Vector3.DOWN,Vector2(z+x,0),Vector2(x,z)],
 ]
 for face:Array in faces:
  var bounds:Vector2=face[2]
  var plane:Vector2=face[3]
  var p0:Vector2=(uv+bounds+Vector2(.016,.016))/Vector2(64,32)
  var p1:Vector2=(uv+bounds+plane-Vector2(.016,.016))/Vector2(64,32)
  var uvs:Array=[Vector2(p0.x,p0.y),Vector2(p1.x,p0.y),Vector2(p1.x,p1.y),Vector2(p0.x,p1.y)]
  for i in [0,2,1,0,3,2]:
   if mirror:
    if face[1]==Vector3.LEFT:
     st.set_uv(uvs[[1,0,3,2][i]]+Vector2((z+x)/64.,0))
    elif face[1]==Vector3.RIGHT:
     st.set_uv(uvs[[1,0,3,2][i]]-Vector2((z+x)/64.,0))
    else:st.set_uv(uvs[[1,0,3,2][i]])
   else:st.set_uv(uvs[i])
   st.set_normal(face[1])
   st.add_vertex(face[0][i])
 return st.commit()
