extends Node3D
## Service wells connect the archive's shoulder galleries, without changing
## the working lane, planks, narration, reader or portal.
const Surfaces=preload("res://art/surface914/surfaces.gd")
var cabin:Node3D
var cabin_light:OmniLight3D
var hoist:MeshInstance3D
var cage_gate:Node3D
var safety_dog:Node3D
const CABLE_X:=7.246
const DRUM_TANGENT:=1.957
var stone:StandardMaterial3D
var oak:StandardMaterial3D
var iron:StandardMaterial3D
var warm:StandardMaterial3D
var group:Dictionary={}
func finish(c:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 Surfaces.apply(m,role,.81,true)
 return m
func block(p:Node3D,v:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=s
 var n:=MeshInstance3D.new()
 n.mesh=b
 n.material_override=m
 p.add_child(n)
 n.position=v
 return n
func architectural(v:Vector3,s:Vector3,m:Material,yaw:=0.)->void:
 if not group.has(m):
  var joins:=SurfaceTool.new()
  joins.begin(Mesh.PRIMITIVE_TRIANGLES)
  joins.set_material(m)
  group[m]=joins
 var b:=BoxMesh.new()
 b.size=s
 group[m].append_from(b,0,Transform3D(Basis(Vector3.UP,yaw),v))
func barrier(w,x:float,z:float,sx:float,sz:float)->void:
 # Invisible hull has the same width as the visible base. Guarding the
 # service pit never places collision in the renovated central lane.
 w.solid(x,.48,z,sx*.99,.96,sz*.99,"")
 for y in [.126,.78]:
  architectural(Vector3(x,y,z),Vector3(sx,.082,sz),iron)
 var span:=maxf(sx,sz)
 var steps:=ceili(span/.81)
 for i in steps+1:
  var offset:=span*(float(i)/float(steps)-.5)
  var x2:=x+offset if sx>sz else x
  var z2:=z+offset if sz>=sx else z
  architectural(Vector3(x2,.43,z2),Vector3(.059,.76,.060),iron)

func prepare(w)->void:
 name="ArchiveServiceWells"
 stone=finish("535160","brick")
 oak=finish("625044","wood")
 iron=finish("403e47","metal")
 warm=StandardMaterial3D.new()
 warm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 warm.albedo_color=Color("df9a58")
 var spines=[finish("583d46","leather"),finish("51475e","leather"),finish("794d38","leather")]
 # Actual underside and long shelving walls, lit from lower service landings.
 for pit in [[-3.,-2.,4.,2.],[7.,-2.,4.,6.]]:
  var x:float=pit[0]
  var z:float=pit[1]
  var width:float=pit[2]
  var depth:float=pit[3]
  architectural(Vector3(x,-6.8,z),Vector3(width,.29,depth),stone)
  w.solid(x,-6.8,z,width,.29,depth,"")
  for sign_axis in [-1,1]:
   architectural(Vector3(x+sign_axis*width*.5,-3.39,z),Vector3(.14,6.76,depth),stone)
   architectural(Vector3(x,-3.39,z+sign_axis*depth*.5),Vector3(width,6.76,.14),stone)
   barrier(w,x+sign_axis*(width*.5+.054),z,.105,depth)
   barrier(w,x,z+sign_axis*(depth*.5+.055),width,.105)
  # Side openings in the shelves are genuine negative space.
  var shelf_x:=x+1.66
  for level in [-5.62,-3.74,-1.89]:
   architectural(Vector3(shelf_x,level,z),Vector3(.57,.154,depth-.18),oak)
   for i in range(roundi(depth/.34)):
    var h:=.28+.19*absf(sin(i*3.06+level))
    architectural(Vector3(shelf_x,level+.075+h*.5,z-depth*.5+.31+i*.327),Vector3(.33,h,.23),spines[posmod(i+int(level),3)])
   for j in [-1,1]:
    architectural(Vector3(shelf_x-.16,level+.50,z+j*(depth*.5-.16)),Vector3(.14,.97,.15),oak)
  # A high warm task light picks out the near cut; a cooler lower pool
  # separates the cellar levels without brightening the narration set.
  architectural(Vector3(x+.68,-.72,z-.43),Vector3(.34,.075,.13),warm)
  var lip=w.light(Vector3(x+.59,-.60,z-.30),"eeb277",1.38,4.1)
  lip.shadow_enabled=false
  var lower=w.light(Vector3(x-.62,-4.18,z-.27),"9dadc8",1.42,4.55)
  lower.shadow_enabled=false
  for h in [-5.72,-2.14]:
   architectural(Vector3(x-1.83,h,z-.41),Vector3(.042,.23,.21),warm)
   var amber=w.light(Vector3(x-1.37,h,z-.39),"efab73",.80,3.8)
   amber.shadow_enabled=false
 # Book lift past the right deck. The cellar machinery is not a backdrop.
 for dx in [-.69,.69]:
  for dz in [-.43,.43]:
   architectural(Vector3(7.+dx,-2.65,-2.65+dz),Vector3(.075,8.05,.075),iron)
 for y in [-5.23,-3.38,-1.54,.34,1.14]:
  architectural(Vector3(7.,y,-3.075),Vector3(1.43,.068,.071),iron)
 var motor:=block(self,Vector3(7.,1.43,-2.65),Vector3(1.45,.31,.93),iron)
 motor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 cabin=Node3D.new()
 add_child(cabin)
 block(cabin,Vector3(0,.01,0),Vector3(1.14,.11,.73),oak)
 block(cabin,Vector3(.0,.32,-.35),Vector3(1.14,.56,.05),iron)
 for x in [-.56,.56]:
  block(cabin,Vector3(x,.41,0),Vector3(.054,.81,.72),iron)
 block(cabin,Vector3(0,.85,0),Vector3(1.14,.079,.72),iron)
 # Deck, tied source packets and straps all travel with the cage.
 var paper:=finish("d6bb93","fabric")
 var tie:=finish("8e6550","leather")
 for i in 3:
  var x:=-.34+.34*i
  for j in i+2:
   var y:=.10+float(j)*.048
   var z:=-.063+.012*cos(i*4.2+j*2.)
   var binder:Material=spines[(i+j)%3]
   var file:=block(cabin,Vector3(x,y,z),Vector3(.28,.044,.33),binder)
   file.rotation.y=.041*sin(i*1.1+j*2.9)
   block(file,Vector3(0,0,.159),Vector3(.253,.021,.029),paper)
  var top:=.10+float(i+1)*.048
  block(cabin,Vector3(x,top+.025,-.063),Vector3(.062,.014,.346),tie)
  block(cabin,Vector3(x,(top+.10)*.5,.117),Vector3(.062,top-.074,.013),tie)
 var shoes:=finish("9c7760","metal")
 for x in [-.645,.645]:
  block(cabin,Vector3(x,.23,.033),Vector3(.143,.113,.134),shoes)
  block(cabin,Vector3(x,.63,.033),Vector3(.143,.114,.134),shoes)
 block(cabin,Vector3(CABLE_X-7.,.908,0),Vector3(.11,.105,.116),shoes)
 # The spring-closed deck shutter is bolted to fixed jambs. It opens only
 # while the cage is safely docked; its animateable lattice has solid depth.
 cage_gate=Node3D.new()
 add_child(cage_gate)
 cage_gate.position=Vector3(7.,.09,-2.14)
 for y in [.08,.66]:
  block(cage_gate,Vector3(0,y,0),Vector3(1.50,.048,.045),shoes)
 for i in 7:
  var bar:=block(cage_gate,Vector3(-.65+.22*i,.371,0),Vector3(.026,.63,.037),iron)
  bar.rotation.z=.125
 for x in [-.75,.75]:
  architectural(Vector3(7.+x,.51,-2.14),Vector3(.103,.97,.113),iron)
 safety_dog=Node3D.new()
 add_child(safety_dog)
 safety_dog.position=Vector3(7.54,1.63,-2.66)
 block(safety_dog,Vector3(-.169,.015,.039),Vector3(.37,.087,.092),shoes)
 block(safety_dog,Vector3(-.301,-.052,.039),Vector3(.065,.13,.087),iron)
 block(cabin,Vector3(0,.76,.30),Vector3(.26,.061,.035),warm)
 hoist=block(self,Vector3(CABLE_X,1.,-2.65),Vector3(.030,1.,.030),finish("9a816a","fabric"))
 cabin_light=w.light(Vector3(7.,.7,-2.41),"f6bf8c",.67,1.9)
 cabin_light.shadow_enabled=false
 # Finish the back wall where spherical turns previously saw the horizon.
 var back=finish("514458","brick")
 architectural(Vector3(0,4.16,12.76),Vector3(24.,12.5,.51),back)
 for s in [-1,1]:
  architectural(Vector3(s*11.78,4.16,7.37),Vector3(.58,12.5,10.8),back)
  for z in [4.1,8.2,12.15]:
   architectural(Vector3(s*10.86,3.04,z),Vector3(.78,8.,.61),stone)
   architectural(Vector3(s*10.32,2.77,z),Vector3(.21,.42,.26),iron)
   architectural(Vector3(s*10.18,2.75,z),Vector3(.06,.27,.15),warm)
   var guide=w.light(Vector3(s*9.95,2.73,z+.08),"d7a278",.48,3.2)
   guide.shadow_enabled=false
  for x in [2.83,6.21,9.59]:
   architectural(Vector3(s*x,2.18,12.46),Vector3(1.62,4.36,.16),oak)
   architectural(Vector3(s*x,4.48,12.26),Vector3(1.87,.22,.38),stone)
   for y in [.94,1.82,2.70,3.58]:
    architectural(Vector3(s*x,y,12.20),Vector3(1.45,.082,.39),iron)
    for k in 5:
     var h:=.29+.15*absf(sin(k*4.32+y))
     architectural(Vector3(s*x-.54+.27*k,y+.04+h*.5,12.19),Vector3(.20,h,.24),spines[(k+int(y))%3])
 # Secondary timber landing spans the rear of the storeroom; its visible
 # wall belongs to the archive, not the flat edge of an island.
 architectural(Vector3(0,4.17,11.73),Vector3(23.,.28,1.52),stone)
 for y in [4.41,5.08]:
  architectural(Vector3(0,y,10.96),Vector3(22.8,.079,.095),iron)
 for i in range(-14,15):
  architectural(Vector3(.79*i,4.67,10.96),Vector3(.058,.72,.061),iron)
 for x in [-5.8,0.,5.8]:
  architectural(Vector3(x,3.55,12.37),Vector3(.24,.42,.18),iron)
  architectural(Vector3(x,3.47,12.25),Vector3(.14,.28,.09),warm)
  var rear_practical=w.light(Vector3(x,3.51,11.99),"e8bb87",1.92,4.86)
  rear_practical.shadow_enabled=false
 # A sequence of low ribs leaves narrow circulation openings and masks
 # the roofline without creating a smooth, flat lid.
 for z in [4.5,8.5,12.25]:
  for j in 17:
   var a:=PI*(j+.5)/17.
   var v:=Vector3(11.62*cos(a),5.78+4.4*sin(a),z)
   var stitch:=block(self,v,Vector3(2.15,.42,.36),stone)
   stitch.rotation.z=atan2(4.4*cos(a),-11.62*sin(a))
 for m in group:
  var combined:=MeshInstance3D.new()
  combined.mesh=group[m].commit()
  add_child(combined)
 group.clear()
 sample(893.)

func sample(t:float)->void:
 # It moves on the existing restoration beat; the original letter still
 # throws the switch and goes across. This is a separate service load.
 var down:=smoothstep(935.65,942.25,t)
 cabin.position=Vector3(7.,lerpf(.03,-5.78,down),-2.65)
 var clamp_lattice:=smoothstep(934.75,935.38,t)
 cage_gate.position.y=lerpf(-.67,.09,clamp_lattice)
 safety_dog.rotation.z=lerpf(.18,-.78,smoothstep(935.24,935.63,t)-smoothstep(942.25,942.64,t))
 var top:=cabin.position.y+.946
 hoist.position.y=(top+DRUM_TANGENT)*.5
 hoist.scale.y=maxf(.04,DRUM_TANGENT-top)
 cabin_light.position.y=cabin.position.y+.43
