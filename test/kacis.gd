class_name TestKacis
## Botun yerdeki uyarılardan kaçışı. Görünmeyen (t < 0) uyarıyı bilmez, insan gibi biraz geç tepki verir.

const TEPKI := 0.28

static func _tehlikeler(z) -> Array:
	var l: Array = z.etkiler.filter(func(e): return (e.tur == "tehlike" and not e.vurdu and e.hasar > 0.0 and e.t > TEPKI and e.vakit - e.t < 1.7) or e.tur == "nefes")
	for d in z.dusmanlar:  # boss'un gövdesine bağlı uyarılar (d.isaret)
		if Boss.benim(d) and d.td > TEPKI * 0.7:
			match d.tur + "/" + d.durum:
				"kum_ana/gomulu_hazir": l.append({"tur": "tehlike", "bicim": "daire", "poz": d.poz, "r": 140.0, "t": d.td, "vakit": Boss.CIKIS[d.esik]})
				"yosunsirt/hazir": l.append({"tur": "tehlike", "bicim": "daire", "poz": d.poz, "r": 192.0, "t": d.td, "vakit": 0.8})
				"civata/hazir": l.append({"tur": "tehlike", "bicim": "dilim", "poz": d.poz, "r": 180.0, "gen": 1.15, "aci": d.hedef.angle(), "t": d.td, "vakit": 0.55})
				"koca_boynuz/kos", "yosunsirt/kos", "civata/kos", "koca_boynuz/hazir", "yosunsirt/hazirla", "civata/hazirla":
					l.append({"tur": "tehlike", "bicim": "serit", "poz": d.poz, "uz": 560.0, "gen": 130.0, "aci": d.hedef.angle(), "t": 0.0, "vakit": z.oyuncular[0].poz.distance_to(d.poz) / 620.0 + (0.0 if d.durum == "kos" else 0.3)})
	return l

## g: botun girdisi; tehlikedeyse yönü ve gerekirse kaçınmayı değiştirir.
static func uygula(z, o, g: Dictionary) -> void:
	var l := _tehlikeler(z)
	if l.is_empty():
		return
	var icinde := l.filter(func(e): return Boss.icinde(e, o.poz, 16.0))
	if icinde.is_empty():
		if g.yon != Vector2.ZERO and l.any(func(e): return Boss.icinde(e, o.poz + g.yon * 44.0, 14.0)):
			g.yon = Vector2.ZERO  # tehlikeye yürüme
			g.kac = false
		return
	var en := Vector2.INF
	for u in [50.0, 90.0, 130.0, 180.0, 240.0, 310.0, 390.0]:
		for i in 16:
			var p: Vector2 = o.poz + Vector2.from_angle(i * TAU / 16.0) * u
			if z._sigar(p, 16.0) and z.gorur(o.poz, p) and not l.any(func(e): return Boss.icinde(e, p, 18.0)):
				if en == Vector2.INF or p.distance_to(o.poz) < en.distance_to(o.poz):
					en = p
		if en != Vector2.INF:
			break
	if en == Vector2.INF:
		return
	g.yon = (en - o.poz).normalized()
	g.saldir = false
	g.kac = false
	for e in icinde:
		var kalan: float = e.vakit - e.t if e.tur == "tehlike" else 0.0
		if kalan < 0.16 or (kalan < 0.5 and en.distance_to(o.poz) > 215.0 * kalan and randf() < 0.3):
			g.kac = true  # yürüyerek yetişemiyor: yuvarlanıp içinden geç
