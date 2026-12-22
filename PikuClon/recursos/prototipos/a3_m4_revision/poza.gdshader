shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D entorno : hint_screen_texture,filter_linear,repeat_disable;
uniform float noche;
varying vec3 p;
void vertex(){p=VERTEX;VERTEX.y+=2.*sin(p.x*.044+TIME*2.+p.z*.051);}
void fragment(){
    float t=TIME;
    float a=sin(.082*p.z+t+.64*sin(.017*p.x+t));
    float b=cos(.048*p.x+.16*p.z-t*1.35);
    float c=sin(.021*p.x-.21*p.z+.6*t+b);
    vec2 uv=SCREEN_UV+vec2(.007*b,-.036-.19*UV.y+.009*a);
    vec3 reflejo=texture(entorno,clamp(uv,vec2(.001),vec2(.999))).rgb;
    float ondas=pow(max(0.,.43*a+.34*b+.23*c),6.);
    vec3 azul=mix(vec3(.06,.68,.66),vec3(.026,.165,.31),smoothstep(.0,.68,UV.y));
    ALBEDO=mix(azul,reflejo,.32)+vec3(.43,.88,.92)*(.052*a+.088*b+.5*ondas);
    ALBEDO*=1.-noche*.34;
    ALPHA=.94;
}
