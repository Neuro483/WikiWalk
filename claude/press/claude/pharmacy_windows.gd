extends Node3D
## 06:52–07:32. Окна аптеки. «Чем занимаются птицы в промежутках между отправлением и прибытием»:
## за стеклом сменяются места, и в каждом стоит один и тот же голубь, как садовый гном из «Амели».
## На «вывозили на расстояние до ста километров» аптека едет, как вагон.
const DIR:="res://art/claude/windows/"
const STOPS:=[ # moment, place in the sheet, light that falls into the room
 [412.55,0,"ffe9cf"],[413.95,1,"ffd59a"],[415.25,2,"a58cff"],[416.45,3,"cfe3ff"],[417.70,4,"fff0c0"],[418.95,5,"b9c4d8"]]
const HOME_AT:=420.65
const GO:=446.35
const STOP:=452.0
var glass:MeshInstance3D
var ink:ShaderMaterial
var tourist:MeshInstance3D
var tourist_ink:ShaderMaterial
var shine:OmniLight3D

func setup()->void:
 name="PharmacyWindows"
 glass=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(10.4,5.2)
 glass.mesh=q
 ink=ShaderMaterial.new()
 var sh:=Shader.new()
 sh.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The panorama is looked up by direction, so every place has its real depth behind the frame.
uniform sampler2D places : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D field : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
uniform float place = -1.0;
uniform float before = -1.0;
uniform float slide = 1.0;
uniform float ride = 0.0;
uniform float road = 0.0;
uniform float speed = 0.0;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
vec3 look(float n,vec3 d){
 if(n<-.5)return vec3(.02,.018,.03);
 float yaw=degrees(atan(d.x,-d.z))/110.0+.5;
 float up=(37.0-degrees(asin(clamp(d.y,-1.0,1.0))))/62.0;
 vec2 c=vec2(mod(n,2.0),floor(n/2.0));
 return texture(places,(c+clamp(vec2(yaw,up),vec2(.003),vec2(.997)))/vec2(2.0,3.0)).rgb;
}
void fragment(){
 vec3 d=normalize(world-CAMERA_POSITION_WORLD);
 vec3 c;
 if(ride>.5){
  float yaw=atan(d.x,-d.z)/6.2831853+.5;
  float up=acos(clamp(d.y,-1.0,1.0))/3.14159265;
  vec3 sky=texture(field,vec2(yaw+.12+road*.00016,up)).rgb;
  c=sky;
  if(d.y<-.004){
   float t=min((world.y>-9.0?CAMERA_POSITION_WORLD.y+1.2:1.0)/(-d.y),400.0);
   vec2 g=vec2(CAMERA_POSITION_WORLD.x+d.x*t+road,CAMERA_POSITION_WORLD.z+d.z*t);
   vec3 near=vec3(0.0);
   for(int i=0;i<6;i++)near+=texture(grass,(g+vec2(float(i)*speed*.0045,0.0))*.16).rgb/6.0;
   near*=vec3(.62,.70,.50)*.85;
   c=mix(near,sky*vec3(.80,.78,.74),smoothstep(14.0,120.0,t));
  }
  // telegraph poles, the oldest metronome of a railway window
  float depth=5.4;
  float px=CAMERA_POSITION_WORLD.x+d.x*depth/max(-d.z,.05)+road;
  float py=CAMERA_POSITION_WORLD.y+d.y*depth/max(-d.z,.05);
  float cell=mod(px,17.0)-8.5;
  float blur=.07+speed*.011;
  float pole=(1.0-smoothstep(.07,.07+blur,abs(cell)))*step(py,5.2)*(.09/(.07+blur*.5));
  float sag=4.55-.55*(1.0-pow(cell/8.5,2.0));
  float wire=1.0-smoothstep(.012,.035,min(abs(py-sag),abs(py-sag-.32)));
  c=mix(c,vec3(.11,.095,.10),clamp(max(pole,wire*.75),0.0,1.0));
 }else{
  float edge=slide*1.08-.04;
  float v=UV.y;
  c=v<edge?look(place,d):look(before,d);
  c*=1.0-(1.0-smoothstep(.0,.045,abs(v-edge)))*step(slide,.999);
 }
 ALBEDO=c;
}"""
 ink.shader=sh
 ink.set_shader_parameter("places",load(DIR+"places.jpg"))
 ink.set_shader_parameter("field",load(DIR+"kloppenheim.jpg"))
 ink.set_shader_parameter("grass",load("res://press/grass_path_2.png"))
 glass.material_override=ink
 add_child(glass)
 glass.position=Vector3(0,2.6,-6.74)
 # the pigeon that has its picture taken everywhere
 tourist=MeshInstance3D.new()
 var tex:Texture2D=load("res://art/bird.png")
 var tq:=QuadMesh.new()
 tq.size=Vector2(.86,.86)
 tourist.mesh=tq
 tourist_ink=ShaderMaterial.new()
 var ts:=Shader.new()
 ts.code="""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D bird : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
void fragment(){vec4 c=texture(bird,UV);if(c.a<.5||UV.y>.955)discard;ALBEDO=c.rgb*tint.rgb;}"""
 tourist_ink.shader=ts
 tourist_ink.set_shader_parameter("bird",tex)
 tourist.material_override=tourist_ink
 add_child(tourist)
 shine=OmniLight3D.new()
 shine.omni_range=7.5
 add_child(shine)
 shine.position=Vector3(-1.2,2.4,-5.2)

func sample(film:Node,t:float)->void:
 var touring:=t>=float(STOPS[0][0]) and t<HOME_AT
 var riding:=t>=GO and t<STOP
 glass.visible=touring or riding
 tourist.visible=touring
 shine.visible=glass.visible
 if not glass.visible:return
 ink.set_shader_parameter("ride",1. if riding else 0.)
 if riding:
  var u:=t-GO
  var full:=STOP-GO
  # sets off, runs, brakes: the distance is the integral of the speed, so any frame can be asked for
  var a:=1.3
  var v:=26.
  var road:=v*(u*u*.5/a if u<a else u-a*.5)
  if u>full-1.1:
   var w:=u-(full-1.1)
   road=v*(full-1.1-a*.5)+v*(w-w*w*.5/1.1)
  var now:=v*clampf(u/a,0.,1.)*clampf((full-u)/1.1,0.,1.)
  ink.set_shader_parameter("road",road)
  ink.set_shader_parameter("speed",now)
  shine.light_color=Color("cbd4e2")
  shine.light_energy=.45
  # the joints of the rails come up through the floor
  var k:=now/v
  var joint:=fposmod(road,12.5)/12.5
  var knock:=exp(-joint*16.)+.6*exp(-fposmod(joint-.16,1.)*16.)
  film.eye.position+=Vector3(.010*sin(road*.31),.010*knock+.004*sin(road*.9),0.)*k
  film.eye.rotate_object_local(Vector3.BACK,(.0035*sin(road*.27)+.0025*knock)*k)
  return
 var i:=0
 while i<STOPS.size()-1 and t>=float(STOPS[i+1][0]):i+=1
 var since:=t-float(STOPS[i][0])
 var s:=smoothstep(0.,.17,since)
 ink.set_shader_parameter("place",float(STOPS[i][1]))
 ink.set_shader_parameter("before",float(STOPS[i-1][1]) if i>0 else -1.)
 ink.set_shader_parameter("slide",s)
 var tone:=Color(STOPS[i][2])
 shine.light_color=tone
 shine.light_energy=.95*s
 tourist_ink.set_shader_parameter("tint",tone.lerp(Color.WHITE,.35)*(.92 if i!=2 else .62))
 var hop:=absf(sin(PI*clampf(since/.32,0.,1.)))
 tourist.position=Vector3(-2.95+.05*sin(i*3.),1.42+.16*hop,-6.66)
 tourist.scale=Vector3(1. if i%2==0 else -1.,1.,1.)*(1.+.04*sin(since*3.))
 tourist.visible=s>.55
