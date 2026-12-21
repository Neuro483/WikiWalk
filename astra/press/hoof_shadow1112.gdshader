shader_type spatial;
render_mode unshaded,depth_draw_never,shadows_disabled;
void fragment() {
 float falloff=smoothstep(.04,.5,length(UV-.5));
 ALBEDO=vec3(.032,.023,.067);
 ALPHA=(1.-falloff)*.59;
}
