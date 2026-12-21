extends Node3D
## Reuse the film reader's pointer and paper. This acts in 3D, not on the viewer's HUD.
var cursor:Sprite3D
var sheet:MeshInstance3D
func setup(surface:Material)->void:
 cursor=Sprite3D.new()
 cursor.texture=preload("res://press/arrow.png")
 cursor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 cursor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 cursor.pixel_size=.044
 cursor.modulate=Color(.84,.80,.89)
 cursor.shaded=false
 add_child(cursor)
 sheet=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(2.56,1.385)
 sheet.mesh=q
 sheet.material_override=surface
 add_child(sheet)
 hide()

func sample(t:float)->void:
 visible=t>=27.85 and t<30.89
 if not visible:return
 var arrive:=smoothstep(27.85,28.64,t)
 var pull:=smoothstep(28.64,29.89,t)
 var drift:=smoothstep(29.89,30.89,t)
 var p:=Vector3(-1.87-3.46*pull,4.35+.44*pull,-34.54-1.42*pull)
 sheet.position=p+Vector3(-.72*drift,.16*drift,0)
 sheet.rotation=Vector3(-.07,-.12-.33*pull,.08-.23*pull)
 cursor.position=p+Vector3(1.71+3.16*(1.-arrive),-.63+1.4*(1.-arrive),.16)
 cursor.position+=Vector3(-.89,.31,.06)*drift
 cursor.rotation.z=-.10*pull
