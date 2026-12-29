extends "res://scripts/hud.gd"
## Birlikte oyunun göstergeleri. Temel hud.gd'nin üstüne: takım kartları, isimler, düşene giden oklar, kısa sözler ve
## duyuru ile pencerelerin doğru bilgisayarda açılması. Pencere açıkken oyun durmaz; aynı anda gelen pencereler sıraya girer.

const EK := 30.0  # sözün seçilmesi için farenin en az uzaklığı

var pencere_t := 0.0
var _sira: Array = []
var _aciliyor := false
var _tur := ""  # açık pencere: nimet, silah, tuccar, lanet, mola, sonuc
var _portreler := {}
var _soz_bas := -1.0
var _soz_yon := Vector2.ZERO

func _ready() -> void:
	super()
	var y := 0
	for i in z.oyuncular.size():
		var o = z.oyuncular[i]
		if i == z.ag.sira:
			continue
		var p := Portre.yap(o.id, o.silah, Vector2i(96, 96), true, false, o.kostum)
		p.size = Vector2(44, 44)
		add_child(p)
		_portreler[i] = p
		p.position = _kart(y) + Vector2(5, 4)
		y += 1

func _kart(i: int) -> Vector2:
	return Vector2(18, 248 + i * 62)

# ---------- kime görünecek ----------
func _herkese() -> bool:
	return Ag.simde and Ortak.kim == null

func _bana() -> bool:
	return not Ag.simde or Ortak.kim == null or Ortak.kim == Ortak.asil(z)

func duyuru(baslik: String, alt := "", sure := 2.8) -> void:
	if _herkese():
		z.ag.esit.olay(["duyuru", baslik, alt, sure])
	if _bana():
		super(baslik, alt, sure)
	else:
		z.ag.kisiye(Ortak.kim, ["duyuru", baslik, alt, sure])

func duyuru_kime(o, baslik: String, alt := "", sure := 2.8) -> void:
	if o == Ortak.asil(z):
		_duy = {"b": baslik, "a": alt, "t": 0.0, "s": sure}
	elif z.ag.kip == Ag.SUNUCU:
		z.ag.kisiye(o, ["duyuru", baslik, alt, sure])

func hasar_parla(_oran: float) -> void:
	pass  # can düşüşü aşağıda her bilgisayarda kendi oyuncusundan izlenir

func hasar_goster(oran: float) -> void:
	super.hasar_parla(oran)

# ---------- pencereler ----------
func _sirala(tur: String, ac: Callable) -> void:
	if _pencere != null and _tur != "mola" and not (_tur == tur and tur == "tuccar"):
		if _sira.size() < 12:
			_sira.append([tur, ac])
		return
	_goster(tur, ac)

func _goster(tur: String, ac: Callable) -> void:
	_aciliyor = true
	ac.call()
	_aciliyor = false
	_tur = tur

func _kapat() -> void:
	super()
	if not _aciliyor:
		_tur = ""
		pencere_t = 0.3
		if not _sira.is_empty():
			_siradaki.call_deferred()

func _siradaki() -> void:
	if _pencere == null and not _sira.is_empty() and not z.bitti:
		var q: Array = _sira.pop_front()
		_goster(q[0], q[1])

func _ac(baslik: String, satirlar: Array, dugmeler: Array, ek: Control = null) -> void:
	if baslik == "Mola":
		satirlar = satirlar + ["%s: kısa söz söyle   %s basılı: düşen arkadaşını kaldır" % [Girdi.kod_adi(Girdi.gosterilen("soz")), Girdi.kod_adi(Girdi.gosterilen("etkiles"))], "Birlikte oyunda mola oyunu durdurmaz."]
		dugmeler = [dugmeler[0], dugmeler[1], ["Oyunu herkes için bitir" if z.ag.kip == Ag.SUNUCU else "Oyundan ayrıl", dugmeler[2][1]]]
		_aciliyor = true
		super(baslik, satirlar, dugmeler, ek)
		_aciliyor = false
		_tur = "mola"
		return
	super(baslik, satirlar, dugmeler, ek)

func nimet_sec(liste: Array) -> void:
	if Ag.simde:
		var o = Ortak.kim
		if o.secimler.is_empty():
			o.secim_t = Ortak.SECIM_SURE
		o.secimler.append(liste)
		if o != Ortak.asil(z):
			z.ag.kisiye(o, ["nimet", liste])
			return
	_sirala("nimet", _nimet_ac.bind(liste))

func _nimet_ac(liste: Array) -> void:
	super.nimet_sec(liste)

func _sec(i: int) -> void:
	if i < secenekler.size() and not z.ben().secimler.is_empty() and z.ag.kip == Ag.ISTEMCI:
		z.ben().secimler.pop_front()
	super(i)

## Süre doldu, güç kendiliğinden verildi.
func nimet_kapat() -> void:
	if _tur == "nimet":
		_kapat()
	else:
		for i in _sira.size():
			if _sira[i][0] == "nimet":
				_sira.remove_at(i)
				break

func tuccar_ac(t: Dictionary) -> void:
	if Ag.simde and Ortak.kim != null and Ortak.kim != Ortak.asil(z):
		z.ag.kisiye(Ortak.kim, ["tuccar", t])
		return
	_sirala("tuccar", HudOda.tuccar_ac.bind(self, t))

func lanet_ac(s: Dictionary) -> void:
	if Ag.simde and Ortak.kim != null and Ortak.kim != Ortak.asil(z):
		z.ag.kisiye(Ortak.kim, ["lanet", int(s.get("_id", 0))])
		return
	_sirala("lanet", HudOda.lanet_ac.bind(self, s))

## Dövüş başlayınca açık kalan alışveriş kapanır.
func oda_kapat() -> void:
	_sira = _sira.filter(func(q): return not q[0] in ["tuccar", "lanet"])
	if _tur in ["tuccar", "lanet"]:
		_kapat()

func silah_bulundu(o, s: Dictionary) -> void:
	if o != Ortak.asil(z):
		s["_haber"] = true
		z.ag.kisiye(o, ["bulundu", s])
		return
	silah_penceresi(s, int(s.id))

## no: silahın oda sahibindeki numarası
func silah_penceresi(s: Dictionary, no: int) -> void:
	_sirala("silah", func():
		var o = z.ben()
		_ac("Sandıktan çıktı", [], [
			["Kuşan", func():
				Kayit.kusan(o.id, int(s.id))
				z.ag.sor(["kusan", no])
				_kapat()],
			["Çantaya koy", _kapat]], Arayuz.silah_karti(s, o.silah)))

func sonuc(kazandi: bool, kazanc: int) -> void:
	_sira.clear()
	_tur = "sonuc"
	var bagli: bool = z.ag != null and not z.ag._kapandi
	var s := ["Süre: %d dk %02d sn" % [int(z.sure) / 60, int(z.sure) % 60], "Yenilen canavar: %d     En uzun seri: %d" % [z.oldurulen, z.en_seri], "Kazanılan tecrübe: %d" % z.xp_toplam,
		"Altın: +%d%s     Elmas: +%d" % [kazanc, "" if kazandi or z.ozet.has("koptu") else " (yarısı yolda kaldı)", z.elmas]]
	if str(z.ozet.get("koptu", "")) != "":
		s.push_front(str(z.ozet.koptu) + " Buraya kadar kazandıkların senin.")
	for g in Kayit.veri.gorevler:
		if int(g.sayi) >= int(g.hedef):
			s.append("Görev tamam: %s. Ödülün haritada." % Kayit.gorev_yazisi(g))
	var d := []
	if bagli:
		d.append(["Odaya dön", func(): z.ag.lobiye.emit()])
	d.append(["Haritaya dön", func(): z.cikis.emit()])
	_aciliyor = true
	_ac("Bölüm tamam!" if kazandi else ("Oyun bitti" if z.ozet.has("koptu") else "Bu sefer olmadı"), s, d, Kosu.ozet(z))
	_aciliyor = false

# ---------- her karede ----------
func _process(dt: float) -> void:
	super(dt)
	if _soz_bas >= 0.0:
		_soz_bas += dt
	var o = z.ben()
	if z.ag.kip == Ag.SUNUCU:
		var c: float = get_meta("can", o.can)
		if o.can < c - 0.5 and c - o.can > o.maxcan * 0.01:
			hasar_goster((c - o.can) / o.maxcan)
		set_meta("can", o.can)
	for i in _portreler:
		_portreler[i].modulate = Color(0.35, 0.35, 0.45) if z.oyuncular[i].can <= 0.0 else Color.WHITE

## V basılı tutulunca dört söz çıkar, farenin yönü birini seçer, bırakınca söylenir.
func soz_tusu(basili: bool, nisan: Vector2) -> void:
	if basili and not z.durdu:
		if _soz_bas < 0.0:
			_soz_bas = 0.0
		_soz_yon = nisan
	elif _soz_bas >= 0.0:
		_soz_bas = -1.0
		if not z.durdu:
			z.ag.sor(["soz", _soz_no(), z.ben().poz + _soz_yon])

func _soz_no() -> int:
	if absf(_soz_yon.x) > absf(_soz_yon.y):
		return 1 if _soz_yon.x > 0.0 else 3
	return 0 if _soz_yon.y < 0.0 else 2

func _draw() -> void:
	if not is_instance_valid(z) or not is_instance_valid(z.ag):
		return
	super()
	if z.gor == null:
		return
	var o = z.ben()
	var y := 0
	for i in z.oyuncular.size():
		var q = z.oyuncular[i]
		if i != z.ag.sira:
			_kart_ciz(_kart(y), q)
			y += 1
			if not q.ayrildi:
				_arkadas(q)
		if q.soz >= 0 and q.soz < Ortak.SOZLER.size() and not q.ayrildi:
			_balon(z.gor.ekran(q.poz, 1.75), Ortak.SOZLER[q.soz], Veri.KAHRAMANLAR[q.id].renk)
	if o.can <= 0.0 and not z.bitti:
		_dusus_ciz(o)
	if _soz_bas > 0.12 and o.can > 0.0:
		var m: Vector2 = z.gor.ekran(o.poz, 0.8)
		for i in 4:
			var p: Vector2 = m + [Vector2(0, -118), Vector2(170, 0), Vector2(0, 118), Vector2(-170, 0)][i]
			_balon(p, Ortak.SOZLER[i], Arayuz.VURGU if _soz_no() == i else Color("8d94c9"), _soz_no() == i)
	if z.ortak.get("cikis", 0.0) > 0.0:
		Cizim.yazi(self, Vector2(size.x / 2, size.y * 0.2), "Herkes ışığa! %d" % ceili(z.ortak.cikis), 30, Color("ffe9a8"), true, 9)
	if not o.secimler.is_empty() and _tur == "nimet":
		Cizim.yazi(self, Vector2(size.x / 2, size.y - 24), "Oyun sürüyor, seçmek için %d sn" % ceili(maxf(0.0, o.secim_t)) if z.ag.kip == Ag.SUNUCU else "Oyun sürüyor, çok bekleme", 16, Color("cfd4f2"), true, 6)
	if z.ag.bekleniyor() and not z.bitti:
		Cizim.yazi(self, Vector2(size.x / 2, size.y * 0.42), "Arkadaşlar bekleniyor...", 28, Color("ffe9a8"), true, 9)
	elif z.ag.kip == Ag.ISTEMCI and not z.bitti and z.ag.son_duyum > 1.2:
		Cizim.yazi(self, Vector2(size.x / 2, size.y * 0.42), "Bağlantı bekleniyor...", 28, Color("ffb0a0") if fmod(z.ag.son_duyum, 1.0) < 0.6 else Color("ff7a6b"), true, 9)

func _kart_ciz(p: Vector2, o) -> void:
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	draw_style_box(Arayuz.kutu(Color("1a1e42", 0.88), 12, v.renk if o.can > 0.0 else Color("5c6288"), 3, 0), Rect2(p, Vector2(192, 54)))
	Cizim.yazi(self, p + Vector2(54, 19), o.ad, 15, Color.WHITE if not o.ayrildi else Color("8d94c9"), false, 4)
	draw_circle(p + Vector2(180, 13), 11, Color("05071a"), true, -1, true)
	Cizim.yazi(self, p + Vector2(180, 18), str(o.seviye), 13, Color("ffe9a8"), true, 0)
	if o.ayrildi:
		Cizim.yazi(self, p + Vector2(54, 41), "ayrıldı", 14, Color("aab0dc"), false, 4)
	elif o.can <= 0.0:
		_cubuk(p + Vector2(52, 26), 132, 14, o.dus_t / Ortak.koz_suresi(o), Color("ff8a3b"), "düştü" if o.dus_t > 0.0 else "közü söndü")
	else:
		_cubuk(p + Vector2(52, 25), 132, 14, o.can / o.maxcan, Color("e8434e") if o.can > o.maxcan * 0.3 else Color("ff8a5e"))
		draw_rect(Rect2(p + Vector2(56, 42), Vector2(124, 6)), Color("05071a"))
		draw_rect(Rect2(p + Vector2(57, 43), Vector2(122 * clampf(o.ozel / 100.0, 0.0, 1.0), 4)), Color("ffd34d") if o.ozel >= 100.0 else Color("ff8a2b"))

func _arkadas(o) -> void:
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	var bas: Vector2 = z.gor.ekran(o.poz, 1.5)
	var ic := Rect2(Vector2(60, 60), size - Vector2(120, 170))
	if Rect2(Vector2(10, 10), size - Vector2(20, 20)).has_point(bas):
		if o.can > 0.0:
			Cizim.yazi(self, bas, o.ad, 15, v.renk.lightened(0.45), true, 5)
			draw_rect(Rect2(bas + Vector2(-23, 5), Vector2(46, 6)), Color("05071a"))
			draw_rect(Rect2(bas + Vector2(-22, 6), Vector2(44 * clampf(o.can / o.maxcan, 0.0, 1.0), 4)), Color("7de08a"))
			if o.get_meta("seciyor", false) or (z.ag.kip == Ag.SUNUCU and not o.secimler.is_empty()):
				Cizim.yazi(self, bas + Vector2(0, -18), "güç seçiyor", 13, Color("ffd98a"), true, 4)
		else:
			_dusen_ustu(o)
	if not ic.has_point(bas) or (o.can <= 0.0 and o.poz.distance_to(Ortak.izlenen(z).poz) > 500.0):  # ekran dışında: kenarda ok
		var orta := size / 2
		var y := (bas - orta).normalized()
		var p := bas.clamp(ic.position, ic.end)
		var r: Color = v.renk if o.can > 0.0 else Color("ff6a4a").lerp(Color("ffd34d"), 0.5 + 0.5 * sin(z.t * 8.0))
		draw_circle(p, 17, Color("05071a", 0.8), true, -1, true)
		var u := p + y * 15.0
		Cizim.sekil(self, PackedVector2Array([u + y * 14.0, u + y.orthogonal() * 10.0, u - y.orthogonal() * 10.0]), r, 3.0)
		Ikon.ciz(self, "kalp" if o.can <= 0.0 else "adim", p, 9, r.lightened(0.3))
		Cizim.yazi(self, p + Vector2(0, 32), o.ad, 13, r.lightened(0.4), true, 5)

## Yerdeki arkadaşın üstünde: köz süresi ve kaldırma halkası.
func _dusen_ustu(o) -> void:
	var m: Vector2 = z.gor.ekran(o.poz, 0.9)
	var yakin: bool = z.ben().can > 0.0 and z.ben().poz.distance_to(o.poz) < Ortak.KALDIR_UZAK
	draw_circle(m, 24, Color("05071a", 0.75), true, -1, true)
	draw_arc(m, 21, -PI / 2, -PI / 2 + TAU * clampf(o.dus_t / Ortak.koz_suresi(o), 0.0, 1.0), 32, Color("ff8a3b"), 4.0, true)
	if o.kaldir > 0.0:
		draw_arc(m, 15, -PI / 2, -PI / 2 + TAU * clampf(o.kaldir, 0.0, 1.0), 32, Color("8df0a0"), 6.0, true)
	if yakin:
		Girdi.ciz(self, "etkiles", m, 13.0)
	else:
		Cizim.yazi(self, m + Vector2(0, 7), str(ceili(o.dus_t)), 19, Color.WHITE, true, 5)
	Cizim.yazi(self, m + Vector2(0, -30), o.ad, 15, Veri.KAHRAMANLAR[o.id].renk.lightened(0.45), true, 5)
	if yakin:
		Cizim.yazi(self, m + Vector2(0, 50), "Basılı tut: kaldır" if o.dus_t > 0.0 or z.oda == null else "Közü söndü, dövüş bitince kaldır", 16, Color("ffe9a8"), true, 6)

func _dusus_ciz(o) -> void:
	var m := Vector2(size.x / 2, size.y * 0.62)
	draw_style_box(Arayuz.kutu(Color("1a1e42", 0.9), 18, Color("ff8a3b"), 3, 0), Rect2(m + Vector2(-230, -34), Vector2(460, 92)))
	Cizim.yazi(self, m + Vector2(0, -4), "Düştün", 28, Color("ffb765"), true, 8)
	Cizim.yazi(self, m + Vector2(0, 20), "Arkadaşın yanına gelip seni kaldırabilir" if o.dus_t > 0.0 else "Közün söndü, bu dövüş bitince kaldırabilirler", 16, Color.WHITE, true, 5)
	_cubuk(m + Vector2(-150, 30), 300, 16, o.dus_t / Ortak.koz_suresi(o) if o.kaldir <= 0.0 else o.kaldir, Color("ff8a3b") if o.kaldir <= 0.0 else Color("8df0a0"))

func _balon(p: Vector2, metin: String, renk: Color, buyuk := false) -> void:
	var g := Cizim.font().get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 26.0
	p = p.clamp(Vector2(g / 2 + 8, 44), size - Vector2(g / 2 + 8, 20))
	var r := Rect2(p - Vector2(g / 2, 34), Vector2(g, 32)).grow(3.0 if buyuk else 0.0)
	draw_style_box(Arayuz.kutu(Color(1.0, 0.98, 0.92, 0.96), 14, renk, 3, 0), r)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -3), p + Vector2(7, -3), p + Vector2(0, 8)]), renk)
	Cizim.yazi(self, p + Vector2(0, -12), metin, 16, Color("23274f"), true, 0)
