extends Node3D
## Обед каменной вши: выгрызенная яма, сеть трещин и настоящая каменная крошка.
## Раньше трещины были чёрными цилиндрами и читались как паучьи лапы.
const WALK=preload("res://press/claude/louse_walk.gd")
const PIT:="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D soil : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D brick : source_color, repeat_enable, filter_linear_mipmap;
uniform float bite = 0.0;
uniform vec3 light_a : source_color = vec3(.42,.34,.47);
uniform vec3 light_b : source_color = vec3(.30,.36,.50);
varying vec3 local;
varying vec3 look;
void vertex(){
 local=VERTEX;
 look=local-(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
}
void fragment(){
 vec2 p=local.xz;
 float a=atan(p.y,p.x);
 // the edge is a row of bites, every bite is a little arc
 // two rows of bites of different width, never a cookie cutter
 float b1=abs(sin(a*4.5+1.7*sin(a+.6)));
 float b2=abs(sin(a*9.5+2.1*sin(a*2.0+1.1)));
 float teeth=.13*b1+.05*b2+.09*sin(a*2.0+.7)+.06*sin(a*3.0+2.2);
 float edge=bite*(.78+teeth);
 float r=length(p);
 if(r>edge)discard;
 // walk the view ray down into a bowl
 vec3 d=normalize(look);
 float depth=.42*bite;
 vec3 q=vec3(p.x,0.0,p.y);
 for(int i=0;i<14;i++){
  float floor_=-depth*(1.0-pow(clamp(length(q.xz)/max(edge,.001),0.0,1.0),3.2));
  if(q.y<=floor_)break;
  q+=d*(depth*.105+.004);
 }
 float down=clamp(-q.y/max(depth,.001),0.0,1.0);
 vec3 earth=texture(soil,q.xz*1.35).rgb;
 vec3 cut=texture(brick,vec2(a*1.6,q.y*3.0)).rgb;
 vec3 c=mix(cut*1.25,earth*.62,smoothstep(.12,.34,down));
 float lip=smoothstep(edge-.045,edge-.012,r);
 c=mix(c,vec3(.74,.70,.68)*cut*1.4,lip);
 float side=p.x/max(edge,.001)*.5+.5;
 ALBEDO=c*mix(light_a,light_b,side)*mix(1.55,.40,down);
}"""
const CRACK:="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float grow = 0.0;
varying float birth;
varying float across;
void vertex(){birth=UV2.x;across=UV.x;}
void fragment(){
 if(birth>grow)discard;
 float w=abs(across*2.0-1.0);
 float grain=fract(sin(dot(floor(UV.yx*vec2(61.0,9.0)),vec2(12.99,78.2)))*43758.5);
 float solid=1.0-smoothstep(.52+.30*grain,.72+.30*grain,w);
 ALBEDO=mix(vec3(.030,.018,.050),vec3(.36,.30,.34),smoothstep(.45,.9,w));
 ALPHA=solid*.94*smoothstep(birth,birth+.05,grow);
}"""
var pits:Array[MeshInstance3D]=[]
var cracks:MeshInstance3D
var chips:=[]
var dust:=[]

func setup()->void:
 var rng:=RandomNumberGenerator.new()
 rng.seed=1976 # год, когда Лорио впервые описал вошь
 var pit_shader:=Shader.new()
 pit_shader.code=PIT
 for at in [WALK.mouth_at(45.6),WALK.mouth_at(48.9)]:
  var pit:=MeshInstance3D.new()
  var plane:=PlaneMesh.new()
  plane.size=Vector2(2.2,2.2)
  pit.mesh=plane
  var m:=ShaderMaterial.new()
  m.shader=pit_shader
  m.set_shader_parameter("soil",load("res://art/surface914/ground.jpg"))
  m.set_shader_parameter("brick",load("res://art/claude/isopod/rock_boulder_dry.jpg"))
  pit.material_override=m
  add_child(pit)
  pit.position=Vector3(at.x,.0115,at.z)
  pits.append(pit)
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 _web(tool,rng,WALK.mouth_at(45.6),9,3,.55,0.,.42)
 _web(tool,rng,WALK.mouth_at(48.9),17,7,.62,.50,1.)
 cracks=MeshInstance3D.new()
 cracks.mesh=tool.commit()
 var ink:=ShaderMaterial.new()
 var crack_shader:=Shader.new()
 crack_shader.code=CRACK
 ink.shader=crack_shader
 cracks.material_override=ink
 cracks.position.y=.009
 add_child(cracks)
 var scene:Node=load("res://art/Rock_Medium_1.gltf").instantiate()
 var rock:Mesh
 for n in scene.find_children("*","MeshInstance3D",true,false):rock=n.mesh
 scene.free()
 var skin:=StandardMaterial3D.new()
 skin.albedo_texture=load("res://art/claude/isopod/rock_boulder_dry.jpg")
 skin.albedo_color=Color("d9ced6")
 skin.uv1_triplanar=true
 skin.uv1_scale=Vector3.ONE*.8
 skin.roughness=1.
 var size:=rock.get_aabb().size
 for i in 54:
  var c:=MeshInstance3D.new()
  c.mesh=rock
  c.material_override=skin
  c.scale=Vector3(rng.randf_range(.6,1.2),rng.randf_range(.45,1.),rng.randf_range(.6,1.2))*rng.randf_range(.035,.105)/maxf(size.x,.01)
  add_child(c)
  c.hide()
  chips.append({n=c,birth=44.55+rng.randf()*2.2 if i<30 else 48.1+rng.randf()*.85,a=rng.randf()*TAU,v=rng.randf_range(.45,1.7),up=rng.randf_range(1.1,2.9),spin=Vector3(rng.randf_range(-9,9),rng.randf_range(-7,7),rng.randf_range(-9,9)),mouth=0 if i<30 else 1})

func _web(tool:SurfaceTool,rng:RandomNumberGenerator,at:Vector3,rays:int,knees:int,step:float,t0:float,t1:float)->void:
 for i in rays:
  var a:=i*TAU/rays+rng.randf_range(-.16,.16)
  _ray(tool,rng,Vector3(at.x,0.,at.z)+Vector3(sin(a),0,cos(a))*.22,a,knees,step,.034,t0,t1,0)

func _ray(tool:SurfaceTool,rng:RandomNumberGenerator,p:Vector3,a:float,knees:int,step:float,wide:float,t0:float,t1:float,level:int)->void:
 var dt:=(t1-t0)/knees
 var last:=Vector3.ZERO
 for k in knees:
  a+=rng.randf_range(-.62,.62)
  var q:=p+Vector3(sin(a),0,cos(a))*step*rng.randf_range(.55,1.15)
  # each segment is itself crooked, and it narrows towards the tip
  var from:=p
  for s in 5:
   var to:=p.lerp(q,(s+1)/5.)
   if s<4:to+=Vector3(cos(a),0,-sin(a))*rng.randf_range(-.055,.055)
   var side:=(to-from).normalized().cross(Vector3.UP)
   var w0:=wide*(1.-(k+s/5.)/(knees+.4))
   var w1:=wide*(1.-(k+(s+1)/5.)/(knees+.4))
   var b0:=t0+dt*(k+s/5.)
   var b1:=t0+dt*(k+(s+1)/5.)
   var quad:=[[from-side*w0,0.,b0],[from+side*w0,1.,b0],[to+side*w1,1.,b1],[to-side*w1,0.,b1]]
   for j in [0,1,2,0,2,3]:
    tool.set_normal(Vector3.UP)
    tool.set_uv(Vector2(quad[j][1],quad[j][2]*3.+i_hash(from)))
    tool.set_uv2(Vector2(quad[j][2],0))
    tool.add_vertex(quad[j][0])
   from=to
  if level<2 and rng.randf()<.45:_ray(tool,rng,q,a+(.9 if rng.randf()<.5 else -.9),maxi(1,knees-k-2),step*.7,wide*.55,t0+dt*(k+1),t1,level+1)
  p=q

func i_hash(p:Vector3)->float:
 return fposmod(p.x*3.17+p.z*5.31,1.)

func sample(t:float)->void:
 visible=t>=44.3 and t<50.7
 if not visible:return
 var fall:=maxf(0.,t-48.84)
 pits[0].material_override.set_shader_parameter("bite",.62*smoothstep(44.55,47.0,t)*(.9+.1*floorf(t*2.4)/floorf(47.*2.4)))
 pits[1].material_override.set_shader_parameter("bite",.70*smoothstep(48.05,49.0,t))
 pits[1].position.y=.0115-5.4*fall*fall
 pits[0].visible=t<49.1
 (cracks.material_override as ShaderMaterial).set_shader_parameter("grow",.42*smoothstep(45.0,46.9,t)+.60*smoothstep(48.15,48.98,t))
 cracks.visible=t<49.0
 for c in chips:
  var n:Node3D=c.n
  var s:float=t-c.birth
  n.visible=s>0. and t<49.4
  if not n.visible:continue
  var at:Vector3=pits[c.mouth].position
  var hang:float=2.*c.up/9.8
  var h:float=minf(s,hang)
  var slide:float=c.v*(h+.16*(1.-exp(-maxf(0.,s-hang)*5.)))
  n.position=Vector3(at.x,0,at.z)+Vector3(sin(c.a),0,cos(c.a))*(.20+slide)+Vector3(0,.018+c.up*h-4.9*h*h,0)
  n.rotation=c.spin*(h+.10*(1.-exp(-maxf(0.,s-hang)*6.)))
  if t>49.0:n.position.y-=5.4*fall*fall
