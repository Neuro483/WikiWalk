shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D hide_map : source_color, repeat_enable, filter_nearest_mipmap;
uniform float edge_flash = 0.0;
uniform float submerge = 0.0;
uniform bool beast_body = false;
// time, head turn, eye opening
uniform vec3 performance=vec3(0.);
varying vec3 anatomical;
varying vec3 flesh;
uniform float attention=0.0;
void vertex() {
 if (beast_body) {
  anatomical=vec3((UV.x-.5)/.75,(UV.y-.5)/.9,(UV2.x-.5)/1.6);
 } else {
  anatomical=VERTEX;
  VERTEX.x+=sin(performance.x*1.02+VERTEX.y*2.9)*.053*smoothstep(.08,.75,VERTEX.y);
 }
 flesh = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
 vec3 nn = normalize(NORMAL);
 float rim = pow(1.0 - clamp(abs(dot(nn, VIEW)), 0.0, 1.0), 2.25);
 vec3 hide_uv=beast_body ? anatomical*22.0 : flesh*.24;
 float t = texture(hide_map,hide_uv.xz + hide_uv.y*vec2(.65,.94)).r;
 float t2 = texture(hide_map,hide_uv.zy*1.5).r;
 float contour = smoothstep(.16, .95, rim) * (.64 + .36 * t);
 vec3 shadow = vec3(.021,.028,.034) * (.58 + .73*t2);
 vec3 reflected = vec3(.087,.15,.17) * contour * (.27 + edge_flash*.85);
 // A far flash reveals wet planes, not a frontal fill on the whole model.
 float flare=pow(clamp((edge_flash-.30)*1.25,0.,1.),.86);
 float wetplanes=max(0.,dot(nn,normalize(vec3(-.39,.68,.59))));
 float grain=smoothstep(.15,.80,t2+.25*t);
 ALBEDO = shadow + reflected + max(0.0,t-.65) * rim * vec3(.09,.105,.116) * edge_flash;
 ALBEDO+=vec3(.11,.18,.19)*wetplanes*grain*flare;
 if (beast_body) {
  vec2 fold = vec2((abs(anatomical.x)-.026)*1.22,anatomical.y-.077);
  float crease = 1.-smoothstep(.007,.012,length(fold*vec2(1.,1.4)));
  float pupil = (1.-smoothstep(.003,.008,length(fold*vec2(1.,2.15))))*
         smoothstep(.031,.076,anatomical.z)*performance.z;
  ALBEDO = mix(ALBEDO,ALBEDO*.50,crease*.72);
  ALBEDO += vec3(.49,.37,.20)*pupil*(.48+.38*flare+.19*attention);
 }
 // A long ray through water absorbs the body before close spray disappears.
 // The above-water silhouette and lightning response stay untouched.
 float depth = max(0.0,-flesh.y);
 float range = length(flesh-CAMERA_POSITION_WORLD);
 float absorption = 1.0-exp(-(.088*range+.079*depth));
 vec3 ray=normalize(flesh-CAMERA_POSITION_WORLD);
 vec3 water_medium=mix(vec3(.006,.013,.022),vec3(.011,.029,.036),smoothstep(-.48,.46,ray.y));
 ALBEDO=mix(ALBEDO,water_medium,absorption*min(1.0,submerge*1.27));
 if(!beast_body && submerge>.86 && absorption>.98){discard;}
}
