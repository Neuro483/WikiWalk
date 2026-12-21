shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Real movements photographed in 1887, seen only as shadows: nobody knows their faces.
uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform float row_ = 0.0;
uniform float frame_ = 0.0;
uniform float flip = 0.0;
uniform float soft = 1.0;
uniform float amount = 0.0;
uniform float slide = 0.0;
uniform vec2 zoom = vec2(1.0);
uniform vec4 ink : source_color = vec4(.045,.03,.06,1.0);
uniform vec4 rim : source_color = vec4(1.0,.62,.30,0.0);
uniform float panes = 0.0; // 1 = the shadow falls on frosted glass and breaks on the glazing bars
float cell(vec2 uv,float lod){
 if(uv.x<.012||uv.x>.988||uv.y<.012||uv.y>.988)return 0.0;
 return textureLod(sheet,(vec2(floor(frame_),row_)+uv)/vec2(8.0,6.0),lod).r;
}
void fragment(){
 vec2 uv=(UV-vec2(.5,1.0))/zoom+vec2(.5,1.0);
 uv.x-=slide;
 if(flip>.5)uv.x=1.0-uv.x;
 float m=smoothstep(.30,.72,cell(uv,soft));
 float a=m;
 vec3 c=ink.rgb;
 if(rim.a>.001){
  float wide=cell(uv,soft+2.2);
  float edge=m*(1.0-smoothstep(.45,.98,cell(uv,soft+1.6)));
  c=mix(c,rim.rgb,edge*rim.a);
  a=max(a,0.0*wide);
 }
 if(panes>.5){
  vec2 g=vec2(UV.x*2.0,UV.y*3.0);
  vec2 b=abs(fract(g)-.5);
  a*=1.0-.75*step(.462,max(b.x,b.y*.985));
  a*=.86;
 }
 ALBEDO=c;
 ALPHA=a*amount;
}
