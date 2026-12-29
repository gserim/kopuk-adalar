shader_type spatial;
// Kar tutan, çatlaklı taş. Renk köşe renginden, köşe alfası duvar dibi karartmasından gelir.
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform sampler2D catlak : filter_linear_mipmap, repeat_enable;
uniform sampler2D kabart : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 kar_rengi : source_color = vec3(0.8, 0.86, 0.93);
uniform float kar = 0.5;
uniform float beyaz_ac = 1.0; // yalnızca karlı adada açık renkler kar sayılır
varying vec3 w;
varying vec3 wn;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
vec4 uc(sampler2D t, float s, vec3 a) {
	return texture(t, w.zy * s) * a.x + texture(t, w.xz * s) * a.y + texture(t, w.xy * s) * a.z;
}
void fragment() {
	vec3 a = pow(abs(wn), vec3(4.0));
	a /= a.x + a.y + a.z;
	float iri = uc(gurultu, 0.11, a).r;
	float ince = uc(gurultu, 0.83, a).r;
	float cat = uc(catlak, 0.31, a).r;
	vec3 taban = pow(COLOR.rgb, vec3(2.2));
	vec3 r = taban * mix(0.8, 1.16, iri) * mix(0.8, 1.16, ince);
	r *= mix(0.68, 1.0, smoothstep(0.0, 0.1, cat));
	// kar yukarı bakan yüzeylerde birikir
	float yukari = smoothstep(0.35, 0.85, wn.y);
	float beyaz = smoothstep(0.6, 0.74, taban.r) * beyaz_ac;
	float km = yukari * smoothstep(0.38, 0.95, iri * 0.8 + ince * 0.28) * 0.85 * (kar * 2.0);
	km = max(km, beyaz);
	vec3 kr = kar_rengi * mix(0.8, 1.06, ince) * mix(0.9, 1.05, iri);
	r = mix(r, kr, km);
	float ao = COLOR.a;
	r *= mix(vec3(0.5, 0.56, 0.7), vec3(1.0), ao);
	ALBEDO = r;
	// karda ışıltı
	vec2 h = floor(w.xz * 46.0);
	float p = fract(sin(dot(h, vec2(12.9898, 78.233))) * 43758.5453);
	EMISSION = vec3(0.75, 0.9, 1.0) * step(0.9965, p) * km * beyaz_ac * yukari * (0.5 + 0.5 * sin(TIME * 2.0 + p * 9000.0)) * 0.7;
	ROUGHNESS = mix(0.92, 0.72, km);
	SPECULAR = 0.25;
	vec3 nm = texture(kabart, w.xz * 0.6).xyz * 2.0 - 1.0;
	vec3 nm2 = uc(kabart, 0.45, a).xyz * 2.0 - 1.0;
	vec3 ek = wn.y > 0.6 ? vec3(nm.x, 0.0, nm.y) : vec3(nm2.x, nm2.y, 0.0);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * ek * mix(0.5, 0.22, km));
}
