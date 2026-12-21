shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A flat photograph standing in the evening: cool from the sky, warm from the lamps, with somebody's light in the windows.
global uniform float ww360_time;
uniform sampler2D photo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 low : source_color = vec4(.80,.66,.62,1.0);
uniform vec4 high : source_color = vec4(.56,.55,.78,1.0);
uniform float gain = 1.0;
uniform vec4 window_rect[12];
uniform vec4 window_light[12]; // rgb, a: 1 = steady lamp, 2 = television
uniform vec4 pool = vec4(0.0,0.0,0.0,0.0); // world xyz and radius of the nearest lamp
uniform vec4 pool_tint : source_color = vec4(1.0,.70,.40,1.0);
uniform vec4 mist : source_color = vec4(.38,.35,.50,1.0);
uniform float mist_far = 150.0;
uniform float cut = .5;
uniform float two_sided = 0.0;
uniform vec4 back : source_color = vec4(.30,.27,.33,1.0);
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash(float n){return fract(sin(n*91.17)*43758.5453);}
void fragment(){
 vec4 c=texture(photo,UV);
 if(c.a<cut)discard;
 vec3 q=c.rgb*mix(low.rgb,high.rgb,smoothstep(0.0,1.0,1.0-UV.y))*gain;
 if(pool.w>.01)q+=c.rgb*pool_tint.rgb*pow(max(0.0,1.0-length(wp-pool.xyz)/pool.w),2.0)*1.5;
 // the whole house watches the same channel: every television changes shot at the same moment
 float beat=floor(ww360_time*1.9+.35*sin(ww360_time*2.3));
 float tv=.45+.75*hash(beat)+.12*sin(ww360_time*31.0);
 vec3 tint=mix(vec3(.42,.62,1.0),vec3(.62,.80,.95),hash(beat+7.0));
 for(int i=0;i<12;i++){
  vec4 r=window_rect[i];
  if(r.z<=r.x)continue;
  vec2 e=smoothstep(vec2(0.0),vec2(.0022,.004),UV-r.xy)*smoothstep(vec2(0.0),vec2(.0022,.004),r.zw-UV);
  float in_=e.x*e.y;
  if(in_<=0.0)continue;
  vec4 l=window_light[i];
  vec3 glow=l.a>1.5?tint*tv:l.rgb;
  vec2 g=(UV-r.xy)/(r.zw-r.xy);
  float cloth=.55+.75*dot(c.rgb,vec3(.33));
  q=mix(q,glow*cloth*(1.10-.35*abs(g.x-.5))*(.86+.24*(1.0-g.y)),in_*(l.a>0.0?1.0:0.0));
 }
 if(!FRONT_FACING&&two_sided<.5)q=back.rgb*(.7+.3*dot(c.rgb,vec3(.33)));
 float away=length(wp-CAMERA_POSITION_WORLD);
 ALBEDO=mix(q,mist.rgb,(1.0-exp(-away/mist_far))*.9);
}
