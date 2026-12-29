class_name HudOda
## Özel odaların göstergeleri ve pencereleri. h: hud.gd, z: zindan. Kurallar odalar.gd içinde.

const K := Color("05071a")

## Oda türü simgesi: harita ve yol ayrımı tabelası kullanır.
static func ikon(k: CanvasItem, tur: String, m: Vector2, r: float) -> void:
	var s := func(d: Array, c: Color):
		var n := PackedVector2Array()
		for i in range(0, d.size(), 2): n.append(m + Vector2(d[i], d[i + 1]) * r)
		Cizim.sekil(k, n, c, maxf(1.2, r * 0.12))
	match tur:
		"tuccar": Ikon.ciz(k, "para", m, r)
		"savunma": Ikon.ciz(k, "kalkan", m, r * 1.1)
		"lanet":
			s.call([-0.75, -0.05, -0.6, -0.55, 0.6, -0.55, 0.75, -0.05, 0.75, 0.65, -0.75, 0.65], Color("5a3a86"))
			s.call([-0.45, 0.1, 0, -0.22, 0.45, 0.1, 0, 0.42], Color("f7e8ff"))
			k.draw_circle(m + Vector2(0, 0.1) * r, r * 0.17, Color("b0209a"), true, -1, true)
		"tuzak":
			for x in [-0.55, 0.0, 0.55]: s.call([x - 0.26, 0.6, x, -0.7 if x == 0.0 else -0.4, x + 0.26, 0.6], Color("ffd9b0"))
			s.call([-0.9, 0.55, 0.9, 0.55, 0.9, 0.78, -0.9, 0.78], Color("ff8a3b"))
		"araboss":
			s.call([-0.75, 0.5, -0.8, -0.45, -0.38, 0.0, 0.0, -0.7, 0.38, 0.0, 0.8, -0.45, 0.75, 0.5], Color("ff8a7a"))
			for x in [-0.4, 0.0, 0.4]: k.draw_circle(m + Vector2(x, 0.27) * r, r * 0.1, K, true, -1, true)
		"gizli":
			s.call([-0.6, -0.6, 0.6, -0.6, 0.6, 0.6, -0.6, 0.6], Color("ffc4e6"))
			k.draw_polyline(PackedVector2Array([m + Vector2(-0.1, -0.6) * r, m + Vector2(0.12, -0.2) * r, m + Vector2(-0.15, 0.1) * r, m + Vector2(0.1, 0.6) * r]), K, maxf(1.5, r * 0.16), true)
		"hazine":
			s.call([-0.7, -0.1, -0.55, -0.55, 0.55, -0.55, 0.7, -0.1, 0.7, 0.6, -0.7, 0.6], Color("a8693f"))
			s.call([-0.14, -0.2, 0.14, -0.2, 0.14, 0.18, -0.14, 0.18], Color("fff0c0"))
		"boss":
			s.call([-0.85, -0.75, -0.42, -0.35, 0.42, -0.35, 0.85, -0.75, 0.62, 0.2, 0.0, 0.8, -0.62, 0.2], Color("f0d6ff"))
			for x in [-0.27, 0.27]: k.draw_circle(m + Vector2(x, 0.03) * r, r * 0.13, K, true, -1, true)

static func oda_rengi(r, c: Color) -> Color:
	return Odalar.TURLER[r.tur].renk if Odalar.TURLER.has(r.tur) else c

## Gizli oda duvarı yıkılmadan haritada hiç görünmez.
static func gorunur(z, r) -> bool:
	return r.tur != "gizli" or z.gizliler.any(func(q): return q.oda == r.id and q.acik)

## Yol ayrımında seçilmeyen ve göçen oda.
static func gocen(z, r) -> bool:
	return z.tabelalar.any(func(q): return q.oda == r.id and q.durum == 2)

static func _isaret(h: Control, m: Vector2, tur: String, r: float) -> void:
	h.draw_circle(m, r + 4, K, true, -1, true)
	h.draw_circle(m, r + 1, Odalar.TURLER[tur].renk, true, -1, true)
	h.draw_circle(m, r - 3, (Odalar.TURLER[tur].renk as Color).darkened(0.62), true, -1, true)
	ikon(h, tur, m, r * 0.62)

## Sahnedeki nesnelerin üstündeki yazı ve simgeler.
static func sahne(h: Control) -> void:
	var z = h.z
	var o = z.ben()
	for q in z.tabelalar:
		if q.durum != 0 or not z.u.odalar[q.ana].temiz or q.kapi.distance_to(o.poz) > 760.0:
			continue
		var m: Vector2 = z.gor.ekran(q.kapi, 1.5) + Vector2(0, sin(z.t * 3.0) * 4.0)
		m = m.clamp(Vector2(90, 190), h.size - Vector2(90, 250))  # kapı ekran dışındaysa kenarda durur
		var t: Dictionary = Odalar.TURLER[q.tur]
		_isaret(h, m, q.tur, 26)
		Cizim.yazi(h, m + Vector2(0, 48), t.ad, 18, (t.renk as Color).lightened(0.45), true, 6)
		if q.kapi.distance_to(o.poz) < 330.0:
			Cizim.yazi(h, m + Vector2(0, 68), t.acik, 14, Color.WHITE, true, 5)
	for t in z.tuccarlar:
		if t.poz.distance_to(o.poz) < 105.0 and z.u.odalar[t.oda].temiz:
			Cizim.yazi(h, z.gor.ekran(t.poz, 1.95), "E: alışveriş", 20)
	for s in z.lanetliler:
		if s.durum == 0 and s.poz.distance_to(o.poz) < 95.0:
			Cizim.yazi(h, z.gor.ekran(s.poz, 1.3), "E: bedelini oku", 20, Color("e0c0ff"))
	for q in z.gizliler:
		if not q.acik and q.poz.distance_to(o.poz) < 150.0:
			Cizim.yazi(h, z.gor.ekran(q.poz - q.yon * 30.0, 1.6), "Duvar çatlak", 17, Color("ffe3b0"))
	if not z.koz.is_empty() and z.koz.durum == 0:
		var k: Dictionary = z.koz
		_bar(h, z.gor.ekran(k.poz, 1.75), 96, 11, k.can / k.maxcan, Color("ff5a4a").lerp(Color("7fe0a0"), k.can / k.maxcan))
	if not z.tuzak_d.is_empty() and z.tuzak_d.durum == 0:
		for q in z.tuzak_d.muhurler:
			if not q.yandi:
				var m: Vector2 = z.gor.ekran(q.poz, 1.0) + Vector2(0, sin(z.t * 5.0) * 5.0)
				h.draw_colored_polygon(PackedVector2Array([m + Vector2(-13, -12), m + Vector2(13, -12), m + Vector2(0, 8)]), K)
				h.draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -10), m + Vector2(9, -10), m + Vector2(0, 4)]), Color("ffb04a"))

static func _bar(h: Control, m: Vector2, g: float, y: float, oran: float, renk: Color) -> void:
	h.draw_rect(Rect2(m - Vector2(g / 2 + 2, 2), Vector2(g + 4, y + 4)), K)
	h.draw_rect(Rect2(m - Vector2(g / 2, 0), Vector2(g * clampf(oran, 0.0, 1.0), y)), renk)

## Ekrana sabit göstergeler: süreler, ara boss canı, etkin lanetler.
static func ciz(h: Control) -> void:
	var z = h.z
	var x := h.size.x / 2 + 28
	if not z.koz.is_empty() and z.koz.durum == 0 and z.oda:
		var k: Dictionary = z.koz
		Cizim.yazi(h, Vector2(x, 32), "%s: %d sn dayan" % [Odalar.KOZ_ADI[z.bolge], ceili(k.sure - k.t)], 22, Color("cfeaff"), true, 8)
		h._cubuk(Vector2(x - 170, 42), 340, 22, k.can / k.maxcan, Color("ff5a4a").lerp(Color("4fb8e8"), k.can / k.maxcan), "%d / %d" % [ceili(k.can), ceili(k.maxcan)])
		h._cubuk(Vector2(x - 130, 68), 260, 12, k.t / k.sure, Color("ffd98a"))
	elif not z.tuzak_d.is_empty() and z.tuzak_d.durum == 0 and z.oda:
		var q: Dictionary = z.tuzak_d
		var kalan: float = q.sure - q.t
		Cizim.yazi(h, Vector2(x, 32), "Dört mühre bas: %d sn" % ceili(kalan), 22, Color("ffd0a0") if kalan > 7.0 or fmod(z.t, 0.5) < 0.25 else Color("ff6a5a"), true, 8)
		h._cubuk(Vector2(x - 150, 42), 300, 16, kalan / q.sure, Color("ff8a3b") if kalan > 7.0 else Color("ff4a3a"))
		for i in 4:
			var m := Vector2(x - 54 + i * 36, 78)
			h.draw_circle(m, 12, K, true, -1, true)
			h.draw_circle(m, 9, Color("ffb04a") if q.muhurler[i].yandi else Color("3a3f6a"), true, -1, true)
	for d in z.dusmanlar:
		if Veri.DUSMANLAR[d.tur].has("ara"):
			Cizim.yazi(h, Vector2(x, 32), Veri.DUSMANLAR[d.tur].ad, 21, Color("ffd0c0"), true, 8)
			h._cubuk(Vector2(x - 190, 40), 380, 20, d.can / d.maxcan, Color("ff6a4a"))
	for i in z.lanetler.size():  # etkin lanetler, can çubuğunun yanında
		var l: Dictionary = Odalar.LANETLER[z.lanetler[i]]
		var m := Vector2(424, 52 + i * 46)
		h.draw_circle(m, 20, Color("2a1640"), true, -1, true)
		h.draw_arc(m, 19, 0, TAU, 28, Color("b05cff"), 3.0, true)
		Ikon.ciz(h, l.ikon, m, 14, Color("e0c0ff"))
		Cizim.yazi(h, m + Vector2(28, 6), l.ad, 14, Color("d9b8ff"), false, 5)

# ---------- pencereler ----------
static func tuccar_ac(h: Control, t: Dictionary) -> void:
	var z = h.z
	var orta: CenterContainer = h._perde()
	h.oda_pencere = {"tur": "tuccar", "veri": t}
	h._pencere.set_meta("geri", h._kapat)
	h._duy = {}
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	orta.add_child(v)
	var b := Arayuz.etiket("Fokur'un tezgâhı", 34, Color("ffe3b0"))
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_color_override("font_outline_color", Cizim.KONTUR)
	b.add_theme_constant_override("outline_size", 10)
	v.add_child(b)
	var a := Arayuz.etiket("Bu zindanda topladığın altın: %d" % z.altin, 20, Color("ffe9a8"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.add_theme_color_override("font_outline_color", Cizim.KONTUR)
	a.add_theme_constant_override("outline_size", 6)
	v.add_child(a)
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 20)
	v.add_child(s)
	for i in t.mallar.size():
		s.add_child(_mal(h, t, i))
	var c := CenterContainer.new()
	c.add_child(Arayuz.dugme("Ayrıl", h._kapat))
	v.add_child(c)

static func _mal(h: Control, t: Dictionary, i: int) -> Button:
	var z = h.z
	var q: Dictionary = t.mallar[i]
	var renk: Color = q.renk
	var yeter: bool = z.altin >= int(q.fiyat) and not q.alindi
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(228, 300)
	b.disabled = not yeter
	for w in [["normal", 0.72], ["hover", 0.6], ["pressed", 0.78], ["disabled", 0.84]]:
		b.add_theme_stylebox_override(w[0], Arayuz.kutu(renk.darkened(w[1]), 20, renk if yeter else Color("6d7196"), 4, 10))
	Arayuz.canlandir(b, 1.05)
	b.pressed.connect(func(): al(h, t, i))
	b.draw.connect(func():
		var m := Vector2(b.size.x / 2, 74)
		for j in 3: b.draw_circle(m, 52 - j * 6, Color(renk, 0.1 + j * 0.07), true, -1, true)
		Ikon.ciz(b, q.ikon, m, 34)
		Cizim.yazi(b, Vector2(m.x, 150), q.ad, 21, renk.lightened(0.45), true, 6)
		if q.alindi:
			Cizim.yazi(b, Vector2(m.x, 272), "Alındı", 20, Color("a6f0c6"), true, 6)
		else:
			Ikon.ciz(b, "para", Vector2(m.x - 26, 265), 14)
			Cizim.yazi(b, Vector2(m.x - 6, 272), str(int(q.fiyat)), 22, Color("ffe9a8") if yeter else Color("ff8a7a"), false, 6))
	var l := Arayuz.etiket(q.acik, 16, Color("eef0ff"), true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = Vector2(16, 162)
	l.size = Vector2(196, 74)
	b.add_child(l)
	return b

static func al(h: Control, t: Dictionary, i: int) -> void:
	if Odalar.satin_al(h.z, h.z.ben(), t, i) and t.mallar[i].tur != "silah":
		tuccar_ac(h, t)  # silah kendi penceresini açar

static func lanet_ac(h: Control, s: Dictionary) -> void:
	var l: Dictionary = Odalar.LANETLER[s.lanet]
	var ek := HBoxContainer.new()
	ek.add_theme_constant_override("separation", 16)
	var r := Control.new()
	r.custom_minimum_size = Vector2(84, 84)
	r.draw.connect(func():
		r.draw_circle(Vector2(42, 42), 40, Color("2a1640"), true, -1, true)
		r.draw_arc(Vector2(42, 42), 39, 0, TAU, 36, Color("b05cff"), 4.0, true)
		Ikon.ciz(r, l.ikon, Vector2(42, 42), 26, Color("e0c0ff")))
	ek.add_child(r)
	var v := VBoxContainer.new()
	v.add_child(Arayuz.etiket("Bedel: " + l.ad, 22, Color("d9a8ff")))
	v.add_child(Arayuz.etiket(l.acik, 17, Color("f0e0ff"), true))
	v.add_child(Arayuz.etiket("Yalnızca bu dövüş" if s.lanet == "pusu" else "Zindanın sonuna kadar sürer", 15, Color("c0b0dc")))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ek.add_child(v)
	h._ac("Lanetli sandık", [Odalar.odul_yazisi()], [["Kabul et, aç", func(): kabul(h, s)], ["Dokunma", h._kapat]], ek)
	h.oda_pencere = {"tur": "lanet", "veri": s}
	h._pencere.set_meta("geri", h._kapat)
	h._duy = {}

static func kabul(h: Control, s: Dictionary) -> void:
	h._kapat()
	Odalar.lanet_kabul(h.z, h.z.ben(), s)
