shader_type spatial;
render_mode cull_disabled,ambient_light_disabled;
uniform vec3 tono : source_color;
uniform float noche;
uniform float emision;
uniform bool roca;
uniform bool rotor;
uniform bool ribera;
uniform bool nevado;
uniform bool conifera;
varying vec3 p;
varying vec3 n;
void vertex(){
    if(ribera && conifera){
        float ruido=sin(VERTEX.z*.029+VERTEX.x*.022)+.58*cos(VERTEX.x*.044-VERTEX.z*.051);
        VERTEX.y+=ruido*8.-6.;
        VERTEX.x+=ruido*6.;
    }
    if(ribera && VERTEX.x>5200. && VERTEX.z> -160.){
        float cerca=smoothstep(-160.,100.,VERTEX.z);
        VERTEX.z-=cerca*(1.-smoothstep(3.,5.6,CAMERA_POSITION_WORLD.y))*(VERTEX.z+160.);
    }
    p=VERTEX;
    n=NORMAL;
}
void fragment(){
    if(ribera && p.x>5200. && p.y> -45. && CAMERA_POSITION_WORLD.y<3.1){discard;}
    vec3 dir=normalize(n);
    if(!FRONT_FACING){dir=-dir;}
    float h=570.-p.y*.9848+p.z*.17365;
    float profundo=rotor?0.:smoothstep(600.,970.,h);
    float distancia=rotor?0.:smoothstep(375.,1500.,-p.z);
    float sol=clamp(dot(dir,normalize(vec3(-.44,.78,.49)))*.56+.48,0.,1.);
    float estrato=sin(h*.064+sin(.029*p.x)*.78+.73*cos(p.x*.014)+p.z*.04);
    float grano=sin(.134*p.x+sin(.171*p.z)+cos(.088*p.y))*.028;
    float textura=roca?(.92+.045*estrato+.07*smoothstep(.71,.95,estrato)+grano):1.;
    vec3 dia=vec3(.49,.54,.67)+vec3(.65,.57,.37)*sol;
    vec3 luna=vec3(.11,.17,.31)+vec3(.18,.29,.45)*sol;
    vec3 base=tono*textura*mix(dia,luna,noche);
    base=mix(base,tono*(vec3(.42,.42,.65)+sol*.28)*(1.-.33*noche),profundo);
    base=mix(base,mix(vec3(.71,.89,1.),vec3(.12,.23,.39),noche),distancia*.56);
    float aureola=exp(-length(vec2(p.x-4750.,h-1480.))*.005);
    float vetas=pow(max(0.,cos(p.x*.017+h*.004)),5.);
    base+=profundo*(vec3(.30,.16,.04)*aureola+vec3(.03,.11,.14)*vetas);
    base+=emision*tono*(.4+.55*noche+.08*sin(2.1*TIME+p.x*.03));
    float filo=pow(1.-clamp(abs(dot(normalize(NORMAL),normalize(VIEW))),0.,1.),2.5);
    float luz_frontal=clamp(dot(dir,normalize(vec3(-.6,.68,.42))),0.,1.);
    float contraluz=max(0.,dot(dir,normalize(vec3(.48,.78,-.31))));
    if(nevado){
        vec3 sombra=mix(vec3(.45,.65,.82),vec3(.11,.23,.47),noche);
        vec3 nieve=mix(vec3(1.,.98,.91),vec3(.55,.79,.99),noche);
        float cielo=smoothstep(-.75,.65,dir.y+.21*dir.z);
        vec3 capa=mix(sombra,nieve,cielo*(.58+.42*luz_frontal));
        base=mix(base,capa,.79)+.07*contraluz+.04*filo;
    }else if(conifera){
        float verde=.8+.14*sin(.029*p.x+.02*p.y)+.08*cos(.08*p.z);
        base*=verde*(.71+.42*smoothstep(-.6,.55,dir.y));
        base+=vec3(.15,.23,.08)*contraluz*(1.-.73*noche)+.035*filo;
    }else{
        base+=vec3(.09,.075,.05)*contraluz*(1.-.65*noche)+.025*filo;
    }
    if(ribera && conifera){
        float estrias=sin(p.x*.062+p.z*.041+sin(p.z*.094));
        float musgo=smoothstep(.03,.58,dir.y+.21*estrias+.14*cos(p.x*.13));
        vec3 piedra=mix(vec3(.32,.27,.325),vec3(.62,.54,.48),sol)*(.94+.056*estrias+grano);
        base=mix(piedra*mix(vec3(1.),vec3(.17,.24,.44),noche),base*(.85+.12*estrias),musgo);
    }
    EMISSION=base;
    ALBEDO=tono*.48;
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*smoothstep(-.4,.87,dot(NORMAL,LIGHT))/PI;
    }
}
