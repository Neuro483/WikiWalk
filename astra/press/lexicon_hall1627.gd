extends Node3D
## Off-stage cabinet and hall around the existing musical performance.
## Case study: Cavaillé-Coll 1875, cabinet drawing no. 16, Archives départementales de Côte-d'Or.
const SURF=preload("res://art/surface914/surfaces.gd")
var mat:Dictionary={}
func get_mat(tone:String,role:String)->StandardMaterial3D:
 var k:=tone+role
 if not mat.has(k):
  var m:=StandardMaterial3D.new()
  m.albedo_color=Color(tone)
  m.roughness=.85 if role!="metal" else .45
  if role=="filament":
   m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  else:
   SURF.apply(m,role,.81,true)
   if role=="metal":m.metallic=.23
  mat[k]=m
 return mat[k]
# Cabinet geometry is submitted only as material batches. Avoid temporary
# scene nodes and reuse boxes of identical size while constructing them.
var cabinet_batches:Dictionary={}
var cabinet_boxes:Dictionary={}
func mesh_at(mesh:Mesh,p:Vector3,c:String,role:String,roll:float=0.)->void:
 var m:=get_mat(c,role)
 if not cabinet_batches.has(m):
  var join:=SurfaceTool.new()
  join.begin(Mesh.PRIMITIVE_TRIANGLES)
  cabinet_batches[m]=join
 var st:SurfaceTool=cabinet_batches[m]
 var basis:=Basis.from_euler(Vector3(0.,0.,roll)) if roll!=0. else Basis.IDENTITY
 st.append_from(mesh,0,Transform3D(basis,p))
func box(p:Vector3,s:Vector3,c:String,role:String="wood",roll:float=0.)->void:
 if not cabinet_boxes.has(s):
  var m:=BoxMesh.new()
  m.size=s
  cabinet_boxes[s]=m
 mesh_at(cabinet_boxes[s],p,c,role,roll)
func pipe(at:Vector3,r:float,h:float,antique:String)->void:
 var mesh:=CylinderMesh.new()
 mesh.top_radius=r
 mesh.bottom_radius=r*.92
 mesh.height=h
 mesh.radial_segments=9
 mesh.rings=1
 mesh_at(mesh,at+Vector3.UP*h*.5,antique,"metal")
 var foot:=CylinderMesh.new()
 foot.top_radius=r*.90
 foot.bottom_radius=r*.35
 foot.height=.43
 foot.radial_segments=7
 mesh_at(foot,at-Vector3.UP*.19,antique,"metal")
 box(at+Vector3(0,.52,r*.96),Vector3(r*1.04,.115,.039),"453436","metal")
 box(at+Vector3(0,.45,r*.975),Vector3(r*1.17,.03,.046),"b48c64","metal")
func place(room:Node3D,w:Node3D):
 name="LexiconHall1627"
 room.add_child(self)
 # A Trocadéro-like instrument frame modifies neither score nor active keys.
 for side in [-1,1]:
  var x:float=side*5.31
  var z:=-8.55
  box(Vector3(x,3.98,z-.43),Vector3(4.32,7.96,.52),"4a3339")
  box(Vector3(x,.26,z),Vector3(4.43,.49,.79),"503842")
  box(Vector3(x,2.80,z+.18),Vector3(4.45,.31,.89),"8b624d")
  box(Vector3(x,6.45,z+.16),Vector3(4.45,.23,.87),"815a4c")
  for i in range(3):
   var xx:float=x+float(i-1)*1.48
   box(Vector3(xx,1.51,z+.27),Vector3(1.34,2.27,.17),"5f4243")
   box(Vector3(xx,1.48,z+.36),Vector3(1.13,1.93,.035),"745447")
   box(Vector3(xx,1.48,z+.40),Vector3(.06,1.66,.08),"9a6f53")
   var top:float=4.37+(.96 if i!=1 else .27)+(i-1)*side*.28
   box(Vector3(xx,top+.91,z+.11),Vector3(1.40,.17,.48),"9f7355")
   for k in range(7):
    var dx:=float(k-3)*.184
    var lip:=2.876+.11*cos(dx*2.)
    pipe(Vector3(xx+dx,lip,z+.04),.073+(1.-absf(dx))*.016,top-lip+.56*(1.-absf(dx)*1.5),"a98862" if (k+i)%2==0 else "ae9c8b")
  for pair in [[-2.03,-.31],[2.03,.22],[-.77,-.12],[.77,-.05]]:
   var offset:float=pair[0]
   box(Vector3(x+offset,3.87,z+.26),Vector3(.17,7.25,.68),"774f43")
   box(Vector3(x+offset,6.94+pair[1],z+.29),Vector3(.34,.18,.77),"9f7657")
  # Cool daylight under the side balcony, warm floor-level brackets.
  for j in range(3):
   var zz:=2.5-j*4.2
   box(Vector3(side*7.69,3.21,zz),Vector3(.42,.40,3.78),"62514c")
   box(Vector3(side*7.51,3.45,zz),Vector3(.14,.11,3.80),"a27456")
   for k in range(7):
    box(Vector3(side*7.54,3.43,zz+float(k-3)*.48),Vector3(.045,.65,.065),"5f4a49","metal")
   box(Vector3(side*7.55,3.79,zz),Vector3(.075,.070,3.75),"845a4a")
   box(Vector3(side*7.32,5.02,zz-.31),Vector3(.23,.31,.21),"584243","metal")
   box(Vector3(side*7.18,5.03,zz-.31),Vector3(.069,.19,.16),"dcb68a","filament")
  w.light(Vector3(side*5.92,4.63,-7.12),"f0b879",2.0,6.0)
  w.light(Vector3(side*7.49,4.44,.68),"999fc3",.78,5.41)
 # Shadowed opening behind the existing stave and visible moving articles.
 # The far opening looks into an actual short organ-service aisle,
 # left visibly open for the link and dimmer than the musical stage.
 for side in [-1,1]:
  box(Vector3(side*2.35,2.4,-14.49),Vector3(.32,4.8,5.08),"534452","wood")
  for zz in [-12.95,-15.19,-17.01]:
   box(Vector3(side*2.16,2.05,zz),Vector3(.15,4.10,.16),"6d554b","wood")
 box(Vector3(0,-.045,-14.68),Vector3(4.56,.09,7.40),"644642","wood")
 box(Vector3(0,4.36,-14.68),Vector3(4.70,.22,6.70),"584851","wood")
 box(Vector3(.29,1.81,-18.31),Vector3(4.62,3.69,.13),"5a4b56","stone")
 w.light(Vector3(.38,2.89,-15.22),"cbb59b",.80,4.9)

 for side in [-1,1]:
  box(Vector3(side*8.15,3.98,-.84),Vector3(.34,8.0,19.5),"553d47","wood")
  for i in range(5):
   var zz:=7.1-float(i)*3.35
   box(Vector3(side*7.98,5.99,zz),Vector3(.36,4.0,.37),"735149","wood")
 box(Vector3(0,8.88,-1.86),Vector3(16.1,.38,23.5),"604a4d","wood")
 # A parchment-toned clerestory behind the score. It never covers the doorway.
 box(Vector3(0,5.46,-10.20),Vector3(6.26,2.52,.25),"786255","wood")
 for i in range(5):
  var x:=(i-2)*1.21
  box(Vector3(x,5.47,-10.03),Vector3(1.13,2.30,.058),"bbac90","filament")
  box(Vector3(x,5.64,-9.984),Vector3(1.12,.054,.047),"856f60","wood")
  box(Vector3(x,6.53,-9.97),Vector3(.084,.16,.089),"98795e","wood")
 w.light(Vector3(-2.87,4.81,-7.10),"ffe2b6",.54,8.39)
 box(Vector3(0,7.04,-8.70),Vector3(6.43,.34,.82),"62484a")
 box(Vector3(0,7.22,-8.90),Vector3(10.73,.14,.67),"95705b")
 for j in 17:
  var a:=PI*(j+.5)/17.
  var p:=Vector3(7.46*cos(a),4.45+3.46*sin(a),-9.11)
  box(p,Vector3(1.27,.19,.65),"7b6156","stone",atan2(3.46*cos(a),-7.46*sin(a)))
 w.sun.light_energy=.55
 w.sun.light_color=Color("f4d0b1")
 w.sun.rotation_degrees=Vector3(-44.,-24.,0.)
 w.env.background_mode=Environment.BG_COLOR
 w.env.background_color=Color("483a54")
 w.env.fog_light_color=Color("645568")
 w.env.fog_density=.009
 w.env.ambient_light_color=Color("a7a4be")
 w.env.ambient_light_energy=.42
 for m in cabinet_batches:
  var n:=MeshInstance3D.new()
  n.mesh=cabinet_batches[m].commit()
  n.material_override=m
  add_child(n)
 cabinet_batches.clear()
 cabinet_boxes.clear()

## The keys keep their pivot, height, labels and stroke; only the rims
## round under the light, like a cast key in a wood cheekblock.
static func key_body(h:float)->ArrayMesh:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings:Array[PackedVector3Array]=[]
 for j in range(4):
  var y:float=[-h*.5,-h*.5+.055,h*.5-.064,h*.5][j]
  var inset:=.055 if j in [0,3] else 0.
  var x:=1.65-inset
  var z:=.43-inset
  var cut:=.061
  var ring:=PackedVector3Array()
  for q in [Vector2(-x+cut,z),Vector2(x-cut,z),Vector2(x,z-cut),Vector2(x,-z+cut),Vector2(x-cut,-z),Vector2(-x+cut,-z),Vector2(-x,-z+cut),Vector2(-x,z-cut)]:
   ring.append(Vector3(q.x,y,q.y))
  rings.append(ring)
 for j in range(3):
  for i in range(8):
   var k:=(i+1)%8
   key_tri(st,rings[j][i],rings[j][k],rings[j+1][k])
   key_tri(st,rings[j][i],rings[j+1][k],rings[j+1][i])
 for i in range(8):
  var k:=(i+1)%8
  key_tri(st,Vector3.UP*h*.5,rings[3][i],rings[3][k])
  key_tri(st,Vector3.DOWN*h*.5,rings[0][k],rings[0][i])
 return st.commit()

static func key_tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3):
 var n:Vector3=(b-a).cross(c-a).normalized()
 for pt in [a,c,b]:
  st.set_normal(n)
  st.add_vertex(pt)
