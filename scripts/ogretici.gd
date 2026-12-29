class_name Ogretici
extends Control
## İlk bölümdeki kısa öğretici. Her ipucu gerektiği anda çıkar, yapılınca kaybolur, bir daha gösterilmez.
## Yapılan adımlar Kayit.veri.ogretici listesinde durur; "bitti" hepsini kapatır. T tuşu öğreticiyi geçer.

const ADIMLAR := ["yuru", "saldir", "kac", "beceri", "ozel", "mangal", "sandik"]
static var zorla := false  # test: bot oynarken de göster

var z
var _simdi := ""
var _t := 0.0  # görünen ipucunun yaşı
var _bosta := 0.0
var _tamam := 0.0  # "Güzel!" yazısı
var _yurudu := 0.0
var _isaret_t := 9.0  # yakında son görülen saldırı uyarısından beri
var _ozel := 0.0
var _son := Vector2.INF

static func gerekli(zz) -> bool:
	return zz.bolge == "ayaz" and zz.bolum == 1 and not Kayit.veri.ogretici.has("bitti") and int(Kayit.veri.acilan.get("ayaz", 1)) <= 1 and (zz.bot == null or zorla)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func _unhandled_input(e: InputEvent) -> void:
	if Girdi.mi(e, "ipucu") and not z.durdu:
		_bitir()

func _bitir() -> void:
	if not Kayit.veri.ogretici.has("bitti"):
		Kayit.veri.ogretici.append("bitti")
		Kayit.kaydet()
	queue_free()

func _oldu(ad: String) -> bool:
	return Kayit.veri.ogretici.has(ad)

func _yapildi(ad: String) -> void:
	if _oldu(ad):
		return
	Kayit.veri.ogretici.append(ad)
	Kayit.kaydet()
	if ad == _simdi:
		_tamam = 0.9
		_simdi = ""
		Ses.cal("gorev", -8, 0.0)

func _process(dt: float) -> void:
	queue_redraw()
	if z.bitti:
		if z.ben().can > 0.0:
			_bitir()
		else:
			visible = false
		return
	visible = not z.durdu
	if z.durdu:
		return
	_t += dt
	_tamam = maxf(0.0, _tamam - dt)
	_isaret_t += dt
	var o = z.ben()
	for d in z.dusmanlar:
		if d.durum in ["hazir", "yuvarlan", "tepin", "kos"] and d.poz.distance_to(o.poz) < 280.0:
			_isaret_t = 0.0
	# yapılanlar
	if _son != Vector2.INF:
		_yurudu += o.poz.distance_to(_son)
	_son = o.poz
	if _yurudu > 130.0: _yapildi("yuru")
	if o.sal >= 0.0 and z.dusmanlar.any(func(d): return d.sars > 0.0): _yapildi("saldir")
	if o.kac_t > 0.0 and _isaret_t < 0.7: _yapildi("kac")
	if o.beceri_cd > 0.0: _yapildi("beceri")
	if _ozel >= 100.0 and o.ozel < 50.0: _yapildi("ozel")
	_ozel = o.ozel
	if z.mangallar.any(func(m): return m.yanik > 0.0): _yapildi("mangal")
	if z.sandiklar.any(func(s): return s.acildi): _yapildi("sandik")
	if ADIMLAR.all(func(a): return _oldu(a)):
		if _tamam <= 0.0:
			_bitir()
		return
	# sıradaki ipucu
	if _tamam > 0.0:
		return
	if _simdi != "" and not _gerek(_simdi):
		_bosta += dt
		if _bosta > 1.2:
			_simdi = ""
	else:
		_bosta = 0.0
	var yeni := ""
	for ad in ["yuru", "kac", "ozel", "saldir", "beceri", "sandik", "mangal"]:
		if not _oldu(ad) and _gerek(ad):
			yeni = ad
			break
	if yeni != "" and yeni != _simdi and (_simdi == "" or (yeni == "kac" and _t > 0.8)):
		_simdi = yeni
		_t = 0.0
		_bosta = 0.0
		Ses.cal("tik", -4)

func _gerek(ad: String) -> bool:
	var o = z.ben()
	var dovus: bool = not z.dusmanlar.is_empty()
	match ad:
		"yuru": return true
		"saldir": return _oldu("yuru") and dovus
		"kac": return _oldu("saldir") and dovus and (_isaret_t < 0.5 or _simdi == "kac")
		"beceri": return _oldu("saldir") and dovus and o.beceri_cd <= 0.0
		"ozel": return dovus and o.ozel >= 100.0
		"mangal":
			var m = _yakin(z.mangallar.filter(func(q): return q.yanik <= 0.0), 620.0)
			return _oldu("yuru") and m != null and (o.soguk > 35.0 or m.poz.distance_to(o.poz) < 190.0) and not dovus
		"sandik": return _yakin(z.sandiklar.filter(func(q): return not q.acildi), 300.0) != null and not dovus
	return false

func _yakin(l: Array, uz: float):
	var en = null
	for q in l:
		if q.poz.distance_to(z.ben().poz) < uz and (en == null or q.poz.distance_to(z.ben().poz) < en.poz.distance_to(z.ben().poz)):
			en = q
	return en

## [tuş yazısı, açıklama, gösterilecek yer]
func _icerik() -> Array:
	var v: Dictionary = Veri.KAHRAMANLAR[z.ben().id]
	match _simdi:
		"yuru": return ["yuru", "Yürü, kapıdan sıradaki odaya geç", Vector2.INF]
		"saldir": return ["saldir", "Çubuğu bırakırsan kendisi nişan alır, basılı tutup saldır" if Girdi.kol else "Fareyle nişan al, basılı tutup saldır", Vector2.INF]
		"kac": return ["kac", "Kırmızı işaret saldırıyı haber verir. Yön seçip içinden kaçın!", Vector2.INF]
		"beceri": return ["beceri", "%s: %s" % [v.beceri, v.beceri_acik], Vector2.INF]
		"ozel": return ["ozel", "Özel gücün doldu! %s" % v.ozel_acik, Vector2.INF]
		"mangal":
			var m = _yakin(z.mangallar.filter(func(q): return q.yanik <= 0.0), 620.0)
			return ["saldir", "Soğuk seni yavaşlatır. Mangala vurup yak, yanında ısın", m.poz if m else Vector2.INF]
		"sandik":
			var s = _yakin(z.sandiklar.filter(func(q): return not q.acildi), 300.0)
			if s and s.buz > 0.0:
				var m = _yakin(z.mangallar.filter(func(q): return q.poz.distance_to(s.poz) < 180.0), 700.0)
				if m and m.yanik <= 0.0:
					return ["saldir", "Sandık donmuş. Yanındaki mangalı yak, buzu çözülsün", m.poz]
				return ["etkiles", "Buz çözülüyor, az sonra açabilirsin", s.poz]
			return ["etkiles", "Sandığın yanına gelip aç", s.poz if s else Vector2.INF]
	return []

func _draw() -> void:
	var y := size.y - 218.0
	if _tamam > 0.0:
		var a := minf(1.0, _tamam * 3.0)
		Cizim.yazi(self, Vector2(size.x / 2, y + 34 - (1.0 - _tamam) * 14.0), "Güzel!", 30, Color(Color("8df0a0"), a), true, 9)
		return
	if _simdi == "":
		return
	var ic := _icerik()
	var a := clampf(_t * 6.0, 0.0, 1.0)
	var tg := Girdi.gen(ic[0], 16.0)
	var mg := Cizim.gen(ic[1], 19)
	var g := tg + mg + 62.0
	var p := Vector2((size.x - g) / 2, y + 12.0 * (1.0 - a))
	draw_style_box(Arayuz.kutu_d(Color(Color("1a1e42"), 0.94 * a), 18, Color(Color("e0b66a"), a), 3, 0), Rect2(p, Vector2(g, 56)))
	var bas := 2.0 * absf(sin(_t * 4.0))  # tuş basılır gibi oynar
	Girdi.ciz(self, ic[0], p + Vector2(14 + tg / 2, 28 + bas), 16.0, a)
	Cizim.yazi(self, p + Vector2(tg + 34 + mg / 2, 35), ic[1], 19, Color(1, 1, 1, a), true, 5)
	Cizim.yazi(self, p + Vector2(g / 2, 74), "T: ipuçlarını kapat", 14, Color(0.9, 0.93, 1.0, a), true, 5)
	if ic[2] != Vector2.INF:
		var h: Vector2 = z.gor.ekran(ic[2], 1.5) + Vector2(0, -10.0 * absf(sin(_t * 4.0)))
		Cizim.sekil(self, PackedVector2Array([h + Vector2(-17, -26), h + Vector2(17, -26), h]), Color(Color("ffd34d"), a), 4.0)
