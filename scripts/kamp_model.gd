class_name KampModel
extends Figur
## Kamp halkı ve kamp yapıları. Tasarımların tamamı bu oyuna aittir, hepsi Kalip ile kurulur.

## Kişiyi Figur deposuna koyar; sonrasında Figur.yap(ad) ve Portre.yap(ad) onu kahramanlar gibi verir.
static func kisi(ad: String) -> Figur:
	if not Figur._depo.has(ad):
		var f := KampModel.new()
		f.tur = ad
		f.call("_" + ad)
		var l := []
		for q in f.par:
			var ust := ""
			for w in f.par:
				if f.par[w] == f.par[q].get_parent():
					ust = w
			l.append([q, f.par[q].position, f.par[q].mesh, ust])
		Figur._depo[ad] = l
		f.free()
	return Figur.yap(ad)

# ================= kamp halkı =================
func _k_nalan() -> void:  # demirci: geniş omuzlu, topuzuna çekiç saplı
	var ten := Color("c98a62"); var sac := Color("8f959f"); var de := Color("6b4230")
	var g := Kalip.new().kure(V(0, 0.02, 0), V(0.29, 0.25, 0.21), Color("b5533c")).kutu(V(0, -0.05, 0.16), V(0.32, 0.38, 0.09), de).kutu(V(0, 0.02, 0.21), V(0.16, 0.1, 0.03), de.darkened(0.25))
	g.halka(V(0, -0.1, 0), 0.25, Color("3d2a24"), V(0, 0, 0), 1.3).kutu(V(0.24, -0.12, 0.08), V(0.05, 0.16, 0.05), Color("aab2c2"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.06, -0.05), V(0.32, 0.27, 0.29), sac).kure(V(0, 0.34, -0.1), V(0.16, 0.13, 0.15), sac)
	b.boru(V(0, 0.38, -0.1), 0.02, 0.5, Color("8a5a3c"), V(0, 0, 72)).kutu(V(-0.25, 0.46, -0.1), V(0.1, 0.17, 0.1), Color("7f8798"), V(0, 0, 72))
	b.halka(V(0, 0.12, 0), 0.295, Color("e8a13b"), V(6, 0, 0), 1.4).kure(V(0.13, -0.09, 0.235), V(0.07, 0.035, 0.02), Color("6b5a55"))
	_iskelet(g, b, Color("b5533c"), ten, Color("3d2a24"))

func _k_dibek() -> void:  # iksirci: kendinden büyük ot sepeti taşıyan ufak ihtiyar
	var ten := Color("e0ae88"); var ak := Color("f1eee4"); var ye := Color("5f7f4a")
	var g := Kalip.new().etek(V(0, -0.08, 0), 0.27, 0.42, ye).halka(V(0, -0.02, 0), 0.19, Color("d9b15a"), V(0, 0, 0), 1.2)
	g.boru(V(0, 0.12, -0.27), 0.22, 0.5, Color("b98a52")).halka(V(0, 0.36, -0.27), 0.215, Color("8f6438"), V(0, 0, 0), 0.8).halka(V(0, 0.06, -0.27), 0.22, Color("8f6438"), V(0, 0, 0), 0.8)
	for i in 7: g.kure(V(cos(i * 0.9) * 0.13, 0.48 + 0.07 * (i % 3), -0.27 + sin(i * 0.9) * 0.13), V(0.05, 0.13, 0.05), [Color("5fae62"), Color("8a6fd0"), Color("e8d36a")][i % 3], V(sin(i * 0.9) * 25, 0, -cos(i * 0.9) * 25))
	for q in [[0.2, Color("ff5f6d")], [-0.2, Color("7fe3d2")]]: g.kure(V(q[0], -0.05, 0.14), V(0.055, 0.06, 0.055), q[1]).boru(V(q[0], 0.03, 0.14), 0.02, 0.07, Color("e8f0f5"))
	var b := _yuz(Kalip.new(), ten, false)
	for x in [-0.1, 0.1]: b.kutu(V(x, -0.02, 0.27), V(0.08, 0.022, 0.02), GOZ, V(0, 0, x * 90)).kure(V(x * 1.3, 0.07, 0.26), V(0.11, 0.04, 0.05), ak, V(0, 0, -x * 160))
	b.kure(V(0, -0.2, 0.17), V(0.17, 0.12, 0.11), ak).koni(V(0, -0.36, 0.17), 0.11, 0.24, ak, V(172, 0, 0)).kure(V(0, -0.06, 0.29), 0.05, ten.darkened(0.12))
	b.kure(V(0, 0.13, -0.02), V(0.32, 0.17, 0.31), Color("8c4f7a")).kure(V(0.08, 0.3, -0.04), V(0.17, 0.12, 0.17), Color("8c4f7a")).kure(V(0.2, 0.36, -0.04), 0.06, Color("e8d36a"))
	_iskelet(g, b, ye, ten, Color("5a4632"), 0.06)

func _k_pitir() -> void:  # hayvan bakıcısı: kocaman hasır şapkalı çocuk
	var ten := Color("a5694a"); var sac := Color("2b2230"); var ma := Color("3f8fb8")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.18, 0.21, 0.15), Color("f2d25a")).kure(V(0, -0.08, 0), V(0.19, 0.16, 0.16), ma).kutu(V(0, 0.04, 0.13), V(0.17, 0.14, 0.05), ma)
	for x in [-0.08, 0.08]: g.kutu(V(x, 0.14, 0.1), V(0.035, 0.18, 0.04), ma, V(-20, 0, 0)).kure(V(x, 0.08, 0.165), 0.018, Color("ffe9a8"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.04, -0.06), V(0.32, 0.26, 0.28), sac)
	for x in [-0.28, 0.28]: b.kure(V(x, -0.14, 0.0), 0.085, sac).kure(V(x * 1.12, -0.26, 0.0), 0.065, sac).halka(V(x * 1.05, -0.2, 0.0), 0.05, Color("ff7ab0"), V(0, 0, x * 60), 0.9)
	var ha := Color("e8c878")
	b.boru(V(0, 0.15, 0), 0.5, 0.035, ha, V(-8, 0, 0)).kure(V(0, 0.2, -0.02), V(0.28, 0.19, 0.27), ha).halka(V(0, 0.18, -0.01), 0.27, Color("d1443c"), V(-6, 0, 0), 1.2)
	b.kure(V(0.27, 0.3, 0.05), V(0.03, 0.14, 0.05), Color("5fd0c0"), V(0, 0, -35)).kure(V(0.3, 0.27, -0.02), V(0.03, 0.11, 0.04), Color("ff9a4a"), V(0, 0, -55))
	_iskelet(g, b, Color("f2d25a"), ten, Color("7a4a34"), 0.1)

func _k_memis() -> void:  # çerçi: sırtında kat kat sandıkla gezen satıcı
	var ten := Color("e6b48c"); var ce := Color("3f5f8a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.25, 0.17), ce).etek(V(0, -0.12, 0), 0.25, 0.26, ce.darkened(0.15)).kutu(V(0, 0.0, 0.14), V(0.12, 0.34, 0.06), Color("f0e2c0"))
	for i in 3: g.halka(V(0, 0.2 - i * 0.035, 0.01), 0.15 + i * 0.012, [Color("d1443c"), Color("f2c23c"), Color("4fa88a")][i], V(8 - i * 6, 0, 0), 1.6)
	var y := -0.12
	for q in [[0.44, 0.24, Color("a5703f")], [0.38, 0.2, Color("c08a4e")], [0.3, 0.17, Color("8f5a34")], [0.2, 0.14, Color("b8324a")]]:
		g.kutu(V(0, y + q[1] / 2, -0.3), V(q[0], q[1], 0.28), q[2]).kutu(V(0, y + q[1] / 2, -0.45), V(0.05, 0.05, 0.03), Color("ffd34d"))
		y += q[1] + 0.012
	g.boru(V(0.24, 0.1, -0.24), 0.03, 0.62, Color("7fae9c"), V(0, 0, -12)).kure(V(0.31, 0.44, -0.24), 0.05, Color("ffd34d"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.06), V(0.31, 0.25, 0.28), Color("5a3a2a"))
	for x in [-1.0, 1.0]: b.kure(V(0.075 * x, -0.085, 0.28), V(0.09, 0.032, 0.03), Color("5a3a2a"), V(0, 0, 18 * x)).kure(V(0.17 * x, -0.05, 0.265), 0.028, Color("5a3a2a"))
	b.boru(V(0, 0.27, -0.02), 0.2, 0.2, Color("4fa88a"), V(-6, 0, 8)).halka(V(0, 0.18, -0.01), 0.21, Color("f2c23c"), V(-6, 0, 8), 1.0).kure(V(-0.02, 0.38, -0.03), 0.045, Color("f2c23c"))
	_iskelet(g, b, ce, ten, Color("4a3528"))

func _k_sakine() -> void:  # köprücü: halat omuzunda, feneri elinde
	var ten := Color("8d5a40"); var ya := Color("e6b93a")
	var g := Kalip.new().etek(V(0, -0.05, 0), 0.29, 0.46, ya).kutu(V(0, -0.02, 0.18), V(0.03, 0.4, 0.04), ya.darkened(0.35), V(-12, 0, 0))
	for i in 3: g.halka(V(0.03, 0.02 + i * 0.045, 0), 0.27 - i * 0.012, Color("c9a877"), V(0, 0, 38), 0.9)
	for y in [-0.12, 0.02]: g.kure(V(0.05, y, 0.21 - y * 0.12), 0.022, Color("7a5230"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.04, -0.07), V(0.35, 0.32, 0.31), ya).kure(V(0, 0.16, 0.17), V(0.23, 0.06, 0.09), Color("3b2a2e")).kutu(V(0, 0.22, 0.2), V(0.42, 0.04, 0.22), ya.darkened(0.12), V(14, 0, 0))
	_iskelet(g, b, ya, ten, Color("2f5a56"))
	parca("fener", V(0, -0.24, 0.03), Kalip.new().boru(V(0, -0.12, 0), 0.07, 0.15, Color("ffe9a0")).boru(V(0, -0.2, 0), 0.085, 0.03, Color("6b4a3c")).koni(V(0, -0.02, 0), 0.09, 0.07, Color("6b4a3c")).halka(V(0, 0.03, 0), 0.035, Color("6b4a3c"), V(90, 0, 0), 0.6), par.kolR)

# ================= yapılar =================
static func _agac(k: Kalip, p: Vector3, b: float, yap: Color, tohum := 0) -> void:  # yuvarlak taçlı kısa ağaç
	k.boru(p + Vector3(0, 0.45, 0) * b, 0.12 * b, 0.9 * b, Color("7a5238"), Vector3(0, 0, 4))
	for i in 5:
		var a := i * 1.257 + tohum
		k.kure(p + Vector3(cos(a) * 0.32, 1.12 + 0.12 * (i % 2), sin(a) * 0.32) * b, 0.4 * b, yap.darkened(0.06 * (i % 3)))
	k.kure(p + Vector3(0, 1.5, 0) * b, 0.42 * b, yap.lightened(0.08))

static func yapi(ad: String) -> Kalip:
	var k := Kalip.new()
	var od := Color("9a6a42"); var ko := Color("6b4630"); var ta := Color("8a8794")
	match ad:
		"demirhane":
			k.kutu(Vector3(0, 0.05, 0), Vector3(3.3, 0.1, 2.5), Color("a59a90"))
			for x in [-1.45, 1.45]:
				for z in [-1.0, 0.85]: k.boru(Vector3(x, 0.95, z), 0.09, 1.9, ko)
			for i in 6: k.kutu(Vector3(-1.45 + i * 0.58, 2.05, -0.1), Vector3(0.54, 0.09, 2.6), Color("b5533c") if i % 2 else Color("8f3f34"), Vector3(9, 0, 0))
			k.kaya(Vector3(-0.75, 0.55, -0.75), Vector3(0.75, 0.62, 0.55), ta, 1).kaya(Vector3(-0.75, 1.3, -0.95), Vector3(0.42, 0.7, 0.36), ta.darkened(0.08), 2).boru(Vector3(-0.75, 2.5, -0.95), 0.24, 1.1, ta.darkened(0.15)).boru(Vector3(-0.75, 3.05, -0.95), 0.3, 0.12, ta.darkened(0.3))
			k.kure(Vector3(-0.75, 0.6, -0.3), Vector3(0.34, 0.26, 0.16), Color("2a1a1c"))
			k.boru(Vector3(0.55, 0.3, 0.25), 0.26, 0.5, ko).kutu(Vector3(0.55, 0.64, 0.25), Vector3(0.62, 0.2, 0.28), Color("5d6578")).koni(Vector3(0.98, 0.66, 0.25), 0.1, 0.34, Color("5d6578"), Vector3(0, 0, -90))
			k.boru(Vector3(1.15, 0.3, -0.55), 0.27, 0.55, od).halka(Vector3(1.15, 0.45, -0.55), 0.275, Color("5d6578"), Vector3.ZERO, 0.5).boru(Vector3(1.15, 0.56, -0.55), 0.24, 0.03, Color("5fa8c8"))
			for i in 3: k.boru(Vector3(0.15 + i * 0.28, 1.0, -1.02), 0.025, 0.9, ko, Vector3(0, 0, 8 - i * 7)).kutu(Vector3(0.09 + i * 0.32, 1.42, -1.02), Vector3(0.2, 0.13, 0.1), Color("9aa3b5"), Vector3(0, 0, 8 - i * 7))
		"iksirhane":  # devrik bir kazandan yapılmış kulübe
			k.kure(Vector3(0, 0.75, -0.2), Vector3(1.25, 1.05, 1.1), Color("56607a")).halka(Vector3(0, 0.28, -0.2), 1.12, Color("3f475e"), Vector3.ZERO, 0.8).halka(Vector3(0, 1.45, -0.2), 0.82, Color("3f475e"), Vector3.ZERO, 0.9)
			k.kure(Vector3(0, 0.55, 0.78), Vector3(0.38, 0.6, 0.2), Color("2c2138")).halka(Vector3(0, 0.6, 0.86), 0.42, od, Vector3(82, 0, 0), 1.2)
			k.koni(Vector3(0, 2.05, -0.2), 0.95, 0.95, Color("7c5a9a")).koni(Vector3(0.12, 2.5, -0.2), 0.45, 0.8, Color("8f6cb0"), Vector3(0, 0, -14)).kure(Vector3(0.22, 2.9, -0.2), 0.1, Color("e8d36a"))
			for x in [-0.62, 0.62]: k.kure(Vector3(x, 1.02, 0.72), Vector3(0.17, 0.17, 0.1), Color("ffdf8a")).halka(Vector3(x, 1.02, 0.78), 0.17, od, Vector3(78, x * 30, 0), 0.8)
			k.boru(Vector3(1.35, 0.32, 0.55), 0.3, 0.34, Color("3f475e")).kure(Vector3(1.35, 0.48, 0.55), Vector3(0.27, 0.08, 0.27), Color("7fe3a2")).kure(Vector3(1.45, 0.58, 0.6), 0.07, Color("b8f5c8"))
			for i in 3: k.boru(Vector3(1.35 + cos(i * 2.1) * 0.24, 0.1, 0.55 + sin(i * 2.1) * 0.24), 0.035, 0.22, Color("3f475e"))
			for i in 5: k.kure(Vector3(-1.45 + i * 0.1, 0.2 + 0.05 * (i % 2), 0.45 + i * 0.12), Vector3(0.09, 0.2, 0.09), [Color("8a6fd0"), Color("5fae62"), Color("ff8a9a")][i % 3])
		"pazar":  # çerçinin tekerlekli tezgâhı
			k.kutu(Vector3(0, 0.62, 0), Vector3(2.3, 0.12, 1.05), od).kutu(Vector3(0, 0.4, 0.0), Vector3(2.15, 0.36, 0.9), ko)
			for x in [-0.85, 0.85]: k.halka(Vector3(x, 0.34, 0.56), 0.3, Color("5a3b2a"), Vector3(90, 0, 0), 1.0).kure(Vector3(x, 0.34, 0.56), 0.08, Color("d6a648")).kutu(Vector3(x, 0.34, 0.56), Vector3(0.05, 0.56, 0.04), od).kutu(Vector3(x, 0.34, 0.56), Vector3(0.56, 0.05, 0.04), od)
			for x in [-1.08, 1.08]: k.boru(Vector3(x, 1.25, -0.4), 0.05, 1.35, ko).boru(Vector3(x, 1.15, 0.45), 0.05, 1.1, ko)
			for i in 6: k.kutu(Vector3(-1.05 + i * 0.42, 1.86, 0.02), Vector3(0.42, 0.06, 1.35), Color("4fa88a") if i % 2 else Color("f2e2c0"), Vector3(14, 0, 0)).kure(Vector3(-1.05 + i * 0.42, 1.68, 0.68), Vector3(0.2, 0.12, 0.04), Color("4fa88a") if i % 2 else Color("f2e2c0"))
			for i in 4: k.kure(Vector3(-0.85 + i * 0.16, 0.76, 0.2 + 0.1 * (i % 2)), 0.1, Color("e8574c") if i % 2 else Color("f2a83c"))
			k.kutu(Vector3(0.05, 0.8, 0.05), Vector3(0.36, 0.26, 0.28), Color("a5703f")).kutu(Vector3(0.05, 0.82, 0.2), Vector3(0.07, 0.08, 0.03), Color("ffd34d")).kristal(Vector3(0.45, 0.82, 0.2), 0.09, 0.28, Color("5fd3f5")).kristal(Vector3(0.58, 0.78, 0.05), 0.07, 0.2, Color("8fe6ff"), Vector3(0, 0, -14)).boru(Vector3(0.88, 0.82, 0.05), 0.09, 0.28, Color("d98a4a")).kure(Vector3(0.88, 1.0, 0.05), 0.07, Color("d98a4a"))
		"agil":  # çit, saman ve yarım fıçıdan yuvalar
			for i in 7:
				var a := PI * 1.06 + i * PI * 0.88 / 6.0
				var p := Vector3(cos(a) * 1.75, 0, sin(a) * 1.45)
				k.boru(p + Vector3(0, 0.36, 0), 0.07, 0.72, od).kure(p + Vector3(0, 0.74, 0), 0.085, Color("f2d25a") if i % 2 else Color("ff7ab0"))
				if i < 6:
					var a2 := a + PI * 0.88 / 6.0
					var p2 := Vector3(cos(a2) * 1.75, 0, sin(a2) * 1.45)
					for y in [0.28, 0.55]: k.kutu((p + p2) / 2 + Vector3(0, y, 0), Vector3(p.distance_to(p2), 0.07, 0.05), ko, Vector3(0, -rad_to_deg(atan2(p2.z - p.z, p2.x - p.x)), 0))
			for q in [[-0.75, -0.75, Color("b98a52")], [0.55, -0.85, Color("8fb0c8")]]:
				k.boru(Vector3(q[0], 0.42, q[1]), 0.46, 0.8, q[2], Vector3(90, 0, 0)).boru(Vector3(q[0], 0.4, q[1] + 0.39), 0.36, 0.06, Color("2e2130"), Vector3(90, 0, 0)).halka(Vector3(q[0], 0.42, q[1] + 0.3), 0.46, ko, Vector3(90, 0, 0), 0.6)
			k.kure(Vector3(1.25, 0.16, 0.0), Vector3(0.4, 0.25, 0.32), Color("e8c878")).kure(Vector3(1.05, 0.12, 0.25), Vector3(0.28, 0.16, 0.24), Color("d9b45e"))
			k.boru(Vector3(-1.3, 0.1, 0.2), 0.24, 0.14, Color("b8624a")).boru(Vector3(-1.3, 0.16, 0.2), 0.2, 0.04, Color("6fc0e0"))
		"ani_agaci":  # dallarına renkli iplikler bağlanmış yaşlı ağaç
			k.boru(Vector3(0, 0.8, 0), 0.38, 1.7, Color("7a5442"), Vector3(0, 0, 5)).boru(Vector3(-0.35, 1.95, 0), 0.2, 1.2, Color("7a5442"), Vector3(0, 0, 38)).boru(Vector3(0.45, 1.95, 0.05), 0.18, 1.3, Color("7a5442"), Vector3(0, 0, -42))
			for i in 6: k.kure(Vector3(cos(i * 1.05) * 0.5, 0.08, sin(i * 1.05) * 0.5), Vector3(0.32, 0.13, 0.13), Color("6b4838"), Vector3(0, -rad_to_deg(i * 1.05), 0))
			for q in [[-0.9, 2.65, 0.0, 0.75], [0.0, 2.95, -0.2, 0.85], [0.95, 2.65, 0.05, 0.72], [-0.4, 2.5, 0.5, 0.55], [0.5, 2.55, 0.5, 0.55], [0.0, 3.4, -0.1, 0.6]]: k.kure(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.72, q[3]), Color("c86a8a").lerp(Color("e8a07a"), fmod(q[1] * 1.7, 1.0)))
			var r := [Color("e8574c"), Color("f2c23c"), Color("5fd0c0"), Color("8a6fd0"), Color("f0f3f6")]
			for i in 11:
				var x := -1.35 + i * 0.27
				k.kutu(Vector3(x, 1.95 - 0.12 * (i % 3) + absf(x) * 0.12, 0.72 - absf(x) * 0.25), Vector3(0.05, 0.5 + 0.1 * (i % 2), 0.02), r[i % 5], Vector3(0, 0, 5 - 3 * (i % 4))).kure(Vector3(x, 1.68 - 0.17 * (i % 3) + absf(x) * 0.12, 0.72 - absf(x) * 0.25), 0.035, r[(i + 2) % 5])
		"kopru_kapisi":  # adalara giden köprünün başı
			for x in [-0.85, 0.85]:
				k.kaya(Vector3(x, 0.25, 0), Vector3(0.36, 0.34, 0.36), ta, 3).boru(Vector3(x, 1.2, 0), 0.13, 2.1, ko).koni(Vector3(x, 2.4, 0), 0.2, 0.32, Color("e8a13b"))
				k.boru(Vector3(x * 1.05, 1.55, 0.25), 0.025, 0.3, ko, Vector3(90, 0, 0)).kure(Vector3(x * 1.05, 1.36, 0.36), Vector3(0.11, 0.14, 0.11), Color("ffe9a0"))
			k.kutu(Vector3(0, 2.05, 0), Vector3(2.0, 0.2, 0.14), od).kutu(Vector3(0, 1.72, 0.05), Vector3(0.95, 0.42, 0.07), Color("d9b98a"))
			for q in [[-0.28, 1.76, Color("7fd0f0")], [-0.09, 1.68, Color("6fae4e")], [0.11, 1.78, Color("d07b45")], [0.3, 1.69, Color("9198ae")]]: k.kure(Vector3(q[0], q[1], 0.1), Vector3(0.075, 0.055, 0.02), q[2])
			for i in 16:  # halat köprü, dışarı doğru
				var u := i / 15.0
				k.kutu(Vector3(0, 0.1 - sin(PI * u * 0.8) * 0.5, -0.3 - i * 0.27), Vector3(1.25, 0.07, 0.2), od.darkened(0.12 * (i % 3)))
				for x in [-0.6, 0.6]:
					k.kure(Vector3(x, 0.72 - sin(PI * u * 0.8) * 0.5, -0.3 - i * 0.27), Vector3(0.035, 0.035, 0.16), ko)
					if i % 3 == 0: k.boru(Vector3(x, 0.4 - sin(PI * u * 0.8) * 0.5, -0.3 - i * 0.27), 0.03, 0.64, ko)
		"ocak":  # ateşin taşları ve oturma kütükleri
			for i in 9: k.kaya(Vector3(cos(i * 0.698) * 0.62, 0.1, sin(i * 0.698) * 0.62), Vector3.ONE * 0.19, ta, i)
			for i in 4: k.boru(Vector3(0, 0.16, 0), 0.09, 0.95, Color("5a3b2a"), Vector3(78, i * 45, 0))
			k.boru(Vector3(0, 0.03, 0), 0.6, 0.05, Color("3a2a2c"))
		# --- biten adaların kampa getirdikleri ---
		"ani_ayaz":  # içinde ışık donmuş buz fener
			k.kaya(Vector3(0, 0.12, 0), Vector3(0.8, 0.2, 0.7), Color("dfeaf4"), 2)
			for q in [[0, 0, 0.34, 2.0, 0], [0.42, 0.12, 0.22, 1.25, -14], [-0.4, 0.1, 0.24, 1.4, 12], [0.1, 0.42, 0.17, 0.8, -8], [-0.2, -0.32, 0.2, 1.1, 8]]: k.kristal(Vector3(q[0], q[3] / 2 + 0.1, q[1]), q[2], q[3], Color("8fdcf7"), Vector3(4, q[4] * 7, q[4])).kristal(Vector3(q[0] + 0.08, q[3] / 3 + 0.1, q[1] + 0.12), q[2] * 0.5, q[3] * 0.6, Color("d9f6ff"), Vector3(6, 30, q[4] - 6))
		"ani_egrelti":  # dev mantarlı bahçe
			for q in [[0, 0, 1.0, Color("e2574c")], [0.7, 0.25, 0.62, Color("f2a83c")], [-0.62, 0.3, 0.52, Color("8a6fd0")]]:
				k.boru(Vector3(q[0], 0.5 * q[2], q[1]), 0.15 * q[2], 1.0 * q[2], Color("f2e8cf")).kure(Vector3(q[0], 1.08 * q[2], q[1]), Vector3(0.62, 0.36, 0.62) * q[2], q[3])
				for i in 6: k.kure(Vector3(q[0] + cos(i * 1.05) * 0.4 * q[2], (1.27 + 0.05 * (i % 2)) * q[2], q[1] + sin(i * 1.05) * 0.4 * q[2]), 0.075 * q[2], Color("fff2d8"))
			for i in 9: k.kure(Vector3(cos(i * 0.7) * 1.05, 0.14, sin(i * 0.7) * 0.75), Vector3(0.06, 0.2, 0.16), Color("4fae62"), Vector3(25, i * 40, 0))
		"ani_kizil":  # üst üste testiler ve su oluğu
			k.kaya(Vector3(0, 0.1, 0), Vector3(1.0, 0.2, 0.8), Color("c98a5e"), 4)
			for q in [[-0.35, 0.0, 0.5, Color("c9694a")], [0.4, -0.1, 0.42, Color("e0a05e")], [0.05, 0.42, 0.32, Color("a8503c")]]:
				k.kure(Vector3(q[0], 0.2 + q[2] * 0.75, q[1]), Vector3(q[2] * 0.62, q[2] * 0.75, q[2] * 0.62), q[3]).boru(Vector3(q[0], 0.2 + q[2] * 1.5, q[1]), q[2] * 0.26, q[2] * 0.35, q[3]).halka(Vector3(q[0], 0.2 + q[2] * 1.68, q[1]), q[2] * 0.3, q[3].lightened(0.2), Vector3.ZERO, 0.7).halka(Vector3(q[0], 0.2 + q[2] * 0.85, q[1]), q[2] * 0.6, Color("f4e2c0"), Vector3.ZERO, 0.3)
			k.kure(Vector3(0.65, 0.2, 0.45), Vector3(0.42, 0.06, 0.3), Color("6fc8ea"))
		"ani_demirkale":  # kaleden sökülmüş çan
			for x in [-0.6, 0.6]: k.kutu(Vector3(x, 0.95, 0), Vector3(0.15, 1.9, 0.15), Color("6b7086")).kutu(Vector3(x, 0.1, 0), Vector3(0.36, 0.2, 0.5), Color("4f5468"))
			k.kutu(Vector3(0, 1.9, 0), Vector3(1.6, 0.17, 0.2), Color("6b7086")).kure(Vector3(0, 1.42, 0), Vector3(0.32, 0.36, 0.32), Color("e0ab3e")).boru(Vector3(0, 1.17, 0), 0.4, 0.1, Color("c98f2e")).kure(Vector3(0, 1.06, 0), 0.09, Color("5d4a30"))
			for i in 3: k.koni(Vector3(-0.6 + i * 0.6, 2.1, 0), 0.07, 0.25, Color("b0483f"))
	return k
