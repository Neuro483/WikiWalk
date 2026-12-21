shader_type spatial;
render_mode unshaded, cull_back, specular_disabled;
uniform sampler2D linen : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D passage : source_color, filter_linear_mipmap, repeat_disable;
uniform float lamp : hint_range(0.0, 1.0) = 0.0;
uniform float handoff : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 weave = texture(linen, UV).rgb;
	vec2 falloff = (UV - vec2(.43, .47)) * vec2(1.43, 1.93);
	float spot = exp(-2.2 * dot(falloff, falloff));
	vec2 edge = min(UV, 1.0 - UV);
	float hem = smoothstep(.003, .019, min(edge.x, edge.y));
	float fabric = mix(.56, 1.19, smoothstep(.16, .79, weave.r));
	vec3 standby = vec3(.105, .090, .111) * fabric * (.73 + .33 * spot);
	vec3 exposure = vec3(.376, .410, .425) * (.38 + .62 * spot) * fabric;
	vec3 cloth = (standby + exposure * lamp) * mix(.67, 1.0, hem);
	ALBEDO = mix(cloth, texture(passage, UV).rgb, handoff);
}
