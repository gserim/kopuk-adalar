class_name Canavar2
## Adaların ikinci canavarları (yeni durum yaratanlar) ve ara boss'lar.
## z: zindan, d: düşman, o: hedef, f: hedefe vektör, uz: uzaklık, hz: hız. Canavara özel ek durum d.ek sözlüğünde durur.

static func isle(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.tur:
		"kandil": _kandil(z, d, o, f, uz, hz, dt)
		"koruk": _koruk(z, d, o, f, uz, hz, dt)
		"ekici": _ekici(z, d, o, f, uz, hz, dt)
		"asirgan": _asirgan(z, d, o, f, uz, hz, dt)
		"serap": _serap(z, d, o, f, uz, hz, dt)
		"patlangac": _patlangac(z, d, o, f, uz, hz, dt)
		"sancaktar": _sancaktar(z, d, o, f, uz, hz, dt)
		"kancaci": _kancaci(z, d, o, f, uz, hz, dt)
		"buzdede": _buzdede(z, d, o, f, uz, hz, dt)
		"dikenana": _dikenana(z, d, o, f, uz, hz, dt)
		"topac": _topac(z, d, o, f, uz, hz, dt)
		"kazan": _kazan(z, d, o, f, uz, hz, dt)

# ---------- ortak bağlantılar ----------
const SANCAK_R := 215.0

## vur() içinden: sancak, kapalı tomurcuk gibi hasarı azaltan durumlar.
static func hasar_sus(z, d, hasar: float) -> float:
	if d.tur == "dikenana" and d.durum == "kapali":
		z.Ses_cal("kalkan", -8)
		return hasar * 0.25
	if d.tur == "patlangac":  # vurulunca top gibi savrulur
		d.itme += (d.poz - z._yakin(d.poz).poz).normalized() * 260.0 if z._yakin(d.poz) else Vector2.ZERO
	if sancakli(z, d):
		if z.rng.randf() < 0.3:
			z.yazilar.append({"p": d.poz, "y": 1.5, "m": "Sancak", "t": 0.0, "c": Color("ffd98a"), "b": 15})
		return hasar * 0.4
	return hasar

static func sancakli(z, d) -> bool:
	if d.tur == "sancaktar" or d.boss:
		return false
	for s in z.dusmanlar:
		if s.tur == "sancaktar" and s.can > 0.0 and s.sersem <= 0.0 and s.durum != "dogus" and s.poz.distance_to(d.poz) < SANCAK_R:
			return true
	return false

## _oldu() içinden: true dönerse sıradan ölüm ödülü ve kaydı işlenmez.
static func oldu(z, d) -> bool:
	if d.ek.get("sahte", false) or d.ek.get("kacti", false):
		z._parca(d.poz + Vector2(0, -14), 16, Color("ffe3b0") if d.tur == "serap" else Color("8a9a5a"), 200, 7, -120)
		z.Ses_cal("v_" + d.tur, -8)
		return true
	match d.tur:
		"asirgan":
			var c: int = d.ek.get("calinan", 0)
			if c > 0:
				for i in 5:
					z._dusur("altin", d.poz, maxi(1, roundi(c * 1.2 / 5.0)))
				z.yazilar.append({"p": d.poz, "y": 1.4, "m": "Altının geri geldi", "t": 0.0, "c": Color("ffe36b"), "b": 20})
		"patlangac":
			if d.durum != "patladi":
				z.etkiler.append({"tur": "fitil", "poz": d.poz, "r": 118.0, "t": 0.0, "sure": 0.75, "hasar": d.hasar, "renk": Color("ffb03b")})
		"serap":
			for e in z.dusmanlar:
				if e != d and e.tur == "serap" and e.ek.get("sahte", false):
					e.can = 0.0
	return false

## _etki() içinden: bu dosyanın yerdeki etkileri.
static func etki(z, e: Dictionary, dt: float) -> void:
	match e.tur:
		"tohum":
			if e.t >= e.sure and not e.has("bitti"):
				e.bitti = true
				z.Ses_cal("cicek_ac", -8)
				z.etkiler.append({"tur": "dikenlik", "poz": e.poz, "r": e.r, "t": 0.0, "sure": e.iz, "hasar": e.hasar, "tik": 0.35})
		"dikenlik":
			e.tik -= dt
			if e.tik <= 0.0:
				for o in z.oyuncular:
					if o.can > 0.0 and o.kac_t <= 0.0 and o.poz.distance_to(e.poz) < e.r:
						e.tik = 0.8
						z.oyuncu_vur(o, e.hasar * 0.45, Vector2.ZERO)
		"fitil":
			if e.t >= e.sure and not e.has("bitti"):
				e.bitti = true
				_patla(z, e.poz, e.r, e.hasar, null)

## Patlangaç patlaması: herkesi, öbür canavarları da vurur.
static func _patla(z, p: Vector2, r: float, hasar: float, kendisi) -> void:
	z.Ses_cal("patla", 0)
	z.sarsinti = maxf(z.sarsinti, 8.0)
	z._parca(p, 24, Color("ffb03b"), 340, 8, 200)
	z.etkiler.append({"tur": "dalga", "poz": p, "r": r, "t": 0.0, "sure": 0.28, "renk": Color("ffb03b")})
	for o in z.oyuncular:
		if o.can > 0.0 and o.poz.distance_to(p) < r + 8.0 and o.kac_t <= 0.0:
			z.oyuncu_vur(o, hasar, (o.poz - p).normalized())
	Odalar.koz_alan(z, p, r, hasar)
	var o1 = z._yakin(p)
	for d in z.dusmanlar:
		if d != kendisi and d.can > 0.0 and not d.durum in z.GIZLI and d.poz.distance_to(p) < r + d.r and o1 != null:
			z.vur(d, hasar * 3.2, (d.poz - p).normalized(), 340.0, o1, true)

## Belli bir uzaklıkta kalıp yandan dolanan yürüyüş.
static func _uzak_dur(z, d, o, f: Vector2, uz: float, hz: float, dt: float, yakin: float, uzak: float) -> void:
	var y: Vector2 = z._yol(d, o)
	if uz < yakin:
		y = -f.normalized()
	elif uz < uzak and z.gorur(d.poz, o.poz):
		y = f.normalized().orthogonal() * (1.0 if sin(d.t * 0.6) > 0.0 else -1.0) * 0.6
	z.yurut(d, y * hz * dt, 13)

# ---------- Ayaz ----------
## Kandil: yaralı arkadaşına ışık bağlar, onu iyileştirir. Kimse yoksa buz tükürür.
static func _kandil(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	var bag = d.ek.get("bag")
	if bag != null and (not is_instance_valid(bag) or bag.can <= 0.0 or bag.can >= bag.maxcan or bag.poz.distance_to(d.poz) > 330.0):
		bag = null
		d.bekle = 0.8
	match d.durum:
		"yuru":
			if bag == null:
				d.ek.bag = null
				if d.bekle <= 0.0:
					var en = null
					for e in z.dusmanlar:
						if e != d and e.tur != "kandil" and e.can > 0.0 and e.can < e.maxcan * 0.95 and not e.durum in z.GIZLI and e.poz.distance_to(d.poz) < 300.0 and (en == null or e.can / e.maxcan < en.can / en.maxcan):
							en = e
					if en != null:
						d.ek.bag = en
						z.Ses_cal("v_kandil", -5)
					elif uz < 420.0 and z.gorur(d.poz, o.poz):
						z._durum(d, "hazir")
				_uzak_dur(z, d, o, f, uz, hz, dt, 230.0, 360.0)
			else:
				bag.can = minf(bag.maxcan, bag.can + bag.maxcan * (0.03 if Veri.DUSMANLAR[bag.tur].has("ara") else 0.085) * dt)
				if z.rng.randf() < 0.2:
					z._parca(bag.poz + Vector2(z.rng.randf_range(-14, 14), -10), 1, Color("9fffe0"), 20, 5, -160)
				var y: Vector2 = bag.poz - d.poz
				if uz < 210.0:
					z.yurut(d, -f.normalized() * hz * dt, 13)
				elif y.length() > 170.0:
					z.yurut(d, y.normalized() * hz * dt, 13)
		"hazir":
			if d.td > 0.6:
				z.mermiler.append({"poz": d.poz + f.normalized() * 18.0, "hiz": f.normalized() * 250.0, "hasar": d.hasar, "dost": false, "omur": 2.4})
				z.Ses_cal("buz", -8)
				d.bekle = 1.9
				z._durum(d, "yuru")

## Körük: içine hava çekip önündekileri iter, üşütür.
static func _koruk(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * dt, 15)
			if uz < 205.0 and d.bekle <= 0.0 and z.gorur(d.poz, o.poz):
				z._durum(d, "hazir")
				d.hedef = f.normalized()
				d.isaret = {"tip": "dilim", "r": 4.1, "sure": 0.75}
		"hazir":
			d.bakis = d.hedef
			if d.td > 0.8:
				z._durum(d, "ufle")
				z.Ses_cal("koruk_ufle", 1)
		"ufle":
			d.bakis = d.hedef
			if z.rng.randf() < 0.9:
				var y: Vector2 = d.hedef.rotated(z.rng.randf_range(-0.8, 0.8))
				z._tane(d.poz + y * 24.0, y * 520.0, Color("e8f8ff"))
			for q in z.oyuncular:
				var fq: Vector2 = q.poz - d.poz
				if q.can > 0.0 and fq.length() < 265.0 and absf(angle_difference(fq.angle(), d.hedef.angle())) < 1.05 and q.kac_t <= 0.0:
					z.yurut(q, d.hedef * 300.0 * dt, 14.0)
					q.soguk = minf(100.0, q.soguk + 26.0 * dt * pow(0.5, z.nim(q, "soguk")))
					if not d.vurdu:
						d.vurdu = true
						z.oyuncu_vur(q, d.hasar, d.hedef)
			if not d.vurdu and not z.koz.is_empty() and z.koz.poz.distance_to(d.poz) < 240.0:
				d.vurdu = true
				Odalar.koz_vur(z, d.hasar)
			if d.td > 0.9:
				d.bekle = z.rng.randf_range(1.6, 2.4)
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 0.7:
				z._durum(d, "yuru")

# ---------- Eğrelti ----------
## Ekici: yürüdüğün yere diken tohumu atar, alanı daraltır.
static func _ekici(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			_uzak_dur(z, d, o, f, uz, hz, dt, 150.0, 330.0)
			if d.bekle <= 0.0 and uz < 460.0:
				z._durum(d, "hazir")
		"hazir":
			if d.td > 0.55:
				var var_: int = z.etkiler.filter(func(e): return e.tur in ["dikenlik", "tohum"]).size()
				var yon: Vector2 = o.hiz.normalized() if o.hiz.length() > 60.0 else Vector2.from_angle(z.rng.randf() * TAU)
				for i in mini(2 + int(z.bolum > 2), 8 - var_):
					tohum(z, d.poz, o.poz + yon.rotated((i - 0.5) * 1.5) * (70.0 + 50.0 * i), 58.0, 0.85 + i * 0.1, d.hasar, 6.5)
				z.Ses_cal("tukur", -5)
				d.bekle = z.rng.randf_range(2.8, 3.8)
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 0.9:
				z._durum(d, "yuru")

static func tohum(z, bas: Vector2, h: Vector2, r: float, sure: float, hasar: float, kalir: float) -> void:
	if not z.dolu(z.hucre(h)):
		z.etkiler.append({"tur": "tohum", "bas": bas, "poz": h, "r": r, "t": 0.0, "sure": sure, "hasar": hasar, "iz": kalir})

## Aşırgan: altın kapıp kaçar. Yakalanmazsa altınla birlikte toprağa dalar.
static func _asirgan(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	var c: int = d.ek.get("calinan", 0)
	match d.durum:
		"yuru":
			var y: Vector2 = z._yol(d, o)
			if uz < 240.0:
				y = (y + f.normalized().orthogonal() * sin(d.t * 3.4) * 0.8).normalized()
			z.yurut(d, y * hz * dt, 12)
			if uz < 78.0 and d.bekle <= 0.0:
				z._durum(d, "hazir")
				d.hedef = f.normalized()
				d.isaret = {"tip": "serit", "uz": 1.9, "gen": 0.5, "sure": 0.3}
		"hazir":
			if d.td > 0.32:
				z._durum(d, "atil")
		"atil":
			d.bakis = d.hedef
			z.yurut(d, d.hedef * 560.0 * dt, 12)
			if uz < 36.0 and not d.vurdu:
				d.vurdu = true
				if z.oyuncular.has(o):
					if o.korunma <= 0.0 and o.kac_t <= 0.0:
						z.oyuncu_vur(o, d.hasar, d.hedef)
						Ortak.gec(z, o)  # o oyuncunun kesesi
						var al: int = mini(z.altin, maxi(6, roundi(z.altin * 0.18)))
						if al > 0:
							z.altin -= al
							d.ek.calinan = al
							z.Ses_cal("kasa", 0)
							z.yazilar.append({"p": o.poz, "y": 1.7, "m": "-%d altın" % al, "t": 0.0, "c": Color("ffd34d"), "b": 24})
							z._parca(o.poz + Vector2(0, -20), 14, Color("ffc940"), 220, 6, 300)
						Ortak.don(z)
				else:
					z.oyuncu_vur(o, d.hasar, d.hedef)
			if d.td > 0.24:
				d.bekle = 1.0
				z._durum(d, "kac" if int(d.ek.get("calinan", 0)) > 0 else "dinlen")
		"dinlen":
			if d.td > 0.45:
				z._durum(d, "yuru")
		"kac":
			var en := Vector2.ZERO
			var puan := -INF
			for i in 12:
				var y := Vector2.from_angle(TAU * i / 12.0)
				if not z._sigar(d.poz + y * 26.0, 13.0):
					continue
				var p: Vector2 = d.poz + y * 90.0
				var s: float = p.distance_to(o.poz) + (40.0 if z._sigar(p, 13.0) else -60.0) + y.dot(d.hedef) * 45.0
				if s > puan:
					puan = s
					en = y
			d.hedef = d.hedef.lerp(en, 0.2).normalized() if en != Vector2.ZERO else -f.normalized()
			d.bakis = d.hedef
			z.yurut(d, d.hedef * hz * 1.12 * dt, 12)
			if z.rng.randf() < 0.12:
				z._parca(d.poz, 1, Color("ffc940"), 60, 5, 200)
			if d.td > 9.0:
				z._durum(d, "dal")
		"dal":
			if d.td > 0.7:
				d.ek.kacti = true
				d.can = 0.0
				z.yazilar.append({"p": d.poz, "y": 1.0, "m": "%d altınla kaçtı" % c, "t": 0.0, "c": Color("ffb0a0"), "b": 20})

# ---------- Kızıltoprak ----------
## Serap: iki yalancı kopyayla çevreni sarar. Kopya vurulunca dağılır, yalnızca gerçeği ışın atar.
static func _serap(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	var sahte: bool = d.ek.get("sahte", false)
	match d.durum:
		"yuru":
			if sahte and d.ek.get("omur", 0.0) < d.t:
				d.can = 0.0
				return
			_uzak_dur(z, d, o, f, uz, hz, dt, 190.0, 310.0)
			if d.bekle <= 0.0 and not sahte:
				d.sayac += 1
				if d.sayac % 2 == 1:
					z._durum(d, "kay")
					z._parca(d.poz + Vector2(0, -16), 14, Color("ffe3b0"), 160, 7, -100)
				elif uz < 460.0:
					z._durum(d, "hazir")
					d.hedef = f.normalized()
			elif sahte and d.bekle <= 0.0:
				z._durum(d, "hazir")
		"kay":  # göz açıp kapayana kadar yer değiştirir
			if d.td > 0.25:
				var a: float = z.rng.randf() * TAU
				var yerler := []
				for i in 8:
					var p: Vector2 = o.poz + Vector2.from_angle(a + i * TAU / 8.0) * 235.0
					if z._sigar(p, 18.0) and z.oda != null and z.oda.rect.has_point(z.hucre(p)):
						yerler.append(p)
				for i in mini(3, yerler.size()):
					var p: Vector2 = yerler[i * yerler.size() / 3 % yerler.size()]
					if i == 0:
						d.poz = p
					else:
						_kopya(z, d, p)
				z._parca(d.poz + Vector2(0, -16), 14, Color("ffe3b0"), 160, 7, -100)
				z.Ses_cal("v_serap", -2)
				d.bekle = 1.0
				z._durum(d, "yuru")
		"hazir":
			if d.td < 0.55:
				d.hedef = f.normalized()
			d.bakis = d.hedef
			if d.isaret.is_empty() and not sahte and d.td < 0.6:
				d.isaret = {"tip": "serit", "uz": 7.0, "gen": 0.55, "sure": 0.8}
			if d.td > 0.95:
				if not sahte:
					Odalar.serit(z, d.poz + d.hedef * 14.0, d.hedef, 450.0, 20.0, 0.0, d.hasar, "isi", 0.25)
				d.bekle = z.rng.randf_range(1.3, 2.0)
				z._durum(d, "yuru")

static func _kopya(z, d, p: Vector2) -> void:
	var ilk: int = z.dusmanlar.size()
	z._dusman_koy("serap", p)
	var e = z.dusmanlar[ilk]
	e.ek.merge({"sahte": true, "omur": e.t + 5.0}, true)
	e.azgin = false
	e.r = d.r
	e.maxcan = 1.0
	e.can = 1.0
	e.bekle = 1.6

## Patlangaç: yanına yuvarlanır, şişer ve patlar. Vurunca savrulur, patlaması canavarları da vurur.
static func _patlangac(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * dt, 14)
			if uz < 84.0:
				z._durum(d, "hazir")
				d.isaret = {"tip": "disk", "r": 1.85, "sure": 1.0}
		"hazir":
			if fmod(d.td, 0.2) < dt:
				z.Ses_cal("tik", -8 + d.td * 8.0)
			if d.td > 1.05:
				d.durum = "patladi"
				d.can = 0.0
				_patla(z, d.poz, 118.0, d.hasar, d)

# ---------- Demirkale ----------
## Sancaktar: çevresindeki arkadaşlarını korur. Önce o düşmeli.
static func _sancaktar(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	var dost := Vector2.ZERO
	var n := 0
	for e in z.dusmanlar:
		if e != d and e.can > 0.0 and e.tur != "sancaktar":
			dost += e.poz
			n += 1
	match d.durum:
		"yuru":
			if n > 0:
				var h: Vector2 = dost / n + (dost / n - o.poz).limit_length(70.0)
				var y: Vector2 = h - d.poz
				if uz < 130.0:
					y = -f
				if y.length() > 24.0:
					z.yurut(d, y.normalized() * hz * dt, 14)
			else:
				z.yurut(d, z._yol(d, o) * hz * 1.25 * dt, 14)
			if uz < (100.0 if n > 0 else 190.0) and d.bekle <= 0.0 and z.gorur(d.poz, o.poz):
				z._durum(d, "hazir")
				d.hedef = f.normalized()
				d.isaret = {"tip": "serit", "uz": 3.4, "gen": 0.6, "sure": 0.55}
		"hazir":
			d.bakis = d.hedef
			if d.td > 0.6:
				z.Ses_cal("savur", 1)
				z._durum(d, "atil")
		"atil":
			d.bakis = d.hedef
			z.yurut(d, d.hedef * 600.0 * dt, 14)
			if uz < 42.0 and not d.vurdu:
				d.vurdu = true
				z.oyuncu_vur(o, d.hasar, d.hedef)
			if d.td > 0.3:
				d.bekle = 1.8
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 0.7:
				z._durum(d, "yuru")

## Kancacı: zincir fırlatır, tutturursa seni kalabalığın içine çeker.
static func _kancaci(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			_uzak_dur(z, d, o, f, uz, hz, dt, 200.0, 340.0)
			if d.bekle <= 0.0 and uz < 400.0 and z.gorur(d.poz, o.poz):
				z._durum(d, "hazir")
				d.hedef = f.normalized()
				d.isaret = {"tip": "serit", "uz": 6.6, "gen": 0.42, "sure": 0.65}
		"hazir":
			d.bakis = d.hedef
			if d.td < 0.4:
				d.hedef = f.normalized()
			if d.td > 0.75:
				z._durum(d, "firlat")
				d.ek.uz = 0.0
				z.Ses_cal("kanca", 0)
		"firlat":
			d.bakis = d.hedef
			var uca: Vector2 = d.poz + d.hedef * (d.ek.uz + 20.0)
			d.ek.uz += 980.0 * dt
			for q in z.oyuncular:
				if q.can > 0.0 and q.kac_t <= 0.0 and q.korunma <= 0.0 and q.poz.distance_to(uca) < 34.0:
					z.oyuncu_vur(q, d.hasar * 0.6, -d.hedef)
					d.ek.tut = z.oyuncular.find(q)
					z._durum(d, "cek")
					z.Ses_cal("kalkan", 0)
					return
			if d.ek.uz > 425.0 or z.dolu(z.hucre(uca)):
				d.bekle = z.rng.randf_range(2.2, 3.0)
				z._durum(d, "dinlen")
		"cek":
			var q = z.oyuncular[int(d.ek.tut)]
			var y: Vector2 = d.poz - q.poz
			d.ek.uz = y.length()
			d.hedef = -y.normalized()
			d.bakis = d.hedef
			if y.length() > 58.0 and d.td < 0.7 and q.kac_t <= 0.0:
				z.yurut(q, y.normalized() * 560.0 * dt, 14.0)
				q.hiz = Vector2.ZERO
			else:
				d.bekle = z.rng.randf_range(2.6, 3.4)
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 1.0:
				z._durum(d, "yuru")

# ---------- ara boss'lar ----------
static func _yorul(z, d, bekle: float) -> void:
	d.bekle = bekle
	z._durum(d, "sersem")

static func _ara_ortak(z, d, dt: float, sersem: float) -> bool:
	d.itme *= 0.8
	if d.durum == "sersem":
		if d.td > sersem:
			z._durum(d, "yuru")
		return true
	if d.durum == "yuru" and d.bekle <= 0.0:
		d.sayac += 1
	if d.durum == "yuru" and fmod(d.td, 0.55) < dt:
		z.Ses_cal("dev_adim", -9)
	return false

## Buz Dede: asasını vurup üç kola buz dişi yollar, çevrene sarkıt düşürür.
static func _buzdede(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if _ara_ortak(z, d, dt, 1.9):
		return
	var ofke: bool = d.can < d.maxcan * 0.5
	match d.durum:
		"yuru":
			if uz > 90.0:
				z.yurut(d, z._yol(d, o) * hz * dt, 26)
			if d.bekle <= 0.0:
				z._durum(d, "hazir" if d.sayac % 2 == 1 else "sarkit_yag")
				d.hedef = f.normalized()
				if d.durum == "hazir":
					var n := 5 if ofke else 3
					for i in n:
						Odalar.serit(z, d.poz, d.hedef.rotated((i - (n - 1) / 2.0) * 0.42), 480.0, 26.0, 0.95, d.hasar, "buz")
		"hazir":
			d.bakis = d.hedef
			if d.td > 0.95 and not d.vurdu:
				d.vurdu = true
				z.sarsinti = maxf(z.sarsinti, 9.0)
				z.Ses_cal("patla", 0)
			if d.td > 1.5:
				d.bekle = 0.9 if ofke else 1.4
				z._durum(d, "yuru")
		"sarkit_yag":
			if not d.vurdu and d.td > 0.35:
				d.vurdu = true
				z.Ses_cal("buz_cin", 2)
				var bos_: float = z.rng.randf() * TAU
				for i in 8:  # çember, iki yanı açık
					if i % 4 != 0:
						var h: Vector2 = o.poz + Vector2.from_angle(bos_ + i * TAU / 8.0) * 135.0
						Canavar.havan(z, h + Vector2(0, -420), h, 62.0, 1.05, d.hasar * 0.85, "m_dus_buz", Color("9be2f8"))
				Canavar.havan(z, o.poz + Vector2(0, -420), o.poz, 66.0, 1.35, d.hasar, "m_dus_buz", Color("9be2f8"))
				if ofke:
					for q in z.oyuncular:
						Canavar.havan(z, q.poz + Vector2(0, -420), q.poz + q.hiz * 0.7, 66.0, 1.7, d.hasar, "m_dus_buz", Color("9be2f8"))
			if d.td > 1.5:
				_yorul(z, d, 1.0)

## Diken Ana: köklerini üstüne yürütür, tomurcuğunu kapatıp korunur, sonra yaprak saçar.
static func _dikenana(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if _ara_ortak(z, d, dt, 2.1):
		return
	var ofke: bool = d.can < d.maxcan * 0.5
	match d.durum:
		"yuru":
			if uz > 110.0:
				z.yurut(d, z._yol(d, o) * hz * dt, 26)
			if d.bekle <= 0.0:
				z._durum(d, "hazir" if d.sayac % 3 != 0 else "kapali")
				d.hedef = f.normalized()
		"hazir":  # yerden sırayla çıkan kökler oyuncuya doğru ilerler
			d.bakis = d.hedef
			if d.td > 0.4 and d.sayac2 < 7 and fmod(d.td, 0.1) < dt:
				for k in ([-0.3, 0.3] if ofke else [0.0]):
					var h: Vector2 = d.poz + d.hedef.rotated(k) * (70.0 + d.sayac2 * 66.0)
					if not z.dolu(z.hucre(h)):
						Canavar.havan(z, h, h, 48.0, 0.62, d.hasar, "m_kok", Color("7ec850"))
				d.sayac2 += 1
				if d.sayac2 % 3 == 0 and not ofke:
					d.hedef = d.hedef.slerp(f.normalized(), 0.35).normalized()
			if d.td > 1.7:
				d.sayac2 = 0
				d.bekle = 0.8 if ofke else 1.3
				z._durum(d, "yuru")
		"kapali":
			if d.td > 0.5 and d.sayac2 < (6 if ofke else 4) and fmod(d.td, 0.3) < dt:
				d.sayac2 += 1
				tohum(z, d.poz, o.poz + Vector2.from_angle(d.sayac2 * 2.4) * (30.0 + d.sayac2 * 26.0), 56.0, 0.9, d.hasar * 0.8, 5.0)
			if d.isaret.is_empty() and d.td > 1.7:
				d.isaret = {"tip": "disk", "r": 1.9, "sure": 2.5}
			if d.td > 2.6:
				d.sayac2 = 0
				z.Ses_cal("cicek_ac", 4)
				z.sarsinti = maxf(z.sarsinti, 9.0)
				Canavar._alan_vur(z, d, 118.0)
				var n := 18 if ofke else 12
				for i in n:
					Canavar._mermi(z, d, Vector2.from_angle(TAU * i / n + d.t), 235.0, d.hasar * 0.6, "yaprak")
				_yorul(z, d, 1.0)

## Koca Topaç: duvarlardan seke seke döner, durunca başı döner.
static func _topac(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if _ara_ortak(z, d, dt, 2.2):
		return
	var ofke: bool = d.can < d.maxcan * 0.5
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * dt, 26)
			if d.bekle <= 0.0:
				if d.sayac % 3 == 0:
					z._durum(d, "vakum")
					d.isaret = {"tip": "disk", "r": 2.5, "sure": 1.5}
				else:
					z._durum(d, "hazir")
					d.isaret = {"tip": "serit", "uz": 8.0, "gen": 1.0, "sure": 0.8}
		"hazir":
			if d.td < 0.65:
				d.hedef = f.normalized()
			if d.td > 0.9:
				d.sayac2 = 0
				z._durum(d, "don")
				z.Ses_cal("yuvarlan", 2)
		"don":
			var adim: Vector2 = d.hedef * (600.0 if ofke else 500.0) * dt
			var p0: Vector2 = d.poz
			if z.yurut(d, adim, 27):
				var ex: bool = absf(d.poz.x - p0.x) < absf(adim.x) * 0.5
				var ey: bool = absf(d.poz.y - p0.y) < absf(adim.y) * 0.5
				d.hedef = Vector2(-d.hedef.x if ex else d.hedef.x, -d.hedef.y if ey else d.hedef.y)
				if d.sayac2 % 2 == 1:  # her ikinci sekişte oyuncuya döner
					d.hedef = d.hedef.slerp(f.normalized(), 0.55).normalized() if absf(d.hedef.angle_to(f)) < 2.6 else d.hedef
				d.sayac2 += 1
				z.Ses_cal("tas_kir", -2)
				z.sarsinti = maxf(z.sarsinti, 7.0)
				z._parca(d.poz, 10, Color("e0a878"), 260, 8, 300)
				d.vurdu = false
			for q in z.oyuncular:
				if q.can > 0.0 and q.poz.distance_to(d.poz) < 60.0 and not d.vurdu:
					d.vurdu = true
					z.oyuncu_vur(q, d.hasar * 1.1, (q.poz - d.poz).normalized())
			if fmod(d.td, 0.3) < dt:
				z.Ses_cal("savur", -4)
			if d.sayac2 >= (7 if ofke else 5) or d.td > 5.0:
				_yorul(z, d, 0.9)
		"vakum":  # yerinde dönüp çevresini içine çeker, sonra kum saçar
			for q in z.oyuncular:
				var y: Vector2 = d.poz - q.poz
				if q.can > 0.0 and y.length() < 330.0 and y.length() > 50.0 and q.kac_t <= 0.0:
					z.yurut(q, y.normalized() * 165.0 * dt, 14.0)
			if z.rng.randf() < 0.7:
				var a: float = z.rng.randf() * TAU
				z._tane(d.poz + Vector2.from_angle(a) * 260.0, -Vector2.from_angle(a + 0.4) * 480.0, Color("e0b27c"))
			if d.td > 1.6:
				z.Ses_cal("patla", 1)
				z.sarsinti = maxf(z.sarsinti, 10.0)
				Canavar._alan_vur(z, d, 160.0, 1.2)
				z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 170.0, "t": 0.0, "sure": 0.3, "renk": Color("e0a878")})
				for i in 10:
					Canavar._mermi(z, d, Vector2.from_angle(TAU * i / 10.0 + d.t), 240.0, d.hasar * 0.6, "kaya")
				d.bekle = 1.0
				z._durum(d, "yuru")

## Usta Kazan: dört yana buhar püskürterek döner, sonra kızışıp açık verir.
static func _kazan(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if _ara_ortak(z, d, dt, 2.2):
		return
	var ofke: bool = d.can < d.maxcan * 0.5
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * dt, 26)
			if d.bekle <= 0.0:
				if uz < 130.0 and d.sayac % 2 == 0:
					z._durum(d, "ez")
					d.isaret = {"tip": "disk", "r": 2.3, "sure": 0.7}
				elif d.sayac % 2 == 1:
					z._durum(d, "hazir")
					d.ek.aci = f.angle() + 0.55
					d.ek.yon = 1.0 if z.rng.randf() < 0.5 else -1.0
				else:
					z._durum(d, "kaynar")
		"hazir":  # kollar ince çizgiyle görünür
			if d.td > 0.9:
				z._durum(d, "buhar")
				z.Ses_cal("koruk_ufle", 3)
		"buhar":
			d.ek.aci += d.ek.yon * (0.95 if ofke else 0.75) * dt
			if fmod(d.td, 0.5) < dt:
				z.Ses_cal("ates", -5)
			for q in z.oyuncular:
				var y: Vector2 = q.poz - d.poz
				if q.can <= 0.0 or q.kac_t > 0.0 or y.length() > 345.0:
					continue
				for i in 4:
					var k := Vector2.from_angle(float(d.ek.aci) + i * PI / 2.0)
					if y.dot(k) > 0.0 and absf(y.dot(k.orthogonal())) < 28.0:
						z.oyuncu_vur(q, d.hasar * 0.9, k)
						break
			if d.td > (4.4 if ofke else 3.6):
				_yorul(z, d, 1.0)
		"ez":
			if d.td > 0.75:
				z.Ses_cal("patla", 2)
				z.sarsinti = maxf(z.sarsinti, 11.0)
				Canavar._alan_vur(z, d, 147.0, 1.2)
				z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 155.0, "t": 0.0, "sure": 0.3, "renk": Color("ffb06b")})
				d.bekle = 1.0
				z._durum(d, "yuru")
		"kaynar":  # tepesinden kaynar damla fışkırtır
			if d.td > 0.3 and d.sayac2 < (8 if ofke else 6) and fmod(d.td, 0.14) < dt:
				d.sayac2 += 1
				z.Ses_cal("gulle", -7)
				var h: Vector2 = o.poz + o.hiz * 0.4 + Vector2.from_angle(z.rng.randf() * TAU) * z.rng.randf_range(0.0, 120.0)
				Canavar.havan(z, d.poz, h, 64.0, 0.95, d.hasar * 0.85, "m_damla", Color("ff9a5a"))
			if d.td > 1.7:
				d.sayac2 = 0
				d.bekle = 1.0
				z._durum(d, "yuru")
