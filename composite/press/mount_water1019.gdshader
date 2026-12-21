shader_type spatial;
render_mode cull_back;
varying vec3 local_water;
uniform sampler2D portrait:source_color,filter_linear;
uniform bool upper=false;
uniform float reflection=0.;
uniform float light_path=0.;
uniform float clock=0.;
uniform float field_light=0.;
uniform float cool_field=0.;
void vertex() { local_water=VERTEX; }
void fragment() {
 vec2 at=local_water.xz;
 float r=length(at), a=atan(at.y,at.x+.001);
 float ripple=sin(r*25.0-clock*3.1+sin(a*4.0+r*4.0)*.43);
 float crossing=sin(at.x*10.0+at.y*13.0+clock*1.16);
 float shock=0.;
 if (!upper) {
  for (int i=0;i<3;i++){
   float theta=.47+float(i)*2.095;
   vec2 impact=vec2(cos(theta),sin(theta))*1.81;
   float dist=length(at-impact);
   shock+=exp(-dist*5.7)*smoothstep(.33,.90,sin(dist*35.-clock*10.4+float(i)*4.));
  }
 } else {
  float d=distance(at,vec2(-.32,.25));
  shock=exp(-d*3.1)*smoothstep(.25,.91,sin(d*26.-clock*8.6));
 }
 float lip=smoothstep(upper?1.12:1.88,upper?1.28:2.19,r);
 float band=smoothstep(.32,.89,ripple*.72+crossing*.27);
 float sky=smoothstep(-1.6,1.37,at.x+at.y*.68);
 vec3 water=mix(vec3(.067,.174,.196),vec3(.143,.283,.301),sky)+band*.047;
 vec2 place=at-vec2(-.73,.90);
 vec2 image_uv=vec2(.5+place.x*.70+crossing*.035,.50-place.y*.84+ripple*.021);
 vec3 former=texture(portrait,clamp(image_uv,vec2(.01),vec2(.99))).rgb;
 float disk=1.-smoothstep(.48,.99,length(place*vec2(1.14,1.43)));
 water=mix(water,former*vec3(.70,.80,.77),reflection*disk*(.27+.29*band));
 water=mix(water,vec3(.067,.093,.076),lip*.7);
 water+=vec3(.115,.16,.145)*shock;
 water+=light_path*band*.26*exp(-abs(at.x+.42*at.y)*2.1);
 float bounce=exp(-abs(at.x+at.y*.52-.31)*1.9);
 water+=field_light*vec3(.29,.145,.05)*bounce*(.18+.82*band);
 water=mix(water,water*vec3(.69,.86,1.31)+vec3(.003,.014,.032),cool_field);
 ALBEDO=water;
 ROUGHNESS=.34-.16*clamp(shock+band*.18,0.,1.);
 SPECULAR=.53;
}
