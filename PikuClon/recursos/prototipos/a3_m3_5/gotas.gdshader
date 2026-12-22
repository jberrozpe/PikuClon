shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float noche;
varying float intensidad;
void vertex(){
    float i=float(INSTANCE_ID);
    float fase=fract(TIME*(.87+.34*fract(i*.618))+fract(i*.3471));
    float h=18.+48.*fract(i*.743);
    float vuelo=4.*fase*(1.-fase);
    VERTEX*=vec3(1.,1.+abs(fase-.5)*1.9,1.)*(.65+1.85*fract(i*.413))*smoothstep(.0,.13,vuelo);
    VERTEX+=vec3((fract(i*.75488)-.5)*314.+sin(i*71.)*fase*42.,h*vuelo,86.*fase+sin(i)*28.);
    intensidad=.82+.17*cos(i*23.);
}
void fragment(){
    ALBEDO=mix(vec3(.94,1.,1.),vec3(.39,.84,1.),noche)*intensidad;
}
