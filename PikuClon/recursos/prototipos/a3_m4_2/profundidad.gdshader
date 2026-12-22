shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float noche;
void fragment(){
    vec2 p=UV;
    float fondo=.97-.46*pow(abs(p.x*2.-1.),3.)+.029*sin(p.x*27.)+.017*sin(p.x*67.);
    if(p.y>fondo){discard;}
    float t=TIME*.54;
    float onda=sin(p.x*45.+sin(p.y*8.+t)*2.-t)+cos(p.x*72.+p.y*5.+t);
    vec3 azul=mix(vec3(.09,.68,.77),vec3(.018,.19,.32),smoothstep(.0,.84,p.y));
    azul+=vec3(.11,.18,.17)*smoothstep(.84,1.9,onda)*(1.-p.y);
    azul+=vec3(.47,.81,.82)*(1.-smoothstep(.0,.067,p.y));
    azul*=.58+.42*smoothstep(0.,.32,fondo-p.y);
    ALBEDO=azul*mix(vec3(1.),vec3(.23,.41,.69),noche);
}

