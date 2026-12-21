extends RefCounted
# Optical roles for new world labels only. Historical captures stay intact.
const BOOK:=preload("res://art/type_licensed/LiberationSerif-Regular.ttf")
const WEB:=preload("res://art/type_licensed/LiberationMono-Regular.ttf")
const SIGN:=preload("res://art/type_licensed/DejaVuSansCondensed-Bold.ttf")
const SURF:=preload("res://art/surface914/surfaces.gd")

static func set_text(label:Label3D, role:String)->void:
 match role:
  "book":label.font=BOOK
  "web":label.font=WEB
  "sign":label.font=SIGN
  _:return
 label.no_depth_test=false
 label.double_sided=false
 label.shaded=role!="web"
 label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 label.alpha_cut=Label3D.ALPHA_CUT_DISCARD
 label.alpha_scissor_threshold=.23

static func part(world:Node3D,parent:Node3D,p:Vector3,s:Vector3,c:String,role:String)->MeshInstance3D:
 var mesh:MeshInstance3D=world.part(parent,p,s,c)
 mesh.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
 SURF.apply(mesh.material_override,role,1.08)
 return mesh

static func proof_margins(world:Node3D,proof:Node3D)->void:
 # Brass jaws and cloth bookboard hold the sheet clear of the type and the
 # movable comma. They surround rather than replace any existing copy.
 part(world,proof,Vector3(0.,-.307,.012),Vector3(1.48,.055,.085),"806951","wood")
 part(world,proof,Vector3(0.,.314,.012),Vector3(1.48,.050,.085),"806951","wood")
 for s in [-1,1]:
  part(world,proof,Vector3(.699*s,0.,.011),Vector3(.073,.631,.094),"695849","wood")
  for y in [-.246,.239]:
   part(world,proof,Vector3(.642*s,y,.039),Vector3(.099,.051,.035),"a99162","metal")
