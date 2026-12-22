shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 pigmento : source_color;
uniform float rugosidad;
uniform float metal;
uniform float veta;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float ruido(vec2 x){
 vec2 p=floor(x);vec2 f=fract(x); f=f*f*(3.-2.*f);
 vec4 h=fract(sin(dot(p,vec2(13.917,71.57))+vec4(0.,13.917,71.57,85.487))*4579.);
 return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);
}
void fragment(){
 vec2 uv=pos.xy+pos.z*.33;
 float grano=ruido(uv*83.);
 float fibra=ruido(uv*vec2(4.,mix(7.,54.,veta))+grano*.19);
 float cavidad=smoothstep(-.86,.42,(mat3(INV_VIEW_MATRIX)*NORMAL).y);
 ALBEDO=pigmento*(.88+.12*fibra+.065*grano)*mix(.82,1.,cavidad);
 ROUGHNESS=clamp(rugosidad+.08*(grano-.5),.2,1.);
 METALLIC=metal;
 SPECULAR=.31;
}