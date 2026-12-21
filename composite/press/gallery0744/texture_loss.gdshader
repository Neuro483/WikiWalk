shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D canvas_art : source_color, filter_nearest;
uniform float error_pass : hint_range(0.0,1.0) = 0.0;
void fragment() {
 vec2 cell = floor(UV * 8.0);
 float even_cell = mod(cell.x + cell.y, 2.0);
 vec3 diagnostic = mix(vec3(0.034, 0.020, 0.037), vec3(0.49, 0.061, 0.38), even_cell);
 vec3 canvas = texture(canvas_art, UV).rgb;
 float threshold = cell.y * 0.08 + cell.x * 0.045;
 float missing = smoothstep(threshold, threshold + 0.065, error_pass);
 ALBEDO = mix(canvas, diagnostic, missing);
}
