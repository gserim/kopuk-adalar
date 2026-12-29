class_name Boss
## Dört adanın üç evreli boss'ları: evre geçişi, zırh, açık verme anları ve saldırılar.
## Görüntüsü dovus_gorunum.gd içinde. z: zindan, d: düşman, o: hedef oyuncu, f: hedefe vektör, uz: uzaklık.
##
## Evre: can %66 ve %33'e inince boss kısa süre dokunulmaz olur, sonra yeni bir saldırı öğrenir ve zırh kuşanır.
## Zırh: hasarın yarıdan fazlasını emer; açık verdiği anda vurmak zırhı çok daha çabuk kırar, kırılınca boss sersemler.

const ESIK := [0.66, 0.33]
const DIRENC_HIZ := 0.024  # saniyede en yüksek canın bu kadarı tam işler
const DIRENC_SINIR := 0.05
const CIKIS := [0.95, 0.85, 0.75]  # Kum Ana topraktan çıkmadan önceki uyarı süresi
const ACIK := ["sersem", "yorgun", "saplandi"]  # bu durumlarda daha çok hasar yer
const KILIT := ["yar", "saplandi", "nefes_al", "nefes", "yorgun", "kos", "hat"]  # yönünü hedefe çevirmediği durumlar
const TEHLIKELER := ["tehlike", "nefes", "girdap", "halka", "havan", "birikinti"]

const EVRE := {
	"koca_boynuz": {
		"ses": "kukreme", "zirh": Color("a8e4ff"), "yeni": ["yar", "cig"],
		"gecis": [["Buz yarılıyor!", "Yarıkların arasında dur, boynuzu saplanınca vur"], ["Çığ kopuyor!", "İşaretsiz şeride koş"]],
		"yardim": ["buzcuk", "buzcuk", "kiragi", "buzcuk", "kiragi"],
	},
	"yosunsirt": {
		"ses": "kukre_dino", "zirh": Color("a6d86a"), "yeni": ["kok", "nefes_al"],
		"gecis": [["Kökler uyanıyor!", "Durma, kökler ayağının altından çıkar"], ["Çürük nefes!", "Ağzından kaç, arkasına dolan"]],
		"yardim": ["cirpan", "tukuren", "cirpan"],
	},
	"kum_ana": {
		"ses": "kukre_solucan", "zirh": Color("ffd08a"), "yeni": ["girdap", "dikis"],
		"gecis": [["Kum çekiyor!", "Girdaptan dışarı koş, ağzı kapanınca vur"], ["Toprağı dikiyor!", "Çizgiden çık, yorulunca vur"]],
		"yardim": ["cakilcik", "kazgan", "cakilcik"],
	},
	"civata": {
		"ses": "boru", "zirh": Color("c3cee6"), "yeni": ["hat", "kazan"],
		"gecis": [["Bataryalar, ateş!", "Boş sıraya geç, sonra yer değiştir"], ["Kazan taşıyor!", "Önce dibine gir, sonra uzaklaş"]],
		"yardim": ["muhafiz", "nisanci"],
	},
}

static func benim(d) -> bool:
	return EVRE.has(d.tur)

## Boss canı bölümle birlikte ayrıca artar: ilk karşılaşma kısa, üçüncüsü uzun sürer.
static func can_carpani(bolum: int) -> float:
	return [1.0, 1.15, 1.65][clampi(bolum - 1, 0, 2)]

# ---------- hasar ----------
## Zindandaki vur() boss'a inecek hasarı buradan geçirir.
static func hasar_al(z, d, hasar: float) -> float:
	var acik: bool = d.durum in ACIK
	if acik:
		hasar *= 1.15 if d.durum == "sersem" else 1.6  # sersemin 1.4'ü vur() içinde
	elif d.durum == "disarida":  # Kum Ana yalnızca dışarıdayken vurulabildiği için
		hasar *= 1.3
	# Direnç: birikmiş hasar yükü sınırı aşınca vuruş zayıflar; güçlü kahraman evreleri görmeden geçemez, açık verdiği an payı artar
	var yuk := maxf(0.0, float(d.ek.get("yuk", 0.0)) - (z.t - float(d.ek.get("yuk_t", 0.0))) * d.maxcan * (DIRENC_HIZ * 2.2 if acik else DIRENC_HIZ))
	hasar *= clampf(pow(d.maxcan * DIRENC_SINIR / maxf(1.0, yuk), 3.0), 0.05, 1.0)
	d.ek.yuk = yuk + hasar
	d.ek.yuk_t = z.t
	if d.zirh > 0.0:
		d.zirh -= hasar * (2.4 if acik else 1.0)
		hasar *= 0.75 if acik else 0.42
		if d.zirh <= 0.0:
			_zirh_kir(z, d)
	if d.esik < 2:  # tek vuruşla evre atlanmaz
		hasar = minf(hasar, maxf(0.0, d.can - d.maxcan * ESIK[d.esik]))
	return hasar

static func _zirh_kir(z, d) -> void:
	d.zirh = 0.0
	z.Ses_cal("zirh_kir", 4)
	z.sarsinti = maxf(z.sarsinti, 13.0)
	z.donma = maxf(z.donma, 0.09)
	z._parca(d.poz + Vector2(0, -d.r), 34, EVRE[d.tur].zirh, 430, 9, 480)
	z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 190.0, "t": 0.0, "sure": 0.35, "renk": EVRE[d.tur].zirh})
	z.yazilar.append({"p": d.poz, "y": 2.6, "m": "Zırh kırıldı!", "t": 0.0, "c": EVRE[d.tur].zirh, "b": 28})
	z._dusur("kalp", d.poz, 0)
	_sersemle(z, d, 3.0)

static func _sersemle(z, d, sure: float) -> void:
	z._durum(d, "sersem")
	d.ek.sersem = sure

static func _yorul(z, d, sure: float, durum := "yorgun") -> void:
	z._durum(d, durum)
	d.ek.yorgun = sure

## Boss sersemleyince veya evre değişince yarım kalan saldırılar iptal olur.
static func temizle(z) -> void:
	z.etkiler = z.etkiler.filter(func(e): return not e.tur in TEHLIKELER or (e.tur == "tehlike" and e.t >= e.vakit))

# ---------- ana akış ----------
static func isle(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if d.durum == "evre":
		_evre(z, d, dt)
		return
	if d.esik < 2 and d.can <= d.maxcan * ESIK[d.esik] + 0.5 and not d.durum in z.GIZLI:
		_evre_basla(z, d)
		return
	if d.durum in KILIT:
		d.bakis = d.hedef
	if d.durum in ACIK:
		if d.td <= dt * 1.5 and d.durum == "sersem":
			temizle(z)
		if d.td > float(d.ek.get("sersem" if d.durum == "sersem" else "yorgun", 1.8)):
			d.bekle = 0.5
			z._durum(d, "dal" if d.tur == "kum_ana" else "yuru")
		return
	match d.tur:
		"koca_boynuz": _koca_boynuz(z, d, o, f, uz, hz, dt)
		"yosunsirt": _yosunsirt(z, d, o, f, uz, hz, dt)
		"kum_ana": _kum_ana(z, d, o, f, uz, dt)
		"civata": _civata(z, d, o, f, uz, hz, dt)

static func _evre_basla(z, d) -> void:
	var v: Dictionary = EVRE[d.tur]
	d.esik += 1
	d.can = maxf(d.can, d.maxcan * ESIK[d.esik - 1])
	z._durum(d, "evre")
	d.yan = 0.0
	d.usu = 0.0
	d.sayac = 0
	d.sayac2 = 0
	d.zirh = 0.0
	d.ek = {"son": "", "yeni": true, "no": d.ek.get("no", 0)}
	temizle(z)
	z.mermiler = z.mermiler.filter(func(m): return m.dost)
	z.odak = d.poz
	z.odak_t = 1.5
	z.donma = maxf(z.donma, 0.1)
	z.Ses_cal("evre", 3)
	z.hud.duyuru(v.gecis[d.esik - 1][0], v.gecis[d.esik - 1][1], 3.2)

static func _evre(z, d, dt: float) -> void:
	if _an(d, dt, 0.65):
		z.Ses_cal(EVRE[d.tur].ses, 4)
		z.sarsinti = 15.0
		for i in 2:
			z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 460.0 - i * 150.0, "t": 0.0, "sure": 0.5 + i * 0.15, "renk": EVRE[d.tur].zirh})
		z._parca(d.poz, 30, EVRE[d.tur].zirh, 460, 9, 300)
	if d.td > 0.65 and d.td < 1.05:  # kükreme herkesi geri iter, canını yakmaz
		z.sarsinti = maxf(z.sarsinti, 7.0)
		for q in z.oyuncular:
			var y: Vector2 = q.poz - d.poz
			if q.can > 0.0 and y.length() < 440.0:
				z.yurut(q, y.normalized() * 560.0 * dt, 15.0)
	if d.td > 1.1:  # zırh büyür
		d.zirh_tam = d.maxcan * 0.15
		d.zirh = d.zirh_tam * clampf((d.td - 1.1) / 0.7, 0.01, 1.0)
	if d.td > 2.0:
		var kim: Array = EVRE[d.tur].yardim
		for i in mini(kim.size(), 1 + mini(z.bolum, 3) + d.esik - 1):
			z._dogur(kim[i], 0.4 + i * 0.12)
		d.bekle = 0.35
		z._durum(d, "dal" if d.tur == "kum_ana" else "yuru")

## Bir andaki geçişi yakalar: durum süresi bu karede x'i aştı mı?
static func _an(d, dt: float, x: float) -> bool:
	return d.td >= x and d.td - dt < x

## Arka arkaya aynı saldırıyı yapmaz; evre yeni başladıysa o evrenin saldırısını gösterir.
static func _sec(z, d, liste: Array) -> String:
	if d.ek.get("yeni", false):
		d.ek.yeni = false
		d.ek.son = EVRE[d.tur].yeni[d.esik - 1]
		return d.ek.son
	var aday := liste.filter(func(s): return s != d.ek.get("son", ""))
	if aday.is_empty():
		aday = liste
	d.ek.son = aday[z.rng.randi() % aday.size()]
	return d.ek.son

## İlk bölümde uyarılar biraz uzun, sonsuz modda biraz kısa sürer.
static func _vk(z, s: float) -> float:
	return s * [1.12, 1.0, 0.94][clampi(z.bolum - 1, 0, 2)] * (0.94 if z.bolum > 5 else 1.0)

static func arena(z) -> Rect2:
	var r: Rect2i = z.oda.rect if z.oda else Rect2i(z.hucre(z.ben().poz) - Vector2i(9, 6), Vector2i(19, 13))
	return Rect2(Vector2(r.position) * z.T, Vector2(r.size) * z.T)

# ---------- yerdeki tehlike ----------
## Bütün yeni saldırıların ortak uyarısı. bicim: daire (r), halka (r0-r), serit (uz, gen), dilim (r, gen: yarım açı).
## t eksi başlarsa o kadar sonra görünür; t vakit'e gelince vurur, sure bitince silinir.
static func tehlike(z, d, ek: Dictionary) -> void:
	var e := {"tur": "tehlike", "bicim": "daire", "poz": d.poz, "aci": 0.0, "uz": 0.0, "gen": 0.0, "r": 0.0, "r0": 0.0, "t": 0.0, "vakit": 1.0, "kal": 0.45,
		"hasar": d.hasar, "model": "buz", "renk": z.kirik, "ses": "patla", "vurdu": false}
	e.merge(ek, true)
	e.sure = e.vakit + e.kal
	z.etkiler.append(e)

## p noktası tehlikenin içinde mi? pay: oyuncunun yarıçapı.
static func icinde(e: Dictionary, p: Vector2, pay := 10.0) -> bool:
	var f: Vector2 = p - e.poz
	match e.bicim:
		"daire": return f.length() < e.r + pay
		"halka": return f.length() < e.r + pay and f.length() > e.r0 - pay
		"dilim": return f.length() < e.r + pay and (f.length() < 40.0 or absf(angle_difference(f.angle(), e.aci)) < e.gen + pay / maxf(40.0, f.length()))
	var y := Vector2.from_angle(e.aci)
	return f.dot(y) > -pay and f.dot(y) < e.uz + pay and absf(f.dot(y.orthogonal())) < e.gen * 0.5 + pay

## Zindanın etki döngüsü bilmediği türleri buraya bırakır.
static func etki(z, e: Dictionary, dt: float) -> void:
	match e.tur:
		"tehlike":
			if e.vurdu or e.t < e.vakit:
				return
			e.vurdu = true
			z.Ses_cal(e.ses, 0)
			z.sarsinti = maxf(z.sarsinti, 8.0)
			for i in 6:
				var p: Vector2 = e.poz + (Vector2.from_angle(e.aci) * e.uz * (i + 0.5) / 6.0 if e.bicim == "serit" else Vector2.from_angle(i * TAU / 6.0) * (e.r + e.r0) * 0.5)
				z._parca(p, 4, e.renk, 280, 8, 340)
			for q in z.oyuncular:
				if q.can > 0.0 and q.kac_t <= 0.0 and icinde(e, q.poz):
					var y: Vector2 = (q.poz - e.poz).normalized()
					if e.bicim == "serit":
						y = Vector2.from_angle(e.aci).orthogonal()
						y *= 1.0 if y.dot(q.poz - e.poz) > 0.0 else -1.0
					z.oyuncu_vur(q, e.hasar, y)
		"nefes":
			e.tik -= dt
			if e.tik > 0.0:
				return
			e.tik = 0.2
			for q in z.oyuncular:
				if q.can > 0.0 and q.kac_t <= 0.0 and icinde(e, q.poz, 4.0):
					q.soguk = minf(100.0, q.soguk + 5.0)
					z.oyuncu_vur(q, e.hasar, Vector2.ZERO)
		"girdap":
			for q in z.oyuncular:
				var y: Vector2 = e.poz - q.poz
				if q.can > 0.0 and q.kac_t <= 0.0 and y.length() < e.r and y.length() > 30.0:
					var agir: bool = z.u.al(z.hucre(q.poz)) == ZindanUret.KAYGAN
					z.yurut(q, y.normalized() * (55.0 if agir else 118.0) * dt, 15.0)

# ---------- Ayaz: Koca Boynuz ----------
static func _koca_boynuz(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * [1.0, 1.2, 1.4][d.esik] * dt, 34)
			_dev_adim(z, d, dt, 0.46)
			if d.bekle <= 0.0:
				var l := ["tepin", "hazir"] if uz < 150.0 else ["hazir", "hazir", "tepin"]
				if d.esik >= 1:
					l.append_array(["yar", "yar"])
				if d.esik >= 2:
					l.append_array(["cig", "cig"])
				d.sayac = 0
				z._durum(d, _sec(z, d, l))
				d.hedef = f.normalized()
		"hazir":
			var bek: float = [0.95, 0.85, 0.75][d.esik] if d.sayac == 0 else 0.6
			if d.td < bek - 0.3:
				d.hedef = f.normalized()
			d.bakis = d.hedef
			if d.td > bek:
				z.Ses_cal("kukreme", -2)
				z._durum(d, "kos")
		"kos":
			if z.rng.randf() < 0.5:
				z._parca(d.poz, 2, Color("ffffff"), 120, 8)
			var son := _kos(z, d, dt, [560.0, 610.0, 660.0][d.esik], 68.0, 1.6, 1.9)
			if son == "bitti" and d.esik == 2 and d.sayac == 0:  # son evrede dönüp bir daha koşar
				d.sayac = 1
				z._durum(d, "hazir")
		"tepin":
			if d.td > 0.7:
				z.sarsinti = 11.0
				z.Ses_cal("patla", 1)
				z.etkiler.append({"tur": "halka", "poz": d.poz, "r": 340.0, "t": 0.0, "sure": 0.95, "hasar": d.hasar, "vurulan": []})
				var n: int = [8, 10, 12][d.esik]
				for i in n:
					var y := Vector2.from_angle(TAU * i / n + d.t)
					z.mermiler.append({"poz": d.poz + y * 50.0, "hiz": y * 230.0, "hasar": d.hasar * 0.6, "dost": false, "omur": 2.0})
				d.bekle = [1.6, 1.2, 1.0][d.esik]
				z._durum(d, "yuru")
		"yar":  # Buz Yarığı: boynuzunu yere vurur, buz yelpaze gibi yarılır
			var v := _vk(z, 0.95)
			if _an(d, dt, 0.05):
				z.Ses_cal("buz_yar", 0)
				var n := 5 if d.esik == 2 or z.bolum >= 3 else 3
				for i in n:
					_yarik(z, d, d.hedef.angle() + (i - (n - 1) * 0.5) * 0.5, v, 0.0)
				if d.esik == 2:  # ikinci dalga aralardan çıkar
					for i in n - 1:
						_yarik(z, d, d.hedef.angle() + (i - (n - 2) * 0.5) * 0.5, v * 0.8, -v * 0.85)
			if d.td > v + 0.05:
				z.sarsinti = 14.0
				d.bekle = 0.6
				_yorul(z, d, 1.9, "saplandi")
		"cig":  # Çığ: odayı beş şeride böler, birini boş bırakır
			if _an(d, dt, 0.35):
				z.Ses_cal("kukreme", 4)
				_seritler(z, d, o, 3)
			if d.td > 0.35 and fmod(d.td, 0.3) < dt:
				z.sarsinti = maxf(z.sarsinti, 4.0)
			if d.td > 0.35 + 3 * _vk(z, 1.45):
				d.bekle = 0.5
				_yorul(z, d, 1.3)

static func _yarik(z, d, aci: float, vakit: float, bas: float) -> void:
	tehlike(z, d, {"bicim": "serit", "poz": d.poz + Vector2.from_angle(aci) * 34.0, "aci": aci, "uz": 600.0, "gen": 62.0, "vakit": vakit, "t": bas, "model": "buz", "ses": "buz_kir", "hasar": d.hasar * 1.1, "kal": 0.6})

static func _seritler(z, d, o, n: int) -> void:
	var a := arena(z)
	var gen := a.size.x / 5.0
	var bos := clampi(int((o.poz.x - a.position.x) / gen), 0, 4)
	var v := _vk(z, 1.35)
	for k in n:
		bos = bos + (1 if z.rng.randf() < 0.5 else -1)
		if bos < 0: bos = 1
		elif bos > 4: bos = 3
		for i in 5:
			if i != bos:
				tehlike(z, d, {"bicim": "serit", "poz": a.position + Vector2(gen * (i + 0.5), 0), "aci": PI / 2, "uz": a.size.y, "gen": gen, "vakit": v, "t": -k * _vk(z, 1.45), "model": "cig", "ses": "cig", "renk": Color("f2f8ff"), "hasar": d.hasar * 1.25, "kal": 0.6})

# ---------- Eğrelti: Yosunsırt ----------
static func _yosunsirt(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * [1.0, 1.25, 1.5][d.esik] * dt, 36)
			_dev_adim(z, d, dt, 0.6)
			if d.bekle <= 0.0:
				var l := ["hazir", "hazir", "spor"] if uz < 190.0 else ["spor", "hazirla"]
				if d.esik >= 1:
					l.append_array(["kok", "kok"])
				if d.esik >= 2:
					l.append_array(["nefes_al", "nefes_al"])
				z._durum(d, _sec(z, d, l))
				d.hedef = f.normalized()
				if d.durum == "hazir":
					d.isaret = {"tip": "disk", "r": 3.1, "sure": 0.8}
				elif d.durum == "hazirla":
					d.isaret = {"tip": "serit", "uz": 7.5, "gen": 1.6, "sure": 0.7}
		"hazir":  # kuyruk savurma
			if d.td > 0.8:
				z.sarsinti = 11.0
				z.Ses_cal("patla", 1)
				Canavar._alan_vur(z, d, 190.0, 1.2)
				z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 200.0, "t": 0.0, "sure": 0.35, "renk": Color("cfe38a")})
				d.bekle = [1.4, 1.1, 0.9][d.esik]
				z._durum(d, "savur")
		"savur":
			if d.td > 0.5:
				z._durum(d, "yuru")
		"spor":  # sırtındaki mantarlardan spor yağdırır
			if not d.vurdu and d.td > 0.4:
				d.vurdu = true
				z.Ses_cal("tukur", 3)
				for i in [6, 8, 9][d.esik]:
					var h: Vector2 = o.poz + Vector2.from_angle(z.rng.randf() * TAU) * z.rng.randf_range(0.0, 190.0) if i > 0 else o.poz
					Canavar.havan(z, d.poz, h, 66.0, 0.85 + i * 0.11, d.hasar * 0.75, "m_tukuruk", Color("b4e34a"), 4.5)
			if d.td > 1.6:
				d.bekle = [1.5, 1.2, 1.0][d.esik]
				z._durum(d, "yuru")
		"hazirla":
			if d.td < 0.55:
				d.hedef = f.normalized()
			d.bakis = d.hedef
			if d.td > 0.85:
				z._durum(d, "kos")
		"kos": _kos(z, d, dt, [500.0, 540.0, 580.0][d.esik], 72.0, 1.2, 1.9)
		"kok":  # Kök Kapanı: tepindikçe hedefin bastığı yerden kök fışkırır
			var n: int = 7 + d.esik + mini(z.bolum, 3) - 1
			if d.td > 0.35 and d.sayac2 < n and d.td > 0.35 + d.sayac2 * 0.27:
				d.sayac2 += 1
				if d.sayac2 % 2 == 1:
					z.Ses_cal("dev_adim", 2)
					z.sarsinti = maxf(z.sarsinti, 5.0)
				for q in z.oyuncular:
					if q.can > 0.0:
						tehlike(z, d, {"poz": q.poz + q.hiz * 0.22, "r": 56.0, "vakit": _vk(z, 0.72), "model": "kok", "ses": "kok", "renk": Color("a58a5a"), "hasar": d.hasar * 0.85, "kal": 0.7})
			if d.td > 0.35 + n * 0.27 + 0.75:
				d.sayac2 = 0
				d.bekle = 0.5
				_yorul(z, d, 1.5)
		"nefes_al":  # Çürük Nefes: önce içine çeker, sonra ağzını gezdirerek üfler
			var v := _vk(z, 1.25)
			if d.td < v * 0.6:
				d.hedef = f.normalized()
			elif not d.vurdu:
				d.vurdu = true
				tehlike(z, d, {"bicim": "dilim", "poz": d.poz, "aci": d.hedef.angle(), "r": 440.0, "gen": 0.6, "vakit": v * 0.4, "kal": 0.05, "hasar": 0.0, "model": "", "ses": "nefes"})
			if _an(d, dt, 0.1):
				z.Ses_cal("nefes", -5)
			for q in z.oyuncular:
				var y: Vector2 = d.poz - q.poz
				if q.can > 0.0 and q.kac_t <= 0.0 and y.length() < 540.0 and y.length() > 110.0:
					z.yurut(q, y.normalized() * 90.0 * dt, 15.0)
			if d.td > v:
				z._durum(d, "nefes")
				var yan: float = signf(angle_difference(d.hedef.angle(), f.angle()))
				d.ek.don = (yan if yan != 0.0 else 1.0) * (0.42 + 0.06 * mini(z.bolum, 4))
				z.etkiler.append({"tur": "nefes", "bicim": "dilim", "poz": d.poz, "aci": d.hedef.angle(), "r": 440.0, "gen": 0.6, "t": 0.0, "sure": 2.9, "hasar": d.hasar * 0.7, "tik": 0.0, "renk": Color("a8d84a")})
		"nefes":
			d.hedef = d.hedef.rotated(d.ek.don * dt)
			d.bakis = d.hedef
			z.sarsinti = maxf(z.sarsinti, 3.0)
			for e in z.etkiler:
				if e.tur == "nefes":
					e.aci = d.hedef.angle()
					e.poz = d.poz
			if fmod(d.td, 0.7) < dt:
				z.Ses_cal("nefes", 0)
			if d.td > 2.9:
				d.bekle = 0.6
				_yorul(z, d, 2.3)

# ---------- Kızıltoprak: Kum Ana ----------
static func _kum_ana(z, d, o, f: Vector2, uz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z._durum(d, "gomulu")
		"gomulu":
			z.yurut(d, f.limit_length([330.0, 350.0, 370.0][d.esik] * dt), 34)
			z.sarsinti = maxf(z.sarsinti, 2.5)
			z._parca(d.poz, 2, Color("d9a066"), 130, 10, 260)
			if fmod(d.td, 0.3) < dt:
				z.Ses_cal("yuvarlan", -2)
			if d.td > [1.3, 1.0, 0.8][d.esik] and uz < 60.0 or d.td > 3.0:
				z._durum(d, "gomulu_hazir")
				d.isaret = {"tip": "disk", "r": 2.2, "sure": CIKIS[d.esik]}
		"gomulu_hazir":
			if d.td > CIKIS[d.esik]:
				_cik(z, d)
				Canavar._alan_vur(z, d, 138.0, 1.25)
				var n: int = [9, 11, 12][d.esik]
				for i in n:
					Canavar._mermi(z, d, Vector2.from_angle(TAU * i / n + d.t), 245.0, d.hasar * 0.6, "kaya")
				d.sayac += 1
				z._durum(d, "disarida")
		"disarida":
			# ikinci evreden sonra bir kısa, bir uzun çıkar; uzun çıkışta kum girdabı açar
			var kisa: bool = d.esik >= 1 and d.sayac % 2 == 0
			if d.esik >= 1 and not kisa and d.td > 0.45:
				z._durum(d, "girdap")
				z.Ses_cal("girdap", 2)
				var v := _vk(z, 2.7)
				z.etkiler.append({"tur": "girdap", "poz": d.poz, "r": 340.0, "t": 0.0, "sure": v, "renk": Color("e0b070")})
				tehlike(z, d, {"r": 150.0, "vakit": v, "model": "dis", "ses": "kapan", "renk": Color("e0b070"), "hasar": d.hasar * 1.6, "kal": 0.5})
				return
			if not kisa and fmod(d.td, 0.75) < dt and d.td > 0.3 and d.td < 2.4:
				z.Ses_cal("tukur", 0)
				Canavar.havan(z, d.poz, o.poz + o.hiz * 0.3, 68.0, 0.85, d.hasar * 0.8, "m_kaya", Color("e0a878"))
			if d.td > (0.6 if kisa else 3.0):
				if d.esik == 0 and d.sayac % 2 == 0:  # ilk evrede iki çıkışta bir yorulur
					_yorul(z, d, 2.4)
				else:
					z._durum(d, "dal")
		"girdap":  # Kum Girdabı: çevresini içine çeker, sonunda ağzını kapatır
			var v := _vk(z, 2.7)
			z.sarsinti = maxf(z.sarsinti, 2.5)
			if fmod(d.td, 0.8) < dt and d.td < v - 0.6 and d.esik == 2 or (z.bolum >= 3 and _an(d, dt, 1.0)):
				Canavar.havan(z, d.poz, o.poz + o.hiz * 0.4, 62.0, 0.9, d.hasar * 0.7, "m_kaya", Color("e0a878"))
			if d.td > v:
				_yorul(z, d, 2.6)
		"dal":
			if d.td > 0.5:
				if d.esik == 2 and (d.ek.get("yeni", false) or d.sayac % 3 == 2):
					d.ek.yeni = false
					d.sayac += 1
					d.sayac2 = 0
					z._durum(d, "dikis")
				else:
					z._durum(d, "gomulu")
		"dikis": _dikis(z, d, o)

## Dikiş: odayı bir uçtan bir uca, hedefin üstünden geçen çizgilerle deler.
static func _dikis(z, d, o) -> void:
	var v := _vk(z, 0.85)
	if not d.ek.has("bas"):
		var a := arena(z).grow(-70.0)
		var y := Vector2.from_angle([0.0, PI / 2, 0.62, -0.62][(d.sayac2 + d.sayac) % 4])
		if z.rng.randf() < 0.5:
			y = -y
		var m: Vector2 = (o.poz + o.hiz * 0.15).clamp(a.position, a.end)
		var b := m
		var s := m
		while a.has_point(b - y * 16.0): b -= y * 16.0
		while a.has_point(s + y * 16.0): s += y * 16.0
		d.ek.bas = b
		d.ek.son = s
		d.poz = b
		d.hedef = y
		z.Ses_cal("yuvarlan", 2)
		tehlike(z, d, {"bicim": "serit", "poz": b, "aci": y.angle(), "uz": b.distance_to(s), "gen": 118.0, "vakit": v, "model": "kum", "ses": "tas_kir", "renk": Color("d9a066"), "hasar": d.hasar * 1.15, "kal": 0.55})
	z.sarsinti = maxf(z.sarsinti, 3.0)
	d.poz = (d.ek.bas as Vector2).lerp(d.ek.son, clampf((d.td - v) / 0.3, 0.0, 1.0))
	if d.td > v + 0.36:
		d.sayac2 += 1
		d.td = 0.0
		d.ek.erase("bas")
		if d.sayac2 >= 3 + mini(z.bolum, 3) - (1 if z.bolum == 1 else 0):
			d.sayac2 = 0
			d.poz = bos_yer(z, d.poz, 34.0)
			_cik(z, d)
			_yorul(z, d, 3.2)

static func _cik(z, d) -> void:
	z.Ses_cal("kukre_solucan", 3)
	z.Ses_cal("patla", 2)
	z.sarsinti = 15.0
	z._parca(d.poz, 34, Color("d9a066"), 420, 11, 420)

## p'ye en yakın, r yarıçaplı gövdenin sığdığı yer.
static func bos_yer(z, p: Vector2, r: float) -> Vector2:
	for i in 60:
		var q := p + Vector2.from_angle(i * 2.4) * i * 7.0
		if z._sigar(q, r) and arena(z).has_point(q):
			return q
	return z.orta(z.u.merkez(z.oda)) if z.oda else p

# ---------- Demirkale: General Cıvata ----------
static func _civata(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * [1.0, 1.2, 1.35][d.esik] * dt, 34)
			_dev_adim(z, d, dt, 0.42)
			if d.bekle <= 0.0:
				var l := ["hazir", "hazir"] if uz < 160.0 else ["top", "hazirla"]
				if d.esik >= 1:
					l.append_array(["hat", "don_hazir"] if uz < 300.0 else ["hat", "hat"])
				if d.esik >= 2 and uz < 330.0:
					l.append_array(["kazan", "kazan"])
				if d.ek.get("yeni", false) and d.esik == 2 and uz > 330.0:
					return  # kazan yakındayken anlamlı
				var s := _sec(z, d, l)
				d.sayac = 0
				d.sayac2 = 0
				if s == "hazir":
					_kes(z, d, f)
				else:
					z._durum(d, s)
					d.hedef = f.normalized()
				if s == "don_hazir":
					d.isaret = {"tip": "disk", "r": 2.0, "sure": 0.6}
				elif s == "hazirla":
					d.isaret = {"tip": "serit", "uz": 9.0, "gen": 1.4, "sure": 0.6}
		"hazir":  # kılıç kombosu: evre başına bir vuruş uzar
			d.bakis = d.hedef
			if d.td > 0.55:
				z.Ses_cal("kilic", 3)
				z.sarsinti = maxf(z.sarsinti, 6.0)
				z.etkiler.append({"tur": "kavis", "poz": d.poz, "aci": d.hedef.angle(), "r": 170.0, "t": 0.0, "sure": 0.22, "agir": true, "ters": d.sayac % 2 == 1})
				for q in z.oyuncular:
					var y: Vector2 = q.poz - d.poz
					if q.can > 0.0 and y.length() < 178.0 and absf(angle_difference(d.hedef.angle(), y.angle())) < 1.15:
						z.oyuncu_vur(q, d.hasar, d.hedef)
				z.yurut(d, d.hedef * 34.0, 34)
				d.sayac += 1
				if d.sayac < 2 + mini(d.esik, 1):
					_kes(z, d, f)
				else:
					d.bekle = [1.0, 0.8, 0.6][d.esik]
					_yorul(z, d, 1.1)
		"top":
			var n: int = [5, 6, 7][d.esik]
			if d.td > 0.35 and d.sayac2 < n and fmod(d.td, 0.16) < dt:
				d.sayac2 += 1
				z.Ses_cal("gulle", -1)
				var h: Vector2 = o.poz + o.hiz * 0.4 + Vector2.from_angle(z.rng.randf() * TAU) * z.rng.randf_range(0.0, 130.0)
				Canavar.havan(z, d.poz, h, 78.0, 0.9, d.hasar * 0.8, "m_gulle", Color("ff8a4a"))
			if d.td > 1.9:
				d.bekle = 0.9
				z._durum(d, "yuru")
		"don_hazir":
			if d.td > 0.65:
				z._durum(d, "don")
		"don":
			z.yurut(d, z._yol(d, o) * 205.0 * dt, 34)
			if fmod(d.td, 0.36) < dt:
				z.Ses_cal("kilic", 1)
				Canavar._alan_vur(z, d, 112.0, 0.8)
			if d.td > 2.1:
				_sersemle(z, d, 2.0)
		"hazirla":
			if d.td < 0.45:
				d.hedef = f.normalized()
			d.bakis = d.hedef
			if d.td > 0.75:
				z._durum(d, "kos")
		"kos": _kos(z, d, dt, [620.0, 650.0, 680.0][d.esik], 70.0, 1.2, 2.0)
		"hat":  # Çapraz Ateş: kale topları sırayla önce tek, sonra çift sıraları (son evrede sütunları da) döver
			var v := _vk(z, 1.15)
			var kac := 3 if d.esik == 2 else 2
			if _an(d, dt, 0.3):
				z.Ses_cal("boru", 0)
				var a := arena(z)
				var ilk := int((o.poz.y - a.position.y) / (a.size.y / 5.0)) % 2
				for k in kac:
					var dik := k == 2
					var n := 7 if dik else 5
					var g: float = (a.size.x if dik else a.size.y) / n
					for i in n:
						if i % 2 == (ilk + k) % 2:
							var sol: bool = (i / 2) % 2 == 0
							var p := Vector2(g * (i + 0.5), 0.0 if sol else a.size.y) if dik else Vector2(0.0 if sol else a.size.x, g * (i + 0.5))
							tehlike(z, d, {"bicim": "serit", "poz": a.position + p, "aci": (PI / 2 if sol else -PI / 2) if dik else (0.0 if sol else PI), "uz": a.size.y if dik else a.size.x, "gen": g - 6.0, "vakit": v, "t": -k * v * 0.95, "model": "gulle", "ses": "gulle", "renk": Color("ff9a4a"), "hasar": d.hasar * 1.05, "kal": 0.45})
			if d.td > 0.3 + kac * v * 0.95 + 0.2:
				d.bekle = 0.5
				_yorul(z, d, 1.5)
		"kazan":  # Basınç: önce uzak halka, hemen ardından dibi yanar; sonra soğuyana kadar açık kalır
			var v := _vk(z, 1.3)
			if _an(d, dt, 0.1):
				z.Ses_cal("buhar", 0)
				tehlike(z, d, {"bicim": "halka", "r0": 158.0, "r": 440.0, "vakit": v, "model": "buhar", "ses": "buhar", "renk": Color("ffb27a"), "hasar": d.hasar * 1.25, "kal": 0.55})
				tehlike(z, d, {"r": 196.0, "vakit": _vk(z, 0.95), "t": -v - 0.05, "model": "buhar", "ses": "patla", "renk": Color("ff7a3a"), "hasar": d.hasar * 1.35, "kal": 0.55})
			if d.td > 0.1:
				z.sarsinti = maxf(z.sarsinti, 2.0)
			if d.td > 0.2 + v + _vk(z, 0.95):
				_yorul(z, d, 3.2)

static func _kes(z, d, f: Vector2) -> void:
	z._durum(d, "hazir")
	d.hedef = f.normalized()
	d.isaret = {"tip": "dilim", "r": 2.75, "sure": 0.45}

# ---------- ortak ----------
static func _dev_adim(z, d, dt: float, aralik: float) -> void:
	if fmod(d.td, aralik) < dt:
		z.Ses_cal("dev_adim", -6)

## Hücum: önüne çıkana çarpar, duvara toslarsa sersemler. "duvar", "bitti" ya da "" döner.
static func _kos(z, d, dt: float, hiz: float, r: float, sure: float, sersem: float) -> String:
	z.sarsinti = maxf(z.sarsinti, 3.0)
	if fmod(d.td, 0.24) < dt:
		z.Ses_cal("dev_adim", 0)
	for q in z.oyuncular:
		if q.can > 0.0 and q.poz.distance_to(d.poz) < r and not d.vurdu:
			d.vurdu = true
			z.oyuncu_vur(q, d.hasar * 1.25, d.hedef)
	if z.yurut(d, d.hedef * hiz * dt, 34):
		z.sarsinti = 14.0
		z.Ses_cal("patla", 2)
		z._parca(d.poz + d.hedef * 40.0, 24, z.kirik, 340, 9, 300)
		if d.zirh > 0.0:
			d.zirh = maxf(1.0, d.zirh - d.zirh_tam * 0.4)
		_sersemle(z, d, sersem)
		return "duvar"
	if d.td > sure:
		d.bekle = 0.8
		z._durum(d, "yuru")
		return "bitti"
	return ""
