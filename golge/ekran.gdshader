shader_type canvas_item;
// Ekran kenarı: karartma, soğukta buzlanma, darbede kızıllık.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform sampler2D catlak : filter_linear_mipmap, repeat_enable;
uniform float buz = 0.0;
uniform float kan = 0.0;
uniform vec3 renk = vec3(0.74, 0.9, 1.0);
uniform float dal_guc = 1.0;
void fragment() {
	vec2 p = UV - 0.5;
	float d = length(p * vec2(1.0, 0.92)) * 1.42;
	float kose = max(abs(p.x), abs(p.y)) * 2.0;
	float n = texture(gurultu, UV * vec2(1.6, 0.9)).r;
	float c = texture(catlak, UV * vec2(3.2, 1.8)).r;
	float karart = smoothstep(0.62, 1.12, d) * 0.62;
	float b = smoothstep(1.06 - buz * 0.42, 1.12, kose * 0.6 + d * 0.42 + n * 0.28) * smoothstep(0.0, 0.25, buz);
	float dal = 1.0 - smoothstep(0.0, 0.12, c);
	vec3 r = mix(vec3(0.01, 0.015, 0.05), renk, b);
	float al = max(karart, b * (0.5 + 0.45 * dal * dal_guc));
	float k = kan * smoothstep(0.35, 1.0, d);
	r = mix(r, vec3(0.8, 0.06, 0.08), k);
	COLOR = vec4(r, max(al, k * 0.75));
}
