shader_type spatial;
render_mode cull_disabled,ambient_light_disabled;
uniform vec3 pigmento : source_color;
uniform float noche;
uniform float luminiscencia;
uniform bool mineral;
uniform bool sombrero;
uniform bool boveda;
uniform vec3 mecha;
uniform float potencia;
varying vec3 p;
varying vec3 normal_roca;
void vertex(){
    p=VERTEX;
    normal_roca=NORMAL;
}
float reflejo_local(vec3 origen, float radio, vec3 n){
    vec3 r=origen-p;
    float f=max(0.,1.-length(r)/radio);
    return f*f*(.31+.93*max(0.,dot(n,normalize(r))));
}
void fragment(){
    vec3 n=normalize(normal_roca);
    if(!FRONT_FACING){n=-n;}
    float fondo=smoothstep(95.,630.,-p.z);
    float h=570.-p.y*.984808+p.z*.173648;
    float veta=sin(h*.13+.72*sin(p.x*.039)+sin(p.z*.047)+sin(p.x*.013)*2.);
    float estrato=.965+.035*veta+.042*smoothstep(.86,.99,veta);
    float entrada=1.-smoothstep(1220.,1550.,p.x);
    float cielo=max(0.,dot(n,normalize(vec3(-.75,.53,.45))));
    vec3 dia=vec3(.52,.46,.53)+vec3(1.,.89,.63)*(.23+.88*entrada)*cielo;
    vec3 luna=vec3(.14,.19,.39)+vec3(.25,.55,1.)*cielo*(.32+.54*entrada);
    vec3 base=pigmento*mix(dia,luna,noche)*estrato*(1.-.56*fondo);
    float titileo=.96+.028*sin(3.2*TIME)+.012*sin(8.7*TIME);
    float dorado=reflejo_local(vec3(1480.,-41.,-49.),256.,n)
        +reflejo_local(vec3(1930.,-41.,-49.),246.,n)
        +reflejo_local(vec3(1715.,-16.,-8.),186.,n);
    float frio=reflejo_local(vec3(1362.,-159.,-74.),197.,n)
        +reflejo_local(vec3(1543.,-123.,-85.),170.,n)
        +reflejo_local(vec3(1891.,-111.,-82.),196.,n)
        +reflejo_local(vec3(2202.,-114.,-91.),185.,n);
    vec3 rebote=vec3(1.,.51,.12)*dorado*titileo*(.64+.65*noche)
        +vec3(.06,.79,1.)*frio*(.51+.65*noche);
    rebote+=potencia*reflejo_local(mecha,246.,n)*vec3(1.,.72,.34);
    base+=rebote*(.27+.62*pigmento);
    base+=vec3(.07,.105,.23)*fondo;
    float pulso=.93+.07*sin(TIME*1.76+p.x*.03);
    if(boveda){
        float canto=1.-smoothstep(100.,368.,-p.z);
        vec3 arcilla=mix(vec3(.64,.33,.19),vec3(.27,.17,.29),noche);
        float sedimento=.5+.5*cos(.102*h+.063*p.z+1.6*sin(.026*p.x));
        base+=arcilla*canto*(.27+.11*sedimento+.19*max(0.,n.z));
    }
    if(sombrero){
        float altura=clamp(UV.y,0.,1.);
        float borde=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.);
        float brillo=pow(max(0.,dot(normalize(NORMAL),normalize(VIEW+vec3(-.55,.76,.32)))),22.);
        vec3 tinta=mix(pigmento*.28,pigmento,smoothstep(.04,.78,altura));
        base=base*.41+tinta*(.53+.25*noche)+vec3(.76,.97,1.)*(.29*brillo+.13*borde);
        base+=pigmento*.25*smoothstep(.78,1.,altura)*pulso;
    }
    if(mineral){
        float altura=clamp(UV.y,0.,1.);
        float cara=clamp(dot(n,normalize(vec3(-.62,.65,.42)))*.5+.5,0.,1.);
        float filo=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
        vec3 gema=mix(vec3(.095,.075,.24),pigmento,smoothstep(.02,.84,altura));
        float reflejo=pow(max(0.,dot(normalize(NORMAL),normalize(VIEW+vec3(-.72,.53,.2)))),28.);
        float veta_interna=pow(max(0.,cos(p.y*.28+p.x*.15+p.z*.11)),14.);
        base=.24*base+gema*(.18+.63*cara+.27*altura+.09*veta_interna);
        base+=vec3(.75,.95,1.)*(.21*filo+.52*reflejo+.3*smoothstep(.74,1.,altura));
        base+=pigmento*noche*.22*pulso*altura;
    }
    EMISSION=base+pigmento*luminiscencia*pulso*(.58+.45*noche);
    ALBEDO=pigmento*.18;
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*max(0.,dot(NORMAL,LIGHT))/PI;
    }
}

