extends Node
## 14:42–14:48. «…окружающий нас мир был бы значительно беднее».
## Сначала с крыши исчезает всё необязательное, потом мир теряет даже фактуру.
## Ничего не меняется в самих материалах: узлы на время получают серую глину и отдают её обратно.
const THINGS:=882.95 # «…определялось исключительно степенью её необходимости»
const BARE:=885.35 # «…был бы значительно беднее»
var clay:StandardMaterial3D
var skins:=[] # node, saved override, distance
var things:=[] # node, moment
var stage:=-1
var saved_mode:=0
var saved_fog:Color
var saved_energy:=1.
var room:Node3D

static func on(w:Node3D,t:float)->void:
 var n:=w.get_node_or_null("PoorerWorld")
 if t<THINGS-.5:
  if n:n.restore()
  return
 if not n:
  n=load("res://press/claude/poorer_world.gd").new()
  w.add_child(n)
  n.collect(w)
 n.sample(t)

func collect(w:Node3D)->void:
 name="PoorerWorld"
 room=w
 clay=StandardMaterial3D.new()
 clay.albedo_color=Color("b9b7ba")
 clay.roughness=1.
 var eye:=Vector3(0,15.6,-29.)
 var extra:=[]
 for path in ["Studio","Decor","Direction","Paris8Cameos","SimplerWays","NightStory"]:
  var holder:=w.get_node_or_null(path)
  if holder:
   for c in holder.get_children():
    if c is Node3D:extra.append(c)
 for i in extra.size():
  var c:Node3D=extra[i]
  things.append([c,THINGS+1.9*fposmod(i*.61803+.2,1.)])
 for n in w.find_children("*","GeometryInstance3D",true,false):
  if n is Label3D or n is Sprite3D:
   things.append([n,THINGS+1.2])
   continue
  var at:Vector3=n.global_position if n is MeshInstance3D else Vector3(0,0,-60)
  skins.append([n,n.material_override,eye.distance_to(at)])
 skins.sort_custom(func(a,b):return a[2]>b[2])
 saved_mode=w.env.background_mode
 saved_fog=w.env.fog_light_color
 saved_energy=w.env.background_energy_multiplier

func restore()->void:
 if stage<0:return
 stage=-1
 for s in skins:
  if is_instance_valid(s[0]):s[0].material_override=s[1]
 for c in things:
  if is_instance_valid(c[0]) and c[0].has_meta("needless"):
   c[0].remove_meta("needless")
   c[0].show()
 room.env.background_mode=saved_mode
 room.env.background_energy_multiplier=saved_energy
 room.env.fog_light_color=saved_fog

func sample(t:float)->void:
 stage=1
 for c in things:
  var gone:bool=t>=float(c[1])
  if gone and c[0].visible:
   c[0].set_meta("needless",true)
   c[0].hide()
  elif not gone and c[0].has_meta("needless"):
   c[0].remove_meta("needless")
   c[0].show()
 var wave:=clampf((t-BARE)/.85,0.,1.)
 var upto:=int(wave*skins.size())
 for i in skins.size():
  var s:Array=skins[i]
  s[0].material_override=clay if i<upto else s[1]
 var bare:=t>=BARE+.42
 room.env.background_color=Color("c9c7ca")
 room.env.background_energy_multiplier=1. if bare else saved_energy
 room.env.background_mode=Environment.BG_COLOR if bare else saved_mode
 room.env.fog_light_color=Color("c4c2c6") if bare else saved_fog
