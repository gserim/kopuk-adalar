shader_type spatial;
// Bataklık ve bataksı kum: yavaşça kayan, içten kabaran yoğun sıvı.
render_mode specular_schlick_ggx;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform sampler2D catlak : filter_linear_mipmap, repeat_enable;
uniform vec3 koyu : source_color;
uniform vec3 orta : source_color;
uniform vec3 acik : source_color;
uniform float mat = 0.1; // 0 ıslak, 1 kuru
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 k = vec2(texture(gurultu, w.xz * 0.05 + TIME * 0.007).r, texture(gurultu, w.xz * 0.05 + 0.5 - TIME * 0.006).r) - 0.5;
	float a = texture(gurultu, w.xz * 0.12 + k * 0.55 + TIME * 0.008).r;
	float b = texture(gurultu, w.xz * 0.42 - k * 0.9 - TIME * 0.012).r;
	float dalga = sin((a * 1.4 + b * 0.35) * 26.0 + TIME * 0.7) * 0.5 + 0.5;
	vec3 r = mix(koyu, orta, smoothstep(0.25, 0.75, a));
	r = mix(r, acik, smoothstep(0.62, 0.95, b * 0.55 + dalga * 0.5) * mix(0.55, 0.75, mat));
	float kab = 1.0 - smoothstep(0.0, 0.2, texture(catlak, w.xz * 0.5 + k * 0.4).r);
	r += acik * kab * 0.2 * (1.0 - mat);
	ALBEDO = r;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = acik * 0.13 * f * (1.0 - mat) + acik * kab * 0.05 * (1.0 - mat);
	ROUGHNESS = mix(0.14, 0.95, mat);
	SPECULAR = mix(0.6, 0.1, mat);
}
