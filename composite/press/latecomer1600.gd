extends Node3D
var actor:Node3D
var motor:AnimationPlayer

func install(street:Node3D)->void:
 name="BriefcaseAcrossRain"
 street.add_child(self)
 actor=preload("res://art/latecomer1600/uplink-story-gman.glb").instantiate()
 add_child(actor)
 actor.scale=Vector3.ONE*.72
 actor.rotation.y=0.
 var players=actor.find_children("*","AnimationPlayer",true,false)
 if not players.is_empty():motor=players[0] as AnimationPlayer
 hide()

func sample(t:float)->void:
 var f=clampf((t-4.39)/2.26,0.,1.)
 visible=t>=4.39 and t<6.65
 if not visible:return
 actor.position=Vector3(lerpf(-2.87,2.95,f),-.075,-8.25+.13*sin(f*PI))
 if motor and motor.has_animation("walk"):
  if motor.current_animation!="walk":motor.play("walk")
  motor.pause()
  motor.seek(fposmod((t-4.39)*1.12,motor.get_animation("walk").length),true)
