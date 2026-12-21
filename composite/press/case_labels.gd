extends RefCounted
const TYPE:=preload("res://press/type_roles.gd")

static func insert(w:Node3D,root:Node3D,p:Vector3,msg:String,width:float,em:float,role:String)->void:
 # Glued matte card in a brass rim; no change to the photographed surface.
 TYPE.part(w,root,p+Vector3(0.,0.,-.017),Vector3(width+.044,.116,.032),"8d6e48","metal")
 var card:=TYPE.part(w,root,p,Vector3(width,.089,.009),"c9b183","plaster")
 card.material_override.roughness=.97
 var l:Label3D=w.text3(Vector3.ZERO,msg,em,"302726",0.,role)
 l.reparent(root,false)
 l.position=p+Vector3(0.,0.,.007)
 l.shaded=false

static func records(w:Node3D,rack:Node3D,drawer:Node3D)->void:
 insert(w,rack,Vector3(-2.39,1.47,.113),"COUPURES",.61,.00144,"book")
 insert(w,rack,Vector3(2.39,1.47,.113),"ÉPREUVES",.61,.00144,"book")
 insert(w,drawer,Vector3(.0,-.013,.061),"04",.176,.00099,"web")

static func record(w:Node3D,holder:Node3D)->void:
 # Above the retaining rail, never over the authentic published page.
 insert(w,holder,Vector3(1.05,1.105,.019),"1975  /  P. 1850",.94,.00158,"book")
