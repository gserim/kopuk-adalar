class_name Zor
## Zor mod ve sonsuz modun koşulları. Kurallar burada, görüntüsü zor_gorunum.gd içinde.
## Koşullar z.kosullar listesinde kimlikleriyle, durumları z.kosul_d ve düşmanın "ek" sözlüğünde düz değerlerle durur.

static var secili := false  # haritada "Zor" seçili mi

const KOSULLAR := {
	# Ayaz
	"kabuk": {"ad": "Kalın Kabuk", "ikon": "kalkan", "acik": "Canavarlar kalın bir kabukla doğar. {yanan} yanında kabuk çabucak erir."},
	"koz": {"ad": "Nazlı Köz", "ikon": "alev", "acik": "{cogul} çabuk söner ama açıkken yakınındaki canavarları da yakar."},
	"iz": {"ad": "Arkada Kalan", "ikon": "damla", "acik": "Yenilen canavarın yerinde kısa süre {tehlike} birikintisi kalır, üstünde durma."},
	# Eğrelti
	"bag": {"ad": "Kardeş Sarmaşık", "ikon": "ag", "acik": "Canavarlar ikişer ikişer bağlı doğar, bağlıyken daha az hasar alır. Birini yenince öteki sersemler."},
	"filiz": {"ad": "Yeniden Filiz", "ikon": "kanat", "acik": "Yenilen canavar tohum bırakır. Altı saniye içinde üstüne basıp ezmezsen yarı canla, kesesi boş geri gelir."},
	"bulut": {"ad": "Gezgin Bulut", "ikon": "girdap", "acik": "Odada peşinden ağır ağır gelen zehirli bir bulut dolaşır. {yanan} yanına giremez."},
	# Kızıltoprak
	"serap": {"ad": "Serap", "ikon": "goz", "acik": "Bazı canavarlar seraptır: titrer, gölgesi yoktur, tek vuruşta dağılır. Canını acıtmaz ama bunaltır."},
	"firtina": {"ad": "Kum Fırtınası", "ikon": "ruzgar", "acik": "Arada bir fırtına kopar, herkesi ve atılan her şeyi aynı yöne sürükler. Rüzgârı arkana al."},
	"ogle": {"ad": "Kızgın Öğle", "ikon": "gunes", "acik": "Güneş iki kat bunaltır. Odada gezen gölgenin altında ise serinlersin."},
	# Demirkale
	"sancak": {"ad": "Sancaktar", "ikon": "bayrak", "acik": "Her dalgada bir canavar sancak taşır. O ayaktayken ötekiler çok az hasar alır, düşünce hepsi şaşırır."},
	"gulle": {"ad": "Son Emir", "ikon": "bomba", "acik": "Yenilen canavar fitili yanan bir gülle bırakır. Kaç ya da başkalarını üstüne çek, onlara da işler."},
	"isik": {"ad": "Gözcü Işığı", "ikon": "goz", "acik": "Odada bir gözcü ışığı gezer. Seni yakalarsa alarm hızla dolar, canavarları yakalarsa ağırlaştırır."},
	# yalnız sonsuz modda
	"kalabalik": {"ad": "Kalabalık", "ikon": "pati", "acik": "Canavarlar daha cılız ama sayıları çok daha fazla."},
	"iri": {"ad": "İri Kıyım", "ikon": "yumruk", "acik": "Canavarlar daha iri ve dayanıklı, keseleri de daha dolu."},
}
const ADA := {"ayaz": ["kabuk", "koz", "iz"], "egrelti": ["bag", "filiz", "bulut"], "kizil": ["serap", "firtina", "ogle"], "demirkale": ["sancak", "gulle", "isik"]}
const ORTAK := ["kalabalik", "bag", "sancak", "iri", "filiz", "gulle", "firtina", "kabuk"]
const KELIME := {
	"ayaz": {"yanan": "Yanan mangalın", "cogul": "Mangallar", "tehlike": "don"},
	"egrelti": {"yanan": "Açmış şifa çiçeğinin", "cogul": "Şifa çiçekleri", "tehlike": "zehir"},
	"kizil": {"yanan": "Kırılmış su testisinin", "cogul": "Su testileri", "tehlike": "kızgın kum"},
	"demirkale": {"yanan": "Çalan çanın", "cogul": "Çanlar", "tehlike": "kızgın yağ"},
}
const IZ_RENK := {"ayaz": Color("8fd8f5"), "egrelti": Color("b4e34a"), "kizil": Color("ffb05a"), "demirkale": Color("d9913b")}

# ---------- ilerleme ----------
static func acik() -> bool:
	return Kayit.veri.ilk_boss.has("demirkale_3") or Kayit.veri.hepsi_acik

static func acilan(b: String) -> int:
	return clampi(int(Kayit.veri.zor_acilan.get(b, 1)), 1, 3)

static func bolum_bitti(b: String, n: int) -> bool:
	return int(Kayit.veri.zor_acilan.get(b, 1)) > n

## Boss yenilince ilerlemenin yazılacağı defter: normal bölümler ile zor bölümler ayrıdır.
static func defter(z) -> Dictionary:
	return Kayit.veri.zor_acilan if z.zor_mod else Kayit.veri.acilan

static func ilk_adi(z) -> String:
	return ("zor_%s_%d" if z.zor_mod else "%s_%d") % [z.bolge, z.bolum]

## Zor bölümlerin zorluk değeri: 13 ile başlar, son adada 25'e çıkar (normal oyun 9'da biter).
## Zor modda kahraman 23. seviyeden 38'e, silah gücü 3'ten 5'e çıktığı için artış normal oyundan dik.
const TABAN := 14
const EGIM := 1.8
const BOSS_CAN := 1.5  # zor modda boss canı bu kadar katlanır
static func deger(b: String, n: int) -> int:
	return TABAN + int(float(Veri.BOLGELER[b].taban) * EGIM) + n

# ---------- koşul seçimi ----------
static func bolum_kosullari(b: String, n: int) -> Array:
	return ADA[b].slice(0, clampi(n, 1, 3))

## Sonsuz modda koşul her üç katta bir değişir; 10. kattan sonra iki, 19. kattan sonra üç koşul birden gelir.
static func sonsuz_kosullari(b: String, kat: int) -> Array:
	var h: Array = ORTAK + (ADA[b] as Array).filter(func(k): return not ORTAK.has(k))
	var s := (kat - 1) / 3 + Veri.BOLGELER.keys().find(b) * 2
	var l := []
	for i in 1 + int(kat >= 10) + int(kat >= 19):
		l.append(h[(s + i * 4) % h.size()])
	return l

static func acik_yazi(k: String, b: String) -> String:
	return KOSULLAR[k].acik.format(KELIME[b])

# ---------- zindan ----------
static func kur(z) -> void:
	z.kosullar = []
	z.kosul_d = {"no": 0, "oda": -1, "tohumlar": [], "gulleler": [], "serap": [], "ikiz": false, "yer": Vector2.INF, "hedef": Vector2.ZERO, "ruzgar": Vector2.ZERO, "ruzgar_t": 9.0, "sancak": ""}
	var son := int(Veri.BOLGELER[z.bolge].bolum_sayisi)
	if z.zor_mod:
		z.zor = deger(z.bolge, z.bolum)
		z.kosullar = bolum_kosullari(z.bolge, z.bolum)
	elif z.bolum > son:
		z.kosullar = sonsuz_kosullari(z.bolge, z.bolum - son)

static func dusman(z, d) -> void:
	var k: Dictionary = z.kosul_d
	k.no += 1
	d.ek.no = k.no
	var ara: bool = Veri.DUSMANLAR[d.tur].has("ara")
	if (d.boss or ara) and z.zor_mod:
		d.maxcan *= BOSS_CAN
		d.can = d.maxcan
	if d.boss or ara or k.ikiz:
		return
	var tekil: bool = d.tur in ["serap", "asirgan", "sancaktar"]  # kopyası kendi oyununu bozar
	var l: Array = z.kosullar
	if l.has("iri"):
		d.maxcan *= 1.7
		d.hasar *= 1.15
		d.r *= 1.15
		d.ek.iri = true
	if l.has("kalabalik") and not tekil:
		d.maxcan *= 0.62
		d.hasar *= 0.8
		k.serap.append({"tur": d.tur, "poz": _yan(z, d.poz), "t": 0.3, "ad": "ikiz"})
	if l.has("serap") and not d.azgin and not tekil and z.rng.randf() < 0.45:
		k.serap.append({"tur": d.tur, "poz": _yan(z, d.poz), "t": 0.2, "ad": "serap"})
	if l.has("sancak") and z.oda and not d.azgin:
		var im := "%d_%d" % [z.oda.id, z.oda.dalga]
		if k.sancak != im:
			k.sancak = im
			d.maxcan *= 1.25
			d.ek.sancak = true
	if l.has("bag"):
		for e in z.dusmanlar:
			if not e.boss and not Veri.DUSMANLAR[e.tur].has("ara") and e.can > 0.0 and int(e.ek.get("es", 0)) == 0 and not e.ek.has("tek"):
				e.ek.es = d.ek.no
				d.ek.es = e.ek.no
				break
	d.can = d.maxcan
	if l.has("kabuk"):
		d.ek.kabuk = d.maxcan * 0.4
		d.ek.kabuk0 = d.ek.kabuk

## Verilen noktanın yanında boş bir yer bulur.
static func _yan(z, p: Vector2) -> Vector2:
	for i in 8:
		var q: Vector2 = p + Vector2.from_angle(z.rng.randf() * TAU) * z.rng.randf_range(44.0, 84.0)
		if z._sigar(q, 20.0) and (z.oda == null or z.oda.rect.has_point(z.hucre(q))):
			return q
	return p

static func _bul(z, no: int):
	for e in z.dusmanlar:
		if no > 0 and int(e.ek.get("no", 0)) == no and e.can > 0.0:
			return e
	return null

## Düşmana inen hasarı koşullara göre değiştirir. Negatif dönerse vuruş kabukta kaldı demektir.
static func vurus(z, d, hasar: float) -> float:
	if z.kosullar.is_empty() or d.boss:
		return hasar
	if d.ek.has("es") and _bul(z, d.ek.es) != null:
		hasar *= 0.65
	if z.kosullar.has("sancak") and not d.ek.has("sancak") and z.dusmanlar.any(func(e): return e.ek.has("sancak") and e.can > 0.0):
		hasar *= 0.4
		if z.rng.randf() < 0.2:
			z.yazilar.append({"p": d.poz, "y": 1.5, "m": "Sancak", "t": 0.0, "c": Color("ffb0a0"), "b": 15})
	if float(d.ek.get("kabuk", 0.0)) > 0.0:
		d.ek.kabuk -= hasar
		d.parla = 0.6
		z.seri_t = 3.0
		z.Ses_cal("buz", -8)
		z._parca(d.poz + Vector2(0, -d.r), 3, z.kirik, 160, 5, 400)
		if d.ek.kabuk <= 0.0:
			_kabuk_kir(z, d)
		return -1.0
	return hasar

static func _kabuk_kir(z, d) -> void:
	d.ek.kabuk = 0.0
	d.sersem = maxf(d.sersem, 0.5)
	z.Ses_cal("buz_kir", -2)
	z._parca(d.poz + Vector2(0, -d.r), 14, z.kirik, 260, 7, 400)

## Serabın vuruşu can yakmaz, tehlikeyi doldurur. true dönerse vuruş burada biter.
static func bos_vurus(z, o, hasar: float) -> bool:
	if hasar > 0.01:
		return false
	o.soguk = minf(100.0, o.soguk + 14.0)
	o.korunma = maxf(o.korunma, 0.35)
	z._parca(o.poz, 6, Color("ffe0a8"), 120, 5, -80)
	return true

## Düşman ölünce. true dönerse ganimet ve tecrübe verilmez.
static func oldu(z, d) -> bool:
	if d.ek.has("serap"):
		z._parca(d.poz + Vector2(0, -d.r), 16, Color(1.0, 0.86, 0.6, 0.7), 200, 7, -60)
		z.Ses_cal("yildiz", -8)
		return true
	if d.ek.has("filiz"):  # tekrar filizlenenden ganimet çıkmaz, yoksa tohum ezmemek kâra geçer
		z._parca(d.poz + Vector2(0, -d.r), 14, Color("9ad86a"), 240, 7, 300)
		z.Ses_cal("cicek_ac", -6)
		return true
	if z.kosullar.is_empty() or d.boss:
		return false
	var es = _bul(z, int(d.ek.get("es", 0)))
	if es != null:
		es.ek.erase("es")
		es.ek.tek = true
		es.sersem = maxf(es.sersem, 2.2)
	if d.ek.has("sancak"):
		z.hud.duyuru("Sancak düştü!", "Şimdi hepsi açıkta", 1.3)
		for e in z.dusmanlar:
			if e != d and not e.boss:
				e.sersem = maxf(e.sersem, 1.4)
	if z.kosullar.has("iz"):
		z.etkiler.append({"tur": "birikinti", "poz": d.poz, "r": 62.0, "t": 0.0, "sure": 4.5, "renk": IZ_RENK[z.bolge]})
	if z.kosullar.has("filiz") and z.oda and not d.azgin and not d.ek.has("filiz") and d.tur != "cakilcik":
		z.kosul_d.tohumlar.append({"poz": d.poz, "tur": d.tur, "t": 0.0})
	if z.kosullar.has("gulle"):
		z.kosul_d.gulleler.append({"poz": d.poz, "t": 0.0, "hasar": d.hasar * 1.15})
	if d.ek.has("iri"):
		for i in 2:
			z._dusur("altin", d.poz, 2 + z.zor / 3)
	return false

static func _yakininda(z, p: Vector2, r: float) -> bool:
	return z.mangallar.any(func(m): return m.yanik > 0.0 and m.poz.distance_to(p) < r)

static func adim(z, dt: float) -> void:
	if z.kosullar.is_empty() or z.bitti:
		return
	var l: Array = z.kosullar
	var k: Dictionary = z.kosul_d
	_ikizler(z, k, dt)
	if l.has("kabuk"):
		for d in z.dusmanlar:
			if float(d.ek.get("kabuk", 0.0)) > 0.0 and _yakininda(z, d.poz, 165.0):
				d.ek.kabuk -= d.ek.kabuk0 * dt * 0.9
				if z.rng.randf() < 0.3:
					z._parca(d.poz + Vector2(0, -d.r), 1, z.kirik, 40, 5, 300)
				if d.ek.kabuk <= 0.0:
					_kabuk_kir(z, d)
	if l.has("koz"):
		for m in z.mangallar:
			if m.yanik > 0.0:
				m.yanik = maxf(0.05, m.yanik - dt * 1.4)
				for d in z.dusmanlar:
					if not d.boss and d.yan <= 0.0 and not d.durum in z.GIZLI and d.poz.distance_to(m.poz) < 130.0:
						d.yan = 1.2
	if l.has("filiz"):
		_tohumlar(z, k, dt)
	if l.has("gulle"):
		_gulleler(z, k, dt)
	if l.has("firtina"):
		_firtina(z, k, dt)
	if l.has("bulut") or l.has("ogle") or l.has("isik"):
		_gezen(z, l, k, dt)

static func _ikizler(z, k: Dictionary, dt: float) -> void:
	for i in range(k.serap.size() - 1, -1, -1):
		var q: Dictionary = k.serap[i]
		q.t -= dt
		if q.t > 0.0:
			continue
		k.serap.remove_at(i)
		if z.oda == null:
			continue
		k.ikiz = true
		z._dusman_koy(q.tur, q.poz)
		k.ikiz = false
		var d = z.dusmanlar[-1]
		if d.azgin:  # ikizler azgın olmaz
			d.azgin = false
			d.maxcan /= 2.6
			d.hasar /= 1.3
			d.r /= 1.3
		if q.ad == "serap":
			d.ek.serap = true
			d.maxcan = 1.0
			d.hasar = 0.0
		elif q.ad == "ikiz":
			d.maxcan *= 0.62
			d.hasar *= 0.8
		else:
			d.maxcan *= 0.5
			d.ek.filiz = true
		d.can = d.maxcan

static func _tohumlar(z, k: Dictionary, dt: float) -> void:
	if z.oda == null:
		k.tohumlar.clear()
	for i in range(k.tohumlar.size() - 1, -1, -1):
		var q: Dictionary = k.tohumlar[i]
		q.t += dt
		if q.t > 0.5 and z.oyuncular.any(func(o): return o.can > 0.0 and o.poz.distance_to(q.poz) < 34.0):
			z.Ses_cal("cicek_ac", -6)
			z._parca(q.poz, 10, Color("9ad86a"), 180, 6, 300)
			k.tohumlar.remove_at(i)
		elif q.t > 6.0:
			k.tohumlar.remove_at(i)
			k.serap.append({"tur": q.tur, "poz": q.poz, "t": 0.0, "ad": "filiz"})

static func _gulleler(z, k: Dictionary, dt: float) -> void:
	for i in range(k.gulleler.size() - 1, -1, -1):
		var q: Dictionary = k.gulleler[i]
		q.t += dt
		if q.t < 1.4:
			continue
		k.gulleler.remove_at(i)
		z.Ses_cal("patla", -3)
		z.sarsinti = maxf(z.sarsinti, 5.0)
		z._parca(q.poz, 14, Color("ff9a4a"), 300, 8, 260)
		z.etkiler.append({"tur": "dalga", "poz": q.poz, "r": 100.0, "t": 0.0, "sure": 0.28, "renk": Color("ff8a4a")})
		for o in z.oyuncular:
			if o.can > 0.0 and o.kac_t <= 0.0 and o.poz.distance_to(q.poz) < 100.0:
				z.oyuncu_vur(o, q.hasar, (o.poz - q.poz).normalized())
		for d in z.dusmanlar:
			if not d.durum in z.GIZLI and d.can > 0.0 and d.poz.distance_to(q.poz) < 100.0 + d.r:
				var h: float = d.maxcan * (0.04 if d.boss else 0.4)
				d.can -= h
				d.parla = 1.0
				d.itme += (d.poz - q.poz).normalized() * (0.0 if d.boss else 260.0)
				z.yazilar.append({"p": d.poz, "y": d.r * 0.035 + 0.45, "m": str(roundi(h)), "t": 0.0, "c": Color("ffb06b"), "b": 18})

## ruzgar_t: esmiyorken bir sonraki fırtınaya kalan süre, eserken (yön doluyken) bitmesine kalan süre.
static func _firtina(z, k: Dictionary, dt: float) -> void:
	k.ruzgar_t -= dt
	if k.ruzgar == Vector2.ZERO:
		if z.oda == null:
			k.ruzgar_t = maxf(k.ruzgar_t, 3.0)
		elif k.ruzgar_t <= 0.0:
			k.ruzgar = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][z.rng.randi() % 4]
			k.ruzgar_t = 6.0
			z.Ses_cal("yuvarlan", 4)
			z.hud.duyuru("Fırtına!", "Rüzgâr %s esiyor" % {Vector2.LEFT: "sola", Vector2.RIGHT: "sağa", Vector2.UP: "yukarı", Vector2.DOWN: "aşağı"}[k.ruzgar], 1.4)
		return
	if k.ruzgar_t <= 0.0:
		k.ruzgar = Vector2.ZERO
		k.ruzgar_t = 11.0
		return
	var g := clampf((5.4 - k.ruzgar_t) * 2.0, 0.0, 1.0) * clampf(k.ruzgar_t * 2.0, 0.0, 1.0)  # yavaş başlar, yavaş diner
	var s: Vector2 = k.ruzgar * g
	for o in z.oyuncular:
		if o.can > 0.0 and o.kac_t <= 0.0:
			z.yurut(o, s * 105.0 * dt, 15.0)
	for d in z.dusmanlar:
		if not d.boss and not d.durum in z.GIZLI:
			z.yurut(d, s * 90.0 * dt, d.r * 0.8)
	for m in z.mermiler:
		m.hiz += s * 420.0 * dt

## Odada dolaşan daire: zehir bulutu, gölge ya da gözcü ışığı. Hepsi aynı yeri paylaşır (bir adada biri olur).
static func _gezen(z, l: Array, k: Dictionary, dt: float) -> void:
	if z.oda == null:
		k.yer = Vector2.INF
		k.oda = -1
		return
	var ic: Rect2 = Rect2(Vector2(z.oda.rect.position + Vector2i.ONE) * z.T, Vector2(z.oda.rect.size - Vector2i(2, 2)) * z.T)
	if k.oda != z.oda.id:
		k.oda = z.oda.id
		k.yer = ic.position + ic.size * Vector2(z.rng.randf_range(0.2, 0.8), 0.15)
		k.hedef = ic.get_center()
	if l.has("bulut"):
		var o = z._yakin(k.yer)
		if o:
			k.yer += (o.poz - k.yer).limit_length(58.0 * dt)
		for m in z.mangallar:
			if m.yanik > 0.0 and m.poz.distance_to(k.yer) < 200.0:
				k.yer = m.poz + (k.yer - m.poz).normalized() * 200.0
		for q in z.oyuncular:
			if q.can > 0.0 and q.poz.distance_to(k.yer) < YARICAP.bulut:
				q.soguk = minf(100.0, q.soguk + 26.0 * dt)
				q.can = maxf(1.0, q.can - q.maxcan * 0.012 * dt)
		return
	if k.yer.distance_to(k.hedef) < 12.0:
		k.hedef = ic.position + ic.size * Vector2(z.rng.randf_range(0.08, 0.92), z.rng.randf_range(0.08, 0.92))
	k.yer = k.yer.move_toward(k.hedef, (52.0 if l.has("ogle") else 88.0) * dt)
	for q in z.oyuncular:
		if q.can <= 0.0:
			continue
		var icinde: bool = q.poz.distance_to(k.yer) < YARICAP["ogle" if l.has("ogle") else "isik"]
		if l.has("ogle"):
			var a := float(z.kural.artis)
			q.soguk = clampf(q.soguk + (-(a + 9.0) if icinde else a * 1.4) * dt, 0.0, 100.0)
		elif icinde:
			q.soguk = minf(100.0, q.soguk + 34.0 * dt)
	if l.has("isik"):
		for d in z.dusmanlar:
			if d.poz.distance_to(k.yer) < YARICAP.isik:
				d.usu = maxf(d.usu, 0.4)
const YARICAP := {"bulut": 96.0, "ogle": 125.0, "isik": 105.0}

## Zor modda boss sandığından en az Destansı silah çıkar.
static func odul(z, o, s: Dictionary, sandik: Dictionary) -> Dictionary:
	if z.zor_mod and int(sandik.sans) > 0:
		for i in 40:
			if int(s.nadirlik) >= 2:
				break
			s = Veri.silah_uret(z.rng, s.tip, z.zor, sandik.sans)
	return s

## Zor modun üçüncü boss'u o adanın kostümünü verir.
static func boss_bitti(z) -> void:
	if not z.zor_mod or z.bolum < 3:
		return
	for k in Kostum.LISTE:
		if Kostum.LISTE[k].kaynak.get("zor", "") == z.bolge and not Kostum.var_mi(k):
			Kostum.ver(k)
			Bildirim.yaz("gomlek", "Yeni kostüm: " + Kostum.LISTE[k].ad, "%s için, Kahramanlar ekranında giyebilirsin" % Veri.KAHRAMANLAR[Kostum.LISTE[k].kim].ad)

static func ilk_elmas(z) -> int:
	return 18 if z.zor_mod else 10

## Bölüm sonu ekranında "Sıradaki" düğmesi olsun mu? Zor modun üçüncü bölümünden sonra ada biter.
static func siradaki(z) -> bool:
	return not (z.zor_mod and z.bolum >= int(Veri.BOLGELER[z.bolge].bolum_sayisi))
