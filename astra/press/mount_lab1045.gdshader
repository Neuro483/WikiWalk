shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D photo:source_color,filter_linear;
uniform float closure=0.;
uniform float flash=0.;
void fragment() {
 vec2 uv=UV-.5;
 float len=length(uv);
 if (len>.498) discard;
 float facets=cos(atan(uv.y,uv.x)*6.)*.030;
 float open=1.-smoothstep(.012,.04,len+facets-(.406-.385*closure));
 vec3 original=texture(photo,UV).rgb;
 vec3 leaf=mix(vec3(.038,.041,.057),vec3(.39,.33,.32),smoothstep(.31,.445,len)*.58);
 ALBEDO=mix(mix(leaf,vec3(.33,.31,.30)+(1.-original)*vec3(.44,.49,.48),open*.81),vec3(.97,.84,.61),flash*.89);
}
