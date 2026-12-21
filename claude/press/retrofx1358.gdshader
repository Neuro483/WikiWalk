shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform vec3 tint : source_color;
uniform float gain;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV*2.0-1.0;
 float r=length(p);
 float cross_light=max(0.0,1.0-max(abs(p.x)*1.24,abs(p.y)*14.0));
 cross_light+=max(0.0,1.0-max(abs(p.y)*1.24,abs(p.x)*14.0));
 float falloff=max(0.0,1.0-r);
 float grain=mod(floor(FRAGCOORD.x*.5)+2.0*floor(FRAGCOORD.y*.5),4.0);
 ALBEDO=tint;
 ALPHA=floor(clamp((falloff*falloff+.21*cross_light)*gain,0.0,1.0)*24.0+grain*.25)/24.0;
}
