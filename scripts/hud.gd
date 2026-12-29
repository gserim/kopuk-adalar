extends Control
## Oyun içi göstergeler, duyurular ve açılır pencereler.

var z
var _duy := {}
var _pencere: Control
var _portre: Portre
var _portre_id := ""
var _ekran: ShaderMaterial
var _iz_can := 1.0
var _boss_iz := 1.0
var _kan := 0.0
var _seri_p := 0.0
var _altin_g := 0.0
var _toast: Array = []
var _kalp := 0.0
var secenekler: Array = []
var oda_pencere := {}  # açık tüccar ya da lanet penceresi: {tur, veri}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = Arayuz.tema()
	var kat := CanvasLayer.new()  # göstergelerin altında, sahnenin üstünde
	kat.layer = 0
	z.add_child(kat)
	var e := ColorRect.new()
	e.mouse_filter = MOUSE_FILTER_IGNORE
	_ekran = Doku.golge("ekran")
	_ekran.set_shader_parameter("renk", Veri.BOLGELER[z.bolge].tema.ekran)
	_ekran.set_shader_parameter("dal_guc", 1.0 if z.bolge == "ayaz" else 0.25)
	e.material = _ekran
	kat.add_child(e)
	e.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_portre = Portre.yap(z.ben().id, z.ben().silah, Vector2i(200, 200), true, true, z.ben().kostum)
	_portre.position = Vector2(20, 14)
	_portre.size = Vector2(92, 92)
	add_child(_portre)
	Kayit.gorev_bitti.connect(_gorev)

func _gorev(yazi: String) -> void:
	_toast.append({"m": yazi, "t": 0.0})
	Ses.cal("gorev", 1, 0.0)

func duyuru(baslik: String, alt := "", sure := 2.8) -> void:
	_duy = {"b": baslik, "a": alt, "t": 0.0, "s": sure}

## Tek bir oyuncuyu ilgilendiren duyuru; birlikte oyunda yalnızca onun ekranında çıkar.
func duyuru_kime(o, baslik: String, alt := "", sure := 2.8) -> void:
	if o == z.ben():
		duyuru(baslik, alt, sure)

func seri_parla() -> void:
	_seri_p = 1.0

func hasar_parla(oran: float) -> void:
	_kan = minf(1.0, _kan + 0.35 + oran * 2.0)

func _process(dt: float) -> void:
	var o = z.ben()
	if not _duy.is_empty():
		_duy.t += dt
		if _duy.t > _duy.s:
			_duy = {}
	for i in range(_toast.size() - 1, -1, -1):
		_toast[i].t += dt
		if _toast[i].t > 3.6:
			_toast.remove_at(i)
	var oran: float = o.can / o.maxcan
	_iz_can = maxf(oran, _iz_can - dt * 0.35)
	_altin_g = move_toward(_altin_g, z.altin, dt * maxf(30.0, absf(z.altin - _altin_g) * 5.0))
	_seri_p = maxf(0.0, _seri_p - dt * 2.5)
	_kan = maxf(0.0, _kan - dt * 1.6)
	var az := clampf((0.3 - oran) / 0.3, 0.0, 1.0) if o.can > 0.0 else 0.0
	_ekran.set_shader_parameter("kan", maxf(_kan, az * (0.45 + 0.25 * sin(z.t * 6.0))))
	_ekran.set_shader_parameter("buz", clampf((o.soguk - 45.0) / 55.0, 0.0, 1.0) if z.bolge == "ayaz" else 0.7 * clampf((o.soguk - 68.0) / 32.0, 0.0, 1.0))
	if az > 0.0 and not z.durdu:
		_kalp -= dt
		if _kalp <= 0.0:
			_kalp = lerpf(1.0, 0.62, az)
			Ses.cal("kalp_atis", -2, 0.02)

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if not secenekler.is_empty() and e.physical_keycode in [KEY_1, KEY_2, KEY_3]:
		_sec(e.physical_keycode - KEY_1)
	elif e.physical_keycode == KEY_ESCAPE and not z.bitti:
		if _pencere == null:
			mola_ac()
		elif _pencere.has_meta("mola"):
			_kapat()

func mola_ac() -> void:
	if _pencere == null and not z.bitti:
		_ac("Mola", [], [["Devam et", _kapat], ["Ayarlar", func(): Arayuz.ayarlar(self)], ["Haritaya dön", func(): z.bitir(false)]], Girdi.ozet())

func _kapat() -> void:
	if _pencere:
		_pencere.queue_free()
		_pencere = null
	secenekler = []
	oda_pencere = {}
	z.durdu = false

func _perde() -> CenterContainer:
	_kapat()
	z.durdu = true
	_pencere = ColorRect.new()
	_pencere.color = Color(0.03, 0.04, 0.12, 0.0)
	add_child(_pencere)
	_pencere.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_pencere.create_tween().tween_property(_pencere, "color:a", 0.62, 0.2)
	var orta := CenterContainer.new()
	_pencere.add_child(orta)
	orta.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return orta

func _ac(baslik: String, satirlar: Array, dugmeler: Array, ek: Control = null) -> void:
	var orta := _perde()
	if baslik == "Mola":
		_pencere.set_meta("mola", true)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = 480
	orta.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	v.add_child(Arayuz.etiket(baslik, 30, Arayuz.VURGU))
	for s in satirlar:
		v.add_child(Arayuz.etiket(s, 18, Color("e8eaff")))
	if ek:
		v.add_child(ek)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	for d in dugmeler:
		h.add_child(Arayuz.dugme(d[0], d[1]))
	v.add_child(h)

## Oda sonrası üç nimetten birini seçtirir.
func nimet_sec(liste: Array) -> void:
	var orta := _perde()
	secenekler = liste
	Ses.cal("sandik", -4)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	orta.add_child(v)
	var b := Arayuz.etiket("Közden bir güç seç", 34, Color("ffe3b0"))
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_color_override("font_outline_color", Cizim.KONTUR)
	b.add_theme_constant_override("outline_size", 10)
	v.add_child(b)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	for i in liste.size():
		h.add_child(_nimet_karti(liste[i], i))

func _nimet_karti(id: String, i: int) -> Button:
	var n: Dictionary = Veri.NIMETLER[id]
	var renk: Color = [Color("8fb0d6"), Color("c07cff"), Color("ffae3d")][n.nadir]
	var b := Button.new()
	b.focus_mode = FOCUS_NONE
	b.custom_minimum_size = Vector2(228, 296)
	for q in [["normal", 0.72], ["hover", 0.6], ["pressed", 0.78]]:
		b.add_theme_stylebox_override(q[0], Arayuz.kutu(renk.darkened(q[1]), 20, renk, 4, 10))
	Arayuz.canlandir(b, 1.06)
	b.pressed.connect(_sec.bind(i))
	var adet: int = z.nim(z.ben(), id)
	b.draw.connect(func():
		var m := Vector2(b.size.x / 2, 82)
		for j in 3:
			b.draw_circle(m, 58 - j * 6, Color(renk, 0.1 + j * 0.07), true, -1, true)
		Ikon.ciz(b, n.ikon, m, 38)
		Cizim.yazi(b, Vector2(m.x, 166), n.ad, 22, renk.lightened(0.45), true, 6)
		Cizim.yazi(b, Vector2(m.x, 281), str(i + 1), 17, Color("ffffff", 0.75), true, 4)
		if adet > 0:
			Cizim.yazi(b, Vector2(b.size.x - 26, 32), "x%d" % (adet + 1), 17, Color.WHITE, true, 5))
	var l := Arayuz.etiket(n.acik, 16, Color("eef0ff"), true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.position = Vector2(16, 178)
	l.size = Vector2(196, 74)
	b.add_child(l)
	b.modulate.a = 0.0
	b.create_tween().tween_property(b, "modulate:a", 1.0, 0.25).set_delay(0.08 * i)
	return b

func _sec(i: int) -> void:
	if i < secenekler.size():
		var id: String = secenekler[i]
		_kapat()
		z.nimet_al(id)

func tuccar_ac(t: Dictionary) -> void:
	HudOda.tuccar_ac(self, t)

func lanet_ac(s: Dictionary) -> void:
	HudOda.lanet_ac(self, s)

func silah_bulundu(o, s: Dictionary) -> void:
	_ac("Sandıktan çıktı", [], [
		["Kuşan", func():
			Kayit.kusan(o.id, int(s.id))
			o.silah = s
			_kapat()],
		["Çantaya koy", _kapat]], Arayuz.silah_karti(s, o.silah))
	_pencere.set_meta("geri", _kapat)

func sonuc(kazandi: bool, kazanc: int) -> void:
	var s := ["Süre: %d dk %02d sn" % [int(z.sure) / 60, int(z.sure) % 60], "Yenilen canavar: %d     En uzun seri: %d" % [z.oldurulen, z.en_seri], "Kazanılan tecrübe: %d" % z.xp_toplam, "Altın: +%d%s     Elmas: +%d" % [kazanc, "" if kazandi else " (yarısı yolda kaldı)", z.elmas]]
	for g in Kayit.veri.gorevler:
		if int(g.sayi) >= int(g.hedef):
			s.append("Görev tamam: %s. Ödülün haritada." % Kayit.gorev_yazisi(g))
	var d := []
	if kazandi and Zor.siradaki(z):
		d.append(["Sıradaki", func(): z.sonraki.emit()])
	d.append_array([["Tekrar oyna", func(): z.yeniden.emit()], ["Haritaya dön", func(): z.cikis.emit()]])
	_ac("Bölüm tamam!" if kazandi else "Bu sefer olmadı", s, d, Kosu.ozet(z))

func _cubuk(p: Vector2, g: float, y: float, oran: float, renk: Color, metin := "", iz := 0.0) -> void:
	draw_style_box(Arayuz.kutu_d(Color("10132c"), int(y / 2), Color("05071a"), 3, 0), Rect2(p, Vector2(g, y)))
	if iz > oran:
		draw_style_box(Arayuz.kutu_d(Color("fff0d0"), int(y / 2) - 3, Color.WHITE, 0, 0), Rect2(p + Vector2(3, 3), Vector2(maxf(y - 6, (g - 6) * minf(1.0, iz)), y - 6)))
	if oran > 0.01:
		var r := Rect2(p + Vector2(3, 3), Vector2(maxf(y - 6, (g - 6) * minf(1.0, oran)), y - 6))
		draw_style_box(Arayuz.kutu_d(renk, int(y / 2) - 3, renk, 0, 0), r)
		draw_style_box(Arayuz.kutu_d(Color(1, 1, 1, 0.28), int(y / 5), renk, 0, 0), Rect2(r.position + Vector2(4, 2), Vector2(maxf(1.0, r.size.x - 8), r.size.y * 0.3)))
	if metin != "":
		var tas := Cizim.gen(metin, 15) > g - 8.0  # çubuktan uzun yazı portrenin altına girmesin
		Cizim.yazi(self, p + Vector2(8.0 if tas else g / 2, y / 2 + 6), metin, 15, Color.WHITE, not tas, 5)

func _tus(p: Vector2, r: float, eylem: String, simge: String, ad: String, dolu: float, renk: Color) -> void:
	var hazir := dolu >= 1.0
	if hazir and simge == Ikon.BECERI[z.ben().id][1]:
		for i in 3:
			draw_circle(p, r + 5 + i * 5 + sin(z.t * 5.0) * 2.0, Color(renk, 0.16), true, -1, true)
	draw_circle(p, r + 5, Color("05071a"), true, -1, true)
	draw_circle(p, r + 2, Color("e0b66a") if hazir else Color("5c6288"), true, -1, true)
	draw_circle(p, r - 2, renk.darkened(0.42) if hazir else Color("20244a"), true, -1, true)
	Ikon.ciz(self, simge, p, r * 0.66)
	if not hazir:
		var n := PackedVector2Array([p])
		for i in 25:
			n.append(p + Vector2.from_angle(-PI / 2 + TAU * lerpf(maxf(dolu, 0.003), 1.0, i / 24.0)) * (r - 2))
		if dolu < 0.99:
			draw_colored_polygon(n, Color(0.03, 0.04, 0.12, 0.72))
	Girdi.ciz(self, eylem, p + Vector2(0, r + 2), 10.0)
	Cizim.yazi(self, p + Vector2(0, r + 29), ad, 13, Color.WHITE if hazir else Color("c6cbea"), true, 5)

## Sahnedeki nesnelerin üstüne düşen yazılar ve can çubukları.
func _sahne_yazilari() -> void:
	for d in z.dusmanlar:
		if (d.can < d.maxcan or d.azgin) and not d.boss and not Veri.DUSMANLAR[d.tur].has("ara") and not d.durum in z.GIZLI:
			var g := 62.0 if d.azgin else 46.0
			var p: Vector2 = z.gor.ekran(d.poz, 1.7 if d.azgin else 1.15) - Vector2(g / 2, 0)
			draw_rect(Rect2(p, Vector2(g, 8)), Color("05071a"))
			draw_rect(Rect2(p + Vector2(1.5, 1.5), Vector2((g - 3) * maxf(0.0, d.can / d.maxcan), 5)), Color("ff4a4a") if d.azgin else Color("ff8a5e"))
			if d.azgin:
				Cizim.yazi(self, p + Vector2(g / 2, -6), "Azgın " + Veri.DUSMANLAR[d.tur].ad, 15, Color("ff9a8a"), true, 5)
		if d.sersem > 0.0 or d.durum == "sersem":
			var m: Vector2 = z.gor.ekran(d.poz, 2.5 if d.boss else 1.1)
			for i in 3:
				var a: float = z.t * 5.0 + TAU * i / 3.0
				Cizim.yildiz(self, m + Vector2(cos(a) * (46.0 if d.boss else 22.0), -10 + sin(a) * 7), 13.0 if d.boss else 9.0, Color("ffe36b"))
	for y in z.yazilar:
		var a := clampf((0.8 - y.t) * 4.0, 0.0, 1.0)
		var b := int(y.b * 1.15 * (1.0 + 0.5 * maxf(0.0, 0.12 - y.t) / 0.12))
		Cizim.yazi(self, z.gor.ekran(y.p, y.y + 0.7 * (1.0 - pow(1.0 - minf(1.0, y.t / 0.6), 2.0))), y.m, b, Color(y.c, a), true, 6)
	var o = z.ben()
	for s in z.sandiklar:
		if not s.acildi and s.poz.distance_to(o.poz) < 90.0:
			Cizim.yazi(self, z.gor.ekran(s.poz, 1.1), "E: aç" if s.buz <= 0.0 else z.kural.kabuk, 20)
	if z.portal != Vector2.INF and z.portal.distance_to(o.poz) < 80.0:
		Cizim.yazi(self, z.gor.ekran(z.portal, 1.7), "E: bölümü bitir", 20)
	HudOda.sahne(self)

func _draw() -> void:
	if z.gor == null:
		return
	_sahne_yazilari()
	var o = z.ben()
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	# üst sol: portre, can, soğuk, para
	draw_style_box(Arayuz.kutu_d(Color("1a1e42", 0.92), 18, Color("e0b66a"), 4, 0), Rect2(16, 12, 100, 98))
	draw_circle(Vector2(108, 104), 17, Color("05071a"), true, -1, true)
	draw_circle(Vector2(108, 104), 14, Color("e0b66a"), true, -1, true)
	Cizim.yazi(self, Vector2(108, 110), str(o.seviye), 16, Color("23274f"), true, 0)
	Cizim.yazi(self, Vector2(128, 30), v.ad, 18, v.renk.lightened(0.3), false, 6)
	_cubuk(Vector2(126, 38), 270, 28, o.can / o.maxcan, Color("e8434e"), "%d / %d" % [ceili(o.can), ceili(o.maxcan)], _iz_can)
	var don: bool = o.soguk >= 75.0
	var kr: Dictionary = z.kural
	var sr: Color = kr.renk if not don or fmod(z.t, 0.5) < 0.25 else (kr.renk as Color).lightened(0.6)
	_cubuk(Vector2(146, 72), 190, 18, o.soguk / 100.0, sr, kr.iyi if o.isiniyor else (kr.dolu if don else ""))
	Ikon.ciz(self, kr.iyi_ikon if o.isiniyor else kr.ikon, Vector2(138, 81), 13)
	Ikon.ciz(self, "para", Vector2(144, 108), 14)
	Cizim.yazi(self, Vector2(160, 114), str(roundi(_altin_g)), 18, Color("ffe9a8"), false)
	Cizim.elmas(self, Vector2(232, 108), 10)
	Cizim.yazi(self, Vector2(248, 114), str(int(Kayit.veri.elmas)), 18, Color("b9f4ff"), false)
	# alınan nimetler
	var i := 0
	for id in o.nimet:
		var n: Dictionary = Veri.NIMETLER[id]
		var p := Vector2(40 + (i % 8) * 46, 146 + (i / 8) * 48)
		draw_circle(p, 21, Color("2a2f5c", 0.95), true, -1, true)
		draw_arc(p, 20, 0, TAU, 28, [Color("8fb0d6"), Color("c07cff"), Color("ffae3d")][n.nadir], 2.5, true)
		Ikon.ciz(self, n.ikon, p, 16)
		if int(o.nimet[id]) > 1:
			Cizim.yazi(self, p + Vector2(13, 17), str(int(o.nimet[id])), 13, Color.WHITE, true, 5)
		i += 1
	# alt orta: beceriler
	var m := Vector2(size.x / 2, size.y - 76)
	var ik: Array = Ikon.BECERI[o.id]
	_tus(m + Vector2(-104, 6), 31, "beceri", ik[0], v.beceri, 1.0 - o.beceri_cd / maxf(0.01, o.beceri_tam), Color("3f9fe0"))
	_tus(m, 39, "ozel", ik[1], v.ozel, o.ozel / 100.0, Color("ff8a2b"))
	_tus(m + Vector2(104, 6), 31, "kac", "adim", "Kaçın", 1.0 - o.kac_cd / 0.9, Color("5cc46e"))
	GelisimEkrani.kemer_ciz(self, o, m + Vector2(186, 10))
	_mini(Vector2(size.x - 24, 22))
	HudOda.ciz(self)
	# vuruş serisi
	if z.seri >= 5:
		var b := 1.0 + _seri_p * 0.5
		var p := Vector2(size.x - 92, 212)
		var c := Color("ffffff").lerp(Color("ff8a2b"), clampf(z.seri / 60.0, 0.0, 1.0))
		Cizim.yazi(self, p, str(z.seri), int(46 * b), c, true, 10)
		Cizim.yazi(self, p + Vector2(0, 22), "seri", 17, c, true, 6)
		draw_rect(Rect2(p + Vector2(-40, 32), Vector2(80, 5)), Color("05071a", 0.7))
		draw_rect(Rect2(p + Vector2(-40, 32), Vector2(80 * clampf(z.seri_t / 3.0, 0.0, 1.0), 5)), c)
	for d in z.dusmanlar:
		if d.boss:
			var g := minf(640.0, size.x * 0.38)
			var p := Vector2((size.x - g) / 2 + 28, 40)
			_boss_iz = maxf(d.can / d.maxcan, _boss_iz - get_process_delta_time() * 0.2)
			Cizim.yazi(self, Vector2(size.x / 2 + 28, 32), Veri.DUSMANLAR[d.tur].ad, 22, Color("f0d6ff"), true, 8)
			_cubuk(p, g, 24, d.can / d.maxcan, Color("a94ff0"), "", _boss_iz)
			for x in [0.33, 0.66]:
				draw_line(p + Vector2(g * x, 3), p + Vector2(g * x, 21), Color("05071a", 0.7), 3.0)
			DovusGorunum.boss_gostergesi(self, d, p, g)
	if not _duy.is_empty():
		var a := clampf(_duy.t * 5.0, 0.0, 1.0) * clampf((_duy.s - _duy.t) * 3.0, 0.0, 1.0)
		var y := size.y * 0.25 - 12.0 * (1.0 - a)
		if _duy.a != "":
			var g := maxf(420.0, Cizim.gen(_duy.a, 19) + 160.0)
			var k0 := Color(0.02, 0.03, 0.1, 0.6 * a)
			for yon in [-1.0, 1.0]:  # yanlara doğru silinen şerit
				var o1 := Vector2(size.x / 2, y - 48)
				draw_polygon(PackedVector2Array([o1, o1 + Vector2(yon * g / 2, 0), o1 + Vector2(yon * g / 2, 96), o1 + Vector2(0, 96)]), PackedColorArray([k0, Color(k0, 0), Color(k0, 0), k0]))
		Cizim.yazi(self, Vector2(size.x / 2, y), _duy.b, 42, Color(1.0, 0.89, 0.66, a), true, 10)
		Cizim.yazi(self, Vector2(size.x / 2, y + 32), _duy.a, 19, Color(1, 1, 1, a), true, 6)
	for j in _toast.size():
		var q = _toast[j]
		var x := 340.0 * (1.0 - clampf(q.t * 4.0, 0.0, 1.0)) + 340.0 * clampf((q.t - 3.2) * 3.0, 0.0, 1.0)
		var p := Vector2(size.x - 330 + x, size.y - 150 - j * 64)
		draw_style_box(Arayuz.kutu_d(Color("1a1e42", 0.95), 14, Color("e0b66a"), 3, 0), Rect2(p, Vector2(310, 54)))
		Ikon.ciz(self, "kupa", p + Vector2(28, 27), 17)
		Cizim.yazi(self, p + Vector2(54, 22), "Görev tamamlandı", 15, Color("ffd98a"), false, 4)
		Cizim.yazi(self, p + Vector2(54, 43), q.m, 15, Color.WHITE, false, 4)

func _mini(sag: Vector2) -> void:
	var enb := Vector2i.ZERO
	for r in z.u.odalar:
		if HudOda.gorunur(z, r):
			enb = enb.max(r.hucre)
	var b := Vector2(28, 20)
	var ad := Vector2(37, 29)
	var bas := sag - Vector2((enb.x + 1) * ad.x, 0)
	draw_style_box(Arayuz.kutu_d(Color("10132c", 0.8), 14, Color("e0b66a"), 3, 0), Rect2(bas - Vector2(12, 12), Vector2(enb.x + 1, enb.y + 1) * ad + Vector2(16, 16)))
	var bilinir := func(r) -> bool: return r.gorundu or r.bag.any(func(i): return z.u.odalar[i].gorundu)
	for r in z.u.odalar:
		for i in r.bag:
			if not HudOda.gorunur(z, r) or not HudOda.gorunur(z, z.u.odalar[i]):
				continue
			if r.gorundu or z.u.odalar[i].gorundu:
				draw_line(bas + Vector2(r.hucre) * ad + b / 2, bas + Vector2(z.u.odalar[i].hucre) * ad + b / 2, Color("8d94c9"), 4.0)
	for r in z.u.odalar:
		if not bilinir.call(r) or not HudOda.gorunur(z, r):
			continue
		var p := bas + Vector2(r.hucre) * ad
		var c := Color("565c90")
		if r.gorundu:
			c = Color("a9b1e6")
		if r.tur == "boss":
			c = Color("c77dff")
		elif r.tur == "hazine":
			c = Color("ffc940")
		c = HudOda.oda_rengi(r, c)
		if HudOda.gocen(z, r):
			c = Color("343858")
		draw_style_box(Arayuz.kutu_d(c if r.gorundu else c.darkened(0.35), 5, Color("05071a"), 2, 0), Rect2(p, b))
		if not HudOda.gocen(z, r):
			HudOda.ikon(self, r.tur, p + b / 2, 7.5)
		if r.rect.grow(3).has_point(z.hucre(z.ben().poz)):
			draw_circle(p + b / 2, 6, Color("05071a"), true, -1, true)
			draw_circle(p + b / 2, 4.5, Color.WHITE, true, -1, true)
