shader_type spatial;
render_mode cull_back, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.12, 0.58, 0.68, 1.0);
uniform vec4 deep_color : source_color = vec4(0.015, 0.10, 0.24, 1.0);
uniform float wave_height = 0.16;
uniform float wave_scale = 1.8;
uniform float wave_speed = 0.55;
uniform float roughness_value = 0.16;

void vertex() {
    float t = TIME * wave_speed;
    VERTEX.y += sin(VERTEX.x * wave_scale + t) * wave_height;
    VERTEX.y += cos(VERTEX.z * wave_scale * 0.78 + t * 1.25) * wave_height * 0.55;
}

void fragment() {
    float wave_a = sin(UV.x * 90.0 + TIME * 1.4);
    float wave_b = cos(UV.y * 75.0 - TIME * 1.1);
    float depth_tint = clamp(0.35 + (wave_a + wave_b) * 0.08, 0.0, 1.0);
    vec3 water = mix(deep_color.rgb, shallow_color.rgb, depth_tint);
    float crest = smoothstep(0.88, 1.0, wave_a * wave_b);
    ALBEDO = mix(water, vec3(0.78, 0.92, 0.94), crest * 0.12);
    ROUGHNESS = roughness_value;
    METALLIC = 0.12;
    SPECULAR = 0.8;
    EMISSION = water * 0.035;
}
