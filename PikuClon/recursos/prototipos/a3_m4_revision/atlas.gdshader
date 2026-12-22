shader_type spatial;
render_mode cull_disabled,ambient_light_disabled;
uniform sampler2D sol : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D luna : source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 tono : source_color;
uniform float noche;
uniform bool metal;
uniform bool congelado;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
void fragment(){
    vec3 luz=mix(texture(sol,UV).rgb,texture(luna,UV).rgb,noche);
    vec3 dir=normalize(n)*(FRONT_FACING?1.:-1.);
    float cara=smoothstep(-.86,.94,dot(dir,normalize(vec3(-.5,.75,.49))));
    vec3 ambiente=mix(vec3(.48,.5,.68)+vec3(.73,.68,.45)*cara,vec3(.17,.24,.43)+vec3(.14,.25,.4)*cara,noche);
    float interior=step(13000.,p.x);
    vec3 c=mix(tono*ambiente,luz,.66);
    if(interior>.5){
        float x=p.x-(p.x>17500.?19000.:15000.);
        float d=length(vec2(x,p.y-251.));
        vec3 tinte=p.x>17500.?vec3(.45,.17,.64):vec3(.045,.36,.48);
        c+=tono*(.26+.2*cara)+tinte*(.08+.17*cara+.035*sin(.017*p.x+.04*p.y));
        c+=vec3(.58,.27,.055)*exp(-d*.005);
        c*=.93+.055*cos(p.y*.067+sin(.032*p.x));
    }
    if(metal){
        float f=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
        c+=vec3(.42,.34,.2)*pow(max(0.,dot(dir,normalize(vec3(-.37,.5,.78)))),25.)+.08*f;
    }
    if(congelado){c=mix(c,vec3(.43,.88,1.),.66);}
    EMISSION=c;
    ALBEDO=tono*.48;
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*smoothstep(-.4,.87,dot(NORMAL,LIGHT))/PI;
    }
}


