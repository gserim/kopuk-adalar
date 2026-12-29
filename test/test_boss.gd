extends RefCounted
## Dört boss'u üç evrede dener: --test modul=test_boss kahraman=toka seviye=12 guc=2.2 [boss=kum_ana] [cikti=/klasor]
## Kahraman ölümsüzdür ve canı biz düşürürüz. Evrenin kendi saldırısı çıkmalı ve zırh kırılmalı; rastgele seçilip denk gelmeyenler "eksik" yazılır.

const BEKLENEN := {
	"ayaz": {"tur": "koca_boynuz", "durum": ["tepin", "hazir", "kos", "yar", "saplandi", "cig", "evre", "sersem"]},
	"egrelti": {"tur": "yosunsirt", "durum": ["hazir", "savur", "spor", "kok", "nefes_al", "nefes", "yorgun", "evre", "sersem"]},
	"kizil": {"tur": "kum_ana", "durum": ["gomulu", "disarida", "girdap", "dikis", "yorgun", "evre", "sersem"]},
	"demirkale": {"tur": "civata", "durum": ["hazir", "top", "hat", "kazan", "don", "yorgun", "evre", "sersem"]},
}
const FOTO := {"yar": [0.7, 1.25], "saplandi": [0.12], "cig": [1.5, 2.0], "kok": [1.3], "nefes_al": [1.1], "nefes": [0.9], "girdap": [1.4, 2.5], "dikis": [0.6, 1.05], "hat": [1.1, 1.62], "kazan": [1.0, 1.6, 2.1], "evre": [0.5, 0.95], "yorgun": [0.6], "sersem": [0.5]}

func calis(t) -> void:
	var gecti := true
	for b in BEKLENEN:
		if t.a.get("boss", b) in [b, BEKLENEN[b].tur]:
			gecti = await _dene(t, b) and gecti
	print("SONUC test_boss gecti=", gecti)

func _dene(t, b: String) -> bool:
	var z = load("res://scripts/zindan.gd").new()
	z.kur(b, int(t.a.bolum), int(t.a.tohum))
	z.bot = t
	t.add_child(z)
	t.z = null
	var goster: bool = t.a.cikti != "" and DisplayServer.get_name() != "headless"
	if goster:  # yalnızca --fixed-fps ile; GPU parçacığı eklenirse kaldır
		RenderingServer.render_loop_enabled = false
	var o = z.oyuncular[0]
	o.maxcan = 99999.0
	o.can = o.maxcan
	var boss_oda = null
	for r in z.u.odalar:
		if r.tur == "boss": boss_oda = r
		else: r.temiz = true
	o.poz = z.orta(z.u.merkez(boss_oda)) + Vector2(0, 170)
	var gor := {}  # evre -> durumlar
	var cekildi := {}
	var d = null
	var sure := 0.0
	var evre_t := 0.0
	var kirildi := 0
	var onceki := ""
	while sure < 150.0:
		await t.get_tree().physics_frame
		sure += 1.0 / 60.0
		o.can = o.maxcan
		o.ozel = 0.0
		var su_an = null
		for q in z.dusmanlar:
			if q.boss: su_an = q
		if su_an == null:
			if d != null: break
			continue
		d = su_an
		evre_t += 1.0 / 60.0
		if not gor.has(d.esik):
			gor[d.esik] = {}
			evre_t = 0.0
		gor[d.esik][d.durum] = true
		if d.durum == "sersem" and onceki != "sersem" and d.zirh_tam > 1.0 and d.zirh <= 0.0: kirildi += 1
		onceki = d.durum
		# canı biz yönetiriz: her evre yaklaşık 30 saniye sürer, zırhı bot kırar
		var taban: float = d.maxcan * [0.67, 0.34, 0.05][d.esik]
		d.can = maxf(d.can, taban)
		if evre_t > 32.0 and not d.durum in z.GIZLI:
			if d.esik < 2: d.can = d.maxcan * Boss.ESIK[d.esik]
			else: z.vur(d, 99999.0, Vector2.RIGHT, 0.0, o)
		if goster and FOTO.has(d.durum):
			for x in FOTO[d.durum]:
				var ad := "%s_%d_%s_%d" % [d.tur, d.esik + 1, d.durum, int(x * 100)]
				if d.td >= x and d.td < x + 0.1 and not cekildi.has(ad):
					cekildi[ad] = true
					await _foto(t, ad)
	var eksik: Array = []
	for s in BEKLENEN[b].durum:
		if not gor.values().any(func(q): return q.has(s)): eksik.append(s)
	var yeni: Array = Boss.EVRE[BEKLENEN[b].tur].yeni
	var tamam: bool = gor.size() == 3 and not eksik.has("evre") and kirildi > 0 and gor[1].has(yeni[0]) and gor[2].has(yeni[1]) and not gor[0].has(yeni[0]) and not gor[1].has(yeni[1])
	for e in gor: print("BOSS ", BEKLENEN[b].tur, " evre ", e + 1, ": ", ", ".join(gor[e].keys()))
	print("BOSS ", BEKLENEN[b].tur, " tamam=", tamam, " eksik=", eksik, " zirh_kirildi=", kirildi, " oldu=", sure < 150.0)
	if goster:
		for i in 24:
			await t.get_tree().physics_frame
			if i == 14: await _foto(t, BEKLENEN[b].tur + "_olum")
	z.queue_free()
	await t.get_tree().physics_frame
	return tamam

func _foto(t, ad: String) -> void:
	await t.get_tree().process_frame
	RenderingServer.force_draw(false)
	t.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [t.a.cikti, ad])
