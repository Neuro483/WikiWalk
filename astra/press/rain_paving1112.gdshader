shader_type spatial;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 world_p;
void vertex() { world_p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment() {
 vec2 p=world_p.xz;
 vec3 rock=texture(stone,p*vec2(.45,.44)).rgb;
 float damp=texture(stone,p*.18+vec2(.3,.5)).r;
 float gray=dot(rock,vec3(.299,.587,.114));
 ALBEDO=mix(vec3(gray),rock,.12)*mix(vec3(.27,.40,.55),vec3(.43,.48,.57),smoothstep(.20,.75,damp));
 ROUGHNESS=mix(.28,.65,smoothstep(.22,.72,damp));
 SPECULAR=.43;
 vec3 v=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);
 vec3 r=reflect(-v,vec3(0.,1.,0.));
 vec2 hit=p+max(0.,3.18-world_p.y)*r.xz/max(.09,r.y);
 float glow=0.;
 for(int i=0;i<3;i++){
  float z=8.-9.*float(i);
  float near_x=abs(abs(hit.x)-2.72);
  vec2 spot=vec2(near_x*.89,(hit.y-z)*.53);
  glow+=exp(-dot(spot,spot)*3.2);
 }
 EMISSION=vec3(.18,.084,.027)*min(glow,1.)*smoothstep(.12,.45,damp)*
 (1.-smoothstep(.2,.8,max(0.,v.y)))*smoothstep(.69,.98,(INV_VIEW_MATRIX*vec4(NORMAL,0.0)).y);
}
