extends Node3D
## An imagined red-light printing station; all images already belong to
## the exhibition. The burst is an in-world overexposure, never a reenactment.
const NEGATIVE=preload("res://press/mount_lab1045.gdshader")
const PHOTOS=[preload("res://art/Bus.jpg"),preload("res://press/photo6.jpg"),preload("res://press/photo7.jpg")]
const PLANK=preload("res://press/old_wood_floor.png")
const STONE=preload("res://press/rock_wall_02.png")
const GRAIN=preload("res://press/patina.png")
const FLASH_BEAT:=218.08
var world:Node3D
var red:OmniLight3D
var porch:SpotLight3D
var dim_bulb:StandardMaterial3D
var contact_plates:Array[MeshInstance3D]=[]
var trays:Array[MeshInstance3D]=[]
var enlarger_head:Node3D
var guides:Array[Node3D]=[]
var exposure_frame:Node3D
var dark_bloom:Node3D
var glass:ShaderMaterial
var dust:Array[Node3D]=[]

func box(p:Node3D,at:Vector3,s:Vector3,tint:String,tex:Texture2D=null)->MeshInstance3D:
 var mesh:=BoxMesh.new()
 mesh.size=s
 var item:=MeshInstance3D.new()
 var surface:=StandardMaterial3D.new()
 surface.albedo_color=Color(tint)
 surface.roughness=.91
 surface.albedo_texture=tex
 surface.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 item.material_override=surface
 item.mesh=mesh
 p.add_child(item)
 item.position=at
 return item

func photograph(parent:Node3D,at:Vector3,sz:Vector2,img:Texture2D,angled:=0.)->MeshInstance3D:
 var paper:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=sz
 paper.mesh=q
 var m:=StandardMaterial3D.new()
 m.albedo_texture=img
 m.albedo_color=Color("dfd0bc")
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.roughness=.87
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 paper.material_override=m
 parent.add_child(paper)
 paper.position=at
 paper.rotation.z=angled
 return paper

func install(w:Node3D,rig:Node3D) -> void:
 world=w
 name="MountLab1045"
 var covered:=Node3D.new()
 covered.name="DevelopingRoomRoof"
 add_child(covered)
 # Actual roof over the lab only. The courtyard and fountain stay in daylight;
 # an open strip at the front feeds the warm blind instead of a headlight.
 var topwood:=preload("res://press/plank_flooring_04.png")
 box(covered,Vector3(-5.71,3.72,-.92),Vector3(4.76,.116,3.58),"51403a",topwood)
 box(covered,Vector3(-5.70,3.85,-.94),Vector3(4.88,.153,3.63),"73615a",preload("res://art/surface914/roof.jpg"))
 for k in 7:
  var gx:float=-7.65+float(k)*.665
  box(covered,Vector3(gx,3.59,-.84),Vector3(.128,.225,3.76),"433631",topwood)
 for z in [-2.64,.82]:
  box(covered,Vector3(-5.70,3.57,z),Vector3(4.80,.246,.191),"49382f",topwood)
 # The open side is a cantilevered bay. Rear support outside the
 # exhibit's sightline; front support belongs to the lab, not the fountain.
 box(covered,Vector3(-2.87,3.55,-2.61),Vector3(1.34,.234,.192),"53453c",topwood)
 var knee:=box(covered,Vector3(-5.46,3.29,.82),Vector3(.108,.975,.123),"5d4c40",topwood)
 knee.rotation.z=-.49
 var back_knee:=box(covered,Vector3(-2.59,3.28,-2.61),Vector3(.098,.86,.122),"5d4c40",topwood)
 back_knee.rotation.z=.51
 for point:Vector3 in [Vector3(-7.93,1.81,-2.61),Vector3(-7.93,1.81,.73),Vector3(-2.22,1.81,-2.61),Vector3(-5.71,1.81,.82)]:
  var post:=box(covered,point,Vector3(.124,3.62,.144),"514338",topwood)
  post.name="LabRoofPost"
  box(covered,Vector3(point.x,.099,point.z),Vector3(.253,.191,.259),"675950",STONE)
 var bench:=Node3D.new()
 add_child(bench)
 bench.position=Vector3(-5.96,0.,-.43)
 bench.rotation.y=1.08
 var top:=box(bench,Vector3(0,.914,0),Vector3(2.94,.104,.83),"584036",PLANK)
 top.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for x in [-1.22,1.22]:
  for z in [-.31,.31]:
   box(bench,Vector3(x,.454,z),Vector3(.138,.908,.126),"4d372f",PLANK)
   box(bench,Vector3(x,.052,z),Vector3(.173,.095,.154),"594841",GRAIN)
 box(bench,Vector3(0,.732,.348),Vector3(2.84,.205,.103),"4f3c35",PLANK)
 box(bench,Vector3(0,.242,-.308),Vector3(2.64,.077,.102),"4b3331",PLANK)
 for j in 3:
  var left:float=-.86+j*.577
  var tray:=Node3D.new()
  bench.add_child(tray)
  tray.position=Vector3(left,1.007,.16)
  tray.rotation.y=.085*sin(j*2.7)
  var tint:String=["4c5450","655148","525b62"][j]
  box(tray,Vector3.ZERO,Vector3(.486,.058,.332),tint,GRAIN)
  for s in [-1,1]:
   box(tray,Vector3(s*.236,.066,0),Vector3(.029,.104,.351),tint,GRAIN)
   box(tray,Vector3(0,.066,s*.167),Vector3(.49,.104,.031),tint,GRAIN)
  var fluid:=box(tray,Vector3(0,.058,0),Vector3(.439,.004,.292),["606967","79605a","606a6e"][j])
  fluid.material_override.roughness=.27
  var wet:=photograph(tray,Vector3(.0,.062,.0),Vector2(.287,.209),PHOTOS[j])
  wet.rotation.x=-PI/2.
  wet.material_override.albedo_color=Color("9b8583")
  trays.append(wet)
  box(tray,Vector3(.143,.126,-.17),Vector3(.098,.033,.027),"ac9375",PLANK)
 # Physical enlargement head and its vertical stop; not another display.
 box(bench,Vector3(.99,.984,-.175),Vector3(.496,.088,.35),"403837",GRAIN)
 box(bench,Vector3(1.11,1.54,-.281),Vector3(.069,1.20,.065),"83716a",GRAIN)
 enlarger_head=Node3D.new()
 bench.add_child(enlarger_head)
 enlarger_head.position=Vector3(1.05,1.75,-.20)
 box(enlarger_head,Vector3(0,.0,0),Vector3(.291,.289,.207),"403839",GRAIN)
 box(enlarger_head,Vector3(0,-.061,.132),Vector3(.22,.139,.286),"685551",PLANK)
 box(enlarger_head,Vector3(0,-.159,.196),Vector3(.112,.097,.113),"413d3e",GRAIN)
 var drying:=Node3D.new()
 bench.add_child(drying)
 drying.position=Vector3(0.,2.34,-.23)
 box(drying,Vector3(0,0,-.04),Vector3(2.56,.017,.022),"968270",GRAIN)
 for s in [-1,1]:
  box(bench,Vector3(s*1.25,1.59,-.267),Vector3(.073,1.50,.075),"695245",PLANK)
 for j in 3:
  var holder:=Node3D.new()
  drying.add_child(holder)
  holder.position=Vector3(-.84+j*.69,-.21,.046)
  guides.append(holder)
  box(holder,Vector3(0,0,-.016),Vector3(.529,.392,.018),"aca296")
  contact_plates.append(photograph(holder,Vector3(0.,0.,.002),Vector2(.494,.347),PHOTOS[j],0.))
  for x in [-.164,.164]:
   box(holder,Vector3(x,.191,.018),Vector3(.061,.098,.033),"b29470",PLANK)
 var safety:=box(bench,Vector3(-1.03,1.56,.03),Vector3(.25,.182,.105),"685044",PLANK)
 dim_bulb=box(safety,Vector3(0,-.003,.062),Vector3(.165,.102,.016),"af4844").material_override
 dim_bulb.emission_enabled=true
 dim_bulb.emission=Color("ba3733")
 red=w.light(bench.to_global(Vector3(-.95,1.48,.41)),"f27058",0.,3.01)
 red.omni_attenuation=1.81
 porch=SpotLight3D.new()
 add_child(porch)
 porch.position=Vector3(-7.12,3.8,1.35)
 porch.light_color=Color("ffe0b9")
 porch.spot_range=7.85
 porch.spot_angle=40.
 porch.spot_attenuation=1.14
 porch.shadow_enabled=true
 porch.look_at(Vector3(-4.46,1.1,-.28),Vector3.UP)
 # A fixed bank of open timber slats near the source. It shapes the
 # warm spot, leaving the red practical to colour the printing area.
 var slats:=Node3D.new()
 add_child(slats)
 slats.position=Vector3(-6.97,3.41,1.13)
 slats.rotation.z=-.49
 for j in 8:
  var shutter:=box(slats,Vector3((j-3.5)*.177,0.,0.),Vector3(.083,.16,1.48),"675044",PLANK)
  shutter.rotation.z=.14
 for s in [-1,1]:
  box(slats,Vector3(s*.737,0.,0.),Vector3(.10,.18,1.55),"5b4b42",PLANK)
 # Brass iris built onto the original apparatus; all whites and smoke are
 # confined to this small prop, rather than a full-screen flash.
 exposure_frame=Node3D.new()
 rig.add_child(exposure_frame)
 exposure_frame.position=Vector3(0,1.40,.473)
 var plate:=photograph(exposure_frame,Vector3.ZERO,Vector2(.174,.174),preload("res://art/office.jpg"))
 glass=ShaderMaterial.new()
 glass.shader=NEGATIVE
 glass.set_shader_parameter("photo",preload("res://art/office.jpg"))
 plate.material_override=glass
 exposure_frame.hide()
 dark_bloom=Node3D.new()
 add_child(dark_bloom)
 dark_bloom.position=Vector3(-2.87,1.45,-1.03)
 for i in 7:
  var p:=MeshInstance3D.new()
  var plane:=QuadMesh.new()
  plane.size=Vector2(.6,.79)
  p.mesh=plane
  var d:=ShaderMaterial.new()
  d.shader=preload("res://press/mount_bloom1045.gdshader")
  d.set_shader_parameter("seed",i*.93)
  p.material_override=d
  dark_bloom.add_child(p)
  p.position=Vector3(.115*sin(i*2.3),.12*cos(i*3.1),-.06+.068*cos(i*.95))
  p.rotation.y=i*1.1904
  dust.append(p)
 dark_bloom.hide()

func sample(t:float)->void:
 var dark:=smoothstep(213.84,215.28,t)*(1.-smoothstep(220.55,221.56,t))
 red.light_energy=.24+1.64*dark
 porch.light_energy=.36+.74*(1.-dark)
 dim_bulb.emission_energy_multiplier=.26+.55*dark
 enlarger_head.position.y=1.75-.13*smoothstep(214.65,215.6,t)+.07*smoothstep(218.,219.2,t)
 for k in guides.size():
  guides[k].rotation.x=(.08+.07*dark)*sin(t*1.7+k*1.9)
  guides[k].rotation.z=.046*sin(t*1.83+k*2.3)
  trays[k].rotation.z=.033*sin(t*1.63+k)
 var flash:=smoothstep(FLASH_BEAT-.14,FLASH_BEAT,t)*(1.-smoothstep(FLASH_BEAT,FLASH_BEAT+.39,t))
 var close:=smoothstep(FLASH_BEAT-.61,FLASH_BEAT-.38,t)*(1.-smoothstep(FLASH_BEAT+.08,FLASH_BEAT+.85,t))
 exposure_frame.visible=close>.002 or flash>.002
 glass.set_shader_parameter("closure",close)
 glass.set_shader_parameter("flash",flash)
 var b:=clampf((t-FLASH_BEAT)/1.62,0.,1.)
 dark_bloom.visible=b>.002 and b<.995
 for j in dust.size():
  var p:MeshInstance3D=dust[j]
  p.position=Vector3(.28*b*sin(j*2.4),.21+.73*b+.19*b*cos(j*3.1),.16*b*sin(j*1.88))
  p.scale=Vector3.ONE*(.28+1.13*b)
  p.material_override.set_shader_parameter("opacity",.69*sin(PI*b)*(1.-.24*b))
  p.material_override.set_shader_parameter("age",b)
