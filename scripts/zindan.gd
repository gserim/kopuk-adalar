extends Node2D
## Zindan oynanışı (görüntü gorunum.gd içinde). Oyuncular yalnızca "girdi" sözlüğüyle yönetilir; böylece ileride
## çevrimiçi oyunda aynı girdi ağdan da gelebilir.

signal cikis
signal yeniden
signal sonraki

const T := 64.0
const GIZLI := ["dogus", "gomulu", "gomulu_hazir", "evre", "dikis"]  # bu durumdaki düşmana vurulamaz
const U := preload("res://scripts/zindan_uret.gd")

class Oyuncu:
	var id := "toka"
	var poz := Vector2.ZERO
	var hiz := Vector2.ZERO
	var bak := Vector2.RIGHT
	var can := 100.0
	var maxcan := 100.0
	var soguk := 0.0
	var ozel := 0.0
	var silah := {}
	var seviye := 1
	var sal := -1.0  # saldırı ilerlemesi, -1 boşta
	var vurdu := false
	var kombo := 0
	var kombo_t := 0.0
	var beceri_cd := 0.0
	var kac_cd := 0.0
	var kac_t := 0.0
	var kac_yon := Vector2.RIGHT
	var korunma := 0.0
	var parla := 0.0
	var faz := 0.0
	var yuru := 0.0
	var isiniyor := false
	var kalkan_t := 0.0  # Bakraç siperi
	var birikim := 0.0
	var mesai_t := 0.0  # Çark
	var sifa_t := 0.0  # Nefes iyileştirmesi
	var guc_t := 0.0  # Susam'ın takım güçlendirmesi
	var gizli := 0.0  # Poyraz sıçrarken görünmez
	var nimet := {}
	var beceri_tam := 1.0
	var kabuk := false
	var vurus_say := 0
	var iz := 0.0
	var kostum := ""
	var ist := Kosu.yeni_ist()  # bölüm sonu istatistikleri
	var kesilen = null  # Rüzgâr Adımı sırasında vurulanlar
	# kalıcı gelişim (gelisim_etki.gd): yetenekler, sayaçlar, iksir kemeri, süren iksirler
	var yet := {}
	var gel := {}
	var kemer := []
	var iksir_t := {}
	# birlikte oyun (ortak.gd); tek kişilikte boş kalır
	var ad := ""
	var kese := 0  # arkadaşın topladığı altın; bu bilgisayardakinin altını z.altin
	var ayrildi := false
	var dusme := 0  # kaç kez düştü
	var dus_t := 0.0  # yerde kalan köz süresi
	var kaldir := 0.0  # kaldırılma ilerlemesi, 0-1
	var secimler := []  # seçmeyi bekleyen güçler
	var secim_t := 0.0
	var tezgah := {}  # oda no -> tüccarın ona gösterdiği mallar
	var soz := -1
	var soz_t := 0.0
	var _n = null
	var girdi := {"yon": Vector2.ZERO, "nisan": Vector2.RIGHT, "saldir": false, "beceri": false, "ozel": false, "kac": false, "etkiles": false, "iksir": 0}

class Dusman:
	var tur := ""
	var poz := Vector2.ZERO
	var hiz := Vector2.ZERO
	var itme := Vector2.ZERO
	var can := 1.0
	var maxcan := 1.0
	var hasar := 1.0
	var r := 16.0
	var yon := 1.0
	var durum := "yuru"
	var td := 0.0
	var bekle := 0.0
	var hedef := Vector2.RIGHT
	var vurdu := false
	var parla := 0.0
	var yan := 0.0
	var yan_t := 0.0
	var usu := 0.0
	var sersem := 0.0
	var t := 0.0
	var ez := 0.0
	var boss := false
	var esik := 0
	var bakis := Vector2.DOWN
	var azgin := false
	var isaret := {}  # yerdeki saldırı uyarısı
	var sayac := 0
	var sayac2 := 0
	var uyari := {}
	var ek := {}  # geçici durum: zor mod koşulu, boss saldırısı ya da canavar2.gd
	var gel := {}
	var zirh := 0.0  # boss zırhı (boss.gd)
	var zirh_tam := 1.0
	var sars := 0.0  # vuruş tepkisi, 1'den 0'a iner
	var sars_yon := Vector2.RIGHT
	var _n = null

class Hayvan:
	var tur := ""
	var sahip: Oyuncu
	var seviye := 1
	var gel := {}
	var poz := Vector2.ZERO
	var bak := Vector2.DOWN
	var bekle := 1.0
	var vur_t := 0.0
	var yuru := 0.0
	var faz := 0.0
	var _n = null

var bolge := "ayaz"
var bolum := 1
var zor := 1  # bölge tabanı + bölüm
var kural := {}
var zor_mod := false
var kosullar: Array = []  # etkin koşulların kimlikleri (zor.gd)
var kosul_d := {}
var ozet := {}
var kirik := Color("dff6ff")
var u: ZindanUret
var oyuncular: Array[Oyuncu] = []
var dusmanlar: Array[Dusman] = []
var mermiler: Array = []
var yerdekiler: Array = []
var mangallar: Array = []
var sandiklar: Array = []
var etkiler: Array = []
var parca: Array = []
var yazilar: Array = []
var dogacak: Array = []
var kuleler: Array = []
var tuzaklar: Array = []
var hayvanlar: Array[Hayvan] = []
var elmas := 0
var seri := 0
var seri_t := 0.0
var en_seri := 0
var nimet_t := 0.0
var oda_hasar := false
var odak := Vector2.INF
var odak_t := 0.0
var kapali := {}
var portal := Vector2.INF
var oda: ZindanUret.Oda = null
var t := 0.0
var sure := 0.0
var altin := 0
var oldurulen := 0
var xp_toplam := 0
var donma := 0.0
var son_donma := -1.0
var yavas_t := 0.0  # boss ölünce kısa ağır çekim
var sarsinti := 0.0
var durdu := false
var bitti := false
var bot: Object = null
var rng := RandomNumberGenerator.new()
var akis := {}
var _akis_t := 0.0
var gor: Node3D
var hud: Control
var _kullanildi := {}
# özel odalar (odalar.gd): hepsi düz liste ve sözlük
var koz := {}  # korunan nesne
var koz_o: Oyuncu = null  # canavarların onu hedef alması için; koz'dan türetilir
var tuzak_d := {}
var tehlikeler: Array = []  # şerit ve yuvarlanan tehlikeler
var tuccarlar: Array = []
var lanetliler: Array = []
var lanetler: Array = []  # etkin lanetler
var gizliler: Array = []
var tabelalar: Array = []  # yol ayrımı işaretleri
var muhur := {}  # göçen yolun kareleri
# birlikte oyun: tek kişilikte ag null kalır ve ağ kodu hiç çalışmaz
var ag: Ag = null
var ortak := {}  # takım durumu (ortak.gd)

func kur(b: String, n: int, tohum: int) -> void:
	bolge = b
	bolum = n
	rng.seed = tohum
	zor = int(Veri.BOLGELER[b].taban) + n
	kural = Veri.BOLGELER[b].kural
	kirik = Veri.BOLGELER[b].tema.kirik
	u = U.new()
	u.sus_tip = Veri.BOLGELER[b].tema.sus
	u.uret(tohum, n)
	for h in u.mangal:
		mangallar.append({"poz": orta(h), "yanik": 0.0})
	for h in u.sandik:
		sandiklar.append({"poz": orta(h) + Vector2(0, 14), "buz": 1.0, "acik": 0.0, "acildi": false, "sans": 0})
	if ag:
		Ortak.oyunculari_kur(self)
	else:
		_oyuncu_ekle(Kayit.veri.secili)
	Kosu.kur(self)
	Odalar.kur(self)

func _oyuncu_ekle(id: String) -> void:
	var h: Dictionary = Veri.KAHRAMANLAR[id]
	var o := Oyuncu.new()
	o.id = id
	o.seviye = int(Kayit.kahraman(id).seviye)
	o.maxcan = h.can * Veri.seviye_carpani(o.seviye)
	o.can = o.maxcan
	o.silah = Kayit.silahi(id)
	o.kostum = Kostum.secili(id)
	GelisimEtki.oyuncu_hazirla(self, o)
	o.poz = orta(u.merkez(u.odalar[0]))
	oyuncular.append(o)
	if Kayit.veri.hayvan != "":
		var h2 := Hayvan.new()
		h2.tur = Kayit.veri.hayvan
		h2.sahip = o
		h2.seviye = Gelisim.hayvan_seviyesi(h2.tur)
		h2.poz = o.poz + Vector2(-50, 20)
		hayvanlar.append(h2)
	u.odalar[0].temiz = true
	u.odalar[0].gorundu = true

func _ready() -> void:
	add_to_group("zindan")
	gor = load("res://scripts/gorunum.gd").new()
	gor.z = self
	add_child(gor)
	var kat := CanvasLayer.new()
	add_child(kat)
	hud = load("res://scripts/hud.gd" if ag == null else "res://scripts/hud_ortak.gd").new()
	hud.z = self
	kat.add_child(hud)
	if Ogretici.gerekli(self):
		var og := Ogretici.new()
		og.name = "Ogretici"
		og.z = self
		hud.add_child(og)
	var bl: Dictionary = Veri.BOLGELER[bolge]
	hud.duyuru("%s, %d. bölüm" % [bl.ad, bolum] if bolum <= int(bl.bolum_sayisi) else "%s, %d. kat" % [bl.sonsuz, bolum - int(bl.bolum_sayisi)], bl.giris)
	Kosu.hazir(self)

## Bu bilgisayardaki oyuncu. Kamera, göstergeler ve güç seçimi yalnızca ona bakar.
var yerel := 0
func ben() -> Oyuncu:
	return oyuncular[yerel]

# ---------- ızgara ----------
func orta(h: Vector2i) -> Vector2:
	return (Vector2(h) + Vector2(0.5, 0.5)) * T

func hucre(p: Vector2) -> Vector2i:
	return Vector2i((p / T).floor())

func dolu(h: Vector2i) -> bool:
	var k := u.al(h)
	return k == ZindanUret.BOS or k == ZindanUret.ENGEL or kapali.has(h)

func _sigar(p: Vector2, r: float) -> bool:
	var a := hucre(p - Vector2(r, r * 0.7))
	var b := hucre(p + Vector2(r, r * 0.7))
	for yy in range(a.y, b.y + 1):
		for xx in range(a.x, b.x + 1):
			if dolu(Vector2i(xx, yy)):
				return false
	return true

## Eksen eksen yürütür; duvara çarptıysa true döner.
func yurut(n, d: Vector2, r: float) -> bool:
	var carpti := false
	var adim := ceili(d.length() / 16.0)
	for i in adim:
		var s := d / adim
		if _sigar(n.poz + Vector2(s.x, 0), r):
			n.poz.x += s.x
		elif s.x != 0.0:
			carpti = true
		if _sigar(n.poz + Vector2(0, s.y), r):
			n.poz.y += s.y
		elif s.y != 0.0:
			carpti = true
	return carpti

func gorur(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 20.0)
	for i in range(1, n):
		if dolu(hucre(a.lerp(b, float(i) / n))):
			return false
	return true

## Hedeften başlayan genişlik öncelikli arama: her karede hedefe giden bir sonraki kare.
func akis_hesapla(hedefler: Array, sinir: Rect2i) -> Dictionary:
	var gelen := {}
	var sira: Array[Vector2i] = []
	for h in hedefler:
		gelen[h] = h
		sira.append(h)
	var i := 0
	while i < sira.size():
		var c := sira[i]
		i += 1
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			if not gelen.has(q) and sinir.has_point(q) and not dolu(q):
				gelen[q] = c
				sira.append(q)
	return gelen

# ---------- ana döngü ----------
func _physics_process(dt: float) -> void:
	if ag and ag.adim(self, dt):  # arkadaşın bilgisayarı yalnızca gelen durumu yürütür
		return
	sarsinti = maxf(0.0, sarsinti - dt * 28.0)
	if durdu and ag == null:
		return
	if donma > 0.0:
		donma -= dt
		return
	if yavas_t > 0.0:
		yavas_t -= dt
		dt *= 0.28
	t += dt
	if not bitti:
		sure += dt
	odak_t -= dt
	if seri > 0:
		seri_t -= dt
		if seri_t <= 0.0:
			seri = 0
	if nimet_t > 0.0 and not bitti:
		nimet_t -= dt
		if nimet_t <= 0.0:
			_nimet_sun()
	_ortam_sesi()
	for o in oyuncular:
		if ag and o != ben():
			ag.girdi_uygula(o, dt)
		elif bot:
			bot.dusun(self, o, dt)
		else:
			_girdi_oku(o)
		if ag:
			Ortak.girdi_son(self, o, dt)
		_oyuncu(o, dt)
	_odalar(dt)
	Odalar.isle(self, dt)
	_akis_t -= dt
	if oda and _akis_t <= 0.0:
		_akis_t = 0.25
		var hs := []
		for o in oyuncular:
			if o.can > 0.0:
				hs.append(hucre(o.poz))
		if not koz.is_empty() and koz.oda == oda.id:
			hs.append(hucre(koz.poz))
		akis = akis_hesapla(hs, oda.rect)
	for i in range(dusmanlar.size() - 1, -1, -1):
		_dusman(dusmanlar[i], dt)
	for i in range(dusmanlar.size() - 1, -1, -1):
		if dusmanlar[i].can <= 0.0:
			_oldu(dusmanlar[i])
			dusmanlar.remove_at(i)
	_ayir()
	_mermi(dt)
	_yerdeki(dt)
	_mangal_sandik(dt)
	_kule_tuzak(dt)
	GelisimEtki.dunya(self, dt)
	for h in hayvanlar:
		_hayvan(h, dt)
		GelisimEtki.hayvan(self, h, dt)
	_etki(dt)
	Kosu.adim(self, dt)
	for i in range(parca.size() - 1, -1, -1):
		var q = parca[i]
		q.o -= dt
		q.p += q.h * dt
		q.h *= 1.0 - 3.0 * dt
		q.y += q.vy * dt
		q.vy -= q.g / 40.0 * dt
		if q.o <= 0.0:
			parca.remove_at(i)
	for i in range(yazilar.size() - 1, -1, -1):
		yazilar[i].t += dt
		if yazilar[i].t > 0.8:
			yazilar.remove_at(i)
	if ag:
		ag.adim_son(self, dt)

func _nimet_sun() -> void:
	if ag and ag.nimet_sun(self):
		return
	var o := ben()
	var havuz: Array = Veri.NIMETLER.keys().filter(func(q): return not (Veri.TEK_NIMET.has(q) and nim(o, q) > 0) and nim(o, q) < 4 and (q != "dost" or hayvanlar.any(func(h): return h.sahip == o)))
	var sec: Array = []
	while sec.size() < 3:
		var z := rng.randf()
		var n := 2 if z < 0.12 else (1 if z < 0.47 else 0)
		var aday := havuz.filter(func(q): return Veri.NIMETLER[q].nadir == n and not sec.has(q))
		if not aday.is_empty():
			sec.append(aday[rng.randi() % aday.size()])
	hud.nimet_sec(sec)

func nimet_al(id: String) -> void:
	if ag and ag.sor(["nimet", id]):
		return
	var o := ben()
	o.nimet[id] = nim(o, id) + 1
	if id == "can":
		o.maxcan *= 1.2
		o.can = minf(o.maxcan, o.can + o.maxcan * 0.35)
	Ses.cal("nimet", 1, 0.03)
	_parca(o.poz, 26, Color("ffd98a"), 220, 6, -120)

func _ortam_sesi() -> void:
	var en := 9999.0
	for m in mangallar:
		if m.yanik > 0.0:
			en = minf(en, m.poz.distance_to(ben().poz))
	Ses.ortam(0.55, clampf(1.0 - en / 420.0, 0.0, 1.0) if bolge == "ayaz" else 0.0)

func _process(dt: float) -> void:
	gor.guncelle(dt)
	hud.queue_redraw()

func _girdi_oku(o: Oyuncu) -> void:
	Girdi.oku(self, o)
	if ag:
		Ortak.tuslar(self, o.girdi)

## Demirkale'nin dikenli ızgarası: 3 saniyede bir çıkar (0 içeride, 1 dışarıda).
func diken_fazi() -> float:
	var q := fmod(t, 3.0)
	return clampf((q - 1.9) * 9.0, 0.0, 1.0) * clampf((3.0 - q) * 6.0, 0.0, 1.0)

func Ses_cal(ad: String, db := 0.0) -> void:
	Ses.cal(ad, db)

func _yeni(ad: String, basili: bool) -> bool:
	var once: bool = _kullanildi.get(ad, false)
	_kullanildi[ad] = basili
	return basili and not once

# ---------- oyuncu ----------
func nim(o: Oyuncu, ad: String) -> int:
	return int(o.nimet.get(ad, 0))

func _guc(o: Oyuncu) -> float:
	var c := float(o.silah.guc) * (1.0 + 0.15 * nim(o, "guc")) * Veri.seviye_carpani(o.seviye)
	return Veri.KAHRAMANLAR[o.id].hasar * c * (1.35 if o.guc_t > 0.0 else 1.0) * (1.1 if o.silah.ozellikler.has("agir") else 1.0) * GelisimEtki.guc(o)

func _oyuncu(o: Oyuncu, dt: float) -> void:
	o.parla = maxf(0.0, o.parla - dt * 5.0)
	if o.can <= 0.0:
		return
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	var g := o.girdi
	for ad in ["beceri_cd", "kac_cd", "korunma", "kombo_t", "mesai_t", "guc_t", "gizli"]:
		o.set(ad, maxf(0.0, o.get(ad) - dt))
	GelisimEtki.oyuncu(self, o, dt)
	if (g.nisan as Vector2).length() > 4.0:
		o.bak = (g.nisan as Vector2).normalized()
	# soğuk
	if not o.isiniyor and not bitti:
		o.soguk = minf(100.0, o.soguk + dt * float(kural.artis) * pow(0.5, nim(o, "soguk")))
	var su := u.al(hucre(o.poz)) == ZindanUret.KAYGAN and o.kac_t <= 0.0
	var dolu_mu := o.soguk >= 100.0 and bolge != "demirkale"
	if su and bolge == "egrelti" and not bitti:
		o.soguk = minf(100.0, o.soguk + dt * 13.0 * pow(0.5, nim(o, "soguk")))
	if su and bolge == "demirkale" and diken_fazi() > 0.7:
		oyuncu_vur(o, 9.0 * (1.0 + 0.2 * (zor - 1)), Vector2.ZERO)
	if dolu_mu:
		o.can = maxf(1.0, o.can - dt * 2.0 * (1.0 + 0.12 * (zor - 1)))
	elif o.soguk >= 100.0 and oda and not bitti:  # Demirkale: alarm dolunca takviye
		o.soguk = 30.0
		Ses.cal("boru", 2)
		hud.duyuru("Alarm!", "Takviye birlik geliyor", 1.6)
		for i in 2 + mini(bolum, 3) / 2:
			_dogur(["muhafiz", "nisanci", "muhafiz"][i % 3], 0.5 + i * 0.15)
	if o.sifa_t > 0.0:
		o.sifa_t -= dt
		o.can = minf(o.maxcan, o.can + o.maxcan * 0.1 * dt)
		if rng.randf() < 0.25:
			_parca(o.poz + Vector2(rng.randf_range(-16, 16), -20), 1, Color("8df0c0"), 20, 5, -160)
	if o.kalkan_t > 0.0:
		o.kalkan_t -= dt
		if o.kalkan_t <= 0.0:
			sarsinti = maxf(sarsinti, 10.0)
			patlat(o.poz, 165.0, _guc(o) * 1.6 + o.birikim * 3.0, o, Color("ffb06b"), 0.6)
			o.birikim = 0.0
	# kaçınma
	if g.kac and o.kac_cd <= 0.0 and o.kac_t <= 0.0:
		o.kac_t = 0.18
		o.kac_cd = 0.9
		o.ist.kacinma += 1
		o.korunma = maxf(o.korunma, 0.26)
		o.kac_yon = g.yon if g.yon != Vector2.ZERO else o.bak
		Ses.cal("savur", -3)
	var hedef := _yuru_hizi(o, v, su, dolu_mu)
	if o.kac_t > 0.0:
		o.kac_t -= dt
		o.hiz = o.kac_yon * (1350.0 if o.kesilen != null else 760.0)
		if o.kesilen != null:
			for d in dusmanlar:
				if not o.kesilen.has(d) and d.poz.distance_to(o.poz) < 58.0 + d.r:
					o.kesilen.append(d)
					vur(d, _guc(o) * 2.4, o.kac_yon, 120.0, o)
			if o.kac_t <= 0.0:
				o.kesilen = null
		if rng.randf() < 0.6:
			_parca(o.poz + Vector2(0, -8), 1, Color(1, 1, 1, 0.8), 40, 5)
	else:
		var ivme := 3.2 if su and bolge == "ayaz" else 15.0
		o.hiz = o.hiz.lerp(hedef, 1.0 - exp(-ivme * dt))
	yurut(o, o.hiz * dt, 15.0)
	if g.yon != Vector2.ZERO and o.kac_t <= 0.0:
		_ayak_izi(o, o.hiz.length() * dt)
	o.yuru = lerpf(o.yuru, 1.0 if g.yon != Vector2.ZERO else 0.0, 1.0 - exp(-14.0 * dt))
	o.faz += dt * (13.0 if g.yon != Vector2.ZERO else 5.0)
	_saldiri(o, v, dt)
	if g.beceri and o.beceri_cd <= 0.0:
		o.beceri_tam = v.beceri_cd * pow(0.82, nim(o, "beceri"))
		o.beceri_cd = o.beceri_tam
		o.ist.beceri += 1
		GelisimEtki.beceri(self, o)
		if ag:
			Ortak.beceri(self, o)
	if g.ozel and o.ozel >= 100.0:
		o.ozel = 0.0
		o.ist.ozel += 1
		Ortak.gec(self, o)
		Kayit.olay("ozel")
		Ortak.don(self)
		GelisimEtki.ozel(self, o)
		if ag:
			Ortak.ozel(self, o)
	if g.etkiles:
		Ortak.gec(self, o)
		_etkiles(o)
		Ortak.don(self)

## Yürüme hızı ve yönü. Birlikte oyunda arkadaşın bilgisayarı kendi yürüyüşünü aynı kuralla önceden hesaplar.
func _yuru_hizi(o: Oyuncu, v: Dictionary, su: bool, dolu_mu: bool) -> Vector2:
	var hedef: Vector2 = o.girdi.yon * v.hiz * (1.0 + 0.1 * nim(o, "hiz")) * (0.65 if dolu_mu else 1.0) * ({"egrelti": 0.62, "kizil": 0.5}.get(bolge, 1.0) if su else 1.0) * (0.55 if o.sal >= 0.0 and not v.silah_tipi in ["tabanca", "zemberek", "yatagan"] else 1.0) * (0.6 if o.kalkan_t > 0.0 else 1.0) * Odalar.hiz_carpani(self, o)
	return hedef * GelisimEtki.hiz(o)

## Yürüdükçe ayak sesi çıkarır ve iz bırakır.
func _ayak_izi(o: Oyuncu, yol: float) -> void:
	o.iz += yol
	if o.iz > 58.0:
		o.iz = 0.0
		var kay := u.al(hucre(o.poz)) == ZindanUret.KAYGAN
		var te: Dictionary = Veri.BOLGELER[bolge].tema
		Ses.cal("adim_%s%d" % [te.adim_su if kay else te.adim, rng.randi_range(1, 3)], -9, 0.12)
		if not kay and te.iz.a > 0.0:
			gor.iz_birak(o.poz, o.hiz)
			_parca(o.poz, 1, Color(te.birikinti, 0.6), 30, 4, 100)

## Bir saldırının süresi (sn).
func _atak_suresi(o: Oyuncu, v: Dictionary) -> float:
	var s: float = v.atak_suresi / (1.0 + 0.12 * nim(o, "seri")) / (1.3 if o.guc_t > 0.0 else 1.0) / (1.2 if o.silah.ozellikler.has("seri") else 1.0)
	if v.silah_tipi in ["cekic", "kapak", "yatagan"] and o.kombo == 2:
		s *= 1.3
	return s * GelisimEtki.atak_suresi(o)

func _saldiri(o: Oyuncu, v: Dictionary, dt: float) -> void:
	if o.sal < 0.0:
		if not o.girdi.saldir:
			return
		o.sal = 0.0
		o.vurdu = false
		o.kombo = (o.kombo + 1) % 3 if o.kombo_t > 0.0 else 0
		if v.silah_tipi == "yatagan":
			Ses.cal("kilic", -4)
		elif v.silah_tipi in ["cekic", "kapak"]:
			Ses.cal("savur", 0.0 if o.kombo < 2 else 4.0)
	var s := _atak_suresi(o, v)
	o.sal += dt / s
	if v.silah_tipi in ["cekic", "yatagan"]:
		if o.sal >= 0.28 and not o.vurdu:
			o.vurdu = true
			var agir := o.kombo == 2
			var m := 108.0 if agir else 92.0
			etkiler.append({"tur": "kavis", "poz": o.poz + Vector2(0, -20), "aci": o.bak.angle(), "r": m, "t": 0.0, "sure": 0.16, "agir": agir, "ters": o.kombo == 1})
			for d in dusmanlar:
				var f := d.poz - o.poz
				if f.length() < m + d.r and (f.length() < 34.0 + d.r or absf(angle_difference(f.angle(), o.bak.angle())) < 1.15):
					vur(d, _guc(o) * (1.75 if agir else 1.0), f.normalized(), 430.0 if agir else 230.0, o)
			for m2 in mangallar:
				if (m2.poz - o.poz).length() < m + 20.0:
					_yak(m2)
	elif v.silah_tipi == "kapak":
		if o.sal >= 0.35 and not o.vurdu:
			o.vurdu = true
			var agir := o.kombo == 2
			o.hiz += o.bak * (420.0 if agir else 200.0)
			var m := 92.0 if agir else 76.0
			etkiler.append({"tur": "itis", "poz": o.poz + Vector2(0, -18) + o.bak * 34.0, "aci": o.bak.angle(), "r": 44.0 if agir else 32.0, "t": 0.0, "sure": 0.16})
			for d in dusmanlar:
				var f := d.poz - o.poz
				if f.length() < m + d.r and (f.length() < 30.0 + d.r or absf(angle_difference(f.angle(), o.bak.angle())) < 1.0):
					vur(d, _guc(o) * (1.8 if agir else 1.0), f.normalized(), 620.0 if agir else 330.0, o)
					if agir and not d.boss:
						d.sersem = maxf(d.sersem, 0.45)
			for m2 in mangallar:
				if (m2.poz - o.poz).length() < m + 20.0:
					_yak(m2)
	elif o.sal >= (1.0 if v.silah_tipi == "yay" else 0.3) and not o.vurdu:
		o.vurdu = true
		match v.silah_tipi:
			"yay": _ok_at(o, o.bak, 1.0)
			"boru":
				var h := o.poz + (o.girdi.nisan as Vector2).limit_length(380.0)
				_fisek_at(o, h, 0.24 + o.poz.distance_to(h) / 1300.0, 74.0, 1.0)
			"zemberek":
				Ses.cal("ok", -10)
				var y := o.bak.rotated(rng.randf_range(-0.07, 0.07))
				var yan := o.bak.orthogonal() * (13.0 if o.kombo % 2 == 0 else -13.0)
				mermiler.append({"tur": "igne", "poz": o.poz + yan + y * 26.0, "hiz": y * 900.0, "hasar": _guc(o), "dost": true, "omur": 0.4, "sahip": o, "vurulan": []})
			"simit":
				Ses.cal("savur", -2)
				mermiler.append({"tur": "simit", "poz": o.poz + o.bak * 24.0, "hiz": o.bak * 620.0, "hasar": _guc(o), "dost": true, "omur": 2.0, "gidis": 0.4, "sahip": o, "vurulan": [], "delici": true, "gen": 18.0})
			"usturlap":
				Ses.cal("yildiz", -3)
				mermiler.append({"tur": "yildiz", "poz": o.poz + o.bak * 26.0, "hiz": o.bak * 540.0, "hasar": _guc(o), "dost": true, "omur": 0.85, "sahip": o, "vurulan": [], "gen": 15.0})
			"tabanca":
				Ses.cal("civi", -4)
				var y := o.bak.rotated(rng.randf_range(-0.05, 0.05))
				mermiler.append({"tur": "percin", "poz": o.poz + Vector2(0, -4) + y * 28.0, "hiz": y * 780.0, "hasar": _guc(o), "dost": true, "omur": 0.45, "sahip": o, "vurulan": []})
			"ney":
				Ses.cal("ney", -2, 0.12)
				mermiler.append({"tur": "dalga", "poz": o.poz + Vector2(0, -4) + o.bak * 26.0, "hiz": o.bak * 430.0, "hasar": _guc(o), "dost": true, "omur": 0.62, "sahip": o, "vurulan": [], "delici": true, "gen": 20.0})
	GelisimEtki.saldiri(self, o, v)
	if o.sal >= 1.0:
		o.sal = -1.0
		o.kombo_t = 0.45

func _ok_at(o: Oyuncu, yon: Vector2, carpan: float) -> void:
	Ses.cal("ok", -2)
	mermiler.append({"poz": o.poz + Vector2(0, -4) + yon * 26.0, "hiz": yon * 820.0, "hasar": _guc(o) * carpan, "dost": true, "omur": 0.75, "sahip": o, "vurulan": []})

func _fisek_at(o: Oyuncu, hedef: Vector2, sure_: float, r: float, carpan: float) -> void:
	Ses.cal("fisek", -4)
	etkiler.append({"tur": "fisek", "bas": o.poz + Vector2(0, -34) + o.bak * 30.0, "poz": hedef, "r": r, "t": 0.0, "sure": sure_, "sahip": o, "carpan": carpan, "renk": Color.from_hsv(rng.randf(), 0.55, 1.0)})

## Alan hasarı: çevredeki düşmanlara vurur, mangalları yakar.
func patlat(p: Vector2, r: float, hasar: float, o: Oyuncu, renk: Color, sersem := 0.0) -> void:
	Ses.cal("patla", -4)
	sarsinti = maxf(sarsinti, 4.0)
	etkiler.append({"tur": "dalga", "poz": p, "r": r, "t": 0.0, "sure": 0.28, "renk": renk})
	_parca(p + Vector2(0, -8), 12, renk, 300, 7, 260)
	for d in dusmanlar:
		var f := d.poz - p
		if f.length() < r + d.r * 0.7:
			vur(d, hasar, f.normalized(), 300.0, o)
			if sersem > 0.0 and not d.boss:
				d.sersem = maxf(d.sersem, sersem)
	for m in mangallar:
		if m.poz.distance_to(p) < r + 16.0:
			_yak(m)

func _kule_kur(o: Oyuncu, p: Vector2, omur: float, ek: bool) -> void:
	if not _sigar(p, 14.0):
		p = o.poz
	if not ek:
		var benim := kuleler.filter(func(k): return k.sahip == o and not k.ek)
		if benim.size() >= 2:
			kuleler.erase(benim[0])
	kuleler.append({"poz": p, "t": 0.0, "omur": omur, "ates": 0.4, "aci": o.bak.angle(), "geri": 0.0, "sahip": o, "ek": ek})
	_parca(p, 8, Color("ffd98a"), 140, 5, 200)

func _kule_tuzak(dt: float) -> void:
	for i in range(kuleler.size() - 1, -1, -1):
		var k = kuleler[i]
		k.t += dt
		k.geri = maxf(0.0, k.geri - dt * 8.0)
		if k.t > k.omur:
			_parca(k.poz + Vector2(0, -16), 10, Color("c9b28a"), 160, 6, 300)
			kuleler.remove_at(i)
			continue
		k.ates -= dt
		var en: Dusman = null
		for d in dusmanlar:
			if not d.durum in GIZLI and d.can > 0.0 and d.poz.distance_to(k.poz) < 340.0 and (en == null or d.poz.distance_to(k.poz) < en.poz.distance_to(k.poz)) and gorur(k.poz, d.poz):
				en = d
		if en:
			k.aci = lerp_angle(k.aci, (en.poz - k.poz).angle(), 1.0 - exp(-14.0 * dt))
			if k.ates <= 0.0:
				var o: Oyuncu = k.sahip
				k.ates = 0.17 if o.mesai_t > 0.0 else 0.5
				k.geri = 1.0
				Ses.cal("civi", -9)
				var y: Vector2 = (en.poz + Vector2(0, -en.r * 0.4) - k.poz).normalized()
				mermiler.append({"tur": "percin", "poz": k.poz + y * 20.0, "hiz": y * 720.0, "hasar": _guc(o) * 1.05, "dost": true, "omur": 0.55, "sahip": o, "vurulan": []})
	for i in range(tuzaklar.size() - 1, -1, -1):
		var q = tuzaklar[i]
		q.t += dt
		if q.t < 0.35:
			continue
		for d in dusmanlar:
			if not d.durum in GIZLI and d.poz.distance_to(q.poz) < 34.0 + d.r:
				tuzaklar.remove_at(i)
				sarsinti = maxf(sarsinti, 7.0)
				patlat(q.poz, 118.0, _guc(q.sahip) * 2.3, q.sahip, Color("ff8ac0"), 0.6)
				GelisimEtki.tuzak_patladi(self, q)
				break

func _beceri(o: Oyuncu) -> void:
	if o.id == "bakrac":
		o.kalkan_t = 2.0
		o.birikim = 0.0
		Ses.cal("kalkan", 1)
	elif o.id == "fitil":
		var benim := tuzaklar.filter(func(q): return q.sahip == o)
		if benim.size() >= 3:
			tuzaklar.erase(benim[0])
		tuzaklar.append({"poz": o.poz, "t": 0.0, "sahip": o})
		Ses.cal("kur")
	elif o.id == "cark":
		_kule_kur(o, o.poz + o.bak * 40.0, 14.0, false)
		Ses.cal("kur", 2)
	elif o.id == "ilmek":
		var h := o.poz + (o.girdi.nisan as Vector2).limit_length(320.0)
		Ses.cal("fisek", -6)
		etkiler.append({"tur": "ag", "bas": o.poz, "poz": h, "r": 125.0, "t": 0.0, "sure": 0.22, "sahip": o, "renk": Color("f79ac6")})
	elif o.id == "susam":
		Ses.cal("kur", 1)
		for i in 3:
			yerdekiler.append({"tur": "simit", "poz": o.poz, "hiz": Vector2.from_angle(o.bak.angle() + (i - 1) * 0.9) * 330.0, "deger": 0, "t": 0.0})
	elif o.id == "poyraz":
		Ses.cal("kilic", 3)
		o.kac_t = 0.2
		o.korunma = maxf(o.korunma, 0.32)
		o.kac_yon = o.bak
		o.kesilen = []
	elif o.id == "zuhre":
		Ses.cal("kukreme", -8)
		etkiler.append({"tur": "kuyu", "poz": o.poz + (o.girdi.nisan as Vector2).limit_length(320.0), "r": 200.0, "t": 0.0, "sure": 1.9, "sahip": o, "tik": 0.0})
	elif o.id == "nefes":
		Ses.cal("sifa", 2)
		etkiler.append({"tur": "dalga", "poz": o.poz, "r": 230.0, "t": 0.0, "sure": 0.6, "renk": Color("8df0c0")})
		for q in oyuncular:
			if q.can > 0.0 and q.poz.distance_to(o.poz) < 230.0:
				q.can = minf(q.maxcan, q.can + q.maxcan * 0.08)
				q.sifa_t = 2.2
				q.soguk = maxf(0.0, q.soguk - 35.0)
	elif o.id == "toka":
		sarsinti = 9.0
		Ses.cal("patla", 1)
		etkiler.append({"tur": "dalga", "poz": o.poz, "r": 150.0, "t": 0.0, "sure": 0.35, "renk": Color("ffd08a")})
		_parca(o.poz, 22, Color("e8f6ff"), 320, 8, 500)
		for d in dusmanlar:
			var f := d.poz - o.poz
			if f.length() < 150.0 + d.r:
				vur(d, _guc(o) * 1.9, f.normalized(), 520.0, o)
				if not d.boss:
					d.sersem = 0.9
		for m in mangallar:
			if (m.poz - o.poz).length() < 170.0:
				_yak(m)
	else:
		for i in 5:
			_ok_at(o, o.bak.rotated((i - 2) * 0.17), 1.05)

func _ozel(o: Oyuncu) -> void:
	var h := o.poz + (o.girdi.nisan as Vector2).limit_length(300.0)
	hud.duyuru_kime(o, Veri.KAHRAMANLAR[o.id].ozel + "!", "", 0.9)
	if o.id == "toka":
		o.korunma = maxf(o.korunma, 0.6)
		etkiler.append({"tur": "ors", "poz": h, "r": 200.0, "t": 0.0, "sure": 0.55, "sahip": o, "vurdu": false})
	elif o.id == "bakrac":
		o.korunma = maxf(o.korunma, 0.5)
		sarsinti = 10.0
		Ses.cal("patla", 2)
		for d in dusmanlar:
			var f := o.poz - d.poz
			if f.length() < 290.0:
				vur(d, _guc(o) * 2.2, f.normalized(), minf(f.length() * 6.0, 900.0), o)
		etkiler.append({"tur": "kalay", "poz": o.poz, "r": 185.0, "t": 0.0, "sure": 4.0, "sahip": o, "tik": 0.3})
	elif o.id == "ilmek":
		etkiler.append({"tur": "makara", "poz": o.poz, "r": 95.0, "t": 0.0, "sure": 2.6, "sahip": o, "tik": 0.0})
	elif o.id == "susam":
		Ses.cal("sifa", 4)
		etkiler.append({"tur": "dalga", "poz": o.poz, "r": 320.0, "t": 0.0, "sure": 0.6, "renk": Color("ffd34d")})
		for q in oyuncular:
			if q.can > 0.0 and q.poz.distance_to(o.poz) < 500.0:
				q.guc_t = 6.0
				q.can = minf(q.maxcan, q.can + q.maxcan * 0.25)
				q.soguk = 0.0
	elif o.id == "poyraz":
		o.korunma = maxf(o.korunma, 1.9)
		etkiler.append({"tur": "kesik", "poz": o.poz, "t": 0.0, "sure": 1.6, "sahip": o, "tik": 0.0})
	elif o.id == "zuhre":
		Ses.cal("sifa", 2)
		etkiler.append({"tur": "tutulma", "poz": o.poz, "r": 260.0, "t": 0.0, "sure": 3.0, "sahip": o, "tik": 0.0})
	elif o.id == "fitil":
		etkiler.append({"tur": "gosteri", "poz": o.poz, "t": 0.0, "sure": 1.7, "sahip": o, "tik": 0.0, "kalan": 10})
	elif o.id == "cark":
		o.mesai_t = 6.0
		Ses.cal("kur", 4)
		for i in 3:
			_kule_kur(o, o.poz + Vector2.from_angle(o.bak.angle() + TAU * (i + 0.5) / 3.0) * 62.0, 7.0, true)
	elif o.id == "nefes":
		Ses.cal("sifa", 4)
		etkiler.append({"tur": "taksim", "poz": o.poz, "r": 235.0, "t": 0.0, "sure": 4.0, "sahip": o, "tik": 0.0})
	else:
		etkiler.append({"tur": "yagmur", "poz": h, "r": 185.0, "t": 0.0, "sure": 2.2, "sahip": o, "tik": 0.0})

func _etkiles(o: Oyuncu) -> void:
	if Odalar.etkiles(self, o):
		return
	for s in sandiklar:
		if not s.acildi and s.buz <= 0.0 and s.poz.distance_to(o.poz) < 90.0:
			s.acildi = true
			Ses.cal("sandik")
			_parca(s.poz + Vector2(0, -26), 26, Color("ffe36b"), 260, 6, 300)
			for q in Ortak.paylasan(self, o):  # birlikte oyunda sandıktan herkese kendi silahı çıkar
				Ortak.gec(self, q)
				var sl := Veri.silah_uret(rng, Veri.KAHRAMANLAR[q.id].silah_tipi, zor, s.sans)
				sl = Zor.odul(self, q, sl, s)
				elmas += 1
				Kayit.veri.elmas = int(Kayit.veri.elmas) + 1
				Kayit.olay("sandik")
				Kayit.silah_ekle(sl)
				hud.silah_bulundu(q, sl)
				Ortak.don(self)
			return
	if portal != Vector2.INF and portal.distance_to(o.poz) < 80.0:
		bitir(true)

func oyuncu_vur(o: Oyuncu, hasar: float, yon: Vector2) -> void:
	if o == koz_o:
		Odalar.koz_vur(self, hasar)
		return
	GelisimEtki.darbe_geldi(self, o)
	if o.can <= 0.0 or o.korunma > 0.0 or bitti or Zor.bos_vurus(self, o, hasar):
		return
	if o.kalkan_t > 0.0:
		o.birikim += hasar
		o.korunma = 0.12
		Ses.cal("kalkan")
		_parca(o.poz + Vector2(0, -24) - yon * 22.0, 8, Color("ffe0a8"), 220, 5, 200)
		yazilar.append({"p": o.poz + Vector2(0, 0), "y": 1.3, "m": "Engel", "t": 0.0, "c": Color("ffd08a"), "b": 18})
		return
	if o.id == "bakrac" and yon.dot(o.bak) < -0.2:
		hasar *= 0.75
	if o.kabuk:
		o.kabuk = false
		o.korunma = 0.5
		Ses.cal("buz_kir", 2)
		_parca(o.poz, 18, Color("bdeefd"), 260, 6, 300)
		return
	hasar *= pow(0.88, nim(o, "zirh")) * (1.2 if lanetler.has("kirilgan") else 1.0)
	hasar = GelisimEtki.hasar_al(self, o, hasar, yon)
	oda_hasar = true
	hud.hasar_parla(hasar / o.maxcan)
	o.can -= hasar
	o.ist.alinan += hasar
	o.soguk = minf(100.0, o.soguk + 5.0)
	o.korunma = 0.55
	o.parla = 1.0
	o.hiz += yon * 300.0
	sarsinti = maxf(sarsinti, 7.0)
	Ses.cal("aci")
	yazilar.append({"p": o.poz + Vector2(0, 0), "y": 1.3, "m": str(roundi(hasar)), "t": 0.0, "c": Color("ff7a6b"), "b": 22})
	if o.can <= 0.0 and nim(o, "ruh") > 0:
		o.nimet.erase("ruh")
		o.can = o.maxcan * 0.5
		o.korunma = 2.0
		Ses.cal("sifa", 5)
		patlat(o.poz, 190.0, _guc(o) * 3.0, o, Color("ffe9a8"), 1.0)
		hud.duyuru_kime(o, "İkinci Şans!", "Tekrar ayaktasın", 1.6)
	if o.can <= 0.0:
		o.can = 0.0
		if ag:
			Ortak.dustu(self, o)
		_parca(o.poz + Vector2(0, -20), 30, Veri.KAHRAMANLAR[o.id].renk, 260, 7, 200)
		if oyuncular.all(func(q): return q.can <= 0.0):
			bitir(false)

func bitir(kazandi: bool) -> void:
	if bitti or (ag and ag.bitir(self, kazandi)):
		return
	bitti = true
	var kazanc := altin if kazandi or ozet.has("koptu") else altin / 2
	Kayit.veri.altin = int(Kayit.veri.altin) + kazanc
	Kosu.bitir(self, kazandi)
	if kazandi and not zor_mod and Ortak.ilerler(self):
		Kayit.veri.derinlik[bolge] = maxi(int(Kayit.veri.derinlik.get(bolge, 0)), bolum)
	Kayit.kaydet()
	Ses.cal("zafer" if kazandi else "yenilgi", 2, 0.0)
	hud.sonuc(kazandi, kazanc)

# ---------- düşmana hasar ----------
func vur(d: Dusman, hasar: float, yon: Vector2, itme: float, o: Oyuncu, hafif := false) -> void:
	if d.can <= 0.0 or d.durum in GIZLI:
		return
	if d.tur == "muhafiz" and not d.durum in ["dinlen"] and d.sersem <= 0.0 and yon.dot(d.bakis) < -0.35:
		hasar *= 0.2
		itme *= 0.4
		Ses.cal("kalkan", -6)
		if rng.randf() < 0.4:
			yazilar.append({"p": d.poz, "y": 1.5, "m": "Kalkan", "t": 0.0, "c": Color("b9c6de"), "b": 15})
	hasar = Canavar2.hasar_sus(self, d, hasar)
	var oz: Array = o.silah.ozellikler
	var kritik := rng.randf() < (0.25 if oz.has("keskin") else 0.1) + 0.1 * nim(o, "kritik")
	hasar *= rng.randf_range(0.9, 1.1) * (1.8 if kritik else 1.0)
	if d.durum == "sersem":
		hasar *= 1.4
	hasar = GelisimEtki.vurus_once(self, d, hasar, o)
	hasar = Zor.vurus(self, d, hasar)
	if hasar < 0.0:  # kabukta kaldı
		return
	if Boss.benim(d):
		hasar = Boss.hasar_al(self, d, hasar)
	Kosu.vurus(o, hasar)
	d.can -= hasar
	d.parla = 1.0
	d.ez = 1.0
	d.itme += yon * itme * (1.4 if oz.has("agir") else 1.0) * (0.06 if d.boss else 1.0)
	if nim(o, "emici") > 0:
		o.can = minf(o.maxcan, o.can + hasar * 0.03 * nim(o, "emici"))
	if rng.randf() < 0.25 * nim(o, "ayaz"):
		d.usu = maxf(d.usu, 1.6)
	if oz.has("yakan") or rng.randf() < 0.2 * nim(o, "yakan"):
		d.yan = 3.0
	if oz.has("buzlayan"):
		d.usu = 2.0
	if oz.has("emici"):
		o.can = minf(o.maxcan, o.can + hasar * 0.06)
	o.ozel = minf(100.0, o.ozel + minf(hasar * 0.16, 6.0) * (1.0 + 0.3 * nim(o, "ozel")))
	_seri_art(o, d, hasar)
	GelisimEtki.vurus_sonra(self, d, hasar, kritik, o)
	Vurus.isabet(self, d, hasar, yon, kritik, itme >= 400.0, hafif)

## Art arda vuruş sayacı: 3 saniye vurmazsan sıfırlanır, her 20 vuruşta ödül verir.
func _seri_art(o: Oyuncu, d: Dusman, hasar: float) -> void:
	seri += 1
	seri_t = 3.0
	en_seri = maxi(en_seri, seri)
	Kayit.olay("seri", seri, true)
	if seri % 20 == 0:
		Ses.cal("seri_ses", 2, 0.0)
		o.ozel = minf(100.0, o.ozel + 8.0)
		for i in 2:
			_dusur("altin", d.poz, 2)
		hud.seri_parla()
	o.vurus_say += 1
	if nim(o, "firtina") > 0 and o.vurus_say % 5 == 0:
		o.vurus_say = 1
		var kalan := 2
		for e in dusmanlar:
			if kalan > 0 and e != d and not e.durum in GIZLI and e.can > 0.0 and e.poz.distance_to(d.poz) < 230.0:
				kalan -= 1
				etkiler.append({"tur": "zincir", "poz": d.poz, "son": e.poz, "t": 0.0, "sure": 0.22})
				e.can -= Boss.hasar_al(self, e, hasar * 0.8) if Boss.benim(e) else hasar * 0.8
				e.parla = 1.0
				yazilar.append({"p": e.poz, "y": e.r * 0.035 + 0.45, "m": str(roundi(hasar * 0.8)), "t": 0.0, "c": Color("b9e8ff"), "b": 18})

func _oldu(d: Dusman) -> void:
	if Canavar2.oldu(self, d):
		return
	var v: Dictionary = Veri.DUSMANLAR[d.tur]
	if Kosu.oldu(self, d):
		return
	oldurulen += 1
	GelisimEtki.oldu(self, d)
	Ses.cal(Veri.BOLGELER[bolge].tema.olum, 1)
	Kayit.olay("yen")
	Kayit.olay("boss" if d.boss else d.tur)
	if bolge != "ayaz":
		Kayit.olay("uzak")
	if d.azgin:
		Kayit.olay("azgin")
		sarsinti = maxf(sarsinti, 8.0)
		if rng.randf() < 0.5:
			_dusur("elmas", d.poz, 1)
	for o in oyuncular:
		if nim(o, "patlak") > 0 and not d.boss:
			patlat(d.poz, 95.0, _guc(o) * 0.9, o, Color("ff8a4a"))
	Vurus.dagit(self, d)
	_parca(d.poz + Vector2(0, -d.r), 40 if d.boss else 8, kirik, 420 if d.boss else 260, 9 if d.boss else 7, 500)
	for i in (18 if d.boss else (6 if d.azgin else 1) + int(rng.randf() < 0.5)):
		_dusur("altin", d.poz, roundi(v.altin * (1.0 + 0.13 * (zor - 1)) + rng.randf() * 0.4))
	if d.tur == "cakil":
		for i in 2:
			dogacak.append({"tur": "cakilcik", "poz": d.poz + Vector2(24 if i else -24, 0), "t": 0.25})
	if rng.randf() < 0.1 or d.boss:
		_dusur("kalp", d.poz, 0)
	for o in oyuncular:
		if o.ayrildi:
			continue
		Ortak.gec(self, o)
		o.ozel = minf(100.0, o.ozel + 4.0)
		var xp := Ortak.odul(self, int(v.xp * (1.0 + 0.4 * (zor - 1))))
		xp_toplam += xp
		if ag:
			Ortak.xp_haber(self, o, xp)
		if Kayit.xp_ekle(o.id, xp) > 0:
			var oran := o.can / o.maxcan
			var dusuk := o.can <= 0.0
			o.seviye = int(Kayit.kahraman(o.id).seviye)
			o.maxcan = Veri.KAHRAMANLAR[o.id].can * Veri.seviye_carpani(o.seviye) * GelisimEtki.can_carpani(o)
			o.can = minf(o.maxcan, o.maxcan * (oran + 0.3)) if not dusuk or ag == null else 0.0
			Ses.cal("seviye")
			_parca(o.poz + Vector2(0, -30), 24, Color("7de08a"), 240, 6)
			hud.duyuru_kime(o, "Seviye %d" % o.seviye, "Canın ve hasarın arttı, 1 yetenek puanı kazandın", 1.6)
		Ortak.don(self)
	if d.boss:
		sarsinti = 16.0
		donma = 0.18
		yavas_t = 0.5
		odak = d.poz
		odak_t = 0.5
		Ses.cal("patla", 3)
		for e in dusmanlar:
			if e != d:
				e.can = 0.0
		dogacak.clear()
		mermiler = mermiler.filter(func(m): return m.dost)
		etkiler = etkiler.filter(func(e): return not e.tur in Boss.TEHLIKELER)

func _dusur(tur: String, p: Vector2, deger: int) -> void:
	yerdekiler.append({"tur": tur, "poz": p, "hiz": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 230), "deger": deger, "t": 0.0})

# ---------- odalar ----------
func _odalar(dt: float) -> void:
	for i in range(dogacak.size() - 1, -1, -1):
		dogacak[i].t -= dt
		if dogacak[i].t <= 0.0:
			_dusman_koy(dogacak[i].tur, dogacak[i].poz)
			dogacak.remove_at(i)
	if oda:
		if Odalar.oda_isle(self, dt):
			return
		if dusmanlar.is_empty() and dogacak.is_empty():
			var toplam := 1 if oda.tur == "boss" else Odalar.dalga_sayisi(self)
			if oda.dalga < toplam:
				_dalga()
			else:
				_oda_bitti()
		return
	for o in oyuncular:
		var h := hucre(o.poz)
		for r in u.odalar:
			if r.rect.has_point(h):
				r.gorundu = true
				if not r.temiz and r.rect.grow(-1).has_point(h):
					if Odalar.gir(self, r):
						if oda:
							return
					elif r.tur == "hazine":
						r.temiz = true
						hud.duyuru("Hazine odası", kural.hazine)
					else:
						_oda_basla(r)
						return

func _oda_basla(r: ZindanUret.Oda) -> void:
	oda = r
	r.aktif = true
	oda_hasar = false
	for o in oyuncular:
		o.kabuk = o.kabuk or nim(o, "kabuk") > 0
	if ag:
		Ortak.topla(self, r)
	for k in r.kapilar:
		kapali[k] = true
		_parca(orta(k), 6, kirik, 120, 6)
	Ses.cal("kapi")
	sarsinti = 5.0
	_akis_t = 0.0
	if r.tur == "boss":
		Ses.muzik("muzik_boss")
		Ses.cal(Veri.BOLGELER[bolge].kukreme, 4)
		sarsinti = 12.0
		odak = orta(u.merkez(r)) + Vector2(0, -60)
		odak_t = 2.1
		hud.duyuru(Veri.DUSMANLAR[Veri.BOLGELER[bolge].boss].ad, Veri.BOLGELER[bolge].ipucu)

func _dalga() -> void:
	oda.dalga += 1
	if oda.tur == "boss":
		dogacak.append({"tur": Veri.BOLGELER[bolge].boss, "poz": orta(u.merkez(oda)) + Vector2(0, -60), "t": 1.3})
		return
	var n := 3 + mini(bolum, 5) + oda.dalga / 2 + mini(oda.id - 1, 2)
	Odalar.dalga(self, Ortak.sayi(self, n))

func _dogur(tur: String, bekle: float) -> void:
	for deneme in 40:
		var h := Vector2i(rng.randi_range(oda.rect.position.x + 1, oda.rect.end.x - 2), rng.randi_range(oda.rect.position.y + 1, oda.rect.end.y - 2))
		var p := orta(h)
		if not dolu(h) and _sigar(p, 22) and oyuncular.all(func(o): return o.poz.distance_to(p) > 170.0):
			dogacak.append({"tur": tur, "poz": p, "t": bekle})
			return

func _dusman_koy(tur: String, p: Vector2) -> void:
	var v: Dictionary = Veri.DUSMANLAR[tur]
	var d := Dusman.new()
	d.tur = tur
	d.poz = p
	d.r = v.r
	d.boss = v.get("boss", false)
	d.maxcan = v.can * Veri.zor_can(zor, bolum) * (Boss.can_carpani(bolum) if Boss.benim(d) else 1.0) * Ortak.can_carpani(self, d.boss or v.has("ara"))
	d.can = d.maxcan
	d.hasar = v.hasar * Veri.zor_hasar(zor, bolum) * Ortak.hasar_carpani(self)
	d.durum = "dogus"
	d.t = rng.randf() * 5.0
	d.bekle = rng.randf_range(0.3, 1.2)
	if not d.boss and not v.has("ara") and oda and oda.id >= 2 and rng.randf() < 0.07 + 0.02 * bolum:
		d.azgin = true
		d.maxcan *= 2.6
		d.can = d.maxcan
		d.hasar *= 1.3
		d.r *= 1.3
		Ses.cal("v_" + tur, 5)
	Kosu.dusman(self, d)
	dusmanlar.append(d)
	_parca(p, 10, kirik, 180, 7, 200)

func _oda_bitti() -> void:
	for k in oda.kapilar:
		kapali.erase(k)
		_parca(orta(k), 6, kirik, 160, 7, 300)
	Ses.cal("oda_temiz", 0, 0.0)
	if not oda_hasar:
		Kayit.olay("temiz")
	Kosu.oda_bitti(self)
	oda.temiz = true
	oda.aktif = false
	var m := orta(u.merkez(oda))
	if oda.tur == "boss":
		sandiklar.append({"poz": m + Vector2(-70, 0), "buz": 0.0, "acik": 0.0, "acildi": false, "sans": 1})
		portal = m + Vector2(90, 10)
		Ses.muzik(Veri.BOLGELER[bolge].muzik)
		_boss_odulu()
		if ag:
			Ortak.boss_bitti(self)
	else:
		for i in 4:
			_dusur("altin", m, 2)
		if rng.randf() < 0.55:
			_dusur("kalp", m, 0)
		nimet_t = 1.0
	oda = null

## Boss yenilince bu bilgisayardaki kayda işlenen ilerleme ve elmas. Birlikte oyunda her bilgisayar kendisi çağırır.
func _boss_odulu() -> void:
	var a: Dictionary = Zor.defter(self)
	var ilerler := Ortak.ilerler(self)
	if int(a.get(bolge, 1)) == bolum and ilerler:
		a[bolge] = bolum + 1
	var ilk := Zor.ilk_adi(self)
	var kazanc := 2 + bolum + (0 if Kayit.veri.ilk_boss.has(ilk) or not ilerler else Zor.ilk_elmas(self))
	if ilerler:
		Kayit.veri.ilk_boss[ilk] = true
	elmas += kazanc
	Kayit.veri.elmas = int(Kayit.veri.elmas) + kazanc
	Ses.cal("elmas", 3)
	Kayit.kaydet()
	var acilan_ada := ""
	if ilerler:
		Zor.boss_bitti(self)
	if bolum == int(Veri.BOLGELER[bolge].bolum_sayisi) and kazanc > 10 and not zor_mod:
		for id in Veri.BOLGELER:
			if Veri.BOLGELER[id].onceki == bolge:
				acilan_ada = Veri.BOLGELER[id].ad
	hud.duyuru_kime(oyuncular[yerel], "Boss yenildi! +%d elmas" % kazanc, "Yeni ada açıldı: %s!" % acilan_ada if acilan_ada != "" else "Sandığını al, sonra ışığa gir", 4.5)

# ---------- düşman yapay zekâsı ----------
func _yakin(p: Vector2) -> Oyuncu:
	var en: Oyuncu = null
	for o in oyuncular:
		if o.can > 0.0 and (en == null or o.poz.distance_to(p) < en.poz.distance_to(p)):
			en = o
	return en

func _yol(d: Dusman, o: Oyuncu) -> Vector2:
	if gorur(d.poz, o.poz):
		return (o.poz - d.poz).normalized()
	var h := hucre(d.poz)
	if akis.has(h):
		return (orta(akis[h]) - d.poz).normalized()
	return (o.poz - d.poz).normalized()

func _durum(d: Dusman, s: String) -> void:
	if s == "hazir" and not d.boss:
		Ses.cal("v_" + d.tur, -5, 0.15)
	elif s == "yuvarlan":
		Ses.cal("yuvarlan", -4)
	d.durum = s
	d.td = 0.0
	d.isaret = {}
	d.vurdu = false

func _dusman(d: Dusman, dt: float) -> void:
	d.t += dt * (0.55 if d.usu > 0.0 else 1.0)
	d.td += dt
	d.parla = maxf(0.0, d.parla - dt * 7.0)
	d.ez = maxf(0.0, d.ez - dt * 6.0)
	d.sars = maxf(0.0, d.sars - dt * 5.0)
	d.usu = maxf(0.0, d.usu - dt)
	d.bekle -= dt
	if d.yan > 0.0:
		d.yan -= dt
		d.yan_t -= dt
		if d.yan_t <= 0.0:
			d.yan_t = 0.5
			var h := 3.0 + (d.maxcan * 0.003 if d.boss else d.maxcan * 0.04)
			d.can -= h
			_parca(d.poz + Vector2(0, -d.r), 3, Color("ff8a2b"), 70, 6, -160)
			yazilar.append({"p": d.poz + Vector2(0, 0), "y": d.r * 0.035 + 0.45, "m": str(roundi(h)), "t": 0.0, "c": Color("ffa04d"), "b": 15})
	if d.itme.length() > 4.0:
		yurut(d, d.itme * dt, d.r * 0.8)
		d.itme *= exp(-9.0 * dt)
	if d.durum == "dogus":
		if d.td > 0.35:
			_durum(d, "yuru")
		return
	if d.sersem > 0.0 and Veri.DUSMANLAR[d.tur].has("ara"):  # ara boss sersemlemez, yavaşlar
		d.usu = maxf(d.usu, d.sersem)
		d.sersem = 0.0
	if d.sersem > 0.0:
		d.sersem -= dt
		_durum(d, "yuru")
		return
	var o: Oyuncu = Odalar.hedef(self, d)
	if o == null:
		return
	var f := o.poz - d.poz
	var uz := f.length()
	if d.durum in ["yuvarlan", "kos", "sersem", "atil"] or (d.durum == "hazir" and d.tur in ["muhafiz", "civata", "nisanci", "cirpan"]):
		d.bakis = d.hedef
	elif d.tur == "muhafiz":  # ağır döner, arkasına dolanılabilir
		d.bakis = Vector2.from_angle(rotate_toward(d.bakis.angle(), f.angle(), 2.3 * dt))
	elif d.durum != "don":
		d.bakis = f.normalized()
	if d.durum in ["yuru", "hazir"] and absf(f.x) > 6.0:
		d.yon = signf(f.x)
	var hz: float = Veri.DUSMANLAR[d.tur].hiz * (0.55 if d.usu > 0.0 else 1.0)
	match d.tur:
		"buzcuk": _buzcuk(d, o, f, uz, hz, dt)
		"kiragi": _kiragi(d, o, f, uz, hz, dt)
		"sarkit": _sarkit(d, o, f, uz, hz, dt)
		_: Canavar.isle(self, d, o, f, uz, hz, dt)

func _buzcuk(d: Dusman, o: Oyuncu, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if d.durum == "yuru":
		yurut(d, _yol(d, o) * hz * (0.35 + 1.3 * absf(sin(d.t * 7.0))) * dt, 13)
		if uz < 54.0:
			_durum(d, "hazir")
	elif d.durum == "hazir" and d.td > 0.38:
		if uz < 66.0:
			oyuncu_vur(o, d.hasar, f.normalized())
		d.itme = f.normalized() * 160.0
		_durum(d, "dinlen")
	elif d.durum == "dinlen" and d.td > 0.6:
		_durum(d, "yuru")

func _kiragi(d: Dusman, o: Oyuncu, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if d.durum == "yuru":
		var y := _yol(d, o)
		if uz < 190.0:
			y = -f.normalized()
		elif uz < 310.0 and gorur(d.poz, o.poz):
			y = f.normalized().orthogonal() * (1.0 if sin(d.t * 0.7) > 0.0 else -1.0) * 0.6
		yurut(d, y * hz * dt, 13)
		if d.bekle <= 0.0 and uz < 430.0 and gorur(d.poz, o.poz):
			_durum(d, "hazir")
	elif d.durum == "hazir" and d.td > 0.55:
		var n := 1 if bolum < 3 else 3
		for i in n:
			var y := f.normalized().rotated((i - (n - 1) / 2.0) * 0.28)
			mermiler.append({"poz": d.poz + y * 18.0, "hiz": y * 300.0, "hasar": d.hasar, "dost": false, "omur": 2.2})
		Ses.cal("buz", -6)
		d.bekle = rng.randf_range(1.5, 2.4)
		_durum(d, "yuru")

func _sarkit(d: Dusman, o: Oyuncu, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if d.durum == "yuru":
		yurut(d, _yol(d, o) * hz * dt, 15)
		if uz < 270.0 and d.bekle <= 0.0 and gorur(d.poz, o.poz):
			_durum(d, "hazir")
	elif d.durum == "hazir":
		if d.td < 0.45:
			d.hedef = f.normalized()
		if d.td > 0.65:
			d.yon = 1.0 if d.hedef.x >= 0.0 else -1.0
			_durum(d, "yuvarlan")
	elif d.durum == "yuvarlan":
		var carpti := yurut(d, d.hedef * 520.0 * dt, 15)
		if uz < 38.0 and not d.vurdu:
			d.vurdu = true
			oyuncu_vur(o, d.hasar, d.hedef)
		if carpti:
			d.sersem = 0.9
			Ses.cal("kapi", -6)
			d.bekle = 1.0
			_durum(d, "yuru")
		elif d.td > 0.65:
			d.bekle = rng.randf_range(1.0, 1.8)
			_durum(d, "yuru")

func _ayir() -> void:
	for i in dusmanlar.size():
		for j in range(i + 1, dusmanlar.size()):
			var a := dusmanlar[i]
			var b := dusmanlar[j]
			var f := b.poz - a.poz
			var en := (a.r + b.r) * 0.95
			var l := f.length()
			if l < en and l > 0.01:
				var k := f / l * (en - l) * 0.5
				if not a.boss:
					yurut(a, -k, a.r * 0.7)
				if not b.boss:
					yurut(b, k, b.r * 0.7)

# ---------- mermi, eşya, mangal, etki ----------
func _mermi(dt: float) -> void:
	for i in range(mermiler.size() - 1, -1, -1):
		var m = mermiler[i]
		m.omur -= dt
		if m.get("tur", "") == "dalga":
			m.gen += dt * 38.0
		elif m.get("tur", "") == "yildiz":
			var en: Dusman = null
			for d in dusmanlar:
				if not d.durum in GIZLI and not m.vurulan.has(d) and d.poz.distance_to(m.poz) < 210.0 and (en == null or d.poz.distance_to(m.poz) < en.poz.distance_to(m.poz)):
					en = d
			if en:
				m.hiz = m.hiz.lerp((en.poz - m.poz).normalized() * 540.0, 1.0 - exp(-7.0 * dt))
		elif m.get("tur", "") == "simit":
			m.gidis -= dt
			if m.gidis <= 0.0:
				if not m.has("donus"):
					m.donus = true
					m.vurulan.clear()
				m.hiz = (m.sahip.poz - m.poz).normalized() * 700.0
				if m.poz.distance_to(m.sahip.poz) < 26.0:
					mermiler.remove_at(i)
					continue
		var bitir_ := false
		for adim in 2:
			m.poz += m.hiz * dt * 0.5
			if m.dost:
				for mg in mangallar:
					if mg.poz.distance_to(m.poz) < 30.0:
						_yak(mg)
				for d in dusmanlar:
					if not d.durum in GIZLI and not m.vurulan.has(d) and ((d.poz + Vector2(0, -d.r * 0.4)) - m.poz).length() < d.r + float(m.get("gen", 11.0)):
						var tur: String = m.get("tur", "ok")
						vur(d, m.hasar, m.hiz.normalized(), 30.0 if tur in ["percin", "igne"] else 130.0, m.sahip, tur in ["percin", "igne", "ates"])
						if tur == "ates":
							d.yan = maxf(d.yan, 2.0)
						elif tur == "yildiz":
							_zincir(d, m)
						GelisimEtki.mermi_carpti(self, m, d)
						if tur == "dalga":
							d.usu = maxf(d.usu, 1.2)
						if m.get("delici", false):
							m.vurulan.append(d)
							continue
						bitir_ = true
						break
			else:
				for o in oyuncular:
					if o.can > 0.0 and o.poz.distance_to(m.poz) < 21.0:
						if o.kac_t > 0.0:
							continue
						oyuncu_vur(o, m.hasar, m.hiz.normalized())
						bitir_ = true
			if bitir_:
				break
			if dolu(hucre(m.poz)):
				if m.get("tur", "") == "simit":
					m.gidis = 0.0
					break
				bitir_ = true
				break
		if bitir_ or m.omur <= 0.0:
			if m.dost:
				GelisimEtki.mermi_bitti(self, m)
			_parca(m.poz + Vector2(0, -14), 3, Color("e8d3b0") if m.dost else kirik, 90, 4)
			mermiler.remove_at(i)

## Zühre'nin yıldızı çarpınca yakındaki iki düşmana daha sıçrar.
func _zincir(d: Dusman, m: Dictionary) -> void:
	var kalan := 2
	for e in dusmanlar:
		if kalan > 0 and e != d and not e.durum in GIZLI and e.can > 0.0 and e.poz.distance_to(d.poz) < 180.0:
			kalan -= 1
			etkiler.append({"tur": "zincir", "poz": d.poz, "son": e.poz, "t": 0.0, "sure": 0.22})
			vur(e, m.hasar * 0.6, (e.poz - d.poz).normalized(), 60.0, m.sahip, true)

func _hayvan(h: Hayvan, dt: float) -> void:
	var o := h.sahip
	var v: Dictionary = Veri.HAYVANLAR[h.tur]
	h.bekle -= dt
	h.vur_t = maxf(0.0, h.vur_t - dt)
	var en: Dusman = null
	for d in dusmanlar:
		if not d.durum in GIZLI and d.can > 0.0 and d.poz.distance_to(o.poz) < 380.0 and (en == null or d.poz.distance_to(h.poz) < en.poz.distance_to(h.poz)):
			en = d
	if o.can <= 0.0:
		en = null
	var ucan := h.tur in ["kul", "isil"]
	var hedef := o.poz - o.bak * 46.0 + o.bak.orthogonal() * 34.0
	var hasar: float = v.hasar * Veri.seviye_carpani(o.seviye) * (1.0 + 0.22 * (zor - 1)) * (1.35 if o.guc_t > 0.0 else 1.0) * (1.0 + 0.6 * nim(o, "dost")) * Gelisim.hayvan_carpani(h.seviye)
	if h.tur == "isil":
		o.soguk = maxf(0.0, o.soguk - 1.7 * dt)
		if h.bekle <= 0.0:
			h.bekle = v.sure
			h.vur_t = 0.3
			if o.can > 0.0 and o.can < o.maxcan:
				o.can = minf(o.maxcan, o.can + o.maxcan * 0.012)
				_parca(o.poz + Vector2(0, -20), 3, Color("fff07a"), 60, 5, -160)
			if en and en.poz.distance_to(h.poz) < 190.0:
				etkiler.append({"tur": "zincir", "poz": h.poz, "son": en.poz, "t": 0.0, "sure": 0.2})
				vur(en, hasar, (en.poz - h.poz).normalized(), 20.0, o, true)
	elif en:
		var f := en.poz - h.poz
		var yakin := 150.0 if h.tur == "kul" else (74.0 if h.tur == "topuz" else 26.0) + en.r
		hedef = en.poz - f.normalized() * yakin * 0.9
		h.bak = f.normalized()
		if h.bekle <= 0.0 and f.length() < yakin + (120.0 if h.tur == "kul" else 14.0) and gorur(h.poz, en.poz):
			h.bekle = v.sure
			h.vur_t = 0.3
			if h.tur == "comar":
				Ses.cal("hav", -8)
				vur(en, hasar, h.bak, 90.0, o, true)
				en.usu = maxf(en.usu, 1.0)
			elif h.tur == "topuz":
				Ses.cal("patla", -8)
				etkiler.append({"tur": "dalga", "poz": h.poz, "r": 100.0, "t": 0.0, "sure": 0.25, "renk": Color("f0a04a")})
				for d in dusmanlar:
					if d.poz.distance_to(h.poz) < 100.0 + d.r:
						vur(d, hasar, (d.poz - h.poz).normalized(), 220.0, o, true)
						if not d.boss:
							d.sersem = maxf(d.sersem, 0.6)
			else:
				Ses.cal("ates", -8)
				mermiler.append({"tur": "ates", "poz": h.poz + h.bak * 20.0, "hiz": h.bak * 460.0, "hasar": hasar, "dost": true, "omur": 0.8, "sahip": o, "vurulan": [], "gen": 14.0})
	var y := hedef - h.poz
	if h.poz.distance_to(o.poz) > 560.0 or (oda and not oda.rect.has_point(hucre(h.poz))):
		h.poz = o.poz
		_parca(h.poz, 8, Color("ffffff"), 100, 5)
	elif y.length() > 12.0:
		var ad := y.limit_length(minf(330.0, 120.0 + y.length() * 2.2) * dt)
		if ucan:
			h.poz += ad
		else:
			yurut(h, ad, 11.0)
		if not en or h.tur == "isil":
			h.bak = y.normalized()
		h.yuru = lerpf(h.yuru, 1.0, 0.2)
	else:
		h.yuru = lerpf(h.yuru, 0.0, 0.2)
	h.faz += dt * (6.0 + 10.0 * h.yuru)

func _yerdeki(dt: float) -> void:
	for i in range(yerdekiler.size() - 1, -1, -1):
		var e = yerdekiler[i]
		e.t += dt
		e.hiz *= exp(-4.0 * dt)
		if _sigar(e.poz + e.hiz * dt, 6.0):
			e.poz += e.hiz * dt
		var o := _yakin(e.poz)
		if o == null or e.t < 0.45 or (e.tur == "kalp" and o.can >= o.maxcan) or (e.tur == "simit" and o.can >= o.maxcan and o.soguk < 20.0):
			continue
		var l := e.poz.distance_to(o.poz) as float
		if l < (170.0 if oda else 420.0):
			e.poz = e.poz.move_toward(o.poz, dt * 520.0)
		if l < 24.0:
			if e.tur == "elmas":
				for q in Ortak.paylasan(self, o):
					Ortak.gec(self, q)
					elmas += 1
					Kayit.veri.elmas = int(Kayit.veri.elmas) + 1
					Ortak.don(self)
				Ses.cal("elmas", 2)
			elif e.tur == "simit":
				o.can = minf(o.maxcan, o.can + o.maxcan * 0.13)
				o.soguk = maxf(0.0, o.soguk - 30.0)
				Ses.cal("sifa", -6)
				GelisimEtki.simit_yedi(o)
				_parca(o.poz + Vector2(0, -30), 8, Color("ffd98a"), 120, 5)
			elif e.tur == "altin":
				var kz := roundi(e.deger * (1.0 + 0.35 * nim(o, "altin")) * Odalar.altin_carpani(self) + rng.randf() * 0.49)
				if ag:
					Ortak.altin_paylas(self, e)
				else:
					altin += kz
				Kayit.olay("altin", kz)
				Ses.cal("altin", -6)
			else:
				o.can = minf(o.maxcan, o.can + o.maxcan * 0.2)
				Ses.cal("seviye", -4)
				_parca(o.poz + Vector2(0, -30), 8, Color("ff7a8a"), 120, 5)
			yerdekiler.remove_at(i)

func _yak(m: Dictionary) -> void:
	if m.yanik <= 0.0:
		Ses.cal({"ayaz": "ates", "egrelti": "cicek_ac", "kizil": "su_fiski", "demirkale": "can"}[bolge], 3)
		Kayit.olay("mangal")
		_parca(m.poz + Vector2(0, -30), 14, Color("ffb03b"), 160, 6, -200)
		m.yanik = 22.0

func _mangal_sandik(dt: float) -> void:
	for o in oyuncular:
		o.isiniyor = false
	for m in mangallar:
		if m.yanik <= 0.0:
			continue
		m.yanik -= dt
		if rng.randf() < 0.12:
			_parca(m.poz + Vector2(rng.randf_range(-12, 12), -34), 1, Veri.BOLGELER[bolge].tema.kaynak_isik, 30, 4, 60 if bolge == "kizil" else -120)
		for o in oyuncular:
			if o.can > 0.0 and o.poz.distance_to(m.poz) < 135.0:
				o.isiniyor = true
				o.soguk = maxf(0.0, o.soguk - 38.0 * dt)
				o.can = minf(o.maxcan, o.can + 2.5 * dt)
		for s in sandiklar:
			if s.buz > 0.0 and s.poz.distance_to(m.poz) < 180.0:
				s.buz = maxf(0.0, s.buz - dt / 2.2)
				if rng.randf() < 0.3:
					_parca(s.poz + Vector2(rng.randf_range(-24, 24), -20), 1, Color("bdeefd"), 30, 4, 300)
	for s in sandiklar:
		if s.acildi:
			s.acik = minf(1.0, s.acik + dt * 4.0)

func _etki(dt: float) -> void:
	for i in range(etkiler.size() - 1, -1, -1):
		var e = etkiler[i]
		e.t += dt
		GelisimEtki.etki(self, e, dt)
		match e.tur:
			"havan":
				if e.t >= e.sure:
					Ses.cal("patla" if e.model != "m_tukuruk" else "tukur", -4)
					sarsinti = maxf(sarsinti, 4.0)
					_parca(e.poz, 12, e.renk, 260, 7, 260)
					etkiler.append({"tur": "dalga", "poz": e.poz, "r": e.r, "t": 0.0, "sure": 0.22, "renk": e.renk})
					for o in oyuncular:
						if o.poz.distance_to(e.poz) < e.r + 10.0 and o.kac_t <= 0.0:
							oyuncu_vur(o, e.hasar, (o.poz - e.poz).normalized())
					if e.iz > 0.0:
						etkiler.append({"tur": "birikinti", "poz": e.poz, "r": e.r * 0.95, "t": 0.0, "sure": e.iz, "renk": e.renk})
			"birikinti":
				for o in oyuncular:
					if o.poz.distance_to(e.poz) < e.r and o.kac_t <= 0.0 and o.can > 0.0:
						o.soguk = minf(100.0, o.soguk + 24.0 * dt * pow(0.5, nim(o, "soguk")))
						if o.korunma <= 0.0:
							o.can = maxf(1.0, o.can - dt * 3.0 * (1.0 + 0.15 * (zor - 1)))
			"halka":
				var r: float = e.r * e.t / e.sure
				for o in oyuncular:
					if absf(o.poz.distance_to(e.poz) - r) < 20.0 and not e.vurulan.has(o) and o.kac_t <= 0.0:
						e.vurulan.append(o)
						oyuncu_vur(o, e.hasar, (o.poz - e.poz).normalized())
			"ors":
				if e.t > 0.42 and not e.vurdu:
					e.vurdu = true
					sarsinti = 18.0
					donma = 0.08
					Ses.cal("patla", 5)
					_parca(e.poz, 40, Color("ff8a2b"), 420, 9, 200)
					etkiler.append({"tur": "dalga", "poz": e.poz, "r": e.r, "t": 0.0, "sure": 0.4, "renk": Color("ff9d3b")})
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r:
							vur(d, _guc(e.sahip) * 6.5 * float(e.get("carpan", 1.0)), (d.poz - e.poz).normalized(), 480.0, e.sahip)
							d.yan = 3.0
					for o in oyuncular:
						if o.poz.distance_to(e.poz) < e.r + 80.0:
							o.soguk = 0.0
					for m in mangallar:
						if m.poz.distance_to(e.poz) < e.r:
							_yak(m)
			"fisek":
				if e.t >= e.sure:
					patlat(e.poz, e.r, _guc(e.sahip) * e.carpan, e.sahip, e.renk)
			"gosteri":
				e.tik -= dt
				if e.tik <= 0.0 and e.kalan > 0:
					e.tik = 0.15
					e.kalan -= 1
					var o: Oyuncu = e.sahip
					var yakin := dusmanlar.filter(func(d): return d.poz.distance_to(o.poz) < 460.0)
					var h := o.poz + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 220)
					if not yakin.is_empty():
						h = yakin[rng.randi() % yakin.size()].poz + Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24))
					_fisek_at(o, h, 0.5, 98.0, 1.5)
			"ag":
				if e.t >= e.sure:
					etkiler.append({"tur": "dugum", "poz": e.poz, "r": e.r, "t": 0.0, "sure": 1.5})
					Ses.cal("kapi", -6)
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r:
							vur(d, _guc(e.sahip) * 3.0, Vector2.ZERO, 0.0, e.sahip)
							if d.boss:
								d.usu = 2.5
							else:
								d.sersem = maxf(d.sersem, 1.5)
			"kuyu":
				for d in dusmanlar:
					var f: Vector2 = e.poz - d.poz
					if f.length() < e.r + d.r and f.length() > 16.0 and not d.boss:
						yurut(d, f.normalized() * minf(f.length() * 4.0, 300.0) * dt, d.r * 0.7)
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.3
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r:
							vur(d, _guc(e.sahip) * 0.5, Vector2.ZERO, 0.0, e.sahip, true)
							d.usu = maxf(d.usu, 0.5)
			"makara":
				e.poz = e.sahip.poz
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.05
					Ses.cal("ok", -12)
					for i2 in 3:
						var y := Vector2.from_angle(e.t * 9.0 + TAU * i2 / 3.0)
						mermiler.append({"tur": "igne", "poz": e.poz + y * 26.0, "hiz": y * 760.0, "hasar": _guc(e.sahip) * 1.3, "dost": true, "omur": 0.42, "sahip": e.sahip, "vurulan": []})
			"kesik":
				e.tik -= dt
				var o2: Oyuncu = e.sahip
				if e.tik <= 0.0:
					e.tik = 0.12
					var yakin := dusmanlar.filter(func(d): return not d.durum in GIZLI and d.can > 0.0 and d.poz.distance_to(e.poz) < 380.0)
					if yakin.is_empty():
						o2.gizli = 0.0
					else:
						var d: Dusman = yakin[rng.randi() % yakin.size()]
						var y := Vector2.from_angle(rng.randf() * TAU)
						o2.gizli = 0.14
						Ses.cal("kilic", -3)
						etkiler.append({"tur": "kavis", "poz": d.poz - y * 30.0, "aci": y.angle(), "r": 90.0, "t": 0.0, "sure": 0.2, "agir": false, "ters": rng.randf() < 0.5, "renk": Color("7ff0f5")})
						vur(d, _guc(o2) * 1.7, y, 60.0, o2)
			"tutulma":
				e.poz = e.sahip.poz
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.24
					Ses.cal("yildiz", -4)
					var yakin := dusmanlar.filter(func(d): return not d.durum in GIZLI and d.poz.distance_to(e.poz) < 540.0)
					for i2 in mini(3, yakin.size()):
						var d: Dusman = yakin.pop_at(rng.randi() % yakin.size())
						etkiler.append({"tur": "sutun", "poz": d.poz, "t": 0.0, "sure": 0.3})
						vur(d, _guc(e.sahip) * 1.25, Vector2.ZERO, 0.0, e.sahip, true)
			"kalay":
				for o in oyuncular:
					if o.poz.distance_to(e.poz) < e.r:
						o.soguk = maxf(0.0, o.soguk - 40.0 * dt)
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.4
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r * 0.5:
							vur(d, _guc(e.sahip) * 0.7, Vector2.ZERO, 0.0, e.sahip, true)
							d.usu = maxf(d.usu, 0.6)
							d.yan = maxf(d.yan, 1.0)
			"taksim":
				e.poz = e.sahip.poz
				for o in oyuncular:
					if o.can > 0.0 and o.poz.distance_to(e.poz) < e.r:
						o.can = minf(o.maxcan, o.can + o.maxcan * 0.055 * dt)
						o.soguk = maxf(0.0, o.soguk - 15.0 * dt)
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.4
					Ses.cal("ney", -8, 0.25)
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r:
							vur(d, _guc(e.sahip) * 1.0, (d.poz - e.poz).normalized(), 60.0, e.sahip, true)
							d.usu = maxf(d.usu, 0.9)
			"yagmur":
				e.tik -= dt
				if e.tik <= 0.0:
					e.tik = 0.2
					Ses.cal("ok", -5)
					for d in dusmanlar:
						if d.poz.distance_to(e.poz) < e.r + d.r:
							vur(d, _guc(e.sahip) * 0.85, Vector2.ZERO, 0.0, e.sahip)
							d.usu = 0.5
			_:
				Boss.etki(self, e, dt)
				Canavar2.etki(self, e, dt)
		if e.t > e.sure:
			for j in etkiler.size():
				if is_same(etkiler[j], e):
					etkiler.remove_at(j)
					break

## Yönü belli tek parça: körüğün üflediği hava, topacın çektiği kum.
func _tane(p: Vector2, h: Vector2, renk: Color) -> void:
	if Ag.simde:
		ag.esit.tane(p, h, renk)
	parca.append({"p": p, "h": h, "y": 0.4, "vy": 0.1, "o": 0.5, "o0": 0.5, "c": renk, "b": 9.0, "g": 0.0})

func _parca(p: Vector2, n: int, renk: Color, hiz: float, boy: float, yer := 0.0) -> void:
	if Ag.simde:
		ag.esit.parca(p, n, renk, hiz, boy, yer)
	for i in n:
		if parca.size() > 260:
			return
		var o := rng.randf_range(0.25, 0.6)
		var ac := rng.randf() * TAU
		var hz := rng.randf_range(0.3, 1.0) * hiz
		parca.append({"p": p + Vector2(0, 18), "h": Vector2.from_angle(ac) * hz * 0.8, "y": rng.randf_range(0.2, 0.6), "vy": hz / 90.0, "o": o, "o0": o, "c": renk, "b": boy * rng.randf_range(0.6, 1.2), "g": yer})
