class_name Canavar
## Eğrelti, Kızıltoprak ve Demirkale canavarlarının davranışları. Ayaz'ınkiler zindan.gd, boss'lar boss.gd içinde.
## z: zindan, d: düşman, o: hedef oyuncu, f: hedefe vektör, uz: uzaklık, hz: hız

static func isle(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.tur:
		"cirpan": _cirpan(z, d, o, f, uz, hz, dt)
		"tukuren": _uzakci(z, d, o, f, uz, hz, dt, 210.0, 330.0)
		"nisanci": _uzakci(z, d, o, f, uz, hz, dt, 230.0, 380.0)
		"topcu": _uzakci(z, d, o, f, uz, hz, dt, 220.0, 400.0)
		"akrep": _uzakci(z, d, o, f, uz, hz, dt, 130.0, 260.0)
		"taskafa": z._sarkit(d, o, f, uz, hz, dt)
		"cakilcik": z._buzcuk(d, o, f, uz, hz, dt)
		"cakil": _cakil(z, d, o, f, uz, hz, dt)
		"kazgan": _kazgan(z, d, o, f, uz, hz, dt)
		"muhafiz": _muhafiz(z, d, o, f, uz, hz, dt)
		"koca_boynuz", "yosunsirt", "kum_ana", "civata": Boss.isle(z, d, o, f, uz, hz, dt)
		_: Canavar2.isle(z, d, o, f, uz, hz, dt)

## Yere düşen mermi: önce daire uyarısı, inince hasar. iz: yerde kalan zehirli birikinti süresi.
static func havan(z, bas: Vector2, hedef: Vector2, r: float, sure: float, hasar: float, model: String, renk: Color, iz := 0.0) -> void:
	z.etkiler.append({"tur": "havan", "bas": bas, "poz": hedef, "r": r, "t": 0.0, "sure": sure, "hasar": hasar, "model": model, "renk": renk, "iz": iz})

static func _mermi(z, d, y: Vector2, hiz: float, hasar: float, tur: String, omur := 2.0) -> void:
	z.mermiler.append({"tur": tur, "poz": d.poz + y * (d.r + 4.0), "hiz": y * hiz, "hasar": hasar, "dost": false, "omur": omur})

static func _alan_vur(z, d, r: float, carpan := 1.0) -> void:
	for q in z.oyuncular:
		if q.can > 0.0 and q.poz.distance_to(d.poz) < r + 12.0:
			z.oyuncu_vur(q, d.hasar * carpan, (q.poz - d.poz).normalized())
	Odalar.koz_alan(z, d.poz, r, d.hasar * carpan)

# ---------- Eğrelti ----------
static func _cirpan(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			var y: Vector2 = z._yol(d, o)
			if uz < 260.0:
				y = (y + f.normalized().orthogonal() * sin(d.t * 2.3) * 0.9).normalized()
			z.yurut(d, y * hz * dt, 13)
			if uz < 165.0 and d.bekle <= 0.0 and z.gorur(d.poz, o.poz):
				z._durum(d, "hazir")
				d.hedef = f.normalized()
				d.isaret = {"tip": "serit", "uz": 3.0, "gen": 0.5, "sure": 0.36}
		"hazir":
			if d.td > 0.36:
				z._durum(d, "atil")
		"atil":
			z.yurut(d, d.hedef * 640.0 * dt, 13)
			if uz < 34.0 and not d.vurdu:
				d.vurdu = true
				z.oyuncu_vur(o, d.hasar, d.hedef)
			if d.td > 0.28:
				d.bekle = z.rng.randf_range(0.5, 1.1)
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 0.4:
				z._durum(d, "yuru")

## Uzaktan vuranların ortak yürüyüşü; atış türe göre değişir.
static func _uzakci(z, d, o, f: Vector2, uz: float, hz: float, dt: float, yakin: float, uzak: float) -> void:
	if d.durum == "yuru":
		var y: Vector2 = z._yol(d, o)
		if uz < yakin:
			y = -f.normalized()
		elif uz < uzak and z.gorur(d.poz, o.poz):
			y = f.normalized().orthogonal() * (1.0 if sin(d.t * 0.7) > 0.0 else -1.0) * 0.6
		z.yurut(d, y * hz * dt, 13)
		if d.bekle <= 0.0 and uz < uzak + 110.0 and z.gorur(d.poz, o.poz):
			z._durum(d, "hazir")
			d.hedef = f.normalized()
			if d.tur == "nisanci":
				d.isaret = {"tip": "serit", "uz": 9.0, "gen": 0.13, "sure": 0.3}
	elif d.durum == "hazir":
		if d.tur == "nisanci" and d.td < 0.6:
			d.hedef = f.normalized()
		if d.td < {"tukuren": 0.5, "nisanci": 0.85, "topcu": 0.6, "akrep": 0.5}[d.tur]:
			return
		match d.tur:
			"tukuren":
				z.Ses_cal("tukur", -3)
				havan(z, d.poz, o.poz + o.hiz * 0.35, 64.0, 0.75, d.hasar, "m_tukuruk", Color("b4e34a"), 4.0)
				d.bekle = z.rng.randf_range(2.0, 3.0)
			"nisanci":
				z.Ses_cal("civi", 2)
				_mermi(z, d, d.hedef, 780.0, d.hasar, "bolt", 1.3)
				d.bekle = z.rng.randf_range(1.7, 2.6)
			"topcu":
				z.Ses_cal("gulle", -2)
				havan(z, d.poz, o.poz + o.hiz * 0.4, 82.0, 0.95, d.hasar * 1.15, "m_gulle", Color("ff8a4a"))
				d.itme = -f.normalized() * 180.0
				d.bekle = z.rng.randf_range(2.6, 3.6)
			"akrep":
				z.Ses_cal("tukur", -6)
				for i in 3:
					_mermi(z, d, f.normalized().rotated((i - 1) * 0.24), 340.0, d.hasar, "igneli")
				d.bekle = z.rng.randf_range(1.5, 2.3)
		z._durum(d, "yuru")

# ---------- Kızıltoprak ----------
static func _kazgan(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z._durum(d, "gomulu")
		"gomulu":
			z.yurut(d, z._yol(d, o) * hz * dt, 13)
			if z.rng.randf() < 0.4:
				z._parca(d.poz, 1, Color("c98a5a"), 60, 7, 200)
			if (uz < 42.0 and d.td > 0.7) or d.td > 6.0:
				z._durum(d, "gomulu_hazir")
				d.isaret = {"tip": "disk", "r": 1.0, "sure": 0.45}
		"gomulu_hazir":
			if d.td > 0.5:
				z.Ses_cal("tas_kir", -4)
				z._parca(d.poz, 14, Color("c98a5a"), 260, 8, 420)
				_alan_vur(z, d, 56.0)
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 1.9:
				z._durum(d, "gomulu")

static func _cakil(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	if d.durum == "yuru":
		z.yurut(d, z._yol(d, o) * hz * dt, 16)
		if uz < 98.0:
			z._durum(d, "hazir")
			d.isaret = {"tip": "disk", "r": 1.75, "sure": 0.7}
	elif d.durum == "hazir" and d.td > 0.75:
		z.Ses_cal("dev_adim", 2)
		z.sarsinti = maxf(z.sarsinti, 6.0)
		z._parca(d.poz, 12, Color("c98a5a"), 280, 8, 380)
		z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 112.0, "t": 0.0, "sure": 0.25, "renk": Color("e0a878")})
		_alan_vur(z, d, 106.0)
		z._durum(d, "dinlen")
	elif d.durum == "dinlen" and d.td > 0.95:
		z._durum(d, "yuru")

# ---------- Demirkale ----------
static func _muhafiz(z, d, o, f: Vector2, uz: float, hz: float, dt: float) -> void:
	match d.durum:
		"yuru":
			z.yurut(d, z._yol(d, o) * hz * dt, 15)
			if uz < 74.0 and absf(angle_difference(d.bakis.angle(), f.angle())) < 0.6:
				z._durum(d, "hazir")
				d.hedef = d.bakis
				d.isaret = {"tip": "dilim", "r": 1.45, "sure": 0.4}
		"hazir":
			if d.td > 0.48:
				z.Ses_cal("kilic", -4)
				if uz < 92.0 and absf(angle_difference(d.hedef.angle(), f.angle())) < 1.0:
					z.oyuncu_vur(o, d.hasar, d.hedef)
				d.itme = d.hedef * 170.0
				z._durum(d, "dinlen")
		"dinlen":
			if d.td > 0.95:
				z._durum(d, "yuru")
