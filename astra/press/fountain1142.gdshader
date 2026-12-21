shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)
render_mode cull_back;
varying vec3 local_water;
void vertex() { local_water=VERTEX; }
void fragment() {
 vec2 at=local_water.xz;
 float r=length(at);
 float a=atan(at.y,at.x+.001);
 float ripple=sin(r*25.0-WW360_CLOCK*3.1+sin(a*4.0+r*4.0)*.43);
 float crossing=sin(at.x*10.0+at.y*13.0+WW360_CLOCK*1.16);
 float band=smoothstep(.32,.89,ripple*.72+crossing*.27);
 float sky=smoothstep(-1.6,1.37,at.x+at.y*.68);
 ALBEDO=mix(vec3(.067,.174,.196),vec3(.143,.283,.301),sky)+band*.047;
 ROUGHNESS=.28;
 SPECULAR=.53;
}
