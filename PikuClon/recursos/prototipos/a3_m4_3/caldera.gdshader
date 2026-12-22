shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float noche;
uniform vec3 tono : source_color;
uniform bool metal;
uniform bool horneado;
uniform bool lava;
uniform bool encendido;
uniform bool monte;
uniform bool bruma;
varying vec3 pos;
varying vec3 normal_local;
void vertex(){
    pos=VERTEX;
    normal_local=NORMAL;
}
void fragment(){
    vec3 n=normalize(normal_local);
    if(!FRONT_FACING){n=-n;}
    vec3 key=normalize(vec3(-.54,.76,.44));
    float sol=smoothstep(-.86,.94,dot(n,key));
    float filo=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
    vec3 dia=vec3(.39,.406,.56)+vec3(.84,.77,.48)*sol;
    vec3 luna=vec3(.115,.155,.31)+vec3(.24,.34,.57)*sol;
    vec3 c=tono*mix(dia,luna,noche);
    float veta=sin(pos.y*.071+sin(pos.x*.032)+.5*sin(pos.z*.11));
    float contra=pow(max(0.,dot(n,normalize(vec3(.71,.63,-.31)))),2.);
    if(metal){
        float luz=max(0.,dot(n,normalize(vec3(-.38,.47,.79))));
        c+=vec3(1.,.89,.57)*(.4*pow(luz,28.)+.13*pow(luz,5.)+.13*filo);
        c+=vec3(.73,.88,1.)*.14*smoothstep(.57,.84,n.y);
    }else{
        c*=.98+.055*veta+.028*sin(pos.y*.25+veta);
        c+=.041*filo;
    }
    c+=vec3(.24,.145,.075)*contra;
    float ventana=exp(-length((pos-vec3(11710.,1535.,-55.))*vec3(.004,.006,.007)));
    c+=vec3(.66,.305,.055)*ventana*(.25+.75*noche);
    if(monte){
        float humo=smoothstep(530.,2020.,-pos.z)*.61;
        if(bruma){humo=.34;}
        c=mix(c,mix(vec3(.95,.74,.66),vec3(.19,.21,.38),noche),humo);
        c+=vec3(.8,.19,.015)*exp(-length(pos.xy-vec2(9460.,1190.))*.003)*(.93+.07*sin(TIME*3.));
    }
    if(horneado){
        float luz_sol=smoothstep(.01,.80,COLOR.g);
        vec3 rebote=tono*mix(vec3(.63,.61,.68),vec3(1.43,1.31,1.06),luz_sol);
        rebote+=vec3(.11,.055,.01)*COLOR.b;
        c=mix(c,rebote,.42*(1.-noche));
    }
    if(!monte){c*=mix(vec3(.46,.395,.52),vec3(1.),smoothstep(.22,1.,COLOR.r));}
    if(lava){
        float pulso=.5+.5*sin(pos.y*.049+TIME*2.7+sin(pos.x*.071));
        float rugoso=.5+.5*sin(pos.y*.154+pos.x*.054+TIME*4.);
        c=mix(vec3(.98,.165,.027),vec3(1.,.9,.27),pulso*.68+.27*rugoso);
    }
    if(encendido){c=tono*(1.12+.09*sin(TIME*2.+pos.x*.02))+.08*sol;}
    ALBEDO=c;
}
