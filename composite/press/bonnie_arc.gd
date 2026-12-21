extends Node3D
## Same original Bonnie in two diegetic 2D quotes separated by the CCTV scene.
const CORRIDOR=preload("res://art/bonnie_arc/bonnie-corridor.png")
const SEAT=preload("res://art/bonnie_arc/bonnie-auditorium.png")
var plate:MeshInstance3D
var pigment:StandardMaterial3D
var corridor:bool

func install(w:Node3D,id:int) -> void:
 w.add_child(self)
 name="BonnieArc0807"
 corridor=id==14
 var tex:Texture2D=CORRIDOR if corridor else SEAT
 var h:=1.81 if corridor else 1.14
 var q:=QuadMesh.new()
 q.size=Vector2(float(tex.get_width())/tex.get_height()*h,h)
 plate=MeshInstance3D.new()
 plate.mesh=q
 pigment=StandardMaterial3D.new()
 pigment.albedo_texture=tex
 pigment.albedo_color=Color(1.0,1.0,1.0)
 pigment.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 pigment.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 pigment.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 plate.material_override=pigment
 add_child(plate)
 if not corridor:
  # Lower crop is hidden by the projection-facing seat back, not by painted legs.
  position=Vector3(-4.09,1.105,3.19)
  rotation.y=2.38
  rotation.z=-.035
 hide()

func sample(t:float) -> void:
 if corridor:
  var note:=smoothstep(611.52,612.49,t)*(1.-smoothstep(615.26,616.42,t))
  visible=note>.008
  if not visible:return
  position=Vector3(-2.51+.32*note,.93,-7.21)
  rotation.y=.11
  pigment.albedo_color=Color(.91,.97,1.,.86*note)
 else:
  visible=t>=650.10 and t<654.03
  if not visible:return
  var reveal:=smoothstep(650.10,651.68,t)*(1.-smoothstep(653.30,654.03,t))
  pigment.albedo_color=Color(1.03,1.10,1.27,reveal)
