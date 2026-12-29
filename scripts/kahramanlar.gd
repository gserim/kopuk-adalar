extends Control
## Kahraman seçimi ve silah çantası.

signal geri
var geri_yazi := "Haritaya dön"
var t := 0.0
var _kutucuklar := {}
var _detay: HBoxContainer
var _bakilan := ""

func _ready() -> void:
	_bakilan = Kayit.veri.secili
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Arayuz.tema()
	var ana := HBoxContainer.new()
	ana.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28)
	ana.offset_top = 84
	ana.add_theme_constant_override("separation", 20)
	add_child(ana)
	var izgara := GridContainer.new()
	izgara.columns = 2
	izgara.add_theme_constant_override("h_separation", 8)
	izgara.add_theme_constant_override("v_separation", 8)
	for id in Veri.KAHRAMANLAR:
		izgara.add_child(_kutucuk(id))
	ana.add_child(izgara)
	_detay = HBoxContainer.new()
	_detay.size_flags_horizontal = SIZE_EXPAND_FILL
	_detay.add_theme_constant_override("separation", 20)
	ana.add_child(_detay)
	var b := Arayuz.dugme(geri_yazi, func(): geri.emit())
	b.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 22)
	b.grow_horizontal = GROW_DIRECTION_BEGIN
	add_child(b)
	add_child(_yetenek_dugmesi())
	set_meta("sekme", func(y: int):
		var l: Array = Veri.KAHRAMANLAR.keys()
		_kutucuklar[l[posmod(l.find(_bakilan) + y, l.size())]].pressed.emit())
	_kur()

## Yetenek ağacını bu ekranın üstünde açar.
func _yetenek_dugmesi() -> Button:
	var n := Gelisim.puan(Kayit.veri.secili)
	var b := Arayuz.simgeli("yelpaze", "Yetenekler (%d puan)" % n if n > 0 else "Yetenekler", func():
		var y = load("res://scripts/yetenek.gd").new()
		y.geri_yazi = "Kahramanlara dön"
		y.geri.connect(y.queue_free)
		add_child(y))
	b.position = Vector2(440, 22)
	b.name = "yetenekler"
	return b

func _kur() -> void:
	for id in _kutucuklar:
		var b: Button = _kutucuklar[id]
		var secili: bool = _bakilan == id
		var renk := Arayuz.ORTA if secili else Arayuz.KOYU
		(b.get_meta("yazi") as Control).queue_redraw()
		b.add_theme_stylebox_override("normal", Arayuz.kutu(renk, 14, Arayuz.VURGU if secili else Color("5a62a8"), 4 if secili else 3, 6))
		b.add_theme_stylebox_override("hover", Arayuz.kutu(renk.lightened(0.12), 14, Arayuz.VURGU, 4, 6))
		b.add_theme_stylebox_override("pressed", Arayuz.kutu(renk.darkened(0.1), 14, Arayuz.VURGU, 4, 6))
	for c in _detay.get_children():
		_detay.remove_child(c)
		c.queue_free()
	_detay.add_child(_kart(_bakilan))
	_detay.add_child(_canta())

func _kutucuk(id: String) -> Control:
	var h: Dictionary = Veri.KAHRAMANLAR[id]
	var b := Button.new()
	b.focus_mode = FOCUS_NONE
	b.clip_contents = true
	b.custom_minimum_size = Vector2(128, 0)
	b.size_flags_vertical = SIZE_EXPAND_FILL
	var p := Portre.yap(id, Kayit.silahi(id), Vector2i(240, 240), true, false)
	b.add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	p.offset_bottom = -14
	var r := Control.new()
	r.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(r)
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	r.draw.connect(func():
		var acik: bool = Kayit.veri.acik.has(id)
		p.modulate = Color.WHITE if acik else Color(0.32, 0.34, 0.52)
		if not acik:
			Ikon.ciz(r, "kilit", Vector2(r.size.x - 20, 20), 13)
			Ikon.ciz(r, "para", Vector2(r.size.x / 2 - 24, r.size.y - 33), 9)
			Cizim.yazi(r, Vector2(r.size.x / 2 - 11, r.size.y - 28), str(h.fiyat), 14, Color("ffe9a8") if int(Kayit.veri.altin) >= int(h.fiyat) else Color("ff9a8a"), false, 5)
		elif Kayit.veri.secili == id:
			Cizim.yildiz(r, Vector2(18, 20), 9, Color("ffe36b"))
		Cizim.yazi(r, Vector2(r.size.x / 2, r.size.y - 10), h.ad, 16, h.renk, true, 6))
	b.pressed.connect(func():
		if _bakilan != id:
			_bakilan = id
			if Kayit.veri.acik.has(id):
				Kayit.veri.secili = id
				Kayit.kaydet()
			Ses.cal("tik")
			_kur.call_deferred())
	Arayuz.canlandir(b, 1.03)
	b.set_meta("yazi", r)
	_kutucuklar[id] = b
	return b

func _kart(id: String) -> Control:
	var h: Dictionary = Veri.KAHRAMANLAR[id]
	var k := Kayit.kahraman(id)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = 306
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.ORTA, 18, Arayuz.VURGU, 4, 18))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	var p := Portre.yap(id, Kayit.silahi(id), Vector2i(480, 480))
	p.custom_minimum_size = Vector2(0, 196 if Cizim.yazi_boyu == 0 else 122)
	v.add_child(p)
	var ko := Arayuz.simgeli("gomlek", "", func(): KostumEkrani.ac(self, id, func(): kostum_degisti(id)))
	ko.tooltip_text = "Kostümler"
	p.add_child(ko)
	ko.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	ko.grow_horizontal = GROW_DIRECTION_BEGIN
	v.add_child(Arayuz.etiket(h.ad, 28, h.renk))
	v.add_child(Arayuz.etiket("%s, seviye %d" % [h.unvan, int(k.seviye)], 16, Color("cfd4f2")))
	var x := ProgressBar.new()
	x.max_value = Veri.gereken_xp(int(k.seviye))
	x.value = int(k.xp)
	x.show_percentage = false
	x.custom_minimum_size.y = 12
	x.add_theme_stylebox_override("background", Arayuz.kutu(Color("171a38"), 6, Cizim.KONTUR, 2, 0))
	x.add_theme_stylebox_override("fill", Arayuz.kutu(Color("7de08a"), 6, Cizim.KONTUR, 2, 0))
	v.add_child(x)
	var pu := Control.new()
	pu.custom_minimum_size.y = 84
	pu.draw.connect(func():
		for j in 4:
			var y := 15.0 + j * 20.0
			Cizim.yazi(pu, Vector2(0, y), Veri.PUAN_ADI[j], 14, Color("cfd4f2"), false, 0)
			for q in 5:
				pu.draw_style_box(Arayuz.kutu_d([Color("ff7a5e"), Color("7de08a"), Color("ffd34d"), Color("6fc4ff")][j] if q < int(h.puan[j]) else Color("20244a"), 4, Cizim.KONTUR, 2, 0), Rect2(112 + q * 31, y - 11, 28, 13)))
	v.add_child(pu)
	v.add_child(Arayuz.etiket(h.acik, 15, Color("e8eaff"), true))
	v.add_child(Arayuz.etiket("%s: %s" % [h.beceri, h.beceri_acik], 15, Color("a9e3f7"), true))
	v.add_child(Arayuz.etiket("%s: %s" % [h.ozel, h.ozel_acik], 15, Color("ffd08a"), true))
	pc.add_child(v)
	return pc

func _canta() -> Control:
	if not Kayit.veri.acik.has(_bakilan):
		return _kilitli()
	var id: String = Kayit.veri.secili
	var tip: String = Veri.KAHRAMANLAR[id].silah_tipi
	var su_an := Kayit.silahi(id)
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.add_child(Arayuz.etiket("%s için silahlar" % Veri.KAHRAMANLAR[id].ad, 24, Arayuz.VURGU))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l := VBoxContainer.new()
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 14)
	var liste: Array = [Veri.baslangic_silahi(tip)]
	for s in Kayit.veri.canta:
		if s.tip == tip:
			liste.append(s)
	liste.sort_custom(func(a, b): return float(a.guc) > float(b.guc))
	for s in liste:
		var kart := Arayuz.silah_karti(s, su_an)
		var sag := VBoxContainer.new()
		if int(s.id) == int(su_an.id):
			sag.add_child(Arayuz.etiket("Elinde", 16, Color("7de08a")))
		else:
			sag.add_child(Arayuz.dugme("Kuşan", func():
				Kayit.kusan(id, int(s.id))
				_kur.call_deferred()))
			if int(s.id) != 0:
				sag.add_child(Arayuz.dugme("Sat (%d)" % Gelisim.satis_fiyati(s), func():
					Kayit.sat(int(s.id))
					Ses.cal("altin")
					_kur.call_deferred()))
		kart.add_child(sag)
		l.add_child(kart)
	sc.add_child(l)
	v.add_child(sc)
	pc.add_child(v)
	return pc

## Kostüm değişince kutucuktaki küçük portre de yenilenir.
func kostum_degisti(id: String) -> void:
	var b: Button = _kutucuklar[id]
	var yeni := _kutucuk(id)
	b.get_parent().add_child(yeni)
	b.get_parent().move_child(yeni, b.get_index())
	b.queue_free()
	_kur.call_deferred()

func _kilitli() -> Control:
	var h: Dictionary = Veri.KAHRAMANLAR[_bakilan]
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	var r := Control.new()
	r.custom_minimum_size.y = 120
	r.draw.connect(func(): Ikon.ciz(r, "kilit", r.size / 2, 52))
	v.add_child(r)
	var eksik := int(h.fiyat) - int(Kayit.veri.altin)
	for q in [["%s henüz katılmadı" % h.ad, 27, Arayuz.VURGU], ["Zindanlarda altın biriktirip onu ekibine al. Fiyatlar kahramanın gücüne göre.", 17, Color("dfe3ff")]]:
		var l := Arayuz.etiket(q[0], q[1], q[2], true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var b := Arayuz.simgeli("para", "Ekibe al: %d altın" % h.fiyat, func():
		if Kayit.kahraman_ac(_bakilan):
			Ses.cal("kilit_ac", 3, 0.0)
			Hikaye.sira(self)
			_kur.call_deferred())
	b.disabled = eksik > 0
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 22)
	v.add_child(b)
	if eksik > 0:
		var x := ProgressBar.new()
		x.max_value = h.fiyat
		x.value = int(Kayit.veri.altin)
		x.show_percentage = false
		x.custom_minimum_size = Vector2(320, 18)
		x.size_flags_horizontal = SIZE_SHRINK_CENTER
		x.add_theme_stylebox_override("background", Arayuz.kutu(Color("171a38"), 8, Cizim.KONTUR, 2, 0))
		x.add_theme_stylebox_override("fill", Arayuz.kutu(Color("ffc940"), 8, Cizim.KONTUR, 2, 0))
		v.add_child(x)
		var l := Arayuz.etiket("%d altın daha lazım" % eksik, 16, Color("ffe9a8"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	pc.add_child(v)
	return pc

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("2c2f63"))
	for i in 9:
		draw_circle(Vector2(i * size.x / 8.0, size.y + 40 + sin(t * 0.4 + i) * 12), 130, Color(0.55, 0.4, 0.62, 0.35))
	Cizim.yazi(self, Vector2(32, 54), "Kahramanlar", 34, Color("ffe9c4"), false, 8)
	Cizim.elips(self, Vector2(300, 44), 11, 11, Color("ffc940"))
	Cizim.yazi(self, Vector2(320, 51), str(int(Kayit.veri.altin)), 20, Color("ffe9a8"), false)
