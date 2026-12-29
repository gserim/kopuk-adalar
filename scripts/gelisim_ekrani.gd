class_name GelisimEkrani
extends Control
## Demirci, iksirci, hayvan bakıcısı ve yetenek ekranlarının ortak gövdesi: arka plan, başlık, para şeridi, geri düğmesi.
## Alt sınıf kur() içinde _govde'yi doldurur; bir şey değişince yenile() çağırır.

signal geri
const ZEMIN := Color("3a2b52")
var geri_yazi := "Haritaya dön"
var baslik := ""
var soz := ""  # ekranın sahibinin söylediği cümle
var t := 0.0
var _govde: HBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Arayuz.tema()
	_govde = HBoxContainer.new()
	add_child(_govde)
	_govde.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28)
	_govde.offset_top = 92
	_govde.add_theme_constant_override("separation", 18)
	var b := Arayuz.dugme(geri_yazi, func(): geri.emit())
	add_child(b)
	b.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 22)
	b.grow_horizontal = GROW_DIRECTION_BEGIN
	_yeniden()

func kur() -> void:
	pass

func yenile() -> void:
	_yeniden.call_deferred()

func _yeniden() -> void:
	for c in _govde.get_children():
		_govde.remove_child(c)
		c.queue_free()
	kur()

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), ZEMIN)
	for i in 11:  # alt kenarda kilim dişleri
		var x := i * size.x / 10.0
		for j in 3:
			var g := size.x / 20.0 * (1.0 - j * 0.3)
			draw_colored_polygon(PackedVector2Array([Vector2(x - g, size.y), Vector2(x, size.y - 88 + j * 30), Vector2(x + g, size.y)]), [Color("6e3f63"), Color("8f5560"), Color("c07a5a")][j] * Color(1, 1, 1, 0.45))
	Cizim.yazi(self, Vector2(32, 56), baslik, 34, Color("ffe9c4"), false, 8)
	var x := 32.0 + Cizim.gen(baslik, 34) + 34.0
	for q in [["para", int(Kayit.veri.altin), Color("ffe9a8")], ["elmas", int(Kayit.veri.elmas), Color("b9f4ff")], ["hurda", int(Kayit.veri.hurda), Color("d8dce8")]]:
		if q[0] == "hurda":
			hurda_ciz(self, Vector2(x, 45), 12)
		else:
			Ikon.ciz(self, q[0], Vector2(x, 45), 14)
		Cizim.yazi(self, Vector2(x + 19, 52), str(q[1]), 20, q[2], false)
		x += 42.0 + Cizim.gen(str(q[1]), 20)
	if soz != "":
		Cizim.yazi(self, Vector2(x + 14, 51), "“%s”" % soz, 16, Color("f0dcc8"), false, 4)

# ---------- ortak parçalar ----------
## Açık kahramanlar arasında sıradaki (kolda L1/R1).
static func yandaki(id: String, y: int) -> String:
	var l: Array = Veri.KAHRAMANLAR.keys().filter(func(q): return Kayit.veri.acik.has(q))
	return l[posmod(l.find(id) + y, l.size())]

static func panel(renk := Arayuz.KOYU, kenar := Color("8a6aa8"), ic := 16) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(renk, 18, kenar, 3, ic))
	return pc

static func kutu_dikey(ara := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", ara)
	return v

static func kutu_yatay(ara := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", ara)
	return h

static func ara_bosluk() -> Control:
	var c := Control.new()
	c.size_flags_vertical = SIZE_EXPAND_FILL
	c.mouse_filter = MOUSE_FILTER_IGNORE
	return c

static func cizim(boy: Vector2, ciz: Callable) -> Control:
	var c := Control.new()
	c.custom_minimum_size = boy
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(func(): ciz.call(c))
	return c

## Seviye noktaları; esikler dolunca yıldıza döner.
static func noktalar(n: int, en: int, renk: Color, esikler := []) -> Control:
	return cizim(Vector2(0, 22), func(c: Control):
		var g := minf(24.0, c.size.x / en)
		for i in en:
			var m := Vector2(g * (i + 0.5), 11)
			if esikler.has(i + 1):
				Cizim.yildiz(c, m, 9.5, renk if i < n else Color("3c3a63"))
			else:
				Cizim.elips(c, m, 6, 6, renk if i < n else Color("3c3a63"), 2.0))

static func hurda_ciz(k: CanvasItem, m: Vector2, r: float) -> void:
	Cizim.sekil(k, PackedVector2Array([m + Vector2(-r, -r * 0.1), m + Vector2(-r * 0.4, -r * 0.85), m + Vector2(r * 0.5, -r * 0.6), m + Vector2(r, r * 0.2), m + Vector2(r * 0.2, r * 0.85), m + Vector2(-r * 0.6, r * 0.7)]), Color("8f98ad"), 2.0)
	k.draw_line(m + Vector2(-r * 0.4, -r * 0.4), m + Vector2(r * 0.3, r * 0.3), Color("d5dbe8"), 2.0, true)
	k.draw_circle(m + Vector2(r * 0.35, -r * 0.1), r * 0.2, Cizim.KONTUR)

## Yuvarlak karınlı, mantarlı iksir şişesi. m merkez, r yarıçap.
static func sise(k: CanvasItem, m: Vector2, r: float, renk: Color, dolu := true) -> void:
	var c := Color("dfeaf5")
	Cizim.elips(k, m + Vector2(0, r * 0.25), r * 0.74, r * 0.7, Color(c, 0.35) if dolu else Color("2f3158"), maxf(1.5, r * 0.09))
	Cizim.sekil(k, PackedVector2Array([m + Vector2(-r * 0.24, -r * 0.32), m + Vector2(-r * 0.24, -r * 0.78), m + Vector2(r * 0.24, -r * 0.78), m + Vector2(r * 0.24, -r * 0.32)]), c if dolu else Color("454878"), maxf(1.5, r * 0.09))
	if not dolu:
		return
	var n := PackedVector2Array()
	for i in 17:
		n.append(m + Vector2(0, r * 0.25) + Vector2(cos(PI * i / 16.0) * r * 0.63, sin(PI * i / 16.0) * r * 0.59))
	k.draw_colored_polygon(n, renk)
	k.draw_circle(m + Vector2(-r * 0.2, r * 0.48), r * 0.09, renk.lightened(0.6))
	k.draw_circle(m + Vector2(r * 0.16, r * 0.62), r * 0.06, renk.lightened(0.6))
	k.draw_line(m + Vector2(-r * 0.42, r * 0.02), m + Vector2(-r * 0.24, -r * 0.16), Color.WHITE, r * 0.1, true)
	Cizim.sekil(k, PackedVector2Array([m + Vector2(-r * 0.2, -r * 0.74), m + Vector2(-r * 0.16, -r * 1.02), m + Vector2(r * 0.16, -r * 1.02), m + Vector2(r * 0.2, -r * 0.74)]), Color("b07a4a"), maxf(1.5, r * 0.08))

## Silah kartının altına efsane etkisini yazar (arayuz.gd çağırır).
static func kart_eki(v: VBoxContainer, s: Dictionary) -> void:
	if s.has("efsane") and Gelisim.EFSANELER.has(s.efsane):
		var e: Dictionary = Gelisim.EFSANELER[s.efsane]
		var l := Arayuz.etiket("%s: %s" % [e.ad, e.acik], 15, Color("ffc56b"), true)
		l.custom_minimum_size.x = 220
		v.add_child(l)

## Zindan göstergesindeki iksir kemeri (hud.gd çağırır). sol: ilk gözün merkezi
static func kemer_ciz(h: Control, o, sol: Vector2) -> void:
	for i in o.kemer.size():
		var k: Dictionary = o.kemer[i]
		if k.id == "":
			continue
		var p := sol + Vector2(i * 62.0, 0)
		var v: Dictionary = Gelisim.IKSIRLER[k.id]
		var var_mi: bool = int(k.adet) > 0
		h.draw_circle(p, 26, Color("05071a"), true, -1, true)
		h.draw_circle(p, 23.5, Color("e0b66a") if var_mi else Color("5c6288"), true, -1, true)
		h.draw_circle(p, 20, (v.renk as Color).darkened(0.7) if var_mi else Color("20244a"), true, -1, true)
		sise(h, p + Vector2(0, 1), 15, v.renk, var_mi)
		if o.iksir_t.has(k.id):
			h.draw_arc(p, 24, -PI / 2, -PI / 2 + TAU * clampf(float(o.iksir_t[k.id]) / float(v.sure), 0.0, 1.0), 32, v.renk, 4.0, true)
		var ara := float(o.gel.get("iksir_ara_t", 0.0)) / Gelisim.IKSIR_ARA
		if var_mi and ara > 0.0:
			h.draw_circle(p, 20, Color(0.03, 0.04, 0.12, 0.6 * minf(1.0, ara + 0.3)), true, -1, true)
		if int(k.adet) > 1:
			Cizim.yazi(h, p + Vector2(17, -10), "x%d" % int(k.adet), 13, Color.WHITE, true, 5)
		Girdi.ciz(h, "iksir%d" % (i + 1), p + Vector2(0, 26), 9.5)
