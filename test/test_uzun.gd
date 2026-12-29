extends RefCounted
## Hikâye, başarım, kostüm, zor mod ve rekor denemesi.
## --test modul=test_uzun cikti=/klasor [kisim=mantik,kostum,sahne,ekran,kosul]

var t
var hata := 0

func calis(t_) -> void:
	t = t_
	var k: PackedStringArray = str(t.a.get("kisim", "mantik,kostum,sahne,ekran,kosul")).split(",")
	if k.has("mantik"): await _mantik()
	if DisplayServer.get_name() != "headless":
		if k.has("kostum"): await _kostumler()
		if k.has("sahne"): await _sahne_goruntu()
		if k.has("ekran"): await _ekranlar()
		if k.has("kosul"): await _kosullar()
	print("UZUN hata=", hata)

func bak(ad: String, olur: bool, ek = "") -> void:
	if not olur:
		hata += 1
	print("UZUN %s %s %s" % ["tamam" if olur else "HATA ", ad, ek])

func _sifirla() -> void:
	Kayit.veri = Kayit._bos()
	Kayit.veri.ses = false
	Kayit.gorev_tamamla_listesi()
	Zor.secili = false

func _mantik() -> void:
	_sifirla()
	# veri bütünlüğü
	for id in Veri.KAHRAMANLAR:
		bak("kostum_sayisi " + id, Kostum.kahramanin(id).size() >= 2)
		bak("laf " + id, VeriHikaye.LAF.has(id) and VeriHikaye.SAHNELER.has("sohbet_" + id))
	for id in Kostum.LISTE:
		var q: Dictionary = Kostum.LISTE[id].kaynak
		bak("kostum_kaynagi " + id, q.has("elmas") or (q.has("zor") and Veri.BOLGELER.has(q.zor)) or (q.has("basarim") and Basarim.LISTE[q.basarim].get("kostum", "") == id), Kostum.yol(id))
	for id in Basarim.LISTE:
		var q: Dictionary = Basarim.LISTE[id]
		if q.has("kostum"):
			bak("odul_kostumu " + id, Kostum.LISTE[q.kostum].kaynak.get("basarim", "") == id)
	# kostüm modeli gerçekten değişiyor mu, önbellek karışıyor mu
	for id in Kostum.LISTE:
		var a := Figur.yap(Kostum.LISTE[id].kim, {}, "")
		var b := Figur.yap(Kostum.LISTE[id].kim, {}, id)
		var c := Figur.yap(Kostum.LISTE[id].kim, {}, id)
		var ayni := a.par.keys().all(func(p): return a.par[p].mesh == b.par[p].mesh)
		bak("kostum_agi " + id, not ayni and b.par.bas.mesh == c.par.bas.mesh and a.par.keys() == b.par.keys())
		for f in [a, b, c]: f.free()
	# başarımların hepsi tetiklenebiliyor
	for id in Basarim.LISTE:
		_sifirla()
		bak("basarim_bos " + id, not Basarim.bitti(id) and Basarim.deger(id) < Basarim.hedef(id))
		_tetikle(id)
		bak("basarim " + id, Basarim.bitti(id), "%d/%d" % [Basarim.deger(id), Basarim.hedef(id)])
		var once := [int(Kayit.veri.altin), int(Kayit.veri.elmas), Kayit.veri.kostumler.size()]
		bak("odul " + id, Basarim.odul_al(id) and not Basarim.odul_al(id) and [int(Kayit.veri.altin), int(Kayit.veri.elmas), Kayit.veri.kostumler.size()] != once)
	print("UZUN basarim_sayisi=", Basarim.LISTE.size(), " kostum_sayisi=", Kostum.LISTE.size(), " sahne_sayisi=", VeriHikaye.SAHNELER.size())
	# rekor: daha iyi iniş eskisinin yerine geçer, kötüsü geçmez
	_sifirla()
	var zz := {"bolge": "ayaz", "bolum": 5, "zor_mod": false, "sure": 100.0, "en_seri": 30, "oldurulen": 40}
	var y := Sahte.new(); y.d = zz
	Rekor.isle(y, true, 5000)
	Kayit.veri.derinlik.ayaz = 5
	y.d.bolum = 6; y.d.sure = 140.0
	var s := Rekor.isle(y, true, 4000)
	bak("rekor_derinlik", s[0].yeni and s[0].once == "2. kat" and int(Rekor.ada("ayaz").liste[0].kat) == 3 and Rekor.ada("ayaz").liste.size() == 1, s)
	y.d.sure = 170.0
	Kayit.veri.derinlik.ayaz = 6
	s = Rekor.isle(y, true, 9000)
	bak("rekor_sure", not s[0].yeni and not s[1].yeni and s[3].yeni and float(Rekor.ada("ayaz").liste[0].sure) == 140.0, s)
	# eski kayıt: 0.5.1 biçiminde bir dosya açılır, eksik anahtarlar tamamlanır
	var eski := {"altin": 900.0, "secili": "poyraz", "kahramanlar": {"toka": {"seviye": 12.0, "xp": 3.0, "silah": 0.0}, "poyraz": {"seviye": 20.0, "xp": 0.0, "silah": 0.0}}, "canta": [], "elmas": 30.0, "hayvanlar": ["comar"], "hayvan": "comar", "ilk_boss": {"ayaz_1": true, "ayaz_2": true, "ayaz_3": true, "egrelti_3": true}, "sayac": 0.0, "acilan": {"ayaz": 5.0, "egrelti": 4.0}, "ses": true, "ses_surum": 1.0, "acik": ["toka", "yelda", "poyraz"], "gorevler": [], "derinlik": {"ayaz": 4.0}, "hepsi_acik": false, "ayar": {"muzik": 0.5, "efekt": 0.9, "sarsinti": true, "yuksek": true}}
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	var f := FileAccess.open(Kayit.YOL, FileAccess.WRITE)
	f.store_string(JSON.stringify(eski)); f.close()
	Kayit._ready()
	bak("eski_kayit", int(Kayit.veri.altin) == 900 and Kayit.veri.has("rekor") and Kayit.veri.kahramanlar.size() == 10 and Kayit.veri.hikaye_yeni == ["ayaz_son", "egrelti_son", "katil_poyraz"], Kayit.veri.hikaye_yeni)
	Basarim.denetle()
	bak("eski_kayit_basarim", Basarim.bitti("ayaz") and Basarim.bitti("seviye1") and Basarim.bitti("hayvan1") and not Basarim.bitti("kizil"))
	bak("eski_kayit_sahne", Hikaye.bekleyen(false).is_empty() and Hikaye.bekleyen(true) == ["giris"])
	# yazıp yeniden okuma
	Kayit.yazma = true
	Kostum.ver("poyraz_kartal"); Kostum.giy("poyraz", "poyraz_kartal")
	Rekor.isle(y, true, 9000)
	Kayit.veri.zor_acilan.ayaz = 3
	Kayit.kaydet()
	Kayit.yazma = false
	Kayit._ready()
	bak("yeni_kayit", Kostum.secili("poyraz") == "poyraz_kartal" and Zor.acilan("ayaz") == 3 and Rekor.ada("ayaz").liste.size() == 1 and Basarim.bitti("ayaz"))
	DirAccess.remove_absolute(Kayit.YOL)
	# her sahne baştan sona oynar, atlanır ve zindanı bekletip bırakır
	Hikaye.zorla = true
	for id in VeriHikaye.SAHNELER:
		_sifirla()
		var kap := Sahte2.new()
		t.add_child(kap)
		var h := Hikaye.oynat(kap, id)
		bak("sahne_bekletir " + id, kap.durdu)
		var n := 0
		while is_instance_valid(h) and not h._kapaniyor and n < 200:
			h.ilerle()
			n += 1
			if n % 6 == 0:
				await t._bekle(1)
		for i in 60:
			if not is_instance_valid(h): break
			await t.get_tree().create_timer(0.02).timeout
		bak("sahne " + id, not is_instance_valid(h) and not kap.durdu and Hikaye.gorulen(id) and n >= VeriHikaye.SAHNELER[id].satir.size() * 2 - 1, n)
		for q in VeriHikaye.SAHNELER[id].satir:
			if q[0] != "anlatan" and Hikaye.kimlik(q[0]).id == "":
				bak("konusan " + id, false, q[0])
			if str(q[1]).length() > 230:
				bak("uzun_satir " + id, false, str(q[1]).length())
		kap.queue_free()
	var kap2 := Sahte2.new()
	t.add_child(kap2)
	var h2 := Hikaye.oynat(kap2, "giris")
	h2.kapat()
	await t.get_tree().create_timer(0.5).timeout
	bak("sahne_atla", not is_instance_valid(h2) and not kap2.durdu)
	kap2.queue_free()
	# harita ve zindan sırası
	_sifirla()
	var ana = load("res://scripts/ana.gd").new()
	ana.set_meta("testten", true)
	t.add_child(ana)
	bak("baslikta_sahne_yok", not ana._ekran.has_node("Hikaye"))
	ana.zindan("ayaz", 1)
	bak("ilk_bolum_girisi", ana._ekran.has_node("Hikaye") and ana._ekran.durdu)
	ana._ekran.get_node("Hikaye").kapat()
	await t.get_tree().create_timer(0.5).timeout
	bak("giris_sonrasi", not ana._ekran.durdu and not ana._ekran.has_node("Hikaye"))
	Kayit.veri.ilk_boss["ayaz_3"] = true
	Kayit.veri.acik.append("bakrac")
	ana.harita()
	if ana._ekran.baslikta: ana._ekran._basla()
	for ad in ["Birinci Mektup", "Kazanın Ustası"]:
		bak("harita_sahnesi", ana._ekran.has_node("Hikaye") and ana._ekran.get_node("Hikaye").ad == ad, ad)
		if ana._ekran.has_node("Hikaye"): ana._ekran.get_node("Hikaye").kapat()
		await t.get_tree().create_timer(0.5).timeout
	bak("harita_bitti", not ana._ekran.has_node("Hikaye"))
	# zor mod haritadan açılır, zindana taşınır
	Kayit.veri.ilk_boss["demirkale_3"] = true
	Kayit.veri.hikaye.append("final")
	Zor.secili = true
	ana.zindan("ayaz", 2)
	bak("zor_zindan", ana._ekran.zor_mod and ana._ekran.kosullar == ["kabuk", "koz"] and ana._ekran.zor == Zor.deger("ayaz", 2), ana._ekran.zor)
	Zor.secili = false
	ana.zindan("egrelti", 4)
	bak("sonsuz_zindan", ana._ekran.kosullar.size() == 1, ana._ekran.kosullar)
	ana.queue_free()
	Hikaye.zorla = false
	await t._bekle(2)

class Sahte:
	var d := {}
	func ben(): return {"id": "toka"}
	func _get(p): return d.get(str(p))

class Sahte2 extends Node:
	var durdu := false
	var bot = null

## Başarımı oyundaki yoldan tetikler: sayılanlarda olay, ötekilerde kayıttaki durum.
func _tetikle(id: String) -> void:
	var o: String = Basarim.LISTE[id].olay
	var h := Basarim.hedef(id)
	var v: Dictionary = Kayit.veri
	if not o.begins_with("durum_"):
		Kayit.olay(o, h, true)
		return
	match o:
		"durum_ekip": v.acik = Veri.KAHRAMANLAR.keys().slice(0, h)
		"durum_takim": for i in h: Kayit.olay("bolum:" + Veri.KAHRAMANLAR.keys()[i])
		"durum_seviye": v.kahramanlar.fitil.seviye = h
		"durum_hayvan": v.hayvanlar = Veri.HAYVANLAR.keys().slice(0, h)
		"durum_efsane": v.canta.append({"nadirlik": 3})
		"durum_kostum": for i in h: Kostum.ver(Kostum.LISTE.keys()[i])
		"durum_canavar": for i in h: v.canavar[Veri.DUSMANLAR.keys()[i]] = 0
		"durum_sohbet": for i in h: v.hikaye.append("sohbet_%d" % i)
		"durum_final": v.hikaye.append("final")
		"durum_zor": for b in Veri.BOLGELER: v.zor_acilan[b] = 4 if h > 1 else 2
		"durum_sonsuz": v.derinlik.kizil = 3 + h
		"durum_her_ada": for b in Veri.BOLGELER: v.derinlik[b] = 3 + h
		_: v.ilk_boss["%s_%d" % [o.trim_prefix("durum_"), h]] = true
	Basarim.denetle()

# ---------- görüntüler ----------
func _kostumler() -> void:
	_sifirla()
	var ids := Veri.KAHRAMANLAR.keys()
	for sayfa in 4:  # iki sayfa önden, iki sayfa arkadan
		var kok := ColorRect.new()
		kok.color = Color("3a3f78")
		t.add_child(kok)
		kok.size = Vector2(1280, 720)
		for i in 5:
			var kim: String = ids[(sayfa % 2) * 5 + i]
			var l: Array = [""] + Kostum.kahramanin(kim)
			for j in l.size():
				var p := Portre.yap(kim, Kayit.silahi(kim), Vector2i(340, 340), false, false, l[j])
				kok.add_child(p)
				p.position = Vector2(i * 256, j * 238)
				p.size = Vector2(256, 236)
				if sayfa >= 2: p.fig.rotation.y = PI + 0.5
				var e := Arayuz.etiket(Kostum.LISTE[l[j]].ad if l[j] != "" else Veri.KAHRAMANLAR[kim].ad, 14)
				e.position = p.position + Vector2(8, 4)
				kok.add_child(e)
		await t._bekle(4)
		t._foto("kostum_%d" % sayfa)
		kok.queue_free()

func _sahne_goruntu() -> void:
	_sifirla()
	RenderingServer.render_loop_enabled = false
	Kayit.veri.secili = "poyraz"
	for q in [["giris", 1], ["giris", 5], ["ayaz_son", 5], ["final", 8], ["katil_fitil", 0], ["sohbet_cark", 1]]:
		var kap := Sahte2.new()
		t.add_child(kap)
		var h := Hikaye.oynat(kap, q[0])
		for i in q[1]:
			h.ilerle(); h.ilerle()
		h.harf = 400
		await t._bekle(45)
		await _cek("sahne_%s_%d" % q)
		kap.queue_free()
		await t._bekle(2)
	RenderingServer.render_loop_enabled = true

func _dolu_kayit() -> void:
	_sifirla()
	var v: Dictionary = Kayit.veri
	v.acik = Veri.KAHRAMANLAR.keys()
	v.altin = 1240; v.elmas = 46
	for b in Veri.BOLGELER:
		for n in 3: v.ilk_boss["%s_%d" % [b, n + 1]] = true
		v.acilan[b] = 5
	v.acilan.ayaz = 15
	v.derinlik = {"ayaz": 14, "egrelti": 4}
	v.zor_acilan = {"ayaz": 2}
	v.rekor = {"ayaz": {"liste": [{"kahraman": "zuhre", "kat": 11, "sure": 164.2, "seri": 88, "oldurulen": 71}, {"kahraman": "poyraz", "kat": 9, "sure": 131.0, "seri": 140, "oldurulen": 64}, {"kahraman": "toka", "kat": 9, "sure": 150.5, "seri": 61, "oldurulen": 60}, {"kahraman": "ilmek", "kat": 4, "sure": 98.0, "seri": 212, "oldurulen": 41}], "sure": {"1": 71.0, "2": 95.0, "3": 122.0, "z1": 140.0}, "seri": 212, "hasar": 48210}}
	v.kostumler = ["yelda_gece", "poyraz_kartal", "fitil_bando"]
	v.kostum = {"poyraz": "poyraz_kartal"}
	v.secili = "poyraz"
	for id in ["ayaz_son", "egrelti_son", "kizil_son", "final", "giris", "katil_bakrac", "katil_cark", "katil_fitil", "katil_nefes", "katil_ilmek", "katil_susam", "katil_poyraz", "katil_zuhre", "sohbet_poyraz"]: v.hikaye.append(id)
	v.hikaye_yeni = ["kizil_son"]
	var i := 0
	for c in Veri.DUSMANLAR:
		i += 1
		if i % 5 != 0: v.canavar[c] = i * 13
	Kayit.olay("yen", 420); Kayit.olay("seri", 88, true); Kayit.olay("azgin", 12); Kayit.olay("boss", 9); Kayit.olay("altin", 3100)
	Kayit.olay("bolum:cark", 2); Kayit.olay("bolum:toka", 3)
	Basarim.denetle()
	for id in ["yen1", "seri1", "ayaz"]: Basarim.odul_al(id)
	Bildirim._al()._sira.clear()

func _ekranlar() -> void:
	RenderingServer.render_loop_enabled = false  # yalnız _cek çizer
	_dolu_kayit()
	Hikaye.zorla = true
	var h = load("res://scripts/harita.gd").new()
	t.add_child(h)
	h._basla()
	await t._bekle(3)
	h._gecis = 1.0
	await t._bekle(90)
	await _cek("harita_sonsuz")
	Zor.secili = true
	h._panel_kur()
	await t._bekle(5)
	await _cek("harita_zor_ayaz")
	h.secili = "egrelti"
	h._panel_kur()
	await t._bekle(5)
	await _cek("harita_zor_egrelti")
	Zor.secili = false
	h.queue_free()
	var g = load("res://scripts/gunluk.gd").new()
	t.add_child(g)
	for s in ["hikaye", "canavar", "basarim", "rekor"]:
		g.ac(s)
		await t._bekle(8)
		await _cek("gunluk_" + s)
	g._bakilan = "koca_boynuz"
	g.ac("canavar")
	await t._bekle(8)
	await _cek("gunluk_boss")
	g.queue_free()
	var k = load("res://scripts/kahramanlar.gd").new()
	t.add_child(k)
	await t._bekle(6)
	await _cek("kahramanlar")
	var e := KostumEkrani.ac(k, "fitil", func(): k.kostum_degisti("fitil"))
	await t._bekle(6)
	await _cek("kostum_ekrani")
	e.kapat()
	await t._bekle(3)
	k.queue_free()
	# sonsuz mod sonu: önceki rekorla karşılaştırma ve kahraman lafı
	var z = load("res://scripts/zindan.gd").new()
	z.kur("ayaz", 15, 4)
	z.bot = t
	t.add_child(z)
	await t._bekle(150)
	await _cek("sonsuz_basi")
	z.sure = 141.0; z.en_seri = 164; z.oldurulen = 58; z.altin = 812
	z.ben().ist = {"hasar": 41250.0, "alinan": 612.0, "en_sert": 1284.0, "beceri": 23, "ozel": 7, "kacinma": 31}
	z.bitir(true)
	await t._bekle(30)
	await _cek("sonsuz_sonu")
	bak("sonsuz_rekoru", Rekor.kat("ayaz") == 12 and Rekor.ada("ayaz").liste[0].kahraman == "poyraz")
	z.queue_free()
	Hikaye.zorla = false
	RenderingServer.render_loop_enabled = true

func _cek(ad: String) -> void:
	RenderingServer.render_loop_enabled = true
	await t._bekle(3)
	t._foto(ad)
	RenderingServer.render_loop_enabled = false

## Koşulların görüntüsü: her zor adada bot oynarken birkaç kare.
## --fixed-fps 60 ister: beklerken çizim kapatılır. GPU parçacığı eklenirse kapatmayı kaldır.
func _kosullar() -> void:
	RenderingServer.render_loop_enabled = false
	for b in Veri.BOLGELER:
		_sifirla()
		Kayit.veri.secili = "toka"
		Kayit.veri.kahramanlar.toka.seviye = 26
		var z = load("res://scripts/zindan.gd").new()
		z.zor_mod = true
		z.kur(b, 3, 4)
		z.bot = t
		t.add_child(z)
		var foto := 0
		var bekle := 0.0
		for i in 6000:
			await t._bekle(1)
			if z.durdu and not z.hud.secenekler.is_empty(): z.hud._sec(0)
			elif z.durdu: z.hud._kapat()
			z.oyuncular[0].can = z.oyuncular[0].maxcan
			bekle += 1.0 / 60.0
			if z.oda and z.dusmanlar.size() > 2 and bekle > 4.0 and (b != "kizil" or foto != 1 or z.kosul_d.ruzgar != Vector2.ZERO):
				bekle = 0.0
				foto += 1
				await _cek("kosul_%s_%d" % [b, foto])
				if foto >= 3: break
		if b == "demirkale":
			z.bitir(true)
			await t._bekle(40)
			await _cek("bolum_sonu")
		z.queue_free()
		await t._bekle(2)
	RenderingServer.render_loop_enabled = true
