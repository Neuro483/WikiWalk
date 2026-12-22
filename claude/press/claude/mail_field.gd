extends Node3D
## 05:15–05:22. Долина ящиков на ходулях. «Поднимает» — и по ней идёт волна красных флажков,
## «опускает» — и волна ложится. На названии снимка все флажки поднимаются разом:
## у обочины стоит Лиллиан и делает тот самый кадр.
const ROAD:=[Vector3(0,6,-10),Vector3(4,5,-16),Vector3(13,3,-18),Vector3(20,1,-14),Vector3(24,0,-7),Vector3(24,0,3),Vector3(19,1,10),Vector3(11,3,13)]
var flags:MultiMeshInstance3D
var seats:Array[Transform3D]=[]
var far:PackedFloat32Array=[]
var luck:PackedFloat32Array=[]
var lillian:MeshInstance3D
var flash:OmniLight3D
var burst:MeshInstance3D

func _near(p:Vector2)->Array: # distance to the road and its height there
 var best:=1e9
 var h:=0.
 for i in ROAD.size()-1:
  var a:=Vector2(ROAD[i].x,ROAD[i].z)
  var b:=Vector2(ROAD[i+1].x,ROAD[i+1].z)
  var u:=clampf((p-a).dot(b-a)/(b-a).length_squared(),0.,1.)
  var d:=p.distance_to(a.lerp(b,u))
  if d<best:
   best=d
   h=lerpf(ROAD[i].y,ROAD[i+1].y,u)
 return [best,h]

func _many(mesh:Mesh,skin:Material,count:int)->MultiMeshInstance3D:
 var m:=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.mesh=mesh
 m.instance_count=count
 var n:=MultiMeshInstance3D.new()
 n.multimesh=m
 n.material_override=skin
 n.custom_aabb=AABB(Vector3(-10,-14,-50),Vector3(90,30,110))
 add_child(n)
 return n

func _skin(tex:Texture2D,tint:Color,glow:float)->StandardMaterial3D:
 var s:=StandardMaterial3D.new()
 s.albedo_texture=tex
 s.albedo_color=tint
 s.vertex_color_use_as_albedo=true
 s.roughness=.9
 s.emission_enabled=true
 s.emission_texture=tex
 s.emission=tint
 s.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
 s.emission_energy_multiplier=glow
 return s

func setup()->void:
 name="MailField"
 var rng:=RandomNumberGenerator.new()
 rng.seed=1942
 var spots:Array[Vector3]=[]
 var tries:=0
 while spots.size()<360 and tries<12000:
  tries+=1
  var p:=Vector2(rng.randf_range(6.,60.),rng.randf_range(-36.,32.))
  var n:=_near(p)
  if n[0]<3.3 or n[0]>30.:continue
  var close:=false
  for q in spots:
   if Vector2(q.x,q.z).distance_to(p)<1.45+.04*n[0]:
    close=true
    break
  if close:continue
  var y:float=n[1]-.15+.030*n[0]+.85*sin(p.x*.31+p.y*.17)+.75*cos(p.y*.27-p.x*.11)
  spots.append(Vector3(p.x,y,p.y))
 var count:=spots.size()
 var blue:Texture2D=load("res://press/cobalt.png")
 var wood:Texture2D=load("res://press/plank_flooring_04.png")
 var bodies:=_many(load("res://press/mail.obj"),_skin(blue,Color("ffffff"),.34),count)
 var pole:=BoxMesh.new()
 pole.size=Vector3(.11,1.,.11)
 var poles:=_many(pole,_skin(wood,Color("a77a5c"),.22),count)
 var arm:=BoxMesh.new()
 arm.size=Vector3(.075,.80,.04)
 var red:=StandardMaterial3D.new()
 red.albedo_color=Color("e8402f")
 red.emission_enabled=true
 red.emission=Color("d8301f")
 red.emission_energy_multiplier=.55
 flags=_many(arm,red,count*2)
 for i in count:
  var p:=spots[i]
  var road:=_near(Vector2(p.x,p.z))
  var turn:=rng.randf()*.7+atan2(22.-p.x,-4.-p.z)
  var s:=rng.randf_range(.58,.86)
  var seat:=Transform3D(Basis(Vector3.UP,turn),p)
  seats.append(seat.scaled_local(Vector3.ONE*s))
  bodies.multimesh.set_instance_transform(i,seat*Transform3D(Basis(Vector3.RIGHT,-PI/2.).scaled(Vector3.ONE*s),Vector3(0,.48*s,0)))
  bodies.multimesh.set_instance_color(i,[Color("ffffff"),Color("dfe6ff"),Color("c4cbe0"),Color("ffe9d8")][i%4])
  var long:=p.y+11.5
  poles.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,turn).scaled(Vector3(1.,long,1.)),p-Vector3(0,long*.5,0)))
  poles.multimesh.set_instance_color(i,Color.WHITE)
  far.append(p.distance_to(Vector3(13.,4.,-17.5)))
  luck.append(rng.randf())
  flags.multimesh.set_instance_color(i*2,Color.WHITE)
  flags.multimesh.set_instance_color(i*2+1,Color.WHITE)
 # Lillian among her flowers, cut from the very photograph the film uses for her
 lillian=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(1.75,1.75)
 lillian.mesh=q
 var ink:=ShaderMaterial.new()
 ink.shader=preload("res://press/claude/cutout.gdshader")
 ink.set_shader_parameter("picture",load("res://art/claude/yard/memories.webp"))
 ink.set_shader_parameter("crop",Vector4(2./3.,.5,1./3.,.5))
 ink.set_shader_parameter("tint",Color(1.,.93,.96))
 ink.set_shader_parameter("pivot",Vector3(20.75,1.33,-8.6))
 lillian.material_override=ink
 lillian.extra_cull_margin=2.
 add_child(lillian)
 lillian.position=Vector3(20.75,1.33,-8.6)
 flash=OmniLight3D.new()
 flash.light_color=Color("fff4e0")
 flash.omni_range=26.
 flash.light_energy=0.
 add_child(flash)
 flash.position=Vector3(20.9,2.2,-8.9)
 burst=MeshInstance3D.new()
 var b:=QuadMesh.new()
 b.size=Vector2(2.6,2.6)
 burst.mesh=b
 var bm:=ShaderMaterial.new()
 var bs:=Shader.new()
 bs.code="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform float power = 0.0;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){vec2 p=(UV-vec2(.5))*2.0;float r=length(p);float s=exp(-abs(p.x)*30.0)*exp(-abs(p.y)*4.0)+exp(-abs(p.y)*30.0)*exp(-abs(p.x)*4.0);ALBEDO=vec3(1.0,.97,.9)*(exp(-r*r*22.0)*1.7+s)*power*smoothstep(1.0,.6,r);}"""
 bm.shader=bs
 burst.material_override=bm
 add_child(burst)
 burst.position=Vector3(20.72,1.80,-8.7)

func sample(t:float)->void:
 for i in seats.size():
  var d:=far[i]*.030
  var l:=luck[i]*.22
  var up:=smoothstep(314.75+d+l,315.05+d+l,t)
  up*=1.-smoothstep(316.55+d+l,316.80+d+l,t)
  up=maxf(up,smoothstep(320.02+luck[i]*.10,320.24+luck[i]*.10,t)*(1.-smoothstep(330.,331.,t)))
  up=maxf(up,smoothstep(338.6,339.,t)*(1. if luck[i]>.45 else 0.))
  var hinge:=Transform3D(Basis(Vector3.RIGHT,-(1.-up)*PI/2.+.10*sin(t*9.+i)*up*(1.-up)*4.),Vector3(.50,.36,.10))
  flags.multimesh.set_instance_transform(i*2,seats[i]*hinge*Transform3D(Basis(),Vector3(0,.40,0)))
  flags.multimesh.set_instance_transform(i*2+1,seats[i]*hinge*Transform3D(Basis.from_scale(Vector3(1.15,.36,9.5)),Vector3(0,.66,.17)))
 lillian.visible=t<330.
 var shot:=t-320.62
 var power:=0. if shot<0. else exp(-shot*9.)*smoothstep(0.,.03,shot)
 flash.light_energy=11.*power
 flash.visible=power>.003
 burst.visible=power>.01
 burst.material_override.set_shader_parameter("power",power*1.6)
