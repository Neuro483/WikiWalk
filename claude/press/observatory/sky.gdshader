shader_type sky;
uniform sampler2D photograph : source_color, filter_linear_mipmap, repeat_enable;
void sky() {
 float elevation=EYEDIR.y;
 vec3 photo=texture(photograph, vec2(fract(SKY_COORDS.x+0.078),min(SKY_COORDS.y,0.4885))).rgb;
 vec3 near_horizon=mix(vec3(0.048,0.094,0.178),vec3(0.19,0.32,0.48),smoothstep(-0.74,0.035,elevation));
 COLOR=mix(near_horizon,photo*vec3(0.96,1.02,1.13),smoothstep(-0.004,0.060,elevation));
}
