extends Node3D
## 04:46–04:57. Всё о человеке отпало, остался почтовый ящик. Темнота оказывается фотолабораторией:
## настоящие снимки сельских ящиков проявляются на верёвках и складываются в портрет Лиллиан
## на словах «во время составления его портрета». Лента из прорези ящика разворачивается в следующий мир.
const EYE:=Vector3(4.,1.55,-.53) # откуда камера уходит в следующую сцену: отсюда же напечатана панорама
const FOOT:=Vector3(3.86,0.,-1.16)
const COLS:=28
const ROWS:=25
const CARD:=Vector2(.680,.510)
const EXTRA:=250
const PRINT:="""shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D portrait : source_color, filter_linear_mipmap, repeat_disable;
uniform float clock = 0.0;
uniform float lamp = 0.0;
uniform float white = 0.0;
uniform float trim = 0.0;
uniform vec4 dark : source_color = vec4(.08,.02,.05,1.0);
uniform vec4 safe : source_color = vec4(1.0,.17,.10,1.0);
varying flat vec4 info;
varying float away;
void vertex(){
 info=INSTANCE_CUSTOM;
 float sway=(.5-VERTEX.y/.510);
 VERTEX.z+=.030*sway*sin(clock*1.25+info.w*7.0+info.x)*(1.0-white*.8);
 away=length((MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz);
}
void fragment(){
 vec2 uv=UV;
 // the finished mosaic is trimmed: white margins no longer cut her face into a lattice
 vec2 image=(uv-.5)/mix(vec2(.93,.91),vec2(1.02),info.y>=0.0?trim:0.0)+.5;
 float inside=step(0.0,image.x)*step(image.x,1.0)*step(0.0,image.y)*step(image.y,1.0);
 vec2 tile=vec2(mod(info.x,8.0),floor(info.x/8.0));
 vec3 photo=texture(atlas,(tile+clamp(image,.012,.988))/vec2(8.0,5.0)).rgb;
 float l=dot(photo,vec3(.299,.587,.114));
 vec3 c=photo;
 if(info.y>=0.0){
  // a photomosaic: every mailbox keeps its own picture, together they keep her face
  vec2 at=vec2(info.y,info.z)/vec2(28.0,25.0)+uv/vec2(28.0,25.0);
  vec3 whole=texture(portrait,at).rgb;
  whole=pow(whole,vec3(.80))*1.10;
  vec3 tone=whole*(.52+.92*l);
  c=mix(tone,photo,.13);
  l=dot(c,vec3(.299,.587,.114));
 }
 // the dark tones come up first, as in a real developer bath
 float bath=clamp((clock-info.w)/2.1,0.0,1.0);
 float seen=smoothstep(l*.75,l*.75+.32,bath*1.25);
 vec3 paper=vec3(.94,.91,.86);
 c=mix(paper,mix(paper*.98,c,seen),inside);
 if(!FRONT_FACING)c=paper*.86;
 float fall=1.0/(1.0+away*away*.012);
 float y=dot(c,vec3(.299,.587,.114));
 vec3 red=safe.rgb*(.05+.95*y)*(.30+.70*fall)*1.05;
 vec3 day=c*(.82+.18*fall);
 ALBEDO=mix(dark.rgb,mix(red,day,white),lamp);
}"""
const ROLL:="""shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D world : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 lens;
uniform float edge = 0.0;
uniform float white = 0.0;
uniform float done = 0.0;
uniform vec4 safe : source_color = vec4(1.0,.17,.10,1.0);
varying float birth;
varying vec3 ray;
void vertex(){
 birth=UV2.x;
 float curl=exp(-pow((edge-.10-birth)/.17,2.0));
 vec3 inward=normalize(lens-VERTEX);
 VERTEX+=inward*curl*.13*(1.0-done);
 ray=VERTEX-lens;
}
void fragment(){
 float d=edge-birth;
 if(d<0.0)discard;
 vec3 q=normalize(ray);
 vec2 uv=vec2(atan(q.x,-q.z)/6.28318531+.5,acos(clamp(q.y,-1.0,1.0))/3.14159265);
 vec2 gx=dFdx(uv);vec2 gy=dFdy(uv);gx.x-=round(gx.x);gy.x-=round(gy.x);
 vec3 seen=textureGrad(world,uv,gx,gy).rgb;
 float l=dot(seen,vec3(.299,.587,.114));
 float bath=clamp(d*.95,0.0,1.0);
 vec3 paper=vec3(.94,.91,.86);
 vec3 grey=mix(paper,vec3(l)*vec3(1.03,.98,.90),smoothstep(l*.55,l*.55+.40,bath));
 vec3 c=mix(grey,seen,smoothstep(.65,1.9,d));
 c=mix(c,seen,done);
 float rim=step(d,.055)*(1.0-done);
 c=mix(c,paper*1.03,rim);
 c*=1.0-.30*smoothstep(.055,.075,d)*(1.0-smoothstep(.075,.20,d))*(1.0-done);
 float y=dot(c,vec3(.299,.587,.114));
 ALBEDO=FRONT_FACING||true?mix(safe.rgb*(.06+.94*y),c,white):paper;
}"""
var w:Node3D
var cards:MultiMeshInstance3D
var ink:ShaderMaterial
var ropes:MeshInstance3D
var rope_ink:StandardMaterial3D
var roll:MeshInstance3D
var strip:MeshInstance3D
var roll_ink:ShaderMaterial
var strip_ink:ShaderMaterial
var lamp_red:OmniLight3D
var glow:MeshInstance3D
var hang:Array[Transform3D]=[]
var goal:Array[Transform3D]=[]
var start:PackedFloat32Array=[]
var bend:PackedVector3Array=[]
var total:=COLS*ROWS+EXTRA
var settled:=-1
var lantern:Node3D

func setup(world:Node3D,studio:Node)->void:
 w=world
 name="DarkroomOfUselessThings"
 _print_portrait()
 _paper()
 _strip_mesh(0.)
 lamp_red=OmniLight3D.new()
 lamp_red.light_color=Color("ff3418")
 lamp_red.omni_range=5.2
 lamp_red.light_energy=0.
 add_child(lamp_red)
 lamp_red.position=Vector3(5.05,2.75,-.85)
 lantern=studio.cast("Lantern_Wall",Vector3(5.42,2.62,-1.32),.52,-.35)
 lantern.reparent(self)
 # a wire holds the safelight, so it does not hang on nothing
 glow=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(2.6,2.6)
 glow.mesh=q
 var m:=ShaderMaterial.new()
 var s:=Shader.new()
 s.code="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
uniform float power = 0.0;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){vec2 p=(UV-vec2(.5))*2.0;float d=length(p);ALBEDO=(vec3(1.0,.42,.24)*exp(-d*d*70.0)*1.5+vec3(.85,.10,.05)*pow(max(0.0,1.0-d),3.0)*.62)*power;}"""
 m.shader=s
 glow.material_override=m
 add_child(glow)
 glow.position=Vector3(5.42,2.88,-1.22)
 hide()

func _print_portrait()->void:
 var rng:=RandomNumberGenerator.new()
 rng.seed=1942
 var seat:=Vector3(4.35,1.76,.18)
 var ahead:=(Vector3(4,1.55,-1.49)-seat).normalized()
 var yaw:=atan2(-ahead.x,-ahead.z)
 var face:=Basis(Vector3.UP,yaw)
 var axis:=seat+ahead*8.56
 var middle:=axis+face.x*-1.05+Vector3(0,-1.75,0)
 ink=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code=PRINT
 ink.shader=sh
 ink.set_shader_parameter("atlas",load("res://art/claude/darkroom/mailboxes.jpg"))
 ink.set_shader_parameter("portrait",load("res://art/claude/darkroom/portrait.jpg"))
 var quad:=QuadMesh.new()
 quad.size=CARD
 var many:=MultiMesh.new()
 many.transform_format=MultiMesh.TRANSFORM_3D
 many.use_custom_data=true
 many.mesh=quad
 many.instance_count=total
 var line_tool:=SurfaceTool.new()
 line_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var lines:=34
 var per:=int(ceil(float(total)/lines))
 var places:Array[Transform3D]=[]
 for i in lines:
  var a:=i*TAU/lines*5.+rng.randf_range(-.12,.12)
  var r:=lerpf(2.7,10.5,fposmod(i*.61803+.13,1.))
  var c:=Vector3(3.3,0,.3)+Vector3(cos(a)*r,0,sin(a)*r)
  var way:=a+PI/2.+rng.randf_range(-.45,.45)
  var along:=Vector3(cos(way),0,sin(way))
  var half:=rng.randf_range(3.4,4.9)
  var top:=2.75+.10*r+rng.randf()*1.7+(.55 if r<4. else 0.)
  var p0:=c-along*half
  for k in 13:
   var u0:=k/12.
   var u1:=(k+1)/12.
   if k==12:break
   _rope(line_tool,_sag(p0,along,half,top,u0),_sag(p0,along,half,top,u1))
  for k in per:
   var u:=(k+.5)/per
   var at:=_sag(p0,along,half,top,u)
   var turn:=Basis(Vector3.UP,-way+PI*float(k%2)+rng.randf_range(-.16,.16))*Basis(Vector3(0,0,1),rng.randf_range(-.05,.05))
   places.append(Transform3D(turn.scaled_local(Vector3.ONE*.42),at+Vector3(0,-.110,0)))
 # shuffle, so that neighbours in the portrait come from different ropes
 for i in range(places.size()-1,0,-1):
  var j:=rng.randi_range(0,i)
  var swap:=places[i]
  places[i]=places[j]
  places[j]=swap
 for i in total:
  hang.append(places[i])
  var birth:=287.0+rng.randf()*2.6+.10*places[i].origin.distance_to(EYE)
  if i<COLS*ROWS:
   var col:=i%COLS
   var row:=i/COLS
   var at:=middle+face.x*(col-COLS*.5+.5)*CARD.x+Vector3(0,(ROWS*.5-row-.5)*CARD.y,.0)
   goal.append(Transform3D(face,at))
   var look:=Vector2(col/float(COLS)-.33,row/float(ROWS)-.27).length()
   start.append(289.75+2.55*(1.-clampf(look*1.25,0.,1.))+rng.randf()*.55)
   bend.append(Vector3(rng.randf_range(-3.,3.),rng.randf_range(.3,2.6),rng.randf_range(-1.,2.6)))
   many.set_instance_custom_data(i,Color(rng.randi_range(0,39),col,row,birth))
  else:
   goal.append(hang[i])
   start.append(999.)
   bend.append(Vector3.ZERO)
   many.set_instance_custom_data(i,Color(rng.randi_range(0,39),-1,-1,birth))
  many.set_instance_transform(i,hang[i])
 cards=MultiMeshInstance3D.new()
 cards.multimesh=many
 cards.material_override=ink
 cards.custom_aabb=AABB(Vector3(-18,-9,-18),Vector3(44,24,40))
 add_child(cards)
 # the cord of the safelight goes up into the dark
 for o in [Vector3(.008,0,0),Vector3(0,0,.008)]:
  for p in [Vector3(5.42,3.10,-1.30)-o,Vector3(5.42,3.10,-1.30)+o,Vector3(5.42,11.,-1.30)+o,Vector3(5.42,3.10,-1.30)-o,Vector3(5.42,11.,-1.30)+o,Vector3(5.42,11.,-1.30)-o]:line_tool.add_vertex(p)
 ropes=MeshInstance3D.new()
 ropes.mesh=line_tool.commit()
 rope_ink=StandardMaterial3D.new()
 rope_ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 rope_ink.cull_mode=BaseMaterial3D.CULL_DISABLED
 rope_ink.disable_fog=true
 ropes.material_override=rope_ink
 add_child(ropes)

func _sag(p0:Vector3,along:Vector3,half:float,top:float,u:float)->Vector3:
 return p0+along*half*2.*u+Vector3(0,top-.34*(1.-pow(2.*u-1.,2.)),0)

func _rope(tool:SurfaceTool,a:Vector3,b:Vector3)->void:
 for o in [Vector3(0,.006,0),(b-a).normalized().cross(Vector3.UP)*.006]:
  for p in [a-o,a+o,b+o,a-o,b+o,b-o]:tool.add_vertex(p)

func _paper()->void:
 roll_ink=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code=ROLL
 roll_ink.shader=sh
 roll_ink.set_shader_parameter("world",load("res://art/claude/darkroom/next_world.jpg"))
 roll_ink.set_shader_parameter("lens",EYE)
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings:=64
 var seg:=96
 var grid:=[]
 for i in rings+1:
  var phi:=PI*pow(i/float(rings),.9)
  var far:=2.95
  if phi<PI/2.-.01:
   var ground:=(EYE.y-.012)/cos(phi)
   far=pow(pow(ground,-7.)+pow(2.95,-7.),-1./7.)
  var row:=[]
  for j in seg+1:
   var th:=TAU*j/seg
   row.append(EYE+Vector3(sin(phi)*cos(th),-cos(phi),sin(phi)*sin(th))*far)
  grid.append(row)
 for i in rings:
  for j in seg:
   for k in [[i,j],[i+1,j],[i+1,j+1],[i,j],[i+1,j+1],[i,j+1]]:
    var p:Vector3=grid[k[0]][k[1]]
    tool.set_uv2(Vector2(_birth(p),0))
    tool.add_vertex(p)
 roll=MeshInstance3D.new()
 roll.name="RollOfTheNextWorld"
 roll.mesh=tool.commit()
 roll.material_override=roll_ink
 roll.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(roll)
 strip=MeshInstance3D.new()
 strip.name="PulledFromTheSlot"
 strip_ink=roll_ink.duplicate()
 strip.material_override=strip_ink
 add_child(strip)

func _birth(p:Vector3)->float:
 return Vector2(p.x-FOOT.x,p.z-FOOT.z).length()+maxf(0.,p.y-.02)*1.12

func _strip_mesh(t:float)->void:
 var long:=1.86*smoothstep(291.15,293.05,t)
 # When the whole sheet takes over, the strip tears off and falls: the box stands clean before the cut.
 var drop:=6.2*pow(maxf(0.,t-296.02),2.)
 strip.visible=long>.02 and drop<1.62
 if not strip.visible:return
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rows:=22
 var pts:=[]
 for i in rows+1:
  var s:=long*i/rows
  var p:=Vector3(3.86,1.557,-1.462)
  var r:=.21
  if s<r*PI/2.:p+=Vector3(0,-r*(1.-cos(s/r)),r*sin(s/r))
  else:p+=Vector3(0,-r-(s-r*PI/2.),r+.09*sin((s-r*PI/2.)*1.9))
  var tip:=long-s
  p.z+=.16*exp(-tip*7.)*(1.-smoothstep(1.6,1.84,long))+.018*sin(t*3.1+s*4.)*smoothstep(.1,.8,s)*(1.-smoothstep(1.6,1.84,long))
  p.x+=.02*sin(t*2.3+s*2.)*smoothstep(.1,.8,s)
  p.y=maxf(p.y-drop*(.72+.28*s/long),.014)
  p.z+=.55*drop*(1.-s/long)*.35
  pts.append(p)
 var wide:=.215
 for i in rows:
  var a:Vector3=pts[i]
  var b:Vector3=pts[i+1]
  var o:=Vector3(wide,0,0)
  for k in [[a-o,i],[a+o,i],[b+o,i+1],[a-o,i],[b+o,i+1],[b-o,i+1]]:
   tool.set_uv2(Vector2(long*float(k[1])/rows,0))
   tool.add_vertex(k[0])
 strip.mesh=tool.commit()
 strip_ink.set_shader_parameter("edge",long+.0001)

func sample(t:float)->void:
 visible=t>=286.4 and t<296.94
 if not visible:return
 var flick:=smoothstep(286.62,286.72,t)*(1.-.75*(smoothstep(286.76,286.80,t)-smoothstep(286.86,286.90,t)))
 var lamp:=flick*(.55+.45*smoothstep(286.9,287.9,t))
 var white:=smoothstep(294.72,294.90,t)
 var dark:=Color("1f1430").lerp(Color("12040a"),smoothstep(286.4,287.6,t)).lerp(Color("15121b"),white)
 var env:Environment=w.env
 env.background_color=dark
 env.fog_light_color=dark
 env.ambient_light_color=env.ambient_light_color
 env.ambient_light_energy=lerpf(.22,.10,lamp*(1.-white))+.16*white
 ink.set_shader_parameter("clock",t)
 ink.set_shader_parameter("lamp",lamp)
 ink.set_shader_parameter("white",white)
 ink.set_shader_parameter("dark",dark)
 ink.set_shader_parameter("trim",smoothstep(293.4,294.6,t))
 rope_ink.albedo_color=dark.lerp(Color("7a1c12"),.55*lamp).lerp(Color("6f6a70"),white)
 lamp_red.light_energy=2.3*lamp*(1.-white)
 glow.material_override.set_shader_parameter("power",lamp*(1.-.85*white))
 var fall:=maxf(0.,t-295.92)
 var phase:=0 if t<289.9 else (1 if t<294.9 else (2 if fall<=0. else 3))
 if phase!=settled or phase in [1,3]:
  settled=phase
  var many:=cards.multimesh
  for i in total:
   var x:=hang[i]
   if i<COLS*ROWS:
    var f:=smoothstep(start[i],start[i]+1.75,t)
    if f>=1.:x=goal[i]
    elif f>0.:
     var g:=goal[i]
     var a:=x.origin
     var d:=g.origin
     var b:=a+Vector3(bend[i].x*.4,bend[i].y*.6,bend[i].z*.5)
     var c:=d+bend[i]
     var u:=1.-f
     var turn:=x.basis.orthonormalized().get_rotation_quaternion().slerp(g.basis.get_rotation_quaternion(),smoothstep(.15,.95,f))
     var tumble:=Basis(Vector3(bend[i].z,bend[i].x,1.).normalized(),sin(f*PI)*(2.2+bend[i].y))
     x=Transform3D((Basis(turn)*tumble).scaled_local(Vector3.ONE*lerpf(.42,1.,f)),a*u*u*u+b*3.*u*u*f+c*3.*u*f*f+d*f*f*f)
   if fall>0. and i>=COLS*ROWS:
    # the ropes are let go and everything still hanging comes down under the new ground
    x.origin.y=maxf(-.6,x.origin.y-4.9*pow(maxf(0.,fall-fposmod(i*.0137,.09)),2.))
   many.set_instance_transform(i,x)
 ropes.position.y=-4.9*fall*fall
 _strip_mesh(t)
 var edge:=1.15*smoothstep(292.85,295.4,t)*smoothstep(292.85,293.3,t)+7.4*pow(clampf((t-295.95)/.93,0.,1.),1.75)
 roll.visible=edge>.01
 roll_ink.set_shader_parameter("edge",edge)
 roll_ink.set_shader_parameter("white",white)
 roll_ink.set_shader_parameter("done",smoothstep(296.78,296.93,t))
 strip_ink.set_shader_parameter("white",white)
 strip_ink.set_shader_parameter("done",0.)
