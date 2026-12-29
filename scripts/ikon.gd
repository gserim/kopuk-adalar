class_name Ikon
## Beceri ve nimet simgeleri; hepsi kodla çizilir. m merkez, r yarıçap.

const BECERI := {"toka": ["dalga", "ors"], "yelda": ["yelpaze", "yagmur"], "bakrac": ["kalkan", "damla"], "fitil": ["bomba", "fisek"], "cark": ["disli", "kule"], "nefes": ["kalp", "nota"], "ilmek": ["ag", "iplik"], "susam": ["simit", "firin"], "poyraz": ["ruzgar", "kilic"], "zuhre": ["girdap", "gunes"]}
const B := Color("fff4dc")
const K := Color("1b1f3b")

static func ciz(k: CanvasItem, ad: String, m: Vector2, r: float, renk := B) -> void:
	var p := func(d: Array) -> PackedVector2Array:
		var n := PackedVector2Array()
		for i in range(0, d.size(), 2):
			n.append(m + Vector2(d[i], d[i + 1]) * r)
		return n
	var s := func(d: Array, c := renk): Cizim.sekil(k, p.call(d), c, maxf(1.5, r * 0.1))
	var c := func(x: float, y: float, q: float, cc := renk): Cizim.elips(k, m + Vector2(x, y) * r, q * r, q * r, cc, maxf(1.5, r * 0.1))
	var yay := func(x: float, y: float, q: float, a: float, b: float, w := 0.16):
		k.draw_arc(m + Vector2(x, y) * r, q * r, a, b, 24, K, w * r + 3.0, true)
		k.draw_arc(m + Vector2(x, y) * r, q * r, a, b, 24, renk, w * r, true)
	var cz := func(x: float, y: float, x2: float, y2: float, w := 0.16):
		k.draw_line(m + Vector2(x, y) * r, m + Vector2(x2, y2) * r, K, w * r + 3.0, true)
		k.draw_line(m + Vector2(x, y) * r, m + Vector2(x2, y2) * r, renk, w * r, true)
	match ad:
		"dalga":
			for i in 3: yay.call(0, 0.35, 0.3 + i * 0.28, PI * 1.12, PI * 1.88)
			s.call([-0.2, 0.62, 0, 0.1, 0.2, 0.62])
		"ors": s.call([-0.75, -0.42, 0.6, -0.42, 0.6, -0.08, 0.22, 0.05, 0.22, 0.28, 0.5, 0.55, -0.45, 0.55, -0.18, 0.28, -0.18, 0.05, -0.55, -0.1], Color("ff9a4a"))
		"yelpaze":
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.42
				var y := Vector2.from_angle(a)
				cz.call(-y.x * 0.1, 0.55, y.x * 0.72, 0.55 + y.y * 1.1, 0.09)
				Cizim.yildiz(k, m + Vector2(y.x * 0.76, 0.55 + y.y * 1.15) * r, r * 0.14, renk)
		"yagmur":
			for i in 3: cz.call(-0.5 + i * 0.5, -0.1 + (i % 2) * 0.15, -0.68 + i * 0.5, 0.6 + (i % 2) * 0.12, 0.1)
			Cizim.yildiz(k, m + Vector2(0, -0.35) * r, r * 0.42, Color("ffe36b"))
		"kalkan": s.call([0, -0.72, 0.6, -0.5, 0.55, 0.15, 0, 0.75, -0.55, 0.15, -0.6, -0.5]); s.call([0, -0.4, 0.3, -0.28, 0.27, 0.08, 0, 0.38], Color("8fb4d8"))
		"damla": s.call([0, -0.75, 0.32, -0.15, 0.46, 0.22, 0.3, 0.58, 0, 0.7, -0.3, 0.58, -0.46, 0.22, -0.32, -0.15], Color("ff7a86") if renk == B else renk); c.call(-0.14, 0.28, 0.1, Color.WHITE)
		"bomba": cz.call(0.2, -0.3, 0.5, -0.62, 0.12); c.call(-0.08, 0.14, 0.5, Color("5b6390")); Cizim.yildiz(k, m + Vector2(0.55, -0.66) * r, r * 0.24, Color("ffb03b"))
		"fisek": s.call([-0.2, 0.4, -0.2, -0.3, 0, -0.75, 0.2, -0.3, 0.2, 0.4], Color("f0609e")); s.call([-0.2, 0.15, -0.45, 0.5, -0.2, 0.4]); s.call([0.2, 0.15, 0.45, 0.5, 0.2, 0.4]); s.call([-0.13, 0.42, 0, 0.8, 0.13, 0.42], Color("ffb03b"))
		"disli": Cizim.disli(k, m, r * 0.55, 0.2, renk)
		"kule":
			for x in [-0.42, 0.0, 0.42]: cz.call(0, 0.05, x, 0.7, 0.1)
			c.call(0, -0.15, 0.36, Color("8fd07a")); s.call([0.25, -0.28, 0.78, -0.28, 0.78, -0.02, 0.25, -0.02])
		"kalp": s.call([0, 0.65, -0.62, 0.02, -0.6, -0.38, -0.3, -0.55, 0, -0.28, 0.3, -0.55, 0.6, -0.38, 0.62, 0.02], Color("ff6b7a"))
		"nota": cz.call(-0.22, 0.42, -0.22, -0.55, 0.11); cz.call(0.42, 0.28, 0.42, -0.68, 0.11); cz.call(-0.22, -0.52, 0.42, -0.66, 0.2); c.call(-0.36, 0.45, 0.2); c.call(0.28, 0.32, 0.2)
		"ag":
			for i in 3: yay.call(0, 0, 0.22 + i * 0.23, 0, TAU, 0.07)
			for i in 4: cz.call(-cos(i * PI / 4) * 0.72, -sin(i * PI / 4) * 0.72, cos(i * PI / 4) * 0.72, sin(i * PI / 4) * 0.72, 0.06)
		"iplik": c.call(0, 0, 0.6, Color("e86aa6")); yay.call(0, 0, 0.36, 0.4, 3.4, 0.08); yay.call(-0.25, 0.3, 0.55, -1.5, 0.2, 0.08); yay.call(0.3, -0.25, 0.5, 1.7, 3.4, 0.08)
		"simit": 
			k.draw_arc(m, r * 0.45, 0, TAU, 30, K, r * 0.36 + 4, true); k.draw_arc(m, r * 0.45, 0, TAU, 30, Color("d08a45"), r * 0.36, true)
			for i in 9: k.draw_circle(m + Vector2.from_angle(i * 0.7) * r * 0.46, r * 0.05, B)
		"firin", "alev": s.call([0, -0.8, 0.28, -0.3, 0.5, -0.38, 0.52, 0.2, 0.3, 0.62, -0.3, 0.62, -0.52, 0.2, -0.4, -0.2, -0.18, -0.12], Color("ff8a3b")); s.call([0, -0.1, 0.24, 0.3, 0.12, 0.6, -0.14, 0.6, -0.24, 0.3], Color("ffe36b"))
		"ruzgar": 
			for q in [[-0.7, -0.3, 0.3, -0.3, 0.3, -0.52, 0.22], [-0.55, 0.02, 0.45, 0.02, 0, 0, 0], [-0.7, 0.34, 0.18, 0.34, 0.18, 0.54, 0.2]]:
				cz.call(q[0], q[1], q[2], q[3], 0.12)
				if q[6] > 0: yay.call(q[4], q[5], q[6], (-PI if q[1] > 0 else -2.6) + (PI / 2 if q[1] > 0 else 0.0), PI / 2, 0.12)
		"kilic": s.call([0.72, -0.72, 0.62, -0.38, -0.2, 0.42, -0.42, 0.2, 0.38, -0.62], Color("cfe3f5")); s.call([-0.52, 0.02, 0.0, 0.52, -0.12, 0.62, -0.62, 0.12], Color("e8c25a")); cz.call(-0.4, 0.4, -0.66, 0.66, 0.18)
		"girdap":
			for i in 3: yay.call(0, 0, 0.24 + i * 0.22, i * 1.9, i * 1.9 + 4.2, 0.11)
			c.call(0, 0, 0.14, Color("8a5cff"))
		"gunes":
			for i in 8: s.call([cos(i * PI / 4 - 0.16) * 0.48, sin(i * PI / 4 - 0.16) * 0.48, cos(i * PI / 4) * 0.8, sin(i * PI / 4) * 0.8, cos(i * PI / 4 + 0.16) * 0.48, sin(i * PI / 4 + 0.16) * 0.48], Color("ffc94a"))
			c.call(0, 0, 0.4, Color("ffe58a"))
		"adim": s.call([-0.7, -0.1, 0.05, -0.1, 0.05, -0.45, 0.7, 0.05, 0.05, 0.55, 0.05, 0.2, -0.7, 0.2]); 
		"kanat": s.call([-0.7, -0.5, 0.1, -0.3, 0.62, 0.1, 0.6, 0.45, 0.2, 0.3, 0.05, 0.5, -0.2, 0.22, -0.42, 0.28, -0.42, 0.0, -0.66, -0.05])
		"yumruk": s.call([-0.55, -0.35, 0.45, -0.4, 0.6, -0.1, 0.55, 0.4, 0.1, 0.55, -0.45, 0.45, -0.6, 0.1], Color("f3bd92")); cz.call(-0.2, -0.36, -0.2, 0.0, 0.05); cz.call(0.12, -0.38, 0.12, 0.0, 0.05)
		"para":
			c.call(0, 0, 0.8, Color("ffc940"))
			k.draw_circle(m, r * 0.48, Color("ffe796"), true, -1, true)
		"elmas": Cizim.elmas(k, m, r * 0.7)
		"goz": s.call([-0.75, 0, -0.35, -0.38, 0.35, -0.38, 0.75, 0, 0.35, 0.38, -0.35, 0.38]); c.call(0, 0, 0.27, Color("3f8fd0")); c.call(0, 0, 0.1, K)
		"kar":
			for i in 3:
				var y := Vector2.from_angle(i * PI / 3)
				cz.call(-y.x * 0.72, -y.y * 0.72, y.x * 0.72, y.y * 0.72, 0.09)
			for i in 6:
				var y := Vector2.from_angle(i * PI / 3)
				var o := y.orthogonal() * 0.18
				cz.call(y.x * 0.42, y.y * 0.42, y.x * 0.62 + o.x, y.y * 0.62 + o.y, 0.07); cz.call(y.x * 0.42, y.y * 0.42, y.x * 0.62 - o.x, y.y * 0.62 - o.y, 0.07)
		"pati":
			c.call(0, 0.25, 0.36)
			for q in [[-0.5, -0.12], [-0.2, -0.48], [0.2, -0.48], [0.5, -0.12]]: c.call(q[0], q[1], 0.17)
		"tuy": s.call([0.6, -0.72, 0.5, -0.1, 0.12, 0.35, -0.3, 0.45, -0.32, 0.05, 0.05, -0.45], Color("ffe9a8")); cz.call(-0.6, 0.72, 0.36, -0.42, 0.07)
		"simsek": s.call([0.2, -0.8, -0.45, 0.1, -0.05, 0.1, -0.22, 0.8, 0.5, -0.15, 0.08, -0.15], Color("ffe36b"))
		"kupa": s.call([-0.42, -0.6, 0.42, -0.6, 0.34, 0.05, 0.1, 0.25, 0.1, 0.45, 0.35, 0.65, -0.35, 0.65, -0.1, 0.45, -0.1, 0.25, -0.34, 0.05], Color("ffc940"))
		"kilit": yay.call(0, -0.12, 0.3, PI, TAU, 0.14); s.call([-0.46, -0.12, 0.46, -0.12, 0.46, 0.6, -0.46, 0.6], Color("d6a648")); c.call(0, 0.2, 0.1, K)
		_: IkonEk.ciz(k, ad, m, r, renk)
