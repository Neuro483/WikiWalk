shader_type spatial;
render_mode unshaded;
uniform sampler2D shots : source_color, filter_nearest;
uniform float frame_i = 0.0;
uniform float ink=1.0;
void fragment() {
 vec2 uv=clamp((UV-vec2(.375,.50))/vec2(.25,.13047898),vec2(.001),vec2(.999));
 vec2 view=vec2((uv.x+frame_i)*.25,uv.y);
 float raster=.82+.18*cos(uv.y*144.*3.141592);
 ALBEDO=mix(vec3(.061,.083,.087),texture(shots,view).rgb*raster,ink);
}
