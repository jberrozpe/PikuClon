shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float noche;
uniform bool ceniza;
float hash(vec2 p){
    vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
float ruido(vec2 p){
    vec2 i=floor(p);
    vec2 f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
    vec2 q=vec2(UV.x-.5,1.-UV.y);
    float t=TIME*(ceniza?.32:.88)+MODEL_MATRIX[3].x;
    vec2 u=vec2(q.x*5.,q.y*4.-t);
    float g=ruido(u)+.5*ruido(u*2.7+t*.29)+.23*ruido(u*5.2);
    float x=q.x+.084*(g-.85)+.065*sin(t+q.y*6.);
    float ancho=.09+q.y*.37;
    float forma=1.-smoothstep(.0,ancho,abs(x));
    float a=forma*smoothstep(0.,.11,q.y)*(1.-smoothstep(.26,1.,q.y))*smoothstep(.18,1.32,g);
    vec3 vapor=mix(vec3(.47,.95,1.),vec3(.96,1.,1.),q.y);
    vec3 humo=mix(vec3(1.,.34,.075),vec3(.51,.425,.56),smoothstep(.01,.47,q.y));
    ALBEDO=(ceniza?humo:vapor)*mix(vec3(1.),vec3(.54,.65,.82),noche);
    ALPHA=a*(ceniza?.92:.72);
}
