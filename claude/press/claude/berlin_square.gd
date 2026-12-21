extends Node3D
## 01:18–01:27. Стена осыпается вместе с фотографией, а люди, стоявшие на снимке
## 14 ноября 1989 года, остаются на своих местах: уже на сегодняшней Потсдамер-плац.
const PANO=preload("res://press/claude/panorama.gd")
const LOUSE=preload("res://press/claude/stone_louse.gd")
const MEAL=preload("res://press/claude/louse_meal.gd")
const START:=78.16
const FACE:=-3.738
const CUTOUT:="""shader_type spatial;
render_mode cull_disabled, shadows_disabled, unshaded;
uniform sampler2D people : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D board : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 air : source_color = vec4(1.0);
uniform float gain = 1.0;
void fragment(){
 vec4 c=texture(people,UV);
 if(c.a<.5)discard;
 // the back of a photograph is a back of a photograph
 vec3 back=texture(board,UV*vec2(3.0,1.5)).rgb*vec3(.72,.60,.46);
 ALBEDO=FRONT_FACING?c.rgb*gain*air.rgb:back;
}"""
const SHADE:="""shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;
uniform float dark = .5;
void fragment(){
 vec2 d=(UV-vec2(.5))*2.0;
 ALBEDO=vec3(.05,.04,.06);
 ALPHA=dark*(1.0-smoothstep(.10,1.0,length(d)));
}"""
var cast:=[
 {s=1.10,v=0,a=Vector2(-2.55,.62),b=Vector2(-1.42,2.10),go=.20,stop=1.35,fall=2.42,path=[[3.55,-1.75,-4.9],[4.7,-2.6,-7.0],[6.2,-2.5,-9.4],[9.6,-2.2,-10.3]]},
 {s=.82,v=1,a=Vector2(3.05,3.55),b=Vector2(1.75,2.72),go=.10,stop=1.55,fall=2.55,path=[[3.9,1.5,-5.3],[5.0,.6,-7.3],[6.7,1.9,-10.6],[9.6,3.4,-13.4]]},
 {s=.60,v=2,a=Vector2(.10,.48),b=Vector2(.62,1.35),go=.45,stop=1.55,fall=2.08,path=[[3.0,.9,-5.4],[4.4,1.2,-8.0],[6.8,.3,-11.4],[9.6,-1.4,-14.8]]},
 {s=1.45,v=3,a=Vector2(-6.9,1.30),b=Vector2(-6.0,2.30),go=.0,stop=1.60,fall=3.35,path=[[4.8,-5.5,-4.8],[6.6,-5.9,-6.8],[9.6,-4.6,-7.6]]},
 {s=.95,v=4,a=Vector2(6.9,.85),b=Vector2(6.1,1.9),go=.0,stop=1.75,fall=3.20,path=[[4.5,5.5,-4.7],[6.6,5.2,-6.7],[9.6,4.4,-8.2]]},
 {s=.66,v=5,run=[[0.,1.35,6.6],[1.1,.70,2.4],[2.2,.10,-1.7],[3.1,.35,-4.1],[4.5,1.0,-6.8],[6.4,1.4,-9.4],[9.6,.9,-13.0]]},
 {s=.52,v=1,run=[[0.,-1.2,5.4],[1.3,-1.5,1.3],[2.5,-.7,-2.2],[3.3,-.55,-4.4],[4.9,-.2,-7.1],[7.0,-1.1,-9.9],[9.6,-1.2,-10.2]]}]
var scans:Array[MeshInstance3D]=[]
var hosts:Array[Node3D]=[]
var shades:Array[MeshInstance3D]=[]
var pits:Array[MeshInstance3D]=[]
var tables:Array[PackedFloat32Array]=[]
var crumbs:MultiMeshInstance3D
var people:MeshInstance3D
var flash:MeshInstance3D
var flash_light:OmniLight3D

func setup(gnawers:Array,masonry:Array)->void:
 PANO.build(self,load("res://art/claude/berlin/potsdamer_platz_today.jpg"),Vector3(0,-.004,-5.2),64.,
  {lens=Vector3(0,1.66,0),low=Color("ffeede"),high=Color("d6dcff"),colour=1.22,gain=1.06,haze=Color(.93,.80,.76,.20)})
 _clad(masonry)
 var shade_shader:=Shader.new()
 shade_shader.code=SHADE
 for i in cast.size():
  var host:Node3D=gnawers[i] if i<gnawers.size() else null
  if host==null:
   host=Node3D.new()
   get_parent().add_child(host)
  for n in host.get_children():
   if n is Node3D:n.hide()
  hosts.append(host)
  host.scale=Vector3.ONE*float(cast[i].s)
  var scan=LOUSE.new()
  scan.name="GiantIsopodScan"
  host.add_child(scan)
  scan.setup("wall",cast[i].v)
  scans.append(scan)
  var shade:=MeshInstance3D.new()
  var q:=QuadMesh.new()
  q.size=Vector2(1.0,1.35)*float(cast[i].s)
  shade.mesh=q
  var m:=ShaderMaterial.new()
  m.shader=shade_shader
  shade.material_override=m
  add_child(shade)
  shades.append(shade)
  var table:=PackedFloat32Array([0.])
  var last:Vector3=_place(i,0.)[0]
  for k in range(1,200):
   var now:Vector3=_place(i,k*.05)[0]
   table.append(table[k-1]+minf(now.distance_to(last),.11*float(cast[i].s)))
   last=now
  tables.append(table)
 var pit_shader:=Shader.new()
 pit_shader.code=MEAL.PIT
 for i in 5:
  var pit:=MeshInstance3D.new()
  var plane:=PlaneMesh.new()
  plane.size=Vector2(1.5,1.5)
  pit.mesh=plane
  var m:=ShaderMaterial.new()
  m.shader=pit_shader
  m.set_shader_parameter("soil",load("res://art/claude/isopod/rock_boulder_dry.jpg"))
  m.set_shader_parameter("brick",load("res://art/claude/isopod/rock_boulder_dry.jpg"))
  m.set_shader_parameter("light_a",Color("a89c98"))
  m.set_shader_parameter("light_b",Color("a49fae"))
  pit.material_override=m
  add_child(pit)
  pit.rotation.x=PI/2.
  pits.append(pit)
 var scene:Node=load("res://art/Rock_Medium_1.gltf").instantiate()
 var rock:Mesh
 for n in scene.find_children("*","MeshInstance3D",true,false):rock=n.mesh
 scene.free()
 var skin:=StandardMaterial3D.new()
 skin.albedo_texture=load("res://art/claude/isopod/rock_boulder_dry.jpg")
 skin.uv1_triplanar=true
 skin.roughness=1.
 var many:=MultiMesh.new()
 many.transform_format=MultiMesh.TRANSFORM_3D
 many.mesh=rock
 many.instance_count=150
 crumbs=MultiMeshInstance3D.new()
 crumbs.multimesh=many
 crumbs.material_override=skin
 crumbs.custom_aabb=AABB(Vector3(-12,-1,-18),Vector3(24,8,26))
 add_child(crumbs)
 crumbs.set_meta("unit",1./maxf(rock.get_aabb().size.x,.01))
 _crowd(shade_shader)

func _clad(masonry:Array)->void:
 # The Berlin Wall was concrete, not brick. Its sides carry the real paint of December 1989.
 var concrete:=StandardMaterial3D.new()
 concrete.albedo_texture=load("res://art/claude/isopod/rock_boulder_dry.jpg")
 concrete.albedo_color=Color("d9d4cf")
 concrete.uv1_triplanar=true
 concrete.uv1_scale=Vector3.ONE*.8
 concrete.roughness=1.
 for a in masonry:
  var b:MeshInstance3D=a[0]
  var p:Vector3=a[1]
  b.material_override=concrete
  if absf(p.x)<4.03:continue
  var left:=p.x<0.
  var ink:=StandardMaterial3D.new()
  ink.albedo_texture=load("res://art/claude/berlin/wall_1dec1989.jpg" if left else "res://art/claude/berlin/wall_28dec1989.jpg")
  ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  ink.albedo_color=Color("ece4e2")
  ink.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  var wide:=7.34 if left else 13.7
  var from:=-10.73 if left else 3.96
  ink.uv1_scale=Vector3(1.117/wide,.51/4.70,1.)
  ink.uv1_offset=Vector3((p.x-.5585-from)/wide,1.-(p.y+.255)/4.70,0.)
  var face:=MeshInstance3D.new()
  var q:=QuadMesh.new()
  q.size=Vector2(1.117,.51)
  face.mesh=q
  face.material_override=ink
  b.add_child(face)
  face.position.z=.257

func _crowd(shade_shader:Shader)->void:
 var tex:Texture2D=load("res://art/claude/berlin/crowd1989.png")
 var m:=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code=CUTOUT
 m.shader=sh
 m.set_shader_parameter("people",tex)
 m.set_shader_parameter("board",load("res://art/surface914/fabric.jpg"))
 m.set_shader_parameter("gain",1.22)
 m.set_shader_parameter("air",Color("fff2ec"))
 people=MeshInstance3D.new()
 people.name="People1989"
 var q:=QuadMesh.new()
 q.size=Vector2(6.748,3.457)
 people.mesh=q
 people.material_override=m
 people.position=Vector3(-.876,1.715,-3.93)
 add_child(people)
 for i in 9:
  var s:=MeshInstance3D.new()
  var qs:=QuadMesh.new()
  qs.size=Vector2(1.35,.62)
  s.mesh=qs
  s.rotation.x=-PI/2.
  s.position=Vector3(-4.0+i*.76,.004+.0006*i,-3.99-.05*(i%3))
  var ink:=ShaderMaterial.new()
  ink.shader=shade_shader
  ink.set_shader_parameter("dark",.62)
  s.material_override=ink
  people.add_sibling(s)
  s.set_meta("crowd",true)
 # Archival caption on the verso: only somebody who looks back will read it.
 var note:=Label3D.new()
 note.text="A crowd of West German citizens gathers\nat the newly created opening in the Berlin Wall\nat Potsdamer Platz, 11/14/1989\n\nNARA 6460115 · RG 330"
 note.font=load("res://press/typewriter.ttf") if ResourceLoader.exists("res://press/typewriter.ttf") else null
 note.font_size=44
 note.pixel_size=.0036
 note.modulate=Color("2b2430")
 note.outline_size=0
 note.double_sided=false
 note.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
 people.add_child(note)
 note.position=Vector3(1.55,-.62,-.012)
 note.rotation=Vector3(0,PI,-.035)
 # The photographer on the rubbish container presses the shutter once.
 flash=MeshInstance3D.new()
 var fq:=QuadMesh.new()
 fq.size=Vector2(1.5,1.5)
 flash.mesh=fq
 var fm:=ShaderMaterial.new()
 var fs:=Shader.new()
 fs.code="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float power = 0.0;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){
 vec2 p=(UV-vec2(.5))*2.0;
 float core=exp(-dot(p,p)*26.0)*1.6;
 float ray=exp(-abs(p.x)*42.0)*exp(-abs(p.y)*4.6)+exp(-abs(p.y)*42.0)*exp(-abs(p.x)*4.6);
 ALBEDO=vec3(1.0,.97,.90)*(core+ray*.8)*power*smoothstep(1.0,.6,max(abs(p.x),abs(p.y)));
}"""
 fm.shader=fs
 flash.material_override=fm
 add_child(flash)
 flash.position=Vector3(2.16,3.28,-3.80)
 flash_light=OmniLight3D.new()
 flash_light.position=flash.position+Vector3(.2,0,.4)
 flash_light.omni_range=9.
 flash_light.light_energy=0.
 add_child(flash_light)

func _path(keys:Array,u:float)->Vector2:
 var n:=keys.size()
 var i:=0
 while i<n-2 and u>=float(keys[i+1][0]):i+=1
 var a:Array=keys[maxi(0,i-1)]
 var b:Array=keys[i]
 var c:Array=keys[i+1]
 var d:Array=keys[mini(n-1,i+2)]
 var h:=float(c[0])-float(b[0])
 var w:=clampf((u-float(b[0]))/h,0.,1.)
 var out:=Vector2()
 for k in 2:
  var m0:=(float(c[k+1])-float(a[k+1]))/maxf(.01,float(c[0])-float(a[0]))*h
  var m1:=(float(d[k+1])-float(b[k+1]))/maxf(.01,float(d[0])-float(b[0]))*h
  out[k]=(2.*w*w*w-3.*w*w+1.)*float(b[k+1])+(w*w*w-2.*w*w+w)*m0+(-2.*w*w*w+3.*w*w)*float(c[k+1])+(w*w*w-w*w)*m1
 return out

func _ground(keys:Array,u:float)->Array:
 var p:=_path(keys,u)
 var q:=_path(keys,u+.06)-_path(keys,u-.06)
 var ahead:=Vector3(q.x,0,q.y)
 if ahead.length()<.004:ahead=Vector3(0,0,-1)
 ahead=ahead.normalized()
 return [Vector3(p.x,0.,p.y),Basis(Vector3.UP.cross(ahead),Vector3.UP,ahead)]

func _place(i:int,u:float)->Array: # position, basis
 var c:Dictionary=cast[i]
 if c.has("run"):return _ground(c.run,u)
 var climb:=smoothstep(float(c.go),float(c.stop),u)
 var p:Vector2=(c.a as Vector2).lerp(c.b,climb)
 var way:Vector2=((c.b as Vector2)-(c.a as Vector2)).normalized()
 way=way.rotated(.34*sin(u*2.3+i)*(1.-smoothstep(float(c.stop)-.4,float(c.stop),u))+.10*sin(u*3.1+i*2.)*climb)
 var f:=Vector3(way.x,way.y,0)
 var wall:=Basis(Vector3(0,0,1).cross(f),Vector3(0,0,1),f)
 var at:=Vector3(p.x,p.y,FACE)
 var late:=u-float(c.fall)
 if late<=0.:return [at,wall]
 var hang:=sqrt(2.*p.y/9.8)
 var keys:Array=[[float(c.fall)+hang,p.x+.10*(1. if i%2 else -1.),FACE+.42]]
 keys.append_array(c.path)
 var run:=_ground(keys,maxf(u,float(c.fall)+hang))
 if late<hang:
  var w:=late/hang
  at=Vector3(lerpf(p.x,run[0].x,w),p.y-4.9*late*late,FACE+.42*w)
  return [at,Basis(wall.get_rotation_quaternion().slerp((run[1] as Basis).get_rotation_quaternion(),smoothstep(0.,1.,w)))]
 var hop:=late-hang
 (run[0] as Vector3).y+=0.
 var lifted:Vector3=run[0]
 lifted.y+=.10*exp(-hop*7.)*absf(sin(hop*17.))
 return [lifted,run[1]]

func mouth(i:int,u:float)->Vector3:
 var p:=_place(i,u)
 return p[0]+(p[1] as Basis)*Vector3(0.,.09,.53)*float(cast[i].s)

func gnawing(i:int,u:float)->float:
 var c:Dictionary=cast[i]
 if c.has("run"):return smoothstep(7.6,8.2,u)
 return smoothstep(float(c.stop)-.25,float(c.stop),u)*(1.-smoothstep(float(c.fall)-.05,float(c.fall),u))

func sample(t:float)->void:
 var u:=t-START
 for i in cast.size():
  var c:Dictionary=cast[i]
  var where:=_place(i,u)
  var size:float=c.s
  hosts[i].visible=u>-.5
  hosts[i].transform=Transform3D((where[1] as Basis).scaled_local(Vector3.ONE*size),where[0])
  var table:=tables[i]
  var f:=clampf(u/.05,0.,float(table.size()-1))
  var k:=mini(int(f),table.size()-2)
  var eat:=gnawing(i,u)
  var nod:=.10*sin(u*3.+i*1.7)+eat*(.10+.17*sin(u*13.+i*2.))
  scans[i].pose(u+i*3.7,lerpf(table[k],table[k+1],f-k)/size,nod,.12*sin(u*1.7+i)+.14*eat*sin(u*2.9+i),maxf(.2,eat))
  # shadow on whatever the animal is standing on
  var on_wall:=not c.has("run") and u<float(c.fall)
  shades[i].visible=on_wall or c.has("run") or u>float(c.fall)+.3
  var up:=Vector3(0,0,1) if on_wall else Vector3.UP
  var fwd:Vector3=(where[1] as Basis).z
  if not on_wall:fwd=Vector3(fwd.x,0,fwd.z).normalized()
  var ground:=Vector3(where[0].x,where[0].y,FACE+.004) if on_wall else Vector3(where[0].x,.006+.001*i,where[0].z)
  shades[i].transform=Transform3D(Basis(fwd.cross(up),fwd,up),ground+fwd*.08*size)
 for i in pits.size():
  var c:Dictionary=cast[i]
  var at:=mouth(i,float(c.stop)+.2)
  pits[i].position=Vector3(at.x,at.y,FACE+.006+.0005*i)
  var gone:=1.5+.19*absf(at.x)+.24*at.y
  pits[i].visible=u<gone+.1 and u>float(c.stop)-.3
  pits[i].material_override.set_shader_parameter("bite",.40*float(c.s)*smoothstep(float(c.stop)-.2,float(c.fall)+.1,u))
 var many:=crumbs.multimesh
 var unit:float=crumbs.get_meta("unit")
 for i in many.instance_count:
  var who:=i%5
  var life:=.95
  var shift:=fposmod(i*.61803,1.)
  var s:=fposmod(u/life+shift,1.)*life
  var born:=u-s
  var size:=0.
  var place:=Vector3(0,-3,0)
  if gnawing(who,born)>.5:
   var r1:=fposmod(sin(i*12.9898+floorf(born/life+shift)*3.1)*43758.5453,1.)
   var r2:=fposmod(sin(i*78.233)*24634.6345,1.)
   var from:=mouth(who,born)
   place=from+Vector3((r1-.5)*1.3*s,.5*s-4.9*s*s,.06+(.35+r2*.8)*s)
   place.y=maxf(place.y,.02)
   size=(.025+.07*r2*r2)*unit*(1.-smoothstep(.75,.95,s))
  many.set_instance_transform(i,Transform3D(Basis(Vector3(.4,1,.2).normalized(),u*5.+i).scaled(Vector3.ONE*maxf(size,.0001)),place))
 var snap:=t-82.16
 var power:=0. if snap<0. else exp(-snap*15.)*smoothstep(0.,.02,snap)
 flash.visible=power>.01
 flash.material_override.set_shader_parameter("power",power*1.5)
 flash_light.light_energy=power*9.
