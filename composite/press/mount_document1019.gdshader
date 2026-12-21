shader_type spatial;
render_mode unshaded;
uniform sampler2D photo:source_color,filter_linear;
uniform sampler2D negative:source_color,filter_linear;
uniform float flash=0.;
uniform float passed=0.;
uniform float develop=0.;
void fragment() {
 vec2 crop=(UV-.5)*vec2(1.04,1.03)+.5;
 vec3 paper=vec3(.86,.78,.62);
 vec3 source=texture(photo,clamp(crop,vec2(.005),vec2(.995))).rgb;
 float line=smoothstep(-.11,.22,develop*1.47-crop.y+.04*sin(crop.x*18.));
 vec3 snap=texture(negative,clamp(crop,vec2(.005),vec2(.995))).rgb;
 float mono=dot(snap,vec3(.21,.72,.07));
 float edge=smoothstep(.0,.034,min(min(crop.x,1.-crop.x),min(crop.y,1.-crop.y)));
 vec3 emulsion=mix(vec3(.29,.235,.22),vec3(.26,.17,.16)+(1.-mono)*vec3(.17,.13,.12),edge);
 float damaged=smoothstep(.0,.60,passed);
 vec2 burn_uv=(crop-vec2(.63,.48))*vec2(.88,1.15);
 float e=length(burn_uv)+.027*sin(crop.x*30.+crop.y*8.)+.032*sin(crop.y*34.);
 float radius=.07+passed*.72;
 float bloom=1.-smoothstep(radius-.037,radius+.049,e);
 float halo=(1.-smoothstep(.0,.044,abs(e-radius)))*(1.-damaged);
 vec3 unstable=mix(emulsion,paper+vec3(.014,.007,.004),max(bloom*sqrt(passed),damaged))+vec3(.26,.08,.026)*halo*passed;
 // Damaged emulsion remains only at the corner of the prop, not
 // over the historical typesetting or on the later clean original scan.
 float corner=smoothstep(.785,.997,crop.x)*smoothstep(.76,1.,crop.y);
 float marks=corner*damaged*(.7+.3*sin(crop.x*85.+crop.y*40.));
 vec3 developed=mix(source,vec3(.143,.079,.065),marks*.83);
 ALBEDO=mix(mix(unstable,developed,line*damaged),vec3(.96,.85,.66),flash*.81);
}
