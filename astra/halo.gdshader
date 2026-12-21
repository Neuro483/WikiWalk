shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
void vertex(){
 vec3 v=(MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz;
 POSITION=PROJECTION_MATRIX*vec4(v+vec3(VERTEX.xy,.16),1.);
}
void fragment(){
 float t=max(0.,1.-length(UV*2.-1.));
 ALBEDO=vec3(1.,.51,.17);
 ALPHA=.51*t*t*t;
}
