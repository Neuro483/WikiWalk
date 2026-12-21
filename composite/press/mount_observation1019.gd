extends Node3D
const SOURCE=preload("res://art/office.jpg")
const ENTRY=preload("res://art/night917/mountweazel-entry.jpg")
const SHEET_WATER=preload("res://press/mount_water1019.gdshader")
const VIEW:=Vector3(-3.31,1.90,3.72)
const AIM:=Vector3(-.09,1.43,.05)
var world
var camera_rig:Node3D
var glass:StandardMaterial3D
var water:ShaderMaterial
var document:MeshInstance3D
var document_frame:Node3D
var archive_material:ShaderMaterial
var hydraulics:Node3D
var cap_water:ShaderMaterial
var effect_light:OmniLight3D
var lab:Node3D
var flag_live:Node3D
var flags_print:Array[Node3D]=[]
var late_strip:Node3D
var field_life:Node3D

func part(p:Node3D,at:Vector3,s:Vector3,c:String,tex:Texture2D=null)->MeshInstance3D:
 var body:MeshInstance3D=world.part(p,at,s,c)
 if tex:body.material_override.albedo_texture=tex
 return body

func ring(p:Node3D,at:Vector3,r:float,h:float,col:String)->MeshInstance3D:
 var body:=part(p,at,Vector3.ONE,col)
 var shape:=CylinderMesh.new()
 shape.height=h
 shape.top_radius=r
 shape.bottom_radius=r
 shape.radial_segments=12
 body.mesh=shape
 body.rotation.x=PI*.5
 return body

func install(w,office:bool=false):
 world=w
 name="MountObservation1019"
 var basin:=w.get_node_or_null("BasinAssembly") as Node3D
 if basin:
  for child in basin.get_children():
   if not(child is MeshInstance3D):continue
   if child.mesh is CylinderMesh and child.material_override is ShaderMaterial:
    var surface:=ShaderMaterial.new()
    surface.shader=SHEET_WATER
    surface.set_shader_parameter("portrait",SOURCE)
    var disk:=child.mesh.duplicate() as CylinderMesh
    disk.radial_segments=24
    disk.top_radius=2.19 if child.position.y<1. else 1.28
    disk.bottom_radius=disk.top_radius
    child.mesh=disk
    child.material_override=surface
    if child.position.y<1.:
     water=surface
    else:
     cap_water=surface
     cap_water.set_shader_parameter("upper",true)
   elif child.mesh is ArrayMesh:
    var wet:=ShaderMaterial.new()
    wet.shader=preload("res://press/mount_patina.gdshader")
    wet.set_shader_parameter("patina",preload("res://press/patina.png"))
    child.material_override=wet
  hydraulics=preload("res://press/mount_hydraulics.gd").new()
  basin.add_child(hydraulics)
  hydraulics.build()
  for m in w.movers:
   if m[2]=="drop" and m[0] is MeshInstance3D:m[0].layers=0
 if office:return
 field_life=preload("res://press/mount_life.gd").new()
 add_child(field_life)
 field_life.install(world)
 camera_rig=Node3D.new()
 add_child(camera_rig)
 camera_rig.position=Vector3(-2.87,0.,-1.10)
 camera_rig.rotation.y=1.02
 var wood:=preload("res://press/plank_flooring_04.png")
 var leather:=preload("res://press/bakelite.png")
 part(camera_rig,Vector3(0,1.41,0),Vector3(.59,.48,.29),"765852",wood)
 part(camera_rig,Vector3(0,1.40,.26),Vector3(.39,.35,.28),"534048",leather)
 for j in 4:
  part(camera_rig,Vector3(0,1.40,.157+j*.064),Vector3(.41-j*.032,.37-j*.020,.026),"64545a",leather)
 ring(camera_rig,Vector3(0,1.40,.415),.18,.076,"977f61")
 ring(camera_rig,Vector3(0,1.40,.455),.122,.013,"302d36")
 glass=ring(camera_rig,Vector3(0,1.40,.464),.093,.010,"576473").material_override
 glass.emission_enabled=true
 glass.emission=Color("acc8cd")
 glass.emission_energy_multiplier=0.
 glass.roughness=.28
 for j in 3:
  var leg:=part(camera_rig,Vector3(.145*sin(j*TAU/3.),.60,.14*cos(j*TAU/3.)),Vector3(.058,1.24,.058),"72594a",wood)
  leg.rotation=Vector3(-.22*cos(j*TAU/3.),0,.22*sin(j*TAU/3.))
  part(camera_rig,Vector3(.28*sin(j*TAU/3.),.036,.27*cos(j*TAU/3.)),Vector3(.085,.062,.086),"b18d59")
 document_frame=Node3D.new()
 add_child(document_frame)
 document_frame.position=Vector3(-4.05,1.17,-1.62)
 document_frame.rotation=Vector3(-.33,.12,0.)
 part(document_frame,Vector3(0,-.013,-.012),Vector3(1.47,.96,.08),"6a4840",wood)
 part(document_frame,Vector3(-.63,-.87,-.02),Vector3(.07,.62,.09),"67483c",wood)
 part(document_frame,Vector3(.63,-.87,-.02),Vector3(.07,.62,.09),"67483c",wood)
 document=MeshInstance3D.new()
 var page:=QuadMesh.new()
 page.size=Vector2(1.38,.85)
 document.mesh=page
 document_frame.add_child(document)
 document.position.z=.036
 archive_material=ShaderMaterial.new()
 archive_material.shader=preload("res://press/mount_document1019.gdshader")
 archive_material.set_shader_parameter("photo",ENTRY)
 archive_material.set_shader_parameter("negative",SOURCE)
 document.material_override=archive_material
 document_frame.hide()
 effect_light=world.light(Vector3(-2.51,2.1,-.60),"fff7dd",0.,3.2)
 lab=preload("res://press/mount_lab1045.gd").new()
 add_child(lab)
 lab.install(world,camera_rig)
 flag_live=post_flag(Vector3(-2.42,1.92,-3.48),.82)
 for at:Vector3 in [Vector3(-5.66,2.47,-3.495),Vector3(-5.66,1.65,-3.493)]:
  flags_print.append(post_flag(at,.60))

func attach_strip(mail:Node3D) -> void:
 var paper:=MeshInstance3D.new()
 late_strip=paper
 late_strip.name="PullFromPostalSlot"
 mail.add_child(late_strip)
 late_strip.position=Vector3(-.278,.037,.511)
 var printed:=StandardMaterial3D.new()
 printed.albedo_texture=preload("res://press/photo7.jpg")
 printed.albedo_color=Color("f2e7cb")
 printed.cull_mode=BaseMaterial3D.CULL_DISABLED
 printed.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 printed.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 printed.uv1_scale=Vector3(.986,.118,1.)
 printed.uv1_offset=Vector3(.007,.005,0.)
 paper.material_override=printed
 late_strip.hide()

func develop_strip(t:float)->void:
 var pull:=smoothstep(291.22,294.32,t)*(1.-smoothstep(295.36,296.56,t))
 late_strip.visible=pull>.02
 if not late_strip.visible:return
 var mesh:=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 var width:=lerpf(.20,.486,pull)
 for row in 9:
  for k in [0,1,2,2,1,3]:
   var u:float=float((k+1)%2)
   var v:float=float(row+int(k>=2))/9.
   mesh.set_uv(Vector2(u,v))
   var curl:=sin(v*PI*.86)*.22*pull
   var x:float=(u-.5)*width-.13*pull*v
   mesh.add_vertex(Vector3(x,-.64*pull*v,.014+curl+.042*pull*v))
 mesh.generate_normals()
 late_strip.mesh=mesh.commit()

func post_flag(at:Vector3,sz:float)->Node3D:
 var pivot:=Node3D.new()
 add_child(pivot)
 pivot.position=at
 part(self,at-Vector3(0.,0.,.111),Vector3(.094,.084,.257),"9d7857")
 part(pivot,Vector3(0,.15*sz,.0),Vector3(.037,.30*sz,.036),"a74d41")
 part(pivot,Vector3(.066*sz,.282*sz,0),Vector3(.153*sz,.083*sz,.040),"bb483a")
 return pivot

func sample(t:float,office:bool=false) -> void:
 if hydraulics:hydraulics.sample(t)
 var cool:=smoothstep(254.9,263.3,t)*.86 if office else 0.
 if cap_water:
  cap_water.set_shader_parameter("clock",t)
  cap_water.set_shader_parameter("cool_field",cool)
 if water:
  var portrait:float=smoothstep(198.0,198.8,t)*(1.-smoothstep(200.75,201.65,t)) if not office else 0.
  var repeat:float=smoothstep(269.8,270.75,t)*(1.-smoothstep(271.58,272.42,t)) if office else smoothstep(200.38,201.87,t)*(1.-smoothstep(202.58,203.55,t))
  water.set_shader_parameter("reflection",portrait)
  water.set_shader_parameter("light_path",repeat)
  water.set_shader_parameter("clock",t)
  water.set_shader_parameter("cool_field",cool)
  water.set_shader_parameter("field_light",0.0 if office else smoothstep(195.5,197.0,t)*(1.0-smoothstep(212.9,215.05,t)))
 if office:
  if late_strip:develop_strip(t)
  return
 field_life.sample(t)
 var glint:=smoothstep(195.65,196.59,t)*(1.-smoothstep(196.62,197.46,t))
 glass.emission_energy_multiplier=.20+.86*glint
 lab.sample(t)
 var beat:float=lab.FLASH_BEAT
 var burst:=smoothstep(beat-.15,beat,t)*(1.-smoothstep(beat,beat+.40,t))
 var listen:=smoothstep(214.62,215.18,t)*(1.-smoothstep(beat+.35,beat+.84,t))
 camera_rig.rotation.y=lerpf(1.02,-.26,listen)
 effect_light.light_energy=1.50*glint+1.65*burst
 document_frame.visible=t>=214.65 and t<221.60
 archive_material.set_shader_parameter("flash",burst)
 archive_material.set_shader_parameter("develop",smoothstep(beat+.20,220.40,t))
 archive_material.set_shader_parameter("passed",smoothstep(beat-.04,beat+.49,t))
 flag_live.visible=t>=207.49 and t<214.65
 flag_live.rotation.z=-1.52*(1.-smoothstep(207.70,208.30,t))
 for j in flags_print.size():
  flags_print[j].visible=t>=208.62 and t<214.65
  flags_print[j].rotation.z=-1.52*(1.-smoothstep(211.14+j*.19,211.76+j*.19,t))

func shot(t:float,eye_:Vector3,aim_:Vector3)->Array:
 var keys:Array=[
  [193.00,Vector3(-4.18,1.65,1.45),Vector3(-4.,1.22,-3.18)],
  [195.05,Vector3(-4.10,1.90,1.15),Vector3(-4.,2.04,-3.57)],
  [196.76,Vector3(-1.58,1.69,1.20),Vector3(-2.47,1.42,-.85)],
  [198.74,Vector3(-2.72,1.83,2.72),Vector3(-.74,.65,1.05)],
  [200.38,Vector3(-3.42,1.92,3.68),Vector3(-.20,1.23,.20)],
  [201.88,VIEW,AIM],
  [203.10,VIEW+Vector3(.30,.015,.04),AIM+Vector3(-.09,.025,0.)],
  [204.40,Vector3(-4.55,2.44,.05),Vector3(-4.,2.43,-3.46)]]
 if t>=214.63 and t<=221.61:
  var toward:=smoothstep(214.65,216.4,t)
  var reveal:=smoothstep(217.1,221.34,t)
  var from:=Vector3(-3.71,2.22,.39).lerp(Vector3(-3.47,1.68,.22),toward).lerp(Vector3(-3.92,1.63,-.18),reveal)
  var at:=Vector3(-3.47,1.67,-2.8).lerp(Vector3(-4.04,1.17,-1.59),toward)
  var workbench:=smoothstep(214.63,215.49,t)*(1.-smoothstep(216.32,217.15,t))
  var lens_in:=smoothstep(215.91,217.12,t)*(1.-smoothstep(lab.FLASH_BEAT+.03,lab.FLASH_BEAT+.75,t))
  from=from.lerp(Vector3(-4.27,1.93,.84),.78*workbench)
  at=at.lerp(Vector3(-5.79,1.33,-.46),workbench*.87)
  at=at.lerp(Vector3(-2.96,1.45,-.96),.78*lens_in)
  var transfer:=smoothstep(220.44,221.59,t)
  return [from.lerp(eye_,transfer),at.lerp(aim_,transfer)]
 if t<193. or t>204.42:return [eye_,aim_]
 for i in range(1,keys.size()):
  var a:Array=keys[i-1]
  var b:Array=keys[i]
  if b[0]>=t:
   var u:=smoothstep(a[0],b[0],t)
   return [a[1].lerp(b[1],u),a[2].lerp(b[2],u)]
 return [eye_,aim_]
