shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// Real scan of a giant isopod. UV2.x = distance from the hip (0..1), UV2.y = step phase,
// COLOR.r = body / leg / antenna / mouthparts. Nothing here depends on the frame rate.
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_disable, filter_linear;
uniform sampler2D detail : repeat_disable, filter_linear;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 dust : source_color = vec4(.80,.78,.74,1.0);
uniform vec4 eye_tint : source_color = vec4(.78,.52,.20,1.0);
uniform float grain = 2.3;
uniform float planar = 0.0;      // 1 = one picture laid over the whole back (graffiti)
uniform vec4 picture = vec4(1.0,1.0,0.0,0.0);
uniform float gait = 0.0;
uniform float stride = 0.055;
uniform float lift = 0.045;
uniform float clock = 0.0;
uniform float feel = 1.0;
uniform float chew = 0.0;
uniform float nod = 0.0;
uniform float twist = 0.0;
uniform float curl : hint_range(0.0,1.0) = 0.0;
uniform float roll = 0.0;
uniform vec4 maw = vec4(0.0,0.105,0.0,0.0); // centre xy, half axes; a hole opens in the stone face
uniform float shine = 0.0;
varying vec3 rest;
varying vec3 ax;
varying vec3 ay;
varying vec3 az;
varying vec3 part;
vec2 spin(vec2 v,float a){float c=cos(a);float s=sin(a);return vec2(c*v.x-s*v.y,s*v.x+c*v.y);}
void vertex(){
 rest=VERTEX;
 part=vec3(step(.2,COLOR.r)*step(COLOR.r,.5),step(.5,COLOR.r)*step(COLOR.r,.85),step(.85,COLOR.r));
 vec3 p=VERTEX;
 vec3 ex=vec3(1.0,0.0,0.0);
 vec3 ey=vec3(0.0,1.0,0.0);
 vec3 ez=vec3(0.0,0.0,1.0);
 float w=UV2.x;
 float a=6.2831853*UV2.y+gait;
 float open_=1.0-curl;
 p.z+=part.x*w*stride*sin(a)*open_;
 p.y+=part.x*w*w*lift*max(0.0,cos(a))*open_;
 p.x-=part.x*w*sign(rest.x)*lift*.55*max(0.0,cos(a))*open_;
 p.x+=part.y*w*w*feel*.055*sin(clock*2.7+UV2.y*9.0);
 p.y+=part.y*w*w*feel*(.030+.045*sin(clock*3.9+UV2.y*21.0));
 p.z+=part.y*w*w*feel*.030*cos(clock*2.1+UV2.y*13.0);
 float bite=sin(clock*17.0+UV2.y*6.2831853);
 p.x+=part.z*w*chew*.016*sign(rest.x+.0001)*bite;
 p.y-=part.z*w*chew*.010*(1.0+bite);
 // the head shield nods about the first plate
 float neck=smoothstep(.27,.41,rest.z);
 float na=nod*neck;
 vec2 h=spin(vec2(p.y-.17,p.z-.30),-na);
 p.y=h.x+.17;p.z=h.y+.30;
 vec2 q=spin(vec2(ey.y,ey.z),-na);ey=vec3(0.0,q.x,q.y);
 q=spin(vec2(ez.y,ez.z),-na);ez=vec3(0.0,q.x,q.y);
 float ta=twist*neck;
 vec2 g=spin(vec2(p.x,p.z-.30),-ta);
 p.x=g.x;p.z=g.y+.30;
 ex.xz=spin(ex.xz,-ta);ey.xz=spin(ey.xz,-ta);ez.xz=spin(ez.xz,-ta);
 // a frightened woodlouse becomes a pebble
 if(curl>.002){
  float k=curl*5.95;
  float r=1.0/k;
  p.y=mix(p.y,max(p.y,.13),curl*(part.x+part.y+part.z)*.8);
  p.x*=1.0-.42*curl*(part.x*w);
  float th=k*(p.z+.02);
  float rad=r+(p.y-.15);
  p=vec3(p.x,.15-r+rad*cos(th),-.02+rad*sin(th));
  p.y+=curl*curl*(r+.205-.15+r-.30);
  float cb=cos(th);float sb=sin(th);
  mat3 bend=mat3(vec3(1.0,0.0,0.0),vec3(0.0,cb,sb),vec3(0.0,-sb,cb));
  ex=bend*ex;ey=bend*ey;ez=bend*ez;
  float cy=.15-r+curl*curl*(r+.205-.15+r-.30);
  float ro=roll*smoothstep(.9,1.0,curl);
  float cr=cos(ro);float sr=sin(ro);
  mat3 turn=mat3(vec3(1.0,0.0,0.0),vec3(0.0,cr,sr),vec3(0.0,-sr,cr));
  p=turn*(p-vec3(0.0,cy,-.02))+vec3(0.0,cy,-.02);
  ex=turn*ex;ey=turn*ey;ez=turn*ez;
 }
 VERTEX=p;
 NORMAL=normalize(ex*NORMAL.x+ey*NORMAL.y+ez*NORMAL.z);
 mat3 m=mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX);
 ax=normalize(m*ex);ay=normalize(m*ey);az=normalize(m*ez);
}
void fragment(){
 if(maw.z>.001){
  vec2 e=(rest.xy-maw.xy)/maw.zw;
  if(rest.z>.31&&dot(e,e)<1.0)discard;
 }
 vec3 n=texture(relief,UV).rgb*2.0-1.0;
 n=normalize(n);
 vec3 d=texture(detail,UV).rgb;
 NORMAL=normalize(ax*n.x+ay*n.y+az*n.z);
 vec3 b=pow(abs(n),vec3(3.0));
 b/=b.x+b.y+b.z;
 vec3 g=rest*grain;
 vec3 body=texture(rock,g.zy).rgb*b.x+texture(rock,g.xz).rgb*b.y+texture(rock,g.xy).rgb*b.z;
 if(planar>.001){
  // the picture wraps from flank to flank like paint on a slab
  float arc=rest.x*(1.0+.55*smoothstep(.0,.30,.36-rest.y));
  vec3 laid=texture(rock,vec2(rest.z,-arc)*picture.xy+picture.zw).rgb;
  body=mix(body,laid,planar*smoothstep(.10,.17,rest.y));
 }
 float legs=clamp(part.x+part.y+part.z,0.0,1.0);
 vec3 c=body*tint.rgb;
 c=mix(c,c*vec3(.66,.60,.58),legs);
 c=mix(c,dust.rgb*dot(body,vec3(.45)),.55*d.g*(1.0-.5*legs));
 c*=mix(.26,1.0,d.r);
 float eye=d.b;
 // ommatidia: a real compound eye is a lattice, not a pupil
 vec2 lat=rest.xy*mat2(vec2(190.0,0.0),vec2(95.0,164.5));
 vec2 cell=abs(fract(lat)-.5);
 float facet=smoothstep(.50,.30,max(cell.x,cell.y));
 c=mix(c,eye_tint.rgb*(.30+.85*facet),eye);
 ALBEDO=c;
 ROUGHNESS=mix(mix(.93,.46,shine),.22,eye);
 SPECULAR=mix(.28,.62,max(eye,shine));
 EMISSION=eye_tint.rgb*eye*.16*(.5+facet);
}
