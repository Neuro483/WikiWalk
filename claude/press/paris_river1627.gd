extends RefCounted
## Low-poly interpretation of a single Seine arm of Pont Neuf, not a reconstruction.
## Forms: AFGC engineering history, Paris je t'aime, UNESCO Seine heritage atlas.
const STONE=preload("res://art/surface914/stone.jpg")
const ROAD=preload("res://art/surface914/road.jpg")
static func mat(tint:String,tex:Texture2D=STONE)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.albedo_color=Color(tint)
 m.roughness=.95
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 return m

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,uv:Vector3)->void:
 var normal:=(c-a).cross(b-a).normalized()
 for p in [a,b,c]:
  st.set_normal(normal)
  if uv.z==1.:st.set_uv(Vector2(p.x,p.y)*.35)
  elif uv.x==1.:st.set_uv(Vector2(p.z,p.y)*.35)
  else:st.set_uv(Vector2(p.x,p.z)*.35)
  st.add_vertex(p)

static func prism(st:SurfaceTool,poly:PackedVector2Array,z0:float,z1:float)->void:
 var ids:=Geometry2D.triangulate_polygon(poly)
 for i in range(0,ids.size(),3):
  var a:=poly[ids[i]]
  var b:=poly[ids[i+1]]
  var c:=poly[ids[i+2]]
  face(st,Vector3(a.x,a.y,z0),Vector3(b.x,b.y,z0),Vector3(c.x,c.y,z0),Vector3.BACK)
  face(st,Vector3(c.x,c.y,z1),Vector3(b.x,b.y,z1),Vector3(a.x,a.y,z1),Vector3.BACK)
 for i in poly.size():
  var a:=poly[i]
  var b:=poly[(i+1)%poly.size()]
  var axis:=Vector3.UP if absf(a.x-b.x)>.01 else Vector3.RIGHT
  face(st,Vector3(b.x,b.y,z0),Vector3(a.x,a.y,z0),Vector3(a.x,a.y,z1),axis)
  face(st,Vector3(b.x,b.y,z0),Vector3(a.x,a.y,z1),Vector3(b.x,b.y,z1),axis)

static func cutwater(st:SurfaceTool,x:float,z:float,rx:float,rz:float,y0:float,y1:float,side:int)->void:
 var center:=Vector3(x,y1,z)
 for k in 8:
  var a:=float(k)*PI/8.
  var b:=float(k+1)*PI/8.
  var p:=Vector3(x+rx*cos(a),y1,z+side*rz*sin(a))
  var q:=Vector3(x+rx*cos(b),y1,z+side*rz*sin(b))
  var top:=[center,p,q] if side>0 else [center,q,p]
  face(st,top[0],top[1],top[2],Vector3.UP)
  var d:=q-Vector3.UP*(y1-y0);var e:=p-Vector3.UP*(y1-y0)
  if side>0:
   face(st,p,d,q,Vector3.BACK)
   face(st,p,e,d,Vector3.BACK)
  else:
   face(st,p,q,d,Vector3.BACK)
   face(st,p,d,e,Vector3.BACK)

static func box(w:Node3D,p:Vector3,size:Vector3,m:Material)->void:
 var n:=MeshInstance3D.new()
 var mesh:=BoxMesh.new()
 mesh.size=size
 n.mesh=mesh
 n.material_override=m
 w.add_child(n)
 n.position=p

static func build(parent:Node3D,at:Vector3,yaw:float,length:float,width:float)->Node3D:
 var w:=Node3D.new()
 w.name="SeineStoneBridge"
 parent.add_child(w)
 w.position=at
 w.rotation.y=yaw
 length=maxf(8.,length)
 width=maxf(2.4,width)
 var count:=clampi(roundi(length/10.),3,7)
 var step:=length/count
 var r:=step*.40
 var rise:=r*.71
 var lip:=clampf(step*.048,.22,.59)
 var spring:=clampf(step*.093,.48,1.42)
 var deck:=spring+rise+lip+.46
 var body:=SurfaceTool.new()
 var accent:=SurfaceTool.new()
 body.begin(Mesh.PRIMITIVE_TRIANGLES)
 accent.begin(Mesh.PRIMITIVE_TRIANGLES)
 var zz:=width*.5
 for i in count:
  var x:=-length*.5+step*(i+.5)
  for s in [-1,1]:
   var a:float=x+s*(r+step*.5)*.5
   var h:=(step*.5-r)*.5
   prism(body,PackedVector2Array([Vector2(a-h,-.60),Vector2(a+h,-.60),Vector2(a+h,deck),Vector2(a-h,deck)]),-zz,zz)
  for j in 16:
   var a:=PI*float(j)/16.
   var b:=PI*float(j+1)/16.
   var p:=Vector2(x+r*cos(a),spring+rise*sin(a))
   var q:=Vector2(x+r*cos(b),spring+rise*sin(b))
   prism(body,PackedVector2Array([p,q,Vector2(q.x,deck),Vector2(p.x,deck)]),-zz,zz)
   var a1:=a+.009
   var b1:=b-.009
   var voussoir:=PackedVector2Array([Vector2(x+r*cos(a1),spring+rise*sin(a1)),Vector2(x+r*cos(b1),spring+rise*sin(b1)),Vector2(x+(r+lip)*cos(b1),spring+(rise+lip)*sin(b1)),Vector2(x+(r+lip)*cos(a1),spring+(rise+lip)*sin(a1))])
   for side in [-1,1]:
    prism(accent,voussoir,side*zz-.075,side*zz+.075)
 for i in range(1,count):
  var x:=-length*.5+step*i
  for s in [-1,1]:
   cutwater(accent,x,s*zz,step*.145,width*.22,-.65,spring+.40,s)
   cutwater(body,x,s*zz,step*.132,width*.19,deck-.35,deck+.11,s)
   cutwater(accent,x,s*zz,step*.14,width*.203,deck+.12,deck+.23,s)
 for d in [[body,"b5aa98"],[accent,"cabba6"]]:
  var n:=MeshInstance3D.new()
  n.mesh=d[0].commit()
  n.material_override=mat(d[1])
  w.add_child(n)
 var curb:=mat("d3c3a9")
 var baluster:=mat("bbac95")
 var road:=mat("7c7169",ROAD)
 box(w,Vector3(0,deck+.06,0),Vector3(length,.13,width*.73),road)
 for s in [-1,1]:
  box(w,Vector3(0,deck+.14,s*width*.42),Vector3(length,.24,width*.16),curb)
  box(w,Vector3(0,deck+.51,s*(zz-.10)),Vector3(length,.64,.27),baluster)
  box(w,Vector3(0,deck+.87,s*(zz-.10)),Vector3(length+.08,.122,.38),curb)
  box(w,Vector3(0,deck-.104,s*zz),Vector3(length+.11,.18,.27),curb)
  for i in range(count+1):
   box(w,Vector3(-length*.5+step*i,deck+.53,s*(zz-.10)),Vector3(.34,.78,.42),baluster)
 return w
