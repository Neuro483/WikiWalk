shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D article : source_color, filter_nearest;
uniform sampler2D alley_view : source_color, filter_linear;
uniform float story = 0.0;

void fragment() {
	vec2 anchor = vec2(.462, .392);
	vec2 extent = mix(vec2(.115,.029),vec2(.65,.67),smoothstep(.10,.59,story));
	vec2 edge = abs(UV-anchor)-extent;
	float box = max(edge.x,edge.y);
	float opened = (1.0-smoothstep(-.018,.012,box))*smoothstep(.06,.17,story);
	vec2 view_uv = mix(clamp((UV-anchor)/(2.0*extent)+.5,vec2(0),vec2(1)),SCREEN_UV,smoothstep(.22,.62,story));
	vec3 seen = texture(alley_view,view_uv).rgb;
	vec3 printed = texture(article,UV).rgb;
	float warmth = 1.0-smoothstep(.18,.62,story);
	seen *= mix(vec3(1.0),vec3(.82,.94,1.10),warmth);
	ALBEDO = mix(printed,seen,opened);
}
