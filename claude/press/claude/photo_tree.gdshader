shader_type spatial;
render_mode unshaded, world_vertex_coords, cull_disabled, shadows_disabled, fog_disabled;
// A photograph of a tree that always turns to face you, as trees did in the nineties.
global uniform float ww360_time;
uniform sampler2D tree : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 low : source_color = vec4(.92,.74,.60,1.0);
uniform vec4 high : source_color = vec4(.62,.60,.86,1.0);
uniform vec4 glow : source_color = vec4(1.0,.62,.30,1.0);
uniform vec3 west = vec3(-.72,0.0,.69);
uniform vec4 mist : source_color = vec4(.40,.36,.50,1.0);
uniform float mist_far = 120.0;
uniform float gain = 1.0;
varying vec4 own;
varying float away;
varying float against;
varying float seed;
void vertex(){
 own=COLOR;
 vec3 o=MODEL_MATRIX[3].xyz;
 vec3 d=CAMERA_POSITION_WORLD-o;
 d.y=0.0;
 float far=max(length(d),.01);
 d/=far;
 vec3 r=vec3(d.z,0.0,-d.x);
 vec3 l=(inverse(MODEL_MATRIX)*vec4(VERTEX,1.0)).xyz;
 seed=fract(o.x*.137+o.z*.291);
 VERTEX=o+r*l.x+vec3(0.0,l.y,0.0)+d*l.z;
 NORMAL=d;
 away=far;
 against=max(0.0,dot(-d,normalize(west)));
}
void fragment(){
 float h=1.0-UV.y;
 float t=ww360_time;
 vec2 uv=UV;
 // the crown leans in slow gusts, single leaves flicker
 float gust=sin(t*.52+seed*17.0)*.6+sin(t*1.13+seed*31.0)*.4;
 uv.x+=.0065*gust*h*h;
 uv+=.0011*h*vec2(sin(uv.y*83.0+t*3.7+seed*9.0),cos(uv.x*71.0+t*3.1));
 vec4 c=texture(tree,uv);
 vec2 s=vec2(textureSize(tree,0));
 vec2 gx=dFdx(UV)*s;
 vec2 gy=dFdy(UV)*s;
 float lod=max(0.0,.5*log2(max(dot(gx,gx),dot(gy,gy))));
 float a=c.a*(1.0+lod*.28);
 if(a<.5)discard;
 vec3 q=c.rgb*mix(low.rgb,high.rgb,smoothstep(.05,.85,h))*own.rgb*gain;
 float thin=1.0-smoothstep(.55,.98,c.a);
 q+=glow.rgb*c.rgb*against*against*(.35+1.2*thin)*(.45+.55*h);
 q=mix(q,mist.rgb,(1.0-exp(-away/mist_far))*.9);
 ALBEDO=q;
}
