shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D fondo : source_color, filter_linear_mipmap;
uniform float noche;
uniform int modo;
uniform vec3 tono : source_color;
float hash(vec2 p){return fract(sin(dot(p,vec2(71.11,17.33)))*4325.2);}
float oleaje(vec2 p){
 vec2 u=fract(p);u=u*u*(3.-2.*u);vec2 i=floor(p);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);
}
void vertex(){
 if(modo==1){
  VERTEX.z+=90.*(1.-exp(-UV.y*12.))+5.*sin(UV.x*41.+TIME)*UV.y;
  VERTEX.x+=(UV.x-.5)*UV.y*48.;
 }else if(modo==2){
  VERTEX.z+=(UV.y-.5)*922.;
  VERTEX.y+=3.*sin(60.*UV.x+TIME*1.6)+2.*cos(UV.y*62.-TIME)+2.4*sin(131.*UV.x+UV.y*28.+TIME*2.7);
 }
}
void fragment(){
 vec2 uv=UV;
 vec3 c=vec3(0.);
 float a=1.;
 if(modo==0){
  vec3 dia=texture(fondo,uv).rgb;
  vec3 azul=dia*vec3(.12,.25,.49)+vec3(.008,.025,.09);
  vec2 q=uv*vec2(102.,56.);
  azul+=smoothstep(.72,.99,hash(floor(q)))*(1.-smoothstep(.02,.08,length(fract(q)-.5)))*(1.-smoothstep(.17,.48,uv.y));
  float luna=length((uv-vec2(.43,.227))*vec2(1.78,1.));
  azul+=vec3(.52,.92,1.)*(.46*exp(-luna*28.)+1.-smoothstep(.032,.034,luna));
  c=mix(dia,azul,noche);
 }else if(modo==1){
  float y=uv.y;
  float t=sqrt(y+.001)-TIME*.48;
  float x=uv.x+.014*oleaje(vec2(uv.x*9.,t*14.))+.012*sin(uv.y*8.+TIME);
  float r=oleaje(vec2(x*19.,t*5.));
  float hilo=oleaje(vec2(x*84.,t*8.));
  float espuma=pow(1.-y,18.)+.83*smoothstep(.71,.98,y+.11*hilo);
  c=mix(vec3(.1,.45,.69),vec3(.41,.89,.98),r*.76+hilo*.35);
  c=mix(c,vec3(.96,1.,1.),clamp(espuma+smoothstep(.59,.87,hilo)*.65+smoothstep(.32,.54,abs(x-.5)),0.,1.));
  c*=mix(vec3(1.),vec3(.35,.76,1.),noche);
  a=smoothstep(0.,.062,x)*(1.-smoothstep(.94,1.,x))*.96;
 }else if(modo==2){
  float y=uv.y;
  vec2 p=uv*vec2(53.,46.);
  float n=oleaje(p+vec2(TIME*.54,sin(p.x*.62+TIME)));
  float r=oleaje(p*vec2(2.4,3.8)+vec2(-TIME*1.1,n*2.7));
  float brillos=smoothstep(.68,.92,r*.67+n*.42);
  vec3 ref=mix(vec3(.05,.46,.54),vec3(.12,.77,.71),n);
  c=mix(ref,vec3(.035,.36,.63),smoothstep(.05,.46,y)*.84);
  float luz=exp(-abs(uv.x-.46+.04*(r-.5))*15.);
  c+=vec3(.67,.85,.82)*(brillos*.41+.24*luz*r+.085*smoothstep(.4,.8,n));
  c*=mix(vec3(1.),vec3(.14,.37,.65),noche);
  c+=noche*vec3(.95,.62,.18)*pow(.5+.5*cos(uv.x*47.+n*1.5),12.)*r*.62;
  float caustica=abs(sin(uv.x*98.+n*9.+TIME*.9)+cos(uv.y*58.+r*3.+TIME*.7));
  c+=mix(vec3(.1,.27,.25),vec3(.025,.11,.21),noche)*(1.-smoothstep(.0,.075,caustica));
  float reflejo=pow(max(0.,dot(normalize(NORMAL),normalize(VIEW+vec3(.13,.74,.05)))),30.);
  c+=vec3(.54,.8,.83)*reflejo*(1.-.7*noche);
  c+=.22*(1.-smoothstep(0.,.013,y));
  a=smoothstep(-.01,.01,y);
 }else{
  c=tono;
  float d=distance(uv,vec2(.5));
  a=exp(-d*8.)*(1.-smoothstep(.36,.5,d))*(.23+.72*noche);
 }
 ALBEDO=c;
 ALPHA=a;
}