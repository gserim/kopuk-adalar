extends GelisimEkrani
## Hayvan bakıcısı: elmasla hayvan alma ve büyütme. 3, 5, 8 ve 10. seviyede görünüş, 5 ve 10'da yetenek değişir.

func _ready() -> void:
	baslik = "Hayvan Bakıcısı"
	if soz == "":
		soz = "Kaşı kulağının arkasını, seni bırakmaz!"
	super()

func kur() -> void:
	for id in Veri.HAYVANLAR:
		_govde.add_child(_kart(id))

func _kart(id: String) -> Control:
	var h: Dictionary = Veri.HAYVANLAR[id]
	var benim: bool = Kayit.veri.hayvanlar.has(id)
	var yaninda: bool = Kayit.veri.hayvan == id
	var sev := Gelisim.hayvan_seviyesi(id)
	var pc := panel(Arayuz.ORTA if yaninda else Arayuz.KOYU, Arayuz.VURGU if yaninda else Color("8a6aa8"), 14)
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	pc.custom_minimum_size.x = 280
	var v := kutu_dikey(5)
	var p := Portre.yap(id, {}, Vector2i(400, 340))
	p.custom_minimum_size = Vector2(0, 158 if Cizim.yazi_boyu == 0 else 120)
	if benim:
		GelisimGorunum.sus_tak(p.fig, sev)
		if id in ["kul", "isil"]:  # başındaki halka kadraja sığsın
			p.fig.scale *= 0.68
			p.fig.position.y = 0.12
	else:
		p.modulate = Color(0.55, 0.55, 0.72)
	v.add_child(p)
	v.add_child(Arayuz.etiket("%s%s" % [h.ad, ", seviye %d" % sev if benim else ""], 22, h.renk))
	if benim:
		v.add_child(noktalar(sev, Gelisim.HAYVAN_EN_COK, h.renk, Gelisim.HAYVAN_ESIK))
	else:
		v.add_child(Arayuz.etiket(h.tur, 15, Color("cfd4f2"), true))
	v.add_child(Arayuz.etiket(h.acik, 15, Color("e8eaff"), true))
	for i in 2:
		var acik: bool = benim and sev >= int(Gelisim.HAYVAN_ESIK[i])
		v.add_child(Arayuz.etiket("Seviye %d: %s" % [Gelisim.HAYVAN_ESIK[i], Gelisim.HAYVAN_GELISIM[id][i]], 14, Color("ffd98a") if acik else Color("9d9ac4"), true))
	v.add_child(ara_bosluk())
	if not benim:
		var b := Arayuz.dugme("Al (%d elmas)" % h.fiyat, func():
			if int(Kayit.veri.elmas) >= int(h.fiyat):
				Kayit.veri.elmas = int(Kayit.veri.elmas) - int(h.fiyat)
				Kayit.veri.hayvanlar.append(id)
				Kayit.veri.hayvan = id
				Kayit.kaydet()
				Ses.cal("elmas", 3)
				yenile())
		b.disabled = int(Kayit.veri.elmas) < int(h.fiyat)
		v.add_child(b)
	else:
		if sev < Gelisim.HAYVAN_EN_COK:
			var f := Gelisim.hayvan_bedeli(sev)
			var b := Arayuz.dugme("Büyüt (%d elmas)" % f, func():
				if Gelisim.hayvan_gelistir(id):
					Ses.cal("seviye", 1)
					yenile())
			b.disabled = int(Kayit.veri.elmas) < f
			v.add_child(b)
			v.add_child(Arayuz.etiket("Hasar x%.2f  →  x%.2f" % [Gelisim.hayvan_carpani(sev), Gelisim.hayvan_carpani(sev + 1)], 14, Color("a6f0c6")))
		else:
			v.add_child(Arayuz.etiket("Tam büyüdü, hasar x%.2f" % Gelisim.hayvan_carpani(sev), 16, Color("ffd98a")))
		v.add_child(Arayuz.dugme("Dinlendir" if yaninda else "Yanına al", func():
			Kayit.veri.hayvan = "" if yaninda else id
			Kayit.kaydet()
			yenile()))
	pc.add_child(v)
	return pc
