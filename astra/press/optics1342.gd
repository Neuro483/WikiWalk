extends Node3D
## A small physical demonstration next to the source print. The historic
## grain and skyline are not synthesized; each gate windows the same photo.
const PRINT=preload("res://art/references916/kronberg-aerial.jpg")
var world
var wheel:Node3D
var stands:Array[Node3D]=[]
var light:OmniLight3D
func block(parent:Node3D,p:Vector3,s:Vector3,t:String)->MeshInstance3D:
 return world.part(parent,p,s,t)
func cylinder(parent:Node3D,p:Vector3,r:float,h:float,col:String,turned:bool=false)->MeshInstance3D:
 var o:=block(parent,p,Vector3.ONE,col)
 var c:=CylinderMesh.new()
 c.top_radius=r
 c.bottom_radius=r*.94
 c.height=h
 c.radial_segments=12
 o.mesh=c
 if turned:o.rotation.x=PI*.5
 return o
func setup(w):
 world=w
 position=Vector3(.32,1.255,.40)
 wheel=Node3D.new()
 add_child(wheel)
 cylinder(wheel,Vector3(0,.062,-.11),.47,.062,"453641")
 cylinder(wheel,Vector3(0,.104,-.11),.101,.15,"93836c")
 for i in 5:
  var arm:=Node3D.new()
  wheel.add_child(arm)
  arm.rotation.y=i*TAU/5.
  var p:=Vector3(0,.113,.23)
  block(arm,p+Vector3(0,0,-.10),Vector3(.22,.083,.32),"655044")
  block(arm,p+Vector3(0,.12,-.037),Vector3(.208+i*.013,.17,.144),"4d3940")
  # The first paired stand rises on the second detent; its front lens
  # block is actually paired. The following panoramic gate has one lens.
  for j in (2 if i in [1,2] else 1):
   var face:=p+Vector3((float(j)-.5)*.11 if i in [1,2] else 0.,.128,.074)
   cylinder(arm,face,.057+.004*(i%2),.093,"a08364",true)
   cylinder(arm,face+Vector3(0,0,.051),.044,.013,"3a596e",true)
  if i%2==0:block(arm,p+Vector3(.015,.205,-.068),Vector3(.112,.04,.063),"927256")
 var foot:=block(self,Vector3(.10,.024,.72),Vector3(.91,.042,.25),"594345")
 for i in 3:
  var stand:=Node3D.new()
  stand.position=Vector3(.1,.04,.73)
  add_child(stand)
  stands.append(stand)
  var sz:=Vector2(.29,.191) if i!=1 else Vector2(.76,.19)
  for j in (2 if i!=1 else 1):
   var x:float=(-.163 if j==0 else .163) if i!=1 else 0.
   var at:=Vector3(x,.111,0.)
   block(stand,at-Vector3(0,0,.016),Vector3(sz.x+.027,sz.y+.027,.024),"786453")
   var q:MeshInstance3D=world.picture(PRINT,Vector3.ZERO,sz)
   q.reparent(stand,false)
   q.position=at
   var m:=q.material_override as StandardMaterial3D
   if i==0:
    m.uv1_scale=Vector3(.66,.65,1)
    m.uv1_offset=Vector3(.12+.026*j,.19,0)
   elif i==1:
    m.uv1_scale=Vector3(1.,.51,1.)
    m.uv1_offset=Vector3(0,.30,0)
   else:
    m.uv1_scale=Vector3(.54,.65,1.)
    m.uv1_offset=Vector3(.43*j,.21,0)
  stand.hide()
 light=world.light(Vector3(.25,2.13,1.49),"f3ca91",0.,2.2)
func sample(t:float):
 visible=t>=471.81 and t<482.74
 if not visible:
  light.light_energy=0.
  return
 var turn=0.
 for at in [473.05,474.77,476.62,478.57,480.15]:
  turn+=smoothstep(at,at+.55,t)
 wheel.rotation.y=-TAU/5.*turn
 for i in stands.size():
  var starts:float=[474.9,476.71,478.69][i]
  var ends:float=[476.62,478.57,480.16][i]
  var lift=smoothstep(starts,starts+.23,t)*(1.-smoothstep(ends-.23,ends,t))
  stands[i].visible=lift>.002
  stands[i].rotation.x=-1.52*(1.-lift)
 light.light_energy=.45+.46*smoothstep(472.5,474.,t)*(1.-smoothstep(480.1,482.4,t))
