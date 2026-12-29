extends RefCounted
## Mağaza görselleri: oyunun kendi modellerinden arka planlar ve oynanış görüntüleri üretir.
## Başlık yazısını ve son boyları araclar/steam_gorsel.py ekler.
## xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 --resolution 1920x1080 --fixed-fps 60 -- --test modul=test_gorsel cikti=/klasor [kisim=kapak,oyun]

var t

func calis(tt) -> void:
	t = tt
	RenderingServer.render_loop_enabled = false
	Dil.sec(t.a.get("dil", "tr"))
	var k: String = t.a.get("kisim", "kapak,oyun")
	if "kapak" in k: await _kapak()
	if "oyun" in k: await _oyun()
	print("GORSEL bitti")

func _bekle(n: int) -> void:
	for i in n: await t.get_tree().process_frame

# ---------- kapak arka planları ----------
## [ad, genişlik, yükseklik, kamera (KAMP'a göre), bakış, görüş açısı]
const KAPAK := [
	["yatay", 1840, 860, Vector3(-1.05, 1.02, 4.9), Vector3(-1.15, 0.95, 0), 30.0],
	["ana", 2464, 1412, Vector3(-0.75, 1.25, 5.3), Vector3(-0.75, 1.12, 0), 33.0],
	["dikey", 1496, 1792, Vector3(0.1, 1.5, 6.1), Vector3(0.12, 1.6, 0), 40.0],
	["kitaplik", 1200, 1800, Vector3(0.1, 1.5, 6.3), Vector3(0.12, 1.75, 0), 43.0],
	["kucuk", 1386, 522, Vector3(-1.42, 0.92, 3.9), Vector3(-1.42, 0.86, 0), 26.0],
	["genis", 3840, 1240, Vector3(0.0, 1.35, 6.6), Vector3(0.0, 1.05, 0), 24.0],
]
const EKIP := [  # kahraman, yer (KAMP'a göre), dönüş, saldırı evresi (-1 boşta)
	["bakrac", Vector3(-0.42, 0.17, 0.42), 0.25, -1.0], ["toka", Vector3(0.08, 0.17, 0.86), 0.1, -1.0], ["yelda", Vector3(0.62, 0.17, 0.66), -0.2, 0.5],
	["poyraz", Vector3(1.1, 0.17, 0.3), -0.4, -1.0], ["zuhre", Vector3(0.36, 0.17, 0.02), 0.0, -1.0],
]

func _kapak() -> void:
	var v := SubViewport.new()
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	t.add_child(v)
	Kayit.veri.hayvan = "comar"
	Kayit.veri.ayar.yuksek = true
	for b in Veri.BOLGELER: Kayit.veri.acilan[b] = 4
	var h = load("res://scripts/harita.gd").new()
	v.add_child(h)
	await _bekle(30)
	h.set_process(false)
	h._ui.visible = false
	v.msaa_3d = Viewport.MSAA_4X
	h._hahraman.visible = false
	h._hayvan.position = Vector3(-0.72, 0.17, 0.98)
	h._hayvan.rotation.y = 0.5
	var kamp: Node3D = h._adalar.kamp
	for q in EKIP:
		var tip: String = Veri.KAHRAMANLAR[q[0]].silah_tipi
		var f := Figur.yap(q[0], {"tip": tip, "bicim": 1, "nadirlik": 2 if q[0] != "toka" else 3, "id": 1, "guc": 1.0, "ozellikler": []})
		f.position = q[1]
		f.rotation.y = q[2]
		f.scale = Vector3.ONE * 0.9
		kamp.add_child(f)
		f.kahraman_anim({"faz": q[1].x * 3.0, "saldiri": q[3]})
	for q in KAPAK:
		v.size = Vector2i(q[1], q[2])
		h._kam.fov = q[5]
		h._kam.look_at_from_position(h.KAMP + q[3], h.KAMP + q[4])
		RenderingServer.render_loop_enabled = true
		await _bekle(4)
		v.get_texture().get_image().save_png("%s/arka_%s.png" % [t.a.cikti, q[0]])
		RenderingServer.render_loop_enabled = false
	v.queue_free()

# ---------- oynanış görüntüleri ----------
## [ad, ada, bölüm, kahraman, hayvan, boss mu, tohum]. Oyunu bot oynar; kalabalık ve hareketli anlar kaydedilir.
const SAHNE := [
	["1_ayaz", "ayaz", 3, "poyraz", "comar", false, 7], ["2_egrelti", "egrelti", 3, "fitil", "kul", false, 7], ["3_kizil_boss", "kizil", 3, "yelda", "isil", true, 7],
	["4_demirkale", "demirkale", 3, "zuhre", "topuz", false, 7], ["5_ayaz_boss", "ayaz", 3, "toka", "comar", true, 7],
]

func dusun(zz, o, dt: float) -> void:
	t.dusun(zz, o, dt)

func _cek(ad: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _bekle(3)
	t.get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [t.a.cikti, ad], 0.93)
	RenderingServer.render_loop_enabled = false

func _oyun() -> void:
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.veri.hayvanlar = Veri.HAYVANLAR.keys()
	Kayit.veri.elmas = 23
	Kayit.veri.kemer = ["nar", "kor"]
	Kayit.veri.iksirler = {"nar": 2, "kor": 2}
	for b in Veri.BOLGELER: Kayit.veri.acilan[b] = 4
	for tur in Veri.DUSMANLAR: Kayit.veri.canavar[tur] = 9  # günlük bildirimi görüntüye girmesin
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for q in SAHNE:
		if t.a.has("sahne") and not t.a.sahne in q[0]: continue
		Kayit.veri.secili = q[3]
		Kayit.veri.hayvan = q[4]
		Kayit.kahraman(q[3]).seviye = 12
		var sl := Veri.silah_uret(r, Veri.KAHRAMANLAR[q[3]].silah_tipi, 3, 1)
		sl.guc = 1.1
		Kayit.silah_ekle(sl)
		Kayit.kusan(q[3], int(sl.id))
		var z = load("res://scripts/zindan.gd").new()
		z.kur(q[1], q[2], q[6])
		z.bot = self
		seed(21)
		t.add_child(z)
		z.altin = 148
		var bn := ["guc", "seri", "yakan"]
		for n in bn: z.ben().nimet[n] = 1
		if q[5]:
			var bo = z.u.odalar.filter(func(o): return o.tur == "boss")[0]
			for o in z.u.odalar: o.gorundu = o != bo
			z.ben().poz = z.orta(z.u.merkez(bo)) + Vector2(0, 170)
		var adet := 0
		var son := -9.0
		while adet < 4 and z.sure < 150.0 and not z.bitti:
			await t.get_tree().process_frame
			if z.durdu:
				if not OtoOda.pencere(t, z):
					if not z.hud.secenekler.is_empty(): z.hud._sec(0)
					else: z.hud._kapat()
				continue
			z.ben().can = maxf(z.ben().can, z.ben().maxcan * 0.55)
			z.ben().ozel = minf(100.0, z.ben().ozel + 0.12)
			if z.sure - son < 5.0 or not z.hud._duy.is_empty() or z.ben().korunma > 0.0: continue
			var yakin: Array = z.dusmanlar.filter(func(d): return d.poz.distance_to(z.ben().poz) < 330.0 and not d.durum in z.GIZLI)
			var etki: int = z.etkiler.filter(func(e): return not e.tur in ["carpma", "dalga"]).size()
			var iyi: bool = (not yakin.is_empty() and z.etkiler.any(func(e): return e.tur in ["tehlike", "girdap", "nefes"]) and z.sure > 9.0) if q[5] else (yakin.size() >= 4 and etki >= 2)
			if iyi:
				son = z.sure
				await _cek("%s_%d" % [q[0], adet])
				adet += 1
		z.queue_free()
		await _bekle(2)
	if not t.a.has("sahne") or t.a.sahne == "kamp":
		Kayit.veri.secili = "nefes"
		Kayit.veri.hayvan = "kul"
		Kayit.veri.altin = 640
		var k = load("res://scripts/kamp.gd").new()
		t.add_child(k)
		k.poz = Vector2(-0.6, 4.6)
		await _bekle(90)
		await _cek("6_kamp_0")
		k.queue_free()
