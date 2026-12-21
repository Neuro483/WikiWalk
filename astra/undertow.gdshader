shader_type canvas_item;
render_mode unshaded;
uniform float story = 0.0;
float h(float p){return fract(sin(p*47.13 + 19.5)*4713.71);}
void fragment(){
 vec2 uv=UV;
 vec2 p=(uv-.5)*vec2(1.78,1.0);
 float sink=smoothstep(15.91,17.15,story);
 float depth=smoothstep(16.52,17.72,story);
 float surf=smoothstep(15.67,16.58,story);
 // Ground is revealed along the direction of fall. Retain the water
 // around the edges for a little longer, then clear it before impact.
 float ingress=story-.085*length(p)+.095*(uv.y-.5);
 // Curving ribbons come from the same falling direction as the pavers.
 float flow=.062*sin(uv.x*10.0+uv.y*4.4-story*2.4)+.034*sin(uv.y*18.-story*3.1);
 float opening=smoothstep(17.87,18.53,ingress+flow);
 float after=smoothstep(18.86,19.41,story);
 float hinge=smoothstep(17.37,17.74,story);
 float core=max(mix(sink*.72,sink*(.87+.13*hinge),depth) * (1.-opening),.12*surf*(1.-after));
 float edge=smoothstep(.15,.83,length(p)) * (1.-after) * surf * mix(.28,.11,opening);
 vec3 color=mix(vec3(.006,.026,.043),vec3(.009,.018,.028),sink);
 float beam=exp(-length((uv-vec2(.51,.06))*vec2(2.4,1.3))*7.);
 color+=vec3(.035,.091,.13)*beam*(1.-sink)*surf;
 float motes=0.;
 for(int i=0;i<24;i++){
  float n=float(i);
  float st=story-15.72;
  float k=fract(h(n*2.7)+st*(.21+.53*h(n*3.1)));
  vec2 spot=vec2(h(n*1.16)+.022*sin(st*4.3+n),1.-k);
  vec2 d=(uv-spot)*vec2(1.78,1.0);
  float size=(.0011+.0030*h(n*.31))*(.36+.84*k);
  motes+=exp(-dot(d,d)/(size*size*2.0))*(.23+.65*h(n*4.2));
 }
 color+=vec3(.22,.32,.37)*motes*(.14+.53*(1.-opening));
 // A few caught bubbles keep moving through the dark join. They are dim
 // specular crescents, not a second blue background or a view of the seabed.
 float carry=smoothstep(16.34,16.92,story)*(1.-smoothstep(18.22,18.65,story));
 float trail=0.;
 for(int i=0;i<7;i++){
  float n=float(i);
  float st=story-16.35;
  float travel=fract(.09+n*.137+st*(.35+.095*h(n*8.)));
  vec2 origin=vec2(.31+.37*h(n*1.72)+.014*sin(st*3.+n),1.16-1.27*travel);
  vec2 off=(uv-origin)*vec2(1.76,1.);
  off.y*=.57;
  float r=.005+.005*h(n*7.31);
  float crescent=exp(-abs(length(off)-r)*486.)*smoothstep(.20,.95,dot(normalize(off+vec2(.0001)),normalize(vec2(-.37,-1.))));
  trail+=crescent*smoothstep(.03,.16,travel)*(1.-smoothstep(.79,.99,travel));
 }
 color+=carry*vec3(.118,.192,.209)*trail;

 // Light entering the water recedes upward while the camera sinks.
 // The fan is broad and broken by moving waves; the bottom remains opaque.
 float breath=smoothstep(16.02,16.58,story)*(1.-smoothstep(17.58,18.48,story));
 float ydist=max(0.,uv.y+.16*(story-16.));
 float fan=exp(-ydist*4.6)*exp(-pow((p.x+.12*sin(story*2.7))/(.54+ydist*.64),2.));
 float filaments=.64+.16*sin(p.x*17.+ydist*21.-story*5.2)+.20*sin(p.x*10.-ydist*8.+story*2.);
 color+=vec3(.106,.195,.228)*fan*filaments*breath;

 float waterline=smoothstep(15.96,16.17,story)*(1.-smoothstep(16.24,16.59,story));
 float y=uv.y-.54-.22*sin((story-16.04)*8.)-.03*sin(14.*uv.x+12.*story);
 float splash=waterline*exp(-abs(y)*18.);
 color+=vec3(.025,.079,.095)*splash;
 float cover=clamp(core*.982+edge+.56*splash,0.,1.);
 COLOR=vec4(color,cover);
}
