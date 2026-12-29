extends GelisimEkrani
## Yetenek ağacı: her kahraman seviye başına bir puan alır. Üç kat vardır; üst katlar harcanan puanla açılır.

const YERLER := {  # düğümlerin ağaçtaki yeri (0..1)
	"kol": Vector2(0.16, 0.83), "kok": Vector2(0.84, 0.83), "cevik": Vector2(0.11, 0.51), "cosku": Vector2(0.89, 0.51),
}
const OZGUN := [Vector2(0.5, 0.79), Vector2(0.36, 0.47), Vector2(0.64, 0.47), Vector2(0.3, 0.15), Vector2(0.7, 0.15)]
const DALLAR := [[0, 1], [0, 2], [1, 3], [2, 4]]
var _kahraman := ""
var _secili := ""
var _parla := {}

func _ready() -> void:
	baslik = "Yetenekler"
	_kahraman = Kayit.veri.secili
	set_meta("sekme", func(y: int):
		_kahraman = GelisimEkrani.yandaki(_kahraman, y)
		_secili = ""
		yenile())
	super()

func kur() -> void:
	if _secili == "" or Gelisim.dugum(_kahraman, _secili).is_empty():
		_secili = Gelisim.AGAC[_kahraman][0].id
	_govde.add_child(_liste())
	_govde.add_child(_agac())
	_govde.add_child(_bilgi())

func _liste() -> Control:
	var pc := panel(Arayuz.KOYU, Color("8a6aa8"), 10)
	pc.custom_minimum_size.x = 176
	var v := kutu_dikey(6)
	for id in Veri.KAHRAMANLAR:
		if not Kayit.veri.acik.has(id):
			continue
		var b := Arayuz.dugme("", func():
			_kahraman = id
			_secili = ""
			yenile())
		b.custom_minimum_size.y = 50
		for q in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(q, Arayuz.kutu(Arayuz.ORTA if q != "normal" or id == _kahraman else Color("2a2650"), 12, Arayuz.VURGU if id == _kahraman else Color("6a5a98"), 3, 4))
		var p := Gelisim.puan(id)
		b.draw.connect(func():
			Cizim.yazi(b, Vector2(14, 24), Veri.KAHRAMANLAR[id].ad, 17, Veri.KAHRAMANLAR[id].renk, false, 5)
			Cizim.yazi(b, Vector2(14, 41), "seviye %d" % int(Kayit.kahraman(id).seviye), 12, Color("cfd4f2"), false, 3)
			if p > 0:
				Cizim.elips(b, Vector2(b.size.x - 22, b.size.y / 2), 13, 13, Color("7de08a"), 2.0)
				Cizim.yazi(b, Vector2(b.size.x - 22, b.size.y / 2 + 5), str(p), 14, Cizim.KONTUR, true, 0))
		v.add_child(b)
	pc.add_child(v)
	return pc

func _yer(d: Dictionary) -> Vector2:
	if YERLER.has(d.id):
		return YERLER[d.id]
	return OZGUN[Gelisim.AGAC[_kahraman].find(d)]

## Yaşlı bir ağaç: kökler altta, her düğüm dala bağlanmış bir halka.
func _agac() -> Control:
	var pc := panel(Color("241f42"), Veri.KAHRAMANLAR[_kahraman].renk.darkened(0.25), 0)
	pc.size_flags_horizontal = SIZE_EXPAND_FILL
	var c := Control.new()
	pc.add_child(c)
	var y := Gelisim.yetenekler(_kahraman)
	var renk: Color = Veri.KAHRAMANLAR[_kahraman].renk
	var harcanan := Gelisim.harcanan(_kahraman, y)
	c.draw.connect(func():
		var s := c.size
		for k in 3:  # katlar
			var ust := s.y * (0.66 - k * 0.32)
			var acik: bool = harcanan >= int(Gelisim.KAT_ESIGI[k])
			c.draw_rect(Rect2(4, maxf(4.0, ust), s.x - 8, s.y * (0.32 if k > 0 else 0.34) - 6), Color(renk, 0.09) if acik else Color(0, 0, 0, 0.22))
			if not acik:
				Ikon.ciz(c, "kilit", Vector2(s.x / 2 - 74, ust + 20), 9)
				Cizim.yazi(c, Vector2(s.x / 2 - 58, ust + 25), "%d puan daha harca" % (int(Gelisim.KAT_ESIGI[k]) - harcanan), 14, Color("c9c2ea"), false, 4)
		var dal := func(a: Vector2, b: Vector2, kal: float, r: Color):
			var n := PackedVector2Array()
			var o := Vector2((a.x + b.x) / 2.0 + (b.x - a.x) * 0.2, (a.y + b.y) / 2.0 + 14)
			for i in 15:
				var u := i / 14.0
				n.append(a.lerp(o, u).lerp(o.lerp(b, u), u))
			c.draw_polyline(n, Color("120e26"), kal + 6.0, true)
			c.draw_polyline(n, r, kal, true)
		var kabuk := Color("6b4a3c")
		var l: Array = Gelisim.AGAC[_kahraman]
		dal.call(Vector2(s.x * 0.5, s.y * 1.0), OZGUN[0] * s, 26.0, kabuk)
		for ad in YERLER:
			dal.call(Vector2(s.x * 0.5, s.y * (0.97 if ad in ["kol", "kok"] else 0.72)), YERLER[ad] * s, 9.0, renk.darkened(0.15) if int(y.get(ad, 0)) > 0 else kabuk)
		for q in DALLAR:
			dal.call(OZGUN[q[0]] * s, OZGUN[q[1]] * s, 15.0 if q[0] == 0 else 10.0, renk.darkened(0.15) if int(y.get(l[q[1]].id, 0)) > 0 else kabuk)
		for q in DALLAR:  # yapraklar
			for i in 5:
				var p: Vector2 = (OZGUN[q[0]] as Vector2).lerp(OZGUN[q[1]], 0.25 + i * 0.13) * s
				Cizim.elips(c, p + Vector2.from_angle(i * 2.4 + q[1]) * 21, 9, 5, Color("5fae62") if int(y.get(l[q[1]].id, 0)) > 0 else Color("43405f"), 1.5, i * 1.3 + sin(t + i) * 0.1))
	c.resized.connect(func():
		for b in c.get_children():
			b.position = (b.get_meta("yer") as Vector2) * c.size - b.size / 2)
	for d in Gelisim.dugumler(_kahraman):
		c.add_child(_dugum(d, y, renk, harcanan))
	return pc

func _dugum(d: Dictionary, y: Dictionary, renk: Color, harcanan: int) -> Button:
	var n := int(y.get(d.id, 0))
	var ortak: bool = YERLER.has(d.id)
	var yr := 29.0 if ortak else 36.0
	var b := Button.new()
	b.focus_mode = FOCUS_NONE
	b.name = d.id
	b.size = Vector2(150, yr * 2 + 26)
	b.set_meta("yer", _yer(d))
	for q in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	var acik: bool = harcanan >= int(Gelisim.KAT_ESIGI[int(d.kat)])
	var alinir := Gelisim.ogrenilir(_kahraman, d, int(Kayit.kahraman(_kahraman).seviye), y)
	b.draw.connect(func():
		var m := Vector2(b.size.x / 2, yr)
		if d.id == _secili:
			b.draw_arc(m, yr + 6 + sin(t * 4.0), 0, TAU, 40, Color.WHITE, 3.0, true)
		if alinir:
			b.draw_circle(m, yr + 4 + sin(t * 3.0) * 2.0, Color(0.49, 0.88, 0.54, 0.35), true, -1, true)
		var pr := float(_parla.get(d.id, 0.0))
		if pr > 0.0:
			b.draw_circle(m, yr + 30 * (1.0 - pr), Color(renk.lightened(0.4), pr * 0.6), true, -1, true)
		b.draw_circle(m, yr, Cizim.KONTUR, true, -1, true)
		b.draw_circle(m, yr - 3, Color("ffd98a") if n >= int(d.en) else (renk if n > 0 else (Color("8a84b8") if acik else Color("4b4772"))), true, -1, true)
		b.draw_circle(m, yr - 7, renk.darkened(0.55) if n > 0 else Color("2a2548"), true, -1, true)
		Ikon.ciz(b, d.ikon, m, yr * 0.56, Ikon.B if acik else Color("8f8ab4"))
		if not acik:
			b.draw_circle(m, yr - 7, Color(0.1, 0.08, 0.2, 0.55), true, -1, true)
		if int(d.en) > 1:
			b.draw_style_box(Arayuz.kutu_d(Color("171331"), 8, Cizim.KONTUR, 2, 0), Rect2(m + Vector2(yr * 0.35, yr * 0.42), Vector2(34, 19)))
			Cizim.yazi(b, m + Vector2(yr * 0.35 + 17, yr * 0.42 + 14), "%d/%d" % [n, d.en], 12, Color.WHITE, true, 3)
		Cizim.yazi(b, Vector2(m.x, yr * 2 + 18), d.ad, 14, Color.WHITE if acik else Color("a9a4cc"), true, 5))
	b.pressed.connect(func():
		Ses.cal("tik")
		_secili = d.id
		yenile())
	b.mouse_entered.connect(func(): Ses.cal("uzerine", -4))
	return b

func _bilgi() -> Control:
	var d := Gelisim.dugum(_kahraman, _secili)
	var y := Gelisim.yetenekler(_kahraman)
	var n := int(y.get(d.id, 0))
	var harcanan := Gelisim.harcanan(_kahraman, y)
	var pc := panel(Arayuz.KOYU, Arayuz.VURGU, 18)
	pc.custom_minimum_size.x = 286
	var v := kutu_dikey(10)
	v.add_child(Arayuz.etiket(Veri.KAHRAMANLAR[_kahraman].ad, 26, Veri.KAHRAMANLAR[_kahraman].renk))
	v.add_child(Arayuz.etiket("%d yetenek puanın var" % Gelisim.puan(_kahraman), 17, Color("7de08a") if Gelisim.puan(_kahraman) > 0 else Color("cfd4f2")))
	var k := panel(Color("2a2650"), Color("6a5a98"), 14)
	var kv := kutu_dikey(8)
	kv.add_child(Arayuz.etiket(d.ad, 22, Color("ffe3b0"), true))
	kv.add_child(Arayuz.etiket(d.acik, 16, Color("e8eaff"), true))
	kv.add_child(Arayuz.etiket("Aşama %d/%d" % [n, d.en] if int(d.en) > 1 else ("Öğrenildi" if n > 0 else "Bedeli: %d puan" % d.bedel), 15, Color("ffd98a") if n > 0 else Color("cfd4f2")))
	k.add_child(kv)
	v.add_child(k)
	var b := Arayuz.dugme("Öğren (%d puan)" % d.bedel, func():
		if Gelisim.ogren(_kahraman, _secili):
			Ses.cal("tel_dokun", 1, 0.03)
			_parla[_secili] = 1.0
			yenile())
	b.name = "ogren"
	b.disabled = not Gelisim.ogrenilir(_kahraman, d, int(Kayit.kahraman(_kahraman).seviye), y)
	if n >= int(d.en):
		b.text = "Tamamlandı"
	v.add_child(b)
	if b.disabled and n < int(d.en):
		var esik := int(Gelisim.KAT_ESIGI[int(d.kat)])
		v.add_child(Arayuz.etiket("Bu kat için ağaca %d puan daha harca." % (esik - harcanan) if harcanan < esik else "Puanın yetmiyor. Her seviye bir puan verir.", 14, Color("ffb9a0"), true))
	v.add_child(ara_bosluk())
	var f := Gelisim.sifirla_bedeli(_kahraman, y)
	var s := Arayuz.dugme("Sıfırla (%d altın)" % f, func():
		if Gelisim.sifirla(_kahraman):
			Ses.cal("kilit_ac")
			yenile())
	s.disabled = harcanan == 0 or int(Kayit.veri.altin) < f
	v.add_child(s)
	v.add_child(Arayuz.etiket("Sıfırlayınca bütün puanların geri gelir.", 14, Color("aab0dc"), true))
	pc.add_child(v)
	return pc

func _process(dt: float) -> void:
	super(dt)
	for ad in _parla.keys():
		_parla[ad] -= dt * 1.6
		if _parla[ad] <= 0.0:
			_parla.erase(ad)
	for c in _govde.get_children():
		if c.get_index() == 1:
			c.get_child(0).queue_redraw()
			for b in c.get_child(0).get_children():
				b.queue_redraw()
