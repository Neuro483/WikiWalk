shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D road : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D worn : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D leaves : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D moss : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 lamps[4]; // x, z, radius, strength
uniform vec4 lamp_tint : source_color = vec4(1.0,.68,.38,1.0);
uniform vec4 mist : source_color = vec4(.30,.27,.38,1.0);
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float box_(vec2 p,vec2 a,vec2 b,float soft){vec2 e=smoothstep(a-soft,a+soft,p)*(1.0-smoothstep(b-soft,b+soft,p));return e.x*e.y;}
void fragment(){
 vec2 p=wp.xz;
 float wob=.16*sin(p.x*2.3+p.y*1.1)+.10*sin(p.y*4.7-p.x*1.9);
 float yard=box_(p,vec2(-9.0,-14.2),vec2(-.45,30.0),.02);
 float lane=box_(p+wob*.6,vec2(-5.9,-23.4),vec2(1.6,-13.9),.12);
 float back=box_(p+wob,vec2(1.2,-36.0),vec2(4.9,-18.6),.22);
 float cross_=box_(p+wob*.6,vec2(-1.5,-21.6),vec2(3.8,-17.6),.2);
 float hard=clamp(max(yard,lane),0.0,1.0);
 float dirt=clamp(max(back,cross_),0.0,1.0)*(1.0-hard);
 vec3 r=mix(texture(road,p*.24).rgb,texture(worn,p*.19).rgb,smoothstep(.35,.75,.5+.5*sin(p.x*.63+1.7*sin(p.y*.31))));
 vec3 l=texture(leaves,p*.33).rgb;
 vec3 m=texture(moss,p*.21+.4).rgb;
 float turf=smoothstep(.35,.7,.5+.35*sin(p.x*.37+1.2*sin(p.y*.23))+.15*sin(p.y*.9));
 vec3 soft=mix(l,m,turf*.75);
 // leaves are blown over the asphalt along the kerb and into the corners
 float drift=texture(leaves,p*.33).r-texture(road,p*.071).g*.55;
 float near=smoothstep(2.6,.0,abs(p.x+.45))*.55+smoothstep(-9.0,-24.0,p.y)*.55+.10;
 vec3 c=mix(soft,mix(r*.92,l,smoothstep(.52,.66,drift+near*.55)),hard);
 c=mix(c,mix(texture(worn,p*.27).rgb*vec3(.95,.82,.70),l,smoothstep(.30,.62,drift+.32)),dirt);
 c*=vec3(.60,.53,.66);
 for(int i=0;i<4;i++){
  if(lamps[i].z<.01)continue;
  float q=max(0.0,1.0-length(p-lamps[i].xy)/lamps[i].z);
  c+=c*lamp_tint.rgb*q*q*lamps[i].w;
 }
 float away=length(wp-CAMERA_POSITION_WORLD);
 ALBEDO=mix(c,mist.rgb,(1.0-exp(-away/90.0))*.9);
}
