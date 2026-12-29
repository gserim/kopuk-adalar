class_name IkonEk
## Günlük, başarım, kostüm ve zor mod simgeleri. Ikon.ciz tanımadığı adı buraya sorar.

const K := Color("1b1f3b")

static func ciz(k: CanvasItem, ad: String, m: Vector2, r: float, renk: Color) -> void:
	var s := func(d: Array, c: Color):
		var n := PackedVector2Array()
		for i in range(0, d.size(), 2):
			n.append(m + Vector2(d[i], d[i + 1]) * r)
		Cizim.sekil(k, n, c, maxf(1.5, r * 0.1))
	var cz := func(x: float, y: float, x2: float, y2: float, c: Color, w := 0.1): k.draw_line(m + Vector2(x, y) * r, m + Vector2(x2, y2) * r, c, w * r, true)
	match ad:
		"kitap":
			s.call([-0.62, -0.62, 0.56, -0.62, 0.62, -0.5, 0.62, 0.66, -0.5, 0.66, -0.62, 0.54], Color("b8553a"))
			s.call([-0.38, -0.62, 0.56, -0.62, 0.56, 0.44, -0.38, 0.44], renk)
			for i in 3: cz.call(-0.18, -0.34 + i * 0.26, 0.36, -0.34 + i * 0.26, Color("8d6a4a"))
		"zarf":
			s.call([-0.76, -0.48, 0.76, -0.48, 0.76, 0.52, -0.76, 0.52], renk)
			s.call([-0.76, -0.48, 0.76, -0.48, 0, 0.16], renk.darkened(0.12))
			Cizim.elips(k, m + Vector2(0, 0.14) * r, r * 0.17, r * 0.17, Color("d1343c"), maxf(1.2, r * 0.07))
		"konus":
			s.call([-0.6, -0.6, 0.6, -0.6, 0.76, -0.42, 0.76, 0.16, 0.6, 0.34, -0.1, 0.34, -0.44, 0.74, -0.4, 0.34, -0.6, 0.34, -0.76, 0.16, -0.76, -0.42], renk)
			for i in 3: k.draw_circle(m + Vector2(-0.34 + i * 0.34, -0.12) * r, r * 0.1, K, true, -1, true)
		"gomlek":
			s.call([-0.3, -0.62, -0.12, -0.46, 0.12, -0.46, 0.3, -0.62, 0.78, -0.3, 0.58, 0.06, 0.38, -0.04, 0.4, 0.66, -0.4, 0.66, -0.38, -0.04, -0.58, 0.06, -0.78, -0.3], Color("7fb8f5"))
			Cizim.yildiz(k, m + Vector2(0, 0.14) * r, r * 0.24, Color("ffe36b"))
		"bayrak":
			s.call([-0.5, -0.8, -0.36, -0.8, -0.36, 0.8, -0.5, 0.8], Color("a5703f"))
			s.call([-0.36, -0.7, 0.72, -0.62, 0.42, -0.26, 0.72, 0.1, -0.36, 0.16], Color("e8434e"))
		"zor":  # çatık kaşlı bulut
			s.call([-0.76, 0.1, -0.66, -0.24, -0.4, -0.34, -0.22, -0.64, 0.16, -0.68, 0.38, -0.42, 0.68, -0.3, 0.8, 0.08, 0.62, 0.36, -0.58, 0.38], Color("b99ae8"))
			for x in [-1.0, 1.0]:
				k.draw_circle(m + Vector2(0.22 * x, 0.02) * r, r * 0.09, K, true, -1, true)
				cz.call(0.1 * x, -0.12, 0.36 * x, -0.26, K, 0.11)
			s.call([0.02, 0.36, 0.26, 0.36, 0.1, 0.56, 0.24, 0.56, -0.08, 0.92, 0.0, 0.64, -0.14, 0.64], Color("ffe36b"))
		"sag": s.call([-0.3, -0.6, 0.45, 0, -0.3, 0.6], renk)
		"sol": s.call([0.3, -0.6, -0.45, 0, 0.3, 0.6], renk)
		"tik": s.call([-0.62, 0.02, -0.36, -0.2, -0.12, 0.1, 0.46, -0.58, 0.7, -0.34, -0.1, 0.56], Color("7de08a"))
