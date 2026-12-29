extends GelisimEkrani
## Demirci: silah artırma (altın, sonrasında hurda), özellik ve efsane değiştirme (elmas), parçalama.

var _kahraman := ""
var _silah := {}
var _parla := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	baslik = "Demirci"
	if soz == "":
		soz = "Demir tavında, laf kıvamında dövülür."
	_rng.randomize()
	_kahraman = Kayit.veri.secili
	_silah = Kayit.silahi(_kahraman)
	set_meta("sekme", func(y: int):
		_kahraman = GelisimEkrani.yandaki(_kahraman, y)
		_silah = Kayit.silahi(_kahraman)
		yenile())
	super()

func kur() -> void:
	_govde.add_child(_sol())
	_govde.add_child(_sag())

func _sol() -> Control:
	var pc := panel()
	pc.custom_minimum_size.x = 500
	var v := kutu_dikey(12)
	var iz := GridContainer.new()
	iz.columns = 6
	iz.add_theme_constant_override("h_separation", 6)
	iz.add_theme_constant_override("v_separation", 6)
	for id in Veri.KAHRAMANLAR:
		if Kayit.veri.acik.has(id):
			var b := Arayuz.dugme("", func():
				_kahraman = id
				_silah = Kayit.silahi(id)
				yenile())
			b.custom_minimum_size = Vector2(72, 62)
			for q in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(q, Arayuz.kutu(Arayuz.ORTA if q != "normal" or id == _kahraman else Color("2a2650"), 12, Arayuz.VURGU if id == _kahraman else Color("6a5a98"), 3, 4))
			b.tooltip_text = Veri.KAHRAMANLAR[id].ad
			var p := Portre.yap(id, {}, Vector2i(140, 140), true, false)
			b.add_child(p)
			p.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 4)
			iz.add_child(b)
	v.add_child(iz)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l := kutu_dikey(8)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	var tip: String = Veri.KAHRAMANLAR[_kahraman].silah_tipi
	var su_an := Kayit.silahi(_kahraman)
	var liste: Array = Kayit.veri.canta.filter(func(s): return s.tip == tip)
	if int(su_an.id) == 0:
		liste.append(su_an)
	liste.sort_custom(func(a, b): return float(a.guc) > float(b.guc))
	for s in liste:
		var secili: bool = int(s.id) == int(_silah.id)
		var k := panel(Arayuz.ORTA if secili else Color("2a2650"), Arayuz.VURGU if secili else Color("5b4f88"), 9)
		var kart := Arayuz.silah_karti(s, su_an)
		if int(s.id) == int(su_an.id):
			kart.add_child(Arayuz.etiket("Elinde", 14, Color("7de08a")))
		k.add_child(kart)
		for c in kart.find_children("*", "Control", true, false) + [kart]:
			c.mouse_filter = MOUSE_FILTER_IGNORE
		k.mouse_filter = MOUSE_FILTER_PASS
		k.set_meta("tikla", func():
			_silah = s
			Ses.cal("tik")
			yenile())
		k.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				(k.get_meta("tikla") as Callable).call())
		l.add_child(k)
	sc.add_child(l)
	v.add_child(sc)
	pc.add_child(v)
	return pc

func _sag() -> Control:
	var s := _silah
	var renk: Color = Veri.NADIRLIK[int(s.nadirlik)].renk
	var n := Gelisim.arti(s)
	var pc := panel(Arayuz.KOYU, Color("c98a4a"), 20)
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := kutu_dikey(10)
	var ust := kutu_yatay(20)
	ust.add_child(cizim(Vector2(196, 150), func(c: Control):
		c.draw_style_box(Arayuz.kutu_d(Color("241a30"), 16, renk, 4), Rect2(Vector2.ZERO, c.size))
		for i in 3:
			c.draw_circle(c.size / 2, 66 - i * 14 + _parla * 16.0, Color(1.0, 0.6, 0.25, 0.08 + 0.2 * _parla), true, -1, true)
		Cizim.basla(c, c.size / 2 + (Vector2(-32, 20) if not s.tip in ["yay", "simit", "usturlap", "kapak"] else Vector2(-8, 0)), Vector2.ONE * 2.1, -0.5 if not s.tip in ["yay", "simit", "kapak"] else 0.0)
		Cizim.parlak = _parla * 0.8
		Cizim.silah(c, s)
		Cizim.bitir(c)
		if _parla > 0.0:
			for i in 12:
				var y := Vector2.from_angle(i * 2.4)
				Cizim.yildiz(c, c.size / 2 + y * (30.0 + 70.0 * (1.0 - _parla)), 7.0 * _parla + 1.0, Color("ffd98a"))))
	var bil := kutu_dikey(5)
	bil.size_flags_horizontal = SIZE_EXPAND_FILL
	bil.add_child(Arayuz.etiket(s.ad + Gelisim.arti_yazi(s), 26, renk, true))
	bil.add_child(Arayuz.etiket("%s, %s için" % [Veri.NADIRLIK[int(s.nadirlik)].ad, Veri.KAHRAMANLAR[_kahraman].ad], 16, Color("cfd4f2")))
	bil.add_child(noktalar(n, Gelisim.ARTI_EN_COK, Color("ff9a4a"), [5, 10]))
	var vurus: float = Veri.KAHRAMANLAR[_kahraman].hasar * Veri.seviye_carpani(int(Kayit.kahraman(_kahraman).seviye))
	if n < Gelisim.ARTI_EN_COK:
		var g2 := Gelisim.arti_gucu(s, n + 1)
		bil.add_child(Arayuz.etiket("Güç %.2f  →  %.2f     Vuruş %.1f  →  %.1f" % [float(s.guc), g2, vurus * float(s.guc), vurus * g2], 18, Color("a6f0c6")))
	else:
		bil.add_child(Arayuz.etiket("Güç %.2f     Vuruş %.1f     En iyi hâlinde" % [float(s.guc), vurus * float(s.guc)], 18, Color("ffd98a")))
	ust.add_child(bil)
	v.add_child(ust)
	if n < Gelisim.ARTI_EN_COK:
		var al := Gelisim.arti_altin(n)
		var hu := Gelisim.arti_hurda(n)
		var b := Arayuz.dugme("Döv, +%d yap (%d altın%s)" % [n + 1, al, ", %d hurda" % hu if hu > 0 else ""], func():
			if Gelisim.dov(_kahraman, _silah):
				Ses.cal("ors_ses", 2, 0.04)
				_parla = 1.0
				yenile())
		b.add_theme_font_size_override("font_size", 21)
		b.disabled = int(Kayit.veri.altin) < al or int(Kayit.veri.hurda) < hu
		v.add_child(b)
	if not s.ozellikler.is_empty():
		v.add_child(Arayuz.etiket("Özellikler", 18, Arayuz.VURGU))
	for i in s.ozellikler.size():
		var o: Dictionary = Veri.OZELLIKLER[s.ozellikler[i]]
		v.add_child(_satir("%s: %s" % [o.ad, o.acik], Color("a6f0c6"), "Değiştir (%d elmas)" % Gelisim.OZELLIK_ELMAS, Gelisim.OZELLIK_ELMAS, func(): return Gelisim.ozellik_degistir(_silah, i, _rng)))
	if s.has("efsane"):
		var e: Dictionary = Gelisim.EFSANELER[s.efsane]
		v.add_child(_satir("%s: %s" % [e.ad, e.acik], Color("ffc56b"), "Öbür etki (%d elmas)" % Gelisim.EFSANE_ELMAS, Gelisim.EFSANE_ELMAS, func(): return Gelisim.efsane_degistir(_silah)))
	v.add_child(ara_bosluk())
	if int(s.id) != 0:
		var alt := kutu_yatay(12)
		if int(Kayit.silahi(_kahraman).id) != int(s.id):
			alt.add_child(Arayuz.dugme("Kuşan", func():
				Kayit.kusan(_kahraman, int(_silah.id))
				yenile()))
		var d := Gelisim.parca_degeri(s)
		alt.add_child(Arayuz.dugme("Parçala (+%d hurda%s)" % [d.hurda, ", +%d altın" % d.altin if int(d.altin) > 0 else ""], func():
			if Gelisim.parcala(int(_silah.id)):
				Ses.cal("metal_kir", -2)
				_silah = Kayit.silahi(_kahraman)
				yenile()))
		var l := Arayuz.etiket("+%d'den sonra dövmek için hurda gerekir. Hurda, silah parçalayınca çıkar." % Gelisim.HURDA_ESIK, 14, Color("aab0dc"), true)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		l.size_flags_vertical = SIZE_SHRINK_CENTER
		alt.add_child(l)
		v.add_child(alt)
	pc.add_child(v)
	return pc

func _satir(yazi: String, renk: Color, dugme: String, elmas: int, is_: Callable) -> Control:
	var h := kutu_yatay(12)
	var l := Arayuz.etiket(yazi, 16, renk, true)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(l)
	var b := Arayuz.dugme(dugme, func():
		if is_.call():
			Ses.cal("tel_dokun", 0, 0.04)
			_parla = 0.7
			yenile())
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.disabled = int(Kayit.veri.elmas) < elmas
	h.add_child(b)
	return h

func _process(dt: float) -> void:
	super(dt)
	if _parla > 0.0:
		_parla = maxf(0.0, _parla - dt * 1.8)
		for c in _govde.find_children("*", "Control", true, false):
			c.queue_redraw()
