shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin_map:source_color,filter_nearest_mipmap;
uniform sampler2D wool:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 suit;
void vertex(){suit=VERTEX;}
void fragment(){
 vec3 clay=texture(skin_map,UV).rgb*vec3(.78,.83,.88);
 float cloth=smoothstep(-1.93,-1.14,suit.y)*smoothstep(-1.82,-.79,suit.z);
 vec3 weave=texture(wool,suit.yz*.46+suit.xx*.34).rgb*vec3(.34,.45,.51);
 float rim=smoothstep(.22,.82,cloth)*(1.-smoothstep(.82,1.,cloth));
 ALBEDO=mix(clay,weave,cloth)-rim*.041;
 EMISSION=mix(clay*.064,weave*.063,cloth);
 ROUGHNESS=mix(.82,.96,cloth);
}
