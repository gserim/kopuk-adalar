class_name Odalar
## Özel odaların kuralları: tüccar, lanetli sandık, tuzaklı geçit, savunma, gizli oda, ara boss ve yol ayrımı.
## z: zindan. Durum z üzerindeki listelerde durur (koz, tuzak_d, tehlikeler, tuccarlar, lanetliler, lanetler, gizliler, tabelalar, muhur).
## Görüntüsü gorunum_oda.gd, pencereleri ve göstergeleri hud_oda.gd içinde.

const TURLER := {
	"tuccar": {"ad": "Gezgin tüccar", "renk": Color("7fd06a"), "acik": "Altınla alışveriş"},
	"lanet": {"ad": "Lanetli sandık", "renk": Color("b05cff"), "acik": "Büyük ödül, ağır bedel"},
	"tuzak": {"ad": "Tuzaklı geçit", "renk": Color("ff8a3b"), "acik": "Süreye karşı, sonunda sandık"},
	"savunma": {"ad": "Dalga savunması", "renk": Color("5fc4ff"), "acik": "Koru, ne kadar sağlamsa ödül o kadar büyük"},
	"gizli": {"ad": "Gizli oda", "renk": Color("ff9ad8"), "acik": ""},
	"araboss": {"ad": "Ara boss", "renk": Color("ff5a5a"), "acik": ""},
}

## Lanetler zindanın sonuna kadar sürer; tüccar para karşılığı siler. "pusu" kalıcı değildir.
const LANETLER := {
	"agir": {"ad": "Kurşun Ayak", "ikon": "adim", "acik": "Yürüme hızın %12 düşer"},
	"kirilgan": {"ad": "Cam Kemik", "ikon": "kalkan", "acik": "Aldığın hasar %20 artar"},
	"kese": {"ad": "Delik Kese", "ikon": "para", "acik": "Topladığın altının üçte biri dökülür"},
	"hararet": {"ad": "Ters Rüzgâr", "ikon": "ruzgar", "acik": "Ada tehlikesi yarı yarıya daha hızlı dolar"},
	"pusu": {"ad": "Pusu", "ikon": "kilic", "acik": "Kapılar kapanır, iki dalga canavar saldırır"},
}

const KOZ_ADI := {"ayaz": "Son Köz", "egrelti": "Işıyan Tohum", "kizil": "Serin Pınar", "demirkale": "Fısıltı Çanı"}

static func _parca(z, p: Vector2, n: int, renk: Color, hiz := 220.0, boy := 6.0, yer := 0.0) -> void:
	z._parca(p, n, renk, hiz, boy, yer)

static func _elmas(z, n: int) -> void:
	z.elmas += n
	Kayit.veri.elmas = int(Kayit.veri.elmas) + n

static func fiyat_carpani(z) -> float:
	return 1.0 + 0.13 * (z.zor - 1)

static func kur(z) -> void:
	for r in z.u.odalar:
		var m: Vector2 = z.orta(z.u.merkez(r))
		match r.tur:
			"tuccar": z.tuccarlar.append({"oda": r.id, "poz": m + Vector2(0, -56), "mallar": [], "gezildi": false})
			"lanet":
				var ids: Array = LANETLER.keys().filter(func(q): return q != "pusu")
				z.lanetliler.append({"oda": r.id, "poz": m + Vector2(0, -30), "lanet": "pusu" if z.rng.randf() < 0.4 else ids[z.rng.randi() % ids.size()], "durum": 0, "acik": 0.0, "bakildi": false})
		if r.es >= 0:  # yol ayrımının kapısındaki tabela
			var a = z.u.odalar[r.ana]
			var k: Vector2i = a.kapi[r.id][1]
			var d: Vector2i = (z.u.merkez(r) - z.u.merkez(a)).sign()
			z.tabelalar.append({"oda": r.id, "ana": r.ana, "tur": r.tur, "kapi": z.orta(k), "poz": z.orta(k - d + Vector2i(d.y, d.x).abs() * 2), "durum": 0})
	for i in z.u.gizli.size():
		var g: Dictionary = z.u.gizli[i]
		z.gizliler.append({"oda": g.oda, "no": i, "poz": z.orta(g.duvar[1]), "yon": Vector2(g.yon), "can": 3, "parla": 0.0, "bekle": 0.0, "acik": false})

# ---------- odaya giriş ----------
## Özel odaysa true döner; o zaman sıradan dövüş başlamaz.
static func gir(z, r) -> bool:
	if r.es >= 0 and not z.u.odalar[r.es].temiz:
		_yol_sec(z, r)
	var m: Vector2 = z.orta(z.u.merkez(r))
	match r.tur:
		"tuccar":
			r.temiz = true
			z.Ses_cal("v_fokur", 1)
			z.hud.duyuru("Gezgin tüccar Fokur", "Zindanda topladığın altınla alışveriş yap")
		"lanet":
			r.temiz = true
			z.Ses_cal("lanet", 0)
			z.hud.duyuru("Lanetli sandık", "Açmadan önce bedelini oku")
		"gizli":
			r.temiz = true
			z.hud.duyuru("Gizli oda!", "Bunu herkes bulamaz")
		"savunma":
			z._oda_basla(r)
			var mc: float = 210.0 * (1.0 + 0.25 * (mini(z.bolum, 3) - 1)) * (1.0 + 0.32 * (z.zor - 1)) * pow(1.09, maxi(0, z.bolum - 3)) * (1.0 + 0.5 * (z.oyuncular.size() - 1))
			z.koz = {"poz": m, "can": mc, "maxcan": mc, "t": 0.0, "sure": 24.0 + 3.0 * mini(z.bolum, 4), "dalga_t": 1.0, "parla": 0.0, "oda": r.id, "durum": 0}
			z.hud.duyuru("%s sönmesin!" % KOZ_ADI[z.bolge] if z.bolge == "ayaz" else "%s yaşasın!" % KOZ_ADI[z.bolge], "Süre dolana kadar canavarları uzak tut")
		"tuzak":
			z._oda_basla(r)
			var l := []
			for q in [Vector2(-6, -3), Vector2(6, 3), Vector2(6, -3), Vector2(-6, 3)]:
				l.append({"poz": m + q * z.T, "yandi": false})
			z.tuzak_d = {"oda": r.id, "poz": m, "t": 0.0, "sure": 27.0, "vakit": 1.6, "sira": 0, "muhurler": l, "durum": 0}
			z.hud.duyuru("Tuzaklı geçit", "Süre dolmadan dört mühre bas, kırmızı yerlerden kaç")
		"araboss":
			z._oda_basla(r)
			z.odak = m + Vector2(0, -40)
			z.odak_t = 1.7
			Ses.muzik("muzik_boss")
			var b: Dictionary = Veri.BOLGELER[z.bolge]
			z.Ses_cal("v_" + b.ara, 5)
			z.hud.duyuru(Veri.DUSMANLAR[b.ara].ad, Veri.DUSMANLAR[b.ara].ipucu)
		_: return false
	return true

## Ayrımda bir oda seçilince öbürü göçer, bir daha açılmaz.
static func _yol_sec(z, r) -> void:
	var es = z.u.odalar[r.es]
	es.temiz = true
	for ko in es.bag:
		var komsu = z.u.odalar[ko]
		for k in komsu.kapi[es.id]:
			komsu.kapilar.erase(k)
			z.kapali[k] = true
			z.muhur[k] = true
		_parca(z, z.orta(komsu.kapi[es.id][1]), 16, z.kirik, 260, 9, 420)
	for q in z.tabelalar:
		if q.ana == r.ana:
			q.durum = 1 if q.oda == r.id else 2
	z.Ses_cal("yikil", 0)
	z.sarsinti = maxf(z.sarsinti, 7.0)
	for o in z.oyuncular:  # öbür yolda kalan arkadaş varsa yanımıza gelir
		if o.can > 0.0 and es.rect.grow(4).has_point(z.hucre(o.poz)) and not r.rect.grow(1).has_point(z.hucre(o.poz)):
			o.poz = z.orta(z.u.merkez(r))

# ---------- oda sürerken ----------
## Özel odada dalga düzenini yürütür. false dönerse sıradan oda kuralları işler.
static func oda_isle(z, dt: float) -> bool:
	var r = z.oda
	var bos: bool = z.dusmanlar.is_empty() and z.dogacak.is_empty()
	var m: Vector2 = z.orta(z.u.merkez(r))
	match r.tur:
		"savunma":
			var k: Dictionary = z.koz
			if k.durum == 0:
				k.t += dt
				k.dalga_t -= dt
				if k.dalga_t <= 0.0 and k.t < k.sure - 3.0:
					k.dalga_t = 6.4
					r.dalga += 1
					if z.dusmanlar.size() < 9:
						for i in Ortak.sayi(z, 2 + mini(z.bolum, 3) + (1 if r.dalga > 2 else 0)):
							_kenardan(z, canavar_sec(z), 0.6 + i * 0.25)
				if k.can <= 0.0:
					k.durum = 2
					z.Ses_cal("yenilgi", -6)
					z.sarsinti = 12.0
					_parca(z, k.poz, 30, z.kirik, 320, 9, 300)
					z.hud.duyuru("%s söndü" % KOZ_ADI[z.bolge] if z.bolge != "demirkale" else "Fısıltı Çanı sustu", "Kalan canavarları temizle", 2.4)
				elif k.t >= k.sure:
					k.durum = 1
					z.dogacak.clear()
					z.sarsinti = 10.0
					z.Ses_cal("patla", 2)
					z.etkiler.append({"tur": "dalga", "poz": k.poz, "r": 620.0, "t": 0.0, "sure": 0.6, "renk": Veri.BOLGELER[z.bolge].tema.kaynak_isik})
					for d in z.dusmanlar:
						d.can = 0.0
			elif bos:
				z._oda_bitti()
				Kayit.olay("savunma")
				var oran: float = k.can / k.maxcan
				if k.durum == 2:
					z.nimet_t = 0.0
				elif oran >= 0.75:
					_sandik(z, m + Vector2(-96, 0), 1)
					_dus(z, "elmas", m, 2)
					z.hud.duyuru("Kusursuz savunma!", "Büyük sandık senin", 2.6)
				elif oran >= 0.33:
					_sandik(z, m + Vector2(-96, 0), 0)
					_dus(z, "elmas", m, 1)
					z.hud.duyuru("Savunma başarılı", "Biraz hırpalandı ama ayakta", 2.6)
				else:
					_dus(z, "altin", m, 8, 3)
					z.hud.duyuru("Kıl payı!", "Ayakta kaldı, ama zor kaldı", 2.6)
		"tuzak": _tuzak(z, r, m, dt)
		"araboss":
			if bos and r.dalga == 0:
				r.dalga = 1
				z.dogacak.append({"tur": Veri.BOLGELER[z.bolge].ara, "poz": m + Vector2(0, -40), "t": 1.0})
			elif bos:
				z.tehlikeler.clear()
				z._oda_bitti()
				Kayit.olay("araboss")
				Ses.muzik(Veri.BOLGELER[z.bolge].muzik)
				_dus(z, "elmas", m, 2)
				_dus(z, "altin", m, 8, 4)
				_dus(z, "kalp", m, 1)
		"lanet":
			if bos and r.dalga < 2:
				r.dalga += 1
				for i in Ortak.sayi(z, 3 + mini(z.bolum, 4) + r.dalga):
					z._dogur(canavar_sec(z), 0.5 + i * 0.1)
			elif bos:
				z._oda_bitti()
				for s in z.lanetliler:
					if s.oda == r.id and s.durum == 1:
						_lanet_odul(z, s, z.oyuncular[int(s.get("acan", 0))])
		_: return false
	return true

static func _sandik(z, p: Vector2, sans: int) -> void:
	z.sandiklar.append({"poz": p, "buz": 0.0, "acik": 0.0, "acildi": false, "sans": sans})
	z.Ses_cal("elmas", 1)

static func _dus(z, tur: String, p: Vector2, n: int, deger := 1) -> void:
	for i in n:
		z._dusur(tur, p, roundi(deger * fiyat_carpani(z)) if tur == "altin" else deger)

## Odanın kenarından, korunan nesneden uzakta canavar çıkarır.
static func _kenardan(z, tur: String, bekle: float) -> void:
	var r: Rect2i = z.oda.rect
	for deneme in 40:
		var h := Vector2i(z.rng.randi_range(r.position.x + 1, r.end.x - 2), z.rng.randi_range(r.position.y + 1, r.end.y - 2))
		var p: Vector2 = z.orta(h)
		if not z.dolu(h) and z._sigar(p, 22) and p.distance_to(z.koz.poz) > 270.0 and z.oyuncular.all(func(o): return o.poz.distance_to(p) > 110.0):
			z.dogacak.append({"tur": tur, "poz": p, "t": bekle})
			return

# ---------- dalgalar ----------
## İlk bölümde iki dalga, yalnızca boss'tan önceki odalarda üç. Sonraki bölümlerde üç, sürüyle gelen odada iki.
static func dalga_sayisi(z) -> int:
	if z.bolum == 1:
		return 3 if z.oda.id >= 5 else 2
	return 2 if z.oda.senaryo == 1 else 3

## Sıradan savaş odasının bir dalgası. senaryo: 0 karışık, 1 sürü, 2 özel canavar ağırlıklı, 3 karışık.
static func dalga(z, n: int) -> void:
	var b: Dictionary = Veri.BOLGELER[z.bolge]
	var se: int = z.oda.senaryo
	if se == 1 and z.oda.dalga == 1:
		for i in roundi(n * 1.3):
			z._dogur(b.havuz[0], 0.7 + i * 0.09)
		return
	for i in n:
		z._dogur(canavar_sec(z, 1.8 if se == 2 else 1.0), 0.7 + i * 0.12)

## Adanın havuzundan canavar seçer. İkinci havuzdakiler ileri bölümlerde sıklaşır, aynı anda az sayıda bulunur.
static func canavar_sec(z, kat := 1.0) -> String:
	var b: Dictionary = Veri.BOLGELER[z.bolge]
	var sans: float = [0.0, 0.13, 0.22, 0.3][mini(z.bolum, 3)] * kat
	if z.oda and z.oda.id == 1 and z.bolum == 1:
		sans = 0.0
	if z.rng.randf() < sans:
		var tur: String = b.havuz2[z.rng.randi() % b.havuz2.size()]
		var var_: int = z.dusmanlar.filter(func(d): return d.tur == tur).size() + z.dogacak.filter(func(d): return d.tur == tur).size()
		if var_ < int(Veri.DUSMANLAR[tur].get("en_cok", 2)):
			return tur
	return b.havuz[z.rng.randi() % b.havuz.size()]

# ---------- her karede ----------
static func isle(z, dt: float) -> void:
	_tehlike(z, dt)
	_koz(z, dt)
	_gizli(z, dt)
	for s in z.lanetliler:
		if s.durum == 2:
			s.acik = minf(1.0, s.acik + dt * 3.0)
	if z.lanetler.has("hararet") and not z.bitti:
		for o in z.oyuncular:
			if o.can > 0.0 and not o.isiniyor:
				o.soguk = minf(100.0, o.soguk + dt * float(z.kural.artis) * 0.5 * pow(0.5, z.nim(o, "soguk")))

## Yürüme hızı çarpanı: lanet ve dikenlik.
static func hiz_carpani(z, o) -> float:
	var c := 0.88 if z.lanetler.has("agir") else 1.0
	for e in z.etkiler:
		if e.tur == "dikenlik" and e.poz.distance_to(o.poz) < e.r and o.kac_t <= 0.0:
			return c * 0.55
	return c

static func altin_carpani(z) -> float:
	return 0.67 if z.lanetler.has("kese") else 1.0

# ---------- savunma ----------
## Canavarın hedefi: korunan nesne varsa çoğu ona gider, kendisine vuran oyuncuya döner.
static func hedef(z, d):
	var o = z._yakin(d.poz) if z.ag == null else Ortak.hedef(z, d)
	if z.koz.is_empty() or z.koz.durum != 0 or z.oda == null or z.koz.oda != z.oda.id:
		return o
	if not d.ek.has("koz"):
		d.ek.koz = z.rng.randf() < 0.7
		d.ek.kin = 0.0
	d.ek.kin = 3.0 if d.parla > 0.5 else maxf(0.0, d.ek.kin - 0.017)
	if o != null and (not d.ek.koz or d.ek.kin > 0.0 or o.poz.distance_to(d.poz) < 70.0):
		return o
	if z.koz_o == null:
		z.koz_o = z.Oyuncu.new()
	z.koz_o.poz = z.koz.poz
	z.koz_o.hiz = Vector2.ZERO
	return z.koz_o

static func koz_vur(z, hasar: float) -> void:
	var k: Dictionary = z.koz
	if k.is_empty() or k.durum != 0:
		return
	k.can = maxf(0.0, k.can - hasar)
	k.parla = 1.0
	z.Ses_cal("koz_vur", -3)
	_parca(z, k.poz + Vector2(0, -20), 6, Veri.BOLGELER[z.bolge].tema.kaynak_isik, 180, 6, 200)
	z.yazilar.append({"p": k.poz, "y": 1.5, "m": str(roundi(hasar)), "t": 0.0, "c": Color("ffb0a0"), "b": 18})

## Alan saldırıları korunan nesneye de işler.
static func koz_alan(z, p: Vector2, r: float, hasar: float) -> void:
	if not z.koz.is_empty() and z.koz.durum == 0 and z.koz.poz.distance_to(p) < r + 18.0:
		koz_vur(z, hasar)

static func _koz(z, dt: float) -> void:
	var k: Dictionary = z.koz
	if k.is_empty():
		return
	k.parla = maxf(0.0, k.parla - dt * 5.0)
	if k.durum != 0:
		return
	for o in z.oyuncular:  # nesnenin içinden geçilmez
		var f: Vector2 = o.poz - k.poz
		if f.length() < 34.0 and o.kac_t <= 0.0:
			z.yurut(o, (f.normalized() if f.length() > 1.0 else Vector2.DOWN) * (34.0 - f.length()), 14.0)
	for i in range(z.mermiler.size() - 1, -1, -1):
		var m = z.mermiler[i]
		if not m.dost and m.poz.distance_to(k.poz) < 34.0:
			koz_vur(z, m.hasar)
			z.mermiler.remove_at(i)
	for e in z.etkiler:
		if e.tur == "havan" and e.t + dt >= e.sure and not e.has("kozda"):
			e.kozda = true
			koz_alan(z, e.poz, e.r, e.hasar)

# ---------- tuzaklı geçit ----------
static func _tuzak(z, r, m: Vector2, dt: float) -> void:
	var q: Dictionary = z.tuzak_d
	q.t += dt
	for h in q.muhurler:
		if not h.yandi and z.oyuncular.any(func(o): return o.can > 0.0 and o.poz.distance_to(h.poz) < 40.0):
			h.yandi = true
			z.Ses_cal("muhur", 2)
			_parca(z, h.poz, 20, TURLER.tuzak.renk, 240, 6, -140)
			q.vakit = minf(q.vakit, 0.5)
	var yanan: int = q.muhurler.filter(func(h): return h.yandi).size()
	if yanan == 4 or q.t >= q.sure:
		q.durum = 1 if yanan == 4 else 2
		z.tehlikeler.clear()
		z.etkiler = z.etkiler.filter(func(e): return not e.tur in ["havan", "birikinti"])
		z._oda_bitti()
		z.nimet_t = 0.0
		if q.durum == 1:
			Kayit.olay("tuzak")
			_sandik(z, m, 1 if q.sure - q.t >= 12.0 else 0)  # çabuk bitirene daha iyi sandık
			_dus(z, "altin", m, 2 + int((q.sure - q.t) / 3.0), 2)
			z.hud.duyuru("Mühürler açıldı!", "%d saniye kala bitirdin, sandık senin" % int(q.sure - q.t), 2.6)
		else:
			z.hud.duyuru("Süre doldu", "Sandık mühürlü kaldı", 2.6)
		return
	q.vakit -= dt
	if q.vakit <= 0.0 and q.t < q.sure - 1.0:
		q.sira += 1
		q.vakit = 2.7 - 0.28 * yanan - 0.1 * mini(z.bolum, 3)
		_tuzak_at(z, r, m, int(q.sira))

## Her adanın kendi tuzak düzeni var; hepsi önce yerde kırmızı uyarı gösterir.
static func _tuzak_at(z, r, m: Vector2, sira: int) -> void:
	var g: float = r.rect.size.x * z.T
	var y: float = r.rect.size.y * z.T
	var sol: Vector2 = Vector2(r.rect.position) * z.T
	var ha: float = 11.0 * (1.0 + 0.32 * (z.zor - 1))
	var canli: Array = z.oyuncular.filter(func(o): return o.can > 0.0)
	match z.bolge:
		"ayaz":  # sırayla ilerleyen buz dişleri, arada tepeden sarkıt
			if sira % 2:
				var bos_: int = z.rng.randi() % 5
				for i in 5:
					if i != bos_:
						serit(z, sol + Vector2(0, y * (i + 0.5) / 5.0), Vector2.RIGHT, g, 34.0, 0.95 + 0.22 * i, ha, "buz")
			else:
				for o in canli:
					Canavar.havan(z, o.poz + Vector2(0, -420), o.poz + o.hiz * 0.5, 70.0, 1.0, ha, "m_dus_buz", Color("9be2f8"))
				for i in 5:
					var h := sol + Vector2(z.rng.randf_range(80, g - 80), z.rng.randf_range(80, y - 80))
					Canavar.havan(z, h + Vector2(0, -420), h, 70.0, 1.0 + i * 0.12, ha, "m_dus_buz", Color("9be2f8"))
		"egrelti":  # oyuncunun üstünden geçen haç biçimli dikenli kökler, arada spor
			if sira % 2:
				for o in canli:
					serit(z, Vector2(sol.x, o.poz.y), Vector2.RIGHT, g, 32.0, 1.0, ha, "kok")
					serit(z, Vector2(o.poz.x, sol.y), Vector2.DOWN, y, 32.0, 1.0, ha, "kok")
				serit(z, sol + Vector2(0, z.rng.randf_range(90, y - 90)), Vector2.RIGHT, g, 32.0, 1.35, ha, "kok")
			else:
				for i in 4:
					var h := sol + Vector2(g * (i + 0.5) / 4.0 + z.rng.randf_range(-60, 60), z.rng.randf_range(90, y - 90))
					Canavar.havan(z, m, h, 78.0, 1.0 + i * 0.1, ha, "m_tukuruk", Color("b4e34a"), 3.2)
		"kizil":  # iki yandan yuvarlanan kayalar
			var bos_: int = z.rng.randi() % 5
			for i in 5:
				if i != bos_ and (i + sira) % 2 == 0 or z.rng.randf() < 0.18:
					var sagdan: bool = z.rng.randf() < 0.5
					top(z, sol + Vector2(g - 20.0 if sagdan else 20.0, y * (i + 0.5) / 5.0), Vector2.LEFT if sagdan else Vector2.RIGHT, g - 40.0, 40.0, 0.95, 520.0, ha, "kaya")
			if sira % 2 == 0:
				for o in canli:
					Canavar.havan(z, o.poz, o.poz + o.hiz * 0.3, 74.0, 0.95, ha, "m_kaya", Color("e0a878"))
		_:  # Demirkale: bir tek bir çift çalışan alev oluklarıyla gezen testereler
			for i in 9:
				if i % 2 == sira % 2:
					serit(z, sol + Vector2(g * (i + 0.5) / 9.0, 0), Vector2.DOWN, y, 40.0, 1.05, ha, "alev")
			if sira % 3 == 0:
				var ust: bool = z.rng.randf() < 0.5
				top(z, sol + Vector2(20, y * (0.3 if ust else 0.7)), Vector2.RIGHT, g - 40.0, 34.0, 0.9, 330.0, ha, "testere")

## Yerdeki şerit uyarı, süresi dolunca boydan boya vurur.
static func serit(z, p: Vector2, yon: Vector2, uz: float, gen: float, uyari: float, hasar: float, model: String, sure := 0.42) -> void:
	z.tehlikeler.append({"tip": "serit", "poz": p, "yon": yon, "uz": uz, "gen": gen, "t": 0.0, "uyari": uyari, "sure": sure, "hasar": hasar, "model": model, "vurulan": [], "patladi": false})

## Şerit boyunca giden yuvarlak tehlike.
static func top(z, p: Vector2, yon: Vector2, uz: float, gen: float, uyari: float, hiz: float, hasar: float, model: String) -> void:
	z.tehlikeler.append({"tip": "top", "poz": p, "yon": yon, "uz": uz, "gen": gen, "t": 0.0, "uyari": uyari, "sure": uz / hiz, "hiz": hiz, "hasar": hasar, "model": model, "vurulan": [], "patladi": false})

const TEHLIKE_SESI := {"buz": "buz_kir", "kok": "cicek_ac", "alev": "ates", "kaya": "yuvarlan", "testere": "kilic", "isi": "patla", "buhar": "ates"}

static func _tehlike(z, dt: float) -> void:
	for i in range(z.tehlikeler.size() - 1, -1, -1):
		var e: Dictionary = z.tehlikeler[i]
		e.t += dt
		if e.t < e.uyari:
			continue
		if not e.patladi:
			e.patladi = true
			z.Ses_cal(TEHLIKE_SESI.get(e.model, "patla"), -4)
			z.sarsinti = maxf(z.sarsinti, 3.0)
		if e.t > e.uyari + e.sure:
			z.tehlikeler.remove_at(i)
			continue
		for o in z.oyuncular:
			if o.can > 0.0 and o.kac_t <= 0.0 and not e.vurulan.has(o) and tehlikede(e, o.poz, 10.0):
				e.vurulan.append(o)
				z.oyuncu_vur(o, e.hasar, e.yon if e.tip == "top" else Vector2.ZERO)

static func top_yeri(e: Dictionary) -> Vector2:
	return e.poz + e.yon * clampf((e.t - e.uyari) * float(e.get("hiz", 0.0)), 0.0, e.uz)

## Nokta tehlikenin vurduğu yerde mi? pay: oyuncu yarıçapı.
static func tehlikede(e: Dictionary, p: Vector2, pay: float) -> bool:
	if e.tip == "top" and e.t >= e.uyari:
		return top_yeri(e).distance_to(p) < e.gen + pay
	var f: Vector2 = p - e.poz
	var b: float = f.dot(e.yon)
	return b > -pay and b < e.uz + pay and absf(f.dot(e.yon.orthogonal())) < e.gen + pay

# ---------- gizli oda ----------
static func _gizli(z, dt: float) -> void:
	for g in z.gizliler:
		g.parla = maxf(0.0, g.parla - dt * 4.0)
		g.bekle -= dt
		if g.acik or g.bekle > 0.0 or z.oda != null or not z.oyuncular.any(func(o): return o.poz.distance_to(g.poz) < 700.0):
			continue
		var vurdu := false
		for o in z.oyuncular:
			var f: Vector2 = g.poz - o.poz
			if o.sal >= 0.0 and o.vurdu and f.length() < 125.0 and absf(angle_difference(f.angle(), o.bak.angle())) < 1.2:
				vurdu = true
		for m in z.mermiler:
			if m.dost and m.poz.distance_to(g.poz) < 75.0 and m.hiz.dot(g.yon) > 0.0:
				vurdu = true
		for e in z.etkiler:
			if e.tur in ["dalga", "ors", "itis"] and e.poz.distance_to(g.poz) < float(e.r) + 20.0:
				vurdu = true
		if not vurdu:
			continue
		g.can -= 1
		g.bekle = 0.24
		g.parla = 1.0
		z.Ses_cal("tas_kir", -2)
		_parca(z, g.poz - g.yon * 30.0, 12, Color(Veri.BOLGELER[z.bolge].tema.duvar_on), 240, 8, 420)
		if g.can <= 0:
			_gizli_ac(z, g)

static func _gizli_ac(z, g: Dictionary) -> void:
	g.acik = true
	z.u.ac(int(g.no))
	Kayit.olay("gizli")
	z.Ses_cal("yikil", 4)
	z.sarsinti = 14.0
	z.donma = 0.08
	_parca(z, g.poz, 40, Color(Veri.BOLGELER[z.bolge].tema.duvar_on), 380, 11, 420)
	var r = z.u.odalar[g.oda]
	var m: Vector2 = z.orta(z.u.merkez(r))
	_sandik(z, m + Vector2(0, -34), 0)
	for i in 8:
		z.yerdekiler.append({"tur": "altin" if i < 6 else "elmas", "poz": m + Vector2.from_angle(i * TAU / 8.0) * Vector2(110, 70), "hiz": Vector2.ZERO, "deger": roundi(5 * fiyat_carpani(z)) if i < 6 else 1, "t": 0.0})
	z.hud.duyuru("Duvar yıkıldı!", "Arkasında bir oda var", 2.2)

# ---------- E tuşu ----------
static func etkiles(z, o) -> bool:
	for t in z.tuccarlar:
		if t.poz.distance_to(o.poz) < 105.0 and z.u.odalar[t.oda].temiz:
			t.gezildi = true
			if z.ag:
				t = Ortak.tezgah(o, t)  # birlikte oyunda Fokur herkese ayrı mal gösterir
			if t.mallar.is_empty():
				t.mallar = _mallar(z)
			z.Ses_cal("v_fokur", 0)
			z.hud.tuccar_ac(t)
			return true
	for s in z.lanetliler:
		if s.durum == 0 and s.poz.distance_to(o.poz) < 95.0:
			s.bakildi = true
			z.Ses_cal("lanet", -3)
			z.hud.lanet_ac(s)
			return true
	return false

# ---------- tüccar ----------
static func _mallar(z) -> Array:
	var c := fiyat_carpani(z) * (1.0 + 0.35 * (mini(z.bolum, 3) - 1))  # ileri bölümde kese daha dolu
	var f := func(x: float) -> int: return int(roundf(x * c / 5.0) * 5.0)
	var l := []
	var nimet := func(nadir: int) -> Dictionary:
		var o = z.ben()
		var aday: Array = Veri.NIMETLER.keys().filter(func(q): return Veri.NIMETLER[q].nadir == nadir and not (Veri.TEK_NIMET.has(q) and z.nim(o, q) > 0) and z.nim(o, q) < 4 and (q != "dost" or z.hayvanlar.any(func(h): return h.sahip == o)))
		if aday.is_empty():
			return {}
		var id: String = aday[z.rng.randi() % aday.size()]
		return {"tur": "nimet", "id": id, "ad": Veri.NIMETLER[id].ad, "acik": Veri.NIMETLER[id].acik, "ikon": Veri.NIMETLER[id].ikon, "renk": [Color("8fb0d6"), Color("c07cff"), Color("ffae3d")][nadir], "fiyat": f.call([45.0, 75.0, 125.0][nadir])}
	var ilk: Dictionary = nimet.call(1 if z.rng.randf() < 0.55 else (2 if z.rng.randf() < 0.35 else 0))
	if not ilk.is_empty():
		l.append(ilk)
	var diger := []
	if not z.lanetler.is_empty():
		diger.append({"tur": "arin", "id": z.lanetler[0], "ad": "Arınma Suyu", "acik": "%s lanetini siler" % LANETLER[z.lanetler[0]].ad, "ikon": "damla", "renk": Color("b98cff"), "fiyat": f.call(50.0)})
	var kalan := [
		{"tur": "sifa", "id": "", "ad": "Tarçınlı Çay", "acik": "Canının yarısını hemen doldurur, ada tehlikesini sıfırlar", "ikon": "kalp", "renk": Color("ff7a86"), "fiyat": f.call(35.0)},
		{"tur": "silah", "id": "", "ad": "Bohçadaki Silah", "acik": "En az nadir bir silah çıkar", "ikon": "kilic", "renk": Color("57b8ff"), "fiyat": f.call(100.0)},
		{"tur": "elmas", "id": "", "ad": "İki Elmas", "acik": "Kalıcıdır, marketteki dostlar için", "ikon": "elmas", "renk": Color("5fd3f5"), "fiyat": f.call(60.0)},
		{"tur": "ofke", "id": "", "ad": "Acı Biber", "acik": "Özel gücün hemen dolar", "ikon": "alev", "renk": Color("ff8a3b"), "fiyat": f.call(25.0)},
	]
	while l.size() + diger.size() < 3:
		diger.append(kalan.pop_at(z.rng.randi() % kalan.size()))
	l.append_array(diger)
	for q in l:
		q.alindi = false
	return l

## Tezgâhtaki malı alır. Altın yetmezse false döner.
static func satin_al(z, o, t: Dictionary, i: int) -> bool:
	if z.ag and z.ag.sor(["al", t.oda, i]):
		return false
	var q: Dictionary = t.mallar[i]
	if q.alindi or z.altin < int(q.fiyat):
		z.Ses_cal("tik", 0)
		return false
	z.altin -= int(q.fiyat)
	q.alindi = true
	Kayit.olay("tuccar")
	z.Ses_cal("kasa", 2)
	match q.tur:
		"nimet": z.nimet_al(q.id)
		"sifa":
			o.can = minf(o.maxcan, o.can + o.maxcan * 0.5)
			o.soguk = 0.0
			z.Ses_cal("sifa", 0)
		"elmas": _elmas(z, 2)
		"ofke": o.ozel = 100.0
		"arin": z.lanetler.erase(q.id)
		"silah":
			var s := Veri.silah_uret(z.rng, Veri.KAHRAMANLAR[o.id].silah_tipi, z.zor, 1)
			Kayit.silah_ekle(s)
			z.hud.silah_bulundu(o, s)
	return true

# ---------- lanetli sandık ----------
static func odul_yazisi() -> String:
	return "İçinde: en az destansı bir silah ve 3 elmas"

static func lanet_kabul(z, o, s: Dictionary) -> void:
	if s.durum != 0 or (z.ag and z.ag.sor(["lanet", s.get("_id", 0)])):
		return
	s.acan = z.oyuncular.find(o)
	Kayit.olay("lanet")
	z.sarsinti = 8.0
	_parca(z, s.poz, 26, TURLER.lanet.renk, 280, 8, -160)
	if s.lanet == "pusu":
		s.durum = 1
		z.Ses_cal("lanet", 4)
		var r = z.u.odalar[s.oda]
		r.temiz = false
		r.dalga = 0
		z._oda_basla(r)
		z.hud.duyuru("Pusu!", "Sandık ancak hepsini yenince açılır", 2.2)
	else:
		if not z.lanetler.has(s.lanet):
			z.lanetler.append(s.lanet)
		_lanet_odul(z, s, o)

static func _lanet_odul(z, s: Dictionary, o) -> void:
	s.durum = 2
	z.Ses_cal("sandik", 2)
	for q in Ortak.paylasan(z, o):  # laneti bütün takım çeker, ödülü de herkes alır
		Ortak.gec(z, q)
		_elmas(z, 3)
		var sl := {}
		for i in 60:
			sl = Veri.silah_uret(z.rng, Veri.KAHRAMANLAR[q.id].silah_tipi, z.zor, 1)
			if int(sl.nadirlik) >= 2:
				break
		Kayit.olay("sandik")
		Kayit.silah_ekle(sl)
		z.hud.silah_bulundu(q, sl)
		Ortak.don(z)
