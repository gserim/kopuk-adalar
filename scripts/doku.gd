class_name Doku
## Shader'ların kullandığı dokular; dosyadan değil, açılışta gürültüden üretilir.

static var _d := {}

static func al(ad: String) -> ImageTexture:
	if not _d.has(ad):
		var f := FastNoiseLite.new()
		f.seed = 17
		var im: Image
		match ad:
			"gurultu":
				f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
				f.frequency = 0.018
				f.fractal_octaves = 5
				im = f.get_seamless_image(256, 256)
			"catlak":
				f.noise_type = FastNoiseLite.TYPE_CELLULAR
				f.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
				f.cellular_jitter = 1.0
				f.frequency = 0.022
				f.fractal_type = FastNoiseLite.FRACTAL_NONE
				f.domain_warp_enabled = true
				f.domain_warp_amplitude = 14.0
				im = f.get_seamless_image(256, 256)
			"kabart":
				f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
				f.frequency = 0.035
				f.fractal_octaves = 4
				im = f.get_seamless_image(256, 256)
				im.bump_map_to_normal_map(5.0)
		im.generate_mipmaps()
		_d[ad] = ImageTexture.create_from_image(im)
	return _d[ad]

static func golge(ad: String, degerler := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://golge/%s.gdshader" % ad)
	for q in ["gurultu", "catlak", "kabart"]:
		m.set_shader_parameter(q, al(q))
	for q in degerler:
		m.set_shader_parameter(q, degerler[q])
	return m
