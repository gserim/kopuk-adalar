class_name GorunumOda
## Özel odaların, tehlikelerin ve ikinci canavarların 3B görüntüsü. g: gorunum, z: zindan.
## Kuralları odalar.gd ve canavar2.gd yürütür; burası yalnızca okur.

const S := 1.0 / 64.0
var g
var z
var _gocuk := {}  # göçen yol karesi -> düğüm sözlüğü
var _acilan := {}  # görüntüsü yenilenmiş gizli odalar
var _fokur := {}  # tüccar -> duruş bilgisi

static func V(x: float, y: float, c: float) -> Vector3:
	return Vector3(x, y, c)

func guncelle(dt: float) -> void:
	for t in z.tuccarlar: _tuccar(t)
	for s in z.lanetliler: _lanetli(s)
	for q in z.tabelalar: _tabela(q)
	for h in z.muhur: _gocuk_ciz(h)
	for q in z.gizliler: _gizli(q)
	if not z.koz.is_empty(): _koz(z.koz)
	if not z.tuzak_d.is_empty(): _tuzak(z.tuzak_d)
	for e in z.tehlikeler: _tehlike(e, dt)

func _isik(renk: Color, guc: float, alan: float, y: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = renk
	l.light_energy = guc
	l.omni_range = alan
	l.position.y = y
	l.distance_fade_enabled = true
	l.distance_fade_begin = 13.0
	l.distance_fade_length = 4.0
	return l

# ================= modeller =================
## gorunum._model tanımadığı adları buraya sorar.
func model(ad: String, k: Kalip) -> void:
	var te: Dictionary = g.tema
	if ad.begins_with("t_"):  # şerit tehlike: t_<tip>_<kare sayısı>
		_serit_modeli(ad.get_slice("_", 1), int(ad.get_slice("_", 2)), k)
		return
	if ad.begins_with("tabela_"):
		var r: Color = Odalar.TURLER[ad.trim_prefix("tabela_")].renk
		k.boru(V(0, 0.45, 0), 0.05, 0.95, Color("7a5238")).kaya(V(0, 0.04, 0), V(0.18, 0.1, 0.18), te.duvar_on, 2).kutu(V(0, 0.72, 0.05), V(0.56, 0.4, 0.07), Color("8a5f3e")).kutu(V(0, 0.72, 0.09), V(0.46, 0.3, 0.03), r).koni(V(0, 0.98, 0), 0.08, 0.14, r)
		for x in [-0.24, 0.24]:
			for y in [0.57, 0.87]: k.kure(V(x, y, 0.09), 0.025, Color("f0c14a"))
		return
	match ad:
		"tezgah":
			k.kutu(V(0, 0.015, 0.1), V(3.4, 0.03, 2.2), Color("8c2f4f")).kutu(V(0, 0.022, 0.1), V(3.1, 0.03, 1.9), Color("c9913f")).kutu(V(0, 0.03, 0.1), V(2.8, 0.03, 1.6), Color("3f5f8f"))
			for i in 7: k.kutu(V(-1.2 + i * 0.4, 0.045, 0.1), V(0.2, 0.012, 0.2), Color("f3dfb0") if i % 2 else Color("d85a4a"), V(0, 45, 0))
			k.kutu(V(1.15, 0.3, -0.15), V(0.9, 0.07, 0.6), Color("a5703f"))
			for x in [-0.36, 0.36]:
				for y in [-0.2, 0.2]: k.boru(V(1.15 + x, 0.14, -0.15 + y), 0.035, 0.3, Color("7a5238"))
			k.kure(V(0.95, 0.42, -0.15), V(0.1, 0.12, 0.1), Color("d8544a")).boru(V(0.95, 0.54, -0.15), 0.035, 0.07, Color("c99a62")).kure(V(1.2, 0.41, -0.25), V(0.09, 0.1, 0.09), Color("5fb0d8")).boru(V(1.2, 0.51, -0.25), 0.03, 0.07, Color("c99a62")).kristal(V(1.42, 0.45, -0.08), 0.08, 0.2, Color("b9f4ff"))
			for i in 4: k.boru(V(1.08 + (i % 2) * 0.04, 0.345 + i * 0.022, 0.02), 0.055, 0.02, Color("ffc940"))
			k.kutu(V(-1.25, 0.2, -0.3), V(0.5, 0.4, 0.42), Color("9a6a42"), V(0, 14, 0)).kutu(V(-1.25, 0.2, -0.3), V(0.53, 0.06, 0.45), Color("6f4a2c"), V(0, 14, 0)).kure(V(-1.05, 0.13, 0.25), V(0.2, 0.16, 0.18), Color("6fa05a")).kure(V(-1.05, 0.28, 0.25), V(0.07, 0.05, 0.07), Color("55804a"))
			k.boru(V(-1.55, 0.75, 0.3), 0.035, 1.5, Color("6a4a30")).kutu(V(-1.4, 1.48, 0.3), V(0.36, 0.04, 0.04), Color("6a4a30")).kure(V(-1.24, 1.28, 0.3), V(0.11, 0.14, 0.11), Color("ffd98a")).boru(V(-1.24, 1.42, 0.3), 0.07, 0.03, Color("d8544a")).boru(V(-1.24, 1.15, 0.3), 0.06, 0.03, Color("d8544a"))
		"lanet_sandik":
			var mo := Color("3a2a52"); var de := Color("8f7ab8")
			k.kutu(V(0, 0.24, 0), V(0.9, 0.48, 0.6), mo)
			for x in [-0.32, 0.32]: k.kutu(V(x, 0.24, 0), V(0.1, 0.5, 0.64), de)
			for i in 9: k.halka(V(-0.42 + i * 0.105, 0.3 + 0.05 * sin(i * 0.8), 0.33), 0.055, Color("cfd6e6"), V(90, 0, 90.0 * (i % 2)), 0.9)
			k.kure(V(0, 0.27, 0.31), V(0.13, 0.13, 0.05), Color("f7e8ff")).kure(V(0, 0.27, 0.35), V(0.05, 0.09, 0.025), Color("b0209a"))
			for x in [-1.0, 1.0]: k.kaya(V(0.36 * x, 0.02, 0.22), V(0.11, 0.09, 0.12), mo, 2).kaya(V(0.36 * x, 0.02, -0.22), V(0.11, 0.09, 0.12), mo, 3)
		"lanet_kapak":
			var mo := Color("46335f"); var de := Color("8f7ab8")
			k.ekle("silindir", V(0, 0, 0.3), V(0.3, 0.9, 0.24), mo, V(0, 0, 90))
			for x in [-0.32, 0.32]: k.ekle("silindir", V(x, 0, 0.3), V(0.325, 0.1, 0.26), de, V(0, 0, 90))
			for i in 5: k.kristal(V((i - 2) * 0.17, 0.25, 0.3), 0.05, 0.2 - absf(i - 2.0) * 0.03, Color("c98cff"), V(0, 0, (2 - i) * 13))
		"mumlar":
			for i in 6:
				var a := i * TAU / 6 + 0.3
				var p := V(cos(a) * 1.25, 0, sin(a) * 0.95)
				k.kaya(p, V(0.15, 0.06, 0.15), Color("55406f"), i).boru(p + V(0, 0.17 + 0.05 * (i % 3), 0), 0.055, 0.28 + 0.1 * (i % 3), Color("e8dcf5")).koni(p + V(0, 0.4 + 0.1 * (i % 3), 0), 0.035, 0.12, Color("c98cff"))
			k.halka(V(0, 0.02, 0), 1.0, Color("7a4fa8"), Vector3.ZERO, 0.08)
			for i in 6: k.kutu(V(cos(i * TAU / 6) * 0.98, 0.02, sin(i * TAU / 6) * 0.98), V(0.16, 0.02, 0.16), Color("9a6fd0"), V(0, 45.0 + i * 60.0, 0))
		"muhur", "muhur_yanik":
			var r: Color = te.duvar_on2 if ad == "muhur" else Color("ffb04a")
			k.boru(V(0, 0.03, 0), 0.6, 0.06, te.duvar_on).boru(V(0, 0.065, 0), 0.5, 0.03, (te.duvar_on2 as Color).darkened(0.3)).halka(V(0, 0.085, 0), 0.4, r, Vector3.ZERO, 0.25)
			for i in 4: k.kutu(V(cos(i * PI / 2) * 0.2, 0.09, sin(i * PI / 2) * 0.2), V(0.22, 0.02, 0.07), r, V(0, -i * 90 + 25, 0))
			k.boru(V(0, 0.09, 0), 0.08, 0.03, r)
		"kafes":
			for i in 10:
				var a := i * TAU / 10
				k.boru(V(cos(a) * 0.68, 0.48, sin(a) * 0.52), 0.03, 0.96, Color("5b6478"))
			for y in [0.06, 0.94]:
				for i in 20: k.kure(V(cos(i * TAU / 20) * 0.68, y, sin(i * TAU / 20) * 0.52), 0.055, Color("4a5162"))
			k.kure(V(0, 0.5, 0.55), V(0.13, 0.14, 0.06), Color("f0c14a")).kutu(V(0, 0.48, 0.61), V(0.03, 0.08, 0.02), Figur.GOZ)
		"gocuk":
			for i in 9: k.kaya(V(cos(i * 2.4) * 0.12 * sqrt(i) * 1.1, 0.16 + 0.1 * (i % 3) + (0.3 if i < 3 else 0.0), sin(i * 2.4) * 0.12 * sqrt(i) * 1.1), Vector3.ONE * (0.34 - i * 0.015), (te.duvar_on as Color) if i % 2 else (te.duvar_on2 as Color), i)
			k.kutu(V(0.1, 0.62, 0.1), V(0.95, 0.1, 0.12), Color("7a5238"), V(12, 24, 17)).kutu(V(-0.1, 0.5, 0.2), V(0.8, 0.09, 0.11), Color("6a4a30"), V(-8, -38, -14))
		"catlak":
			var ko := (te.duvar_on2 as Color).darkened(0.72)
			for q in [[-0.1, 0.2, 0.62, 18], [0.06, 0.62, 0.5, -26], [-0.08, 0.98, 0.4, 32], [0.33, 0.42, 0.5, 58], [0.62, 0.62, 0.34, 20], [-0.4, 0.5, 0.52, -62], [-0.72, 0.72, 0.38, -20], [0.3, 0.9, 0.4, -58], [-0.36, 0.16, 0.36, 70], [0.5, 0.14, 0.4, -72]]:
				k.kutu(V(q[0], q[1], 0), V(0.075, q[2], 0.05), ko, V(0, 0, q[3])).kutu(V(q[0], q[1], 0.02), V(0.026, q[2] * 0.86, 0.045), Color("ffd98a"), V(0, 0, q[3]))
		"catlak_moloz":
			for i in 11: k.kaya(V(-0.95 + i * 0.19, 0.03, 0.16 + 0.14 * sin(i * 2.7)), Vector3.ONE * (0.07 + 0.05 * (i % 3)), te.duvar_on if i % 2 else te.duvar_on2, i)
		"koz_buz":  # Ayaz: taş ocakta son köz
			for i in 9: k.kaya(V(cos(i * TAU / 9) * 0.5, 0.12, sin(i * TAU / 9) * 0.5), V(0.21, 0.19, 0.21), Color("6b7390") if i % 2 else Color("868fae"), i)
			k.boru(V(0, 0.08, 0), 0.42, 0.14, Color("3a2a35")).kaya(V(0, 0.42, 0), V(0.3, 0.34, 0.3), Color("ff7a2b"), 2).kaya(V(0.05, 0.5, 0.1), V(0.2, 0.24, 0.2), Color("ffc24a"), 4)
			for i in 5: k.koni(V(cos(i * 1.257) * 0.24, 0.34, sin(i * 1.257) * 0.24), 0.1, 0.4, Color("ff9a3b"), V(sin(i * 1.257) * 14, 0, -cos(i * 1.257) * 14))
		"koz_orman":  # Eğrelti: yaprak yuvada ışıyan tohum
			for i in 8:
				var a := i * TAU / 8
				for j in 3: k.kure(V(cos(a) * (0.28 + j * 0.15), 0.08 + j * 0.1, sin(a) * (0.28 + j * 0.15)), V(0.17, 0.045, 0.12), Color("4f9a3c") if (i + j) % 2 else Color("7cc05a"), V(0, -rad_to_deg(a), 34))
			k.kure(V(0, 0.5, 0), V(0.29, 0.38, 0.29), Color("ffe58a")).kure(V(0, 0.42, 0), V(0.32, 0.26, 0.32), Color("c98b3a")).koni(V(0, 0.95, 0), 0.07, 0.24, Color("c98b3a")).kure(V(0.14, 1.03, 0), V(0.14, 0.03, 0.08), Color("8fdc5a"), V(0, 0, 28)).kure(V(-0.13, 1.0, 0), V(0.13, 0.03, 0.08), Color("6cb84a"), V(0, 0, -28))
			for i in 6: k.kure(V(cos(i * 1.047) * 0.27, 0.6 + 0.08 * sin(i * 2.0), sin(i * 1.047) * 0.27), 0.05, Color("fffbd8"))
		"koz_col":  # Kızıltoprak: taş yalaklı pınar
			k.boru(V(0, 0.12, 0), 0.6, 0.24, Color("b98a68")).boru(V(0, 0.235, 0), 0.5, 0.03, Color("5fd0f5")).halka(V(0, 0.24, 0), 0.55, Color("d9b48c"), Vector3.ZERO, 0.9).boru(V(0, 0.45, 0), 0.13, 0.5, Color("c99a78")).boru(V(0, 0.7, 0), 0.3, 0.07, Color("d9b48c")).boru(V(0, 0.735, 0), 0.24, 0.03, Color("8fe4fb")).kure(V(0, 0.84, 0), V(0.1, 0.15, 0.1), Color("c9f6ff"))
			for i in 8: k.kutu(V(cos(i * TAU / 8) * 0.61, 0.12, sin(i * TAU / 8) * 0.61), V(0.1, 0.1, 0.1), Color("3fa7c0"), V(45, -i * 45, 0))
			for i in 4: k.kure(V(cos(i * PI / 2 + 0.4) * 0.3, 0.5, sin(i * PI / 2 + 0.4) * 0.3), V(0.035, 0.2, 0.035), Color("9fe8fb"))
		"koz_kale":  # Demirkale: tutsak fısıltı çanı
			k.boru(V(0, 0.1, 0), 0.52, 0.2, Color("8f8d92")).boru(V(0, 0.24, 0), 0.42, 0.1, Color("a9a7aa"))
			for i in 3:
				var a := i * TAU / 3
				k.boru(V(cos(a) * 0.36, 0.7, sin(a) * 0.36), 0.04, 1.0, Color("7a5238"), V(-sin(a) * 16, 0, cos(a) * 16))
			k.kure(V(0, 1.2, 0), 0.09, Color("f0c14a")).ekle("etek", V(0, 0.72, 0), V(0.32, 0.5, 0.32), Color("ffe08a")).kure(V(0, 0.96, 0), V(0.16, 0.11, 0.16), Color("ffe08a")).halka(V(0, 0.49, 0), 0.3, Color("c9913f"), Vector3.ZERO, 0.9).kure(V(0, 0.44, 0), 0.08, Color("fff8d8"))
			for i in 5: k.kutu(V(cos(i * 1.257) * 0.29, 0.62, sin(i * 1.257) * 0.29), V(0.05, 0.16, 0.03), Color("7a3fa0"), V(0, -i * 72 + 90, 0))
		"m_dus_buz":
			k.kristal(V(0, 0, 0), 0.17, 0.75, Color("a9dcf4"), V(180, 0, 0)).kristal(V(0.1, 0.12, 0), 0.09, 0.4, Color("d6f5ff"), V(180, 0, 12))
		"m_kok":
			k.koni(V(0, 0, 0), 0.14, 0.5, Color("6a3f2c")).koni(V(0.12, 0.02, 0), 0.05, 0.2, Color("f0e4a0"), V(0, 0, -50))
		"m_yaprak":
			k.kure(V(0, 0, 0), V(0.1, 0.03, 0.2), Color("ff6aa0")).kure(V(0, 0.01, 0.05), V(0.05, 0.03, 0.12), Color("ffd0e2"))
		"m_damla":
			k.kure(V(0, 0, 0), 0.14, Color("ff9a5a")).koni(V(0, 0.17, 0), 0.1, 0.2, Color("ffc08a")).kure(V(0.04, 0.03, 0.09), 0.045, Color("fff0d8"))
		"m_tohum":
			k.kure(V(0, 0, 0), V(0.11, 0.14, 0.11), Color("8a4a9a")).koni(V(0, 0.15, 0), 0.04, 0.12, Color("6cb84a"))
			for i in 5: k.koni(V(cos(i * 1.257) * 0.12, 0, sin(i * 1.257) * 0.12), 0.025, 0.09, Color("f0e4a0"), V(sin(i * 1.257) * 90, 0, -cos(i * 1.257) * 90))
		"dikenlik":  # yarıçapı 1 olan dikenli çalı
			for i in 11:
				var a := i * 2.4
				var u := sqrt((i + 0.5) / 11.0) * 0.82
				k.halka(V(cos(a) * u, 0.05, sin(a) * u), 0.2, Color("4a6f35") if i % 2 else Color("6a4a3a"), V(68, i * 47, 0), 0.8)
				for j in 3: k.koni(V(cos(a) * u + cos(j * 2.1) * 0.13, 0.2, sin(a) * u + sin(j * 2.1) * 0.13), 0.035, 0.26, Color("e88aa8") if j == 0 else Color("f0e4a0"), V(cos(j * 2.1) * 22, 0, sin(j * 2.1) * 22))
		"fitil":
			k.kure(V(0, 0.2, 0), 0.17, Color("ff8a3b")).kure(V(0, 0.24, 0.03), 0.11, Color("ffe36b"))
			for i in 6: k.koni(V(cos(i * 1.047) * 0.19, 0.18, sin(i * 1.047) * 0.19), 0.03, 0.14, Color("7fae4a"), V(sin(i * 1.047) * 80, 0, -cos(i * 1.047) * 80))
		"zincir_halka":
			k.halka(V(0, 0, 0), 0.07, Color("b9c2d4"), V(0, 0, 90), 0.9)
		"top_kaya":
			k.kaya(V(0, 0, 0), Vector3.ONE * 0.66, Color("b9714a"), 1)
			for i in 6: k.kaya(V(cos(i * 1.047) * 0.45, sin(i * 2.1) * 0.35, sin(i * 1.047) * 0.45), Vector3.ONE * 0.26, Color("8f4c33") if i % 2 else Color("cf9462"), i)
		"top_testere":
			k.boru(V(0, 0, 0), 0.46, 0.07, Color("b9c2d4"), V(0, 0, 90)).boru(V(0, 0, 0), 0.16, 0.13, Color("a8323c"), V(0, 0, 90))
			for i in 12: k.koni(V(0, cos(i * TAU / 12) * 0.52, sin(i * TAU / 12) * 0.52), 0.09, 0.2, Color("e4ecf6"), V(i * 30 + 14, 0, 0))

func _serit_modeli(tip: String, n: int, k: Kalip) -> void:
	for i in n * 2:
		var c := i * 0.5 + 0.25
		var f := fposmod(sin(i * 91.7) * 437.5, 1.0)
		match tip:
			"buz":
				for x in [-0.28, 0.12]: k.kristal(V(x + f * 0.16, 0.36, c + f * 0.16), 0.13 + f * 0.04, 0.8 + f * 0.35, Color("9bdcf6") if i % 2 else Color("d6f5ff"), V(f * 24 - 12, 0, x * 40))
			"kok":
				k.halka(V((f - 0.5) * 0.3, 0.12, c), 0.27, Color("6a4a30") if i % 2 else Color("5a7a35"), V(80, 90 + f * 40, 0), 0.9).koni(V(0.2 - f * 0.4, 0.42, c), 0.06, 0.34, Color("f0e4a0"), V(f * 40 - 20, 0, 20 - f * 40))
			"alev":
				k.koni(V((f - 0.5) * 0.3, 0.42, c), 0.27, 0.95 + f * 0.35, Color("ff7a1f")).koni(V((0.5 - f) * 0.3, 0.3, c + 0.12), 0.17, 0.66, Color("ffb03b")).koni(V(0, 0.2, c), 0.12, 0.42, Color("ffe98a"))
			"isi":
				k.kutu(V(0, 0.42, c), V(0.24, 0.1, 0.5), Color("fff6d8")).kutu(V(0, 0.42, c), V(0.4, 0.05, 0.5), Color("ffb35a"))

# ================= oda nesneleri =================
func _tuccar(t: Dictionary) -> void:
	var n: Node3D = g._dugum(t, func():
		var a := Node3D.new()
		a.add_child(g._nesne("tezgah", false))
		a.add_child(Figur.yap("fokur"))
		var l := _isik(Color("ffcf8a"), 1.7, 4.6, 1.5)
		l.position.x = -1.2
		a.add_child(l)
		for i in 3: a.add_child(g._yassi("kure", Color(1, 1, 1, 0.35)))
		return a)
	n.position = g.yer(t.poz)
	var f: Figur = n.get_child(1)
	f.position = Vector3(0, 0, -0.35)
	var o = z.ben()
	var y: Vector2 = o.poz - t.poz
	f.rotation.y = lerp_angle(f.rotation.y, clampf(g._yon(y), -1.0, 1.0) if y.length() < 420.0 and y.y > -40.0 else 0.0, 0.1)
	Figur2.durus(f, {"tur": "fokur", "td": 0.0, "t": z.t}, z, 0.0)
	for i in 3:  # demliğinden tüten buhar
		var q := fmod(z.t * 0.5 + i / 3.0, 1.0)
		var s: MeshInstance3D = n.get_child(3 + i)
		s.position = Vector3(0.25 + 0.1 * sin(q * 7.0 + i), 1.35 + q * 0.7, -0.35)
		s.scale = Vector3.ONE * (0.04 + q * 0.12)
		s.material_override.albedo_color.a = 0.4 * (1.0 - q)

func _lanetli(s: Dictionary) -> void:
	var n: Node3D = g._dugum(s, func():
		var a := Node3D.new()
		a.add_child(g._nesne("mumlar", false))
		var b: Node3D = g._nesne("lanet_sandik")
		a.add_child(b)
		var k: Node3D = g._nesne("lanet_kapak")
		k.position = Vector3(0, 0.48, -0.3)
		b.add_child(k)
		a.add_child(_isik(Color("a45cff"), 2.0, 4.6, 1.0))
		for i in 3: a.add_child(g._yassi("halka", Color("b98cff")))
		return a)
	n.position = g.yer(s.poz)
	var sus: bool = s.durum != 2
	n.get_child(1).position.x = 0.025 * sin(z.t * 31.0) * (1.0 if sus and fmod(z.t, 2.6) < 0.5 else 0.0)
	n.get_child(1).get_child(0).rotation.x = -1.8 * s.acik - (0.1 * absf(sin(z.t * 19.0)) if sus and fmod(z.t, 2.6) < 0.5 else 0.0)
	n.get_child(2).light_energy = (1.8 + 0.5 * sin(z.t * 3.0)) if sus else 0.7
	for i in 3:
		var q := fmod(z.t * 0.35 + i / 3.0, 1.0)
		var h: MeshInstance3D = n.get_child(3 + i)
		h.visible = sus
		h.position.y = q * 1.3 + 0.05
		h.scale = Vector3.ONE * (0.75 - q * 0.45)
		h.material_override.albedo_color.a = 0.3 * (1.0 - q)

func _tabela(q: Dictionary) -> void:
	var n: Node3D = g._dugum(q, func():
		var a := Node3D.new()
		a.add_child(g._nesne("tabela_" + q.tur))
		a.add_child(_isik(Odalar.TURLER[q.tur].renk, 1.0, 2.6, 1.3))
		return a)
	n.position = g.yer(q.poz)
	var b: Node3D = n.get_child(0)
	b.rotation.x = lerpf(b.rotation.x, -1.35 if q.durum == 2 else -0.12, 0.12)  # göçen yolun tabelası devrilir
	n.get_child(1).visible = q.durum != 2

func _gocuk_ciz(h: Vector2i) -> void:
	if not _gocuk.has(h):
		_gocuk[h] = {"t": z.t}
	var n: Node3D = g._dugum(_gocuk[h], func(): return g._nesne("gocuk"))
	var d: float = clampf((z.t - _gocuk[h].t) / 0.3, 0.0, 1.0)
	n.position = Vector3(h.x + 0.5, 2.0 * (1.0 - d * d), h.y + 0.5)
	n.rotation.y = h.x * 1.7 + h.y * 2.9

func _gizli(q: Dictionary) -> void:
	if q.acik:
		if not _acilan.has(q.no):
			_acilan[q.no] = true
			_gizli_ac(q)
		return
	var n: Node3D = g._dugum(q, func():
		var a := Node3D.new()
		a.add_child(g._nesne("catlak", false))
		a.add_child(g._nesne("catlak_moloz"))
		a.add_child(_isik(Color("ffce7a"), 1.1, 2.4, 0.6))
		return a)
	var on: Vector2 = -q.yon
	n.position = g.yer(q.poz + on * 32.0) + Vector3(on.x, 0, on.y) * (0.24 if g.tema.tip != "kale" else 0.13)
	n.rotation.y = g._yon(on)
	n.get_child(0).position.x = 0.05 * sin(z.t * 60.0) * q.parla
	n.get_child(0).scale = Vector3.ONE * (1.0 + 0.16 * (3 - int(q.can)))
	n.get_child(2).light_energy = 0.8 + 0.4 * sin(z.t * 2.4) + 2.0 * q.parla

## Duvar yıkılınca o bölgenin zemin parçalarını yeniden kurar, üstündeki dekoru yeniler.
func _gizli_ac(q: Dictionary) -> void:
	var alan := Rect2i(z.u.gizli[int(q.no)].hucreler[0], Vector2i.ONE)
	for h in z.u.gizli[int(q.no)].hucreler:
		alan = alan.expand(h).expand(h + Vector2i.ONE)
	alan = alan.grow(3)
	var ilk := Vector2i(maxi(0, alan.position.x), maxi(0, alan.position.y)) / 9 * 9  # parseller 9 karelik
	var tam := Rect2i(ilk, (alan.end + Vector2i(8, 8)) / 9 * 9 - ilk)
	for c in g.get_children():
		if c.has_meta("parsel") and tam.has_point(c.get_meta("parsel")):
			c.queue_free()
	for c in g.get_children():  # eski dekorun bu bölgedeki parçalarını sakla
		if c is MultiMeshInstance3D and not c in [g._tanecik, g._izler, g._dikenler] and not c.multimesh.use_colors:
			for i in c.multimesh.instance_count:
				var tr: Transform3D = c.multimesh.get_instance_transform(i)
				var h := Vector2i(floori(tr.origin.x), floori(tr.origin.z))
				if tam.has_point(h) and not z.u.sus.any(func(s): return s.hucre == h):
					c.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -40, 0)))
	var eski: Dictionary = g._dekor
	var mesale: Array = g._mesaleler
	var diken: Array = g._diken_yer
	var dikenler = g._dikenler
	var sus: Array = z.u.sus
	g._dekor = {}
	g._mesaleler = []
	g._diken_yer = []
	z.u.sus = []
	g._zemin_kur(tam)
	g._diken_yer = []  # dikenli ızgaralar yerinde duruyor
	g._dekor_kur()
	z.u.sus = sus
	g._dekor = eski
	g._mesaleler = mesale
	g._diken_yer = diken
	g._dikenler = dikenler

func _koz(k: Dictionary) -> void:
	var renk: Color = g.tema.kaynak_isik
	var n: Node3D = g._dugum(k, func():
		var a := Node3D.new()
		a.add_child(g._nesne({"buz": "koz_buz", "orman": "koz_orman", "col": "koz_col", "kale": "koz_kale"}[g.tema.tip]))
		a.add_child(_isik(renk, 1.2, 5.5, 2.0))
		a.add_child(g._yassi("halka", renk))
		a.add_child(g._yassi("disk", Color(renk, 0.1)))
		a.add_child(g._yassi("kure", Color(renk, 0.12)))
		return a)
	var oran: float = k.can / k.maxcan
	n.position = g.yer(k.poz)
	var b: MeshInstance3D = n.get_child(0)
	b.scale = Vector3.ONE * (1.0 + 0.03 * sin(z.t * 4.0) + 0.08 * k.parla) if k.durum != 2 else Vector3(1, 0.6, 1)
	b.position.x = 0.05 * sin(z.t * 70.0) * k.parla
	n.get_child(1).light_energy = 0.0 if k.durum == 2 else (0.4 + 1.1 * oran) * (1.0 + 0.12 * sin(z.t * 9.0))
	n.get_child(2).visible = k.durum == 0
	n.get_child(3).visible = k.durum == 0
	n.get_child(4).visible = k.durum == 0
	n.get_child(2).position.y = 0.05
	n.get_child(2).scale = Vector3.ONE * (1.35 + 0.05 * sin(z.t * 3.0))
	n.get_child(2).material_override.albedo_color = Color(1.0, 0.3, 0.25, 0.9).lerp(Color(renk, 0.9), oran)
	n.get_child(3).position.y = 0.03
	n.get_child(3).scale = Vector3(1.35, 1, 1.35)
	n.get_child(4).position.y = 0.5
	n.get_child(4).scale = Vector3.ONE * (0.95 + 0.1 * k.parla)
	n.get_child(4).material_override.albedo_color.a = 0.08 + 0.35 * k.parla

func _tuzak(q: Dictionary) -> void:
	for h in q.muhurler:
		var n: Node3D = g._dugum(h, func():
			var a := Node3D.new()
			a.add_child(g._nesne("muhur"))
			a.add_child(g._nesne("muhur_yanik"))
			a.add_child(g._yassi("sutun", Color(1.0, 0.7, 0.3, 0.3)))
			return a)
		n.position = g.yer(h.poz)
		n.get_child(0).visible = not h.yandi
		n.get_child(1).visible = h.yandi
		var s: MeshInstance3D = n.get_child(2)
		s.visible = q.durum == 0
		s.scale = Vector3(0.5, 3.0, 0.5) if not h.yandi else Vector3(0.36, 0.8, 0.36)
		s.position.y = s.scale.y * 0.5
		s.material_override.albedo_color = Color(1.0, 0.62, 0.25, 0.14 + 0.06 * sin(z.t * 5.0)) if not h.yandi else Color(1.0, 0.85, 0.4, 0.3)
	if q.durum == 1:
		return
	var n2: Node3D = g._dugum(q, func():  # mühürlü sandık
		var a: Node3D = g._nesne("sandik")
		var k: Node3D = g._nesne("sandik_kapak")
		k.position = Vector3(0, 0.41, -0.26)
		a.add_child(k)
		a.add_child(g._nesne("kafes"))
		return a)
	n2.position = g.yer(q.poz)

# ================= tehlikeler =================
func _tehlike(e: Dictionary, dt: float) -> void:
	var n: Node3D = g._dugum(e, func():
		var a := Node3D.new()
		a.add_child(g._yassi("serit", Color(1.0, 0.25, 0.2, 0.2)))
		a.add_child(g._yassi("serit", Color(1.0, 0.25, 0.2, 0.3)))
		var m: MeshInstance3D
		if e.tip == "top":
			m = g._nesne("top_" + e.model)
		else:
			m = g._nesne("t_%s_%d" % [e.model, maxi(1, roundi(e.uz / 64.0))], not e.model in ["alev", "isi"])
			if e.model == "buz":
				m.material_override = g._kristal_malz()
			elif e.model in ["alev", "isi"]:
				m.material_override = g._alev_malz()
		a.add_child(m)
		return a)
	n.position = g.yer(e.poz)
	n.rotation.y = g._yon(e.yon)
	var uz: float = e.uz * S
	var gen: float = e.gen * 2.0 * S
	var uyari: bool = e.t < e.uyari
	var q: float = clampf(e.t / maxf(0.01, e.uyari), 0.0, 1.0)
	var a0: MeshInstance3D = n.get_child(0)
	var a1: MeshInstance3D = n.get_child(1)
	a0.scale = Vector3(gen, 1, uz)
	a0.position = Vector3(0, 0.03, uz / 2)
	a0.material_override.albedo_color.a = 0.2 if uyari else 0.1
	a1.visible = uyari
	a1.scale = Vector3(gen, 1, maxf(0.01, uz * q))
	a1.position = Vector3(0, 0.04, uz * q / 2)
	a1.material_override.albedo_color.a = 0.22 + 0.2 * q + (0.15 if q > 0.8 and fmod(e.t, 0.1) < 0.05 else 0.0)
	var m: MeshInstance3D = n.get_child(2)
	if e.tip == "top":
		m.position = Vector3(0, e.gen * S * 0.9, clampf((e.t - e.uyari) * e.hiz * S, 0.0, uz))
		m.visible = true
		m.scale = Vector3.ONE * clampf(e.t / 0.3, 0.05, 1.0)
		m.rotation.x += dt * (4.0 if uyari else 14.0)
	else:
		m.visible = not uyari
		var b: float = clampf((e.t - e.uyari) / e.sure, 0.0, 1.0)
		m.scale = Vector3(gen, sin(PI * minf(1.0, b * 0.75 + 0.2)) * (1.0 + (0.1 * sin(z.t * 40.0) if e.model == "alev" else 0.0)), uz / maxi(1, roundi(uz)))

# ================= yer etkileri =================
func etki(e: Dictionary) -> bool:
	var q: float = clampf(e.t / e.sure, 0.0, 1.0)
	match e.tur:
		"tohum":
			var r: float = e.r * S
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				h.add_child(g._yassi("halka", Color(1.0, 0.3, 0.22, 0.8)))
				h.add_child(g._yassi("disk", Color(1.0, 0.25, 0.2, 0.25)))
				h.add_child(g._nesne("m_tohum"))
				return h)
			n.position = g.yer(e.poz, 0.04)
			n.get_child(0).scale = Vector3(r, r * 0.4, r)
			n.get_child(1).scale = Vector3(r * q + 0.01, 1, r * q + 0.01)
			var b0: Vector3 = g.yer(e.bas, 0.7) - n.position
			n.get_child(2).position = b0.lerp(Vector3.ZERO, q) + Vector3(0, sin(PI * q) * 2.0, 0)
			n.get_child(2).rotation = Vector3(z.t * 9.0, z.t * 4.0, 0)
		"dikenlik":
			var r: float = e.r * S
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				h.add_child(g._yassi("disk", Color(0.75, 0.2, 0.35, 0.28)))
				h.add_child(g._nesne("dikenlik"))
				return h)
			var a: float = clampf(e.t * 5.0, 0.0, 1.0) * clampf((e.sure - e.t) * 2.0, 0.01, 1.0)
			n.position = g.yer(e.poz, 0.03)
			n.rotation.y = e.poz.x
			n.get_child(0).scale = Vector3(r, 1, r)
			n.get_child(1).scale = Vector3(r, maxf(0.02, a * (1.0 + 0.05 * sin(z.t * 6.0))), r)
		"fitil":
			var r: float = e.r * S
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				h.add_child(g._yassi("halka", Color(1.0, 0.3, 0.22, 0.9)))
				h.add_child(g._yassi("disk", Color(1.0, 0.4, 0.2, 0.3)))
				h.add_child(g._nesne("fitil", false))
				return h)
			n.position = g.yer(e.poz, 0.04)
			n.get_child(0).scale = Vector3(r, r * 0.4, r)
			n.get_child(1).scale = Vector3(r * q + 0.01, 1, r * q + 0.01)
			n.get_child(2).scale = Vector3.ONE * (0.9 + 0.5 * q + 0.15 * sin(e.t * 40.0))
		_: return false
	return true

# ================= canavarlar =================
const TURLER := ["kandil", "koruk", "ekici", "asirgan", "serap", "patlangac", "sancaktar", "kancaci", "buzdede", "dikenana", "topac", "kazan"]

func _ek(f: Figur, ad: String) -> Dictionary:
	if not f.has_meta(ad):
		f.set_meta(ad, {"_n": null})
	return f.get_meta(ad)

func canavar(d, f: Figur, yuru: float) -> bool:
	if not d.tur in TURLER:
		return false
	Figur2.durus(f, d, z, yuru)
	match d.tur:
		"kandil":
			var bag = d.ek.get("bag")
			if bag != null and bag.can > 0.0:
				var n: Node3D = g._dugum(_ek(f, "hat"), func():
					var h := Node3D.new()
					for i in 9: h.add_child(g._yassi("kure", Color(0.55, 1.0, 0.85, 0.85)))
					h.add_child(g._yassi("halka", Color(0.55, 1.0, 0.85, 0.8)))
					return h)
				var a: Vector3 = g.yer(d.poz, 0.9)
				var b: Vector3 = g.yer(bag.poz, 0.5)
				for i in 9:
					var q := fmod(i / 9.0 + z.t * 0.7, 1.0)
					n.get_child(i).position = a.lerp(b, q) + Vector3(0, sin(PI * q) * 0.4, 0)
					n.get_child(i).scale = Vector3.ONE * (0.05 + 0.05 * sin(PI * q))
				n.get_child(9).position = g.yer(bag.poz, 0.06)
				n.get_child(9).scale = Vector3.ONE * (bag.r * S * 1.6 + 0.06 * sin(z.t * 7.0))
		"sancaktar":
			var n: Node3D = g._dugum(_ek(f, "alan"), func():
				var h := Node3D.new()
				h.add_child(g._yassi("halka", Color(1.0, 0.82, 0.4, 0.3)))
				h.add_child(g._yassi("disk", Color(1.0, 0.8, 0.35, 0.07)))
				return h)
			var r: float = Canavar2.SANCAK_R * S
			n.visible = d.sersem <= 0.0 and d.durum != "dogus"
			n.position = g.yer(d.poz, 0.04)
			n.get_child(0).scale = Vector3(r, r * 0.25, r)
			n.get_child(1).scale = Vector3(r, 1, r)
		"serap":
			if not d.ek.get("sahte", false) and d.durum != "kay":
				var n: Node3D = g._dugum(_ek(f, "halka"), func(): return g._yassi("halka", Color(1.0, 0.8, 0.3, 0.9)))
				n.position = g.yer(d.poz, 0.05)
				n.scale = Vector3.ONE * (0.4 + 0.05 * sin(z.t * 6.0))
		"kancaci":
			if d.durum in ["firlat", "cek"]:
				var n: Node3D = g._dugum(_ek(f, "zincir"), func():
					var h := Node3D.new()
					var m := MeshInstance3D.new()
					m.mesh = Figur2.kanca().bitir()
					m.material_override = Kalip.malzeme()
					h.add_child(m)
					for i in 24: h.add_child(g._nesne("zincir_halka", false))
					return h)
				var uz: float = d.ek.uz * S
				n.position = g.yer(d.poz, 0.5)
				n.rotation.y = g._yon(d.hedef)
				n.get_child(0).position = Vector3(0, 0, uz)
				n.get_child(0).scale = Vector3.ONE * 1.4
				for i in 24:
					var h: Node3D = n.get_child(1 + i)
					h.visible = (i + 1) * 0.28 < uz
					h.position = Vector3(0, 0, uz - i * 0.28)
					h.rotation.z = (i % 2) * PI / 2
		"kazan":
			if d.durum in ["hazir", "buhar"]:
				var n: Node3D = g._dugum(_ek(f, "kollar"), func():
					var h := Node3D.new()
					for i in 4:
						var k := Node3D.new()
						k.rotation.y = i * PI / 2
						k.add_child(g._yassi("serit", Color(1.0, 0.25, 0.2, 0.35)))
						for j in 9: k.add_child(g._yassi("kure", Color(1, 1, 1, 0.5)))
						h.add_child(k)
					return h)
				n.position = g.yer(d.poz, 0.04)
				n.rotation.y = g._yon(Vector2.from_angle(d.ek.aci))
				var acik: bool = d.durum == "buhar"
				for k in n.get_children():
					k.get_child(0).scale = Vector3(0.88 if acik else 0.25, 1, 5.2)
					k.get_child(0).position.z = 2.7
					k.get_child(0).material_override.albedo_color.a = 0.22 if acik else 0.25 + 0.3 * clampf(d.td / 0.9, 0.0, 1.0)
					for j in 9:
						var b: MeshInstance3D = k.get_child(1 + j)
						b.visible = acik
						var q := fmod(j / 9.0 + z.t * 1.5, 1.0)
						b.position = Vector3(0.12 * sin(j * 5.0), 0.12 + 0.22 * q, 0.8 + q * 4.4)
						b.scale = Vector3.ONE * (0.12 + 0.3 * q)
						b.material_override.albedo_color.a = 0.6 * (1.0 - q * 0.8) * clampf(d.td * 4.0, 0.0, 1.0)
	return true
