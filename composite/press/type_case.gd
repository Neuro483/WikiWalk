extends Node3D
const TYPE:=preload("res://press/type_roles.gd")
const BOX_Y:=6.12
const BOX_Z:=-2.75
var strands:Array[MeshInstance3D]=[]
var type_tiles:Array[Node3D]=[]

func install(room:Node3D,w:Node3D,tiles:Array)->void:
 name="MechanicalTypeCase"
 room.add_child(self)
 position=Vector3(0.,0.,BOX_Z)
 for s in [-1,1]:
  var x:float=1.6*float(s)
  var tray:=Node3D.new()
  add_child(tray)
  tray.position=Vector3(x,BOX_Y,0.)
  TYPE.part(w,tray,Vector3(0.,0.,.21),Vector3(3.12,.96,.15),"645043","wood")
  TYPE.part(w,tray,Vector3(0.,.03,-.20),Vector3(3.12,.96,.12),"4e383b","wood")
  TYPE.part(w,tray,Vector3(0.,.53,.014),Vector3(3.18,.13,.58),"8f6e4d","wood")
  for edge in [-1,1]:
   TYPE.part(w,tray,Vector3(1.58*edge,.028,0.),Vector3(.09,1.,.51),"655449","wood")
  for xdot in [-1.22,-.41,.41,1.22]:
   TYPE.part(w,tray,Vector3(xdot,.015,.296),Vector3(.60,.245,.023),"7f6445","metal")
   for pin in [-1,1]:
    TYPE.part(w,tray,Vector3(xdot+pin*.22,.013,.310),Vector3(.043,.047,.015),"ad8c5c","metal")
  for side in [-1,1]:
   TYPE.part(w,tray,Vector3(side*1.53,.73,-.03),Vector3(.09,.40,.15),"8f7564","metal")
 for tile in tiles:
  type_tiles.append(tile)
  var strand:=TYPE.part(w,self,Vector3.ZERO,Vector3(.013,1.,.017),"876b50","metal")
  strand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  strands.append(strand)
  TYPE.part(w,tile,Vector3(0.,.388,-.043),Vector3(.094,.083,.061),"987657","metal")
  var cap:=tile.get_child(0) as MeshInstance3D
  TYPE.SURF.apply(cap.material_override,"wood",1.17)
  cap.material_override.albedo_color=Color(["c4a981","d7b98a","c4a580","cfa978"][type_tiles.size()%4])
  var plate:=tile.get_child(1) as Label3D
  TYPE.set_text(plate,"sign")
  plate.shaded=false

func sample(t:float)->void:
 for i in type_tiles.size():
  var arrive_at:=150.+.66*i
  var drop:=smoothstep(arrive_at,arrive_at+.52,t)
  var back_at:=166.28 if i<4 else 169.31
  var pick_at:=back_at+.078*(i%4)
  var recovery:=smoothstep(pick_at,pick_at+(.74 if i<4 else 1.24),t)
  var deployed:=drop*(1.-recovery)
  var letter:=type_tiles[i]
  var letter_y:=2.60+.12*sin(i+t*3.)
  letter.position=Vector3((i-3.5)*.8,lerpf(BOX_Y,letter_y,deployed),lerpf(BOX_Z,-2.5,smoothstep(.22,.75,deployed)))
  letter.rotation.z=.025*sin(i*.735)*deployed
  var length:=maxf(0.,(BOX_Y-.39)-(letter.position.y+.38))
  strands[i].visible=length>.014
  strands[i].position=Vector3(letter.position.x,BOX_Y-.39-length*.5,-.043+.23*smoothstep(.22,.75,deployed))
  strands[i].scale.y=maxf(.001,length)
  # The same tile remains under the roof of the typesetting box when stored.
  # Never hide or respawn an individual type on a timeline edge.
