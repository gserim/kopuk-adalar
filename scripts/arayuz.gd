class_name Arayuz
## Ortak menü görünümü.

const KOYU := Color("23274f")
const ORTA := Color("363c73")
const VURGU := Color("ffb84d")

static func kutu(renk: Color, kose := 14, kenar := Color("1b1f3b"), kal := 3, ic := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = renk
	s.set_corner_radius_all(kose)
	s.border_color = kenar
	s.set_border_width_all(kal)
	s.set_content_margin_all(ic)
	return s

static var _kutular := {}
## Çizim içindir: aynı kutu her karede yeniden kurulmaz. Dönen kutuyu değiştirme.
static func kutu_d(renk: Color, kose := 14, kenar := Color("1b1f3b"), kal := 3, ic := 14) -> StyleBoxFlat:
	var a := Vector4i(renk.to_rgba32() - 0x80000000, kenar.to_rgba32() - 0x80000000, kose * 100 + kal, ic)
	if not _kutular.has(a):
		if _kutular.size() > 600:  # solan yazılar çok renk üretir
			_kutular.clear()
		_kutular[a] = kutu(renk, kose, kenar, kal, ic)
	return _kutular[a]

static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = Cizim.font()
	t.default_font_size = Cizim.boyut(18)
	var n := kutu(VURGU, 12, Cizim.KONTUR, 3, 10)
	n.content_margin_left = 20; n.content_margin_right = 20
	n.border_width_bottom = 6
	var h := n.duplicate(); h.bg_color = VURGU.lightened(0.25)
	var b := n.duplicate(); b.bg_color = VURGU.darkened(0.12); b.border_width_bottom = 3
	var d := n.duplicate(); d.bg_color = Color("6d7196")
	for v in [["normal", n], ["hover", h], ["pressed", b], ["disabled", d], ["focus", StyleBoxEmpty.new()]]:
		t.set_stylebox(v[0], "Button", v[1])
	for v in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(v, "Button", Cizim.KONTUR)
	t.set_color("font_disabled_color", "Button", Color("c3c6de"))
	t.set_stylebox("panel", "PanelContainer", kutu(KOYU, 18, Color("5a62a8"), 3, 22))
	return t

static func dugme(metin: String, is_: Callable) -> Button:
	var b := Button.new()
	Girdi.dugmeye(b, metin)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func():
		Ses.cal("tik")
		is_.call())
	canlandir(b)
	return b

## Üzerine gelince hafifçe büyüyen, ses çıkaran düğme.
static func canlandir(b: Button, oran := 1.045) -> void:
	b.resized.connect(func(): b.pivot_offset = b.size / 2)
	b.mouse_entered.connect(func():
		if not b.disabled:
			Ses.cal("uzerine", -4)
			b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b, "scale", Vector2.ONE * oran, 0.14))
	b.mouse_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))

## Solunda simge olan düğme.
static func simgeli(ad: String, metin: String, is_: Callable) -> Button:
	var b := dugme("      " + metin, is_)
	b.draw.connect(func(): Ikon.ciz(b, ad, Vector2(28, b.size.y / 2 - 1), 13))
	return b

## Ekranı kaplayan ayar penceresi (ayarlar.gd).
static func ayarlar(ust: Node) -> void:
	Ayarlar.ac(ust)

static func etiket(metin: String, boy := 18, renk := Color.WHITE, sar := false) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", Cizim.boyut(boy))
	l.add_theme_color_override("font_color", renk)
	if sar:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func ozellik_yazisi(s: Dictionary) -> String:
	var n: PackedStringArray = []
	for o in s.ozellikler:
		n.append("%s: %s" % [Veri.OZELLIKLER[o].ad, Veri.OZELLIKLER[o].acik])
	return "\n".join(n)

## Silahın çizimini, adını, gücünü ve özelliklerini gösteren kart.
static func silah_karti(s: Dictionary, simdiki: Dictionary) -> HBoxContainer:
	var kap := HBoxContainer.new()
	kap.add_theme_constant_override("separation", 16)
	var r := Control.new()
	r.custom_minimum_size = Vector2(96, 78)
	var renk: Color = Veri.NADIRLIK[int(s.nadirlik)].renk
	r.draw.connect(func():
		r.draw_style_box(kutu(renk.darkened(0.62), 12, renk, 3), Rect2(Vector2.ZERO, r.size))
		if s.tip == "cekic":
			Cizim.basla(r, r.size / 2 + Vector2(-14, 12), Vector2.ONE * 1.15, -0.6)
		elif s.tip == "yay":
			Cizim.basla(r, r.size / 2 + Vector2(-4, 0), Vector2.ONE * 1.05)
		elif s.tip in ["simit", "usturlap"]:
			Cizim.basla(r, r.size / 2 + Vector2(-5 if s.tip == "simit" else -4, 0), Vector2.ONE * 1.1, -0.5 if s.tip == "usturlap" else 0.0)
		elif s.tip == "yatagan":
			Cizim.basla(r, r.size / 2 + Vector2(-15, 10), Vector2.ONE * 1.2, -0.6)
		elif s.tip == "ney":
			Cizim.basla(r, r.size / 2 + Vector2(-22, 13), Vector2.ONE * 1.3, -0.55)
		elif s.tip == "kapak":
			Cizim.basla(r, r.size / 2 + Vector2(-7, 0), Vector2.ONE * 1.25)
		else:
			Cizim.basla(r, r.size / 2 + Vector2(-12, 2), Vector2.ONE * 1.25, -0.2)
		Cizim.silah(r, s)
		Cizim.bitir(r))
	kap.add_child(r)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 1)
	v.add_child(etiket(s.ad + Gelisim.arti_yazi(s), 20, renk, true))
	var fark := roundi((float(s.guc) / float(simdiki.guc) - 1.0) * 100)
	var ek := ""
	if int(s.id) != int(simdiki.id):
		ek = "  (elindekine göre %s%%%d)" % ["+" if fark >= 0 else "−", absi(fark)]
	v.add_child(etiket("%s, güç %.2f%s" % [Veri.NADIRLIK[int(s.nadirlik)].ad, float(s.guc), ek], 15, Color("cfd4f2"), true))
	var oz := ozellik_yazisi(s)
	if oz != "":
		v.add_child(etiket(oz, 15, Color("a6f0c6"), true))
	GelisimEkrani.kart_eki(v, s)
	kap.add_child(v)
	return kap
