shader_type sky;
uniform vec3 ust : source_color = vec3(0.07, 0.08, 0.24);
uniform vec3 orta : source_color = vec3(0.5, 0.3, 0.52);
uniform vec3 alt : source_color = vec3(0.98, 0.6, 0.44);
void sky() {
	float y = EYEDIR.y;
	vec3 r = mix(orta, ust, smoothstep(0.0, 0.42, y));
	r = mix(r, alt, smoothstep(0.02, -0.38, y));
	vec3 h = floor(normalize(EYEDIR) * 190.0);
	float p = fract(sin(dot(h, vec3(12.98, 78.23, 37.7))) * 43758.54);
	r += vec3(1.0, 0.95, 0.85) * step(0.9975, p) * smoothstep(-0.05, 0.25, y) * (0.55 + 0.45 * sin(TIME * 1.6 + p * 7000.0));
	COLOR = r;
}
