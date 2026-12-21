extends Node3D
const GAVEL:=preload("res://art/lex_theatre/jarlan-gavel.glb")
const S:=preload("res://art/surface914/surfaces.gd")
const LATCH:=preload("res://sound/retro1358/Frozen-Bubble-2002/typewriter.wav")
const RING:=preload("res://sound/retro1358/Wesnoth-2005/bell.wav")
var world:Node3D
var pivot:Node3D
var shoe:Node3D
var model:Node3D
var lamp:OmniLight3D
var click:AudioStreamPlayer3D
var knock:AudioStreamPlayer3D
var ring:AudioStreamPlayer3D
var last:float=-10.

func block(parent:Node3D,p:Vector3,s:Vector3,c:String,role:String)->MeshInstance3D:
 var mesh:MeshInstance3D=world.part(parent,p,s,c)
 mesh.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 S.apply(mesh.material_override,role,1.08)
 return mesh

func fit(room:Node3D,w:Node3D)->void:
 name="DictionaryReplyMechanism"
 world=w
 room.add_child(self)
 position=Vector3(0.,0.,-.97)
 rotation.y=-.47
 block(self,Vector3(0.,.11,-.26),Vector3(.66,.22,.71),"665049","wood")
 for side in [-1,1]:
  block(self,Vector3(.215*side,.83,0.),Vector3(.115,1.51,.19),"79604d","wood")
  block(self,Vector3(.217*side,1.56,0.),Vector3(.139,.225,.245),"8d6d4d","metal")
 pivot=Node3D.new()
 add_child(pivot)
 pivot.position.y=1.56
 var spindle:=block(pivot,Vector3.ZERO,Vector3.ONE,"ac9265","metal")
 var pin:=CylinderMesh.new()
 pin.top_radius=.058
 pin.bottom_radius=.058
 pin.height=.54
 pin.radial_segments=12
 spindle.mesh=pin
 spindle.rotation.z=PI*.5
 model=GAVEL.instantiate()
 pivot.add_child(model)
 # Align the model's real handle grip to the yoke pin (not the asset origin).
 var grip:=Vector3(-.242,-.222,.576)
 var toward_head:=(Vector3(.041,.032,-.096)-grip).normalized()
 var xform:=Basis(Quaternion(toward_head,Vector3.FORWARD)).scaled(Vector3.ONE*1.14)
 model.transform=Transform3D(xform,-(xform*grip))
 for candidate in model.find_children("*","MeshInstance3D",true,false):
  var mesh:=candidate as MeshInstance3D
  for i in mesh.mesh.get_surface_count():
   var src:=mesh.mesh.surface_get_material(i) as StandardMaterial3D
   var m:=src.duplicate() as StandardMaterial3D
   if i==0:
    S.apply(m,"wood",1.20)
    m.uv1_triplanar=true
    m.albedo_color=Color("ad6d47")
   else:
    S.apply(m,"metal",1.24)
    m.albedo_color=Color("b29361")
    m.metallic=.55
   mesh.set_surface_override_material(i,m)
 shoe=Node3D.new()
 add_child(shoe)
 shoe.position=Vector3(0.,.84,-.71)
 block(self,Vector3(0.,.418,-.71),Vector3(.38,.84,.40),"6c5447","wood")
 block(shoe,Vector3(0.,.002,0.),Vector3(.54,.085,.38),"9b7457","wood")
 block(shoe,Vector3(0.,.050,0.),Vector3(.47,.043,.32),"65565c","fabric")
 lamp=OmniLight3D.new()
 add_child(lamp)
 lamp.position=Vector3(-.24,2.04,.55)
 lamp.light_color=Color("ffc485")
 lamp.omni_range=2.74
 click=source(LATCH,-17.,.98)
 knock=source(LATCH,-15.,.62)
 ring=source(RING,-21.,.68)
 sample(0.)

func source(stream:AudioStream,db:float,pitch:float)->AudioStreamPlayer3D:
 var player:=AudioStreamPlayer3D.new()
 player.bus="Actions"
 player.stream=stream
 player.volume_db=db
 player.pitch_scale=pitch
 player.max_distance=12.
 player.unit_size=2.2
 player.position=Vector3(0.,1.24,-.36)
 add_child(player)
 return player

func sample(t:float)->void:
 var load_motion:=smoothstep(154.96,157.62,t)
 var swing:=smoothstep(158.57,158.71,t)
 var bounce:=smoothstep(158.71,158.87,t)*(1.-smoothstep(158.88,159.20,t))
 var store:=smoothstep(158.92,160.03,t)
 # Raised ready angle -> impact -> elastic rebound -> folded into the keyed base.
 var angle:=lerpf(-1.39,.31,load_motion)
 angle=lerpf(angle,-.48,swing)+.32*bounce
 pivot.rotation.x=lerpf(angle,-1.39,store)
 shoe.position.y=.84-.035*smoothstep(158.67,158.71,t)*(1.-smoothstep(158.72,158.94,t))
 lamp.light_energy=.17+.54*load_motion*(1.-store)+.14*bounce
 if t>last and t-last<.18:
  if last<155.26 and t>=155.26:click.play()
  if last<157.38 and t>=157.38:click.play()
  if last<158.70 and t>=158.70:knock.play()
  if last<158.745 and t>=158.745:ring.play(.14)
 elif absf(t-last)>=.18:
  for player in [click,knock,ring]:player.stop()
 last=t
