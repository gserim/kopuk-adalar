extends RefCounted
## Birlikte oyunun denemeleri. Gerçek ağ denemesi ayrı süreçlerle yapılır, hepsini test/coop.sh başlatır:
##   --test modul=test_coop kisim=sunucu kisi=2 bolge=ayaz bolum=1 kahraman=toka seviye=5 hiz=2
##   --test modul=test_coop kisim=istemci kahraman=yelda
## Tek süreçte: kisim=mantik (kurallar), kisim=bozuk (bozuk paketler), kisim=ekran cikti=/klasor (oda ekranı ve göstergeler)
## Ek ayarlar: cik=30 (o saniyede oyundan ayrıl), oldur=30 (süreci öldür), iz=dosya (konum kaydı), adres=127.0.0.1:28460

var t: Node
var a: Dictionary
var z
var bot: Bot
var _iz: FileAccess
var _kotu := 0

class Bot:
	var oto: Node
	var kapali := false
	var _yol := {}
	var _yt := 0.0
	var kaldirma := 0
	var _tuttu := false

	func dusun(z, o, dt: float) -> void:
		if kapali:
			o.girdi.merge({"yon": Vector2.ZERO, "saldir": false, "beceri": false, "ozel": false, "kac": false, "etkiles": false, "tut": false}, true)
			return
		oto.dusun(z, o, dt)
		o.girdi.tut = false
		if o.can <= 0.0 or z.ag == null:
			return
		var en = null
		for q in z.oyuncular:
			if q != o and q.can <= 0.0 and not q.ayrildi and (q.dus_t > 0.0 or z.oda == null) and (en == null or q.poz.distance_to(o.poz) < en.poz.distance_to(o.poz)):
				en = q
		if en != null:
			var l: float = en.poz.distance_to(o.poz)
			if l < 55.0:
				o.girdi.tut = true
				o.girdi.yon = Vector2.ZERO
				o.girdi.kac = false
				if not _tuttu: kaldirma += 1
				_tuttu = true
			else:
				_tuttu = false
				_yt -= dt
				if _yt <= 0.0:
					_yt = 0.2
					_yol = z.akis_hesapla([z.hucre(en.poz)], Rect2i(0, 0, z.u.g, z.u.y))
				var h: Vector2i = z.hucre(o.poz)
				o.girdi.yon = (z.orta(_yol[h]) - o.poz).normalized() if _yol.has(h) and _yol[h] != h else (en.poz - o.poz).normalized()
		elif z.portal != Vector2.INF and z.ortak.get("cikis", 0.0) > 0.0:
			o.girdi.yon = (z.portal - o.poz).limit_length(1.0)

func bekle(sn: float) -> void:
	var s := Time.get_ticks_msec()
	while Time.get_ticks_msec() - s < sn * 1000.0:
		await t.get_tree().process_frame

func calis(tt: Node) -> void:
	t = tt
	a = t.a
	await t.get_tree().process_frame
	if a.has("guc"):
		var sl := Veri.baslangic_silahi(Veri.KAHRAMANLAR[a.kahraman].silah_tipi)
		sl.guc = float(a.guc)
		sl.ad = "Deneme"
		Kayit.silah_ekle(sl)
		Kayit.kusan(a.kahraman, int(sl.id))
	if a.has("gelisim"):
		load("res://test/test_gelisim.gd").new().ayarla(a)
	Kayit.veri.coop.ad = a.get("ad", a.kahraman)
	if a.has("hiz"):  # ağ gerçek zamanda, oyun daha hızlı: adım süresi değişmez
		Engine.physics_ticks_per_second = 60 * int(a.hiz)
		Engine.max_physics_steps_per_frame = 16 * int(a.hiz)
		Engine.time_scale = float(a.hiz)
	match a.get("kisim", "mantik"):
		"sunucu": await _sunucu()
		"istemci": await _istemci()
		"bozuk": await _bozuk()
		"akis": await _akis()
		"ekran": await _ekran()
		_: await _mantik()
	Ag.kapat()

# =================================================== ayrı süreçler ===================================================
func _bot_kur() -> void:
	bot = Bot.new()
	bot.oto = load("res://test/oto_test.gd").new()
	bot.oto.a.cikti = ""

func _zindan(bilgi: Dictionary) -> void:
	z = Ag.ben.zindan(bilgi)
	z.bot = bot
	t.add_child(z)
	Ag.ben.hazirla(z)
	RenderingServer.render_loop_enabled = false

func _sunucu() -> void:
	_bot_kur()
	var g := Ag.al()
	if a.has("port"): g.set_meta("port", int(a.port))
	g.set_meta("tohum", int(a.tohum))
	var h := g.kur()
	if h != "":
		print("KURULAMADI ", h)
		return
	g.sec(a.get("bolge", "ayaz"), int(a.bolum), a.has("zor"))
	g.basla.connect(_zindan)
	var n := int(a.get("kisi", "2"))
	var s := Time.get_ticks_msec()
	while g.oda.kisiler.size() < n or not g.oda.kisiler.all(func(q): return q.hazir):
		await t.get_tree().process_frame
		if Time.get_ticks_msec() - s > 40000:
			print("GELEN YOK")
			return
	g.baslat()
	await _oyna()

func _istemci() -> void:
	_bot_kur()
	var g := Ag.al()
	var hata := [""]
	g.hata.connect(func(m): hata[0] = m)
	g.basla.connect(_zindan)
	var adres: String = a.get("adres", "")
	if adres == "":  # ağda ara
		g.ara()
		for i in 600:
			await t.get_tree().process_frame
			if not g.odalar.is_empty() and i > 20:
				adres = g.odalar.keys()[0]
				print("BULUNDU ", adres, " ", g.odalar[adres])
				break
	if a.has("surum"): ProjectSettings.set_setting("application/config/version", a.surum)
	print("KATIL ", adres, " ", g.katil(adres))
	var s := Time.get_ticks_msec()
	var hazir := false
	while z == null:
		await t.get_tree().process_frame
		if g.oda.kisiler.size() > 0 and not hazir:
			hazir = true
			g.profil_yolla(true)
		if hata[0] != "" or Time.get_ticks_msec() - s > 45000:
			print("HATA ", hata[0])
			return
	await _oyna()
	if hata[0] != "": print("HATA ", hata[0])

func _pencere() -> void:
	if not z.durdu or z.bitti:
		return
	if OtoOda.pencere(bot.oto, z):
		return
	if not z.hud.secenekler.is_empty():
		z.hud._sec(randi() % z.hud.secenekler.size())
		return
	for b in z.hud.find_children("*", "Button", true, false):
		if b.text == "Kuşan" and not b.is_queued_for_deletion():
			b.pressed.emit()
			return
	z.hud._kapat()

func _oyna() -> void:
	var g := Ag.ben
	var rol := "SUNUCU" if g.kip == Ag.SUNUCU else "ISTEMCI"
	if a.has("iz"): _iz = FileAccess.open(a.iz, FileAccess.WRITE)
	var bas := Time.get_ticks_msec()
	var son := bas
	var son_no := -1
	var trafik := []
	var enfazla := [0, 0]
	var top := [0.0, 0.0]
	var dus := 0
	var onceki := 1.0
	var boss_t := 0.0
	var enaz := 1.0
	var foto_t := 4.0
	var sinir := float(a.sinir) * 1000.0
	while not z.bitti:
		await t.get_tree().physics_frame
		if not is_instance_valid(z):
			return
		_pencere()
		var o = z.ben()
		if o.can <= 0.0 and onceki > 0.0: dus += 1
		if z.dusmanlar.any(func(q): return q.boss): boss_t += t.get_physics_process_delta_time()
		onceki = o.can
		enaz = minf(enaz, o.can / o.maxcan)
		var simdi := Time.get_ticks_msec()
		if g.es and simdi - son >= 1000:
			var gi: float = g.es.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA)
			var ge: float = g.es.host.pop_statistic(ENetConnection.HOST_TOTAL_RECEIVED_DATA)
			var kac := maxi(1, g.kisiler.size() - 1)
			var sn := (simdi - son) / 1000.0
			trafik.append([gi / sn / kac / 1024.0, ge / sn / kac / 1024.0])
			son = simdi
		if _iz and g.esit and g.esit.basladi:
			if g.kip == Ag.SUNUCU:
				if g.esit._no != son_no:
					son_no = g.esit._no
					var d := {}
					for q in z.dusmanlar:
						if g.esit._kimlik.has(q.get_instance_id()): d[g.esit._kimlik[q.get_instance_id()]] = [snappedf(q.poz.x, 0.1), snappedf(q.poz.y, 0.1), snappedf(q.can, 0.1), q.durum]
					_iz.store_line(JSON.stringify({"t": z.t, "oda": z.oda.id if z.oda else -1, "o": z.oyuncular.map(func(q): return [snappedf(q.poz.x, 0.1), snappedf(q.poz.y, 0.1), snappedf(q.can, 0.1)]), "d": d}))
			elif Engine.get_physics_frames() % 20 == 0:
				var d := {}
				for n in g.esit._ogeler.get("dusmanlar", {}):
					var q = g.esit._ogeler.dusmanlar[n]
					d[n] = [snappedf(q.poz.x, 0.1), snappedf(q.poz.y, 0.1), snappedf(q.can, 0.1), q.durum]
				_iz.store_line(JSON.stringify({"t": z.t, "tg": z.t - g.esit._gecikme, "ben": z.yerel, "oda": z.oda.id if z.oda else -1, "o": z.oyuncular.map(func(q): return [snappedf(q.poz.x, 0.1), snappedf(q.poz.y, 0.1), snappedf(q.can, 0.1)]), "d": d}))
		if a.cikti != "" and DisplayServer.get_name() != "headless" and z.sure > foto_t:  # arkadaşın gördüğü
			foto_t = z.sure + (3.0 if z.oda else 6.0)
			RenderingServer.force_draw(false)
			t.get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [a.cikti, rol.to_lower(), int(z.sure)])
		if a.has("cik") and z.sure > float(a.cik):
			print("CIKIYOR ", rol, " t=", snappedf(z.sure, 0.1))
			if a.has("menu"):
				z.bitir(false)
				await bekle(0.5)
				break
			Ag.kapat()
			await bekle(0.3)
			return
		if a.has("oldur") and z.sure > float(a.oldur):
			print("OLUYOR ", rol)
			OS.kill(OS.get_process_id())
		if simdi - bas > sinir:
			print("ZAMAN ASIMI ", rol, " oda=", z.oda.tur if z.oda else "-", " oyuncular=", z.oyuncular.map(func(q): return [z.hucre(q.poz), roundi(q.can)]), " kalan=", z.u.odalar.filter(func(r): return not r.temiz).map(func(r): return r.tur))
			break
	for q in trafik:
		for i in 2:
			enfazla[i] = maxf(enfazla[i], q[i])
			top[i] += q[i] / trafik.size()
	var o = z.ben()
	print("SONUC %s ben=%s bolge=%s bolum=%d kisi=%d kazandi=%s koptu=%s sure=%.0f oldurulen=%d seri=%d dusme=%d kaldirma=%d" % [rol, o.id, z.bolge, z.bolum, z.oyuncular.size(), z.bitti and z.ozet.get("kazandi", false), z.ozet.get("koptu", ""), z.sure, z.oldurulen, z.en_seri, dus, bot.kaldirma])
	print("KAZANC %s altin=%d elmas=%d xp=%d seviye=%d canta=%d canavar=%d nimet=%s gorev=%s silah=%.2f hasar=%d yenen=%.1f enaz_can=%.2f boss_sure=%.0f" % [rol, int(Kayit.veri.altin), int(Kayit.veri.elmas), z.xp_toplam, int(Kayit.kahraman(o.id).seviye), Kayit.veri.canta.size(), Kayit.veri.canavar.values().reduce(func(p, q): return p + int(q), 0), str(o.nimet.keys()), str(Kayit.veri.gorevler.map(func(q): return int(q.sayi))), float(o.silah.guc), int(o.ist.hasar), o.ist.alinan / o.maxcan, enaz, boss_t])
	print("AG %s giden_KBsn ort=%.1f enfazla=%.1f gelen ort=%.1f enfazla=%.1f bozuk=%d" % [rol, top[0], enfazla[0], top[1], enfazla[1], g.olcum.bozuk])
	if g.kip == Ag.ISTEMCI and g.esit:
		print("ESIT denetim=%d tutarsiz=%d sapma_ort=%.2f sicrama=%d gecikme=%.0fms" % [g.esit.denetim, g.esit.tutarsiz, g.esit.sapma_top / maxf(1, g.esit.sapma_say), g.esit.sicrama, g.esit._gecikme * 1000.0])
	await bekle(1.5)

# =================================================== tek süreçte kurallar ===================================================
func bak(ad: String, dogru: bool, ek := "") -> void:
	print("%s %s %s" % ["TAMAM" if dogru else "KOTU ", ad, ek if not dogru or ek != "" else ""])
	if not dogru: _kotu += 1

## Ağsız oda: arkadaşlar yalnızca oyuncu olarak durur, girdileri elle verilir.
func _sahte(kahramanlar: Array, bolge := "ayaz", bolum := 1) -> void:
	if z:
		z.queue_free()
		Ag.kapat()
	Kayit.veri.secili = kahramanlar[0]
	var g := Ag.al()
	g.kip = Ag.SUNUCU
	g.kisiler = []
	for i in kahramanlar.size():
		var k := g._kisi(i + 1)
		var p := AgProfil.temizle({"kahraman": kahramanlar[i], "seviye": 5 + i, "ad": "O%d" % i, "hayvan": "comar" if i == 1 else "", "kemer": [{"id": "nar", "adet": 2}, {"id": "", "adet": 0}]})
		k.merge({"profil": p, "uyum": true, "hazir": true, "sira": i, "sahne": i == 0}, true)
		g.kisiler.append(k)
	g._oyun_kur()
	g._basladi = true
	z = g.zindan({"bolge": bolge, "bolum": bolum, "zor": false, "tohum": 7, "oyuncular": g.kisiler.map(func(k): return k.profil)})
	bot = Bot.new()
	bot.oto = load("res://test/oto_test.gd").new()
	bot.kapali = true
	z.bot = bot
	z.process_mode = Node.PROCESS_MODE_DISABLED
	t.add_child(z)
	g.hazirla(z)
	g.set_physics_process(false)

func adim(sn: float, her: Callable = Callable()) -> void:
	for i in int(sn * 60.0):
		for k in Ag.ben.kisiler:
			k.duyum = 0.0
		if her.is_valid(): her.call()
		z._physics_process(1.0 / 60.0)
		for k in Ag.ben.kisiler:
			if not k.giden.is_empty():
				k.get_or_add("gelen", []).append_array(k.giden)
				k.giden.clear()

func gelen(i: int, ad: String) -> Array:
	return Ag.ben.kisiler[i].get("gelen", []).filter(func(q): return q[0] == ad)

func ver(i: int, d: Dictionary) -> void:
	Ag.ben.kisiler[i].g = {"yon": Vector2.ZERO, "nisan": Vector2.RIGHT * 100, "saldir": false, "beceri": false, "ozel": false, "kac": false, "tut": false}.merged(d, true)

func _oda(tur: String):
	for r in z.u.odalar:
		if r.tur == tur: return r
	return null

func _mantik() -> void:
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			var s = load("res://scripts/" + f)
			if s == null or not s.can_instantiate(): bak("yukle " + f, false)
	# kodlayıcı
	var deg := {"a": 1, "b": -70000, "c": 1.5, "d": Vector2(300.5, 20), "e": [true, null, "çorba", Color(1, 0.5, 0, 0.4)], "f": {"g": Vector2.INF, "h": Vector2i(-3, 9)}, "_n": 5, "i": Vector2(-0.6, 0.8)}
	var y: Variant = AgKod.ac(AgKod.Oku.new(AgKod.paketle(1, deg).slice(1)))
	bak("kod gidiş dönüş", y is Dictionary and y.a == 1 and y.b == -70000 and y.c == 1.5 and y.d == Vector2(300.5, 20) and y.e[2] == "çorba" and y.f.g == Vector2.INF and y.f.h == Vector2i(-3, 9) and not y.has("_n"), str(y))
	bak("yerel adres", Ag.yerel_mi("192.168.1.5") and Ag.yerel_mi("10.0.0.2") and Ag.yerel_mi("172.20.1.1") and not Ag.yerel_mi("8.8.8.8") and not Ag.yerel_mi("172.40.0.1") and Ag.yerel_mi("fe80::1"))
	# gelen kahraman bilgisi sınırlanır
	var p := AgProfil.temizle({"kahraman": "toka", "seviye": 5000, "xp": 1e12, "ad": "a\nb\u202Exxxxxxxxxxxxxxxxxxxxx", "silah": {"tip": "cekic", "nadirlik": 3, "guc": 1e9, "ozellikler": ["agir", "agir", "seri", "keskin", "yok"], "efsane": "sekmec"}, "yet": {"kol": 99, "yok": 3}, "kemer": [{"id": "nar", "adet": 99}, {"id": "nar", "adet": 2}], "hayvan": "ejder", "kostum": "yelda_gece"})
	bak("profil sınırı", p.seviye == 99 and p.silah.guc < 25.0 and p.silah.ozellikler.size() == 2 and not p.silah.has("efsane") and p.yet == {"kol": 4} and p.kemer[0].adet == 2 and p.kemer[1].id == "" and p.hayvan == "" and p.kostum == "" and p.ad.length() <= 14 and not "\n" in p.ad, str(p))
	bak("profil çöpü", AgProfil.temizle(5) == {} and AgProfil.temizle({"kahraman": "yok"}) == {} and AgProfil.temizle({"kahraman": "yelda", "silah": {"tip": "cekic"}, "seviye": "x"}).silah.tip == "yay")
	# gölge kayıt: arkadaş oda sahibinin kaydını okumaz ve yazmaz
	Kayit.veri.altin = 100
	Kayit.veri.elmas = 10
	Kayit.veri.kahramanlar.toka.seviye = 9
	_sahte(["toka", "toka", "nefes"])
	var o0 = z.oyuncular[0]
	var o1 = z.oyuncular[1]
	var o2 = z.oyuncular[2]
	bak("oyuncular", z.oyuncular.size() == 3 and o1.seviye == 6 and o2.id == "nefes" and z.hayvanlar.size() == 1 and z.hayvanlar[0].sahip == o1 and o1.kemer[0].adet == 2)
	var gercek := Kayit.veri
	Ag.simde = true
	Ortak.gec(z, o1)
	bak("bağlam arkadaşa geçer", z.ben() == o1 and Kayit.veri != gercek and not Kayit.yazma)
	Ortak.gec(z, o0)
	bak("iç içe oda sahibine döner", z.ben() == o0 and is_same(Kayit.veri, gercek))
	Kayit.veri.elmas += 1
	z.altin += 7
	Ortak.don(z)
	z.altin += 5
	Kayit.veri.elmas = int(Kayit.veri.elmas) + 2
	Ortak.gec(z, o1)
	z.altin += 1
	Ortak.don(z)
	Ortak.don(z)
	Ag.simde = false
	bak("bağlam geri gelir", z.ben() == o0 and is_same(Kayit.veri, gercek) and int(gercek.elmas) == 11 and z.altin == 7 and o1.kese == 6, str([z.altin, o1.kese, gercek.elmas]))
	adim(0.1)
	bak("elmas haberi", gelen(1, "elmas") == [["elmas", 2]], str(gelen(1, "elmas")))
	# xp: aynı kahramanı oynayan arkadaş oda sahibine yazılmaz
	var xp0 := int(Kayit.kahraman("toka").xp)
	z._dusman_koy("buzcuk", o0.poz + Vector2(60, 0))
	var d = z.dusmanlar[0]
	d.can = 0.0
	adim(0.05)
	var xp := Ortak.odul(z, int(Veri.DUSMANLAR.buzcuk.xp))
	bak("xp paylaşımı", int(Kayit.kahraman("toka").xp) == xp0 + xp and gelen(1, "xp") == [["xp", xp]] and gelen(2, "xp") == [["xp", xp]] and z.xp_toplam == xp, str([int(Kayit.kahraman("toka").xp) - xp0, gelen(1, "xp"), z.xp_toplam]))
	z.yerdekiler.clear()
	# altın herkese
	var al0: int = z.altin
	o2.nimet.altin = 2
	z.yerdekiler.append({"tur": "altin", "poz": o1.poz, "hiz": Vector2.ZERO, "deger": 10, "t": 1.0})
	adim(0.05)
	bak("altın herkese", z.altin - al0 in [6, 7] and o1.kese in [12, 13] and o2.kese in [10, 11], str([z.altin - al0, o1.kese, o2.kese]))
	# sandık: herkese kendi silahı
	var cb: int = Kayit.veri.canta.size()
	z.sandiklar.append({"poz": o2.poz + Vector2(20, 0), "buz": 0.0, "acik": 0.0, "acildi": false, "sans": 0})
	Ag.ben.kisiler[2].basili.etkiles = {"t": 0.25, "g": {"yon": Vector2.ZERO, "nisan": Vector2.RIGHT}}
	ver(2, {})
	adim(0.1)
	bak("sandık herkese", Kayit.veri.canta.size() == cb + 1 and gelen(1, "bulundu").size() == 1 and gelen(2, "bulundu").size() == 1 and gelen(2, "bulundu")[0][1].tip == "ney" and gelen(1, "canta").is_empty() and z.hud._tur == "silah", str([Kayit.veri.canta.size() - cb, gelen(1, "bulundu"), z.hud._tur]))
	var gid := int(gelen(2, "bulundu")[0][1].id)
	Ag.ben._istekler.append([Ag.ben.kisiler[2], ["kusan", gid]])
	adim(0.05)
	bak("arkadaş kuşanır", int(o2.silah.id) == gid)
	z.hud._kapat()
	# güç seçimi: herkes kendi gücünü seçer, oyun sürer, seçmeyen takılmaz
	z.nimet_t = 0.01
	adim(0.1)
	bak("güç herkese sunulur", o0.secimler.size() == 1 and gelen(1, "nimet").size() == 1 and gelen(2, "nimet").size() == 1 and z.durdu)
	var t0: float = z.t
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["nimet", "yok"]])
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["nimet", gelen(1, "nimet")[0][1][1]]])
	adim(0.2)
	bak("seçim sırasında oyun sürer", z.t > t0 + 0.15 and o1.secimler.is_empty() and o1.nimet.size() == 1 and o0.korunma > 0.0 and o0.nimet.is_empty())
	z.hud._sec(0)
	adim(0.05)
	bak("oda sahibi seçer", o0.nimet.size() == 1 and o0.secimler.is_empty() and not z.durdu, str(o0.nimet))
	adim(Ortak.SECIM_SURE + 0.2)
	bak("seçmeyene kendiliğinden", o2.secimler.is_empty() and o2.nimet.size() == 2 and gelen(2, "nimet_bitti").size() == 1, str(o2.nimet))
	# düşme ve kaldırma
	o0.poz = z.orta(z.u.merkez(z.u.odalar[0]))
	o1.poz = o0.poz + Vector2(50, 0)
	o2.poz = o0.poz + Vector2(0, 40)
	z.oda = z.u.odalar[0]
	var sakin := func():  # dövüş sürüyor görünsün ama kimse karışmasın
		z.dusmanlar.clear()
		z.dogacak.clear()
		if z.oda: z.oda.dalga = 0
	o1.korunma = 0.0
	o1.kabuk = false
	z.oyuncu_vur(o1, 9999.0, Vector2.RIGHT)
	bak("düşünce oyun bitmez", o1.can == 0.0 and not z.bitti and o1.dusme == 1 and o1.dus_t > 30.0)
	ver(2, {"tut": true})
	adim(1.2, sakin)
	var yari: float = o1.kaldir
	bak("kaldırma ilerler", yari > 0.4 and yari < 0.6, str(yari))
	o2.korunma = 0.0
	z.oyuncu_vur(o2, 5.0, Vector2.RIGHT)
	adim(0.05)
	bak("darbe kaldırmayı böler", o1.kaldir < 0.05, str(o1.kaldir))
	adim(2.9, sakin)
	bak("arkadaş kalkar", o1.can > o1.maxcan * 0.4 and o1.korunma > 1.0, str([o1.can, o1.kaldir]))
	ver(2, {})
	o1.korunma = 0.0
	z.oyuncu_vur(o1, 9999.0, Vector2.RIGHT)
	var sure := Ortak.kaldirma_suresi(o1)
	bak("her düşüş zorlaşır", o1.dusme == 2 and sure > 3.0 and Ortak.koz_suresi(o1) < 30.0)
	o2.beceri_cd = 0.0
	ver(2, {"beceri": true})
	adim(0.05, sakin)
	bak("Nefes düşene yardım eder", o1.kaldir > 0.35, str(o1.kaldir))
	ver(2, {})
	o1.kaldir = 0.0
	z.yerdekiler.append({"tur": "simit", "poz": o1.poz + Vector2(60, 0), "hiz": Vector2.ZERO, "deger": 0, "t": 1.0})
	o0.can = o0.maxcan; o2.can = o2.maxcan; o0.soguk = 0.0; o2.soguk = 0.0
	adim(0.3, sakin)
	bak("simit düşeni besler", o1.kaldir > 0.2, str(o1.kaldir))
	o1.dus_t = 0.05
	ver(2, {"tut": true})
	adim(6.0, sakin)
	bak("közü sönen dövüşte kalkmaz", o1.can == 0.0 and o1.dus_t == 0.0)
	z.oda = null
	z.dusmanlar.clear()
	adim(6.0, sakin)
	bak("dövüş bitince kalkar", o1.can > 0.0)
	# dövüş başlayınca dışarıda kalan içeri alınır
	var r = _oda("savas")
	o1.korunma = 0.0
	z.oyuncu_vur(o1, 9999.0, Vector2.RIGHT)
	o0.poz = z.orta(z.u.merkez(r))
	adim(0.05)
	bak("takım odaya toplanır", z.oda == r and r.rect.has_point(z.hucre(o1.poz)) and r.rect.has_point(z.hucre(o2.poz)) and z._sigar(o2.poz, 12.0) and o1.can == 0.0)
	# hedef dağılımı ve ölçek
	z.hayvanlar.clear()
	adim(0.3)
	bak("canavar sayısı artar", z.dusmanlar.size() + z.dogacak.size() >= roundi(4 * 1.65), str([z.dusmanlar.size(), z.dogacak.size(), r.senaryo, r.dalga]))
	# ayrılma
	Ortak.ayrildi(z, 2)
	bak("ayrılan temizlenir", o2.ayrildi and Ortak.kisi(z) == 2 and not z.bitti)
	o0.korunma = 0.0
	o0.nimet.erase("ruh")
	z.oyuncu_vur(o0, 99999.0, Vector2.RIGHT)
	adim(0.1)
	bak("hepsi düşünce biter", z.bitti and z.ozet.kazandi == false)
	# tüccar: herkes kendi tezgâhından, kendi kesesinden
	_sahte(["toka", "yelda"], "ayaz", 1)
	o0 = z.oyuncular[0]
	o1 = z.oyuncular[1]
	z.tuccarlar.append({"oda": 0, "poz": o1.poz + Vector2(30, 0), "mallar": [], "gezildi": false})
	o1.kese = 500
	Ag.ben.kisiler[1].basili.etkiles = {"t": 0.25, "g": {"yon": Vector2.ZERO, "nisan": Vector2.RIGHT}}
	ver(1, {})
	adim(0.05)
	bak("tüccar arkadaşta açılır", gelen(1, "tuccar").size() == 1 and not z.durdu and o1.tezgah.has(0) and o1.tezgah[0].mallar.size() == 3)
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["al", 0, 0]])
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["al", 0, 77]])
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["al", 9, 0]])
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["al", "x", 0]])
	adim(0.05)
	bak("arkadaş kendi kesesinden alır", o1.kese < 500 and z.altin == 0 and o1.tezgah[0].mallar[0].alindi and o0.nimet.is_empty(), str(o1.kese))
	# lanet
	z.lanetliler.append({"_id": 991, "oda": 0, "poz": o1.poz, "lanet": "agir", "durum": 0, "acik": 0.0, "bakildi": false})
	Ag.ben.esit._kaydet("lanetliler", 991, z.lanetliler[-1])
	Ag.ben.esit._damga["lanetliler"][991] = 0
	Ag.ben._istekler.append([Ag.ben.kisiler[1], ["lanet", 991]])
	adim(0.02)
	bak("lanet arkadaşın isteğiyle", z.lanetler == ["agir"] and gelen(1, "bulundu").size() == 1, str(z.lanetler))
	# çıkış: herkes ışığa
	z.tuccarlar.clear()
	z.portal = o0.poz
	o1.poz = o0.poz + Vector2(0, 170)
	Ag.ben._istekler.clear()
	o0.girdi.etkiles = true
	Ag.simde = true
	z._etkiles(o0)
	Ag.simde = false
	bak("çıkış arkadaşı bekler", z.ortak.cikis > 5.0 and not z.bitti)
	o1.poz = o0.poz + Vector2(0, 60)
	adim(0.1)
	bak("herkes gelince biter", z.bitti and z.ozet.kazandi)
	# kimse adına iş yapılırken betik hatası olsa bile gerçek kayıt geri gelir
	_sahte(["toka", "yelda"])
	gercek = Kayit.veri
	Ortak.gec(z, z.oyuncular[1])
	adim(0.02)
	bak("yarım kalan bağlam düzelir", is_same(Kayit.veri, gercek) and z.yerel == 0)
	print("MANTIK kotu=", _kotu)
	z.queue_free()

# =================================================== gerçek ekranlarla iki süreç ===================================================
## kisim=akis rol=sunucu | rol=istemci: haritadan odaya, iki bölüm, odaya dönüş, oda sahibinin ayrılması. Düğmelere basarak.
func _dugme(kok: Node, ad: String) -> Button:
	for b in kok.find_children("*", "Button", true, false):
		if b.text.strip_edges() == ad and not b.disabled and not b.is_queued_for_deletion(): return b
	return null

func _bas(ana, ad: String, sn := 15.0) -> bool:
	var s := Time.get_ticks_msec()
	while Time.get_ticks_msec() - s < sn * 1000.0:
		var b := _dugme(ana._ekran, ad)
		if b:
			b.pressed.emit()
			await _kare(3)
			return true
		await _kare(2)
	bak("düğme bulundu: " + ad, false)
	return false

func _akis() -> void:
	var sahip: bool = a.rol == "sunucu"
	var ana = load("res://scripts/ana.gd").new()
	ana.set_meta("testten", true)
	t.add_child(ana)
	await _kare(5)
	RenderingServer.render_loop_enabled = false
	await _bas(ana, "Birlikte oyna")
	bak("oda ekranı", ana._ekran.has_signal("basla"))
	_bot_kur()
	if sahip:
		await _bas(ana, "Oda kur")
		bak("oda kuruldu", Ag.ben and Ag.ben.kip == Ag.SUNUCU and Ag.ben.kisiler.size() == 1, ana._ekran._uyari.text)
	else:
		var s0 := Time.get_ticks_msec()
		while Ag.ben.odalar.is_empty() and Time.get_ticks_msec() - s0 < 12000: await _kare(2)
		bak("oda ağda bulundu", not Ag.ben.odalar.is_empty(), str(Ag.ben.odalar))
		await _bas(ana, "Katıl")
	for tur in 2:
		await _bas(ana, "Başla!" if sahip else "Hazırım", 25.0)
		var s := Time.get_ticks_msec()
		while ana._ekran.get("oyuncular") == null and Time.get_ticks_msec() - s < 15000: await _kare(2)
		z = ana._ekran
		if z.get("oyuncular") == null:
			bak("zindan açıldı %d" % tur, false)
			return
		z.bot = bot
		bak("zindan açıldı %d" % tur, z.oyuncular.size() == 2 and z.yerel == (0 if sahip else 1))
		await bekle(4.0 if sahip else 3.0)
		bak("oyun yürüyor %d" % tur, z.t > 1.0 and not z.bitti and not Ag.ben.bekleniyor(), str(z.t))
		if tur == 0:
			if sahip: Ag.ben._bitecek = [true]
			s = Time.get_ticks_msec()
			while not z.bitti and Time.get_ticks_msec() - s < 8000: await _kare(2)
			bak("birlikte bitti", z.bitti and z.ozet.kazandi and Ag.ben.oda.kisiler.size() == 2)
			await _bas(ana, "Odaya dön")
			await _kare(5)
			bak("odaya dönüldü", ana._ekran.has_signal("basla") and Ag.ben.z == null and Ag.ben.oda.kisiler.size() == 2)
		elif sahip:
			z.bitir(false)  # moladan "herkes için bitir"
			await bekle(1.0)
			bak("oda sahibi bitirdi", z.bitti)
			await _bas(ana, "Haritaya dön")
		else:
			s = Time.get_ticks_msec()
			while not z.bitti and Time.get_ticks_msec() - s < 8000: await _kare(2)
			bak("arkadaşta da bitti", z.bitti and z.ozet.has("koptu"), str(z.ozet.get("koptu")))
			await bekle(2.5)
			await _bas(ana, "Odaya dön")
			await _kare(5)
			bak("sahibi giden odadan girişe", ana._ekran.has_signal("basla") and Ag.ben.es == null, ana._ekran._uyari.text)
			await _bas(ana, "Haritaya dön")
	await _kare(5)
	bak("haritada ağ kapalı", ana._ekran.has_signal("birlikte") and Ag.ben == null)
	print("AKIS %s kotu=%d" % [a.rol, _kotu])

# =================================================== bozuk paketler ===================================================
func _bozuk() -> void:
	seed(int(a.get("tohum", "1")))
	var g := Ag.al()
	g.set_meta("port", 28499)
	bak("oda kuruldu", g.kur() == "")
	g.basla.connect(_zindan)
	_bot_kur()
	g.sec("ayaz", 1, false)
	# düzgün bir arkadaş: elle konuşan ham bağlantı
	var ham := ENetMultiplayerPeer.new()
	ham.create_client("127.0.0.1", 28499)
	var yolla := func(q: ENetMultiplayerPeer, b: PackedByteArray, guvenli := true):
		if q.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return
		q.set_target_peer(1)
		q.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if guvenli else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
		q.put_packet(b)
	for i in 30:
		ham.poll()
		await t.get_tree().physics_frame
	yolla.call(ham, AgKod.paketle(Ag.M_SELAM, {"p": Ag.PROTOKOL, "s": Ag.surum(), "i": Ag.icerik(), "k": {"kahraman": "yelda", "seviye": 9, "ad": "Ham"}}))
	for i in 20:
		ham.poll()
		await t.get_tree().physics_frame
	bak("ham arkadaş kabul", g.oda.kisiler.size() == 2)
	# sürüm farkı, dolu oda, oyundaki oda: hepsinde nedeni açık bir ret gelir
	var dene := func(selam: Variant) -> String:
		var c := ENetMultiplayerPeer.new()
		c.create_client("127.0.0.1", 28499)
		var neden := "?"
		for i in 60:
			c.poll()
			ham.poll()
			if i == 15: yolla.call(c, AgKod.paketle(Ag.M_SELAM, selam))
			while c.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and c.get_available_packet_count() > 0:
				var b := c.get_packet()
				if b[0] == Ag.M_RED: neden = AgKod.ac(AgKod.Oku.new(b.slice(1))).n
				elif b[0] == Ag.M_KABUL: neden = "kabul"
			await t.get_tree().physics_frame
		return neden
	var iyi := {"p": Ag.PROTOKOL, "s": Ag.surum(), "i": Ag.icerik(), "k": {"kahraman": "toka"}}
	bak("eski sürüm reddi", await dene.call(iyi.merged({"s": "0.4.0"}, true)) == "surum")
	bak("bozuk kahraman reddi", await dene.call(iyi.merged({"k": {"kahraman": "ejder"}}, true)) == "surum")
	for i in 2: g.kisiler.append(g._kisi(900 + i).merged({"uyum": true, "profil": AgProfil.temizle({"kahraman": "toka"})}, true))
	bak("dolu oda reddi", await dene.call(iyi) == "dolu")
	g.kisiler = g.kisiler.filter(func(q): return q.id < 900 or q.id > 901)
	g.oda.oyunda = true
	bak("oyundaki oda reddi", await dene.call(iyi) == "oyunda")
	g.oda.oyunda = false
	bak("oda değişmedi", g.kisiler.size() == 2, str(g.kisiler.size()))
	yolla.call(ham, AgKod.paketle(Ag.M_PROFIL, {"k": {"kahraman": "yelda", "seviye": 9, "ad": "Ham"}, "h": true}))
	for i in 10:
		ham.poll()
		await t.get_tree().physics_frame
	bak("ham hazır", g.oda.kisiler[1].hazir)
	g.baslat()
	yolla.call(ham, AgKod.paketle(Ag.M_SAHNE, AgEsit.zindan_ozeti(z)))
	# oda sahibinin yolladığı gerçek paketleri topla; canavarlı bir sahne olsun
	for i in 6:
		z._dusman_koy(["buzcuk", "kiragi", "sarkit"][i % 3], z.oyuncular[0].poz + Vector2.from_angle(i) * 150.0)
	var ornekler := []
	for i in 300:
		ham.poll()
		while ham.get_available_packet_count() > 0:
			ornekler.append(ham.get_packet())
		await t.get_tree().physics_frame
	bak("akış geliyor", ornekler.size() > 30, str(ornekler.size()))
	# oyun içindeyken her türden çöp: rastgele baytlar, bozulmuş geçerli paketler, dev sayılar
	var k: Dictionary = g.kisiler[1]
	var gecerli := [AgKod.paketle(Ag.M_ISTEK, ["nimet", "guc"]), AgKod.paketle(Ag.M_ISTEK, ["al", 3, 1]), AgKod.paketle(Ag.M_ISTEK, ["soz", 1, Vector2(INF, 3)]), AgKod.paketle(Ag.M_PROFIL, {"k": AgProfil.benim(), "h": true}), PackedByteArray([Ag.M_GIRDI, 1, 0, 3, 1, 2, 3]), PackedByteArray([Ag.M_BAS, 63, 0, 0, 0, 0, 0, 0, 0])]
	var atilan := 0
	for i in 6000:
		var b := PackedByteArray()
		match randi() % 3:
			0:
				b.resize(randi() % 60)
				for j in b.size(): b[j] = randi() % 256
				if b.size() > 0: b[0] = randi() % 18
			1:
				b = gecerli[randi() % gecerli.size()].duplicate()
				for j in 1 + randi() % 3:
					if b.size() > 1: b[1 + randi() % (b.size() - 1)] = randi() % 256
			2:
				b = gecerli[randi() % gecerli.size()].slice(0, randi() % 12)
		k.jeton = 100.0
		k.bozuk = 0
		if g.kisiler.size() < 2:  # atıldıysa geri al, deneme sürsün
			g.kisiler.append(k)
			z.oyuncular[1].ayrildi = false
			atilan += 1
		if b.size() == 0 or b[0] != Ag.M_HOSCA: g._sunucu_al(k.id, b)
		if i % 100 == 0:
			g.adim(z, 1.0 / 60.0)
			g._istekler.clear()
	Ag.simde = false
	bak("oda sahibi ayakta", is_instance_valid(z) and not z.bitti and z.oyuncular.size() == 2 and z.oyuncular[0].poz.is_finite() and z.oyuncular[1].poz.is_finite(), "bozuk=%d atilan=%d" % [g.olcum.bozuk, atilan])
	if not k in g.kisiler: g.kisiler.append(k)
	# istemci tarafı: bozulmuş gerçek paketler
	var e := AgEsit.new()
	var g2 := Ag.new()
	g2.kip = Ag.ISTEMCI
	g2.sira = 1
	g2.esit = e
	e.ag = g2
	g2.set_meta("profiller", g.get_meta("profiller"))
	var z2 = load("res://scripts/zindan.gd").new()
	z2.ag = g2
	z2.kur("ayaz", 1, 5)
	g2.z = z2
	z2.process_mode = Node.PROCESS_MODE_DISABLED
	t.add_child(z2)
	e.deneme = true
	e.istemci_hazir(z2)
	for tur in 6:
		if tur == 1: bak("bozulmamış akış hatasız", g2.olcum.bozuk == 0 and e.tutarsiz == 0 and e.denetim > 1 and z2.dusmanlar.size() == e._ogeler.get("dusmanlar", {}).size(), "bozuk=%d denetim=%d tutarsiz=%d canavar=%d" % [g2.olcum.bozuk, e.denetim, e.tutarsiz, z2.dusmanlar.size()])
		for b0 in ornekler:
			if b0.is_empty() or not b0[0] in [Ag.M_OLAY, Ag.M_ANLIK, Ag.M_KISI]: continue
			var b: PackedByteArray = b0.duplicate()
			if tur > 0:
				for j in tur:
					b[1 + randi() % (b.size() - 1)] = randi() % 256
				if randi() % 4 == 0: b = b.slice(0, 1 + randi() % b.size())
			var o := AgKod.Oku.new(b)
			o.u8()
			e.al(b, o)
		for i in 10:
			e.istemci_adim(z2, 1.0 / 60.0)
			if not z2.bitti: z2.gor.guncelle(1.0 / 60.0)
	bak("istemci ayakta", is_instance_valid(z2), "bozuk=%d" % g2.olcum.bozuk)
	z2.queue_free()
	g2.free()
	# paket yağdıran atılır
	for i in 1200:
		yolla.call(ham, PackedByteArray([Ag.M_GIRDI, 9, 9]), true)
	for i in 60:
		ham.poll()
		await t.get_tree().physics_frame
	bak("yağdıran atılır", g.kisiler.size() == 1 and z.oyuncular[1].ayrildi, str(g.kisiler.size()))
	# kendini tanıtmayan bağlantı kapanır, yanlış sürüm geri çevrilir
	var h2 := ENetMultiplayerPeer.new()
	h2.create_client("127.0.0.1", 28499)
	for i in 420:
		h2.poll()
		await t.get_tree().physics_frame
	bak("sessiz bağlantı kapanır", h2.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED and g.kisiler.size() == 1)
	print("BOZUK kotu=", _kotu)

# =================================================== görüntü ===================================================
func _kare(n: int) -> void:
	for i in n: await t.get_tree().process_frame

func _foto(ad: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _kare(4)
	t.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.cikti, ad])
	RenderingServer.render_loop_enabled = false

func _ekran() -> void:
	RenderingServer.render_loop_enabled = false
	Kayit.veri.acik = ["toka", "yelda", "nefes"]
	Kayit.veri.acilan = {"ayaz": 5}
	Kayit.veri.coop.ad = "Serim"
	var hangi: String = a.get("hangi", "lobi")
	if hangi == "harita":
		var h = load("res://scripts/harita.gd").new()
		t.add_child(h)
		await _kare(20)
		await _foto("giris")
		h._basla()
		await _kare(120)
		await _foto("harita")
		return
	if hangi == "lobi":
		var l = load("res://scripts/lobi.gd").new()
		t.add_child(l)
		await _kare(10)
		Ag.ben.odalar = {"192.168.1.24:28460": {"ad": "Deniz", "sayi": 2, "bolge": "egrelti", "bolum": 2, "zor": false, "oyunda": false, "uyum": true, "surum": "0.5.1", "an": Time.get_ticks_msec() + 99999}, "192.168.1.31:28460": {"ad": "Ada", "sayi": 1, "bolge": "ayaz", "bolum": 1, "zor": false, "oyunda": false, "uyum": false, "surum": "0.4", "an": Time.get_ticks_msec() + 99999}}
		l._liste_kur()
		await _kare(3)
		await _foto("lobi_giris")
		l._oda_ac()
		var g := Ag.ben
		for q in [["yelda", "Deniz", true, 12], ["nefes", "Uzunisimli Bey", false, 4]]:
			var k := g._kisi(g.kisiler.size() + 1)
			k.merge({"profil": AgProfil.temizle({"kahraman": q[0], "ad": q[1], "seviye": q[3]}), "uyum": true, "hazir": q[2]}, true)
			g.kisiler.append(k)
		g._lobi_yay()
		await _kare(3)
		await _foto("lobi_oda")
		return
	# oyun içi göstergeler: ağsız dört kişilik sahne
	_sahte(["toka", "yelda", "nefes", "susam"])
	z.process_mode = Node.PROCESS_MODE_INHERIT
	z.set_physics_process(false)
	z.oyuncular[1].ad = "Deniz"; z.oyuncular[2].ad = "Ada"; z.oyuncular[3].ad = "Kerem"
	var r = _oda("savas")
	z.oyuncular[0].poz = z.orta(z.u.merkez(r))
	adim(2.4)
	var o = z.oyuncular
	o[0].poz = z.orta(z.u.merkez(r))
	o[1].poz = o[0].poz + Vector2(90, 40)
	o[2].poz = o[0].poz + Vector2(-60, 10)
	o[3].poz = o[0].poz + Vector2(620, -150)
	o[1].can = o[1].maxcan * 0.4
	o[2].korunma = 0.0
	o[2].kabuk = false
	z.oyuncu_vur(o[2], 9999, Vector2.RIGHT)
	o[2].kaldir = 0.55
	Ortak.soyle(z, o[1], 3, o[1].poz)
	for i in 6:
		z._process(1.0 / 60.0)
	z.set_process(true)
	z.hud._duy = {}
	await _kare(4)
	await _foto("takim")
	z.hud._soz_bas = 0.5
	z.hud._soz_yon = Vector2(100, 0)
	await _foto("sozler")
	z.hud._soz_bas = -1.0
	o[2].can = 50.0
	o[0].korunma = 0.0
	z.oyuncu_vur(o[0], 9999, Vector2.RIGHT)
	z.hud._duy = {}
	await _foto("dustum")
