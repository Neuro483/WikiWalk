shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float opacity=0.;
uniform float age=0.;
uniform float seed=0.;
void fragment() {
 vec2 p=UV-.5;
 float radial=length(p*vec2(1.2,1.25));
 float twist=.040*sin(p.x*22.+p.y*9.+seed+age*7.)+.027*sin(p.y*39.-p.x*13.+seed);
 float soft=1.-smoothstep(.20,.49,radial+twist);
 ALBEDO=mix(vec3(.58,.47,.42),vec3(.23,.18,.20),age);
 ALPHA=soft*opacity;
}
