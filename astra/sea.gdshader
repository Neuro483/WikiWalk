shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D rnd:repeat_enable,filter_linear_mipmap;
uniform float time;
uniform float flash;
uniform float under = 0.0;
uniform bool sky=false;
varying vec3 world;
float n(vec2 p){return textureLod(rnd,p/256.,0.).r;}
float wave(vec2 p){
 float t=time*1.6;
 float w=.56*sin(p.x*.62+p.y*.85+t)+.28*sin(p.x*1.12-p.y*.52+t*1.3);
 return w+.62*n(p*.82+vec2(t*.3,t*.7))+.22*n(p*1.83-t*.52);
}
float broken_wall(vec2 w) {
 float age=time-4.96;
 vec2 offset=w-vec2(1.8,-80.);
 float along=offset.y-.13*offset.x;
 float across=offset.x-.09*offset.y;
 float front=along-50.*age;
 float swell=smoothstep(-.06,.22,age)*(1.-smoothstep(1.78,2.37,age));
 float profile=3.83*exp(-pow(front/3.3,2.))-.97*exp(-pow((front-5.8)/4.3,2.))+.86*exp(-pow((front+9.7)/5.3,2.));
 float cross_weight=exp(-pow(across/35.,2.))*(.84+.16*cos(across*.29-time*2.0));
 vec2 body_from=w-vec2(-9.0,-91.);
 float body=exp(-dot(body_from,body_from)/(25.*25.))*sin(length(body_from)*.34-time*1.54);
 float rise=smoothstep(.72,2.78,time)*(1.-smoothstep(5.22,6.08,time));
 return profile*swell*cross_weight+body*rise*.93;
}
void vertex(){
 if(!sky){
  vec3 start = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  VERTEX.y+=wave(start.xz+vec2(0.,42.))+broken_wall(start.xz);
 }
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
 vec3 light=normalize(vec3(-.48,.24,-1.));
 float dist=length(world-CAMERA_POSITION_WORLD);
 vec3 horizon=vec3(.184,.254,.290)+flash*.42;
 if(sky){
  vec2 p=ray.xz/max(.055,ray.y+.08)*2.+time*.27;
  float f=.5*n(p)+.28*n(p*2.2)+.16*n(p*5.1)+.09*n(p*10.1);
  vec3 c=mix(vec3(.032,.062,.105),vec3(.29,.34,.43),smoothstep(.26,.86,f));
  c+=vec3(.32,.412,.45)*pow(max(0.,dot(light,ray)),8.)*(1.15-f)+flash;
  ALBEDO=mix(horizon,c,smoothstep(.0,.28,ray.y));
  float immersed=max(under,smoothstep(6.59,6.98,time));
  immersed=max(immersed,smoothstep(.06,.68,-CAMERA_POSITION_WORLD.y)*.96);
  if(immersed>.02){
   vec3 deep=mix(vec3(.006,.013,.022),vec3(.011,.029,.036),smoothstep(-.48,.46,ray.y));
   float near_puddle=(1.-smoothstep(.38,.76,time));
   deep+=near_puddle*vec3(.009,.021,.027)*(.68+.32*n(ray.xz*73.+time*14.));
   ALBEDO=mix(ALBEDO,deep,min(.99,immersed*1.15));
  }
 }else{
  vec2 p=world.xz;
  vec2 sample_pos=p+vec2(0.,42.);
  float a=wave(sample_pos)+broken_wall(p);
  vec2 slope=(vec2(wave(sample_pos+vec2(.068,0))+broken_wall(p+vec2(.068,0)),wave(sample_pos+vec2(0,.068))+broken_wall(p+vec2(0,.068)))-a)/.068;
  vec2 r=texture(rnd,p*.019+time*.018).rg+texture(rnd,p*.056-time*.035).rg-1.;
  vec3 normal=normalize(vec3(-slope.x+r.x*.44,1.,-slope.y+r.y*.44));
  float fres=pow(1.-clamp(dot(normal,-ray),0.,1.),4.);
  vec3 ref=reflect(ray,normal);
  float spec=pow(max(0.,dot(ref,light)),42.);
  float rip=smoothstep(.08,.57,r.x*.38-r.y*.46+n(p*.71+time*.17)*.72);
  float foam=smoothstep(.91,1.78,a+.64*r.x+.48*r.y)*(.24+.54*rip);
  vec3 c=mix(vec3(.008,.045,.072),vec3(.038,.27,.29),clamp(a*.49+.2,0.,1.));
  c+=fres*horizon*.62+spec*.86+flash*.20;
  float shadow_track=exp(-pow((p.x+12.-time*6.0)/9.3,2.)-pow((p.y+13.-time*.7)/19.,2.));
  c*=1.-.84*shadow_track*smoothstep(.03,.45,time)*(1.-smoothstep(1.58,2.71,time));
  float crest=broken_wall(p);
  float fracture=smoothstep(1.48,3.55,crest)*rip*(.52+.35*fres);
  vec3 foam_light=mix(vec3(.22,.38,.42),vec3(.52,.65,.66),min(1.,.51*rip+.49*spec));
  ALBEDO=mix(mix(c,foam_light,max(foam,fracture)),horizon,smoothstep(18.,93.,dist));
  if(!FRONT_FACING || CAMERA_POSITION_WORLD.y < -.46){
   // Underside of the actual wave: thick absorbing blue water, moving
   // torn foam above, layered extinction; no pastel flat fill.
   float striation=pow(abs(dot(normal,normalize(vec3(-.25,.84,-.48)))),7.);
   float lace=smoothstep(.25,1.39,a+.42*r.x-.24*r.y);
   float path=exp(-dist*.13-max(0.,-CAMERA_POSITION_WORLD.y)*.085);
   vec3 depth=vec3(.007,.017,.024);
   float grain=.45*n(p*1.6+time*.78)+.55*n(p*3.1-time*.91);
   vec3 sheet=vec3(.027,.065,.09)+vec3(.18,.33,.36)*(lace*(.19+.44*grain)+striation*.12);
   ALBEDO=mix(depth,sheet,path*(.57+.36*fres));
  } else {
   ALBEDO=mix(ALBEDO,vec3(.009,.027,.039),under*.69);
  }
 }
}
