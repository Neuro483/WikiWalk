extends Node3D
## Stage model: the shrinking net of Nadar's 1863 envelope, a knee-height
## woven rail modelled after period baskets, and a delayed heavy suspension.
## https://expositions.bnf.fr/les-nadar/grand_en/nad_273.php
## https://collections.louvre.fr/ark:/53355/cl010457553

const PROFILE:Array[Vector2]=[
 Vector2(.44,-2.62),Vector2(.76,-2.24),Vector2(1.46,-1.62),Vector2(2.08,-.83),
 Vector2(2.41,.03),Vector2(2.47,.84),Vector2(2.29,1.63),Vector2(1.86,2.25),
 Vector2(1.29,2.72),Vector2(.60,2.99),Vector2(.012,3.10)]
var basket:Node3D
var sacks:Array[Node3D]=[]
var lash:Array[MeshInstance3D]=[]
var floor_lines:Array[MeshInstance3D]=[]
var drop_shadow:MeshInstance3D
var craft:Node3D
var rig:Node3D
var rope_mat:StandardMaterial3D

func colored(c:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.97
 return m

func tube(st:SurfaceTool,a:Vector3,b:Vector3,rad:float,ink:Color)->void:
 var d:=b-a
 if d.length_squared()<.000001:return
 var axis:=d.normalized()
 var side:=axis.cross(Vector3.RIGHT if absf(axis.dot(Vector3.UP))>.85 else Vector3.UP).normalized()*rad
 var other:=axis.cross(side).normalized()*rad
 for i in 4:
  var ring:=TAU*i/4.
  var next:=TAU*(i+1)/4.
  var s:=side*cos(ring)+other*sin(ring)
  var q:=side*cos(next)+other*sin(next)
  for v in [a+s,b+s,b+q,a+s,b+q,a+q]:
   st.set_color(ink)
   st.add_vertex(v)

func fabric_net(parent:Node3D)->void:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var m:=colored("e4bf89")
 m.vertex_color_use_as_albedo=true
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 st.set_material(m)
 for turn in [-1,1]:
  for i in 24:
   for j in range(PROFILE.size()-2):
    # Half a bay per level produces a diamond rather than decorative stripes.
    var a:float=TAU*(i+.48*j*turn)/24.
    var b:float=TAU*(i+.48*(j+1)*turn)/24.
    var mid:Vector2=(PROFILE[j]+PROFILE[j+1])*.5
    mid.x+=.033
    var p:=collar(PROFILE[j],a)
    var q:=collar(mid,(a+b)*.5)
    var r:=collar(PROFILE[j+1],b)
    var ink:=Color("ab775b") if (i+j)%3==0 else Color("896149")
    tube(st,p,q,.015,ink)
    tube(st,q,r,.015,ink)
 for y in [0,7,9]:
  for k in 48:
   tube(st,collar(PROFILE[y],TAU*k/48.),collar(PROFILE[y],TAU*(k+1)/48.),.026,Color("946445"))
 var node:=MeshInstance3D.new()
 st.generate_normals()
 node.mesh=st.commit()
 node.name="DiamondHempOverGores"
 parent.add_child(node)

func collar(p:Vector2,a:float)->Vector3:
 return Vector3(sin(a)*(p.x*1.04+.012),p.y,cos(a)*(p.x*1.04+.012))

func primitive(parent:Node3D,mesh:Mesh,p:Vector3,m:Material)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n

func block(parent:Node3D,p:Vector3,size:Vector3,m:Material)->MeshInstance3D:
 var mesh:=BoxMesh.new()
 mesh.size=size
 return primitive(parent,mesh,p,m)

func line(parent:Node3D,radius:float,m:Material)->MeshInstance3D:
 var mesh:=CylinderMesh.new()
 mesh.height=1.
 mesh.top_radius=radius
 mesh.bottom_radius=radius
 mesh.radial_segments=6
 return primitive(parent,mesh,Vector3.ZERO,m)

func span(n:MeshInstance3D,a:Vector3,b:Vector3)->void:
 var d:=b-a
 if d.length_squared()<.0001:return
 n.position=(a+b)*.5
 n.basis=Basis(Quaternion(Vector3.UP,d.normalized())).scaled_local(Vector3(1,d.length(),1))

func create_wicker()->void:
 var mat:=colored("cda674")
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_material(mat)
 var count:=56
 for row in 16:
  var y:float=-.34+row*.046
  var factor:float=lerpf(.86,1.,row/15.)
  for i in count:
   var a:=TAU*i/count
   var b:=TAU*(i+1)/count
   var shade:=Color("c29658").lerp(Color("735139"),.68*float((row+i)%3)/2.)
   var p:=wicker(a,y,factor+(.016 if (row+i)%2==0 else -.010))
   var q:=wicker(b,y,factor+(.016 if (row+i)%2==1 else -.010))
   tube(st,p,q,.021,shade)
 for i in count:
  var a:=TAU*i/count
  tube(st,wicker(a,-.42,.86),wicker(a,.45,1.0),.017,Color("82613e"))
 for y in [-.42,.43,.475]:
  for i in count:
   tube(st,wicker(TAU*i/count,y,.87 if y<0 else 1.02),wicker(TAU*(i+1)/count,y,.87 if y<0 else 1.02),.044,Color("6d5135") if y<0 else Color("b18450"))
 st.generate_normals()
 var n:=MeshInstance3D.new()
 n.name="WovenWillowStakesAndRim"
 n.mesh=st.commit()
 basket.add_child(n)

func wicker(a:float,y:float,f:float)->Vector3:
 var x:=cos(a)
 var z:=sin(a)
 return Vector3(signf(x)*pow(absf(x),.55)*1.06*f,y,signf(z)*pow(absf(z),.55)*.76*f)

func install(balloon:Node3D,roof:Node3D)->void:
 craft=balloon
 craft.add_child(self)
 name="PeriodAerialEquipment0926"
 fabric_net(self)
 var leather:=colored("54382c")
 var oak:=colored("865b3f")
 oak.albedo_texture=preload("res://press/stoneware.png")
 rope_mat=colored("9f7652")
 basket=Node3D.new()
 basket.name="SuspendedWickerGondola"
 add_child(basket)
 basket.position=Vector3(0,-3.96,0)
 create_wicker()
 for z in range(-2,3):
  block(basket,Vector3(0,-.39,z*.253),Vector3(1.75,.105,.246),oak)
 for x in [-.71,.71]:
  block(basket,Vector3(x,-.47,0),Vector3(.095,.095,1.42),leather)
 for x in [-.84,.84]:
  for z in [-.68,.68]:
   block(basket,Vector3(x,.01,z),Vector3(.080,.88,.083),leather)
   lash.append(line(self,.025,rope_mat))
   lash.append(line(self,.020,rope_mat))
 var sack_mat:=colored("b0996c")
 sack_mat.albedo_texture=preload("res://art/surface914/fabric.jpg")
 for v in [Vector3(-.69,.06,.80),Vector3(-.25,.04,.81),Vector3(.66,.09,.80)]:
  var carrier:=Node3D.new()
  basket.add_child(carrier)
  carrier.position=v
  sacks.append(carrier)
  var bag:=SphereMesh.new()
  bag.radius=.23
  bag.height=.53
  bag.radial_segments=9
  bag.rings=5
  primitive(carrier,bag,Vector3(0,-.06,.08),sack_mat).scale=Vector3(.91,1.,.51)
  var tie:=line(carrier,.025,leather)
  span(tie,Vector3(0,.32,.01),Vector3(0,.12,.08))
 rig=Node3D.new()
 rig.name="RoofMooringRopes0926"
 roof.add_child(rig)
 var metal:=colored("463a36")
 for x in [-2.40,2.40]:
  block(rig,Vector3(x,.07,1.06),Vector3(.39,.15,.41),oak)
  var cleat:=line(rig,.054,metal)
  span(cleat,Vector3(x-.17,.17,1.06),Vector3(x+.17,.20,1.06))
  for j in 3:floor_lines.append(line(rig,.022,rope_mat))
 var shade:=ShaderMaterial.new()
 var gradient:=Shader.new()
 gradient.code="shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled; uniform float ink=0.4; void fragment(){ ALBEDO=vec3(0.13,0.08,0.12); ALPHA=(1.0-smoothstep(0.14,0.49,length(UV-vec2(0.5))))*ink; }"
 shade.shader=gradient
 var quad:=PlaneMesh.new()
 quad.size=Vector2(7.5,6.3)
 drop_shadow=primitive(rig,quad,Vector3(0,.012,0),shade)

static func motion(t:float)->Vector3:
 var coil:=smoothstep(530.36,531.74,t)
 var lift:=smoothstep(531.74,535.86,t)
 var blend:=smoothstep(533.6,535.86,t)
 var old:=5.6+smoothstep(530.36,543.,t)*12.
 return Vector3(-.23*sin(PI*lift),lerpf(4.55+.10*coil+lift*5.,old,blend),-.31*sin(PI*lift))

func sample(t:float)->void:
 craft.position=motion(t)
 var pendulum:=sin((t-531.75)*3.25)*smoothstep(531.64,532.12,t)
 var settle:=1.-.75*smoothstep(532.1,536.80,t)
 craft.rotation=Vector3(-.027*pendulum*settle,0,.026*sin((t-530.)*1.4)*smoothstep(531.62,532.25,t))
 basket.rotation=Vector3(.052*pendulum*settle,0,-.075*pendulum*settle)
 basket.position.x=.065*pendulum*settle
 for i in sacks.size():
  sacks[i].rotation.z=.15*sin((t-531.75)*3.25-i*.51)*settle*smoothstep(531.7,532.5,t)
 var i:=0
 for x in [-1.,1.]:
  for z in [-1.,1.]:
   var b:Vector3=basket.transform*Vector3(.83*x,.39,.66*z)
   var m:=Vector3(.65*x,-2.96,.59*z)
   span(lash[i],Vector3(.48*x,-2.41,.45*z),m)
   span(lash[i+1],m,b)
   i+=2
 var released:=smoothstep(532.22,532.89,t)
 for k in 2:
  var side:=2.*k-1.
  var a:=Vector3(2.4*side,.19,1.06)
  var b:Vector3=craft.transform*basket.transform*Vector3(.97*side,-.11,.60)
  b=b.lerp(a+Vector3(-.55*side,-.14,.42),released)
  var p:=a
  for j in 3:
   var u:float=(j+1)/3.
   var q:=a.lerp(b,u)+Vector3(0,-.12*sin(PI*u)*(1.-released),.31*sin(PI*u)*released)
   q.y=maxf(q.y,.06)
   span(floor_lines[k*3+j],p,q)
   p=q
 drop_shadow.position.x=craft.position.x
 drop_shadow.position.z=craft.position.z
 drop_shadow.scale=Vector3.ONE*(1.+.06*(craft.position.y-4.55))
 (drop_shadow.material_override as ShaderMaterial).set_shader_parameter("ink",.52*(1.-smoothstep(4.52,10.1,craft.position.y)))

static func lens(t:float,eye:Vector3,aim:Vector3)->Array[Vector3]:
 var lift:=smoothstep(531.80,535.20,t)
 var wide:=smoothstep(533.1,535.45,t)
 var rise:=motion(t).y-4.55
 var moving_eye:=Vector3(-2.39+2.01*lift,1.34+.87*rise,5.02+2.84*lift)
 var moving_aim:=Vector3(-.21+.21*lift,1.12+rise+3.46*lift,0.)
 return [moving_eye.lerp(eye,wide),moving_aim.lerp(aim,wide)]
