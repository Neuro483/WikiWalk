shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 mist;
uniform bool night;
uniform float range_m;
uniform float blend;
uniform float story_dusk=0.;
uniform float story_threshold=0.;
uniform bool story_clock_dial=false;
varying vec3 world_local;
uniform sampler2DArray tiles : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 tile_uv;
varying float fade;
varying vec3 front_tint;
varying vec3 back_tint;
void vertex(){
 world_local=VERTEX;
 float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
 float f=smoothstep(0.06,1.0,d/range_m)*(1.-.84*COLOR.b);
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
 // Only the three authored planes of the legacy decorative dial. The
 // stone drum, walkable ramp and distant skyline keep their mesh and UVs.
 if(story_clock_dial && length(world_local.yz-vec2(17.,0.))<4.445
    && (abs(world_local.x+6.80)<.004 || abs(world_local.x+6.77)<.004 || abs(world_local.x+6.75)<.004)){
  discard;
 }
 float pattern=.35+.75*texture(tiles,tile_uv).r;
 ALBEDO=(FRONT_FACING?front_tint:back_tint)*mix(pattern,1.,fade);
 if(night)ALBEDO=pow(ALBEDO,vec3(1.12))*vec3(1.04,1.03,1.04);
 vec3 light=ALBEDO;
 float brightness=dot(light,vec3(.299,.587,.114));
 ALBEDO=mix(light,mix(vec3(brightness),light,.70)*vec3(.93,1.03,1.14),story_dusk);
 // Light arriving at the end of one corridor, not an image layer.
 float pool=max(0.,1.-length((world_local-vec3(6.,1.2,5.8))*vec3(.18,.12,.099)));
 ALBEDO=mix(ALBEDO,mix(vec3(brightness),light,.31)*vec3(1.22,1.03,.86)+vec3(.075,.054,.042),story_threshold*pool*pool);

}
