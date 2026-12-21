extends RefCounted
## A single physical landmark at a canonical position on both sides of the roof handoff.
const ROOF=preload("res://press/roof_match1422.gd")
const LOCATION:=Vector3(-46.,0.,-111.)
static var geometry:ArrayMesh

static func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,col:Color)->void:
 st.set_color(col)
 st.add_vertex(a);st.add_vertex(b);st.add_vertex(c)

static func beam(st:SurfaceTool,a:Vector3,b:Vector3,width:float,col:Color)->void:
 var direction:=(b-a).normalized()
 var u:=direction.cross(Vector3.UP)
 if u.length_squared()<.001:u=direction.cross(Vector3.RIGHT)
 u=u.normalized()*width*.5
 var v:=direction.cross(u).normalized()*width*.5
 var corners:=[u+v,-u+v,-u-v,u-v]
 for j in 4:
  var s:Vector3=corners[j]
  var t:Vector3=corners[(j+1)%4]
  var tint:=col.lerp(Color("68565e"),.13*float(j%3))
  triangle(st,a+s,a+t,b+t,tint)
  triangle(st,a+s,b+t,b+s,tint)
 for center in [a,b]:
  triangle(st,center+corners[0],center+corners[1],center+corners[2],col)
  triangle(st,center+corners[2],center+corners[3],center+corners[0],col)

static func built()->ArrayMesh:
 if geometry:return geometry
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var metal:=Color("9e7b77")
 var brace:=Color("876867")
 for s in [-1,1]:
  for d in [-1,1]:
   var prev:=Vector3.ZERO
   for i in 25:
    var height:=float(i)/24.
    var width:=10.*pow(1.-height,3.)+.48
    var p:=Vector3(s*width,51.*height,d*width)
    if i:
     beam(st,prev,p,1.36-height,metal)
     beam(st,prev,Vector3(-s*width,51.*height,d*width),.23,brace)
     if i%2==0:beam(st,p,Vector3(-s*width,51.*height,d*width),.18,metal)
    prev=p
 for h in [10.,20.,49.]:
  var w:=22.*pow(1.-h/51.,3.)+2.5
  beam(st,Vector3(0.,h-.4,0.),Vector3(0.,h+.4,0.),w,metal)
  beam(st,Vector3(0.,h+.3,0.),Vector3(0.,h+.41,0.),w+.09,Color("be967f"))
 beam(st,Vector3(0.,50.2,0.),Vector3(0.,56.,0.),.38,brace)
 beam(st,Vector3(0.,55.85,0.),Vector3(0.,56.4,0.),.57,Color("d4a080"))
 geometry=st.commit()
 var mat:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="shader_type spatial;render_mode unshaded,cull_disabled,fog_disabled;void fragment(){ALBEDO=COLOR.rgb;}"
 mat.shader=shader
 geometry.surface_set_material(0,mat)
 return geometry

static func mount(host:Node3D,outbound:bool)->void:
 var item:=MeshInstance3D.new()
 item.name="ParisCommonIronLandmark"
 item.mesh=built()
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 host.add_child(item)
 var across:=Basis.looking_at(ROOF.PRE_BEARING.normalized(),Vector3.UP) if outbound else Basis.IDENTITY
 var origin:Vector3=ROOF.PRE_EYE-across*ROOF.POST_EYE if outbound else Vector3.ZERO
 item.transform=Transform3D(across,origin+across*LOCATION)
