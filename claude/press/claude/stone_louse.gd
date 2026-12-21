extends MeshInstance3D
## Каменная вошь. Вместо брусков и шаров: скан настоящего гигантского изопода
## (мокрица, wood louse -> stone louse). Панцирь сложен из того камня, который она ест.
const MODEL=preload("res://art/claude/isopod/isopod.glb")
const SHADER=preload("res://press/claude/stone_louse.gdshader")
const RELIEF=preload("res://art/claude/isopod/isopod_relief.png")
const DETAIL=preload("res://art/claude/isopod/isopod_mask.png")
const STEP:=.22 # body lengths covered by one full cycle at the default stride
const SKINS={
 "street":["res://art/claude/isopod/rock_boulder_dry.jpg",Color("f0e8f2"),Color("fff6f4"),2.1,.0],
 "vessel":["res://art/claude/isopod/rock_boulder_cracked.jpg",Color("c98d7d"),Color("f0c3a4"),2.6,.55],
 "wall":["res://art/claude/isopod/berlin_wall_1989.jpg",Color("ffffff"),Color("e2dcd2"),1.2,.0],
 "path":["res://art/claude/isopod/rock_boulder_dry.jpg",Color("86b4cc"),Color("a9cfe0"),2.1,.0]}
var ink:ShaderMaterial

static func dress(host:Node3D,skin:String,head_index:int,variant:int=0)->MeshInstance3D:
 # The primitive stays as a skeleton for the old choreography; only its look retires.
 for i in mini(host.get_child_count(),head_index+17):
  if i==head_index:continue
  var n:=host.get_child(i) as Node3D
  if n!=null:n.hide()
 var face:=host.get_child(head_index) as Node3D
 for n in face.get_children():
  if n is MeshInstance3D and not n.has_meta("keep"):(n as MeshInstance3D).hide()
 var body=load("res://press/claude/stone_louse.gd").new()
 body.name="GiantIsopodScan"
 host.add_child(body)
 body.setup(skin,variant)
 return body

func setup(skin:String,variant:int=0)->void:
 var scene:Node=MODEL.instantiate()
 for m in scene.find_children("*","MeshInstance3D",true,false):mesh=m.mesh
 scene.free()
 var s:Array=SKINS[skin]
 ink=ShaderMaterial.new()
 ink.shader=SHADER
 ink.set_shader_parameter("rock",load(s[0]))
 ink.set_shader_parameter("relief",RELIEF)
 ink.set_shader_parameter("detail",DETAIL)
 ink.set_shader_parameter("tint",s[1])
 ink.set_shader_parameter("dust",s[2])
 ink.set_shader_parameter("grain",s[3])
 ink.set_shader_parameter("shine",s[4])
 if skin=="wall":
  ink.set_shader_parameter("planar",1.)
  ink.set_shader_parameter("picture",Vector4(.42,.50,.17*float(variant)+.21,.50))
 material_override=ink
 # The scanned animal looks a little to one side; put its mouth on the host's axis.
 position=Vector3(.02,0.,.03)
 custom_aabb=AABB(Vector3(-.7,-.3,-.8),Vector3(1.4,1.2,1.6))

## walked: distance in body lengths. Feet stay put on the ground because the phase follows the path.
func pose(clock:float,walked:float,nod:float=0.,twist:float=0.,chew:float=0.,curl:float=0.,roll:float=0.)->void:
 ink.set_shader_parameter("clock",clock)
 ink.set_shader_parameter("gait",TAU*walked/STEP)
 ink.set_shader_parameter("nod",nod)
 ink.set_shader_parameter("twist",twist)
 ink.set_shader_parameter("chew",chew)
 ink.set_shader_parameter("curl",curl)
 ink.set_shader_parameter("roll",roll)

func mouth(open_:float)->void:
 ink.set_shader_parameter("maw",Vector4(-.02,.105,.118*open_,.066*open_))
