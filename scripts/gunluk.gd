extends Control
## Günlük: hikâye sahneleri, canavarlar, başarımlar ve sonsuz mod rekorları tek ekranda, dört sayfada.

signal geri
const SAYFALAR := [["hikaye", "Hikâye", "kitap"], ["canavar", "Canavarlar", "goz"], ["basarim", "Başarımlar", "kupa"], ["rekor", "Rekorlar", "girdap"]]
static var _son := "hikaye"
var sayfa := ""
var t := 0.0
var _govde: Control
var _sekme := {}
var _bakilan := ""  # canavar sayfasında seçili canavar
var _ada := "ayaz"

## Harita düğmesindeki sayı: okunmamış sahne ve alınmamış ödül.
static func yeni_sayisi() -> int:
	return Kayit.veri.hikaye_yeni.size() + Basarim.alinacak()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Arayuz.tema()
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 10)
	ust.position = Vector2(212, 22)
	add_child(ust)
	for q in SAYFALAR:
		var b := Arayuz.simgeli(q[2], q[1], func(): ac(q[0]))
		ust.add_child(b)
		_sekme[q[0]] = b
		b.draw.connect(func():
			var n: int = Kayit.veri.hikaye_yeni.size() if q[0] == "hikaye" else (Basarim.alinacak() if q[0] == "basarim" else 0)
			rozet(b, n))
	var g := Arayuz.dugme("Haritaya dön", func(): geri.emit())
	g.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 22)
	g.grow_horizontal = GROW_DIRECTION_BEGIN
	add_child(g)
	_govde = Control.new()
	_govde.set_meta("odak_ilk", true)
	add_child(_govde)
	_govde.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28)
	_govde.offset_top = 88
	Basarim.denetle()
	set_meta("sekme", func(y: int):
		var l := SAYFALAR.map(func(q): return q[0])
		ac(l[posmod(l.find(sayfa) + y, l.size())]))
	ac(_son)

## Düğmenin köşesine küçük kırmızı sayı çizer.
static func rozet(b: Control, n: int) -> void:
	if n <= 0:
		return
	var p := Vector2(b.size.x - 5, 5)
	b.draw_circle(p, 13, Color("05071a"), true, -1, true)
	b.draw_circle(p, 11, Color("e8434e"), true, -1, true)
	Cizim.yazi(b, p + Vector2(0, 6), str(mini(n, 99)), 15, Color.WHITE, true, 0)

func ac(s: String) -> void:
	sayfa = s
	_son = s
	for q in _sekme:
		var sec: bool = q == s
		_sekme[q].add_theme_stylebox_override("normal", _sekme_kutu(Arayuz.VURGU if sec else Color("8d94c9")))
	for c in _govde.get_children():
		_govde.remove_child(c)
		c.queue_free()
	var k: Control
	match s:
		"hikaye": k = _hikaye()
		"canavar": k = _canavarlar()
		"basarim": k = load("res://scripts/basarim_ekrani.gd").new()
		_: k = _rekorlar()
	_govde.add_child(k)
	k.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if s == "basarim":
		k.degisti.connect(func(): _sekme.basarim.queue_redraw())

func _sekme_kutu(renk: Color) -> StyleBoxFlat:
	var n := Arayuz.kutu(renk, 12, Cizim.KONTUR, 3, 10)
	n.content_margin_left = 20; n.content_margin_right = 20
	n.border_width_bottom = 6
	return n

static func kaydirma(ic: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = SIZE_EXPAND_FILL
	sc.size_flags_horizontal = SIZE_EXPAND_FILL
	ic.size_flags_horizontal = SIZE_EXPAND_FILL
	var pay := MarginContainer.new()  # kaydırma çubuğu içeriğin üstüne binmesin
	pay.add_theme_constant_override("margin_right", 14)
	pay.size_flags_horizontal = SIZE_EXPAND_FILL
	pay.add_child(ic)
	sc.add_child(pay)
	return sc

# ---------- hikâye ----------
func _hikaye() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	for tur in ["ana", "katilim", "sohbet"]:
		var pc := PanelContainer.new()
		pc.size_flags_horizontal = SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.KOYU, 18, Color("5a62a8"), 3, 16))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		pc.add_child(v)
		v.add_child(Arayuz.etiket(VeriHikaye.ANLATIM[tur], 22, Arayuz.VURGU))
		var l := VBoxContainer.new()
		l.add_theme_constant_override("separation", 8)
		for id in VeriHikaye.SAHNELER:
			if VeriHikaye.SAHNELER[id].tur == tur:
				l.add_child(_sahne_satiri(id, tur))
		v.add_child(kaydirma(l))
		h.add_child(pc)
	return h

func _sahne_satiri(id: String, tur: String) -> Control:
	var goruldu: bool = Hikaye.gorulen(id) or (tur == "sohbet" and Hikaye.hazir(id))
	var kim: String = id.get_slice("_", 1) if tur != "ana" else ""
	var ad: String = VeriHikaye.SAHNELER[id].ad if goruldu else "Henüz yaşanmadı"
	if kim != "" and goruldu:
		ad = "%s: %s" % [Veri.KAHRAMANLAR[kim].ad, ad]
	elif tur == "sohbet":
		ad = "%s ile iki bölüm bitir" % Veri.KAHRAMANLAR[kim].ad
	elif tur == "katilim":
		ad = "%s ekibe katılınca" % Veri.KAHRAMANLAR[kim].ad
	var b := Arayuz.simgeli(("zarf" if tur == "ana" else "konus") if goruldu else "kilit", ad, func():
		var o := Hikaye.oynat(self, id)
		o.bitti.connect(func():
			Basarim.denetle()
			if sayfa == "hikaye":
				ac.call_deferred("hikaye")))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.disabled = not goruldu
	b.add_theme_font_size_override("font_size", 16)
	if Kayit.veri.hikaye_yeni.has(id) or (tur == "sohbet" and goruldu and not Hikaye.gorulen(id)):
		b.draw.connect(func(): b.draw_circle(Vector2(b.size.x - 18, b.size.y / 2 - 1), 6, Color("e8434e"), true, -1, true))
	return b

# ---------- canavarlar ----------
## Canavarın yaşadığı adayı verideki havuzlardan bulur; hiçbir havuzda yoksa "".
static func yurdu(tur: String) -> String:
	for b in Veri.BOLGELER:
		if (Veri.BOLGELER[b].havuz as Array).has(tur) or Veri.BOLGELER[b].boss == tur:
			return b
	return "kizil" if tur == "cakilcik" else str(Veri.DUSMANLAR[tur].get("ada", ""))

func _canavarlar() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var gruplar: Array = Veri.BOLGELER.keys() + [""]
	for b in gruplar:
		var l: Array = Veri.DUSMANLAR.keys().filter(func(q): return yurdu(q) == b)
		if l.is_empty():
			continue
		l.sort_custom(func(p, q): return int(Veri.DUSMANLAR[p].get("boss", false)) < int(Veri.DUSMANLAR[q].get("boss", false)))
		if _bakilan == "":
			_bakilan = l[0]
		v.add_child(Arayuz.etiket(Veri.BOLGELER[b].ad if b != "" else "Yolda karşılaşılanlar", 18, Arayuz.VURGU))
		var g := HFlowContainer.new()
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 8)
		for tur in l:
			g.add_child(_canavar_kutusu(tur))
		v.add_child(g)
	h.add_child(kaydirma(v))
	h.add_child(_canavar_karti(_bakilan))
	return h

func _canavar_kutusu(tur: String) -> Control:
	var bilinir: bool = Kayit.veri.canavar.has(tur)
	var b := Button.new()
	b.focus_mode = FOCUS_NONE
	b.custom_minimum_size = Vector2(104, 104)
	var sec := tur == _bakilan
	for q in [["normal", 0.0], ["hover", 0.12], ["pressed", -0.1]]:
		b.add_theme_stylebox_override(q[0], Arayuz.kutu((Arayuz.ORTA if sec else Arayuz.KOYU).lightened(maxf(0.0, q[1])), 14, Arayuz.VURGU if sec else Color("5a62a8"), 4 if sec else 2, 4))
	var p := Portre.yap(tur, {}, Vector2i(200, 200), false, false)
	p.sigdir()
	b.add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 6)
	p.modulate = Color.WHITE if bilinir else Color(0.05, 0.06, 0.16)
	var r := Control.new()
	r.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(r)
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	r.draw.connect(func():
		if bilinir:
			Cizim.yazi(r, Vector2(r.size.x - 8 - 5.0 * str(int(Kayit.veri.canavar[tur])).length(), r.size.y - 9), str(int(Kayit.veri.canavar[tur])), 15, Color("ffe9a8"), true, 5)
		else:
			Cizim.yazi(r, r.size / 2 + Vector2(0, 14), "?", 40, Color("8d94c9"), true, 6))
	b.pressed.connect(func():
		Ses.cal("tik")
		_bakilan = tur
		ac.call_deferred("canavar"))
	return b

func _canavar_karti(tur: String) -> Control:
	var bilinir: bool = Kayit.veri.canavar.has(tur)
	var v: Dictionary = Veri.DUSMANLAR[tur]
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = 400
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.ORTA, 18, Arayuz.VURGU, 4, 20))
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 8)
	pc.add_child(k)
	var p := Portre.yap(tur, {}, Vector2i(620, 620))
	p.sigdir()
	p.custom_minimum_size = Vector2(0, 310)
	p.modulate = Color.WHITE if bilinir else Color(0.05, 0.06, 0.16)
	k.add_child(p)
	k.add_child(Arayuz.etiket(v.ad if bilinir else "Bilinmiyor", 30, Color("f0d6ff") if v.get("boss", false) else Color.WHITE))
	if not bilinir:
		k.add_child(Arayuz.etiket("Bu canavarla henüz karşılaşmadın.", 17, Color("cfd4f2"), true))
		return pc
	var b := yurdu(tur)
	var n := int(Kayit.veri.canavar[tur])
	k.add_child(Arayuz.etiket("%s%s" % ["Boss, " if v.get("boss", false) else "", Veri.BOLGELER[b].ad if b != "" else "her yerde çıkabilir"], 16, Color("aab0dc")))
	k.add_child(Arayuz.etiket("%d kez yendin" % n if n > 0 else "Henüz yenemedin", 18, Color("ffe9a8")))
	k.add_child(Arayuz.etiket(VeriHikaye.KAYITLAR.get(tur, VeriHikaye.KAYIT_YOK), 18, Color("e8eaff"), true))
	return pc

# ---------- rekorlar ----------
func _rekorlar() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	var sol := VBoxContainer.new()
	sol.add_theme_constant_override("separation", 10)
	sol.custom_minimum_size.x = 230
	for b in Veri.BOLGELER:
		var d := Arayuz.simgeli(Veri.BOLGELER[b].sonsuz_ikon, Veri.BOLGELER[b].ad, func():
			_ada = b
			ac.call_deferred("rekor"))
		d.add_theme_stylebox_override("normal", _sekme_kutu(Arayuz.VURGU if b == _ada else Color("8d94c9")))
		sol.add_child(d)
	h.add_child(sol)
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.KOYU, 18, Color("5a62a8"), 3, 20))
	h.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var bl: Dictionary = Veri.BOLGELER[_ada]
	var r := Rekor.ada(_ada)
	v.add_child(Arayuz.etiket(bl.sonsuz, 26, Arayuz.VURGU))
	if r.liste.is_empty():
		v.add_child(Arayuz.etiket("Burada kayıtlı iniş yok. %s'ın üçüncü bölümünü bitirince sonsuz mod açılır, her kahramanın en derin inişi buraya yazılır." % bl.ad if _ada == "ayaz" else "Burada kayıtlı iniş yok. Adanın üçüncü bölümünü bitirince sonsuz mod açılır, her kahramanın en derin inişi buraya yazılır.", 17, Color("dfe3ff"), true))
	else:
		var l := VBoxContainer.new()
		l.add_theme_constant_override("separation", 6)
		for i in r.liste.size():
			l.add_child(_rekor_satiri(i, r.liste[i]))
		v.add_child(kaydirma(l))
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 30)
	for on in ["", "z"]:
		var y: PackedStringArray = []
		for n in range(1, int(bl.bolum_sayisi) + 1):
			var s := float(r.sure.get(on + str(n), 0.0))
			if s > 0.0:
				y.append("%d. bölüm %s" % [n, Rekor.sure_yaz(s)])
		if not y.is_empty():
			alt.add_child(Arayuz.etiket("%s: %s" % ["En kısa süreler" if on == "" else "Zor mod", ",  ".join(y)], 16, Color("cfd4f2")))
	v.add_child(alt)
	if int(r.seri) > 0:
		v.add_child(Arayuz.etiket("En uzun seri: %d vuruş     Bir bölümde en çok hasar: %s" % [int(r.seri), Kosu._bin(float(r.hasar))], 16, Color("ffe9a8")))
	return h

func _rekor_satiri(i: int, q: Dictionary) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = 58
	var p := Portre.yap(q.kahraman, Kayit.silahi(q.kahraman), Vector2i(120, 120), true, false)
	c.add_child(p)
	p.position = Vector2(52, 1)
	p.size = Vector2(56, 56)
	c.draw.connect(func():
		c.draw_style_box(Arayuz.kutu_d(Color("1a1e42"), 12, [Color("ffc940"), Color("cfd6e6"), Color("d98a4a")][i] if i < 3 else Color("5a62a8"), 3, 0), Rect2(Vector2.ZERO, c.size))
		Cizim.yazi(c, Vector2(30, 37), str(i + 1), 24, Color.WHITE, true, 5)
		var h: Dictionary = Veri.KAHRAMANLAR[q.kahraman]
		Cizim.yazi(c, Vector2(122, 36), h.ad, 20, (h.renk as Color).lightened(0.25), false, 5)
		var x := 250.0
		for w in [["%d. kat" % int(q.kat), Color("b9f4ff")], [Rekor.sure_yaz(float(q.sure)), Color.WHITE], ["seri %d" % int(q.seri), Color("ffb84d")], ["%d canavar" % int(q.oldurulen), Color("cfd4f2")]]:
			Cizim.yazi(c, Vector2(x, 36), w[0], 18, w[1], false, 4)
			x += (c.size.x - 270.0) / 4.0)
	return c

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.physical_keycode == KEY_ESCAPE:
		geri.emit()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("2c2f63"))
	for i in 9:
		draw_circle(Vector2(i * size.x / 8.0, size.y + 40 + sin(t * 0.4 + i) * 12), 130, Color(0.55, 0.4, 0.62, 0.35))
	Cizim.yazi(self, Vector2(32, 56), "Günlük", 34, Color("ffe9c4"), false, 8)
