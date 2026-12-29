extends Control
## Birlikte oyunun oda ekranı: oda kurma, ağdaki odaları görme, adresle katılma; odada kahraman ve bölüm seçimi.

signal geri
signal basla(bilgi: Dictionary)

var _govde: Control
var _uyari: Label
var _ad: LineEdit
var _adres: LineEdit
var _liste: VBoxContainer
var _hazir := false
var _baglaniyor := false
var _t := 0.0
var _imza := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Arayuz.tema()
	var k := Arayuz.kutu(Color("10132c"), 10, Cizim.KONTUR, 3, 10)
	theme.set_stylebox("normal", "LineEdit", k)
	theme.set_stylebox("focus", "LineEdit", Arayuz.kutu(Color("1a1e42"), 10, Arayuz.VURGU, 3, 10))
	_govde = CenterContainer.new()
	add_child(_govde)
	_govde.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_govde.offset_top = 84
	_govde.offset_bottom = -56
	_uyari = Arayuz.etiket("", 17, Color("ffb0a0"), true)
	_uyari.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_uyari)
	_uyari.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_uyari.offset_left = 120; _uyari.offset_right = -120
	_uyari.offset_top = -78; _uyari.offset_bottom = -14
	if Ag.ben and Ag.ben._kapandi:
		Ag.kapat()
		_uyari.text = "Oda sahibi ayrıldı."
	if Ag.ben:  # bölümden odaya dönüş
		_bagla(Ag.ben)
		Ag.ben.lobiye_don()
		Ag.ben.profil_yolla(false)
		_oda_kur()
	else:
		_giris_kur()

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	var a := Color("171a3e")
	var b := Color("3a2f63")
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PackedColorArray([a, a, b, b]))
	for i in 9:  # ağır ağır kayan bulutlar
		var x := fposmod(i * 211.0 + _t * (5.0 + i % 3 * 2.0), size.x + 400.0) - 200.0
		var y := size.y * (0.62 + 0.045 * (i % 5)) + 60.0
		for j in 4:
			draw_circle(Vector2(x + j * 52.0, y + 10.0 * sin(j * 2.0 + i)), 46.0 - 6.0 * absf(j - 1.5), Color(0.6, 0.55, 0.85, 0.09), true, -1, true)
	Cizim.yazi(self, Vector2(size.x / 2, 54), "Birlikte Oyna", 38, Color("ffe3b0"), true, 10)

func _temizle() -> void:
	for c in _govde.get_children():
		_govde.remove_child(c)
		c.queue_free()

func _baslik(ust: Control, metin: String) -> void:
	ust.add_child(Arayuz.etiket(metin, 23, Arayuz.VURGU))

func _kutu(gen: float) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = gen
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	return v

# ---------- giriş: oda kur ya da katıl ----------
func _giris_kur() -> void:
	_temizle()
	_imza = ""
	_baglaniyor = false
	var a := Ag.al()
	_bagla(a)
	var dinliyor := a.ara()
	var dis := VBoxContainer.new()
	dis.add_theme_constant_override("separation", 16)
	_govde.add_child(dis)
	var ust := HBoxContainer.new()
	ust.alignment = BoxContainer.ALIGNMENT_CENTER
	ust.add_theme_constant_override("separation", 12)
	ust.add_child(Arayuz.etiket("Adın", 19))
	_ad = LineEdit.new()
	_ad.max_length = AgProfil.AD_BOY
	_ad.custom_minimum_size.x = 260
	_ad.text = Kayit.veri.coop.ad
	_ad.placeholder_text = "Arkadaşların bunu görür"
	ust.add_child(_ad)
	dis.add_child(ust)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	dis.add_child(h)
	var sol := _kutu(400)
	h.add_child(sol.get_parent())
	_baslik(sol, "Oda kur")
	sol.add_child(Arayuz.etiket("Oyunu bu bilgisayar yürütür. Aynı evdeki ya da aynı ağdaki en çok üç arkadaşın katılabilir.", 16, Color("dfe3ff"), true))
	sol.add_child(Arayuz.etiket("Windows ilk seferde güvenlik duvarı izni sorabilir: özel ağlar için izin ver.", 14, Color("aab0dc"), true))
	var kb := Arayuz.dugme("Oda kur", _oda_ac)
	kb.add_theme_font_size_override("font_size", 23)
	sol.add_child(kb)
	var sag := _kutu(520)
	h.add_child(sag.get_parent())
	_baslik(sag, "Odaya katıl")
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 8)
	_liste.custom_minimum_size.y = 170
	sag.add_child(_liste)
	if not dinliyor:
		_uyari.text = "Ağdaki odalar kendiliğinden aranamıyor, adresle katılabilirsin."
	sag.add_child(Arayuz.etiket("Oda listede çıkmıyorsa oda sahibinin ekranındaki adresi yaz:", 15, Color("aab0dc"), true))
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 10)
	_adres = LineEdit.new()
	_adres.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_adres.placeholder_text = "192.168.1.20"
	_adres.max_length = 24
	_adres.text = Kayit.veri.coop.ip
	_adres.text_submitted.connect(func(q: String): _katil(q))
	s.add_child(_adres)
	s.add_child(Arayuz.dugme("Katıl", func(): _katil(_adres.text)))
	sag.add_child(s)
	var g := CenterContainer.new()
	g.add_child(Arayuz.dugme("Haritaya dön", _cik))
	dis.add_child(g)
	_liste_kur()

func _bagla(a: Ag) -> void:
	for q in [[a.lobi_degisti, _degisti], [a.hata, _koptu], [a.basla, _basla]]:
		if not (q[0] as Signal).is_connected(q[1]):
			(q[0] as Signal).connect(q[1])

func _ad_kaydet() -> void:
	var ad := _ad.text.strip_edges()
	Kayit.veri.coop.ad = AgProfil.ad_temizle(ad) if ad != "" else Veri.KAHRAMANLAR[Kayit.veri.secili].ad
	Kayit.kaydet()

func _oda_ac() -> void:
	_ad_kaydet()
	var a := Ag.ben
	a.aramayi_birak()
	var son: Dictionary = _acik_son()
	a.oda.secim = son
	var h := a.kur()
	if h != "":
		_uyari.text = h
		return
	_uyari.text = ""
	_oda_kur()

func _katil(adres: String) -> void:
	if _baglaniyor:
		return
	_ad_kaydet()
	var h := Ag.ben.katil(adres)
	if h != "":
		_uyari.text = h
		return
	Kayit.veri.coop.ip = adres.strip_edges().trim_suffix(":%d" % Ag.PORT)
	Kayit.kaydet()
	Ag.ben.aramayi_birak()
	_baglaniyor = true
	_uyari.text = ""
	_temizle()
	var v := _kutu(420)
	_govde.add_child(v.get_parent())
	_baslik(v, "Bağlanılıyor...")
	v.add_child(Arayuz.etiket(adres, 17))
	v.add_child(Arayuz.dugme("Vazgeç", _bastan))

func _bastan() -> void:
	Ag.kapat()
	_hazir = false
	_giris_kur()

func _koptu(metin: String) -> void:
	_bastan.call_deferred()
	_uyari.text = metin

func _cik() -> void:
	Ag.kapat()
	geri.emit()

func _liste_kur() -> void:
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	var l: Dictionary = Ag.ben.odalar if Ag.ben else {}
	if l.is_empty():
		_liste.add_child(Arayuz.etiket("Ağda oda aranıyor...", 17, Color("aab0dc")))
	for ad in l:
		var q: Dictionary = l[ad]
		var s := HBoxContainer.new()
		s.add_theme_constant_override("separation", 10)
		var e := VBoxContainer.new()
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.add_theme_constant_override("separation", 0)
		e.add_child(Arayuz.etiket("%s, %d/%d kişi" % [q.ad, q.sayi, Ag.EN_COK], 18))
		var alt := "%s, %s%d. bölüm" % [Veri.BOLGELER[q.bolge].ad, "zor " if q.zor else "", q.bolum]
		if not q.uyum:
			alt = "Sürümü farklı (%s), sende %s" % [q.surum, Ag.surum()]
		elif q.oyunda:
			alt = "Oyunda"
		e.add_child(Arayuz.etiket(alt, 14, Color("aab0dc") if q.uyum else Color("ffb0a0")))
		s.add_child(e)
		var d := Arayuz.dugme("Katıl", _katil.bind(ad))
		d.disabled = not q.uyum or q.oyunda or q.sayi >= Ag.EN_COK
		s.add_child(d)
		_liste.add_child(s)

# ---------- oda ----------
func _degisti() -> void:
	if Ag.ben == null:
		return
	if Ag.ben.es == null:
		if is_instance_valid(_liste) and _liste.is_inside_tree():
			_liste_kur()
		return
	_baglaniyor = false
	if not Ag.ben.oda.kisiler.is_empty():
		_oda_kur()

func _acik_son() -> Dictionary:
	var b: String = load("res://scripts/harita.gd")._son_ada
	if not Kayit.bolge_acik(b):
		b = "ayaz"
	return {"bolge": b, "bolum": mini(int(Kayit.veri.acilan.get(b, 1)), int(Veri.BOLGELER[b].bolum_sayisi)), "zor": false}

## Oda sahibinin açık bölümleri
func _en_cok(b: String, zor: bool) -> int:
	return Zor.acilan(b) if zor else maxi(1, int(Kayit.veri.acilan.get(b, 1)))

func _oda_kur() -> void:
	var a := Ag.ben
	var imza := str([a.oda, _hazir, Kayit.veri.secili])
	if imza == _imza:
		return
	_imza = imza
	_temizle()
	var sahip := a.kip == Ag.SUNUCU
	var dis := VBoxContainer.new()
	dis.add_theme_constant_override("separation", 12)
	_govde.add_child(dis)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	dis.add_child(h)
	for i in Ag.EN_COK:
		h.add_child(_yer(a.oda.kisiler[i] if i < a.oda.kisiler.size() else {}, i, sahip))
	var alt := _kutu(900)
	dis.add_child(alt.get_parent())
	var s: Dictionary = a.oda.secim
	if sahip:
		_secim_kur(alt, s)
	else:
		alt.add_child(Arayuz.etiket(_bolum_adi(s), 24, Arayuz.VURGU))
		alt.add_child(Arayuz.etiket("Bölümü oda sahibi seçer. Sıran gelmemiş bir bölüme konuk gidersen altın, elmas, tecrübe ve silah senindir, ilerlemen yerinde kalır.", 15, Color("aab0dc"), true))
		if a.oda.oyunda:
			alt.add_child(Arayuz.etiket("Oda sahibi henüz odaya dönmedi.", 15, Color("ffd9a0")))
	var d := HBoxContainer.new()
	d.alignment = BoxContainer.ALIGNMENT_CENTER
	d.add_theme_constant_override("separation", 14)
	dis.add_child(d)
	d.add_child(Arayuz.dugme("Odadan ayrıl" if not sahip else "Odayı kapat", _bastan))
	if sahip:
		var hepsi: bool = a.oda.kisiler.all(func(q): return q.hazir)
		var b := Arayuz.dugme("Başla!" if a.oda.kisiler.size() > 1 else "Arkadaş bekleniyor", func(): a.baslat())
		b.disabled = not hepsi or a.oda.kisiler.size() < 2
		b.add_theme_font_size_override("font_size", 24)
		d.add_child(b)
	else:
		var b := Arayuz.dugme("Hazırım" if not _hazir else "Hazır değilim", func():
			_hazir = not _hazir
			a.profil_yolla(_hazir)
			_oda_kur.call_deferred())
		b.add_theme_font_size_override("font_size", 24)
		d.add_child(b)
	if sahip:
		var ip: Array = Ag.adreslerim().slice(0, 3)
		dis.add_child(_orta(Arayuz.etiket("Adresin: %s" % (", ".join(ip) if not ip.is_empty() else "ağ bağlantısı görünmüyor"), 16, Color("b9f4ff"))))

func _orta(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _bolum_adi(s: Dictionary) -> String:
	var b: Dictionary = Veri.BOLGELER[s.bolge]
	var son := int(b.bolum_sayisi)
	if s.get("zor", false):
		return "%s, zor %d. bölüm" % [b.ad, int(s.bolum)]
	return "%s, %d. bölüm" % [b.ad, int(s.bolum)] if int(s.bolum) <= son else "%s, %d. kat" % [b.sonsuz, int(s.bolum) - son]

func _yer(k: Dictionary, i: int, sahip: bool) -> Control:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(228, 296)
	var dolu := not k.is_empty()
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Color("1a1e42", 0.92 if dolu else 0.5), 18, (Color("7de08a") if k.hazir else Color("e0b66a")) if dolu else Color("4a4f7a"), 4, 12))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	if not dolu:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(_orta(Arayuz.etiket("Boş yer", 18, Color("8d94c9"))))
		return pc
	var h: Dictionary = Veri.KAHRAMANLAR[k.kahraman]
	var p := Portre.yap(k.kahraman, k.silah, Vector2i(220, 220), false, false, str(k.get("kostum", "")))
	p.custom_minimum_size = Vector2(0, 150)
	v.add_child(p)
	v.add_child(_orta(Arayuz.etiket(k.ad, 21, Color.WHITE)))
	v.add_child(_orta(Arayuz.etiket("%s, seviye %d" % [h.ad, int(k.get("seviye", 1))], 16, (h.renk as Color).lightened(0.3))))
	var benim: bool = i == 0 if sahip else k.get("no") == Ag.ben.oda.get("ben")
	if benim and Kayit.veri.acik.size() > 1:
		var s := HBoxContainer.new()
		s.alignment = BoxContainer.ALIGNMENT_CENTER
		for q in [["sol", -1], ["sag", 1]]:
			var d := Arayuz.dugme("     ", _kahraman_degis.bind(q[1]))
			d.draw.connect(func(): Ikon.ciz(d, q[0], d.size / 2, 9))
			s.add_child(d)
			if q[1] < 0:
				s.add_child(Arayuz.etiket(" Kahraman ", 15))
		v.add_child(s)
	else:
		v.add_child(_orta(Arayuz.etiket("Oda sahibi" if i == 0 else ("Hazır" if k.hazir else "Hazırlanıyor"), 16, Color("7de08a") if k.hazir else Color("ffd9a0"))))
	return pc

func _kahraman_degis(y: int) -> void:
	var l: Array = Veri.KAHRAMANLAR.keys().filter(func(q): return Kayit.veri.acik.has(q))
	Kayit.veri.secili = l[posmod(l.find(Kayit.veri.secili) + y, l.size())]
	Kayit.kaydet()
	Ag.ben.profil_yolla(_hazir)

func _secim_kur(v: VBoxContainer, s: Dictionary) -> void:
	var a := Ag.ben
	var u := HBoxContainer.new()
	u.add_theme_constant_override("separation", 8)
	for id in Veri.BOLGELER:
		if Kayit.bolge_acik(id):
			u.add_child(_secenek(Veri.BOLGELER[id].ad, s.bolge == id, func(): a.sec(id, mini(_en_cok(id, s.zor), int(Veri.BOLGELER[id].bolum_sayisi)), s.zor)))
	if Zor.acik():
		var bos := Control.new()
		bos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		u.add_child(bos)
		u.add_child(_secenek("Zor", s.zor, func(): a.sec(s.bolge, mini(_en_cok(s.bolge, not s.zor), int(Veri.BOLGELER[s.bolge].bolum_sayisi)), not s.zor)))
	v.add_child(u)
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", 8)
	var son := int(Veri.BOLGELER[s.bolge].bolum_sayisi)
	var en := _en_cok(s.bolge, s.zor)
	for i in range(1, son + 1):
		var d := _secenek("%d. bölüm" % i, s.bolum == i, func(): a.sec(s.bolge, i, s.zor))
		d.disabled = i > en
		b.add_child(d)
	if not s.zor and en > son:  # sonsuz mod
		var kat := maxi(1, int(s.bolum) - son)
		b.add_child(_secenek("%s, %d. kat" % [Veri.BOLGELER[s.bolge].sonsuz, kat], s.bolum > son, func(): a.sec(s.bolge, son + kat, false)))
		for q in [["sol", -1], ["sag", 1]]:
			var d := Arayuz.dugme("     ", func(): a.sec(s.bolge, clampi(int(s.bolum) + q[1], son + 1, en), false))
			d.draw.connect(func(): Ikon.ciz(d, q[0], d.size / 2, 9))
			d.disabled = s.bolum <= son or int(s.bolum) + q[1] <= son or int(s.bolum) + q[1] > en
			b.add_child(d)
	v.add_child(b)
	v.add_child(Arayuz.etiket("Seçilen: %s. Kişi sayısı arttıkça canavarlar çoğalır ve dayanıklı olur." % _bolum_adi(s), 15, Color("aab0dc"), true))

func _secenek(metin: String, secili: bool, is_: Callable) -> Button:
	var d := Arayuz.dugme(metin, is_)
	var n := Arayuz.kutu(Arayuz.VURGU if secili else Color("8d94c9"), 12, Cizim.KONTUR, 3, 7)
	n.content_margin_left = 16; n.content_margin_right = 16
	d.add_theme_stylebox_override("normal", n)
	return d

func _basla(bilgi: Dictionary) -> void:
	basla.emit(bilgi)
