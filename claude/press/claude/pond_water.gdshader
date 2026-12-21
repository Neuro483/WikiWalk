shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Still evening water: it returns the real panorama, broken by slow swell and by rings.
global uniform float ww360_time;
uniform sampler2D pano : source_color, repeat_enable, filter_linear_mipmap;
uniform float turn = 0.0;
uniform vec4 deep : source_color = vec4(.045,.060,.085,1.0);
uniform vec4 silt : source_color = vec4(.16,.13,.11,1.0);
uniform vec4 ring_a = vec4(0.0,0.0,-99.0,0.0); // x, z, birth, strength
uniform vec4 ring_b = vec4(0.0,0.0,-99.0,0.0);
uniform vec4 ring_c = vec4(0.0,0.0,-99.0,0.0);
uniform vec4 ring_d = vec4(0.0,0.0,-99.0,0.0);
uniform vec3 middle = vec3(0.0);
uniform float reach = 10.4;
uniform float gain = 1.0;
uniform sampler2D swan_white : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D swan_black : source_color, repeat_disable, filter_linear_mipmap;
uniform vec4 swan_at[2];   // where they float, sign of the picture
uniform vec4 swan_size[2]; // width, height, draught, on
varying vec3 wp;
vec3 swan(vec4 at,vec4 s,vec3 r,vec3 from,vec3 seer){ // uv and whether the picture is met at all
 if(s.w<.5)return vec3(0.0);
 vec3 o=seer-at.xyz;
 vec3 n=normalize(vec3(o.x,0.0,o.z));
 vec3 side=vec3(n.z,0.0,-n.x);
 float den=dot(n,r);
 float k=dot(n,at.xyz-from)/(abs(den)<.0001?.0001:den);
 vec3 h=from+r*k-at.xyz;
 vec2 uv=vec2(dot(h,side)*at.w/s.x+.5,1.0-(h.y+s.z)/s.y);
 if(k<=0.0||uv.x<0.0||uv.x>1.0||uv.y<0.0||uv.y>1.0)return vec3(0.0);
 return vec3(uv,1.0);
}
vec2 ring(vec2 p,vec4 r){
 float age=ww360_time-r.z;
 if(age<0.0||age>9.0)return vec2(0.0);
 vec2 d=p-r.xy;
 float l=max(length(d),.02);
 float front=l-age*.62;
 float w=exp(-front*front*5.5)*exp(-age*.42)*r.w;
 return d/l*sin(front*17.0)*w;
}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 float t=ww360_time;
 vec2 p=wp.xz;
 vec2 g=vec2(0.0);
 g+=.010*vec2(cos(p.x*1.7+p.y*.6+t*.55),cos(p.y*1.9-p.x*.5+t*.47));
 g+=.008*vec2(cos(p.x*4.1-p.y*2.3+t*1.1),sin(p.y*4.7+p.x*1.6-t*.9));
 g+=.0045*vec2(sin(p.x*11.0+p.y*7.0+t*2.1),cos(p.y*12.0-p.x*5.0+t*1.8));
 // patches of wind ruffle one part of the pond while the rest stays a mirror
 float wind=smoothstep(.25,.95,.5+.5*sin(p.x*.31+p.y*.23+t*.13+1.7*sin(p.y*.17-t*.05)));
 g*=.55+1.5*wind;
 g+=ring(p,ring_a)*.22+ring(p,ring_b)*.22+ring(p,ring_c)*.22+ring(p,ring_d)*.22;
 vec3 n=normalize(vec3(-g.x,1.0,-g.y));
 vec3 v=normalize(wp-CAMERA_POSITION_WORLD);
 vec3 r=reflect(v,n);
 r.y=max(abs(r.y),.012);
 r=normalize(r);
 vec2 uv=vec2(atan(r.x,-r.z)/6.28318531+.5+turn,acos(clamp(r.y,-1.0,1.0))/3.14159265);
 float away=length(wp-CAMERA_POSITION_WORLD);
 vec3 sky=textureLod(pano,uv,1.2+1.6*wind+.02*away).rgb*gain;
 vec3 hit=swan(swan_at[0],swan_size[0],r,wp,CAMERA_POSITION_WORLD);
 vec4 w=textureLod(swan_white,hit.xy,1.5);
 sky=mix(sky,w.rgb*vec3(.74,.70,.80),w.a*hit.z);
 hit=swan(swan_at[1],swan_size[1],r,wp,CAMERA_POSITION_WORLD);
 w=textureLod(swan_black,hit.xy,1.5);
 sky=mix(sky,w.rgb*1.2,w.a*hit.z);
 float f=pow(1.0-clamp(dot(-v,n),0.0,1.0),3.2);
 float shore=smoothstep(.80,1.0,length(p-middle.xz)/reach);
 vec3 body=mix(deep.rgb,silt.rgb,shore*.7);
 vec3 c=mix(body,sky*vec3(.86,.90,.96),clamp(.20+.86*f,0.0,1.0));
 c+=vec3(1.0,.78,.55)*pow(max(0.0,sky.r-.55),2.0)*.8*f;
 ALBEDO=c;
}
