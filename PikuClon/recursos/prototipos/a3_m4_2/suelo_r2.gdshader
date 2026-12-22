shader_type spatial;
render_mode ambient_light_disabled,cull_disabled;
uniform sampler2D sol:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D luna:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform float mezcla;
uniform float rugosidad_visual=1.;
varying vec3 local;
void vertex(){local=VERTEX;}
float grano(vec2 p){
 vec2 u=fract(p);u=u*u*(3.-2.*u);
 vec4 h=fract(sin(dot(floor(p),vec2(12.23,31.64))+vec4(0.,12.23,31.64,43.87))*6582.);
 return mix(mix(h.x,h.y,u.x),mix(h.z,h.w,u.x),u.y);
}
void fragment(){
 vec3 dia=texture(sol,UV).rgb;
 vec3 azul=texture(luna,UV).rgb;
 // En las intersecciones, los texeles interiores quedan sin luz en Cycles.
 if(rugosidad_visual==0.){
  vec2 d=1./vec2(textureSize(sol,0));
  vec3 vecino=dia;
  vec3 nocturno=azul;
  for(int i=0;i<4;i++){
   vec2 offset=vec2(i<2?d.x:-d.x,i%2==0?d.y:-d.y);
   vecino=max(vecino,texture(sol,UV+offset).rgb);
   nocturno=max(nocturno,texture(luna,UV+offset).rgb);
  }
  dia=max(dia,vecino*.82);
  azul=max(azul,nocturno*.82);
 }
 float borde=1.-smoothstep(-146.,-62.,local.z);
 float h=grano(local.xz*.024);
 vec3 fondo=mix(vec3(.33,.27,.25),vec3(.18,.22,.29),mezcla);
 vec3 c=mix(dia,azul,mezcla);
 c=max(c,fondo*(.86+.25*h)*borde);
 float sendero=smoothstep(-110.,-81.,local.z)*(1.-smoothstep(-4.,23.,local.z));
 c=mix(c,mix(vec3(.88,.62,.34),vec3(.28,.29,.43),mezcla)*(.91+.12*h),sendero*.47);
 vec2 p=local.xy+local.z*.54;
 float textura=.933+.071*grano(p*.18)+.069*grano(p*.67);
 EMISSION=c*mix(1.,textura,rugosidad_visual);
 ALBEDO=dia*.38;
}
void light(){
 if(!LIGHT_IS_DIRECTIONAL){
  DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*smoothstep(-.4,.9,dot(NORMAL,LIGHT))/PI;
 }
}


