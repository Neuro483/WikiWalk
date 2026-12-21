extends Node3D
## Story-time pointer pulls a real fingerpost off its mount, then puts it back.
var board:Node3D
var rest:Vector3
var rest_turn:Vector3
var cursor:Sprite3D
var note:Label3D
var key_bar:MeshInstance3D

func install(parent:Node3D,sign_:Node3D)->void:
 name="AtlasSignUndo"
 parent.add_child(self)
 board=sign_
 rest=board.position
 rest_turn=board.rotation
 cursor=Sprite3D.new()
 add_child(cursor)
 cursor.texture=preload("res://press/arrow.png")
 cursor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 cursor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 cursor.pixel_size=.021
 cursor.modulate=Color("f7edce")
 cursor.rotation.z=-.12
 key_bar=MeshInstance3D.new()
 var q=QuadMesh.new()
 q.size=Vector2(.59,.174)
 key_bar.mesh=q
 var card=StandardMaterial3D.new()
 card.albedo_color=Color("45374d")
 card.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 key_bar.material_override=card
 add_child(key_bar)
 
 note=Label3D.new()
 note.text="CTRL+Z"
 note.font_size=40
 note.pixel_size=.00295
 note.modulate=Color("ffe3a3")
 note.outline_size=0
 key_bar.add_child(note)
 note.position.z=.006
 sample(0.)

func sample(t:float)->void:
 if not is_instance_valid(board):return
 var grab=smoothstep(142.43,142.91,t)
 var remove=smoothstep(142.92,143.22,t)
 var undo=smoothstep(143.25,143.61,t)
 var out=smoothstep(143.8,144.23,t)
 var pull=remove*(1.-undo)
 board.position=rest+Vector3(-.31,-.92,.17)*pull
 board.rotation=rest_turn+Vector3(-.22,.11,.45)*pull
 board.visible=pull<.994
 cursor.visible=t>=142.43 and t<144.23
 cursor.position=rest+Vector3(lerpf(-1.43,.19,grab)-.29*pull-1.81*out,lerpf(.72,.18,grab)-.714*pull+.89*out,.18)
 key_bar.visible=t>=143.16 and t<143.76
 key_bar.position=rest+Vector3(1.04+.21*undo,1.30+.13*undo,.72)
