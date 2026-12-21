extends Node3D
## A physically attached pair of shutters around the existing Rick frame.
var wings:Array[Node3D]=[]
var cursor:Sprite3D

func install(reference:Sprite3D)->void:
 name="WindowClose1619"
 reference.get_parent().add_child(self)
 transform=reference.transform
 var wood=preload("res://press/plank_flooring_04.png")
 var body=StandardMaterial3D.new()
 body.albedo_texture=wood
 body.albedo_color=Color("554564")
 body.roughness=.91
 var rail=body.duplicate() as StandardMaterial3D
 rail.albedo_color=Color("766079")
 var metal=StandardMaterial3D.new()
 metal.albedo_color=Color("8a745d")
 metal.roughness=.73
 for s in [-1,1]:
  piece(self,Vector3(.906*s,0.,.04),Vector3(.072,1.235,.11),rail)
  var hinge=Node3D.new()
  add_child(hinge)
  hinge.position=Vector3(s*.87,0.,.075)
  wings.append(hinge)
  for k in 5:
   piece(hinge,Vector3(-s*(.083+float(k)*.170),0,0),Vector3(.166,1.172,.076),body)
  for y in [-.39,.38]:
   piece(hinge,Vector3(-s*.431,y,.043),Vector3(.861,.066,.032),rail)
   piece(hinge,Vector3(-s*.049,y,.062),Vector3(.13,.08,.026),metal)
  piece(hinge,Vector3(-s*.77,-.085,.06),Vector3(.059,.14,.037),metal)
 for y in [-.626,.626]:
  piece(self,Vector3(0,y,.003),Vector3(1.904,.064,.13),rail)
 cursor=Sprite3D.new()
 add_child(cursor)
 cursor.texture=preload("res://press/arrow.png")
 cursor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 cursor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 cursor.pixel_size=.027
 cursor.modulate=Color("eae2e8")
 cursor.rotation.z=-.12
 sample(0.,false)

func sample(t:float,authored:bool)->void:
 visible=authored
 if not visible:return
 var aperture:=smoothstep(20.62,21.42,t)*(1.-smoothstep(23.05,24.12,t))
 wings[0].rotation.y=-2.56*aperture
 wings[1].rotation.y=2.56*aperture
 var sweep=smoothstep(22.48,23.12,t)
 var leave=smoothstep(24.07,24.61,t)
 cursor.visible=t>=22.48 and t<24.62
 cursor.position=Vector3(lerpf(2.98,.43,sweep)+2.6*leave,lerpf(2.17,.085,sweep)+1.2*leave,.23+.06*sin(sweep*PI))
 cursor.rotation.z=lerpf(-.22,-.03,sweep)-.17*leave

func piece(parent:Node3D,pos:Vector3,d:Vector3,mat:StandardMaterial3D)->void:
 var n=MeshInstance3D.new()
 var q=BoxMesh.new()
 q.size=d
 n.mesh=q
 n.material_override=mat
 parent.add_child(n)
 n.position=pos
