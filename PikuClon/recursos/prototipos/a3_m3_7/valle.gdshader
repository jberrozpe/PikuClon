shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 tono : source_color;
uniform float noche;
uniform float bruma;
uniform int modo;
varying vec3 p;
varying vec3 n;
void vertex(){
    p=VERTEX;
    n=NORMAL;
    if(modo==1 || (modo==5 && (VERTEX.z>312. || (VERTEX.x>640. && VERTEX.x<790.)))){
        float fase=VERTEX.x*.026+TIME*1.45;
        VERTEX.x+=smoothstep(-258.,-159.,VERTEX.y)*(4.2*sin(fase)+1.4*cos(2.4*fase));
    }else if(modo==2 || modo==5){
        VERTEX.y+=1.65*sin(VERTEX.x*.026+VERTEX.z*.038-TIME*2.)+.95*sin(VERTEX.x*.065-VERTEX.z*.08-TIME*3.1);
    }
}
void fragment(){
    vec3 normal=normalize(n);
    if(!FRONT_FACING){normal=-normal;}
    float sol=dot(normal,normalize(vec3(-.44,.71,.54)))*.5+.5;
    float perfil=pow(max(0.,1.-abs(dot(normalize(NORMAL),VIEW))),3.);
    float tint=.045*cos(p.x*.029+p.y*.016)+.023*sin(p.z*.19+p.x*.081);
    vec3 dia=tono*(vec3(.53,.65,.77)+vec3(.65,.53,.32)*sol+vec3(tint))+.064*perfil;
    vec3 luna=tono*vec3(.19,.35,.57)*(.58+.42*sol)+vec3(.07,.18,.28)*perfil;
    vec3 color=mix(dia,luna,noche);
    if(modo==3){
        float r=.5+.5*sin(p.z*.24-TIME*5.2+sin(p.x*.12));
        color=mix(vec3(.23,.74,.85),vec3(.95,1.,1.),smoothstep(.65,1.,r)*.4+smoothstep(-665.,-570.,p.z)*.58);
        color*=mix(vec3(1.),vec3(.36,.68,1.),noche);
    }
    if(modo==4){
        float veta=.5+.5*cos(p.y*.067+sin(p.x*.022)*2.+.13*p.z);
        color*=.9+.1*veta;
        float vapor=exp(-abs(p.x-991.)*.006)*smoothstep(-130.,160.,p.y);
        color+=vec3(.06,.17,.21)*vapor;
    }
    vec3 aire=mix(vec3(.68,.87,.94),vec3(.07,.16,.32),noche);
    ALBEDO=mix(color,aire,bruma*(.88+.12*sin(p.x*.008)));
}

