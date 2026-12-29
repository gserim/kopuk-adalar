extends RefCounted
## Zindan üretiminin ve özel odaların testi: --test modul=test_oda
## Fuzz: her tohumda bütün odalara ulaşılmalı, yol ayrımının iki yanı da boss'a çıkmalı.

const U := preload("res://scripts/zindan_uret.gd")
var hata := 0
var sayi := {}

func calis(t) -> void:
	if t.a.get("kisim", "") == "model":
		await _modeller(t)
		return
	if t.a.get("kisim", "") == "davranis":
		_davranis(t)
		return
	if t.a.get("kisim", "") == "foto":
		await _foto(t)
		return
	var adet := int(t.a.get("adet", "600"))
	var en_oda := 0
	for bolum in [1, 2, 3, 4, 7, 12, 30]:
		for tohum in adet:
			var u := U.new()
			u.uret(tohum * 7 + bolum, bolum)
			_bak(u, tohum * 7 + bolum, bolum)
			en_oda = maxi(en_oda, u.odalar.size())
	print("FUZZ zindan=%d hata=%d en_cok_oda=%d turler=%s" % [adet * 7, hata, en_oda, str(sayi)])

func _yaz(tohum: int, bolum: int, m: String) -> void:
	hata += 1
	if hata < 20:
		print("HATA tohum=%d bolum=%d %s" % [tohum, bolum, m])

func _erisim(u, engel := {}) -> Dictionary:
	var ilk: Vector2i = u.merkez(u.odalar[0])
	var g := {ilk: true}
	var s := [ilk]
	while not s.is_empty():
		var c: Vector2i = s.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			var k: int = u.al(q)
			if not g.has(q) and k != U.BOS and k != U.ENGEL and not engel.has(q):
				g[q] = true
				s.append(q)
	return g

func _bak(u, tohum: int, bolum: int) -> void:
	var tur := {}
	for r in u.odalar:
		tur[r.tur] = int(tur.get(r.tur, 0)) + 1
		sayi[r.tur] = int(sayi.get(r.tur, 0)) + 1
	if tur.get("boss", 0) != 1 or tur.get("bas", 0) != 1:
		_yaz(tohum, bolum, "boss ya da başlangıç sayısı yanlış")
	if tur.get("hazine", 0) != (1 if bolum < 3 else 2):
		_yaz(tohum, bolum, "hazine sayısı %d" % tur.get("hazine", 0))
	if tur.get("araboss", 0) != (0 if bolum == 1 else 1):
		_yaz(tohum, bolum, "ara boss sayısı yanlış")
	for i in u.odalar.size():
		for j in range(i + 1, u.odalar.size()):
			if u.odalar[i].rect.intersects(u.odalar[j].rect):
				_yaz(tohum, bolum, "odalar çakışıyor")
	var ayrim: Array = u.odalar.filter(func(r): return r.es >= 0)
	if ayrim.size() != 2 or ayrim[0].tur == ayrim[1].tur:
		_yaz(tohum, bolum, "yol ayrımı yok ya da iki yanı aynı")
		return
	var g := _erisim(u)
	var hepsi := func(gg: Dictionary, atla: Array) -> void:
		for r in u.odalar:
			if r.id in atla:
				continue
			var m: Vector2i = u.merkez(r)
			if not gg.has(m) and not gg.has(m + Vector2i(0, 1)):
				_yaz(tohum, bolum, "%s odasına ulaşılmıyor" % r.tur)
	var gizli: Array = u.gizli.map(func(q): return q.oda)
	hepsi.call(g, gizli)
	for q in u.gizli:
		if g.has(u.merkez(u.odalar[q.oda])):
			_yaz(tohum, bolum, "gizli oda açık")
		for k in q.duvar:
			if u.al(k) != U.BOS:
				_yaz(tohum, bolum, "çatlak duvar kare değil")
		if not g.has(q.duvar[1] - q.yon):
			_yaz(tohum, bolum, "çatlak duvarın önü kapalı")
	# ayrımın her iki seçimi de boss'a çıkmalı, ikisi birden kapanınca boss'a yol kalmamalı
	var kapat := func(id: int) -> Dictionary:
		var e := {}
		for ko in u.odalar[id].bag:
			for k in u.odalar[ko].kapi[id]:
				e[k] = true
		return e
	var a: Dictionary = kapat.call(ayrim[0].id)
	var b: Dictionary = kapat.call(ayrim[1].id)
	hepsi.call(_erisim(u, a), gizli + [ayrim[0].id])
	hepsi.call(_erisim(u, b), gizli + [ayrim[1].id])
	var ab := a.duplicate()
	ab.merge(b)
	var boss = u.odalar.filter(func(r): return r.tur == "boss")[0]
	if _erisim(u, ab).has(u.merkez(boss)):
		_yaz(tohum, bolum, "ayrım atlanabiliyor")
	if boss.bag.any(func(i): return u.odalar[i].es >= 0):
		_yaz(tohum, bolum, "ayrım boss'tan önce birleşmiyor")
	for r in u.odalar:
		for ko in r.kapi:
			if r.kapi[ko].size() != 3:
				_yaz(tohum, bolum, "kapı üç kare değil")
		if r.tur == "tuzak":
			for q in [Vector2i(-6, -3), Vector2i(6, 3), Vector2i(6, -3), Vector2i(-6, 3)]:
				if not g.has(u.merkez(r) + q):
					_yaz(tohum, bolum, "mühre ulaşılmıyor")
	for s in u.sandik + u.mangal:
		if not [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(d): return g.has(s + d)):
			_yaz(tohum, bolum, "sandık ya da mangal kapalı kalmış")
	for i in u.gizli.size():
		u.ac(i)
	hepsi.call(_erisim(u), [])

## kisim=model: bütün yeni figürler tek karede. kisim=foto: her oda türünü botla oynatıp görüntüler (ada=, tur= süzer).
func _modeller(t) -> void:
	var w := Node3D.new()
	t.add_child(w)
	var we := WorldEnvironment.new()
	we.environment = Portre.ortam(Color("5a6a9a"))
	w.add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-42, -32, 0)
	l.light_energy = 0.8
	l.shadow_enabled = true
	w.add_child(l)
	var kam := Camera3D.new()
	kam.fov = 30
	w.add_child(kam)
	kam.look_at_from_position(Vector3(0, 3.4, 9.6), Vector3(0, 1.0, -0.6))
	var ad := ["kandil", "koruk", "ekici", "asirgan", "serap", "patlangac", "sancaktar", "kancaci", "buzdede", "dikenana", "topac", "kazan", "fokur"]
	for i in ad.size():
		var f := Figur.yap(ad[i])
		f.position = Vector3((i - 3.5) * 1.05, 0, 1.6) if i < 8 else Vector3((i - 10) * 1.75, 0, -1.4)
		w.add_child(f)
		f.rotation.y = 0.3
		var d := {"tur": ad[i], "t": 1.0, "td": 1.0, "durum": "yuru", "ek": {}}
		Figur2.durus(f, d, null, 0.5)
	for i in 4:
		await t.get_tree().process_frame
	t.get_viewport().get_texture().get_image().save_png(t.a.cikti + "/model.png")
	w.queue_free()

func _foto(t) -> void:
	RenderingServer.render_loop_enabled = false
	for bolge in Veri.BOLGELER:
		if t.a.get("ada", bolge) != bolge:
			continue
		for tur in ["ayrim", "tuccar", "lanet", "tuzak", "savunma", "gizli", "araboss", "canavar"]:
			if t.a.get("tur", tur) != tur:
				continue
			Kayit.veri.kahramanlar.toka.seviye = int(t.a.get("seviye", "20"))
			var z = null
			var r = null
			for tohum in range(int(t.a.tohum), int(t.a.tohum) + 60):
				z = load("res://scripts/zindan.gd").new()
				z.kur(bolge, 3, tohum)
				var l: Array = z.u.odalar.filter(func(q): return q.tur == ("savas" if tur in ["ayrim", "canavar"] else tur) and (tur != "ayrim" or z.tabelalar[0].ana == q.id))
				if not l.is_empty():
					r = l[-1]
					break
				z.free()
			t.z = null
			var o = z.oyuncular[0]
			o.maxcan = 9000.0
			o.can = 9000.0
			z.altin = 400
			z.bot = t
			var m: Vector2i = z.u.merkez(r)
			if tur == "gizli":  # duvarın önünden başlar
				var q: Dictionary = z.u.gizli[0]
				z.u.odalar[r.bag[0]].temiz = true
				o.poz = z.orta(q.duvar[1] - q.yon * 3)
			elif tur in ["ayrim", "canavar"]:
				o.poz = z.orta(m + Vector2i(0, 1))
				r.temiz = true
			else:
				o.poz = z.orta(m + Vector2i(0, 2))
			t.add_child(z)
			if tur == "canavar":
				z.oda = r
				r.dalga = 99
				var i := 0
				for ca in Veri.BOLGELER[bolge].havuz2 + Veri.BOLGELER[bolge].havuz2 + [Veri.BOLGELER[bolge].havuz[0], Veri.BOLGELER[bolge].havuz[0]]:
					z._dusman_koy(ca, z.orta(m) + Vector2.from_angle(i * 1.05) * Vector2(290, 170))
					i += 1
				for d in z.dusmanlar:
					d.maxcan *= 6.0
					d.can = d.maxcan * 0.7
			t.z = z
			for k in int(t.a.get("kare", "7")):
				for i in 75 if k else 26:
					await t.get_tree().physics_frame
				RenderingServer.force_draw(false)
				t.get_viewport().get_texture().get_image().save_png("%s/%s_%s_%d.png" % [t.a.cikti, bolge, tur, k])
			t.z = null
			z.queue_free()
			await t.get_tree().physics_frame

# ---------- davranış testleri (kisim=davranis): sahneyi elle ilerletir, oyuncu kıpırdamaz ----------
class Duran:
	func dusun(_z, o, _dt: float) -> void:
		o.girdi.nisan = Vector2.RIGHT

func _kur(t, bolge: String, bolum: int, tur: String, kabul := func(_z): return true):
	for tohum in range(1, 400):
		var z = load("res://scripts/zindan.gd").new()
		z.kur(bolge, bolum, tohum)
		var l: Array = z.u.odalar.filter(func(q): return q.tur == tur)
		if not l.is_empty() and kabul.call(z):
			z.bot = Duran.new()
			z.set_physics_process(false)
			z.set_process(false)
			t.add_child(z)
			z.ben().maxcan = 90000.0
			z.ben().can = 90000.0
			z.ben().poz = z.orta(z.u.merkez(l[0]) + Vector2i(0, 1))
			return z
		z.free()
	return null

func _isle(z, sn: float, her := Callable()) -> void:
	for i in int(sn * 60.0):
		z.donma = 0.0
		if z.durdu:
			return
		z._physics_process(1.0 / 60.0)
		if her.is_valid():
			her.call()

func _bekle(ad: String, dogru: bool, ek := "") -> void:
	print("DAVRANIS %-34s %s %s" % [ad, "tamam" if dogru else "OLMADI", ek])
	if not dogru:
		hata += 1

func _sahne(t, bolge: String, turler: Array):
	var z = _kur(t, bolge, 3, "araboss")
	z.oda = z.u.odalar.filter(func(r): return r.tur == "araboss")[0]
	z.oda.tur = "savas"  # dalga düzeni karışmasın
	z.oda.temiz = true
	z.oda.dalga = 99
	z.ben().poz = z.orta(z.u.merkez(z.oda))
	for i in turler.size():
		z._dusman_koy(turler[i], z.ben().poz + Vector2(150 + 70 * i, 30 * i))
		z.dusmanlar[-1].azgin = false
	return z

func _davranis(t) -> void:
	var z = _sahne(t, "ayaz", ["buzcuk", "kandil"])
	z.dusmanlar[0].can = z.dusmanlar[0].maxcan * 0.3
	_isle(z, 5.0)
	_bekle("kandil arkadaşını iyileştirir", z.dusmanlar[0].can > z.dusmanlar[0].maxcan * 0.5, "%.2f" % (z.dusmanlar[0].can / z.dusmanlar[0].maxcan))
	z.queue_free()
	z = _sahne(t, "ayaz", ["koruk"])
	var p0: Vector2 = z.ben().poz
	_isle(z, 6.0)
	_bekle("körük iter ve üşütür", z.ben().poz.distance_to(p0) > 60.0 and z.ben().soguk > 20.0, "itme=%.0f soguk=%.0f" % [z.ben().poz.distance_to(p0), z.ben().soguk])
	z.queue_free()
	z = _sahne(t, "egrelti", ["ekici"])
	var gor := {"diken": 0, "kac": false, "kopya": 0, "cek": false}
	_isle(z, 9.0, func(): gor.diken = maxi(gor.diken, z.etkiler.filter(func(e): return e.tur == "dikenlik").size()))
	_bekle("ekici dikenlik bırakır", gor.diken > 0 and gor.diken <= 8, "en çok %d" % gor.diken)
	z.queue_free()
	z = _sahne(t, "egrelti", ["asirgan"])
	z.altin = 200
	_isle(z, 5.0, func(): gor.kac = gor.kac or z.dusmanlar.any(func(d): return d.durum == "kac"))
	var kalan: int = z.altin
	var d = z.dusmanlar[0] if not z.dusmanlar.is_empty() else null
	_bekle("aşırgan altın çalıp kaçar", kalan < 200 and gor.kac, "200 -> %d" % kalan)
	if d:
		d.can = 0.0
		_isle(z, 0.1)
		_bekle("yakalanınca altın yere düşer", z.yerdekiler.filter(func(e): return e.tur == "altin").size() >= 5)
	z.queue_free()
	z = _sahne(t, "egrelti", ["asirgan"])
	z.altin = 200
	_isle(z, 16.0)
	_bekle("yakalanmazsa gider", z.dusmanlar.is_empty() and z.oldurulen == 0, "kalan altın %d" % z.altin)
	z.queue_free()
	z = _sahne(t, "kizil", ["serap"])
	_isle(z, 4.0, func(): gor.kopya = maxi(gor.kopya, z.dusmanlar.size()))
	_bekle("serap kopya çıkarır", gor.kopya == 3, "%d" % gor.kopya)
	for e in z.dusmanlar:
		if not e.ek.get("sahte", false):
			e.can = 0.0
	_isle(z, 0.1)
	_bekle("gerçeği ölünce kopyalar dağılır", z.dusmanlar.is_empty() and z.oldurulen == 1, "ölü %d" % z.oldurulen)
	z.queue_free()
	z = _sahne(t, "kizil", ["patlangac", "akrep"])
	var ak = z.dusmanlar[1]
	z.dusmanlar[0].poz = ak.poz + Vector2(40, 0)
	z.dusmanlar[0].can = 0.0
	_isle(z, 1.0)
	_bekle("patlangaç ölünce çevresini vurur", ak.can < ak.maxcan, "akrep %.0f/%.0f" % [ak.can, ak.maxcan])
	z.queue_free()
	z = _sahne(t, "demirkale", ["nisanci", "sancaktar"])
	_isle(z, 0.6)
	var a0: float = Canavar2.hasar_sus(z, z.dusmanlar[0], 100.0)
	z.dusmanlar[1].can = 0.0
	_bekle("sancaktar korur, ölünce biter", a0 == 40.0 and Canavar2.hasar_sus(z, z.dusmanlar[0], 100.0) == 100.0, "%.0f" % a0)
	z.queue_free()
	z = _sahne(t, "demirkale", ["kancaci"])
	z.dusmanlar[0].poz = z.ben().poz + Vector2(330, 0)
	p0 = z.ben().poz
	_isle(z, 5.0, func(): gor.cek = gor.cek or z.dusmanlar[0].durum == "cek")
	_bekle("kancacı kendine çeker", gor.cek and z.ben().poz.distance_to(p0) > 100.0, "%.0f" % z.ben().poz.distance_to(p0))
	z.queue_free()
	for q in [["ayaz", "buzdede"], ["egrelti", "dikenana"], ["kizil", "topac"], ["demirkale", "kazan"]]:
		z = _sahne(t, q[0], [q[1]])
		var hal := {}
		_isle(z, 40.0, func():
			if not z.dusmanlar.is_empty(): hal[z.dusmanlar[0].durum] = true
			if z.sure > 20.0 and not z.dusmanlar.is_empty(): z.dusmanlar[0].can = z.dusmanlar[0].maxcan * 0.4)
		_bekle(q[1] + " bütün saldırılarını yapar", hal.size() >= 5 and hal.has("sersem"), "%s verdiği hasar %.0f" % [",".join(hal.keys()), 90000.0 - z.ben().can])
		z.queue_free()
	# odalar
	z = _kur(t, "ayaz", 2, "savunma")
	_isle(z, 60.0)
	_bekle("savunmada kimse yoksa köz söner", z.koz.durum == 2, "%.0f sn" % z.koz.t)
	z.queue_free()
	z = _kur(t, "ayaz", 2, "savunma")
	z._physics_process(1.0 / 60.0)
	_isle(z, 45.0, func(): z.koz.can = z.koz.maxcan)
	_isle(z, 2.0)
	_bekle("savunma bitince kapı ve sandık açılır", z.koz.durum == 1 and z.oda == null and z.sandiklar.any(func(s): return s.sans == 1))
	z.queue_free()
	z = _kur(t, "kizil", 2, "tuzak")
	_isle(z, 29.0)
	_bekle("tuzakta süre dolunca kapı açılır", z.tuzak_d.durum == 2 and z.oda == null and z.tehlikeler.is_empty(), "vurulma %.0f" % (90000.0 - z.ben().can))
	z.queue_free()
	z = _kur(t, "kizil", 2, "tuzak")
	_isle(z, 1.0)
	for h in z.tuzak_d.muhurler:
		z.ben().poz = h.poz
		_isle(z, 0.2)
	_bekle("dört mühür sandığı açar", z.tuzak_d.durum == 1 and z.oda == null and z.sandiklar.any(func(s): return s.sans == 1))
	z.queue_free()
	z = _kur(t, "egrelti", 2, "tuccar")
	_isle(z, 0.2)
	z.altin = 5000
	z.lanetler.append("agir")
	z.ben().poz = z.tuccarlar[0].poz + Vector2(0, 60)
	Odalar.etkiles(z, z.ben())
	var mal: Array = z.tuccarlar[0].mallar
	_bekle("tüccar üç mal sunar", mal.size() == 3 and z.durdu and mal.any(func(q): return q.tur == "arin"), str(mal.map(func(q): return "%s %d" % [q.ad, q.fiyat])))
	for i in 3:
		HudOda.al(z.hud, z.tuccarlar[0], i)
	z.hud._kapat()
	_bekle("satın alınca altın düşer, lanet silinir", z.altin == 5000 - mal[0].fiyat - mal[1].fiyat - mal[2].fiyat and z.lanetler.is_empty(), "%d" % z.altin)
	_bekle("aynı mal ikinci kez alınmaz", not Odalar.satin_al(z, z.ben(), z.tuccarlar[0], 0))
	z.queue_free()
	for pusu in [false, true]:
		z = _kur(t, "demirkale", 2, "lanet", func(q): return (q.lanetliler[0].lanet == "pusu") == pusu)
		_isle(z, 0.2)
		z.ben().poz = z.lanetliler[0].poz + Vector2(0, 60)
		Odalar.etkiles(z, z.ben())
		_bekle("lanet penceresi bedeli yazar", z.hud.oda_pencere.get("tur", "") == "lanet")
		var say0: int = Kayit.veri.canta.size()
		HudOda.kabul(z.hud, z.lanetliler[0])
		if pusu:
			_bekle("pusu kapıları kapatır", z.oda != null)
			for i in 2:
				_isle(z, 3.0)
				for e in z.dusmanlar: e.can = 0.0
			_isle(z, 1.0)
		_bekle("lanetli sandık ödülü verir" + (" (pusu)" if pusu else ""), Kayit.veri.canta.size() == say0 + 1 and int(Kayit.veri.canta[-1].nadirlik) >= 2 and (pusu or z.lanetler.size() == 1), str(z.lanetler))
		z.queue_free()
	for yan in 2:
		z = _kur(t, "ayaz", 1, "savunma")
		var r = z.u.odalar.filter(func(q): return q.es >= 0)[yan]
		z.ben().poz = z.orta(z.u.merkez(r) + Vector2i(0, 1))
		_isle(z, 0.1)
		_bekle("ayrımda öbür yol göçer (%s)" % r.tur, z.u.odalar[r.es].temiz and z.muhur.size() == 6 and z.kapali.size() >= 6)
		z.queue_free()
	print("DAVRANIS bitti, olmayan=%d" % hata)
