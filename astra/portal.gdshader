shader_type canvas_item;
render_mode unshaded;
uniform sampler2D abyss : source_color,filter_linear,repeat_disable;
uniform float phase;
uniform float dive;
uniform float when;
uniform int style;
void fragment(){
 vec2 uv=UV;
 vec2 p=uv-vec2(.5,.5);
 p.x*=1.7778;
 float r=length(p);
 vec4 col=vec4(0.);
 if(phase<1.){
  float t=phase*phase*(3.-2.*phase);
  float mask=r;
  if(style==0)mask=max(abs(p.x)*1.12,abs(p.y)*2.);
  if(style==1)mask=1.-uv.y+.054*sin(uv.x*13.+when*6.)+.023*sin(uv.x*42.-when*5.);
  if(style==3)mask=uv.x+.14*sin(uv.y*3.14);
  float edge=mask-t*1.18;
  vec2 q=.5+(uv-.5)*(1.-.4*t);
  col=texture(TEXTURE,q);
  col.a=smoothstep(-.025,.01,edge);
  col.rgb+=vec3(.21,.56,.98)*exp(-abs(edge)*86.);
 }
 if(style==4 && phase<1.){
  vec2 tile=floor(uv*vec2(48.,27.));
  float delay=fract(sin(dot(tile,vec2(74.723,12.181)))*4531.22);
  float sweep=phase*1.72-.62*delay-.89*uv.x;
  col=texture(TEXTURE,uv);
  col.rgb=mix(col.rgb,vec3(.11,.22,.85),.68*smoothstep(-.17,-.03,sweep));
  col.a=1.-step(.0,sweep);
 }
 if(phase<1. && style>=5){
  float t=smoothstep(0.,1.,phase);
  float h=abs(uv.y-.5);
  vec2 q=uv;
  float opacity=1.;
  if(style==5){
   q=.5+(uv-.5)*(1.-.77*t);
   opacity=smoothstep(t*.54-.018,t*.54+.015,h);
  }
  if(style==6){
   float blades=cos(6.*atan(p.y,p.x)+t*3.);
   opacity=smoothstep(-.02,.02,r*(.95+.045*blades)-t*1.08);
  }
  if(style==7){
   q.y=fract(uv.y+t);
   opacity=step(t,1.-uv.y);
  }
  if(style==8){
   float angle=fract(atan(p.x,-p.y)/6.283185+1.);
   opacity=smoothstep(t-.01,t+.01,angle);
  }
  if(style==9){
   float line=floor(uv.y*26.);
   float delay=fract(sin(line*37.)*391.4);
   float slide=smoothstep(delay*.36,.64+delay*.36,phase);
   q.x=uv.x+slide;
   opacity=1.-step(1.,q.x);
  }
  if(style==10 || style==11)opacity=1.-t;
  col=texture(TEXTURE,q);
  col.a=opacity;
  if(style==6)col.rgb=mix(col.rgb,vec3(1.),.66*sin(t*3.14159));
  if(style==7)col.rgb*=1.-.65*sin(t*3.14159);
 }
 if(dive>0.){
  vec3 water=mix(vec3(.012,.065,.14),vec3(.08,.47,.54),pow(1.-uv.y,3.));
  float idx=clamp(floor((when-16.05)*12.),0.,63.);
  vec2 film=(vec2(mod(idx,8.),floor(idx/8.))+.004+.992*uv)/8.;
  water=water*.27+texture(abyss,film).rgb*.92;
  for(int j=0;j<28;j++){
   float n=float(j);
   vec2 b=vec2(fract(n*27.341)+.026*sin(n+when*5.),fract(n*5.388-when*(.36+fract(n*.39))));
   float d=length((uv-b)*vec2(1.777,1.));
   float size=.009+.05*fract(n*67.32);
   water+=vec3(.34,.67,.8)*exp(-abs(d-size)*430.)*(.54+.43*sin(n+when));
  }
  col=vec4(mix(col.rgb,water,dive),max(col.a,dive));
 }
 COLOR=col;
}
