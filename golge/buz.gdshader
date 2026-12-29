shader_type spatial;
// Donmuş gölet: içinde derinliği olan çatlaklar, üstünde gök yansıması.
render_mode specular_schlick_ggx;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform sampler2D catlak : filter_linear_mipmap, repeat_enable;
uniform vec3 derin : source_color = vec3(0.1, 0.24, 0.4);
uniform vec3 acik : source_color = vec3(0.3, 0.55, 0.72);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 bak = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec2 kay = bak.xz / max(bak.y, 0.3);
	float n = texture(gurultu, w.xz * 0.13).r;
	float n2 = texture(gurultu, w.xz * 0.7 + 0.3).r;
	float c1 = 1.0 - smoothstep(0.0, 0.055, texture(catlak, w.xz * 0.17).r);
	float c2 = 1.0 - smoothstep(0.0, 0.09, texture(catlak, (w.xz - kay * 0.18) * 0.23 + 0.37).r);
	float c3 = 1.0 - smoothstep(0.0, 0.13, texture(catlak, (w.xz - kay * 0.42) * 0.29 + 0.71).r);
	vec3 r = mix(derin, acik, n * 0.85);
	r += vec3(0.42, 0.62, 0.75) * (c1 * 0.5 + c2 * 0.24 + c3 * 0.12);
	float buzlu = smoothstep(0.62, 0.8, n2);
	r = mix(r, vec3(0.62, 0.78, 0.9), buzlu * 0.4);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = r;
	EMISSION = vec3(0.1, 0.17, 0.3) * f;
	ROUGHNESS = mix(0.07, 0.42, buzlu);
	SPECULAR = 0.75;
}
