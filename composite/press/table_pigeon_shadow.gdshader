shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
 vec2 d=(UV-vec2(.5))*2.;
 ALBEDO=vec3(.07,.045,.035);
 ALPHA=.53*(1.-smoothstep(.2,1.,length(d)));
}
