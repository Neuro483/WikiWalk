extends Node3D
# Absolute story-clock animation keeps seeks, free view and panoramas in agreement.
var beads:Array[MeshInstance3D]=[]
const AZIMUTH:=[.47,2.565,4.66]
const BEADS:=13

func build()->void:
 name="GravityDrivenFountain"
 var stream_shape:=SphereMesh.new()
 stream_shape.radius=.5
 stream_shape.height=1.
 stream_shape.radial_segments=6
 stream_shape.rings=3
 var mat:=StandardMaterial3D.new()
 mat.albedo_color=Color(.44,.67,.67,.82)
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.roughness=.24
 mat.metallic=.14
 mat.emission_enabled=true
 mat.emission=Color(.29,.50,.51)
 mat.emission_energy_multiplier=.095
 for i in 4*BEADS:
  var node:=MeshInstance3D.new()
  node.mesh=stream_shape
  node.material_override=mat
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(node)
  beads.append(node)

func sample(t:float)->void:
 for i in 4:
  for j in BEADS:
   var u:=fposmod(float(j)/BEADS+t*(1.46 if i==3 else 1.14)+i*.23,1.)
   var node:=beads[i*BEADS+j]
   var diameter:=.025+.016*sin(j*4.4+i*8.7)
   if i==3:
    var a:=2.49+.3*sin(j*9.15)
    var travel:=u*.49
    node.position=Vector3(cos(a)*travel,3.18+.36*4.*u*(1.-u)-u*.92,sin(a)*travel)
    node.scale=Vector3(diameter,.033+.095*abs(.45-u),diameter)
   else:
    var direction:=Vector2(cos(AZIMUTH[i]),sin(AZIMUTH[i]))
    var radius:=1.36+u*.44+.014*sin(j*7.9)
    node.position=Vector3(direction.x*radius,2.275-1.602*u*u,direction.y*radius)
    node.scale=Vector3(diameter,.042+.18*u,diameter)
