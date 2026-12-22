shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 tono : source_color;
uniform float noche;
uniform bool brillo;
uniform bool interior;
uniform bool metal;
uniform bool congelado;
varying vec3 p;
varying vec3 n;
void vertex(){
    p=VERTEX;
    n=NORMAL;
    if(interior==false && brillo && VERTEX.x>6700. && VERTEX.x<6980.){
        VERTEX.x+=sin(TIME*4.+VERTEX.y*.1)*2.;
    }
}
void fragment(){
    vec3 dir=normalize(n)*(FRONT_FACING?1.:-1.);
    float sol=smoothstep(-.83,.96,dot(dir,normalize(vec3(-.5,.75,.49))));
    float borde=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.);
    float horno=smoothstep(.01,.78,COLOR.g);
    vec3 c=tono*(vec3(.39,.39,.53)+vec3(.53,.49,.38)*sol+vec3(.48,.4,.29)*horno);
    float luz=pow(max(0.,dot(dir,normalize(vec3(-.37,.5,.78)))),24.);
    if(metal){c+=vec3(.46,.35,.21)*luz+.075*borde;}
    float sala=step(13000.,p.x);
    c*=mix(vec3(1.),vec3(.26,.34,.58),noche*(1.-sala*.67));
    if(p.x>13000.){
        float x=p.x-(p.x>17500.?19000.:15000.);
        float d=length(vec2(x,p.y-251.));
        vec3 tinte=p.x>17500.?vec3(.55,.21,.69):vec3(.054,.46,.54);
        c+=tinte*(.08+.21*sol+.14*borde)*(.8+.2*sin(.012*p.x+.02*p.y));
        c+=vec3(.75,.38,.07)*exp(-d*.004);
        c*=.93+.055*cos(p.y*.067+sin(.032*p.x));
    }
    if(brillo){c=tono*(.94+.08*cos(TIME*2.+p.y*.11))+.13*sol;}
    if(congelado){c=mix(c,vec3(.43,.88,1.),.66)+.24*borde;}
    ALBEDO=c;
}
