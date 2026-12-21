extends Node3D
## Dry late-afternoon light catches the camera and water. A folding exposure
## stool and case imply fieldwork without inventing a person or a document.
const WOOD=preload("res://press/old_wood_floor.png")
const LEATHER=preload("res://press/bakelite.png")
var w
var courtyard:OmniLight3D
var fountain:OmniLight3D
var trail:OmniLight3D
var case_pivot:Node3D

func bit(p:Node3D,at:Vector3,s:Vector3,c:String,tex:Texture2D=null)->MeshInstance3D:
 var ob:MeshInstance3D=w.part(p,at,s,c)
 if tex:ob.material_override.albedo_texture=tex
 return ob

func install(world)->void:
 w=world
 name="MountFieldLife"
 courtyard=w.light(Vector3(-5.3,3.55,3.06),"efb36c",0.,5.8)
 courtyard.omni_attenuation=1.27
 fountain=w.light(Vector3(-.91,2.38,1.6),"ffe2a5",0.,4.7)
 fountain.omni_attenuation=1.3
 trail=w.light(Vector3(-3.90,1.83,-2.83),"e8bb7e",0.,2.15)
 trail.omni_attenuation=1.5
 var stand:=Node3D.new()
 add_child(stand)
 stand.position=Vector3(-2.87,.0,-.42)
 stand.rotation.y=.23
 for s in [-1,1]:
  var bar:=bit(stand,Vector3(s*.14,.235,0),Vector3(.036,.512,.041),"635049",WOOD)
  bar.rotation.z=-s*.22
  var other:=bit(stand,Vector3(0,.235,s*.163),Vector3(.041,.512,.036),"635049",WOOD)
  other.rotation.x=s*.22
 bit(stand,Vector3(0,.465,0),Vector3(.455,.071,.38),"745443",WOOD)
 bit(stand,Vector3(0,.523,0),Vector3(.366,.073,.279),"875734",LEATHER)
 case_pivot=Node3D.new()
 stand.add_child(case_pivot)
 case_pivot.position=Vector3(0,.55,-.13)
 bit(case_pivot,Vector3(0,0,.129),Vector3(.368,.037,.276),"916847",LEATHER)
 for x in [-.081,.081]:
  bit(case_pivot,Vector3(x,.015,.252),Vector3(.036,.021,.040),"9c845b")
 bit(stand,Vector3(0,.524,.163),Vector3(.123,.020,.021),"b09061")

func sample(t:float)->void:
 var life:=smoothstep(193.25,196.0,t)*(1.-smoothstep(212.0,215.12,t))
 var trace:=smoothstep(219.08,221.12,t)*(1.-smoothstep(227.24,229.23,t))
 courtyard.light_energy=2.35*life
 fountain.light_energy=2.68*life
 trail.light_energy=.62*trace
 case_pivot.rotation.x=-.48*smoothstep(194.5,196.85,t)*(1.-smoothstep(212.62,214.42,t))
