shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D photo:source_color,filter_nearest;
uniform float reveal=1.;
uniform float crop=0.;
void fragment(){
 vec2 uv=(UV-.5)*vec2(1.055,1.15)+.5;
 vec3 paper=vec3(.92,.77,.53);
 vec3 c=texture(photo,vec2(mix(uv.x,.18+.64*uv.x,crop),uv.y)).rgb;
 float dev=smoothstep(-.2,.25,reveal*1.6-uv.y-.1+.06*sin(uv.x*21.));
 if(max(abs(uv.x-.5),abs(uv.y-.5))<.5) paper*=mix(vec3(.74,.32,.2),c*.98+.02,dev);
 ALBEDO=paper;
}
