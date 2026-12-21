shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D picture : source_color, filter_nearest;
uniform float signal=0.0;
uniform float clock=0.0;
void fragment(){
 vec2 uv=UV;
 float flash=.29+signal*.61;
 float mask=.81+.19*sin(uv.y*3.141592*68.0+clock*4.4);
 vec3 grain=vec3(.007,.013,.018);
 ALBEDO=mix(grain,texture(picture, uv).rgb*vec3(.87,.93,1.)*mask*flash,signal);
}
