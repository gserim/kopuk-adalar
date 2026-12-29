class_name Vurus
## Vuruş hissi: yönlü kıvılcım, kısa duraklama, tepki ve dağılan parçalar. Yalnızca düz veri üretir, çizimi dovus_gorunum.gd yapar.
## agir: üçüncü kombo vuruşu ya da güçlü beceri. hafif: seri atış ve hayvan vuruşu (duraklama ve sarsıntı yapmaz).

const DONMA_ARASI := 0.17  # seri kahramanlar takılmasın diye iki duraklama arasında en az bu kadar oyun süresi geçer

static func isabet(z, d, hasar: float, yon: Vector2, kritik: bool, agir: bool, hafif: bool) -> void:
	var zirhli: bool = d.zirh > 0.0
	d.sars = maxf(d.sars, 0.35 if hafif else (1.0 if agir or kritik else 0.65))
	if yon != Vector2.ZERO:
		d.sars_yon = yon
	var renk: Color = Color("ffe27a") if kritik else (Color("ffb765") if agir and not hafif else z.kirik)
	if zirhli:
		renk = Boss.EVRE[d.tur].zirh if Boss.benim(d) else Color("b9c6de")
	var p: Vector2 = d.poz - yon * d.r * 0.55
	kivilcim(z, p, yon, 2 if hafif else (11 if kritik else (8 if agir else 5)), renk, 300.0 if hafif else (560.0 if kritik or agir else 400.0), d.r)
	if not hafif:
		z.etkiler.append({"tur": "carpma", "poz": p, "yon": yon.angle(), "t": 0.0, "sure": 0.2 if kritik or agir else 0.12, "boy": d.r * 0.012 + (0.62 if kritik else (0.52 if agir else 0.34)), "renk": renk, "kritik": kritik, "y": 0.35 + d.r * 0.012})
		if agir:
			z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": d.r + 46.0, "t": 0.0, "sure": 0.2, "renk": Color("ffd9a0")})
		if agir or z.t - z.son_donma > DONMA_ARASI:
			z.donma = maxf(z.donma, 0.06 if agir else (0.05 if kritik else 0.022))
			z.son_donma = z.t
		z.sarsinti = maxf(z.sarsinti, (5.5 if agir else (4.5 if kritik else 1.6)) * (1.0 if z.ag == null else 0.45))  # birlikte oyunda herkesin vuruşu herkesi sarsmasın
	if zirhli and not hafif:
		z.Ses_cal("kalkan", -9)
	if kritik and not hafif:
		z.Ses_cal("kritik", -2)
	if agir and not hafif:
		z.Ses_cal("agir_vurus", 0)
	else:
		z.Ses_cal("vur", -3.0 - (6.0 if hafif else 0.0))
	z.yazilar.append({"p": d.poz + Vector2(z.rng.randf_range(-12, 12), 0), "y": d.r * 0.035 + 0.45, "m": str(roundi(hasar)) + ("!" if kritik else ""), "t": 0.0,
		"c": Color("ffd34d") if kritik else (Color("9fb4d8") if zirhli else (Color("ffb27a") if agir and not hafif else Color.WHITE)), "b": 29 if kritik else (24 if agir and not hafif else (16 if zirhli else 19))})

## Vuruşun geldiği yönün tersine doğru dar bir yelpaze halinde saçılan parçalar.
static func kivilcim(z, p: Vector2, yon: Vector2, n: int, renk: Color, hiz: float, r := 18.0) -> void:
	if Ag.simde:
		z.ag.esit.kivilcim(p, yon, n, renk, hiz, r)
	for i in n:
		if z.parca.size() > 230:
			return
		var a: float = yon.angle() + z.rng.randf_range(-0.6, 0.6) if yon != Vector2.ZERO else z.rng.randf() * TAU
		var h: float = hiz * z.rng.randf_range(0.45, 1.0)
		var o: float = z.rng.randf_range(0.16, 0.36)
		z.parca.append({"p": p + Vector2(0, 12), "h": Vector2.from_angle(a) * h, "y": 0.25 + r * 0.014, "vy": z.rng.randf_range(0.6, 2.6), "o": o, "o0": o, "c": renk.lightened(z.rng.randf() * 0.4), "b": z.rng.randf_range(3.0, 6.0), "g": 340.0})

## Yenilen canavarın gövdesi parçalara ayrılıp son vuruşun yönüne saçılır.
static func dagit(z, d) -> void:
	var buyuk: bool = d.boss
	if not buyuk and z.etkiler.reduce(func(n, e): return n + int(e.tur == "enkaz"), 0) >= 7:
		return
	z.etkiler.append({"tur": "enkaz", "model": d.tur, "poz": d.poz, "yon": d.sars_yon.angle(), "guc": 1.0 + 0.5 * d.sars, "bakis": d.bakis.angle(), "boy": 1.38 if d.azgin else 1.0, "t": 0.0, "sure": 2.4 if buyuk else 0.85, "boss": buyuk, "tohum": z.rng.randi() % 1000})
	kivilcim(z, d.poz, d.sars_yon, 8, z.kirik, 520.0, d.r)
