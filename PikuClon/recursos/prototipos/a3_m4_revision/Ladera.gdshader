shader_type spatial;
render_mode cull_disabled,ambient_light_disabled;
uniform float noche;
uniform sampler2D horneado_sol : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D horneado_luna : source_color,filter_linear_mipmap,repeat_disable;
varying vec3 p;
varying vec3 n;
void vertex(){
    float j=UV.y*80.;
    float paso=smoothstep(5550.,5670.,VERTEX.x)*(1.-smoothstep(6380.,6570.,VERTEX.x));
    if(j<16.){VERTEX.y+=paso*25.;}
    float taller=1.-smoothstep(74.,246.,abs(VERTEX.x-4750.));
    VERTEX.y+=86.*taller*smoothstep(28.,45.,j)*(1.-smoothstep(61.,72.,j));
    if(j>2. && j<16.){
        VERTEX.y+=8.*sin(.24*(j-2.));
    }
    p=VERTEX;n=NORMAL;
}
float luz(vec3 a,float radio){
    vec3 r=a-p;
    float f=max(0.,1.-length(r)/radio);
    return f*f*(.5+.5*max(0.,dot(normalize(n),normalize(r))));
}
void fragment(){
    float j=UV.y*80.;
    float x=p.x;
    float y=570.-.984808*p.y+.173648*p.z;
    vec3 dir=normalize(n);
    float sol=clamp(dot(dir,normalize(vec3(-.44,.78,.49)))*.56+.48,0.,1.);
    float ondas=sin(.026*x+j*.26)+.55*cos(.059*x-j*.41);
    float nieve=smoothstep(3160.,3500.,x+65.*ondas)*(1.-smoothstep(4390.,4760.,x+75.*ondas));
    float profundidad=smoothstep(15.,43.,j);
    float grano=.007*sin(p.y*.18+cos(x*.081))+.005*cos(x*.21+p.y*.11);
    float banda=j+.55*sin(.013*x)+.16*cos(x*.046);
    vec3 arcilla=mix(vec3(.81,.49,.28),vec3(.62,.35,.23),smoothstep(21.,21.45,banda));
    arcilla=mix(arcilla,vec3(.48,.27,.25),smoothstep(30.,30.5,banda));
    arcilla=mix(arcilla,vec3(.36,.20,.21),smoothstep(36.,38.,banda));
    arcilla=mix(arcilla,vec3(.45,.44,.58)*(.97-.35*profundidad),nieve);
    float veta=.5+.5*sin(.118*y+.7*sin(.027*x)+.43*sin(.046*x));
    arcilla*=.97+.045*veta+.08*cos(.8*banda);
    vec3 hierba=mix(vec3(.64,.83,.225),vec3(.30,.57,.13),smoothstep(7.,13.,j));
    hierba=mix(hierba,vec3(.84,.94,1.),nieve);
    vec3 tierra=mix(vec3(1.,.79,.42),vec3(.76,.87,.96),nieve);
    float camino=smoothstep(2.1,3.1,j)*(1.-smoothstep(6.1,7.1,j));
    float caldera=smoothstep(7370.,8170.,x+27.*ondas);
    hierba=mix(hierba,mix(vec3(.94,.48,.20),vec3(.57,.225,.21),smoothstep(6.,14.,j)),caldera);
    tierra=mix(tierra,vec3(1.,.72,.44),caldera);
    vec3 esquisto=mix(vec3(.48,.255,.30),vec3(.22,.17,.27),smoothstep(16.,33.,banda));
    esquisto*=.97+.092*cos(banda*1.6)+.08*veta;
    arcilla=mix(arcilla,esquisto,caldera);
    vec3 base=mix(hierba,tierra,camino);
    base=mix(base,arcilla,smoothstep(13.45,14.1,j));
    float oclusion=1.-.44*exp(-abs(j-15.)*.82)-.18*exp(-abs(j-41.)*.36);
    sol=mix(.88,sol,smoothstep(7.,13.,j));
    vec3 dia=vec3(.52,.56,.67)+vec3(.66,.57,.37)*sol;
    vec3 luna=vec3(.12,.18,.35)+vec3(.21,.32,.49)*sol;
    base*=mix(dia,luna,noche)*oclusion;
    float interior=smoothstep(40.,58.,j);
    vec3 roca=mix(vec3(.44,.275,.25),vec3(.17,.13,.245),smoothstep(41.,66.,j));
    roca*=mix(vec3(.76,.75,.9),vec3(.34,.45,.79),noche)*(.54+.48*sol+.12*veta);
    roca+=vec3(.15,.43,.48)*pow(max(0.,sin(.018*x+.004*y)),5.)*.35;
    roca+=vec3(.72,.34,.11)*(luz(vec3(1715.,-16.,-8.),365.)+luz(vec3(4750.,-988.,-113.),610.));
    base=mix(base,roca,smoothstep(39.,44.,j));
    float bajo_lago=smoothstep(5620.,5730.,x)*(1.-smoothstep(6400.,6490.,x));
    base=mix(base,vec3(.12,.25,.29)*(1.-noche*.5),bajo_lago*(1.-smoothstep(13.,20.,j)));
    float deposito=smoothstep(16.,21.,j)*(1.-smoothstep(36.,40.,j));
    float capa=sin(y*.036+.5*cos(.018*x)+.7*sin(x*.007))+.4*sin(.064*y+.012*x);
    base*=1.+deposito*(.085*capa+.053*smoothstep(.94,1.18,capa));
    base+=grano*(1.-.76*noche);
    float relieve=smoothstep(7370.,7650.,x);
    float contacto=mix(1.,COLOR.r,relieve);
    base*=.43+.57*contacto;
    float grieta=abs(sin(x*.013+sin(y*.019+.5*sin(x*.047))*.44+y*.003));
    float rotura=(1.-smoothstep(.006,.035,grieta))*smoothstep(17.,23.,j)*(1.-smoothstep(29.,34.,j));
    base*=1.-.33*rotura*caldera;
    float termal=min(min(abs(x-8060.),abs(x-8860.)),min(abs(x-9760.),abs(x-10630.)));
    base+=vec3(.04,.31,.31)*exp(-termal*.011-abs(j-6.)*.22);
    vec3 irradiancia=mix(texture(horneado_sol,UV).rgb,texture(horneado_luna,UV).rgb,noche);
    float peso=smoothstep(.0,.034,UV.x)*(1.-smoothstep(.962,1.,UV.x));
    base*=mix(vec3(1.),clamp(irradiancia+vec3(.32,.33,.365)+noche*.21,vec3(.52),vec3(1.38)),peso*.73);
    EMISSION=base;
    ALBEDO=mix(base,vec3(.49,.36,.33),interior)*.8;
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*smoothstep(-.4,.87,dot(NORMAL,LIGHT))/PI;
    }
}


