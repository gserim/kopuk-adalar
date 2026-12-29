class_name Figur2
## İkinci canavarların, ara boss'ların ve tüccarın modelleri ile duruşları. Hepsi bu oyuna özgü tasarımlar.

const G := Figur.GOZ

static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

static func kur(f: Figur, t: String) -> void:
	match t:
		"kandil": _kandil(f)
		"koruk": _koruk(f)
		"ekici": _ekici(f)
		"asirgan": _asirgan(f)
		"serap": _serap(f)
		"patlangac": _patlangac(f)
		"sancaktar": _sancaktar(f)
		"kancaci": _kancaci(f)
		"buzdede": _buzdede(f)
		"dikenana": _dikenana(f)
		"topac": _topac(f)
		"kazan": _kazan(f)
		"fokur": _fokur(f)

static func _ayak(f: Figur, x: float, y: float, r: float, renk: Color, boy := 0.12) -> void:
	for s in [["L", 1.0], ["R", -1.0]]:
		f.parca("ayak" + s[0], V(x * s[1], y, 0), Kalip.new().boru(V(0, -boy * 0.5, 0), r * 0.62, boy, renk.darkened(0.15)).kure(V(0, -boy, r * 0.4), V(r, r * 0.65, r * 1.35), renk))

# ================= Ayaz =================
static func _kandil(f: Figur) -> void:  # içinde yeşil köz yanan, buz camlı uçan fener
	var de := Color("7fa6dc"); var cam := Color("bfeaf7")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.19, 0.23, 0.19), Color("8dffd8")).boru(V(0, 0.24, 0), 0.23, 0.07, de).ekle("etek", V(0, 0.34, 0), V(0.2, 0.14, 0.2), Color("d9b25a")).halka(V(0, 0.49, 0), 0.075, Color("d9b25a"), V(90, 0, 0), 1.0).boru(V(0, -0.24, 0), 0.23, 0.07, de)
	for i in 6:
		var a := i * TAU / 6 + 0.52
		g.kutu(V(cos(a) * 0.215, 0, sin(a) * 0.215), V(0.035, 0.46, 0.035), de, V(0, -rad_to_deg(a), 0)).kristal(V(cos(a) * 0.2, -0.36, sin(a) * 0.2), 0.05, 0.2 + 0.08 * (i % 2), cam, V(180, 0, 0))
	for x in [-1.0, 1.0]:
		g.kure(V(0.075 * x, 0.03, 0.19), V(0.045, 0.06, 0.02), G).kure(V(0.085 * x, 0.055, 0.205), 0.014, Color.WHITE).kutu(V(0.08 * x, 0.12, 0.2), V(0.1, 0.025, 0.03), de, V(0, 0, -16 * x))
	g.kure(V(0, -0.075, 0.19), V(0.03, 0.015, 0.015), G)
	f.parca("govde", V(0, 0.86, 0), g)
	for s in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + s[0], V(0.3 * s[1], 0.78, 0.05), Kalip.new().kure(V(0, 0, 0), 0.06, Color("8dffd8")).koni(V(0, 0.08, 0), 0.05, 0.13, Color("d8fff0")))

static func _koruk(f: Figur) -> void:  # kat kat deri gövdeli yürüyen körük
	var de := Color("b0603f"); var ta := Color("5d7fa8"); var pi := Color("e8c25a")
	var g := Kalip.new()
	for i in 6:
		var b := i % 2 == 0
		g.ekle("silindir", V(0, 0, -0.27 + i * 0.1), V(0.27 if b else 0.2, 0.1, 0.25 if b else 0.19), de if b else de.darkened(0.35), V(90, 0, 0))
	g.ekle("silindir", V(0, 0, -0.35), V(0.29, 0.07, 0.29), ta, V(90, 0, 0)).ekle("silindir", V(0, 0, 0.32), V(0.27, 0.07, 0.27), ta, V(90, 0, 0))
	for x in [-1.0, 1.0]: g.boru(V(0.12 * x, 0.1, -0.5), 0.028, 0.3, Color("7a5238"), V(70, 0, 0)).kure(V(0.12 * x, 0.05, -0.64), 0.045, pi)
	f.parca("govde", V(0, 0.46, 0), g)
	var b2 := Kalip.new().ekle("etek", V(0, -0.02, 0.18), V(0.2, 0.26, 0.2), pi, V(90, 0, 0)).ekle("silindir", V(0, -0.02, 0.32), V(0.1, 0.05, 0.1), pi.darkened(0.25), V(90, 0, 0)).ekle("silindir", V(0, -0.02, 0.345), V(0.07, 0.02, 0.07), G, V(90, 0, 0))
	for x in [-1.0, 1.0]:
		b2.kure(V(0.13 * x, 0.25, 0.02), V(0.095, 0.105, 0.08), Color("fff9e0")).kure(V(0.135 * x, 0.25, 0.09), V(0.04, 0.055, 0.02), G).kure(V(0.15 * x, 0.275, 0.105), 0.014, Color.WHITE)
		b2.kure(V(0.13 * x, 0.35, 0.02), V(0.11, 0.035, 0.08), Color("eef6fb"), V(0, 0, -14 * x))
	f.parca("bas", V(0, 0.46, 0.35), b2)
	_ayak(f, 0.15, 0.22, 0.09, Color("3f4a78"))

# ================= Eğrelti =================
static func _ekici(f: Figur) -> void:  # tohum sepetli şalgam
	var be := Color("fbeef0"); var pe := Color("e0609a"); var ye := Color("5fae45"); var se := Color("b98548")
	var g := Kalip.new().kure(V(0, 0.02, 0), V(0.27, 0.27, 0.25), be).kure(V(0, 0.13, 0), V(0.265, 0.19, 0.25), pe).koni(V(0, -0.27, 0), 0.09, 0.2, be, V(180, 0, 0))
	for x in [-1.0, 1.0]:
		g.kure(V(0.1 * x, 0.04, 0.225), V(0.05, 0.065, 0.03), G).kure(V(0.115 * x, 0.065, 0.25), 0.016, Color.WHITE).kure(V(0.17 * x, -0.06, 0.18), V(0.045, 0.028, 0.02), Color("ff9ab8"))
	g.kure(V(0, -0.07, 0.235), V(0.05, 0.022, 0.015), G)
	for i in 7:
		var a := i * TAU / 7
		for j in 3: g.kure(V(cos(a) * (0.04 + j * 0.07), 0.33 + j * 0.09 - j * j * 0.012, sin(a) * (0.04 + j * 0.07)), V(0.055, 0.075, 0.03), ye if (i + j) % 2 else ye.lightened(0.2), V(0, -rad_to_deg(a), -28))
	f.parca("govde", V(0, 0.46, 0), g)
	var s := Kalip.new().ekle("etek", V(0, 0, 0), V(0.22, 0.26, 0.2), se, V(180, 0, 0))
	for i in 3: s.halka(V(0, -0.08 + i * 0.09, 0), 0.13 + i * 0.045, se.darkened(0.25), Vector3.ZERO, 0.5)
	for i in 5: s.kure(V(cos(i * 1.257) * 0.1, 0.14, sin(i * 1.257) * 0.09), 0.055, Color("8a4a9a") if i % 2 else Color("c05a4a"))
	f.parca("sepet", V(0, 0.48, -0.3), s)
	for q in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + q[0], V(0.26 * q[1], 0.48, 0.02), Kalip.new().boru(V(0, -0.1, 0), 0.03, 0.22, ye).kure(V(0, -0.22, 0), 0.05, ye.lightened(0.15)).koni(V(0.03, -0.27, 0.02), 0.02, 0.08, ye, V(180, 0, 0)).koni(V(-0.03, -0.27, 0.02), 0.02, 0.08, ye, V(180, 0, 0)))
	_ayak(f, 0.11, 0.2, 0.07, ye.darkened(0.2))

static func _asirgan(f: Figur) -> void:  # yaprak kulaklı, heybeli yosun faresi
	var ku := Color("9aa86a"); var be := Color("f7efcf"); var ma := Color("5a4a3a"); var he := Color("c0673f"); var ya := Color("4f9a48")
	f.parca("govde", V(0, 0.34, 0), Kalip.new().kure(V(0, 0, 0), V(0.16, 0.2, 0.16), ku).kure(V(0, -0.02, 0.06), V(0.11, 0.15, 0.11), be).kutu(V(0, 0.05, 0.1), V(0.05, 0.3, 0.12), he.darkened(0.3), V(0, 0, 38)))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.22, 0.19, 0.19), ku).kure(V(0, -0.06, 0.13), V(0.14, 0.09, 0.09), be).kure(V(0, -0.02, 0.225), V(0.035, 0.028, 0.025), Color("ff8f9a"))
	for x in [-1.0, 1.0]:
		b.kure(V(0.1 * x, 0.06, 0.135), V(0.075, 0.08, 0.05), Color("fffbe0")).kure(V(0.085 * x, 0.05, 0.18), V(0.032, 0.042, 0.015), G).kure(V(0.1 * x, 0.115, 0.14), V(0.085, 0.045, 0.055), ku.darkened(0.2), V(0, 0, 14 * x))
		b.kure(V(0.17 * x, -0.07, 0.09), V(0.09, 0.08, 0.08), be).kutu(V(0.02 * x, -0.115, 0.205), V(0.032, 0.05, 0.02), Color.WHITE)
		for j in 4: b.kure(V((0.2 + j * 0.085) * x, 0.12 + 0.045 * j - 0.018 * j * j, -0.05 - j * 0.02), V(0.07, 0.085 - absf(j - 1.2) * 0.018, 0.025), ya if j % 2 else ya.lightened(0.18), V(0, 0, 20 * x))
		for j in 2: b.boru(V(0.17 * x, -0.03 - j * 0.035, 0.17), 0.006, 0.16, G, V(0, 0, 80 + j * 18 * x))
	for i in 3: b.kure(V((i - 1) * 0.06, 0.2 + 0.02 * (i % 2), -0.02), V(0.03, 0.07, 0.025), ya.lightened(0.1), V(0, 0, (1 - i) * 22))
	f.parca("bas", V(0, 0.62, 0.05), b)
	var h := Kalip.new().kure(V(0, 0, 0), V(0.19, 0.2, 0.16), he).kure(V(0, 0.18, 0), V(0.09, 0.06, 0.08), he.darkened(0.2)).boru(V(0, 0.15, 0), 0.07, 0.03, Color("e8c25a"))
	for i in 5: h.kure(V((i - 2) * 0.07, -0.02 + 0.03 * (i % 2), -0.14), V(0.06, 0.1, 0.02), he.lightened(0.15) if i % 2 else he.darkened(0.12))
	f.parca("heybe", V(0, 0.42, -0.2), h)
	for q in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + q[0], V(0.14 * q[1], 0.42, 0.06), Kalip.new().boru(V(0, -0.07, 0), 0.03, 0.15, ku).kure(V(0, -0.15, 0.01), 0.045, ma))
	_ayak(f, 0.08, 0.2, 0.06, ma)
	var k := Kalip.new()
	for i in 7: k.kure(V(0, 0.035 * i, -0.04 - i * 0.065), 0.03, ku.darkened(0.15) if i % 2 else ku)
	k.kure(V(0, 0.27, -0.49), V(0.07, 0.11, 0.05), ya, V(-30, 0, 0))
	f.parca("kuyruk", V(0, 0.26, -0.12), k)

# ================= Kızıltoprak =================
static func _serap(f: Figur) -> void:  # ayna yüzlü, tül gövdeli yanılsama
	var tu := Color("8f6fc8"); var al := Color("e8b83f"); var ay := Color("bfeef0")
	var g := Kalip.new().etek(V(0, 0, 0), 0.24, 0.5, tu).etek(V(0, -0.03, 0), 0.27, 0.36, tu.lightened(0.25)).halka(V(0, 0.14, 0), 0.13, al, Vector3.ZERO, 1.0)
	for i in 8: g.kure(V(cos(i * TAU / 8) * 0.24, -0.26, sin(i * TAU / 8) * 0.24), V(0.07, 0.05, 0.07), tu.darkened(0.12) if i % 2 else tu)
	f.parca("govde", V(0, 0.44, 0), g)
	var b := Kalip.new().boru(V(0, 0, 0), 0.25, 0.07, al, V(90, 0, 0)).boru(V(0, 0, 0.03), 0.2, 0.05, ay, V(90, 0, 0)).kure(V(0, 0.02, 0.06), V(0.09, 0.065, 0.02), Color("fffdf0")).kure(V(0, 0.02, 0.078), V(0.032, 0.055, 0.012), Color("8a2f6a")).kutu(V(-0.09, 0.11, 0.055), V(0.1, 0.02, 0.01), Color.WHITE, V(0, 0, 38))
	for i in 9:
		var a := i * TAU / 9 + PI / 2
		b.koni(V(cos(a) * 0.32, sin(a) * 0.32, 0), 0.045, 0.14, al if i % 2 else Color("ff8f6a"), V(0, 0, rad_to_deg(a) - 90))
	b.kure(V(0, -0.29, 0), V(0.05, 0.08, 0.05), al)
	f.parca("bas", V(0, 1.02, 0.02), b)
	var k := Kalip.new()
	for i in 5:
		var a := i * TAU / 5
		k.kristal(V(cos(a) * 0.42, 0.06 * sin(i * 2.0), sin(a) * 0.42), 0.05, 0.17, ay, V(0, 0, 25)).kristal(V(cos(a) * 0.42, 0.06 * sin(i * 2.0) - 0.08, sin(a) * 0.42), 0.05, 0.08, ay, V(180, 0, 25))
	f.parca("kirik", V(0, 0.55, 0), k)

static func _patlangac(f: Figur) -> void:  # fitilli dikenli kabak
	var ye := Color("7fae4a"); var ko := Color("567f35")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.25, 0.25, 0.25), ko)
	for i in 8:
		var a := i * TAU / 8
		g.kure(V(cos(a) * 0.12, 0, sin(a) * 0.12), V(0.15, 0.27, 0.15), ye if i % 2 else ye.lightened(0.12))
		for j in 3:
			var b := (j - 1) * 0.7
			var y := V(cos(a) * cos(b), sin(b), sin(a) * cos(b))
			g.koni(y * 0.3, 0.02, 0.11, Color("fff4d0"), Basis(Quaternion(Vector3.UP, y.normalized())).get_euler() * 180.0 / PI)
	for x in [-1.0, 1.0]:
		g.kure(V(0.095 * x, 0.05, 0.24), V(0.06, 0.065, 0.04), Color("fffbe0")).kure(V(0.085 * x, 0.045, 0.277), 0.028, G).kutu(V(0.095 * x, 0.12, 0.26), V(0.12, 0.035, 0.05), ko.darkened(0.3), V(0, 0, 24 * x))
	g.kutu(V(0, -0.075, 0.265), V(0.13, 0.03, 0.03), G)
	for x in [-0.035, 0.035]: g.kutu(V(x, -0.062, 0.28), V(0.035, 0.03, 0.02), Color.WHITE)
	g.boru(V(0, 0.32, 0), 0.028, 0.16, Color("c9a06a"), V(8, 0, 10)).kure(V(-0.02, 0.41, 0.01), 0.05, Color("ff6a3b")).kure(V(-0.02, 0.43, 0.01), 0.03, Color("ffe36b"))
	f.parca("govde", V(0, 0.36, 0), g)
	_ayak(f, 0.11, 0.13, 0.065, Color("c98a5a"), 0.07)

# ================= Demirkale =================
static func _sancaktar(f: Figur) -> void:
	f._asker(Color("c99a2f"), Color("ffe08a"), 1.02)
	var ki := Color("7a3fa0"); var al := Color("f0c14a")
	var k := Kalip.new().boru(V(0, 0.55, 0), 0.026, 1.75, Color("7a5238")).kure(V(0, 1.45, 0), 0.06, al).kutu(V(0, 1.33, 0.2), V(0.035, 0.035, 0.56), Color("7a5238"))
	for i in 5: k.kutu(V(0.012 * (i % 2), 1.0 - 0.05 * absf(i - 2.0) * -0.4, 0.03 + i * 0.1), V(0.03, 0.62 - (0.1 if i % 2 else 0.0), 0.105), ki if i % 2 == 0 else ki.lightened(0.12))
	for x in [-0.03, 0.05]:
		k.boru(V(x, 1.06, 0.23), 0.1, 0.02, al, V(0, 0, 90)).boru(V(x, 1.06, 0.23), 0.05, 0.03, ki, V(0, 0, 90))
		for i in 6: k.kutu(V(x, 1.06 + sin(i * 1.047) * 0.115, 0.23 + cos(i * 1.047) * 0.115), V(0.02, 0.04, 0.04), al, V(i * 60, 0, 0))
	f.parca("sancak", V(0, -0.2, 0.02), k, f.par.kolR)
	f.par.kolR.position += V(0, 0.02, 0.02)

static func _kancaci(f: Figur) -> void:
	f._asker(Color("2f7f74"), Color("ff9a5a"), 1.16)
	var de := Color("5b6478"); var pa := Color("b0683a")
	var g := Kalip.new().boru(V(0, 0, 0), 0.13, 0.3, pa, V(0, 0, 90)).boru(V(0.17, 0, 0), 0.17, 0.04, de, V(0, 0, 90)).boru(V(-0.17, 0, 0), 0.17, 0.04, de, V(0, 0, 90))
	for i in 5: g.halka(V(-0.11 + i * 0.055, 0, 0), 0.135, de.lightened(0.25), V(0, 0, 90), 0.6)
	f.parca("makara", V(0, 0.46, -0.3), g)
	f.parca("kanca", V(0, -0.24, 0.04), kanca(), f.par.kolR)

static func kanca() -> Kalip:
	var de := Color("cfd6e6"); var k := Kalip.new().boru(V(0, 0, 0.02), 0.05, 0.1, Color("7a4b35"), V(90, 0, 0)).boru(V(0, 0, 0.14), 0.035, 0.18, de, V(90, 0, 0))
	for i in 7:
		var a := -0.5 + i * 0.52
		k.kure(V(sin(a) * 0.11 + 0.05, 0, 0.3 - cos(a) * 0.11 + 0.06), 0.036, de)
	k.koni(V(0.07, 0, 0.24), 0.045, 0.13, Color("ff8a5a"), V(-100, 0, 0))
	return k

# ================= ara boss'lar =================
static func _buzdede(f: Figur) -> void:  # buzul sakallı ihtiyar
	var bu := Color("7fbfe6"); var ac := Color("d3f2fd"); var ka := Color("eef6fb"); var ko := Color("3f5f96")
	var g := Kalip.new().kaya(V(0, 0, 0), V(0.56, 0.58, 0.48), bu, 1).kaya(V(0.3, 0.25, -0.1), V(0.33, 0.3, 0.32), ac, 2).kaya(V(-0.32, 0.22, -0.08), V(0.32, 0.32, 0.32), bu.darkened(0.12), 3).kaya(V(0, -0.36, 0), V(0.46, 0.26, 0.42), ko, 4).halka(V(0, -0.2, 0), 0.44, Color("c98b3a"), V(0, 0, 0), 1.3).kutu(V(0, -0.2, 0.47), V(0.18, 0.15, 0.06), Color("ffd98a"))
	for i in 5: g.kristal(V(-0.3 + i * 0.15, 0.42 - absf(i - 2.0) * 0.06, -0.3), 0.09, 0.5 - absf(i - 2.0) * 0.09, ac, V(-32, 0, (2 - i) * 12))
	g.kure(V(0.36, 0.45, 0), V(0.26, 0.12, 0.25), ka).kure(V(-0.36, 0.45, 0), V(0.26, 0.12, 0.25), ka)
	f.parca("govde", V(0, 0.86, 0), g)
	var b := Kalip.new().kaya(V(0, 0.02, 0), V(0.3, 0.29, 0.28), bu.lightened(0.15), 5).kure(V(0, 0.27, -0.03), V(0.29, 0.13, 0.27), ka).kure(V(0.03, 0.4, -0.06), V(0.16, 0.12, 0.16), ka).kure(V(0, -0.04, 0.28), V(0.07, 0.065, 0.08), Color("ffb0a0"))
	for x in [-1.0, 1.0]:
		b.kure(V(0.12 * x, 0.07, 0.25), V(0.045, 0.045, 0.03), Color("fff6b0")).kure(V(0.12 * x, 0.07, 0.28), 0.02, G).kure(V(0.13 * x, 0.16, 0.26), V(0.12, 0.05, 0.07), ka, V(0, 0, -20 * x)).kure(V(0.13 * x, -0.11, 0.26), V(0.14, 0.05, 0.07), ka, V(0, 0, -24 * x))
	for i in 7: b.kristal(V((i - 3) * 0.075, -0.32 + absf(i - 3.0) * 0.045, 0.2 - absf(i - 3.0) * 0.015), 0.06, 0.46 - absf(i - 3.0) * 0.08, ac if i % 2 else ka, V(180, 0, 0))
	f.parca("bas", V(0, 1.52, 0.14), b)
	for q in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + q[0], V(0.58 * q[1], 1.12, 0.05), Kalip.new().kaya(V(0, -0.02, 0), V(0.19, 0.2, 0.19), bu, 2).kaya(V(0.03 * q[1], -0.28, 0.03), V(0.14, 0.2, 0.14), ko.lightened(0.2), 3).kaya(V(0.03 * q[1], -0.5, 0.06), V(0.17, 0.15, 0.17), ac, 4))
	_ayak(f, 0.24, 0.34, 0.19, ko, 0.2)
	var a := Kalip.new().boru(V(0, 0.2, 0), 0.045, 1.9, Color("6a4a3e"), V(0, 0, 3)).halka(V(-0.05, 1.27, 0), 0.17, Color("6a4a3e"), V(90, 0, 0), 0.9).kristal(V(-0.05, 1.32, 0), 0.11, 0.3, Color("8dffd8")).kristal(V(-0.05, 1.11, 0), 0.11, 0.13, Color("5fe0c0"), V(180, 0, 0))
	f.parca("asa", V(-0.03, -0.5, 0.12), a, f.par.kolR)

static func _dikenana(f: Figur) -> void:  # yürüyen dev tomurcuk
	var ye := Color("4f8f3c"); var ta := Color("d8447f"); var ko := Color("6a3f2c")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.42, 0.34, 0.42), ye).kure(V(0, 0.14, 0), V(0.38, 0.26, 0.38), ye.lightened(0.15))
	for i in 9:
		var a := i * TAU / 9
		g.koni(V(cos(a) * 0.46, -0.02, sin(a) * 0.46), 0.05, 0.22, Color("f0e4a0"), V(sin(a) * 90, 0, -cos(a) * 90))
	f.parca("govde", V(0, 0.62, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.3, 0.31, 0.29), Color("ffe08a")).kure(V(0, 0.2, 0), V(0.2, 0.14, 0.2), Color("ffc24a"))
	for i in 9: b.kure(V(cos(i * 0.7) * 0.13, 0.32, sin(i * 0.7) * 0.13), 0.045, Color("ff8a4a"))
	for x in [-1.0, 1.0]: b.kure(V(0.11 * x, 0.03, 0.255), V(0.055, 0.075, 0.03), G).kure(V(0.125 * x, 0.06, 0.28), 0.018, Color.WHITE).kutu(V(0.115 * x, 0.135, 0.255), V(0.14, 0.035, 0.05), Color("a8602c"), V(0, 0, 22 * x))
	b.kure(V(0, -0.12, 0.26), V(0.08, 0.045, 0.02), Color("7a1f3a"))
	f.parca("bas", V(0, 1.08, 0), b)
	for i in 6:
		var k := Kalip.new()
		for j in 4: k.kure(V(0, 0.14 + j * 0.17, 0.05 * sin(j * 1.0)), V(0.28 - absf(j - 1.3) * 0.055, 0.15, 0.06), ta.lightened(0.07 * j) if i % 2 else ta.darkened(0.14 - 0.03 * j))
		k.koni(V(0, 0.83, 0.02), 0.06, 0.18, Color("ffd0e2"))
		var a := i * TAU / 6 + PI / 6
		f.parca("yaprak%d" % i, V(sin(a) * 0.3, 0.8, cos(a) * 0.3), k)
	for i in 6:
		var a := i * TAU / 6
		var k := Kalip.new()
		for j in 4: k.kure(V(0, 0.02 - j * 0.12 + (0.06 if j == 1 else 0.0), 0.06 + j * 0.13), V(0.1 - j * 0.016, 0.09, 0.12), ko if j % 2 else ko.lightened(0.12))
		f.parca("kok%d" % i, V(sin(a) * 0.26, 0.44, cos(a) * 0.26), k)

static func _topac(f: Figur) -> void:  # kilim desenli dev topaç
	var ki := Color("b8493c"); var kr := Color("f3dfb0"); var tu := Color("2f8f94"); var ta := Color("8a5a3c")
	var g := Kalip.new().ekle("koni", V(0, -0.46, 0), V(0.5, 0.62, 0.5), ta, V(180, 0, 0)).kure(V(0, -0.8, 0), 0.075, Color("cfd6e6")).kure(V(0, 0.02, 0), V(0.66, 0.3, 0.66), ki).halka(V(0, 0.02, 0), 0.62, kr, Vector3.ZERO, 0.8).halka(V(0, 0.14, 0), 0.55, tu, Vector3.ZERO, 0.6).halka(V(0, -0.14, 0), 0.52, tu, Vector3.ZERO, 0.6)
	for i in 12:
		var a := i * TAU / 12
		g.kutu(V(cos(a) * 0.72, 0.02, sin(a) * 0.72), V(0.12, 0.13, 0.12), kr if i % 2 else tu, V(45, -rad_to_deg(a), 0))
		g.kutu(V(cos(a) * 0.32, -0.42, sin(a) * 0.32), V(0.06, 0.3, 0.05), kr if i % 2 else ki, V(0, -rad_to_deg(a) + 90, 0))
	f.parca("govde", V(0, 0.92, 0), g)
	var b := Kalip.new().boru(V(0, -0.06, 0), 0.17, 0.3, ta).kure(V(0, 0.16, 0), V(0.28, 0.24, 0.27), ta.lightened(0.18)).kure(V(0, 0.36, 0), V(0.2, 0.08, 0.2), ki).kure(V(0, 0.44, 0), 0.08, Color("ffd34d"))
	for x in [-1.0, 1.0]:
		b.kure(V(0.1 * x, 0.17, 0.235), V(0.07, 0.08, 0.04), Color("fff9e0")).kure(V(0.1 * x, 0.165, 0.275), 0.032, G).kutu(V(0.105 * x, 0.265, 0.24), V(0.15, 0.045, 0.06), ta.darkened(0.45), V(0, 0, 18 * x))
	b.kutu(V(0, 0.04, 0.24), V(0.18, 0.05, 0.05), G)
	for i in 3: b.kutu(V((i - 1) * 0.055, 0.045, 0.265), V(0.035, 0.035, 0.02), kr)
	f.parca("bas", V(0, 1.3, 0), b)
	for q in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + q[0], V(0.62 * q[1], 1.02, 0), Kalip.new().boru(V(0.12 * q[1], 0, 0), 0.05, 0.26, ta, V(0, 0, 90)).kure(V(0.3 * q[1], 0, 0), 0.13, kr))

static func _kazan(f: Figur) -> void:  # yürüyen buhar kazanı
	var ba := Color("c8703a"); var ko := Color("5a4a50"); var pi := Color("f0c14a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.58, 0.55, 0.55), ba).kure(V(0, 0.08, 0.08), V(0.5, 0.42, 0.45), ba.lightened(0.13)).halka(V(0, 0.18, 0), 0.52, ko, Vector3.ZERO, 0.9).halka(V(0, -0.24, 0), 0.5, ko, Vector3.ZERO, 0.9)
	for i in 14: g.kure(V(cos(i * TAU / 14) * 0.57, 0.18, sin(i * TAU / 14) * 0.55), 0.035, pi)
	g.kutu(V(0, -0.02, 0.5), V(0.52, 0.24, 0.12), ko).kutu(V(0, -0.02, 0.55), V(0.44, 0.16, 0.06), Color("ff9a3b"))
	for i in 5: g.kutu(V((i - 2) * 0.09, -0.02, 0.585), V(0.035, 0.18, 0.03), ko)
	f.parca("govde", V(0, 0.88, 0), g)
	var b := Kalip.new().boru(V(0, -0.05, 0), 0.34, 0.12, ko).kure(V(0, 0.02, 0), V(0.32, 0.2, 0.31), ba).boru(V(0, 0.24, -0.04), 0.13, 0.28, ko).ekle("etek", V(0, 0.4, -0.04), V(0.2, 0.1, 0.2), ko, V(180, 0, 0)).halka(V(0, 0.45, -0.04), 0.18, pi, Vector3.ZERO, 0.8)
	for x in [-1.0, 1.0]:
		b.boru(V(0.14 * x, 0.06, 0.27), 0.1, 0.08, pi, V(80, 0, 0)).boru(V(0.14 * x, 0.065, 0.31), 0.075, 0.03, Color("fff6c8"), V(80, 0, 0)).kure(V(0.14 * x, 0.06, 0.325), V(0.03, 0.04, 0.015), G).kutu(V(0.15 * x, 0.18, 0.28), V(0.17, 0.05, 0.08), ko, V(0, 0, 18 * x))
	f.parca("bas", V(0, 1.42, 0.05), b)
	var d := Kalip.new()
	for i in 4:
		var a := i * PI / 2
		d.boru(V(sin(a) * 0.62, 0, cos(a) * 0.62), 0.09, 0.34, ko, V(90, rad_to_deg(a), 0)).halka(V(sin(a) * 0.8, 0, cos(a) * 0.8), 0.1, pi, V(90, rad_to_deg(a), 0), 1.0)
	f.parca("borular", V(0, 0.72, 0), d)
	_ayak(f, 0.26, 0.36, 0.17, ko, 0.22)

# ================= tüccar =================
static func _fokur(f: Figur) -> void:  # sırtı bohçalı yürüyen semaver
	var ba := Color("e0a43c"); var ko := Color("a86a2c"); var mo := Color("6a4fa0"); var ce := Color("f7f2e6")
	var g := Kalip.new().etek(V(0, -0.3, 0), 0.27, 0.16, ko).kure(V(0, 0.02, 0), V(0.35, 0.36, 0.33), ba).halka(V(0, 0.2, 0), 0.31, ko, Vector3.ZERO, 0.6).halka(V(0, -0.14, 0), 0.32, ko, Vector3.ZERO, 0.6).boru(V(0, 0.36, 0), 0.24, 0.07, ko)
	for x in [-1.0, 1.0]:
		g.kure(V(0.13 * x, 0.08, 0.295), V(0.06, 0.07, 0.04), Color("fffbe8")).kure(V(0.13 * x, 0.075, 0.33), V(0.028, 0.04, 0.015), G).kure(V(0.14 * x, 0.105, 0.342), 0.011, Color.WHITE).kure(V(0.14 * x, 0.18, 0.29), V(0.085, 0.025, 0.03), ce, V(0, 0, 12 * x))
		g.kure(V(0.1 * x, -0.055, 0.345), V(0.12, 0.045, 0.045), ce, V(0, 0, 16 * x)).kure(V(0.2 * x, -0.025, 0.31), V(0.05, 0.035, 0.03), ce, V(0, 0, 40 * x)).halka(V(0.38 * x, 0.02, 0), 0.1, ko, V(90, 0, 0), 0.9)
	g.boru(V(0, 0.0, 0.38), 0.035, 0.14, ko, V(90, 0, 0)).kure(V(0, 0.0, 0.46), 0.045, ko).kutu(V(0, 0.05, 0.42), V(0.12, 0.025, 0.03), ko)
	f.parca("govde", V(0, 0.68, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.19, 0.15, 0.19), ce).halka(V(0, 0.01, 0), 0.18, Color("d8433f"), Vector3.ZERO, 0.6).koni(V(0.22, 0.03, 0), 0.05, 0.2, ce, V(0, 0, -62)).halka(V(-0.2, 0.02, 0), 0.07, ce, V(90, 0, 0), 0.8).boru(V(0, 0.13, 0), 0.1, 0.03, ce).kure(V(0, 0.17, 0), 0.04, Color("d8433f"))
	f.parca("bas", V(0, 1.2, 0), b)
	var h := Kalip.new().kure(V(0, 0, 0), V(0.3, 0.29, 0.2), mo).kure(V(0.02, 0.25, 0), V(0.09, 0.08, 0.07), mo.darkened(0.2)).kure(V(-0.13, 0.27, 0), V(0.1, 0.05, 0.05), mo.lightened(0.12), V(0, 0, 30)).kure(V(0.15, 0.27, 0), V(0.1, 0.05, 0.05), mo.lightened(0.12), V(0, 0, -30)).boru(V(0.24, 0.12, -0.02), 0.05, 0.5, Color("d85a4a"), V(0, 0, -24)).boru(V(-0.22, 0.1, -0.02), 0.03, 0.55, Color("7a5238"), V(0, 0, 20))
	for i in 5: h.kure(V((i - 2) * 0.1, 0.02 + 0.07 * (i % 2), -0.18), 0.035, Color("ffd34d"))
	f.parca("bohca", V(0, 0.8, -0.38), h)
	for q in [["L", 1.0], ["R", -1.0]]:
		f.parca("kol" + q[0], V(0.36 * q[1], 0.6, 0.08), Kalip.new().boru(V(0, -0.09, 0), 0.032, 0.2, ko).kure(V(0, -0.2, 0.01), 0.062, ce))
	_ayak(f, 0.14, 0.32, 0.085, ko, 0.22)

# ================= duruşlar =================
static func durus(f: Figur, d, z, yuru: float) -> void:
	var td: float = d.td
	var h := clampf(td / 0.45, 0.0, 1.0)
	var y := func(ad: String, r: Vector3, k := 0.3): f.par[ad].rotation = f.par[ad].rotation.lerp(r, k)
	f.rotation.x = 0.0
	f.rotation.z = 0.0
	match d.tur:
		"kandil":
			f.position.y = 0.07 * sin(d.t * 2.6)
			f.par.govde.rotation = Vector3(-0.35 * h if d.durum == "hazir" else 0.0, 0, 0.12 * sin(d.t * 1.9))
			var ac := 0.16 if d.ek.get("bag") != null else 0.0
			for q in [["kolL", 1.0], ["kolR", -1.0]]:
				f.par[q[0]].position = Vector3(0.3 * q[1] - ac * q[1] * 0.6, 0.78 + ac + 0.05 * sin(d.t * 5.0 + q[1]), 0.05 + ac * 1.6)
		"koruk":
			f.yuru_anim(d.t * 12.0, yuru)
			var g := 1.0 + 0.05 * sin(d.t * 4.0)
			if d.durum == "hazir": g = 1.0 + 0.45 * h
			elif d.durum == "ufle": g = lerpf(1.45, 0.55, clampf(td / 0.85, 0.0, 1.0))
			elif d.durum == "dinlen": g = lerpf(0.55, 1.0, clampf(td / 0.7, 0.0, 1.0))
			f.par.govde.scale = Vector3(lerpf(1.0, 1.12, g - 1.0), lerpf(1.0, 1.12, g - 1.0), g)
			f.par.bas.position.z = 0.35 * g
			y.call("bas", Vector3(-0.25 * h if d.durum == "hazir" else 0.0, 0, 0))
		"ekici":
			f.yuru_anim(d.t * 12.0, yuru)
			f.position.y = absf(sin(d.t * 6.0)) * 0.05 * yuru
			f.par.kolR.rotation.x = -2.6 * h if d.durum == "hazir" else (0.6 * maxf(0.0, 1.0 - td / 0.25) + sin(d.t * 12.0) * 0.5 * yuru)
			f.par.kolL.rotation.x = 1.4 * h if d.durum == "hazir" else -sin(d.t * 12.0) * 0.5 * yuru
			f.par.govde.rotation.x = -0.2 * h if d.durum == "hazir" else 0.0
		"asirgan":
			var ko: bool = d.durum == "kac"
			f.yuru_anim(d.t * (24.0 if ko else 18.0), 1.0 if ko else yuru)
			f.position.y = absf(sin(d.t * (12.0 if ko else 9.0))) * 0.08 * (1.0 if ko else yuru)
			if d.durum == "atil": f.position.y = 0.35 * sin(PI * clampf(td / 0.24, 0.0, 1.0))
			elif d.durum == "dal":
				f.position.y = -0.9 * clampf(td / 0.6, 0.0, 1.0)
				f.rotation.y += td * 16.0
			f.par.heybe.scale = Vector3.ONE * (1.45 if int(d.ek.get("calinan", 0)) > 0 else 1.0)
			y.call("bas", Vector3(0.3 * h if d.durum == "hazir" else 0.0, sin(d.t * 2.4) * (0.5 if ko else 0.15), 0))
			for q in ["kolL", "kolR"]: f.par[q].rotation.x = -1.7 if d.durum in ["hazir", "atil"] else (2.3 if ko else sin(d.t * 18.0) * 0.5)
			f.par.kuyruk.rotation.x = 0.4 if ko else 0.15 * sin(d.t * 5.0)
		"serap":
			var sahte: bool = d.ek.get("sahte", false)
			f.position.y = 0.08 + 0.07 * sin(d.t * 2.2)
			f.par.kirik.rotation.y = d.t * (1.4 if not sahte else -1.4)
			f.par.govde.rotation.z = 0.1 * sin(d.t * 2.9)
			f.par.bas.rotation = Vector3(-0.2 * h if d.durum == "hazir" else 0.0, 0, 0.15 * sin(d.t * 1.7))
			f.scale.x *= 1.0 - 0.9 * (clampf(td / 0.22, 0.0, 1.0) if d.durum == "kay" else 0.0)
			if sahte:  # kopya titreşir; gerçeğinin ayağında altın halka vardır
				f.scale.x *= 1.0 + 0.12 * sin(d.t * 23.0)
				f.visible = fmod(d.t, 0.9) > 0.09
		"patlangac":
			f.yuru_anim(d.t * 18.0, yuru)
			f.position.y = absf(sin(d.t * 9.0)) * 0.12 * yuru
			f.par.govde.rotation.z = sin(d.t * 9.0) * 0.16 * yuru
			var s := 1.0
			if d.durum == "hazir": s = 1.0 + 0.4 * clampf(td, 0.0, 1.0) + 0.07 * sin(td * (20.0 + td * 30.0))
			f.par.govde.scale = Vector3.ONE * s
			f.par.govde.position.y = 0.36 * s
		"sancaktar":
			f.yuru_anim(d.t * 10.0, yuru)
			f.par.kolL.rotation = Vector3(sin(d.t * 10.0) * 0.5 * yuru, 0, 0.1)
			var egim := 0.0
			if d.durum == "hazir": egim = -1.25 * h
			elif d.durum == "atil": egim = -1.45
			f.par.kolR.rotation = Vector3(lerpf(f.par.kolR.rotation.x, -0.12 + egim * -1.0 * 0.0 + sin(d.t * 2.0) * 0.05, 0.3), 0, 0)
			f.par.sancak.rotation.x = lerpf(f.par.sancak.rotation.x, 0.1 - egim, 0.25)
			f.par.sancak.rotation.y = 0.25 * sin(d.t * 1.6)
		"kancaci":
			f.yuru_anim(d.t * 9.0, yuru)
			var kr := -0.4 + sin(d.t * 9.0) * 0.3 * yuru
			if d.durum == "hazir": kr = 1.1 * h
			elif d.durum in ["firlat", "cek"]: kr = -PI / 2
			f.par.kolR.rotation.x = lerpf(f.par.kolR.rotation.x, kr, 0.4)
			f.par.kolL.rotation.x = -0.9 if d.durum in ["hazir", "firlat", "cek"] else -sin(d.t * 9.0) * 0.4 * yuru
			f.par.kanca.visible = not d.durum in ["firlat", "cek"]
			f.par.kanca.rotation.x = PI / 2 if d.durum != "hazir" else d.t * 16.0
			f.par.makara.rotation.x = d.t * (30.0 if d.durum in ["firlat", "cek"] else 0.0)
		"buzdede":
			f.yuru_anim(d.t * 5.0, yuru * 0.5)
			f.par.govde.rotation.z = 0.05 * sin(d.t * 2.5) * yuru
			var kr := -0.25
			var ba := 0.0
			if d.durum == "hazir": kr = -2.5 * h if td < 0.92 else -0.5
			elif d.durum == "sarkit_yag": kr = -2.9 * h
			elif d.durum == "sersem":
				kr = -0.6
				ba = 0.4 + 0.07 * sin(d.t * 4.0)
			f.par.kolR.rotation.x = lerpf(f.par.kolR.rotation.x, kr, 0.22)
			f.par.asa.rotation.x = -f.par.kolR.rotation.x
			f.par.kolL.rotation.x = -2.6 * h if d.durum == "sarkit_yag" else sin(d.t * 5.0) * 0.25 * yuru
			y.call("bas", Vector3(ba, 0, 0), 0.15)
		"dikenana":
			var kap := 0.0  # 1 kapalı, 0 açık
			if d.durum == "kapali": kap = clampf(td / 0.4, 0.0, 1.0) * clampf((2.6 - td) * 6.0, 0.0, 1.0)
			var ek := 0.12 * sin(d.t * 2.0) + (0.35 if d.durum == "sersem" else 0.0)
			for i in 6:
				var a := i * TAU / 6 + PI / 6
				var p: Node3D = f.par["yaprak%d" % i]
				p.rotation_order = EULER_ORDER_YXZ
				p.rotation = Vector3(lerpf(0.95 + ek, -0.42, kap), a, 0)
				p.scale = Vector3(lerpf(1.0, 1.35, kap), 1.0, 1.0)
				var k: Node3D = f.par["kok%d" % i]
				k.rotation_order = EULER_ORDER_YXZ
				k.rotation = Vector3(0.12 + 0.28 * sin(d.t * 6.0 + i * PI) * yuru, i * TAU / 6, 0)
			f.par.bas.position.y = 1.08 - 0.12 * kap
			f.par.bas.rotation.x = -0.35 * h if d.durum == "hazir" else (0.35 if d.durum == "sersem" else 0.0)
			if d.durum == "kapali": f.scale *= 1.0 + 0.03 * sin(td * 22.0)
		"topac":
			var hizli: bool = d.durum in ["don", "vakum"]
			f.par.govde.rotation.y = d.t * (30.0 if hizli else 2.2)
			f.par.bas.rotation.y = d.t * 30.0 - f.rotation.y if hizli else lerp_angle(f.par.bas.rotation.y, 0.0, 0.2)
			var dev := 0.05
			if d.durum == "sersem": dev = 0.34
			elif d.durum == "hazir": dev = 0.18 * h
			f.rotation.x = dev * sin(d.t * 5.0)
			f.rotation.z = dev * cos(d.t * 5.0)
			f.position.y = 0.06
			for q in [["kolL", 1.0], ["kolR", -1.0]]:
				f.par[q[0]].visible = not hizli
				f.par[q[0]].rotation.z = 0.3 * sin(d.t * 5.0) * q[1]
		"kazan":
			f.yuru_anim(d.t * 6.0, yuru * 0.6)
			f.par.borular.rotation.y = -float(d.ek.get("aci", 0.0)) - f.rotation.y + PI / 2 if d.durum in ["hazir", "buhar"] else lerp_angle(f.par.borular.rotation.y, 0.0, 0.1)
			f.par.govde.scale = Vector3.ONE * (1.0 + (0.06 * sin(td * 30.0) * h if d.durum in ["hazir", "buhar", "kaynar"] else 0.015 * sin(d.t * 4.0)))
			f.par.bas.position.y = 1.42 + (0.1 * absf(sin(td * 18.0)) if d.durum in ["kaynar", "buhar"] else 0.0)
			f.par.bas.rotation.z = 0.2 * sin(d.t * 5.0) if d.durum == "sersem" else 0.0
			if d.durum == "ez": f.position.y = 0.7 * sin(PI * clampf(td / 0.75, 0.0, 1.0))
		"fokur":
			f.par.bas.position.y = 1.2 + 0.03 * absf(sin(d.t * 7.0))
			f.par.bas.rotation.z = 0.07 * sin(d.t * 7.0)
			f.par.govde.rotation.z = 0.04 * sin(d.t * 2.0)
			f.par.kolR.rotation = Vector3(-0.5, 0, -0.5 - 0.35 * sin(d.t * 3.0))
			f.par.kolL.rotation = Vector3(-0.3, 0, 0.25)
