extends Node3D
# Archival excerpts inhabit the room as a playing CRT and an in-world 2D
# stage. Playback follows story clock, including seek and the pause at «Шо».
var crt:MeshInstance3D
var actor:Sprite3D
var cat_frames:Array[Texture2D]=[]
var channel_two:Array[Texture2D]=[]
var actor_frames:Array[Texture2D]=[]
var second_program:Node3D
var rack:Node3D
var turntable:Node3D
var wings:Array[Node3D]=[]
var pages:Array[Node3D]=[]
var encore:Array[Node3D]=[]
var gear:Node3D
var smaller_gear:Node3D
var index_window:Node3D
const SURF=preload("res://art/surface914/surfaces.gd")
const INDEX_SCAN=preload("res://art/dictionary915/hughes_1903_v2_scan-021.jpg")

func wood(parent:Node3D,p:Vector3,s:Vector3,c:String,role="wood")->MeshInstance3D:
 var part:=housing(parent,p,s,c)
 SURF.apply(part.material_override,role,1.08)
 return part

func housing(parent:Node3D,p:Vector3,s:Vector3,c:String)->MeshInstance3D:
 var mesh=BoxMesh.new()
 mesh.size=s
 var n=MeshInstance3D.new()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(c)
 mat.roughness=.81
 n.mesh=mesh
 n.material_override=mat
 parent.add_child(n)
 n.position=p
 return n

func instrument(room:Node3D):
 room.add_child(self)
 name="LexiconInstruments"
 var stand=Node3D.new()
 rack=stand
 add_child(stand)
 stand.position=Vector3(-1.83,1.10,-1.23)
 stand.rotation.y=.23
 housing(stand,Vector3(0,-.8,-.01),Vector3(.32,.68,.44),"544054")
 housing(stand,Vector3(0,-.49,-.09),Vector3(1.82,.095,.85),"8b6656")
 housing(stand,Vector3(0,.13,-.30),Vector3(1.68,1.24,.76),"362f39")
 housing(stand,Vector3(0,.19,.087),Vector3(1.53,1.03,.047),"6a5160")
 housing(stand,Vector3(.60,-.33,.115),Vector3(.08,.034,.022),"d4ab85")
 crt=MeshInstance3D.new()
 var surface:=QuadMesh.new()
 surface.size=Vector2(1.45,.95)
 crt.mesh=surface
 var glass:=ShaderMaterial.new()
 var raster:=Shader.new()
 raster.code="""
shader_type spatial;
render_mode unshaded;
uniform sampler2D television : source_color, filter_nearest;
uniform float gain=0.0;
uniform float rise=0.0;
uniform float clock=0.0;
void fragment() {
 float band=max(.004, rise*.51);
 float envelope=1.0-smoothstep(band*.92,band,abs(UV.y-.5));
 float raster=0.90+0.10*sin(UV.y*630.0+clock*11.0);
 vec3 phos=texture(television,UV).rgb * vec3(1.,.96,.89) * raster;
 ALBEDO=mix(vec3(.026,.023,.029),phos,gain*envelope);
}
"""
 glass.shader=raster
 crt.material_override=glass
 stand.add_child(crt)
 crt.position=Vector3(0,.20,.127)
 for j in 10:cat_frames.append(load("res://art/lex1435/cat%d.jpg"%j))
 for j in 4:channel_two.append(load("res://art/quiet0740/leek%d.png"%j))
 for j in 7:actor_frames.append(load("res://art/lex1435/funk%d.png"%j))
 actor=Sprite3D.new()
 actor.texture=actor_frames[0]
 actor.pixel_size=.0067
 actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 actor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 var stage=Node3D.new()
 turntable=stage
 add_child(stage)
 stage.position=Vector3(1.64,.35,-1.53)
 housing(stage,Vector3(0,-.163,0),Vector3(1.52,.346,.70),"54414c")
 housing(stage,Vector3(0,.014,.025),Vector3(1.43,.037,.60),"7e6359")
 housing(stage,Vector3(0,.023,.24),Vector3(1.44,.032,.05),"ceb281")
 stage.add_child(actor)
 actor.position=Vector3(0,.759,.01)
 second_bill()
 build_theatre()

 # Three original performance records on the small program lecterns.
 wall_print(preload("res://art/music1520/crazy-frog.jpg"),Vector3(2.71,2.11,-1.90),-.67,Vector2(1.03,.739),-.055)
 wall_print(preload("res://art/music1520/rick-astley.jpg"),Vector3(-2.78,2.12,-2.16),.69,Vector2(.96,.724),.032)
 wall_print(preload("res://art/music1520/run-away.jpg"),Vector3(-2.62,3.39,-3.00),.62,Vector2(.94,.94),-.039)

func wall_print(tex:Texture2D,where:Vector3,yaw:float,size:Vector2,tilt:float):
 var mount=Node3D.new()
 add_child(mount)
 mount.position=where
 mount.rotation=Vector3(0,yaw,0)
 var stem_height:=where.y-size.y*.31
 housing(mount,Vector3(0,-where.y+stem_height*.5,-.103),Vector3(.080,stem_height,.09),"715853").material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 housing(mount,Vector3(0,-where.y+.045,-.103),Vector3(.43,.079,.26),"675250")
 var panel=Node3D.new()
 mount.add_child(panel)
 panel.rotation.z=tilt
 panel.set_meta("flat_tilt",tilt)
 pages.append(panel)
 housing(panel,Vector3(0,0,-.091),Vector3(size.x*.89,size.y*.86,.156),"74605d")
 var frame=housing(panel,Vector3.ZERO,Vector3(size.x+.061,size.y+.058,.035),"a7785e")
 frame.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 var face:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=size
 face.mesh=q
 var mat:=StandardMaterial3D.new()
 mat.albedo_texture=tex
 mat.albedo_color=Color("f7dfc3")
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 face.material_override=mat
 panel.add_child(face)
 face.position.z=.019
 housing(panel,Vector3(0,size.y*.5+.013,.026),Vector3(.073,.035,.021),"6d636a")


func second_bill():
 second_program=Node3D.new()
 add_child(second_program)
 var records=[
  [preload("res://art/lexmore1610/gorillaz.jpg"),Vector3(2.63,3.31,-2.76),-.72,Vector2(.86,.605)],
  [preload("res://art/lexmore1610/khil.jpg"),Vector3(-2.66,2.18,-.89),.81,Vector2(.81,.543)]
 ]
 for row in records:
  var card=Node3D.new()
  second_program.add_child(card)
  card.position=row[1]
  card.rotation.y=row[2]
  var size:Vector2=row[3]
  var y:float=card.position.y
  housing(card,Vector3(0,-y*.5,-.06),Vector3(.067,y,.095),"806052").material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
  housing(card,Vector3(0,-y+.035,-.09),Vector3(.38,.063,.17),"675250")
  var leaf:=Node3D.new()
  card.add_child(leaf)
  encore.append(leaf)
  archive_print(leaf,row[0],Vector3.ZERO,size,"997554")

func archive_print(root:Node3D,tex:Texture2D,at:Vector3,size:Vector2,tint:String)->void:
 var holder=housing(root,at,Vector3(size.x+.054,size.y+.056,.058),tint)
 holder.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 var n:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=size
 n.mesh=q
 var mat:=StandardMaterial3D.new()
 mat.albedo_texture=tex
 mat.albedo_color=Color("f7e7d2")
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 n.material_override=mat
 root.add_child(n)
 n.position=at+Vector3(0.,0.,.030)

func editorial_extras():
 var side=Node3D.new()
 add_child(side)
 side.position=Vector3(-1.65,.50,.051)
 side.rotation.y=.27
 archive_print(side,preload("res://art/lexmore1610/button.jpg"),Vector3.ZERO,Vector2(.71,.471),"70625f")
 housing(side,Vector3(.00,-.75,-.10),Vector3(.075,1.5,.105),"68584c")
 var file=Node3D.new()
 add_child(file)
 file.position=Vector3(1.63,.43,.031)
 file.rotation.y=-.26
 archive_print(file,preload("res://art/lexmore1610/stanley.jpg"),Vector3(0,.15,0),Vector2(.68,.473),"827273")
 archive_print(file,preload("res://art/lexmore1610/room427.jpg"),Vector3(0,-.29,0),Vector2(.60,.366),"827273")
 housing(file,Vector3(.0,-.73,-.10),Vector3(.067,1.4,.098),"68584c")


func editorial(room:Node3D):
 room.add_child(self)
 editorial_extras()
 name="EditorialProof"
 position=Vector3(-2.87,1.0,-2.15)
 rotation.y=-.12
 housing(self,Vector3(0,-.5,-.05),Vector3(.54,.91,.37),"735647")
 housing(self,Vector3(0,-.06,-.11),Vector3(2.61,.08,.56),"967655")
 housing(self,Vector3(0,.55,-.19),Vector3(2.53,1.26,.29),"332a3c")
 housing(self,Vector3(0,.55,-.042),Vector3(2.41,1.17,.026),"c6a9ac")
 # Four original sprites compose a single editorial proof on shared glass.
 var cast=["sayori","natsuki","monika","yuri"]
 for i in cast.size():
  var proof=Sprite3D.new()
  proof.texture=load("res://art/lex1435/"+cast[i]+".png")
  proof.pixel_size=.00175
  proof.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  proof.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  add_child(proof)
  proof.position=Vector3((i-1.5)*.58,.55,-.019+.004*i)

 # Authentic machine captures live on three proof-sized prints clipped to the
 # lower margin of the editorial desk, not in the lead composition.
 var names=["mines","solitaire","ti83"]
 var widths=[.37,.68,.62]
 var xs=[-.78,-.20,.53]
 # A continuous backing rail clips to the bottom of the proof stand.
 # Individual prints keep their native aspect ratios.
 housing(self,Vector3(-.06,-.275,.076),Vector3(1.98,.65,.065),"6f534c")
 housing(self,Vector3(-.06,-.028,.110),Vector3(1.98,.065,.044),"b99d81")
 for i in names.size():
  var sub=Node3D.new()
  add_child(sub)
  sub.rotation.z=[.017,-.014,.016][i]
  var tex:Texture2D=load("res://art/quiet0740/"+names[i]+".png")
  var height:float=widths[i]*tex.get_height()/tex.get_width()
  sub.position=Vector3(xs[i],-.087-height*.5,.135)
  housing(sub,Vector3.ZERO,Vector3(widths[i]+.051,height+.062,.024),"c1a492")
  housing(sub,Vector3(0,height*.5+.024,.022),Vector3(.095,.046,.026),"737077")
  var print_node=Sprite3D.new()
  print_node.texture=tex
  print_node.pixel_size=widths[i]/tex.get_width()
  print_node.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  sub.add_child(print_node)
  print_node.position.z=.017

func build_theatre()->void:
 # Both leaves are fixed to hinges with floor shoes, so the closed room
 # is already present before the viewer arrives and remains when quiet.
 for i in 2:
  var side:=1.0 if i==0 else -1.0
  var x:float=[-3.04,2.77][i]
  var z:float=[-.63,-.82][i]
  var hinge:=Node3D.new()
  add_child(hinge)
  hinge.position=Vector3(x,.052,z)
  wings.append(hinge)
  wood(self,Vector3(x,.70,z-.032),Vector3(.080,1.42,.09),"87644d","metal")
  wood(self,Vector3(x,.039,z-.027),Vector3(.265,.074,.29),"534352","metal")
  var width:float=[1.93,1.70][i]
  var p:=Vector3(side*width*.5,.85,0.)
  wood(hinge,p,Vector3(width,1.68,.125),"805448")
  wood(hinge,p+Vector3(0.,-.71,.073),Vector3(width,.089,.030),"b69064")
  wood(hinge,p+Vector3(0.,.71,.073),Vector3(width,.089,.030),"ab855a")
  for row in 5:
   wood(hinge,Vector3(p.x+(row-2)*width*.165,.87,.069),Vector3(.025,1.34,.016),"463448")
  for y in [.25,1.37]:
   wood(hinge,Vector3(side*.15,y,.086),Vector3(.27,.113,.046),"5e5051","metal")
  wood(hinge,Vector3(side*(width-.19),.87,.105),Vector3(.097,.17,.047),"b38b55","metal")
 # Lift cabinet hides the stroke on a solid per-stage base; no pop from a visibility timer.
 wood(self,Vector3(-1.83,.106,-1.34),Vector3(1.84,.186,.85),"483741")
 wood(self,Vector3(1.64,.086,-1.53),Vector3(1.53,.152,.74),"594047")
 gear=drive(Vector3(-2.87,.58,-1.21),.205,10)
 smaller_gear=drive(Vector3(-2.53,.43,-1.21),.139,8)

func drive(at:Vector3,r:float,count:int)->Node3D:
 var pivot:=Node3D.new()
 add_child(pivot)
 pivot.position=at
 var hub:=wood(pivot,Vector3.ZERO,Vector3.ONE,"7d654b","metal")
 var drum:=CylinderMesh.new()
 drum.height=.085
 drum.top_radius=r*.87
 drum.bottom_radius=r*.87
 drum.radial_segments=count
 hub.mesh=drum
 hub.rotation.x=PI*.5
 for i in count:
  var a:=TAU*float(i)/count
  var tooth:=wood(pivot,Vector3(cos(a)*r,sin(a)*r,0.),Vector3(r*.41,r*.34,.083),"a48456","metal")
  tooth.rotation.z=a
 return pivot

func set_index_window(portal:Node3D)->void:
 index_window=Node3D.new()
 portal.add_child(index_window)
 index_window.position=Vector3(.0,.27,-.11)
 # The former empty browser-shaped doorway now carries a suspended real
 # facsimile, with enough space below for the opening to remain legible.
 wood(index_window,Vector3(0.,.45,-.04),Vector3(2.40,1.49,.18),"5a4944")
 for x in [-1.25,1.25]:
  wood(index_window,Vector3(x,1.16,-.03),Vector3(.041,1.38,.063),"927755","metal")
 archive_print(index_window,INDEX_SCAN,Vector3(0.,.44,.073),Vector2(.94,1.40),"ae936b")
 archive_print(index_window,preload("res://art/word.png"),Vector3(.77,.37,.075),Vector2(.51,.20),"ae936b")
 archive_print(index_window,preload("res://art/quiet0740/ti83.png"),Vector3(-.84,.39,.074),Vector2(.44,.29),"837658")

func play(t:float):
 var opening:=smoothstep(148.10,150.96,t)
 var closing:=smoothstep(165.55,168.23,t)
 var gate:=smoothstep(.0,.78,opening)*(1.-smoothstep(.37,1.,closing))
 for i in 2:
  wings[i].rotation.y=lerpf(0.,(-1.12 if i==0 else 1.14),gate)
 var lift:=smoothstep(.15,.81,opening)*(1.-smoothstep(.26,.9,closing))
 rack.position.y=lerpf(-.76,1.10,lift)
 turntable.position.y=lerpf(-.055,.35,lift)
 var exit:=smoothstep(165.39,166.89,t)
 var arrive:=smoothstep(150.23,152.22,t)
 actor.position.x=1.82*(1.-arrive)+1.62*exit
 actor.position.z=.01-.47*(1.-arrive)-.50*exit
 actor.position.y=.759+.021*absf(sin(t*13.))*(1.-smoothstep(.80,1.,arrive)+exit)
 # At the two end positions the figure is behind its wooden side wing.
 actor.visible=arrive>.03 and exit<.98
 for i in pages.size():
  var book:=smoothstep(149.70+i*.19,151.22+i*.19,t)*(1.-smoothstep(165.21+i*.13,166.94+i*.13,t))
  pages[i].rotation.x=-1.52*(1.-book)
 var premiere:=smoothstep(159.42,160.55,t)*(1.-smoothstep(165.12,166.67,t))
 for leaf in encore:
  leaf.rotation.x=-1.53*(1.-premiere)
 var hold:=157.42
 var beat:=minf(t,hold)+maxf(0.,t-159.14)
 var drive_time:=maxf(0.,minf(beat,166.52)-148.1)
 gear.rotation.z=drive_time*2.15
 smaller_gear.rotation.z=-drive_time*3.13
 var power:=smoothstep(150.05,150.88,t)*(1.-smoothstep(166.38,167.29,t))
 var spread:=smoothstep(150.12,150.59,t)*(1.-smoothstep(166.93,167.38,t))
 var material:=crt.material_override as ShaderMaterial
 material.set_shader_parameter("gain",power)
 material.set_shader_parameter("rise",spread)
 material.set_shader_parameter("clock",beat if power>.0 else 0.)
 var i:=posmod(int(floor((beat-148.)*8.)),cat_frames.size())
 var change_channel:=t>=163.71 and t<167.29
 var channel_i:=posmod(int(floor((t-163.71)*10.)),channel_two.size())
 material.set_shader_parameter("television",channel_two[channel_i] if change_channel else cat_frames[i])
 actor.texture=actor_frames[posmod(int(floor((beat-148.)*10.)),actor_frames.size())]

func editorial_play(t:float):
 visible=t>=189.5 and t<193.61
 if not visible:return
 # Withdraw the proof behind the cabinet while the camera finds the real file.
 position.y=1.0-1.38*smoothstep(192.62,193.61,t)
