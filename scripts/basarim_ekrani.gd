extends VBoxContainer
## Günlük'teki Başarımlar sayfası.

signal degisti
var _liste: GridContainer
var _baslik: Label
var _hepsi: Button

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var u := HBoxContainer.new()
	u.add_theme_constant_override("separation", 16)
	add_child(u)
	_baslik = Arayuz.etiket("", 20, Color("ffe9c4"))
	_baslik.size_flags_horizontal = SIZE_EXPAND_FILL
	u.add_child(_baslik)
	_hepsi = Arayuz.simgeli("kupa", "Hepsinin ödülünü al", func():
		for id in Basarim.LISTE:
			Basarim.odul_al(id)
		Ses.cal("sandik")
		_doldur.call_deferred())
	u.add_child(_hepsi)
	_liste = GridContainer.new()
	_liste.columns = 2
	_liste.add_theme_constant_override("h_separation", 12)
	_liste.add_theme_constant_override("v_separation", 10)
	add_child(load("res://scripts/gunluk.gd").kaydirma(_liste))
	_doldur()

func _doldur() -> void:
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	var l: Array = Basarim.LISTE.keys()
	# önce ödülü bekleyenler, sonra sürenler, en sonda alınmışlar
	var sira := func(id): return 0 if Basarim.bitti(id) and not Basarim.alindi(id) else (2 if Basarim.alindi(id) else 1)
	var yer := {}
	for i in l.size():
		yer[l[i]] = sira.call(l[i]) * 100 + i
	l.sort_custom(func(p, q): return yer[p] < yer[q])
	for id in l:
		_liste.add_child(_kart(id))
	var b := l.filter(func(id): return Basarim.bitti(id)).size()
	_baslik.text = "%d / %d başarım tamam" % [b, l.size()]
	_hepsi.visible = Basarim.alinacak() > 1
	degisti.emit()

func _kart(id: String) -> Control:
	var q: Dictionary = Basarim.LISTE[id]
	var bitti := Basarim.bitti(id)
	var alindi := Basarim.alindi(id)
	var h := Basarim.hedef(id)
	var n := h if bitti else mini(Basarim.deger(id), h)
	var c := Control.new()
	c.custom_minimum_size.y = 84
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.draw.connect(func():
		var kenar := Color("ffb84d") if bitti and not alindi else (Color("4f8a62") if alindi else Color("5a62a8"))
		c.draw_style_box(Arayuz.kutu_d(Color("1a1e42") if not bitti else Color("2a3158"), 14, kenar, 3, 0), Rect2(Vector2.ZERO, c.size))
		c.draw_circle(Vector2(44, 42), 27, Color("ffb84d") if bitti else Color("363c73"), true, -1, true)
		Ikon.ciz(c, q.ikon, Vector2(44, 42), 17)
		if alindi:
			Ikon.ciz(c, "tik", Vector2(66, 62), 12)
		Cizim.yazi(c, Vector2(86, 27), q.ad, 19, Color("ffe9c4") if bitti else Color.WHITE, false, 4)
		Cizim.yazi(c, Vector2(86, 47), q.acik, 14, Color("cfd4f2"), false, 0)
		if bitti:
			Cizim.yazi(c, Vector2(86, 70), Basarim.odul_yazisi(id) + (" (alındı)" if alindi else ""), 15, Color("9fd8ae") if alindi else Color("ffe9a8"), false, 3)
		else:
			var g := 170.0
			c.draw_style_box(Arayuz.kutu_d(Color("10132c"), 6, Color("05071a"), 2, 0), Rect2(86, 57, g, 15))
			if n > 0:
				c.draw_style_box(Arayuz.kutu_d(Color("7de08a"), 4, Color("7de08a"), 0, 0), Rect2(88, 59, maxf(6.0, (g - 4) * float(n) / h), 11))
			Cizim.yazi(c, Vector2(86 + g / 2, 70), "%d/%d" % [n, h], 12, Color.WHITE, true, 4)
			Cizim.yazi(c, Vector2(86 + g + 12, 70), Basarim.odul_yazisi(id), 14, Color("aab0dc"), false, 3))
	if bitti and not alindi:
		var b := Arayuz.dugme("Al", func():
			if Basarim.odul_al(id):
				Ses.cal("elmas" if q.has("elmas") else "sandik")
				_doldur.call_deferred())
		c.add_child(b)
		b.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT, PRESET_MODE_MINSIZE, 14)
		b.grow_horizontal = GROW_DIRECTION_BEGIN
		b.grow_vertical = GROW_DIRECTION_BOTH
	return c
