extends Node3D
## Same Kronberg print, from the bridge letter to the reading station's
## accessory rail. The article itself and its authentic history stay unpainted.
const IMAGE=preload("res://art/references916/kronberg-aerial.jpg")
const S=preload("res://art/surface914/surfaces.gd")
const DOCK=Vector3(-1.28,.932,.15)
const MOUNT=Vector3(-.69,.99,-.11)
var letter:Node3D
var flap:MeshInstance3D
var print_carrier:Node3D
var shoe:Node3D
var guide:Node3D
var practical:OmniLight3D
func mat(tint:String,role:String,unlit:=false)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.roughness=.86
 if role!="":S.apply(m,role,.89,true)
 if unlit:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return m
func box(p:Node3D,v:Vector3,s:Vector3,m:Material)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 var b:=BoxMesh.new()
 b.size=s
 n.mesh=b
 n.material_override=m
 p.add_child(n)
 n.position=v
 return n
func prepare(w,env:Node3D)->void:
 name="ArchivePhotoPass1041"
 letter=env
 var cream:=mat("d3bd91","paper",true)
 var ink:=mat("51413b","leather")
 var bronze:=mat("a18b60","metal")
 var felt:=mat("43404a","fabric")
 flap=box(letter,Vector3(0,.026,-.049),Vector3(.326,.023,.115),cream)
 flap.hide()
 guide=Node3D.new()
 add_child(guide)
 # A narrow proof rest attached to the existing reader, below the screen.
 box(guide,Vector3(-.97,.885,-.08),Vector3(.93,.078,.304),felt)
 box(guide,Vector3(-.98,.916,.066),Vector3(.87,.014,.026),bronze)
 box(guide,Vector3(-.98,.916,-.197),Vector3(.87,.014,.026),bronze)
 box(guide,Vector3(-.69,.943,-.148),Vector3(.39,.14,.037),ink)
 box(guide,Vector3(-.67,1.067,-.138),Vector3(.14,.02,.034),bronze)
 print_carrier=Node3D.new()
 add_child(print_carrier)
 box(print_carrier,Vector3.ZERO,Vector3(.303,.142,.014),cream)
 shoe=Node3D.new()
 add_child(shoe)
 box(shoe,Vector3(0.,-.025,0.),Vector3(.193,.047,.137),ink)
 box(shoe,Vector3(0.,.012,0.036),Vector3(.143,.046,.039),bronze)
 shoe.hide()
 # This is the existing 1908 archival image. The neutral mount is a reenacted
 # prop, not an assertion about the source's provenance or an invented quote.
 var n:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(.283,.117)
 n.mesh=q
 var cropped:=ImageTexture.create_from_image(IMAGE.get_image().get_region(Rect2i(44,134,868,341)))
 var silver:=mat("fff2e0","",true)
 silver.albedo_texture=cropped
 silver.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 n.material_override=silver
 print_carrier.add_child(n)
 n.position.z=.008
 practical=w.light(Vector3(-1.24,1.47,.36),"ffe6ba",0.,1.5)
 practical.shadow_enabled=false
 print_carrier.hide()

func sample(t:float,p:Vector3,a:Vector3,fov:float)->Array:
 var active:=t>=919.75 and t<929.5
 var pickup:=smoothstep(919.75,921.02,t)
 var open:=smoothstep(921.02,921.42,t)*(1.-smoothstep(922.80,923.27,t))
 var out:=smoothstep(921.43,922.42,t)
 var across:=smoothstep(922.39,923.59,t)
 var stow:=smoothstep(926.92,928.01,t)
 var release:=smoothstep(928.04,929.45,t)
 flap.visible=active and pickup>.19
 print_carrier.visible=active and t>=921.31 and stow<.998
 shoe.visible=active and t>=921.55 and t<923.47
 var frame:=smoothstep(919.78,920.35,t)*(1.-smoothstep(928.23,929.38,t))
 guide.visible=frame>.004
 guide.position.y=-.28*(1.-frame)
 practical.light_energy=.94*smoothstep(920.45,921.19,t)*(1.-smoothstep(925.65,926.79,t))
 if not active:return [p,a,fov]
 var origin:=letter.position
 letter.position=origin.lerp(DOCK,pickup*(1.-release))
 letter.position.y+=.21*(sin(pickup*PI)+sin(release*PI))
 letter.rotation.y=-.09*(pickup-release)
 flap.rotation.x=-1.24*open
 flap.position=Vector3(0,.025+.055*sin(open*PI*.5),-.09+.04*cos(open*PI*.5))
 var slip0:=DOCK+Vector3(-.012,.03,-.024)
 var slip1:=DOCK+Vector3(.032,.21,.205)
 var release_at:=MOUNT+Vector3(0.,-.12,-.37)
 print_carrier.position=slip0.lerp(slip1,out).lerp(MOUNT,across).lerp(release_at,stow)
 print_carrier.rotation.x=lerpf(-1.42,-.19,out)+.13*across-1.11*stow
 print_carrier.rotation.z=.075*sin(across*PI)
 shoe.position=print_carrier.position+Vector3(0.,-.112,-.025)
 shoe.rotation.y=.35*sin(across*PI)
 var regard:=smoothstep(920.43,921.19,t)*(1.-smoothstep(923.52,924.18,t))
 var desk_eye:=Vector3(-.98,1.66,1.28)
 var desk_aim:=DOCK.lerp(MOUNT,across)+Vector3(-.04,.15,0.)
 return [p.lerp(desk_eye,.82*regard),a.lerp(desk_aim,.94*regard),lerpf(fov,50.,regard)]
