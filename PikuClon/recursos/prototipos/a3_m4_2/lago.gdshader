shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D entorno : hint_screen_texture,filter_linear,repeat_disable;
uniform float noche;
varying vec3 p;
varying float costa;
void vertex(){
    VERTEX.y+=2.6*sin(.031*VERTEX.x+.048*VERTEX.z+TIME*2.);
    p=VERTEX;
    vec4 clip=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(p.x,181.,-290.,1.);
    costa=.5-.5*clip.y/clip.w;
}
void fragment(){
    float vista=smoothstep(2.9,5.1,CAMERA_POSITION_WORLD.y)*(1.-smoothstep(760.,1625.,p.z)*(1.-smoothstep(4.5,6.1,CAMERA_POSITION_WORLD.y)));
    float t=TIME;
    float a=sin(.086*p.z+1.6*sin(.014*p.x+t)+t*1.35);
    float b=cos(.048*p.x+.13*p.z+sin(p.x*.027+t*1.41)-t*1.43);
    float c=sin(.019*p.x-.21*p.z+t*.67+b);
    vec2 uv=vec2(SCREEN_UV.x+.006*b,2.*costa-SCREEN_UV.y+.011*a+.007*b);
    vec3 reflejo=texture(entorno,clamp(uv,vec2(.002),vec2(.998))).rgb;
    float fondo=smoothstep(-580.,750.,p.z);
    vec3 agua=mix(vec3(.11,.80,.77),vec3(.035,.31,.57),fondo);
    agua*=mix(vec3(1.),vec3(.17,.33,.62),noche);
    agua=mix(agua,reflejo,(.38-.24*fondo)*smoothstep(-425.,-98.,p.z));
    float distancia=length(vec2(p.x-6000.,(p.z+241.)*.6));
    float ondas=exp(-distancia*.006)*smoothstep(.51,.91,sin(distancia*.18-t*3.+a));
    float brillo=smoothstep(.76,.98,.44*a+.36*b+.28*c);
    vec3 superficie=agua+vec3(.39,.73,.81)*(.06*a+.11*b+brillo*.63+ondas*.46);
    float orilla=.5*(854.+122.*cos(p.z*.006)+67.*sin(p.z*.013))-abs(p.x-6018.);
    float linea=orilla+3.1*b+1.9*c;
    float cresta=exp(-abs(linea-9.)*.04)*(.48+.48*cos(linea*.31-t*2.7+a));
    float faja=1.-smoothstep(4.,131.,orilla);
    vec3 turquesa=mix(vec3(.18,.84,.71),vec3(.05,.46,.54),noche);
    ALBEDO=mix(superficie,turquesa,.4*faja)+vec3(.66,.93,1.)*cresta*.76;
    ALPHA=.97*vista;
}




