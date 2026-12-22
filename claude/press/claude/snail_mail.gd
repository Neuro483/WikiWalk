extends Node3D
## Улиточная почта. После парада на 05:46 улитка с конвертом первой ракетной почты ползёт через весь
## фильм: площадь, голубятня, аптека, Париж, катакомбы, кино, крыши, редакторы, двор, пруд, ящик 037.
## В сцене после титров она доходит до стола. Камера её ни разу не ищет.
const DIR:="res://art/claude/post/"
const ROUTE:=[ # from, to, start, finish, height, light on her
 [347.35,355.4,Vector3(-3.42,.035,2.62),Vector3(-3.66,.035,2.16),.27,"c9cbe0"],
 [377.4,383.3,Vector3(-.50,1.228,.86),Vector3(-.98,1.228,.86),.165,"d8c6bd"],
 [403.4,420.6,Vector3(-.10,1.212,.86),Vector3(-.66,1.212,.90),.150,"d7ab86"],
 [461.4,470.6,Vector3(5.05,11.305,.02),Vector3(4.62,11.385,-.10),.30,"5f6fd0"],
 [481.2,504.,Vector3(-2.52,1.108,-1.82),Vector3(-3.02,1.056,-1.82),.20,"b98a7d"],
 [528.6,538.4,Vector3(-2.30,.02,-2.72),Vector3(-2.86,.02,-2.94),.34,"d8c3c6"],
 [566.,587.5,Vector3(-.62,1.145,-3.36),Vector3(-1.34,1.145,-3.34),.19,"b58068"],
 [643.8,651.1,Vector3(-1.70,.025,-3.60),Vector3(-2.18,.025,-3.44),.30,"7c7a92"],
 [706.6,712.7,Vector3(2.40,3.17,-1.95),Vector3(2.40,3.17,-2.62),.27,"c79a70"],
 [866.,880.,Vector3(-4.82,14.93,-22.24),Vector3(-4.68,14.93,-22.62),.24,"c5a9b8"],
 [914.2,920.4,Vector3(-3.92,.902,.82),Vector3(-4.22,.902,.76),.150,"9a86a6"],
 [974.2,979.6,Vector3(-3.16,.014,-12.92),Vector3(-3.66,.014,-13.24),.27,"a79aa8"],
 [1001.2,1006.4,Vector3(-3.18,.70,6.30),Vector3(-3.58,.70,6.36),.140,"b98f78"],
 [1019.2,1023.76,Vector3(3.30,1.925,4.24),Vector3(3.19,1.925,3.92),.21,"a5a3bd"],
 [1036.8,1040.7,Vector3(1.98,.934,.93),Vector3(1.40,.934,.96),.190,"b7bfd8"]]
var shell:MeshInstance3D
var note:MeshInstance3D
var shell_ink:ShaderMaterial
var note_ink:ShaderMaterial

func _card(tex:Texture2D)->MeshInstance3D:
 var q:=QuadMesh.new()
 q.size=Vector2(tex.get_width()/float(tex.get_height()),1.)
 var ink:=ShaderMaterial.new()
 ink.shader=preload("res://press/claude/cutout.gdshader")
 ink.set_shader_parameter("picture",tex)
 var n:=MeshInstance3D.new()
 n.mesh=q
 n.material_override=ink
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.extra_cull_margin=3.
 add_child(n)
 return n

func setup()->void:
 name="SnailMail"
 shell=_card(load(DIR+"snail.webp"))
 note=_card(load(DIR+"missile_mail_cover.jpg"))
 shell_ink=shell.material_override
 note_ink=note.material_override

func sample(film:Node,t:float)->void:
 var stage:Array=[]
 for r in ROUTE:
  if t>=float(r[0]) and t<float(r[1]):stage=r
 visible=not stage.is_empty()
 if not visible:return
 var u:=(t-float(stage[0]))/(float(stage[1])-float(stage[0]))
 # she moves the way they do: a wave runs through the foot and the body follows
 var a:Vector3=stage[2]
 var b:Vector3=stage[3]
 var pull:=.5+.5*sin(t*2.6)
 var at:=a.lerp(b,clampf(u+.012*sin(t*2.6),0.,1.))
 var high:=float(stage[4])
 var right:Vector3=film.eye.global_basis.x
 var side:=1. if right.dot(b-a)>0. else -1.
 var centre:=at+Vector3(0,high*.5*(1.-.05*pull),0)
 shell.position=centre
 shell.scale=Vector3(side*high*(1.+.10*pull),high*(1.-.05*pull),1.)
 shell_ink.set_shader_parameter("pivot",centre)
 var tone:=Color(stage[5])
 shell_ink.set_shader_parameter("tint",tone)
 note.position=centre+Vector3(-side*high*.20,high*(.14-.04*pull),.0)
 note.scale=Vector3(high*.40,high*.40,1.)
 note.rotation.z=side*.16+.03*sin(t*2.6)
 # the envelope turns round the snail, not round itself, so it never slips off the shell
 note.position=centre+Vector3(-side*high*.20,high*(.14-.04*pull),high*.05)
 note_ink.set_shader_parameter("pivot",centre)
 note_ink.set_shader_parameter("tint",tone.lerp(Color.WHITE,.12))
