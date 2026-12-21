shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled;
uniform bool night;
uniform sampler2D clouds:repeat_enable, filter_linear_mipmap;
uniform vec3 low;
uniform vec3 high;
uniform vec3 sun;
uniform float phase;
uniform sampler2D dusk_photo:source_color,repeat_enable,filter_linear;
uniform float dusk_mix=0.;
uniform float sun_gain=1.;
varying vec3 view_dir;
void vertex(){
 POSITION=vec4(VERTEX.xy,CLIP_SPACE_FAR+0.000001,1.);
 view_dir=mat3(INV_VIEW_MATRIX)*(INV_PROJECTION_MATRIX*vec4(VERTEX.xy,1.,1.)).xyz;
}
void fragment(){
 vec3 dir=normalize(view_dir);
 vec3 c=mix(low,high,smoothstep(-.05,.74,dir.y));
 float r=distance(dir,normalize(sun));
 c+=vec3(.45,.22,.11)*max(0.,1.-r*2.)*max(0.,1.-r*2.);
 if(r<.098)c=mix(c,vec3(1.,.95,.72),sun_gain);
 if(dusk_mix>.0){
  vec2 uv=vec2(atan(dir.x,dir.z)/6.2831853+.64,acos(clamp(dir.y,-1.,1.))/3.14159265);
  vec3 shot=texture(dusk_photo,uv).rgb;
  float horizon=smoothstep(-.085,.25,dir.y);
  c=mix(c,mix(shot*.80+vec3(.09,.035,.01),shot*.86,horizon),dusk_mix*smoothstep(-.21,-.022,dir.y));
 }
 if(night){
  vec2 uv=dir.xz/(.44+max(dir.y,0.))*.52;
  float n=texture(clouds,uv+vec2(WW360_CLOCK*.0025,0.)).r;
  float w=texture(clouds,uv*2.4-vec2(WW360_CLOCK*.004,0.)).r;
  float vapor=smoothstep(.34,.87,n*.74+w*.26);
  float moon=distance(dir,normalize(vec3(1.,.395,-.14)));
  c=mix(c*.48,vec3(.23,.20,.61),vapor);
  c+=vec3(.32,.35,.62)*exp(-moon*6.8);
  if(moon<.113)c=vec3(.78,.84,1.)*(.84+.33*w);
  c=mix(c,vec3(.095,.064,.32),vapor*.52);
  // Layers of rooftops, at a fixed angular resolution around the tower.
  c=mix(vec3(.28,.23,.54),c,smoothstep(-.145,.062,dir.y));
  float longitude=atan(dir.z,dir.x)/6.2831853+.5;
  for(int layer=0;layer<3;layer++){
   float l=float(layer);
   float t=longitude*(164.-l*45.)+l*3.2;
   float house=floor(t);
   float seed=fract(sin(house*12.51+l*19.12)*413.83);
   float eave=-.028-l*.056+.068*(seed-.52);
   float u=fract(t);
   float roof=eave+(.013+.006*l)*(1.-abs(2.*u-1.));
   if(seed>.78)roof=eave+.009+max(0.,1.-abs(u-.56)*6.)*.052;
   if(seed<.38 && u>.21 && u<.29)roof=eave+.025;
   if(dir.y<roof){
    c=mix(vec3(.155,.14,.359),vec3(.027,.026,.095),l*.47);
    float y=(eave-dir.y)/(.018+l*.007);
    float w=u*5.;
    float lit=fract(sin((house+floor(w)*11.+floor(y)*17.)*11.9)*1431.);
    if(y>.32 && y<5. && fract(y)>.39 && fract(y)<.72 && fract(w)>.32 && fract(w)<.64 && lit>.78)
     c+=vec3(.89,.53,.18)*(.28+.19*l);
   }
  }
  c=mix(c,vec3(.018,.014,.059),smoothstep(.19,.53,-dir.y));
 }
 ALBEDO=mix(c,c*vec3(.54,.87,1.1),phase);
}
