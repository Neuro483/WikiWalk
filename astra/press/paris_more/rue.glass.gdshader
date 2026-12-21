shader_type spatial;
render_mode unshaded;
uniform sampler2D reel : source_color, filter_linear;
uniform float frame_i = 0.0;
void fragment() {
 float col = mod(frame_i, 8.0);
 float row = floor(frame_i / 8.0);
 vec2 frame_uv=(clamp(UV,vec2(.004),vec2(.996))+vec2(col,row))*.125;
 vec3 paper = texture(reel,frame_uv).rgb;
 ALBEDO=paper*vec3(.98,.955,.92)*.91+.025;
}
