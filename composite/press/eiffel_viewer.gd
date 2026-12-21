extends Node3D
## The surviving eight-column 1900 film strip is projected inside the
## same mechanical viewer on either bank of the roof match cut.
const REEL=preload("res://art/lift.jpg")
const SURF=preload("res://art/surface914/surfaces.gd")
const NAME="EiffelHandCrankViewer"
var screen:StandardMaterial3D
var shutter:Array[MeshInstance3D]=[]
var lever:Node3D
var wheel:MeshInstance3D

static func sample_on(parent:Node3D,t:float,roof:bool)->void:
 var viewer=parent.get_node_or_null(NAME)
 if not viewer:
  viewer=load("res://press/eiffel_viewer.gd").new()
  viewer.name=NAME
  parent.add_child(viewer)
  viewer.setup(roof)
 viewer.sample(t)

func material(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 SURF.apply(m,role,.89,true)
 m.roughness=.88
 m.emission_enabled=true
 m.emission=Color(tint)
 m.emission_energy_multiplier=.11
 return m

func box(parent:Node3D,at:Vector3,siz:Vector3,m:Material)->MeshInstance3D:
 var node:=MeshInstance3D.new()
 var shape:=BoxMesh.new()
 shape.size=siz
 node.mesh=shape
 node.material_override=m
 parent.add_child(node)
 node.position=at
 return node

func setup(roof:bool)->void:
 # Both ends are planted on an actual deck, never on a camera rig.
 position=Vector3(22.28,17.90,-.38) if roof else Vector3(.17,14.04,-18.49)
 rotation.y=-.72 if roof else -.19
 var wood:=material("a06a43","wood")
 var cast_iron:=material("383033","metal")
 var brass:=material("ad8451","metal")
 var backing:=material("242329","wood")
 box(self,Vector3(0,.098,0),Vector3(.88,.19,.61),cast_iron)
 for sign in [-1,1]:
  box(self,Vector3(sign*.29,.61,0),Vector3(.136,1.12,.28),cast_iron)
  box(self,Vector3(sign*.29,.78,.045),Vector3(.234,.075,.29),brass)
 box(self,Vector3(0,.88,.015),Vector3(.75,.075,.22),cast_iron)
 box(self,Vector3(0,1.419,-.13),Vector3(1.84,.99,.25),wood)
 box(self,Vector3(0,1.927,.022),Vector3(1.88,.083,.50),wood)
 box(self,Vector3(0,.928,.022),Vector3(1.88,.083,.43),wood)
 for sign in [-1,1]:
  box(self,Vector3(sign*.889,1.425,.023),Vector3(.09,.95,.54),wood)
  for y in [1.01,1.86]:
   box(self,Vector3(sign*.829,y,.288),Vector3(.12,.099,.022),brass)
 screen=StandardMaterial3D.new()
 screen.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 screen.albedo_texture=REEL
 screen.albedo_color=Color(.73,.68,.60)
 screen.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 screen.uv1_scale=Vector3(.1225,.1225,1.)
 var plate=MeshInstance3D.new()
 var leaf=QuadMesh.new()
 leaf.size=Vector2(1.68,.862)
 plate.mesh=leaf
 plate.material_override=screen
 add_child(plate)
 plate.position=Vector3(0,1.423,.015)
 for sign in [-1,1]:
  var slat:=box(self,Vector3(sign*.422,1.421,.101),Vector3(.838,.868,.065),backing)
  box(slat,Vector3(sign*.10,0,.043),Vector3(.05,.81,.02),brass)
  shutter.append(slat)
 lever=Node3D.new()
 add_child(lever)
 lever.position=Vector3(.944,1.33,-.073)
 var axle=CylinderMesh.new()
 axle.top_radius=.137
 axle.bottom_radius=.137
 axle.height=.041
 axle.radial_segments=12
 wheel=MeshInstance3D.new()
 wheel.mesh=axle
 wheel.material_override=cast_iron
 lever.add_child(wheel)
 wheel.rotation.z=PI*.5
 box(lever,Vector3(.041,.114,0),Vector3(.08,.27,.078),brass)
 box(lever,Vector3(.091,.223,0),Vector3(.22,.086,.084),wood)

func sample(t:float)->void:
 var open:=smoothstep(858.85,859.93,t)*(1.-smoothstep(862.90,863.54,t))
 var film_frame:=posmod(floori((t-859.46)*8.),64) if t>=859.46 else 0
 screen.uv1_offset=Vector3(float(film_frame%8)*.125+.00125,float(floori(float(film_frame)/8.))*.125+.00125,0.)
 for i in shutter.size():
  # Hinged leaves stay visible next to the viewing aperture.
  var s:float=-1. if i==0 else 1.
  shutter[i].position.x=s*(.422+.432*open)
  shutter[i].position.z=.101+.396*open
  shutter[i].rotation.y=s*PI*.49*open
 lever.rotation.x=-maxf(0.,minf(t,863.52)-858.85)*TAU*.83
