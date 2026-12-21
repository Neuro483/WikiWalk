shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D rain_grain:repeat_enable,filter_linear;
uniform sampler2D sea_film:repeat_disable,filter_linear;
uniform float story = 0.0;
uniform float flare = 0.0;
varying vec3 world;
float wave_ring(vec2 p, vec2 c, float speed,float age){
 vec2 v=p-c;
 float r=length(v);
 float front=age*speed;
 return sin(68.0*(r-front))*exp(-abs(r-front)*26.0)*(1.0-age);
}
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
 vec2 uv=UV;
 vec2 p=(uv-.5)*vec2(1.0,1.42);
 float grit=texture(rain_grain,uv*1.26+vec2(.17,.61)).r;
 float shape=length(p+vec2(.045*sin(uv.y*12.1),-.031*cos(uv.x*13.4)))+(grit-.5)*.045;
 if(shape>.481) discard;
 float t=max(0.0,story-.66);
 float depth=1.0-smoothstep(.265,.479,shape);
 float ripples=0.0;
 for(int i=0;i<5;i++){
  float s=float(i);
  float a=fract(t*(.53+s*.041)+s*.216);
  vec2 center=vec2(.63*sin(s*36.15+t*.09),.55*cos(s*3.47))*.49;
  ripples+=wave_ring(p,center,.39,a);
 }
 vec2 bend=vec2(ripples,sin((p.y+t*.092)*41.0)*.43)*.019;
 float run=clamp(smoothstep(5.4,8.4,story),0.0,1.0);
 float frame=mod(floor(t*9.0),64.0);
 vec2 cell=vec2(mod(frame,8.0),floor(frame/8.0));
 vec2 film_uv=(clamp(vec2(uv.x,1.0-uv.y)+bend,vec2(.025),vec2(.975))+cell)/8.0;
 vec3 surf=texture(sea_film,film_uv).rgb;
 float strip=exp(-pow((p.x+.27+.048*sin(p.y*10.0+ripples))/.047,2.0))*
 smoothstep(-.44,-.17,p.y)*(1.0-smoothstep(.20,.42,p.y));
 vec3 amber=vec3(.39,.21,.095)*strip*(.42+.44*sin(9.0*p.y+ripples));
 float aperture=smoothstep(8.70,9.20,story);
 float slap=max(0.0,story-9.17);
 float ring_on=smoothstep(9.17,9.204,story);
 float spray_noise=texture(rain_grain,(uv*1.93+vec2(.31,slap*.29))).r;
 float radius=length(p-vec2(-.017,.047))+(spray_noise-.5)*.022;
 float local_foam=exp(-abs(radius-slap*3.4)*48.)*ring_on*smoothstep(.22,.7,spray_noise);
 vec3 c=vec3(.035,.068,.096)+amber*(1.0-aperture)+vec3(.05,.074,.081)*ripples;
 c=mix(c,vec3(.035,.055,.070)+surf*vec3(.27,.40,.48),run*.78*depth);
 float water=texture(rain_grain,(uv+bend)*.42+vec2(.02*t,-.04*t)).r;
 float swell=sin(21.0*p.y+9.0*p.x + water*5.0+t*3.4);
 float foam=smoothstep(.53,1.43,swell+(water-.62)*2.8);
 c=mix(c,vec3(.024,.12,.17)+foam*vec3(.26,.36,.39),aperture*.74);
 c+=local_foam*vec3(.16,.29,.33);
 c+=vec3(.25,.33,.41)*flare*(.32+.68*depth);
 ALBEDO=mix(c*.72,c,depth);
 ALPHA=(1.0-smoothstep(.455,.481,shape));
}
