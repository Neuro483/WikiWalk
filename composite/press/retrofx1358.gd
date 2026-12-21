extends Node3D
var spots:Array[MeshInstance3D]=[]
var grains:Array[MeshInstance3D]=[]
var anchor:Vector3
var zone:int
var haze_mat:ShaderMaterial
func card(pos:Vector3,size:float,tone:Color,gain:float)->MeshInstance3D:
 var q:=QuadMesh.new()
 q.size=Vector2.ONE*size
 var model:=MeshInstance3D.new()
 model.mesh=q
 model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat:=ShaderMaterial.new()
 mat.shader=preload("res://press/retrofx1358.gdshader")
 mat.set_shader_parameter("tint",tone)
 mat.set_shader_parameter("gain",gain)
 model.material_override=mat
 add_child(model)
 model.position=pos
 return model
func setup(id:int):
 zone=id
 if id==15:
  anchor=Vector3(-1.,3.59,5.86)
  spots.append(card(anchor,.43,Color("879eac"),.20))
 elif id==16:
  anchor=Vector3(1.86,2.38,-2.74)
 else:
  anchor=Vector3(-2.90,17.494,-10.65)
  spots.append(card(anchor,.68,Color("e7a365"),.30))
 for j in (20 if id==15 else 13):
  var mote=card(anchor,.025+.018*pow(sin(j*2.4),2),Color("b9ccce") if id==15 else Color("d3b48e"),.43)
  if haze_mat:mote.material_override=haze_mat
  else:haze_mat=mote.material_override
  grains.append(mote)
func sample(t:float):
 var power:=smoothstep(666.6,669.60,t)*(1.-smoothstep(674.24,674.46,t)) if zone==15 else 1.
 visible=power>.002
 if not visible:return
 haze_mat.set_shader_parameter("gain",power*(.58 if zone==15 else .49))
 for j in grains.size():
  if zone==15:
   var along:=.36+float(j)*.032
   var center=anchor.lerp(Vector3(-1.,2.65,-5.62),along)
   grains[j].position=center+Vector3(.32*sin(j*3.4+t*.6),.21*cos(j*2.04+t*.51),.21*sin(j*4.2+t*.8))
  else:
   grains[j].position=anchor+Vector3(.68*sin(j*3.4+t*.29),-.48+.57*cos(j*1.04+t*.31),.46+.47*sin(j*2.1+t*.24))
