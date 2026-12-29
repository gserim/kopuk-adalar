extends GelisimEkrani
## İksirci: altınla iksir alınır, kemerin iki gözüne takılır. Zindanda 1 ve 2 ile içilir.

func _ready() -> void:
	baslik = "İksirci"
	if soz == "":
		soz = "Kokusuna bakma, işine bak evlat."
	super()

func kur() -> void:
	var iz := GridContainer.new()
	iz.columns = 3
	iz.size_flags_horizontal = SIZE_EXPAND_FILL
	iz.size_flags_vertical = SIZE_EXPAND_FILL
	iz.add_theme_constant_override("h_separation", 14 if Cizim.yazi_boyu == 0 else 8)
	iz.add_theme_constant_override("v_separation", 14)
	for id in Gelisim.IKSIRLER:
		iz.add_child(_kart(id))
	_govde.add_child(iz)
	_govde.add_child(_kemer())

func _kart(id: String) -> Control:
	var q: Dictionary = Gelisim.IKSIRLER[id]
	var pc := panel(Arayuz.KOYU, (q.renk as Color).darkened(0.35), 14)
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	pc.size_flags_vertical = SIZE_EXPAND_FILL
	var v := kutu_dikey(6)
	var h := kutu_yatay(10)
	h.add_child(cizim(Vector2(92, 108), func(c: Control): sise(c, c.size / 2 + Vector2(0, 6), 47, q.renk)))
	var y := kutu_dikey(2)
	y.size_flags_horizontal = SIZE_EXPAND_FILL
	y.alignment = BoxContainer.ALIGNMENT_CENTER
	y.add_child(Arayuz.etiket(q.ad, 20, (q.renk as Color).lightened(0.25), true))
	y.add_child(Arayuz.etiket("Çantanda: %d" % Gelisim.iksir_sayisi(id), 15, Color("cfd4f2")))
	h.add_child(y)
	v.add_child(h)
	v.add_child(Arayuz.etiket(q.acik, 15, Color("e8eaff"), true))
	v.add_child(ara_bosluk())
	var alt := kutu_yatay(8)
	var b := Arayuz.dugme("Al (%d altın)" % int(q.fiyat), func():
		if Gelisim.iksir_al(id):
			Ses.cal("sise", 2)
			yenile())
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.disabled = int(Kayit.veri.altin) < int(q.fiyat)
	alt.add_child(b)
	for i in Gelisim.KEMER_GOZ:
		var takili: bool = Kayit.veri.kemer[i] == id
		var g := Arayuz.dugme(str(i + 1), func():
			Gelisim.kemere_tak(i, "" if takili else id)
			yenile())
		g.tooltip_text = "Kemerin %d. gözü" % (i + 1)
		if takili:
			for ad in ["normal", "hover", "pressed"]:
				var k := Arayuz.kutu(Color("7de08a"), 12, Cizim.KONTUR, 3, 10)
				k.content_margin_left = 20; k.content_margin_right = 20
				k.border_width_bottom = 6
				g.add_theme_stylebox_override(ad, k)
		alt.add_child(g)
	v.add_child(alt)
	pc.add_child(v)
	return pc

func _kemer() -> Control:
	var pc := panel(Color("4a3224"), Color("d9a05a"), 18)
	pc.custom_minimum_size.x = 262
	var v := kutu_dikey(10)
	v.add_child(Arayuz.etiket("Kemerin", 24, Arayuz.VURGU))
	for i in Gelisim.KEMER_GOZ:
		var id: String = Kayit.veri.kemer[i]
		var k := panel(Color("2c1c18"), Color("8f6238"), 10)
		var h := kutu_yatay(10)
		h.add_child(cizim(Vector2(62, 84), func(c: Control):
			sise(c, c.size / 2 + Vector2(0, 2), 32, Gelisim.IKSIRLER[id].renk if id != "" else Color.WHITE, id != "" and Gelisim.iksir_sayisi(id) > 0)
			c.draw_style_box(Arayuz.kutu_d(Color("f2ead8"), 6, Color("05071a"), 2, 0), Rect2(0, 0, 22, 20))
			Cizim.yazi(c, Vector2(11, 15), str(i + 1), 14, Color("23274f"), true, 0)))
		var y := kutu_dikey(2)
		y.alignment = BoxContainer.ALIGNMENT_CENTER
		y.size_flags_horizontal = SIZE_EXPAND_FILL
		y.add_child(Arayuz.etiket(Gelisim.IKSIRLER[id].ad if id != "" else "Boş göz", 17, Color.WHITE, true))
		if id != "":
			var n := Gelisim.iksir_sayisi(id)
			y.add_child(Arayuz.etiket("Zindana %d tane iner" % mini(n, Gelisim.KEMER_ADET) if n > 0 else "Bitti, yenisini al", 14, Color("e0c8a8") if n > 0 else Color("ff9a8a"), true))
		h.add_child(y)
		k.add_child(h)
		v.add_child(k)
	v.add_child(ara_bosluk())
	v.add_child(Arayuz.etiket("Şişelerin yanındaki 1 ve 2 düğmeleri onu kemerine takar.\n\nZindanda 1 ve 2 tuşlarıyla içersin. Her göz en çok %d şişe taşır. İçmediğin iksir çantanda kalır." % Gelisim.KEMER_ADET, 15, Color("ecd9c0"), true))
	pc.add_child(v)
	return pc
