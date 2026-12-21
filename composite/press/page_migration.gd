extends Node3D
## Absolute-time migration, shared meshes; no random global state or camera tracking.
var batches:Array[MultiMesh]=[]
const GROUPS=9
const COUNT=24
func install(parent:Node3D, sources:Array)->void:
 name="WikipediaMigration"
 parent.add_child(self)
 for k in 6:
  var mat:StandardMaterial3D=sources[k].duplicate()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
  mat.roughness=1.
  var mesh:=PlaneMesh.new()
  mesh.size=Vector2(1.25,.78)
  mesh.subdivide_width=2
  mesh.material=mat
  var mm:=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=mesh
  mm.instance_count=GROUPS*COUNT/6
  mm.custom_aabb=AABB(Vector3(-48,7,-105),Vector3(96,35,155))
  var node:=MultiMeshInstance3D.new()
  node.multimesh=mm
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
  add_child(node)
  batches.append(mm)
 sample(0.)
func sample(t:float)->void:
 for group in GROUPS:
  var phase:=float(group)*2.399
  var z:=36.-fposmod(t*3.1+group*17.4,132.)
  var x:=sin(phase+t*.13)*12.
  var y:=14.+float(group%3)*7.4+sin(t*.19+phase)*1.5
  for i in COUNT:
   var idx:=group*COUNT+i
   var a:=float(i)*2.399+phase
   var r:=sqrt(float(i)+1.)*.91
   var p:=Vector3(x+cos(a+t*.28)*r,y+sin(a*1.7+t*.62)*1.7,z+sin(a+t*.28)*r*1.7)
   # Low flights stay inside the avenue; higher flights clear the roofs.
   if group%3==0:
    p.x=sin(phase+t*.13)*2.+cos(a+t*.28)*r*.47
   var tilt:=Vector3(.32*sin(t*3.7+a),.42*sin(t*.9+a),.48*sin(t*2.9+a))
   var scale_factor:=.72+.35*(.5+.5*sin(a*3.))
   var b:=Basis.from_euler(tilt).scaled(Vector3.ONE*scale_factor)
   batches[idx%6].set_instance_transform(int(idx/6),Transform3D(b,p))
