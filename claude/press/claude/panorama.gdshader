shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
// One real equirectangular photograph for the sky, the buildings and the ground:
// the ground is projected from the height of the lens, so it lies flat under the feet.
uniform sampler2D pano : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 lens = vec3(0.0,1.62,0.0);
uniform vec4 low : source_color = vec4(1.0);
uniform vec4 high : source_color = vec4(1.0);
uniform float turn = 0.0;
uniform float gain = 1.0;
uniform float colour = 1.0;
uniform float vmin = 0.0;
uniform float vmax = 1.0;
uniform vec4 haze : source_color = vec4(1.0,1.0,1.0,0.0);
varying vec3 ray;
void vertex(){ray=VERTEX-lens;}
void fragment(){
 vec3 d=normalize(ray);
 vec2 uv=vec2(atan(d.x,-d.z)/6.28318531+.5+turn,(acos(clamp(d.y,-1.0,1.0))/3.14159265-vmin)/(vmax-vmin));
 vec2 gx=dFdx(uv);
 vec2 gy=dFdy(uv);
 gx.x-=round(gx.x);
 gy.x-=round(gy.x);
 vec3 c=textureGrad(pano,vec2(uv.x,clamp(uv.y,.002,.998)),gx,gy).rgb;
 float g=dot(c,vec3(.299,.587,.114));
 c=mix(vec3(g),c,colour)*gain;
 c*=mix(low.rgb,high.rgb,smoothstep(-.02,.62,d.y));
 c=mix(c,haze.rgb,haze.a*exp(-abs(d.y)*9.0));
 ALBEDO=c;
}
