shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)
render_mode unshaded, cull_disabled;
varying vec3 bank_position;
void vertex(){bank_position=VERTEX;}
void fragment(){
 vec2 x=bank_position.xz;
 float reach=clamp(length(x)*.20,0.,1.);
 float angle=1.-abs(dot(normalize(VIEW),normalize(NORMAL)));
 // Small light strokes, not ocean ripples. They ride the same face as the leaf beds.
 float wave=sin(x.y*17.0+x.x*.72+WW360_CLOCK*.65+1.3*sin(x.x*3.5+x.y));
 float patch=smoothstep(.22,.94,sin(x.x*5.7+x.y*3.2)*.5+.5);
 float highlight=smoothstep(.86,1.,wave)*patch;
 float shelf=smoothstep(.64,1.,reach);
 vec3 deep=vec3(.059,.088,.111);
 vec3 ripple=mix(deep,vec3(.176,.242,.271),pow(angle,2.4));
 vec3 reflection=vec3(.226,.178,.135);
 float dusk=exp(-pow((x.x+2.35+.30*x.y)*.45,2.0))*.27;
 ALBEDO=mix(ripple,reflection,dusk*pow(angle,2.1))+highlight*vec3(.026,.030,.037)+shelf*vec3(.011,.018,.016);
}
