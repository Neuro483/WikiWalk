shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D type_atlas : filter_nearest, repeat_disable;
uniform float story = 0.0;
float h(float p){return fract(sin(p*31.19+8.32)*4174.276);}
void fragment(){
 vec2 uv=UV;
 float column=floor(uv.x*56.);
 float rate=.89+2.21*h(column*2.7);
 float depth=uv.y*108.0-(story-50.0)*rate;
 vec2 grid=vec2(uv.x*56.,depth);
 vec2 f=fract(grid);
 float row=floor(depth);
 float lane=h(column);
 float gap=h(row + column*78.1);
 float digit=floor(h(row*1.7+column*31.1)*10.0);
 float gate=step(.24,f.x)*step(f.x,.79)*step(.12,f.y)*step(f.y,.86);
 vec2 tile=clamp((f-vec2(.24,.12))/vec2(.55,.74),vec2(.004),vec2(.996));
 vec2 ink_uv=vec2((digit+tile.x)/10.,tile.y);
 float glyph=texture(type_atlas,ink_uv).r*gate;
 float run=pow(.5+.5*sin(row*.57+column*1.42),1.9);
 vec3 tint=mix(vec3(.15,.31,.52),vec3(.306,.20,.43),h(column*.71));
 vec3 base=vec3(.014,.012,.042)+vec3(.014,.009,.023)*(.5+.5*sin(uv.y*22.+uv.x*12.566));
 ALBEDO=base+tint*glyph*(.21+.53*run)*step(.22,gap)*step(.08,lane);
}
