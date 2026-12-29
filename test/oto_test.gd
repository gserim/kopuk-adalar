extends Node
## Yalnızca geliştirme içindir: oyunu kendi kendine oynatır, ekran görüntüsü alır.
## godot --path . -- --test kahraman=toka bolum=1 tohum=5 cikti=/tmp/x hiz=4

var z
var a := {"kahraman": "toka", "bolum": "1", "tohum": "5", "cikti": "", "ekran": "", "seviye": "1", "sinir": "400"}
var _oda := {}
var _yol := {}
var _yt := 0.0
var _cek := {}
var _son := 0.0
var _bosta := 0.0
var _kare := 0
var _agir := 0.0
var _boss_t := 0.0
var _alinan := [0.0, 0.0]  # yenen toplam hasar (canın katı): odalar, boss
var _onceki := 0.0

func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		if "=" in s:
			a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	Kayit.yazma = false
	Kayit.veri = Kayit._bos()
	Kayit.veri.ses = false
	seed(4)
	Kayit.gorev_tamamla_listesi()
	Kayit.veri.gorevler[0].sayi = Kayit.veri.gorevler[0].hedef if a.ekran != "" else 0
	Ses.uygula()
	Kayit.veri.secili = a.kahraman
	Kayit.veri.hayvan = a.get("hayvan", "")
	Kayit.veri.kahramanlar[a.kahraman].seviye = int(a.seviye)
	if a.has("modul"):  # test/<modul>.gd içindeki calis(self) çağrılır
		await load("res://test/%s.gd" % a.modul).new().calis(self)
		get_tree().quit()
		return
	if a.has("girdi"):
		await _girdi_testi()
		get_tree().quit()
		return
	if a.ekran != "":
		await _ekranlar()
		get_tree().quit()
		return
	if a.has("kayit"):  # sefer: bölümler arasında ilerleme bu dosyada taşınır
		if FileAccess.file_exists(a.kayit):
			Kayit.veri.merge(JSON.parse_string(FileAccess.get_file_as_string(a.kayit)), true)
		Kayit.veri.secili = a.kahraman
		var en := Kayit.silahi(a.kahraman)
		for sl in Kayit.veri.canta:
			if sl.tip == en.tip and float(sl.guc) > float(en.guc):
				en = sl
		Kayit.kusan(a.kahraman, int(en.id))
		if a.has("harca"):
			_harca(a.kahraman)
	if a.has("guc"):  # oyuncunun o aşamada bulmuş olacağı silah
		var sl := Veri.baslangic_silahi(Veri.KAHRAMANLAR[a.kahraman].silah_tipi)
		sl.guc = float(a.guc)
		Kayit.silah_ekle(sl)
		Kayit.kusan(a.kahraman, int(sl.id))
	if a.has("gelisim"):  # kalıcı gelişim: yetenekler, artı, efsane, hayvan seviyesi, iksir
		load("res://test/test_gelisim.gd").new().ayarla(a)
	z = load("res://scripts/zindan.gd").new()
	z.zor_mod = a.has("zor")
	z.kur(a.get("bolge", "ayaz"), int(a.bolum), int(a.tohum))
	z.bot = self
	add_child(z)
	# Yalnızca --fixed-fps ile: çizim döngüsü kapalı, _foto tek kare çizer. GPU parçacığı eklenirse kaldır.
	RenderingServer.render_loop_enabled = false

func _ekranlar() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	Kayit.veri.altin = 240
	var h = load("res://scripts/harita.gd").new()
	add_child(h)
	await _bekle(40)
	_foto("giris")
	h._basla()
	await _bekle(170)
	_foto("harita")
	Kayit.veri.hepsi_acik = true
	h.secili = "demirkale"
	(h._ui.get_meta("yenile") as Callable).call()
	await _bekle(10)
	_foto("harita_acik")
	Arayuz.ayarlar(h._ui)
	await _bekle(6)
	_foto("ayarlar")
	h.queue_free()
	for tip in Veri.SILAH_ADLARI:
		for i in 5:
			Kayit.silah_ekle(Veri.silah_uret(r, tip, 1, 1 if i < 3 else 0))
	var k = load("res://scripts/kahramanlar.gd").new()
	add_child(k)
	Kayit.veri.acik = ["toka", "yelda", "bakrac", "poyraz"]
	Kayit.veri.altin = 1000
	for id in Veri.KAHRAMANLAR:
		k._bakilan = id
		if Kayit.veri.acik.has(id):
			Kayit.veri.secili = id
		k._kur()
		await _bekle(3)
		_foto("kahraman_" + id)
	k.queue_free()
	Kayit.veri.hayvan = "comar"
	Kayit.veri.hayvanlar = ["comar"]
	Kayit.veri.elmas = 34
	var m = load("res://scripts/market.gd").new()
	add_child(m)
	await _bekle(6)
	_foto("market")
	m._ac(1)
	m._kutu.t = 0.85
	await _bekle(20)
	_foto("kutu")

func _bekle(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _foto(ad: String) -> void:
	if a.cikti != "" and DisplayServer.get_name() != "headless":
		if z:
			RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.cikti, ad])

func _physics_process(_dt: float) -> void:
	if z == null:
		return
	if not z.durdu and z.dusmanlar.any(func(d): return d.boss):
		_boss_t += _dt
	var bo = z.oyuncular[0]
	_alinan[int(z.oda != null and z.oda.tur == "boss")] += maxf(0.0, _onceki - bo.can) / bo.maxcan
	_onceki = bo.can
	if a.has("iz") and int(z.sure / 5.0) != int((z.sure - _dt) / 5.0):  # iz=1: takılma ararken durum yazar
		OtoOda.iz(z)
	if z.durdu and not z.bitti:
		if OtoOda.pencere(self, z):
			return
		if not z.hud.secenekler.is_empty():
			if not _cek.has("nimet"):
				_cek["nimet"] = 0
			_cek["nimet"] += 1
			if _cek["nimet"] == 22:
				_foto("nimet")
			if _cek["nimet"] > 24 or a.cikti == "":
				_cek["nimet"] = 100
				z.hud._sec(0)
			return
		_foto("sandik_%d" % Kayit.veri.canta.size())
		var o = z.oyuncular[0]
		for s in Kayit.veri.canta:
			if s.guc > o.silah.guc:
				o.silah = s
		z.hud._kapat()
	if z.bitti or z.sure > float(a.sinir):
		var o = z.oyuncular[0]
		if a.has("kayit"):
			for gi in range(Kayit.veri.gorevler.size() - 1, -1, -1):
				if int(Kayit.veri.gorevler[gi].sayi) >= int(Kayit.veri.gorevler[gi].hedef):
					Kayit.gorev_al(gi)
			var ff := FileAccess.open(a.kayit, FileAccess.WRITE)
			ff.store_string(JSON.stringify(Kayit.veri))
			ff.close()
		print("OLCUM boss_sure=%.0f yenen=%.1f+%.1f toplam_altin=%d elmas=%d silah=%.2f" % [_boss_t, _alinan[0], _alinan[1], int(Kayit.veri.altin), int(Kayit.veri.elmas), float(z.ben().silah.guc)])
		print("SONUC bolge=%s kahraman=%s bolum=%s tohum=%s kazandi=%s sure=%.0f can=%.0f/%.0f oldurulen=%d altin=%d seviye=%d zaman_asimi=%s" % [a.get("bolge", "ayaz"), a.kahraman, a.bolum, a.tohum, o.can > 0 and z.bitti, z.sure, o.can, o.maxcan, z.oldurulen, z.altin, o.seviye, not z.bitti])
		var gz: Array = z.u.odalar.filter(func(r): return r.temiz and not HudOda.gocen(z, r)).map(func(r): return r.tur)
		print("ODA gezilen=%s ek=%s lanet=%s koz=%s tuzak=%s" % [",".join(gz), str(get_meta("oda", {})), str(z.lanetler), "%d/%d" % [z.koz.durum, roundi(100 * z.koz.can / z.koz.maxcan)] if not z.koz.is_empty() else "-", "%d/%.0f" % [z.tuzak_d.durum, z.tuzak_d.t] if not z.tuzak_d.is_empty() else "-"])
		_foto("sonuc")
		if a.cikti != "":
			print("SONUC cizim_cagrisi=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " enfazla=", _agir)
		get_tree().quit()
		z = null

func _process(_dt: float) -> void:
	if z == null or a.cikti == "":
		return
	_kare += 1
	if z.sure - _son > 6.0:
		_son = z.sure
		_foto("oyun_%03d" % int(z.sure))
	if DisplayServer.get_name() != "headless":
		_agir = maxf(_agir, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	for e in z.etkiler:
		if e.tur in ["kalay", "gosteri", "taksim", "fisek", "ors", "yagmur", "dugum", "makara", "kesik", "kuyu", "tutulma"] and not _cek.has(e.tur) and e.t > (0.7 if not e.tur in ["fisek", "ors", "dugum"] else 0.15):
			_cek[e.tur] = true
			_foto("etki_" + e.tur)
	for ad in ["kuleler", "tuzaklar"]:
		if not _cek.has(ad) and z.get(ad).size() > 1:
			_cek[ad] = true
			_foto("etki_" + ad)
	if z.oyuncular[0].kalkan_t > 0.5 and z.oyuncular[0].birikim > 0.0 and not _cek.has("siper"):
		_cek["siper"] = true
		_foto("etki_siper")
	for d in z.dusmanlar:
		if d.boss and not _cek.has(d.durum) and d.td > 0.15:
			_cek[d.durum] = true
			_foto("boss_" + d.durum)

func dusun(zz, o, dt: float) -> void:
	var g: Dictionary = o.girdi
	g.saldir = false; g.beceri = false; g.ozel = false; g.kac = false; g.etkiles = false
	g.yon = Vector2.ZERO
	g.iksir = _bot_iksir(zz, o)
	var en = null
	for d in zz.dusmanlar:
		if d.durum in zz.GIZLI and d.durum != "dogus":
			continue
		if en == null or OtoOda.uzaklik(zz, d, o) < OtoOda.uzaklik(zz, en, o):
			en = d
	var hedef := Vector2.INF
	var yakinci: bool = o.id in ["toka", "bakrac", "poyraz"]
	var menzil: float = Veri.KAHRAMANLAR[o.id].menzil
	if en:
		g.nisan = en.poz - o.poz
		var l: float = g.nisan.length()
		var gor: bool = zz.gorur(o.poz, en.poz)
		g.saldir = l < menzil + en.r and gor
		g.beceri = l < (130.0 if yakinci else 260.0) and gor
		if o.id == "nefes":
			g.beceri = o.can < o.maxcan * 0.7
		elif o.id == "bakrac":
			g.beceri = zz.dusmanlar.any(func(d): return d.durum in ["hazir", "tepin", "kos", "yuvarlan"] and d.poz.distance_to(o.poz) < 160.0)
		g.ozel = l < 280.0
		if l > menzil * 0.8 + en.r or not gor:
			hedef = en.poz
		elif not yakinci and l < 170.0:
			g.yon = (-g.nisan.normalized()).rotated(0.5)
		for d in zz.dusmanlar:
			if (d.durum in ["hazir", "tepin", "kos", "yuvarlan", "gomulu_hazir", "don", "don_hazir", "atil"]) and not (d.boss and d.td < 0.35) and d.poz.distance_to(o.poz) < (230.0 if d.boss else 150.0) and d.td > 0.25 and randf() < 0.12:
				g.yon = (o.poz - d.poz).normalized().rotated(0.9)
				g.kac = true
	elif zz.oda:  # düşman gizliyken de uyarılardan kaçar, serinlemeye gider
		hedef = OtoOda.odada(zz, o)
	else:
		for s in zz.sandiklar:
			if not s.acildi and zz.u.odalar.any(func(r): return r.temiz and r.rect.has_point(zz.hucre(s.poz))):
				hedef = s.poz + Vector2(0, 50)
				if o.poz.distance_to(s.poz) < 80.0:
					g.etkiles = true
				if s.buz > 0.0:
					for m in zz.mangallar:
						if m.yanik <= 0.0 and m.poz.distance_to(s.poz) < 180.0:
							hedef = m.poz + Vector2(0, 50)
							g.nisan = m.poz - o.poz
							g.saldir = o.poz.distance_to(m.poz) < 90.0
		if hedef == Vector2.INF:
			hedef = OtoOda.bosken(zz, o, g)
		if hedef == Vector2.INF:
			var sira: Array = zz.u.odalar.filter(func(r): return not r.temiz and not OtoOda.istemez(zz, r))
			var once := func(r) -> int:  # yan kollara geçerken uğra, boss en son
				return 9999 if r.tur == "boss" else (r.id if r.bag.size() > 1 or r.tur == "savas" or not zz.u.odalar[r.bag[0]].temiz else -1)
			sira.sort_custom(func(p, q): return once.call(p) < once.call(q))
			if not sira.is_empty():
				hedef = zz.orta(zz.u.merkez(sira[0])) + (Vector2(0, 64) if sira[0].tur == "hazine" else Vector2.ZERO)
			elif zz.portal != Vector2.INF:
				hedef = zz.portal
				g.etkiles = o.poz.distance_to(zz.portal) < 60.0
	for e in zz.etkiler:
		if e.tur in ["havan", "birikinti"] and e.poz.distance_to(o.poz) < e.r + 14.0:
			g.yon = (o.poz - e.poz).normalized() if o.poz != e.poz else Vector2.RIGHT
			hedef = Vector2.INF
			if e.tur == "havan" and e.sure - e.t < 0.2 and randf() < 0.25:
				g.kac = true
	if OtoOda.kacin(zz, o, g):
		return
	if o.soguk > 60.0 and not o.isiniyor and randf() < 0.9:
		for m in zz.mangallar:
			if m.poz.distance_to(o.poz) < 420.0 and zz.oda and zz.oda.rect.has_point(zz.hucre(m.poz)):
				hedef = m.poz + Vector2(0, 56)
				if o.poz.distance_to(m.poz) < 90.0:
					g.nisan = m.poz - o.poz
					g.saldir = true
	if hedef != Vector2.INF and hedef.distance_to(o.poz) > 12.0:
		_yt -= dt
		if _yt <= 0.0:
			_yt = 0.2
			_yol = zz.akis_hesapla([zz.hucre(hedef)], Rect2i(0, 0, zz.u.g, zz.u.y))
		var h: Vector2i = zz.hucre(o.poz)
		if _yol.has(h) and _yol[h] != h:
			g.yon = (zz.orta(_yol[h]) - o.poz).normalized()
		else:
			g.yon = (hedef - o.poz).normalized()
	TestKacis.uygula(zz, o, g)

## Canı azalınca birinci gözü, boss gelince ikinci gözü içer.
func _bot_iksir(zz, o) -> int:
	for i in o.kemer.size():
		var k: Dictionary = o.kemer[i]
		if k.id != "" and int(k.adet) > 0 and ((k.id == "nar" and o.can < o.maxcan * 0.45) or (k.id != "nar" and zz.dusmanlar.any(func(d): return d.boss))):
			return i + 1
	return 0

## Haritadan gerçek düğmeyle girip klavye ve fareyle oynanabildiğini dener.
func _girdi_testi() -> void:
	var ana = load("res://scripts/ana.gd").new()
	ana.set_meta("testten", true)
	add_child(ana)
	await _bekle(5)
	ana._ekran._basla()
	for b in ana._ekran._ui.find_children("*", "Button", true, false):
		if b.text.strip_edges() == "1. bölüm":
			b.pressed.emit()
	await _bekle(30)
	var y = ana._ekran
	var o = y.oyuncular[0]
	var p0: Vector2 = o.poz
	_tus(KEY_D, true)
	await _bekle(20)
	_tus(KEY_D, false)
	print("GIRDI yurudu=", o.poz.x - p0.x)
	var hedef: Vector2 = o.poz + Vector2(140, -90)
	for deneme in 3:
		hedef = o.poz + [Vector2(140, -90), Vector2(-220, 60), Vector2(30, 150)][deneme]
		get_viewport().warp_mouse(y.gor.ekran(hedef, 0.35))
		await _bekle(2)
		y.durdu = true
		get_viewport().warp_mouse(y.gor.ekran(hedef, 0.35))
		y.set_process(false)
		await _bekle(3)
		print("GIRDI fare=", get_viewport().get_mouse_position().round(), " beklenen=", y.gor.ekran(hedef, 0.35).round(), " sapma_px=", snappedf(y.gor.fare().distance_to(hedef), 0.1))
		y.set_process(true)
		y.durdu = false
	_fare(MOUSE_BUTTON_LEFT, true)
	await _bekle(6)
	print("GIRDI saldiri=", o.sal >= 0.0)
	_fare(MOUSE_BUTTON_LEFT, false)
	_tus(KEY_SPACE, true)
	await _bekle(3)
	print("GIRDI kacinma=", o.kac_cd > 0.0)
	_tus(KEY_SPACE, false)
	_tus(KEY_ESCAPE, true)
	await _bekle(3)
	print("GIRDI mola=", y.durdu)
	_foto("mola")
	for b in y.hud.find_children("*", "Button", true, false):
		if b.text == "Haritaya dön":
			b.pressed.emit()
	await _bekle(3)
	for b in y.hud.find_children("*", "Button", true, false):
		if b.text == "Haritaya dön" and not b.is_queued_for_deletion():
			b.pressed.emit()
	await _bekle(5)
	Kayit.veri.altin = 850
	Kayit.kahraman_ac("susam")
	print("GIRDI kahraman_ac susam=", Kayit.veri.acik.has("susam"), " kalan=", Kayit.veri.altin, " zuhre_alinabildi=", Kayit.kahraman_ac("zuhre"))
	print("GIRDI egrelti once=", Kayit.bolge_acik("egrelti"))
	Kayit.veri.acilan.ayaz = 4
	print("GIRDI egrelti ayaz_bitince=", Kayit.bolge_acik("egrelti"), " kizil=", Kayit.bolge_acik("kizil"))
	ana.zindan("kizil", 1)
	await _bekle(6)
	print("GIRDI kizil_acildi=", ana._ekran.bolge, " muzik=", Ses._su_an)
	Kayit.veri.acilan.ayaz = 5
	ana.harita()
	await _bekle(3)
	for b in ana._ekran._ui.find_children("*", "Button", true, false):
		if "Tipi" in b.text:
			print("GIRDI sonsuz_dugme=", b.text.strip_edges())
			b.pressed.emit()
	await _bekle(4)
	print("GIRDI sonsuz_bolum=", ana._ekran.bolum)
	Kayit.veri.elmas = 15
	ana.market()
	await _bekle(3)
	for b in ana._ekran.find_children("*", "Button", true, false):
		if b.text == "Al (12 elmas)":
			b.pressed.emit()
	await _bekle(3)
	print("GIRDI market=", Kayit.veri.hayvan, " kalan_elmas=", Kayit.veri.elmas)
	ana.harita()
	await _bekle(3)
	print("GIRDI haritaya_dondu=", ana._ekran.get_script().resource_path)

func _tus(k: int, b: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = b
	Input.parse_input_event(e)

func _fare(k: int, b: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = k
	e.pressed = b
	e.position = Vector2(900, 300)
	Input.parse_input_event(e)

## Sefer testinde kampı gerçek oyuncu gibi kullanır: eski silahları söker, demirciye gider, yetenek öğrenir, hayvan alıp geliştirir, iksir takar.
func _harca(id: String) -> void:
	Kayit.veri.yetenek[id] = load("res://test/test_gelisim.gd").new().agac_doldur(id, int(Kayit.kahraman(id).seviye))
	var s: Dictionary = Kayit.silahi(id)
	for q in Kayit.veri.canta.duplicate():
		if int(q.id) != int(s.id):
			Gelisim.parcala(int(q.id))
	while int(Kayit.veri.altin) > 400 and Gelisim.dov(id, s):
		pass
	if Kayit.veri.hayvan == "" and int(Kayit.veri.elmas) >= 12:
		Kayit.veri.elmas = int(Kayit.veri.elmas) - 12
		Kayit.veri.hayvanlar.append("comar")
		Kayit.veri.hayvan = "comar"
	while Kayit.veri.hayvan != "" and Gelisim.hayvan_gelistir(Kayit.veri.hayvan):
		pass
	for i in 2:
		var ik: String = ["nar", "kor"][i]
		Gelisim.kemere_tak(i, ik)
		while Gelisim.iksir_sayisi(ik) < 2 and int(Kayit.veri.altin) > 150 and Gelisim.iksir_al(ik):
			pass
	print("HARCA arti=%d yetenek=%d hayvan=%d altin=%d elmas=%d" % [Gelisim.arti(Kayit.silahi(id)), Gelisim.harcanan(id, Kayit.veri.yetenek[id]), Gelisim.hayvan_seviyesi("comar"), int(Kayit.veri.altin), int(Kayit.veri.elmas)])
