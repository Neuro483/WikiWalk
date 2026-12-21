extends RefCounted
const S=preload("res://art/surface914/surfaces.gd")
var type_keys:Array[MeshInstance3D]=[]
var type_clip:Node3D
var carriage:Node3D
var scribe:Node3D

func dress(room,parent:Node3D,p:Vector3,d:Vector3,c:String,role:String)->MeshInstance3D:
 var m:MeshInstance3D=room.block(parent,p,d,c)
 m.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 S.apply(m.material_override,role,1.08)
 return m

# Same asymmetry of the sill and timber above the atlas and organ doors.
# This is a material and shape cut, not an overlay that blanks the sphere.
func gate(room:Node3D,parent:Node3D,z:float,road:bool)->void:
 var root:=Node3D.new()
 root.name="SurveyDoorToTheDictionary"
 parent.add_child(root)
 root.position.z=z
 for side in [-1,1]:
  var x:=float(side)*2.35
  dress(room,root,Vector3(x,1.66,0),Vector3(.34,3.32,.52),"77614f","wood")
  dress(room,root,Vector3(x,1.2,-.29),Vector3(.73,2.4,.43),"77706a","stone")
  dress(room,root,Vector3(x,3.04,.04),Vector3(.51,.21,.65),"8f6c50","wood")
 dress(room,root,Vector3(0,3.49,.02),Vector3(5.03,.33,.62),"74513e","wood")
 dress(room,root,Vector3(0,3.30,.16),Vector3(4.85,.075,.34),"aa8355","metal")
 if road:
  dress(room,root,Vector3(0,.224,.2),Vector3(4.76,.16,.68),"786751","stone")

func window(room:Node3D,host:Node3D)->void:
 var office:=Node3D.new()
 office.name="OpenEditorialWindow"
 host.add_child(office)
 office.position=Vector3(.10,.125,.23)
 dress(room,office,Vector3(0,0,-1.05),Vector3(4.30,1.24,.103),"896d61","plaster")
 dress(room,office,Vector3(0,-.52,-.65),Vector3(4.30,.09,1.33),"705445","wood")
 dress(room,office,Vector3(0,.61,-.65),Vector3(4.30,.10,1.33),"644a47","wood")
 for side in [-1,1]:
  dress(room,office,Vector3(2.12*side,.055,-.55),Vector3(.17,1.03,1.16),"6e5346","wood")
  dress(room,office,Vector3(1.7*side,.245,-.965),Vector3(.35,.52,.039),"b39170","wood")
  for i in 5:
   dress(room,office,Vector3(1.7*side,.42-.09*i,-.931),Vector3(.29,.016,.018),"bbb095","plaster")
 dress(room,office,Vector3(0,-.42,-.01),Vector3(4.21,.087,.34),"a58661","wood")
 dress(room,office,Vector3(0,.38,-.005),Vector3(4.33,.092,.23),"846544","wood")
 dress(room,office,Vector3(0,-.297,-.60),Vector3(1.56,.09,.66),"80634b","wood")
 var cast=preload("res://studio.gd").new()
 office.add_child(cast)
 cast.keep_original_materials=true
 scribe=cast.cast("worker",Vector3(.365,-.76,-.699),1.23,-.27)
 type_clip=Node3D.new()
 office.add_child(type_clip)
 type_clip.position=Vector3(-.31,-.23,-.395)
 var housing:=dress(room,type_clip,Vector3.ZERO,Vector3(.51,.18,.36),"5c514b","metal")
 housing.rotation.x=-.19
 var roller:=CylinderMesh.new()
 roller.radial_segments=7
 roller.top_radius=.038
 roller.bottom_radius=.038
 roller.height=.53
 carriage=Node3D.new()
 type_clip.add_child(carriage)
 var bar:=dress(room,carriage,Vector3(0,.122,-.096),Vector3.ONE,"463e42","metal")
 bar.mesh=roller
 bar.rotation.z=PI*.5
 var raw:=dress(room,carriage,Vector3(.02,.225,-.116),Vector3(.355,.235,.011),"e2d4ac","plaster")
 raw.rotation.x=-.22
 for i in 4:
  for j in 2:
   type_keys.append(dress(room,type_clip,Vector3((i-1.5)*.11,.112-.038*j,.025+.075*j),Vector3(.072,.027,.039),"b6a48b","metal"))
 var light:=OmniLight3D.new()
 office.add_child(light)
 light.position=Vector3(-.57,.46,-.22)
 light.omni_range=1.42
 light.light_color=Color("f7c89b")
 light.light_energy=.91

func type(t:float)->void:
 if not is_instance_valid(type_clip):return
 var writing:=smoothstep(171.1,172.6,t)*(1.-smoothstep(176.42,177.05,t))
 carriage.position.x=writing*lerpf(.085,-.082,fposmod((t-171.0)*.62,1.))
 carriage.position.y=.006*pow(absf(sin(t*13.)),6.)*writing
 scribe.rotation.z=.034*sin(t*5.)*writing
 for i in type_keys.size():
  type_keys[i].position.y=.112-.038*(i%2)-.024*pow(maxf(0.,cos(t*14.-i*1.94)),7.)*writing
