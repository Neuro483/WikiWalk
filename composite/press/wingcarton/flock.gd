extends Node3D
## Same 22 authored moving anchors; shared low-poly meshes and no rigid-body
## cost. A rigid two-part wing on each side preserves physical depth in 360°.
const CARDBOARD=preload("res://press/wingcarton/cardboard.jpg")
const UVMAP=[Vector2(0,0),Vector2(0,1),Vector2(1,1),Vector2(1,0)]
var anchors:PackedVector3Array
var hulls:MultiMesh
var flight:MultiMesh
var tips:MultiMesh
static var hull_cache:WeakRef
static var inner_cache:WeakRef
static var outer_cache:WeakRef

func install(room:Node3D, origins:PackedVector3Array)->void:
 anchors=origins
 name="OfficeCartonFlock"
 room.add_child(self)
 var hull_mesh:ArrayMesh=hull_cache.get_ref() if hull_cache else null
 var inner_mesh:ArrayMesh=inner_cache.get_ref() if inner_cache else null
 var outer_mesh:ArrayMesh=outer_cache.get_ref() if outer_cache else null
 if not hull_mesh:
  hull_mesh=box_mesh()
  hull_cache=weakref(hull_mesh)
 if not inner_mesh:
  inner_mesh=wing_mesh(false)
  inner_cache=weakref(inner_mesh)
 if not outer_mesh:
  outer_mesh=wing_mesh(true)
  outer_cache=weakref(outer_mesh)
 hulls=batch("CartonsAndLabels",hull_mesh,anchors.size())
 flight=batch("HingedWings",inner_mesh,anchors.size()*2)
 tips=batch("FoldingWingTips",outer_mesh,anchors.size()*2)
 sample(0.)

func batch(label:String,meshes:Mesh,count:int)->MultiMesh:
 var m:=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.instance_count=count
 m.mesh=meshes
 m.custom_aabb=AABB(Vector3(-48.,13.,-68.),Vector3(96.,17.,39.))
 var q:=MultiMeshInstance3D.new()
 q.name=label
 q.multimesh=m
 q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(q)
 return m

func surface(is_paper:bool,tex:Texture2D=null)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.92
 if is_paper:
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
  m.emission_enabled=true
  m.emission=Color("4e433d")
  m.emission_energy_multiplier=.19
 return m

func quad(st:SurfaceTool,v:Array,co:Color)->void:
 # Godot front-face convention is clockwise; normals are generated below.
 for i in [0,1,2,0,2,3]:
  st.set_uv(UVMAP[i])
  st.set_color(co)
  st.add_vertex(v[i])

func box(st:SurfaceTool,p:Vector3,s:Vector3,c:Color)->void:
 var h:=s*.5
 var v:Array[Vector3]=[]
 for k in [Vector3(-1,-1,-1),Vector3(-1,1,-1),Vector3(1,1,-1),Vector3(1,-1,-1),Vector3(-1,-1,1),Vector3(-1,1,1),Vector3(1,1,1),Vector3(1,-1,1)]:
  v.append(p+h*k)
 for face in [[3,2,1,0],[4,5,6,7],[0,1,5,4],[7,6,2,3],[5,1,2,6],[0,4,7,3]]:
  quad(st,[v[face[0]],v[face[1]],v[face[2]],v[face[3]]],c)

func box_mesh()->ArrayMesh:
 var b:=SurfaceTool.new()
 b.begin(Mesh.PRIMITIVE_TRIANGLES)
 b.set_smooth_group(-1)
 box(b,Vector3(0,-.045,0),Vector3(.653,.602,.640),Color("eac6a0"))
 box(b,Vector3(0,.274,0),Vector3(.695,.109,.683),Color("f6d5aa"))
 b.generate_normals()
 b.set_material(surface(false,CARDBOARD))
 var mesh:=b.commit()
 b.begin(Mesh.PRIMITIVE_TRIANGLES)
 b.set_smooth_group(-1)
 # Long strips are actual kraft tape and a lid seam, not a second prop.
 box(b,Vector3(0,.331,0),Vector3(.108,.005,.682),Color("c99d68"))
 box(b,Vector3(0,.210,.322),Vector3(.108,.22,.006),Color("b69061"))
 for z in [-1.,1.]:
  box(b,Vector3(.095,.023,z*.322),Vector3(.327,.196,.007),Color("eee3cb"))
  for j in 3:
   box(b,Vector3(.046+.043*j,-.022+.048*j,z*.326),Vector3(.153-.028*j,.014,.006),Color("696064"))
  for i in 5:
   box(b,Vector3(.179+i*.016,-.033,z*.328),Vector3(.005+.001*(i%2),.077,.006),Color("574746"))
 b.generate_normals()
 # Double sided keeps the paper labels intact on back-facing cartons.
 b.set_material(surface(true))
 return b.commit(mesh)

func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,co:Color)->void:
 st.set_color(co)
 st.add_vertex(a)
 st.set_color(co)
 st.add_vertex(b)
 st.set_color(co)
 st.add_vertex(c)

func wing_mesh(outer:bool)->ArrayMesh:
 var b:=SurfaceTool.new()
 b.begin(Mesh.PRIMITIVE_TRIANGLES)
 b.set_smooth_group(-1)
 var top:=Color("eee1cb")
 var shade:=Color("dbcfb3")
 if not outer:
  var fold:=Vector3(.27,.071,.003)
  tri(b,Vector3(0,.0,-.10),Vector3(.48,.015,-.131),fold,top)
  tri(b,Vector3(0,.0,-.10),fold,Vector3(0,-.018,.178),shade)
  tri(b,Vector3(0,-.018,.178),fold,Vector3(.48,.015,.213),shade.lightened(.12))
  tri(b,fold,Vector3(.48,.015,-.131),Vector3(.48,.015,.213),top)
 else:
  var tip:=Vector3(.71,.035,.15)
  var mid:=Vector3(.286,.084,.093)
  var a:=Vector3(0,0,-.133)
  var h:=Vector3(0,0,.213)
  tri(b,a,Vector3(.22,.017,-.115),mid,top)
  tri(b,Vector3(.22,.017,-.115),tip,mid,top.lightened(.085))
  tri(b,tip,Vector3(.47,-.014,.263),mid,shade)
  tri(b,Vector3(.47,-.014,.263),Vector3(.39,-.017,.240),mid,top)
  tri(b,Vector3(.39,-.017,.240),Vector3(.27,-.031,.312),mid,shade.lightened(.09))
  tri(b,Vector3(.27,-.031,.312),Vector3(.19,-.015,.266),mid,top)
  tri(b,Vector3(.19,-.015,.266),h,mid,shade)
  tri(b,h,a,mid,top)
 b.generate_normals()
 b.set_material(surface(true))
 return b.commit()

func sample(live:float)->void:
 for i in anchors.size():
  var a:=anchors[i]
  var phase:=live*.108+a.x*.046+a.z*.039
  var speed:=Vector3(26.*cos(phase),0.,-6.2*sin(phase))
  var beat:=TAU*(1.72+float(i%5)*.11)*live+a.z*.29
  var flap:=.68*sin(beat)+.14*sin(2.*beat+.6)
  var position_now:=a+Vector3(26.*sin(phase),.39*sin(live*1.08+a.x)+.051*sin(beat-.6),6.2*cos(phase))
  var body:=Basis.looking_at(speed,Vector3.UP)
  body=body*Basis(Vector3.BACK,.13*sin(beat)+.22*sin(phase))
  body=body.scaled_local(Vector3.ONE*(.79+.085*float((i*3)%6)))
  var frame:=Transform3D(body,position_now)
  hulls.set_instance_transform(i,frame)
  for j in 2:
   var sign_:float=j*2-1
   var hinge_basis:=Basis(Vector3.BACK,sign_*(.18+flap))*Basis.from_scale(Vector3(sign_,1.,1.))
   var root:=frame*Transform3D(hinge_basis,Vector3(sign_*.326,.041,.002))
   flight.set_instance_transform(i*2+j,root)
   var fold:=Basis(Vector3.BACK,.30*sin(beat-.73)-.12)
   var endpoint:=Vector3(.474,.015,0)
   tips.set_instance_transform(i*2+j,root*Transform3D(fold,endpoint))
