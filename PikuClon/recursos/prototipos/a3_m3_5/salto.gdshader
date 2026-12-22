shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float noche;
uniform float tramo;
uniform bool remanso;
varying vec3 punto;
float azar(vec2 p){
    vec3 a=fract(vec3(p.xyx)*.1031);
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
float ruido(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(azar(i),azar(i+vec2(1.,0.)),f.x),mix(azar(i+vec2(0.,1.)),azar(i+vec2(1.)),f.x),f.y);
}
void vertex(){
    float t=TIME;
    if(remanso){
        VERTEX.y+=sin(UV.y*3.14159)*(5.*sin(t*3.+VERTEX.x*.077)+3.*cos(VERTEX.x*.157-t*4.3));
    }else{
        float pulso=sin(14.*UV.y-5.5*t+tramo);
        VERTEX.x+=UV.y*(3.3*pulso+2.6*sin(VERTEX.x*.051+t*1.6));
        VERTEX.z+=3.8*pulso*UV.y;
    }
    punto=VERTEX;
}
void fragment(){
    vec3 espuma=mix(vec3(.94,1.,1.),vec3(.46,.86,1.),noche);
    if(remanso){
        vec2 p=punto.xz*vec2(.052,.073);
        float b=ruido(p+vec2(.2,-1.7)*TIME);
        float g=ruido(p*2.35+vec2(b*2.,-TIME*2.5));
        ALBEDO=mix(mix(vec3(.25,.79,.87),vec3(.11,.47,.74),noche),espuma,.25+.75*smoothstep(.15,.83,b*.68+g*.51));
        ALPHA=.95*smoothstep(0.,.16,UV.y)*(1.-smoothstep(.59,.98,UV.y-g*.15));
    }else{
        float v=UV.y;
        float t=v-TIME*.61+tramo*1.71;
        float x=punto.x*.047+sin(v*8.+TIME*1.2)*.12;
        float a=ruido(vec2(x,t*4.));
        float b=ruido(vec2(x*3.2+a*.52,t*8.6));
        float c=ruido(vec2(x*7.+a*.9,t*13.));
        float filo=min(UV.x,1.-UV.x);
        float borde=1.-smoothstep(.0,.13,filo+.055*(b-.5));
        float blanco=smoothstep(.62,.95,.51*b+.44*c+.23*a)+.46*borde;
        blanco+=.83*(1.-smoothstep(.02,.22,v))+smoothstep(.79,.99,v+b*.05);
        vec3 fondo=mix(vec3(.035,.41,.68),vec3(.015,.16,.41),noche);
        vec3 cristal=mix(vec3(.39,.90,.96),vec3(.13,.61,.84),noche);
        vec3 agua=mix(fondo,cristal,clamp(a*.65+b*.29+.08*tramo,0.,1.));
        ALBEDO=mix(agua,espuma,clamp(blanco,0.,1.));
        ALPHA=smoothstep(.0,.049,filo)*mix(.96,.44+.45*b,step(.5,tramo));
    }
}
