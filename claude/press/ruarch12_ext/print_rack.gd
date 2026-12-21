extends Node3D
var light:OmniLight3D
var room:Node3D

func attach(w:Node3D):
 room=w
 name="RunetViewingShelf"
 w.add_child(self)
 position=Vector3(3.55,.0,-2.61)
 rotation.y=-.37
 var veneer=preload("res://press/plank_flooring_04.png")
 var backing=w.part(self,Vector3(0,1.58,-.045),Vector3(1.48,1.42,.09),"67514a")
 backing.material_override.albedo_texture=veneer
 for x in [-.63,.63]:
  w.part(self,Vector3(x,.72,-.102),Vector3(.095,1.44,.15),"625450").material_override.albedo_texture=veneer
 for y in [.885,1.451,2.273]:
  w.part(self,Vector3(0,y,.033),Vector3(1.51,.045,.099),"947456").material_override.albedo_texture=veneer
 mount(preload("res://press/ruarch12_ext/lurkmore-2016.jpg"),Vector3(0,1.855,.029),Vector2(.94,.69),"a28e7f")
 mount(preload("res://press/ruarch12_ext/masyanya-ep1.jpg"),Vector3(-.368,1.171,.029),Vector2(.57,.426),"a38862")
 mount(preload("res://press/ruarch12_ext/freeman-part00.jpg"),Vector3(.363,1.171,.029),Vector2(.57,.321),"92817b")
 light=w.light(position+Vector3(-.19,2.45,.49),"ffddb2",0.,1.62)
 light.shadow_enabled=false

func mount(tex:Texture2D,at:Vector3,size:Vector2,trim:String):
 var frame=room.part(self,at,Vector3(size.x+.064,size.y+.058,.035),trim)
 frame.material_override.roughness=.86
 var print=room.picture(tex,Vector3.ZERO,size)
 print.reparent(self,false)
 print.position=at+Vector3(0,0,.020)
 print.material_override.albedo_color=Color("dfd0ba")
 print.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 for x in [-1,1]:
  room.part(self,at+Vector3(x*(size.x*.5-.028),size.y*.5-.016,.028),Vector3(.029,.032,.011),"766748")

func seek(t:float):
 light.light_energy=.34*smoothstep(931.40,932.08,t)
