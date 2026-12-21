shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A puddle that reflects the real house next to it and, for as long as a word lasts,
// something that is not standing there any more.
global uniform float ww360_time;
uniform sampler2D pano : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D wall : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D memories : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D ground : source_color, repeat_enable, filter_linear_mipmap;
uniform float turn = 0.0;
uniform vec2 centre = vec2(0.0);
uniform vec2 size = vec2(2.7,2.0);
uniform vec4 house = vec4(-7.5,9.0,-16.2,14.8); // x, z from, z to, height
uniform vec3 card_at = vec3(0.0,7.0,-9.0);
uniform vec3 card_right = vec3(1.0,0.0,0.0);
uniform vec2 card_size = vec2(8.0,7.0);
uniform float now_ = -1.0;
uniform float now_amount = 0.0;
uniform float before_ = -1.0;
uniform float before_amount = 0.0;
uniform vec4 drops[7];
uniform float flash = 0.0;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
vec2 ring(vec2 p,vec4 r){
 float age=ww360_time-r.z;
 if(age<0.0||age>6.0)return vec2(0.0);
 vec2 d=p-r.xy;float l=max(length(d),.02);
 float f=l-age*1.05;
 return d/l*(sin(f*23.0)*exp(-f*f*9.0)+.35*sin(f*9.0)*exp(-f*f*2.0))*exp(-age*2.1)*r.w;
}
vec4 recall(float id,vec2 uv){
 vec2 cell=vec2(mod(id,3.0),floor(id/3.0));
 return textureLod(memories,(cell+clamp(uv,.004,.996))/vec2(3.0,2.0),0.6);
}
void fragment(){
 vec2 p=(wp.xz-centre)/size;
 float a=atan(p.y,p.x);
 float edge=1.0+.15*sin(a*2.0+.8)+.09*sin(a*3.0-1.1)+.05*sin(a*7.0+.4)+.025*sin(a*13.0+2.0);
 float d=edge-length(p);
 if(d<-.16)discard;
 float inside=smoothstep(.0,.025,d);
 float t=ww360_time;
 vec2 x=wp.xz;
 vec2 g=.0035*vec2(cos(x.x*5.0+x.y*3.0+t*1.3),sin(x.y*6.0-x.x*2.0+t*1.1))+.0018*vec2(sin(x.x*17.0+t*2.3),cos(x.y*19.0-t*2.0));
 for(int i=0;i<7;i++)g+=ring(x,drops[i])*.060;
 vec3 n=normalize(vec3(-g.x,1.0,-g.y));
 vec3 v=normalize(wp-CAMERA_POSITION_WORLD);
 vec3 r=reflect(v,n);
 r.y=max(r.y,.01);
 vec3 c=textureLod(pano,vec2(atan(r.x,-r.z)/6.28318531+.5+turn,acos(clamp(r.y,-1.0,1.0))/3.14159265),1.0).rgb;
 if(r.x<-.0001){
  float k=(house.x-wp.x)/r.x;
  vec3 h=wp+r*k;
  vec2 uv=vec2((h.z-house.y)/(house.z-house.y),1.0-h.y/house.w);
  if(k>0.0&&uv.x>0.0&&uv.x<1.0&&uv.y>0.0)c=textureLod(wall,uv,1.0+k*.05).rgb*mix(vec3(.80,.66,.62),vec3(.56,.55,.78),1.0-uv.y);
 }
 vec3 cn=normalize(cross(card_right,vec3(0.0,1.0,0.0)));
 float den=dot(cn,r);
 float k=dot(cn,card_at-wp)/(abs(den)<.0001?.0001:den);
 vec3 h=wp+r*k-card_at;
 vec2 uv=vec2(dot(h,card_right)/card_size.x+.5,.5-h.y/card_size.y);
 if(k>0.0&&uv.x>0.0&&uv.x<1.0&&uv.y>0.0&&uv.y<1.0){
  if(before_>=0.0){vec4 m=recall(before_,uv);c=mix(c,m.rgb*1.05,m.a*before_amount);}
  if(now_>=0.0){vec4 m=recall(now_,uv);c=mix(c,m.rgb*1.05,m.a*now_amount);}
 }
 c+=vec3(1.0,.96,.88)*flash;
 float f=pow(1.0-clamp(dot(-v,n),0.0,1.0),2.2);
 vec3 bed=texture(ground,x*.31).rgb*vec3(.20,.18,.22);
 vec3 water=mix(bed,c*vec3(.94,.95,1.0),clamp(.55+.60*f,0.0,1.0));
 // wet rim: the asphalt simply gets darker there
 vec3 rim=texture(ground,x*.31).rgb*vec3(.26,.22,.26);
 ALBEDO=mix(rim,water,inside);
 ALPHA=mix(.80*smoothstep(-.16,-.02,d),1.0,inside);
}
