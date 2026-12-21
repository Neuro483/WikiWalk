shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// A phenakistiscope made of one man: every figure on the rim is one more evening.
uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform float clock = 0.0;
uniform float turned = 0.0;   // radians walked along the rim
uniform float evenings = 0.0; // how many are visible
uniform float amount = 0.0;
uniform float half_size = 2.7;
uniform vec4 ink : source_color = vec4(.05,.03,.055,1.0);
float man(vec2 uv,float idx,float t){
 if(uv.x<.02||uv.x>.98||uv.y<.02||uv.y>.98)return 0.0;
 float work=mod(idx,8.0);
 float row=work<5.5?0.0:(work<6.5?1.0:3.0); // mostly walking, sometimes the hammer, sometimes the saw
 float f=mod(floor(t*11.0+idx*3.0),8.0);
 return smoothstep(.30,.72,textureLod(sheet,(vec2(f,row)+uv)/vec2(8.0,6.0),1.0).r);
}
float circle(vec2 p,float r0,float tall,float n,float shift,float shown,float t){
 float r=length(p);
 float a=atan(p.x,p.y)-shift; // clockwise from the top
 float step_=6.28318531/n;
 float s=-a/step_;
 float idx=mod(floor(s),n);
 float f=fract(s)-.5;
 float x=-f*step_*(r0+tall*.45)/tall+.5;
 float y=1.0-(r-r0)/tall;
 return idx<shown?man(vec2(x,y),idx,t):0.0;
}
void fragment(){
 vec2 p=(UV-vec2(.5))*vec2(2.0,-2.0)*half_size;
 float r=length(p);
 float m=circle(p,1.585,.60,18.0,turned,evenings,clock);
 float inner=circle(p,.40,.42,8.0,-turned*1.7,evenings-18.0,clock+1.3);
 // the dial throws its own light on the wall; the men are cut out of it
 float glow=smoothstep(2.62,1.50,r)*smoothstep(1.40,1.60,r)*.62*clamp(evenings*.25,0.0,1.0);
 float figures=max(m,inner);
 ALBEDO=mix(vec3(1.0,.70,.40),ink.rgb,smoothstep(.0,.6,figures));
 ALPHA=clamp(max(glow*(1.0-figures),figures*.96),0.0,1.0)*amount;
}
