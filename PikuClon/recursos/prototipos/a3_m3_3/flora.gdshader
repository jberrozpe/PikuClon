shader_type spatial;
render_mode ambient_light_disabled,cull_disabled;
uniform sampler2D sol:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D luna:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform float mezcla;
uniform float altura;
uniform float amplitud;
varying float tono;
void vertex(){
    vec3 origen=MODEL_MATRIX[3].xyz;
    float fase=origen.x*1.35+origen.z*1.7;
    float peso=smoothstep(0.,altura,VERTEX.y);
    float brisa=sin(TIME*1.45+fase)+.32*sin(TIME*2.7+fase*.74+VERTEX.x*.035);
    VERTEX.x+=amplitud*brisa*peso;
    VERTEX.z+=.28*amplitud*peso*sin(TIME*1.2+fase);
    tono=sin(fase*2.1)*.075;
}
void fragment(){
    vec3 dia=texture(sol,UV).rgb;
    vec3 noche=texture(luna,UV).rgb;
    vec3 tinte=vec3(1.+tono,1.+tono*.26,1.-tono*.62);
    EMISSION=mix(dia,noche,mezcla)*tinte;
    ALBEDO=dia*.46;
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*smoothstep(-.5,.9,dot(NORMAL,LIGHT))/PI;
    }
}
