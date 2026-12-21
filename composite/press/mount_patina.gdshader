shader_type spatial;
render_mode cull_disabled;
uniform sampler2D patina : source_color,filter_nearest,repeat_enable;
varying vec3 worldstone;
void vertex(){worldstone=VERTEX;}
void fragment(){
 vec3 stone=texture(patina,UV).rgb;
 float a=atan(worldstone.z,worldstone.x+.0001);
 float streak=smoothstep(.35,.91,sin(a*23.+sin(a*43.)*.64+.24*sin(worldstone.y*6.)));
 float habit=max(1.-smoothstep(.72,1.52,worldstone.y),1.-smoothstep(.025,.35,abs(worldstone.y-2.23)));
 float damp=clamp(habit*.47+streak*habit*.41,0.,.9);
 ALBEDO=stone*mix(vec3(1.,.98,.93),vec3(.69,.78,.74),damp);
 ROUGHNESS=mix(.89,.38,damp);
 SPECULAR=.31;
}
