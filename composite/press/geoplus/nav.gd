extends RefCounted

const SHIP=preload("res://press/geoplus/shipwright.png")
var ship:Sprite3D
var wake:Array[MeshInstance3D]=[]

func rig(atlas:Node3D,leaf:Node3D,i:int)->void:
 var marker:=Node3D.new()
 marker.name="AtlasOutlier"+str(i)
 leaf.add_child(marker)
 marker.position=Vector3(-1.78,2.52,.033) if i==0 else Vector3(1.53,2.42,.033)
 var metal:MeshInstance3D=atlas.block(marker,Vector3.ZERO,Vector3(1.38,.29,.075),"626954" if i==0 else "654758")
 metal.material_override.albedo_texture=preload("res://press/patina.png")
 for x in [-.632,.632]:
  atlas.block(marker,Vector3(x,0,.043),Vector3(.028,.227,.011),"aa946d")
 var text:Label3D=atlas.word(Vector3.ZERO,"MORROWIND" if i==0 else "LATVERIA",.193,"f2d89e")
 text.reparent(marker,false)
 text.position=Vector3(0,0,.050)
 text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 if i==0:
  ship=Sprite3D.new()
  ship.name="CastleShipyardOriginalHoMMIII"
  marker.get_parent().add_child(ship)
  ship.texture=SHIP
  ship.hframes=8
  ship.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  ship.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  ship.alpha_scissor_threshold=.4
  ship.pixel_size=.0117
  ship.no_depth_test=false
  ship.shaded=false
  ship.hide()
  for k in 6:
   var dash:MeshInstance3D=atlas.block(leaf,Vector3.ZERO,Vector3(.103,.015,.006),"81acbb" if k<3 else "658696")
   wake.append(dash)
   dash.hide()

func play(t:float)->void:
 if not is_instance_valid(ship):return
 var across:=smoothstep(111.95,121.43,t)
 var present:=smoothstep(111.95,112.71,t)*(1.-smoothstep(120.72,121.43,t))
 ship.visible=present>.006
 ship.position=Vector3(lerpf(-2.78,-.60,across),-.756+.11*sin(across*PI)+.030*sin(t*3.1),.124)
 ship.rotation=Vector3(-.052,0,.032*sin(t*2.7))
 ship.scale=Vector3.ONE*maxf(.001,present)
 ship.frame=posmod(int((t-111.95)*10.),8)
 for k in wake.size():
  var lag:=float(k)*.073
  wake[k].visible=present>.13 and across>.036*k
  var x:=ship.position.x-.27-lag
  wake[k].position=Vector3(x,ship.position.y-.283-.016*sin(t*4.4-k*.8),.079)
  wake[k].rotation.z=.055*sin(t*4.4-k*.8)
  wake[k].scale.x=maxf(.12,present*(1.-k*.092))

func roadside(atlas:Node3D,parent:Node3D,at:float)->void:
 var stand:=Node3D.new()
 parent.add_child(stand)
 stand.name="SilentHillTurnoff"
 stand.position=Vector3(1.94,1.05,at+.9)
 stand.rotation.y=-.12
 var board:MeshInstance3D=atlas.block(stand,Vector3.ZERO,Vector3(1.10,.36,.076),"66513f")
 board.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 atlas.block(stand,Vector3(0,-.38,-.045),Vector3(.081,1.25,.092),"777368")
 var text:Label3D=atlas.word(Vector3.ZERO,"SILENT HILL",.149,"eedab3")
 text.reparent(stand,false)
 text.position=Vector3(0,.045,.045)
 text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 var arrow:Label3D=atlas.word(Vector3.ZERO,"→",.10,"eedab3")
 arrow.reparent(stand,false)
 arrow.position=Vector3(.37,-.093,.045)
