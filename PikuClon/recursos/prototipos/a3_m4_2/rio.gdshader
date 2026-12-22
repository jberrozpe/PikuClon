shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D escena : hint_screen_texture,filter_linear,repeat_disable;
uniform float noche;
uniform bool poza;
uniform vec3 piedras[8];
varying vec3 punto;
varying float orilla;
varying float distancia;
void vertex(){
    vec2 p=VERTEX.xz;
    float t=TIME;
    VERTEX.y+=1.75*sin(p.x*.026+p.y*.038-t*2.)+.95*sin(p.x*.065-p.y*.08-t*3.1);
    punto=VERTEX;
    vec4 clip=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(p.x,VERTEX.y,80.,1.);
    orilla=.5-.5*clip.y/clip.w;
    distancia=1000.;
    for(int i=0;i<8;i++){
        vec3 roca=piedras[i];
        distancia=min(distancia,length((p-roca.xy)*vec2(.9,1.21))-roca.z);
    }
}
float hash35(vec2 p){
    vec3 a=fract(vec3(p.xyx)*.1031);
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
float ruido35(vec2 p){
    vec2 f=fract(p); f=f*f*(3.-2.*f);
    vec2 q=floor(p);
    return mix(mix(hash35(q),hash35(q+vec2(1.,0.)),f.x),
               mix(hash35(q+vec2(0.,1.)),hash35(q+vec2(1.)),f.x),f.y);
}
void fragment(){
    vec2 p=punto.xz;
    float t=TIME;
    float profundidad=poza?.25:smoothstep(65.,870.,p.y);
    float n=ruido35(p*vec2(.011,.026)-vec2(t*.54,t*.23));
    float oleaje=ruido35(p*vec2(.028,.098)+vec2(-t*1.12,n*2.+t*.27));
    float cresta=ruido35(p*vec2(.048,.146)+vec2(-t*1.65,n*3.));
    float d=distancia+5.*(n-.5)+3.*sin(p.y*.13+t*2.);
    float onda=cos(.28*d-3.*t+oleaje*2.);
    float borde=exp(-abs(d)*.028);
    float anillo=smoothstep(.56,.98,onda)*borde;
    float cueva=smoothstep(2270.,2810.,p.x);
    float reflejo=exp(-max(0.,p.y-76.)*.0037);
    vec2 uv=vec2(SCREEN_UV.x+(n-.5)*.032,2.*orilla-SCREEN_UV.y+(oleaje-.5)*.055);
    vec3 entorno=texture(escena,clamp(uv,vec2(.003),vec2(.997))).rgb;
    vec3 claro=mix(vec3(.07,.76,.72),vec3(.025,.35,.60),profundidad);
    vec3 oscuro=mix(vec3(.022,.31,.39),vec3(.024,.095,.25),profundidad);
    vec3 agua=mix(claro,oscuro,noche)*(.79+.29*n+.18*oleaje);
    agua=mix(agua,entorno*vec3(.63,.91,.98),poza?0.:.45*reflejo);
    float turbulencia=smoothstep(2450.,2680.,p.x)*(1.-smoothstep(4210.,4580.,p.x));
    float ribera=1.-smoothstep(46.,119.,p.y+13.*n);
    vec3 gruta=mix(vec3(.035,.38,.43),vec3(.025,.105,.25),profundidad);
    gruta*=mix(1.,.71,noche);
    gruta+=vec3(.14,.28,.35)*oleaje*cresta;
    float lampara=pow(max(0.,cos(p.x*.0184+oleaje*.95)),9.);
    gruta+=vec3(.87,.41,.13)*lampara*reflejo*(.16+.44*noche);
    agua=mix(agua,gruta+entorno*.14*reflejo,.86*cueva);
    agua*=1.-.24*borde;
    float brillo=smoothstep(.77,.94,oleaje*.55+cresta*.54);
    float luz=exp(-abs(p.x-1000.+(n-.5)*175.)*.006);
    agua+=vec3(.32,.68,.78)*(.24*luz+.16)*oleaje;
    float farol=exp(-abs(p.x-830.+(n-.5)*105.)*.025)+exp(-abs(p.x-1190.+(n-.5)*112.)*.025);
    agua+=vec3(1.,.55,.14)*farol*noche*smoothstep(.43,.88,oleaje);
    vec3 espuma=mix(vec3(.87,1.,.98),vec3(.36,.85,1.),noche);
    float remolino=poza?1.-smoothstep(20.,154.,abs(p.y+478.)+max(0.,abs(p.x-995.)-139.)+26.*n):0.;
    float blanco=cueva*(.36*ribera+.39*turbulencia*smoothstep(.57,.85,oleaje*cresta))+.66*anillo+.73*exp(-abs(d)*.19)+brillo*.74+remolino*(.35+.6*cresta);
    ALBEDO=mix(agua,espuma,clamp(blanco,0.,.97));
    ALPHA=.97;
}

