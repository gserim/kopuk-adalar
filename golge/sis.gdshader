shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 renk : source_color = vec3(0.6, 0.74, 0.95);
uniform float yogun = 0.3;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(gurultu, w.xz * 0.045 + vec2(TIME * 0.011, TIME * 0.004)).r;
	float b = texture(gurultu, w.xz * 0.11 - vec2(TIME * 0.017, -TIME * 0.007)).r;
	ALBEDO = renk;
	ALPHA = smoothstep(0.42, 0.95, a * 0.65 + b * 0.5) * yogun * smoothstep(0.5, 0.25, length(UV - 0.5));
}
