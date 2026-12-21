extends Node3D
## Founded doorway and a small patch of exposed beds in the actual corridor.
const SURFACE=preload("res://art/surface914/surfaces.gd")
var mats={}
func material(c:String, surface:String)->StandardMaterial3D:
 var k:=c+surface
 if not mats.has(k):
  var m:=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.91
  if surface=="glass":m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  else:SURFACE.apply(m,surface,1.0)
  mats[k]=m
 return mats[k]
func piece(parent:Node3D,p:Vector3,s:Vector3,c:String,role:String)->MeshInstance3D:
 var m:=BoxMesh.new()
 m.size=s
 var n:=MeshInstance3D.new()
 n.mesh=m
 n.material_override=material(c,role)
 parent.add_child(n)
 n.position=p
 return n
func stage(w:Node3D,id:int)->void:
 w.add_child(self)
 name="Quarry1042"
 var z:float=-10.1 if id==14 else 9.18
 # Same framing scale and light under both arches. Keep the centre of the passage clear.
 for side in [-1,1]:
  var x:float=1.47*side
  piece(self,Vector3(x,.16,z),Vector3(.32,.33,.31),"7d726e","stone")
  piece(self,Vector3(x,1.59,z),Vector3(.22,2.79,.29),"5b5255","stone")
  piece(self,Vector3(x,2.88,z),Vector3(.32,.24,.31),"88776b","stone")
 for i in 9:
  var a:=PI*float(i)/8.
  var p:=Vector3(1.46*cos(a),2.88+.67*sin(a),z)
  var knot:=piece(self,p,Vector3(.39,.26,.34),"857369" if i%2 else "6c6260","stone")
  knot.rotation.z=-.66*cos(a)
 var lamp:=Vector3(-.32,2.79,z+.22)
 piece(self,lamp+Vector3(0,.27,0),Vector3(.030,.39,.030),"68565a","metal")
 piece(self,lamp,Vector3(.14,.20,.14),"e1b690","glass")
 for y in [-.112,.119]:piece(self,lamp+Vector3(0,y,0),Vector3(.21,.045,.22),"3b3038","metal")
 for x in [-.083,.083]:
  for dz in [-.071,.071]:piece(self,lamp+Vector3(x,0,dz),Vector3(.019,.22,.019),"493d44","metal")
 w.light(lamp+Vector3(-.09,-.18,.37),"dba583",.53,3.18)
 if id!=14:return
 preload("res://press/catac_cinema_cameos.gd").new().ossuary(self)
 preload("res://press/observer1414.gd").set_at(self,Vector3(.84,.018,-12.87),-.27,1.26)
 # A cut face at one pillar interrupts the identical shelving rather than replacing the ossuary.
 var dark_z:float=-13.92
 piece(self,Vector3(0,-.111,dark_z),Vector3(2.84,.22,4.0),"5b4b50","tile")
 for side in [-1,1]:
  piece(self,Vector3(side*1.41,1.63,dark_z),Vector3(.32,3.25,4.0),"554854","brick")
 piece(self,Vector3(0,3.21,dark_z),Vector3(2.81,.31,4.0),"65565d","brick")
 piece(self,Vector3(0,1.59,-15.99),Vector3(2.86,3.2,.24),"332f41","stone")
 w.light(Vector3(.11,1.86,-14.11),"899aca",.53,3.1)
 var quarry:=Vector3(2.86,1.65,2.40)
 var backing:=piece(self,quarry+Vector3(.16,.0,0),Vector3(.26,2.17,1.32),"70666b","stone")
 backing.rotation.x=.063
 for i in 8:
  var h:float=[.24,.249,.239,.251,.248,.239,.243,.23][i]
  var shade:String=["b4a499","9f9285","aa997f","8e817d","a69e92","bbb09a","867e7a","b0a393"][i]
  var face:=piece(self,quarry+Vector3(-.047+.012*sin(i*3),-.94+i*.246,.028*sin(i*1.1)),Vector3(.44,h,1.22+.098*cos(i*2.7)),shade,"stone")
  face.rotation.x=.035*sin(i*1.9)
  face.rotation.z=.052*cos(i*2.44)
 var base:=piece(self,quarry+Vector3(-.23,-1.34,0),Vector3(.62,.44,1.32),"675951","stone")
 base.rotation.x=.04
 for j in 6:
  var frag:=piece(self,quarry+Vector3(-.22-.05*j,-1.59,.48-.17*j),Vector3(.13,.10,.13+.017*j),"a69986","stone")
  frag.rotation=Vector3(.19*j,.86*j,.24*j)
 w.light(Vector3(1.98,2.29,1.64),"dfd0b4",.88,2.9)
 preload("res://press/quarry_signs.gd").install(w,self)
