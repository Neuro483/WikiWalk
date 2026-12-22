shader_type spatial;
// Вырезка из архивного снимка: плоская, как в коллажах Гиллиама. Сама поворачивается к зрителю,
// поэтому не ошибается ни на склейке, ни в сфере. Плоскость ворот срезает того, кто в них вошёл.
render_mode unshaded, world_vertex_coords, cull_disabled, shadows_disabled;
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 crop = vec4(0.0,0.0,1.0,1.0); // corner and size inside the sheet
uniform vec3 pivot = vec3(0.0);
uniform float face = 1.0;
uniform vec4 gate = vec4(0.0); // xyz the normal, w the distance; zero turns the cut off
varying vec3 world;
void vertex(){
 if(face>.5){
  vec3 d=CAMERA_POSITION_WORLD-pivot;
  float a=atan(d.x,d.z);
  vec3 p=VERTEX-pivot;
  VERTEX=pivot+vec3(cos(a)*p.x+sin(a)*p.z,p.y,cos(a)*p.z-sin(a)*p.x);
 }
 world=VERTEX;
}
void fragment(){
 if(dot(gate.xyz,gate.xyz)>.5&&dot(world,gate.xyz)>gate.w)discard;
 vec4 c=texture(picture,crop.xy+clamp(UV,.004,.996)*crop.zw);
 if(c.a<.5)discard;
 ALBEDO=c.rgb*tint.rgb;
}
