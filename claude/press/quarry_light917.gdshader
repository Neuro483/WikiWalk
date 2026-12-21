shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 mist;
uniform bool night;
uniform float range_m;
uniform float blend;
uniform sampler2DArray tiles : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 tile_uv;
varying float fade;
varying vec3 front_tint;
varying vec3 back_tint;
varying vec3 quarry_pos;
varying float quarry_fog;
const vec2 QUARRY_AXIS=vec2(-.554700196,-.832050294);
const vec2 QUARRY_SIDE=vec2(.832050294,-.554700196);
const float QUARRY_LEN=7.21110255;
const float QUARRY_STEP=3.14159265/12.;
const float QUARRY_RADIUS=1.93331748;
void vertex(){
 quarry_pos=VERTEX;
 float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
 float f=smoothstep(0.06,1.0,d/range_m)*(1.-.84*COLOR.b);
 quarry_fog=f;
 vec2 meta=round(COLOR.rg*255.);
 vec2 uv=meta.x<.5?VERTEX.zy:(meta.x<1.5?VERTEX.xz:VERTEX.xy);
 tile_uv=vec3(uv*vec2(1.,-1.)/(meta.y==2.?3.6:2.65),meta.y);
 if(meta.y==7.)tile_uv.xy=vec2((VERTEX.x-5.)*.5,VERTEX.z*.34);
 if(meta.y==6.)tile_uv.xy=uv*vec2(.64,.29);
 fade=smoothstep(5.,21.,d);
 front_tint=mix(mix(CUSTOM0.rgb,CUSTOM2.rgb,blend),mist,f);
 back_tint=mix(mix(CUSTOM1.rgb,CUSTOM3.rgb,blend),mist,f);
}
void fragment(){
 float pattern=.35+.75*texture(tiles,tile_uv).r;
 vec3 tint=FRONT_FACING?front_tint:back_tint;
 if (abs(tile_uv.z-2.)<.1) {
  // The cut limestone just past the first arch was baked with discontinuous
  // lighting on long triangles. Match the precise inner twelve-sided ring,
  // not the nearby outer wall, carved ribs, columns or floor.
  vec2 local=quarry_pos.xz-vec2(0.,5.);
  float d=dot(local,QUARRY_AXIS);
  float x=dot(local,QUARRY_SIDE);
  float crown=quarry_pos.y-(4.24-2.*d/QUARRY_LEN);
  float slice=(floor(clamp(atan(crown,x),0.,3.14159265-.0001)/QUARRY_STEP)+.5)*QUARRY_STEP;
  float shell=dot(vec2(x,crown),vec2(cos(slice),sin(slice)));
  float mask=(1.-smoothstep(.002,.006,abs(shell-QUARRY_RADIUS)))
      *smoothstep(.035,.34,crown)*smoothstep(.01,.20,d)*(1.-smoothstep(QUARRY_LEN-.25,QUARRY_LEN-.015,d));
  if (mask>.001) {
   vec3 lamp=vec3(-1.,4.52,3.8);
   float range_to_lamp=distance(quarry_pos,lamp);
   vec3 inward=normalize(vec3(-QUARRY_SIDE.x*cos(slice),-sin(slice),-QUARRY_SIDE.y*cos(slice)));
   float incidence=.47+.53*max(0.,dot(inward,normalize(lamp-quarry_pos)));
   float lamplight=(1.-smoothstep(.24,4.8,range_to_lamp))*incidence;
   vec3 cold=mix(vec3(.108,.109,.169),vec3(.078,.106,.183),blend);
   vec3 brass=mix(vec3(.446,.268,.205),vec3(.38,.249,.229),blend);
   vec3 smooth_tint=mix(cold+brass*lamplight,mist,quarry_fog);
   tint=mix(tint,smooth_tint,mask);
  }
 }
 ALBEDO=tint*mix(pattern,1.,fade);
 if(night)ALBEDO=pow(ALBEDO,vec3(1.12))*vec3(1.04,1.03,1.04);
}
