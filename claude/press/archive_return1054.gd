extends Node3D
# The exterior remembers the interior in reverse. This is just the
# threshold structure; the original lane and the camera remain untouched.
const S=preload("res://art/surface914/surfaces.gd")
func mat(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 S.apply(m,role,.81,true)
 return m
func stone(at:Vector3,size:Vector3,m:Material,roll:=0.)->void:
 var b:=BoxMesh.new()
 b.size=size
 var n:=MeshInstance3D.new()
 n.mesh=b
 n.material_override=m
 add_child(n)
 n.position=at
 n.rotation.z=roll
func install()->void:
 name="ArchiveReturnThreshold"
 # Coordinates match the lane floor just behind the 15:44.77 crossing.
 var masonry:=mat("766e77","brick")
 var dark:=mat("554e5a","brick")
 var timber:=mat("795345","wood")
 var blue:=mat("606879","stone")
 var brass:=mat("988055","metal")
 for x in [-3.15,-.83]:
  stone(Vector3(x,4.76,9.7),Vector3(.32,2.52,4.05),masonry)
  stone(Vector3(x,3.54,9.6),Vector3(.42,.184,3.8),blue)
 stone(Vector3(-1.99,6.12,9.61),Vector3(2.64,.26,4.04),dark)
 stone(Vector3(-1.99,4.85,11.67),Vector3(2.54,2.54,.21),dark)
 for x in [-3.10,-.88]:
  stone(Vector3(x,4.53,7.77),Vector3(.37,2.0,.38),blue)
 for i in 11:
  var a:=PI*float(i)/10.
  stone(Vector3(-1.99+1.11*cos(a),5.03+1.09*sin(a),7.77),Vector3(.38,.31,.40),masonry,a)
 for z in [8.44,9.47,10.52]:
  for s in [-1,1]:
   stone(Vector3(-1.99+s*.95,4.00,z),Vector3(.11,.73,.11),timber)
 for s in [-1,1]:
  stone(Vector3(-1.99+s*.95,4.35,9.46),Vector3(.09,.083,2.19),timber)
 var lamp:=OmniLight3D.new()
 add_child(lamp)
 lamp.position=Vector3(-1.24,5.08,9.11)
 lamp.light_color=Color("f1bc86")
 lamp.light_energy=1.95
 lamp.omni_range=3.35
 lamp.shadow_enabled=false
 var wick:=StandardMaterial3D.new()
 wick.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 wick.albedo_color=Color("e9b579")
 stone(lamp.position+Vector3(.08,-.09,.05),Vector3(.109,.277,.12),wick)
 stone(lamp.position+Vector3(.08,.069,.05),Vector3(.168,.057,.171),brass)
 stone(lamp.position+Vector3(.08,-.244,.05),Vector3(.161,.041,.161),brass)
