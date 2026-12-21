extends Node3D
## Выгрызенная яма с крошкой: общий след каменной вши на любой мостовой.
const MEAL=preload("res://press/claude/louse_meal.gd")
var pit:MeshInstance3D
var bits:MultiMeshInstance3D
var unit:=1.
var seed_:=1.

func setup(size:float,tint_a:Color,tint_b:Color,count:=26,number:=1.)->void:
 seed_=number
 pit=MeshInstance3D.new()
 var plane:=PlaneMesh.new()
 plane.size=Vector2.ONE*size*2.6
 pit.mesh=plane
 var sh:=Shader.new()
 sh.code=MEAL.PIT
 var m:=ShaderMaterial.new()
 m.shader=sh
 m.set_shader_parameter("soil",load("res://art/surface914/ground.jpg"))
 m.set_shader_parameter("brick",load("res://art/claude/isopod/rock_boulder_dry.jpg"))
 m.set_shader_parameter("light_a",tint_a)
 m.set_shader_parameter("light_b",tint_b)
 pit.material_override=m
 add_child(pit)
 var scene:Node=load("res://art/Rock_Medium_1.gltf").instantiate()
 var rock:Mesh
 for n in scene.find_children("*","MeshInstance3D",true,false):rock=n.mesh
 scene.free()
 unit=1./maxf(rock.get_aabb().size.x,.01)
 var skin:=StandardMaterial3D.new()
 skin.albedo_texture=load("res://art/claude/isopod/rock_boulder_dry.jpg")
 skin.albedo_color=tint_a.lerp(tint_b,.5).lightened(.12)
 skin.uv1_triplanar=true
 skin.roughness=1.
 skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED # the paving around is baked, not lit
 var many:=MultiMesh.new()
 many.transform_format=MultiMesh.TRANSFORM_3D
 many.mesh=rock
 many.instance_count=count
 bits=MultiMeshInstance3D.new()
 bits.multimesh=many
 bits.material_override=skin
 bits.custom_aabb=AABB(Vector3(-2,-1,-2)*size*2.,Vector3(4,3,4)*size*2.)
 add_child(bits)

## open_: 0..1 how far the hole has been eaten; t0..t1: when the crumbs fly out and stay lying.
func sample(t:float,open_:float,size:float,t0:float,t1:float)->void:
 pit.material_override.set_shader_parameter("bite",size*open_)
 pit.visible=open_>.02
 var many:=bits.multimesh
 for i in many.instance_count:
  var r1:=fposmod(sin(i*12.9898+seed_)*43758.5453,1.)
  var r2:=fposmod(sin(i*78.233+seed_*3.)*24634.6345,1.)
  var r3:=fposmod(sin(i*37.719+seed_*7.)*13758.137,1.)
  var born:=lerpf(t0,t1,(i+r1)/many.instance_count)
  var s:=t-born
  if s<=0.:
   many.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*.0001),Vector3(0,-1,0)))
   continue
  var up:=(1.0+1.3*r2)*sqrt(size*2.)
  var hang:=2.*up/9.8
  var h:=minf(s,hang)
  var a:=r3*TAU
  var way:=size*(.75+.9*r2)*(h/hang*.8+.2*(1.-exp(-maxf(0.,s-hang)*6.)))
  var spin:=h*(9.+8.*r1)+.6*(1.-exp(-maxf(0.,s-hang)*6.))
  many.set_instance_transform(i,Transform3D(Basis(Vector3(r1-.5,.6,r2-.5).normalized(),spin).scaled(Vector3(1.,.55+.4*r3,.8+.3*r1)*(.05+.13*r1*r1)*size*unit),Vector3(cos(a)*way,size*.03+up*h-4.9*h*h,sin(a)*way)))
