extends Control
## Market: evcil hayvanlar elmasla, silah kutuları altın veya elmasla alınır. Gerçek para yok.

signal geri
var geri_yazi := "Haritaya dön"
var t := 0.0
var _rng := RandomNumberGenerator.new()
var _govde: VBoxContainer
var _kutu := {}  # açılış animasyonu {t, silah, acildi}
var _ortu: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Arayuz.tema()
	_rng.randomize()
	_govde = VBoxContainer.new()
	_govde.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28)
	_govde.offset_top = 84
	_govde.add_theme_constant_override("separation", 16)
	add_child(_govde)
	var b := Arayuz.dugme(geri_yazi, func(): geri.emit())
	b.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 22)
	b.grow_horizontal = GROW_DIRECTION_BEGIN
	add_child(b)
	_kur()

func _kur() -> void:
	for c in _govde.get_children():
		_govde.remove_child(c)
		c.queue_free()
	var ust := HBoxContainer.new()
	ust.size_flags_vertical = SIZE_EXPAND_FILL
	ust.add_theme_constant_override("separation", 16)
	for id in Veri.HAYVANLAR:
		ust.add_child(_hayvan(id))
	_govde.add_child(ust)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 16)
	var ad: String = Veri.KAHRAMANLAR[Kayit.veri.secili].ad
	alt.add_child(_kutu_karti("Tahta kutu", "%s için rastgele bir silah." % ad, Color("c98b3a"), "Aç (%d altın)" % Veri.KUTU_FIYATI, int(Kayit.veri.altin) >= Veri.KUTU_FIYATI, _ac.bind(0)))
	alt.add_child(_kutu_karti("Elmaslı kutu", "%s için en az Nadir bir silah." % ad, Color("5fd3f5"), "Aç (%d elmas)" % Veri.ELMAS_KUTU, int(Kayit.veri.elmas) >= Veri.ELMAS_KUTU, _ac.bind(1)))
	_govde.add_child(alt)

func _hayvan(id: String) -> Control:
	var h: Dictionary = Veri.HAYVANLAR[id]
	var var_mi: bool = Kayit.veri.hayvanlar.has(id)
	var yaninda: bool = Kayit.veri.hayvan == id
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.ORTA if yaninda else Arayuz.KOYU, 18, Arayuz.VURGU if yaninda else Color("5a62a8"), 4 if yaninda else 3, 16))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var p := Portre.yap(id, {}, Vector2i(400, 400))
	p.custom_minimum_size = Vector2(0, 176)
	if var_mi:
		GelisimGorunum.sus_tak(p.fig, mini(9, Gelisim.hayvan_seviyesi(id)))
	v.add_child(p)
	v.add_child(Arayuz.etiket(h.ad, 25, h.renk))
	v.add_child(Arayuz.etiket(h.tur, 15, Color("cfd4f2"), true))
	v.add_child(Arayuz.etiket(h.acik, 15, Color("e8eaff"), true))
	var bos := Control.new()
	bos.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(bos)
	var b: Button
	if var_mi:
		b = Arayuz.dugme("Dinlendir" if yaninda else "Yanına al", func():
			Kayit.veri.hayvan = "" if yaninda else id
			Kayit.kaydet()
			_kur.call_deferred())
	else:
		b = Arayuz.dugme("Al (%d elmas)" % h.fiyat, func():
			if int(Kayit.veri.elmas) >= int(h.fiyat):
				Kayit.veri.elmas = int(Kayit.veri.elmas) - int(h.fiyat)
				Kayit.veri.hayvanlar.append(id)
				Kayit.veri.hayvan = id
				Kayit.kaydet()
				Ses.cal("elmas", 3)
				_kur.call_deferred())
		b.disabled = int(Kayit.veri.elmas) < int(h.fiyat)
	v.add_child(b)
	pc.add_child(v)
	return pc

func _kutu_karti(ad: String, yazi: String, renk: Color, dugme: String, olur: bool, is_: Callable) -> Control:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.KOYU, 18, Color("5a62a8"), 3, 14))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var r := Control.new()
	r.custom_minimum_size = Vector2(96, 84)
	r.draw.connect(func():
		Cizim.sandik(r, Vector2(48, 78), 1.35, renk, 0.0, 0.0)
		Cizim.bitir(r))
	h.add_child(r)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Arayuz.etiket(ad, 22, renk.lightened(0.2)))
	v.add_child(Arayuz.etiket(yazi, 15, Color("e8eaff"), true))
	h.add_child(v)
	var b := Arayuz.dugme(dugme, is_)
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.disabled = not olur
	h.add_child(b)
	pc.add_child(h)
	return pc

func _ac(sans: int) -> void:
	var para := "altin" if sans == 0 else "elmas"
	var fiyat := Veri.KUTU_FIYATI if sans == 0 else Veri.ELMAS_KUTU
	if not _kutu.is_empty() or int(Kayit.veri[para]) < fiyat:
		return
	Kayit.veri[para] = int(Kayit.veri[para]) - fiyat
	var tip: String = Veri.KAHRAMANLAR[Kayit.veri.secili].silah_tipi
	var s := Veri.silah_uret(_rng, tip, Kayit.en_zor(), sans)
	Kayit.silah_ekle(s)
	_kutu = {"t": 0.0, "silah": s, "acildi": false}
	_ortu = Control.new()
	_ortu.draw.connect(_ortu_ciz)
	add_child(_ortu)
	_ortu.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _ortu_ciz() -> void:
	_ortu.draw_rect(Rect2(Vector2.ZERO, _ortu.size), Color(0.07, 0.08, 0.2, 0.82))
	var renk: Color = Veri.NADIRLIK[int(_kutu.silah.nadirlik)].renk
	var ac := clampf((_kutu.t - 0.9) * 4.0, 0.0, 1.0)
	Cizim.sandik(_ortu, _ortu.size / 2 + Vector2(0, -30), 2.4, renk if ac > 0.0 else Color("ffc940"), ac, 0.0, _kutu.t if ac <= 0.0 else 0.0)
	Cizim.bitir(_ortu)

func _process(dt: float) -> void:
	t += dt
	queue_redraw()
	if not _kutu.is_empty():
		_kutu.t += dt
		_ortu.queue_redraw()
		if _kutu.t > 0.9 and not _kutu.acildi:
			_kutu.acildi = true
			Ses.cal("sandik")
			var pc := PanelContainer.new()
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 14)
			var id: String = Kayit.veri.secili
			v.add_child(Arayuz.silah_karti(_kutu.silah, Kayit.silahi(id)))
			var h := HBoxContainer.new()
			h.alignment = BoxContainer.ALIGNMENT_CENTER
			h.add_theme_constant_override("separation", 12)
			h.add_child(Arayuz.dugme("Kuşan", func():
				Kayit.kusan(id, int(_kutu.silah.id))
				_kapat.call_deferred()))
			h.add_child(Arayuz.dugme("Çantaya koy", func(): _kapat.call_deferred()))
			v.add_child(h)
			pc.add_child(v)
			pc.custom_minimum_size.x = 520
			_ortu.add_child(pc)
			pc.reset_size()
			pc.reset_size.call_deferred()  # sarılan yazıların boyu ancak yerleşince belli olur
			pc.position = Vector2((size.x - pc.size.x) / 2, size.y / 2 + 6)

func _kapat() -> void:
	_ortu.queue_free()
	_kutu = {}
	_kur()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("2c2f63"))
	for i in 9:
		draw_circle(Vector2(i * size.x / 8.0, size.y + 40 + sin(t * 0.4 + i) * 12), 130, Color(0.55, 0.4, 0.62, 0.35))
	Cizim.yazi(self, Vector2(32, 54), "Market", 34, Color("ffe9c4"), false, 8)
	Cizim.elips(self, Vector2(200, 44), 11, 11, Color("ffc940"))
	Cizim.yazi(self, Vector2(220, 51), str(int(Kayit.veri.altin)), 20, Color("ffe9a8"), false)
	Cizim.elmas(self, Vector2(304, 44), 12)
	Cizim.yazi(self, Vector2(323, 51), str(int(Kayit.veri.elmas)), 20, Color("b9f4ff"), false)
	Cizim.yazi(self, Vector2(400, 50), "Elmas boss'lardan ve sandıklardan çıkar", 16, Color("cfd4f2"), false, 4)
