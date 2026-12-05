shader_type spatial;
render_mode unshaded;

uniform vec4 deep : source_color = vec4(0.12,0.38,0.48,1.0);
uniform vec4 shoal : source_color = vec4(0.32,0.69,0.67,1.0);
uniform vec4 foam : source_color = vec4(0.76,0.89,0.77,1.0);
varying vec2 sea;

void vertex() {
    sea = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
    float shelf = min(length((sea - vec2(-2.4,0.1)) / vec2(4.2,5.4)),
                      length((sea - vec2(3.5,-1.2)) / vec2(3.6,4.2)));
    float shallows = 1.0 - smoothstep(0.65,2.5,shelf);
    float swell = sin(sea.y*3.3 + sin(sea.x*1.4 + TIME*0.52)*0.8 + TIME*0.91);
    float broken = sin(sea.x*3.2 + sea.y*1.4 - TIME*0.4);
    float glint = smoothstep(0.94,1.0,swell) * smoothstep(0.76,1.0,broken);
    float ripple = sin(22.0*shelf - TIME*1.3 + sin(sea.x*1.7)*0.38);
    float shallows_line = smoothstep(0.91,1.0,ripple) * (1.0-smoothstep(0.98,1.65,shelf));
    vec3 water = mix(deep.rgb,shoal.rgb,0.14+0.83*shallows);
    ALBEDO = mix(water,foam.rgb,0.30*glint + 0.22*shallows_line);
}
