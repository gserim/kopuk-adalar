class_name HaritaEk
## Haritanın zor mod, sonsuz kat seçimi, Günlük düğmesi ve kamp sohbeti ekleri. harita.gd buradan çağırır.

static var _kat := {}  # ada -> sonsuz modda seçili kat

static func gunluk_dugmesi(h) -> Button:
	var b := Arayuz.simgeli("kitap", "Günlük", func(): h.gunluk.emit())
	b.draw.connect(func(): load("res://scripts/gunluk.gd").rozet(b, load("res://scripts/gunluk.gd").yeni_sayisi()))
	return b

## Harita açılınca: başarımları gözden geçirir, sohbet balonunu kurar.
static func kur(h) -> void:
	Basarim.denetle()
	if not Zor.acik():
		Zor.secili = false
	var b := Arayuz.simgeli("konus", "Sohbet", func():
		var l := Hikaye.sohbetler()
		if not l.is_empty():
			Hikaye.oynat(h, l[0]).bitti.connect(func(): kur_sonra(h)))
	b.name = "Sohbet"
	b.visible = false
	b.add_theme_font_size_override("font_size", 15)
	h._harita_ui.add_child(b)
	kur_sonra(h)

static func kur_sonra(h) -> void:
	Basarim.denetle()
	var b: Button = h._harita_ui.get_node("Sohbet")
	b.visible = Hikaye.acik() and not Hikaye.sohbetler().is_empty()
	b.reset_size()

## Balonu kamptaki kahramanın başının üstünde tutar.
static func adim(h) -> void:
	var b: Button = h._harita_ui.get_node_or_null("Sohbet")
	if b and b.visible:
		var p: Vector2 = h._kam.unproject_position(h.KAMP + Vector3(0.1, 1.75, 0.4)) - Vector2(b.size.x / 2, b.size.y)
		p.y = minf(p.y, h._panel.position.y - b.size.y - 8.0)  # ada paneli kampı örtünce panelin üstüne çıkar
		b.position = p + Vector2(0, sin(h.t * 2.4) * 3.0)

## Ada panelinin üstüne Normal / Zor seçimi koyar. Zor seçiliyse bölümleri de kendisi dizer ve true döner.
static func panel(h, v: VBoxContainer) -> bool:
	var b: String = h.secili
	if not Zor.acik() or not Kayit.bolge_acik(b):
		return false
	var u := HBoxContainer.new()
	u.add_theme_constant_override("separation", 8)
	var ad := v.get_child(0) as Label  # ada adıyla aynı satırda dursun
	v.remove_child(ad)
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	u.add_child(ad)
	for q in [[false, "Normal", "kilic"], [true, "Zor", "zor"]]:
		var d := Arayuz.simgeli(q[2], q[1], func():
			Zor.secili = q[0]
			h._panel_kur.call_deferred())
		var n := Arayuz.kutu(Arayuz.VURGU if Zor.secili == q[0] else Color("8d94c9"), 12, Cizim.KONTUR, 3, 5)
		n.content_margin_left = 16; n.content_margin_right = 16
		d.add_theme_stylebox_override("normal", n)
		u.add_child(d)
	v.add_child(u)
	v.move_child(u, 0)
	if not Zor.secili:
		return false
	v.get_child(1).visible = false  # adanın tanıtım yazısının yerini koşullar alır
	var acilan := Zor.acilan(b)
	for i in 3:
		var k: String = Zor.ADA[b][i]
		var s := HBoxContainer.new()
		s.add_theme_constant_override("separation", 10)
		var r := Control.new()
		r.custom_minimum_size = Vector2(30, 30)
		r.draw.connect(func(): Ikon.ciz(r, Zor.KOSULLAR[k].ikon, Vector2(15, 17), 13))
		s.add_child(r)
		var l := Arayuz.etiket("%s (%s): %s" % [Zor.KOSULLAR[k].ad, ["her bölüm", "2. ve 3. bölüm", "3. bölüm"][i], Zor.acik_yazi(k, b)], 15, Color("e8eaff"), true)
		l.custom_minimum_size.x = 560
		s.add_child(l)
		v.add_child(s)
	var a := HBoxContainer.new()
	a.add_theme_constant_override("separation", 10)
	a.set_meta("odak_ilk", true)
	for i in range(1, 4):
		var bitti := Zor.bolum_bitti(b, i)
		var d := Arayuz.simgeli("tik" if bitti else ("zor" if i <= acilan else "kilit"), "Zor %d. bölüm" % i, func(): h.gir.emit(b, i))
		d.disabled = i > acilan
		a.add_child(d)
	v.add_child(a)
	var od: Array = Kostum.LISTE.keys().filter(func(k): return Kostum.LISTE[k].kaynak.get("zor", "") == b)
	var yazi := "Boss sandığından en az Destansı silah çıkar, ilk geçişte bol elmas verir."
	if not od.is_empty() and not Kostum.var_mi(od[0]):
		yazi += " 3. bölüm ödülü: %s için %s kostümü." % [Veri.KAHRAMANLAR[Kostum.LISTE[od[0]].kim].ad, Kostum.LISTE[od[0]].ad]
	var y := Arayuz.etiket(yazi, 14, Color("ffd9a0"), true)
	y.custom_minimum_size.x = 600
	v.add_child(y)
	return true

## Sonsuz mod açıksa: kat seçimi ve o katın koşulu.
static func sonsuz(h, v: VBoxContainer) -> void:
	var b: String = h.secili
	var son := int(Veri.BOLGELER[b].bolum_sayisi)
	var en := int(Kayit.veri.acilan.get(b, 1)) - son
	if not Kayit.bolge_acik(b) or en < 1:
		return
	var kat := clampi(int(_kat.get(b, en)), 1, en)
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 10)
	for q in [["sol", -1], ["sag", 1]]:
		var d := Arayuz.dugme("     ", func():
			_kat[b] = clampi(kat + q[1], 1, en)
			if _kat[b] == en:
				_kat.erase(b)  # en derin kat seçiliyse yeni kat açılınca da onu göster
			h._panel_kur.call_deferred())
		d.draw.connect(func(): Ikon.ciz(d, q[0], d.size / 2, 10))
		d.disabled = kat + q[1] < 1 or kat + q[1] > en
		s.add_child(d)
	var g := Arayuz.simgeli(Veri.BOLGELER[b].sonsuz_ikon, "%s, %d. kat" % [Veri.BOLGELER[b].sonsuz, kat], func(): h.gir.emit(b, son + kat))
	s.add_child(g)
	s.move_child(g, 1)
	v.add_child(s)
	for k in Zor.sonsuz_kosullari(b, kat):
		var l := Arayuz.etiket("%s: %s" % [Zor.KOSULLAR[k].ad, Zor.acik_yazi(k, b)], 15, Color("ffd9a0"), true)
		l.custom_minimum_size.x = 600
		v.add_child(l)
	var r := Rekor.kat(b)
	if r > 0:
		v.add_child(Arayuz.etiket("Rekorun: %d. kat" % r, 15, Color("b9f4ff")))
