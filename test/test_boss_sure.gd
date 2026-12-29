extends RefCounted
## Boss süresini ölçer: her bölümün boss'una, seferde o noktaya gelen kahramanın gücüyle doğrudan girer.
## --test modul=test_boss_sure kahraman=yelda [bolge=kizil] [tekrar=2]

const GUC := {"ayaz": [[3, 1.3], [5, 1.6], [8, 1.8]], "egrelti": [[10, 1.9], [11, 2.1], [13, 2.3]], "kizil": [[14, 2.5], [16, 2.6], [18, 2.8]], "demirkale": [[19, 2.8], [21, 2.9], [23, 2.9]]}

func calis(t) -> void:
	for b in GUC:
		if t.a.get("bolge", b) != b:
			continue
		for n in 3:
			for k in int(t.a.get("tekrar", "1")):
				await _dovus(t, b, n + 1, 11 + k * 17 + n * 5)

func _dovus(t, b: String, bolum: int, tohum: int) -> void:
	Kayit.veri.kahramanlar[t.a.kahraman].seviye = GUC[b][bolum - 1][0]
	var sl := Veri.baslangic_silahi(Veri.KAHRAMANLAR[t.a.kahraman].silah_tipi)
	sl.guc = GUC[b][bolum - 1][1]
	Kayit.silah_ekle(sl)
	Kayit.kusan(t.a.kahraman, int(sl.id))
	var z = load("res://scripts/zindan.gd").new()
	z.kur(b, bolum, tohum)
	z.bot = t
	t.add_child(z)
	var o = z.oyuncular[0]
	for r in z.u.odalar:
		if r.tur == "boss": o.poz = z.orta(z.u.merkez(r)) + Vector2(0, 170)
		else: r.temiz = true
		if r.tur == "savas":  # yoldaki odalardan gelecek nimetler
			var havuz := ["guc", "can", "hiz", "seri", "zirh", "beceri", "ozel", "kritik", "emici", "yakan"]
			z.nimet_al(havuz[z.rng.randi() % havuz.size()])
	o.can = o.maxcan
	o.ozel = 60.0
	var sure := 0.0
	var evre: Array = [0.0, 0.0, 0.0]
	var yenen := 0.0
	var neden := {}  # boss hangi durumdayken yenen hasar
	var once: float = o.can
	while sure < 240.0 and not z.bitti:
		await t.get_tree().physics_frame
		sure += 1.0 / 60.0
		if once > o.can:
			var kim := "ada" if once - o.can < 1.0 else "yavru"
			for q in z.dusmanlar:
				if q.boss and once - o.can >= 1.0: kim = q.durum
			neden[kim] = snappedf(float(neden.get(kim, 0.0)) + (once - o.can) / o.maxcan, 0.01)
		yenen += maxf(0.0, once - o.can)
		once = o.can
		var d = null
		for q in z.dusmanlar:
			if q.boss: d = q
		if d: evre[d.esik] += 1.0 / 60.0
		elif evre[0] > 0.0: break
	print("BOSS_SURE %s %s %d sure=%.0f evreler=%s yenen=%.1f %s" % [t.a.kahraman, b, bolum, evre[0] + evre[1] + evre[2], evre.map(func(x): return int(x)), yenen / o.maxcan, "KAYIP" if o.can <= 0.0 else "kazandi"], " ", neden if t.a.has("neden") else "")
	z.queue_free()
	await t.get_tree().physics_frame
