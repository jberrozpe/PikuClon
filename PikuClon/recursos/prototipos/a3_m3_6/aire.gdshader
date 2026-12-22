shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform float noche;
uniform bool particulas;
varying float pulso;
void vertex(){
    pulso=1.;
    if(particulas){
        float i=float(INSTANCE_ID);
        float fase=i*2.39996;
        pulso=.5+.5*sin(TIME*(.85+.48*fract(i*.618))+fase);
        VERTEX*=.58+.52*pulso;
        VERTEX.x+=10.*sin(TIME*.71+fase);
        VERTEX.y+=6.*sin(TIME*.93+fase*1.5);
    }
}
void fragment(){
    vec2 p=UV-.5;
    if(particulas){
        float d=length(p);
        ALBEDO=mix(vec3(1.,.79,.27),vec3(.39,.98,1.),noche);
        ALPHA=(exp(-d*10.)*.56+1.-smoothstep(.015,.074,d))*pulso*(.36+.63*noche);
    }else{
        float v=UV.y;
        float x=p.x+(v-.5)*.39;
        float cono=exp(-x*x*15./(.16+v));
        float franja=.69+.21*sin(x*43.+.5*sin(TIME*.51))+.10*cos(x*91.);
        ALBEDO=mix(vec3(.99,.78,.39),vec3(.26,.64,1.),noche);
        ALPHA=cono*franja*smoothstep(0.,.24,v)*(1.-smoothstep(.56,1.,v))*(.21-.058*noche);
    }
}
