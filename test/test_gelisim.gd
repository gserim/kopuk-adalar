extends RefCounted
## Kalıcı gelişim ve kamp denemeleri: --test modul=test_gelisim [bolum=veri,yetenek,efsane,hayvan,iksir,kamp,ekran,guc] [cikti=/klasor]
## Her yetenek düğümü ve efsane etkisi, kukla düşmanlı bir odada etkili ve etkisiz iki kez oynatılıp karşılaştırılır.

const DT := 1.0 / 60.0
var t: Node
var gecti := 0
var kaldi := 0
var gorulen: Array = []

func dogrula(ad: String, kosul: bool, ek := "") -> void:
	if kosul:
		gecti += 1
	else:
		kaldi += 1
	print("%s %s %s" % ["  tamam" if kosul else "HATA   ", ad, ek])

func calis(t_: Node) -> void:
	t = t_
	var sec: PackedStringArray = (t.a.get("kisim", "veri,yetenek,efsane,hayvan,iksir,kayit,kamp,ekran") as String).split(",")
	for ad in sec:
		print("== ", ad)
		await call("_" + ad)
	print("GELISIM gecti=%d kaldi=%d" % [gecti, kaldi])

func _temiz() -> void:
	Kayit.veri = Kayit._bos()
	Kayit.veri.ses = false
	Kayit.gorev_tamamla_listesi()

# ================= kukla odası =================
## ay: {yet, efsane, hayvan, sev, iksir, seviye, dizi: kuklaların yerleri, can: kukla canı}
func sahne(id: String, ay := {}) -> Dictionary:
	_temiz()
	seed(11)
	Kayit.veri.secili = id
	Kayit.veri.kahramanlar[id].seviye = int(ay.get("seviye", 12))
	Kayit.veri.yetenek[id] = ay.get("yet", {})
	Kayit.veri.hayvan = ay.get("hayvan", "")
	if ay.has("sev"):
		Kayit.veri.hayvan_sev[ay.hayvan] = ay.sev
	var s := Veri.baslangic_silahi(Veri.KAHRAMANLAR[id].silah_tipi)
	if ay.has("efsane"):
		s.nadirlik = 3
		s.efsane = ay.efsane
	s.ozellikler = ay.get("ozellik", [])
	s.guc = float(ay.get("guc", 1.0))
	Kayit.silah_ekle(s)
	Kayit.kusan(id, int(s.id))
	for q in ay.get("iksir", {}):
		Kayit.veri.iksirler[q] = ay.iksir[q]
	if ay.has("kemer"):
		Kayit.veri.kemer = ay.kemer
	var z = load("res://scripts/zindan.gd").new()
	z.kur("ayaz", 1, 5)
	z.bot = self
	t.add_child(z)
	z.set_physics_process(false)
	z.set_process(false)
	var oda = z.u.odalar.filter(func(r): return r.tur == "boss")[0]
	for r in z.u.odalar:
		r.temiz = true
	for yy in range(oda.rect.position.y + 1, oda.rect.end.y - 1):
		for xx in range(oda.rect.position.x + 1, oda.rect.end.x - 1):
			z.u.koy(Vector2i(xx, yy), ZindanUret.ZEMIN)
	z.mangallar.clear()
	z.sandiklar.clear()
	var o = z.oyuncular[0]
	o.poz = z.orta(z.u.merkez(oda)) - Vector2(100, 0)
	o.soguk = 0.0
	if not z.hayvanlar.is_empty():
		z.hayvanlar[0].poz = o.poz
	for p in ay.get("dizi", [Vector2(62, 0), Vector2(120, 45), Vector2(120, -45), Vector2(190, 0), Vector2(230, 70)]):
		z._dusman_koy("buzcuk", o.poz + p)
		var d = z.dusmanlar.back()
		d.maxcan = float(ay.get("can", 1e6))
		d.can = d.maxcan
		d.durum = "kukla"
	z.donma = 0.0
	gorulen = []
	return {"yer": o.poz, "z": z, "o": o, "olc": {"sersem": 0.0, "usu": 0.0, "yan": 0.0, "mermi": 0, "encan": 0.0, "kabuk": 0, "delen": 0, "cekti": 0.0, "ozel": 0.0, "kac": 0}, "girdi": {}}

func dusun(_z, _o, _dt: float) -> void:  # zindan.bot arayüzü; girdiyi oyna() verir
	pass

func _yeni(e) -> bool:
	for q in gorulen:
		if is_same(q, e):
			return false
	gorulen.append(e)
	return true

## Verilen girdiyle sn kadar oynatır ve ölçümleri biriktirir.
func oyna(s: Dictionary, sn: float, girdi := {}) -> Dictionary:
	var z = s.z
	var o = s.o
	var olc: Dictionary = s.olc
	var ilk_yer := {}
	for d in z.dusmanlar:
		ilk_yer[d] = d.poz
	for i in int(sn / DT):
		var g: Dictionary = o.girdi
		for ad in ["saldir", "beceri", "ozel", "kac", "etkiles"]:
			g[ad] = girdi.get(ad, false)
		g.yon = girdi.get("yon", Vector2.ZERO)
		g.nisan = girdi.get("nisan", Vector2(120, 0))
		z.donma = 0.0
		z.durdu = false
		var c0: float = o.can
		z._physics_process(DT)
		if girdi.has("yalniz_hasar"):  # denge ölçümü: kukla her karede dolar, etki sayılmaz
			o.poz = s.yer
			for d in z.dusmanlar:
				olc.hasar = float(olc.get("hasar", 0.0)) + 1e6 - d.can
				d.can = 1e6
				d.poz = ilk_yer[d]
				d.itme = Vector2.ZERO
				d.sersem = 0.0
				d.durum = "kukla"
			continue
		if i % 6 == 0:
			z.gor.guncelle(DT)
		olc.encan = maxf(olc.encan, o.can - c0)
		olc.kabuk = maxi(olc.kabuk, int(o.kabuk))
		olc.ozel = maxf(olc.ozel, o.ozel)
		for d in z.dusmanlar:
			olc.sersem = maxf(olc.sersem, d.sersem)
			olc.usu = maxf(olc.usu, d.usu)
			olc.yan = maxf(olc.yan, d.yan)
			if not girdi.get("sersemkal", false):
				d.sersem = 0.0
			if not d.durum in ["dogus"]:
				d.durum = "kukla"
			if not girdi.get("serbest", false) and ilk_yer.has(d):  # itilen kukla yerine döner
				d.poz = ilk_yer[d]
				d.itme = Vector2.ZERO
			if ilk_yer.has(d):
				olc.cekti = maxf(olc.cekti, ilk_yer[d].distance_to(o.poz) - d.poz.distance_to(o.poz))
		for m in z.mermiler:
			if m.dost and _yeni(m):
				olc.mermi += 1
				if m.get("tur", "ok") == "yildiz" or m.has("model") or m.get("tur", "") == "simit" or m.get("tur", "") == "igne":
					olc["m_" + m.get("model", m.tur)] = int(olc.get("m_" + m.get("model", m.tur), 0)) + 1
				if m.get("delici", false):
					olc.delen += 1
		for e in z.etkiler:
			if _yeni(e):
				olc["e_" + e.tur] = int(olc.get("e_" + e.tur, 0)) + 1
		for e in z.yerdekiler:
			if e.tur == "simit" and _yeni(e):
				olc["y_simit"] = int(olc.get("y_simit", 0)) + 1
	olc.can = o.can
	if girdi.has("yalniz_hasar"):
		return olc
	olc.hasar = 0.0
	for d in z.dusmanlar:
		olc.hasar += d.maxcan - d.can
	olc.can = o.can
	return olc

func bitir(s: Dictionary) -> void:
	s.z.gor.guncelle(DT)
	s.z.queue_free()
	await t.get_tree().process_frame

## Aynı sahneyi etkisiz ve etkili oynatır; olcu alanı artmalı (ya da azal=true ise azalmalı).
func karsilastir(ad: String, id: String, acik: Dictionary, sn: float, girdi: Dictionary, olcu: String, ay := {}) -> void:
	var son := []
	for a in [{}, acik]:
		var s := sahne(id, ay.merged(a, true))
		if ay.has("hazirla"):
			ay.hazirla.call(s)
		s.o.ozel = 100.0 if girdi.get("ozel", false) else 0.0
		var o := oyna(s, sn, girdi)
		if ay.has("sonra"):
			o = ay.sonra.call(s)
		son.append(float(o.get(olcu, 0)))
		await bitir(s)
	var az: bool = ay.get("azal", false)
	dogrula(ad, son[1] < son[0] - 0.0001 if az else son[1] > son[0] + 0.0001, "%s: %.2f -> %.2f" % [olcu, son[0], son[1]])

# ================= yetenekler =================
func _yetenek() -> void:
	var sal := {"saldir": true}
	var bec := {"beceri": true}
	var oz := {"ozel": true}
	var darbe := func(s):  # önden gelen darbe
		s.z.oyuncu_vur(s.o, 20.0, Vector2.LEFT)
		return oyna(s, 0.05)
	var l := [
		# ortak
		["kol", "toka", {"kol": 4}, 2.0, sal, "hasar"],
		["kok", "toka", {"kok": 4}, 0.1, {}, "can"],
		["cevik", "toka", {"cevik": 3}, 0.75, {}, "kac_cd", {"azal": true, "hazirla": func(s): s.o.kac_cd = 0.9, "sonra": func(s): return {"kac_cd": s.o.kac_cd}}],
		["cosku", "toka", {"cosku": 3}, 3.0, sal, "ozel"],
		# Toka
		["toka_kor", "toka", {"toka_kor": 1}, 2.0, sal, "yan"],
		["toka_artci", "toka", {"toka_artci": 1}, 1.0, bec, "hasar"],
		["toka_nasir", "toka", {"toka_nasir": 1}, 0.3, bec, "can", {"sonra": darbe}],
		["toka_ikiz", "toka", {"toka_ikiz": 1}, 1.6, oz, "e_ors"],
		["toka_ocak", "toka", {"toka_ocak": 1}, 4.0, sal, "e_g_alan"],
		# Yelda
		["yelda_temren", "yelda", {"yelda_temren": 1}, 3.0, sal, "delen"],
		["yelda_genis", "yelda", {"yelda_genis": 1}, 0.3, bec, "mermi"],
		["yelda_geri", "yelda", {"yelda_geri": 1}, 0.3, bec, "geri", {"sonra": func(s): return {"geri": s.z.dusmanlar[0].poz.x - s.o.poz.x}}],
		["yelda_gezgin", "yelda", {"yelda_gezgin": 1}, 3.0, {"ozel": true, "nisan": Vector2(300, -40)}, "hasar", {"dizi": [Vector2(20, 40)]}],
		["yelda_sabir", "yelda", {"yelda_sabir": 1}, 0.8, sal, "delen", {"hazirla": func(s): oyna(s, 1.2)}],
		# Bakraç
		["bakrac_cin", "bakrac", {"bakrac_cin": 1}, 2.0, {"saldir": true, "nisan": Vector2(-120, 0)}, "sersem"],
		["bakrac_sicak", "bakrac", {"bakrac_sicak": 1}, 1.5, bec, "yan"],
		["bakrac_kalayli", "bakrac", {"bakrac_kalayli": 1}, 0.3, bec, "kabuk", {"sonra": func(s):
			s.z.oyuncu_vur(s.o, 10.0, Vector2.LEFT)
			return oyna(s, 2.2)}],
		["bakrac_tasan", "bakrac", {"bakrac_tasan": 1}, 5.6, oz, "hasar", {"dizi": [Vector2(255, 0)]}],
		["bakrac_tepme", "bakrac", {"bakrac_tepme": 1}, 0.1, {}, "hasar", {"sonra": darbe}],
		# Fitil
		["fitil_misket", "fitil", {"fitil_misket": 1}, 3.4, sal, "e_fisek"],
		["fitil_kuyruk", "fitil", {"fitil_kuyruk": 1}, 1.0, bec, "e_g_alan", {"dizi": [Vector2(10, 0), Vector2(60, 0)]}],
		["fitil_cazip", "fitil", {"fitil_cazip": 1}, 1.2, {"beceri": true, "serbest": true}, "cekti", {"dizi": [Vector2(140, 0)]}],
		["fitil_son", "fitil", {"fitil_son": 1}, 3.0, oz, "e_fisek"],
		["fitil_renk", "fitil", {"fitil_renk": 1}, 4.0, sal, "usu"],
		# Çark
		["cark_sek", "cark", {"cark_sek": 1}, 2.0, sal, "mermi"],
		["cark_buhar", "cark", {"cark_buhar": 1}, 6.0, bec, "e_dalga"],
		["cark_tamir", "cark", {"cark_tamir": 1}, 3.0, bec, "can", {"hazirla": func(s): s.o.can = 50.0}],
		["cark_zil", "cark", {"cark_zil": 1}, 8.0, oz, "e_dalga"],
		["cark_yuruyen", "cark", {"cark_yuruyen": 1}, 2.6, {"beceri": true, "yon": Vector2.LEFT}, "uzak", {"azal": true, "sonra": func(s): return {"uzak": s.z.kuleler[0].poz.distance_to(s.o.poz)}, "hazirla": func(s): s.o.poz += Vector2(330, 0)}],
		# Nefes
		["nefes_yanki", "nefes", {"nefes_yanki": 1}, 2.5, sal, "mermi"],
		["nefes_ninni", "nefes", {"nefes_ninni": 1}, 0.2, bec, "sersem"],
		["nefes_tasan", "nefes", {"nefes_tasan": 1}, 0.2, bec, "kabuk"],
		["nefes_perde", "nefes", {"nefes_perde": 1}, 4.4, oz, "sersem"],
		["nefes_uclu", "nefes", {"nefes_uclu": 1}, 2.5, sal, "mermi"],
		# İlmek
		["ilmek_uclu", "ilmek", {"ilmek_uclu": 1}, 2.0, sal, "mermi", {"dizi": [Vector2(330, 0)]}],
		["ilmek_kader", "ilmek", {"ilmek_kader": 1}, 1.5, {"beceri": true, "saldir": true}, "e_zincir"],
		["ilmek_ag", "ilmek", {"ilmek_ag": 1}, 3.5, bec, "e_g_alan"],
		["ilmek_goz", "ilmek", {"ilmek_goz": 1}, 2.4, {"ozel": true, "serbest": true}, "cekti", {"dizi": [Vector2(240, 0), Vector2(0, 220)]}],
		["ilmek_isinan", "ilmek", {"ilmek_isinan": 1}, 4.0, sal, "mermi"],
		# Susam
		["susam_genis", "susam", {"susam_genis": 1}, 3.0, sal, "hasar"],
		["susam_bes", "susam", {"susam_bes": 1}, 0.3, bec, "y_simit"],
		["susam_tepsi", "susam", {"susam_tepsi": 1}, 0.3, bec, "yan"],
		["susam_firin", "susam", {"susam_firin": 1}, 3.0, oz, "e_g_alan"],
		["susam_ikram", "susam", {"susam_ikram": 1}, 1.6, bec, "guc", {"hazirla": func(s): s.o.can = 40.0, "sonra": func(s): return {"guc": s.z._guc(s.o)}}],
		# Poyraz
		["poyraz_hilal", "poyraz", {"poyraz_hilal": 1}, 2.0, sal, "mermi"],
		["poyraz_esinti", "poyraz", {"poyraz_esinti": 1}, 0.4, {}, "cd", {"can": 5.0, "azal": true, "hazirla": func(s): oyna(s, 0.02, {"beceri": true}), "sonra": func(s): return {"cd": s.o.beceri_cd}}],
		["poyraz_iz", "poyraz", {"poyraz_iz": 1}, 1.2, bec, "e_g_patlama"],
		["poyraz_son", "poyraz", {"poyraz_son": 1}, 1.8, oz, "hasar"],
		["poyraz_okuma", "poyraz", {"poyraz_okuma": 1}, 0.05, {"kac": true}, "hasar", {"sonra": func(s):
			s.z.oyuncu_vur(s.o, 20.0, Vector2.LEFT)
			return oyna(s, 1.0, {"saldir": true})}],
		# Zühre
		["zuhre_ikiz", "zuhre", {"zuhre_ikiz": 1}, 3.0, sal, "m_yildiz", {"dizi": [Vector2(210, 0)]}],
		["zuhre_coken", "zuhre", {"zuhre_coken": 1}, 2.2, bec, "e_dalga"],
		["zuhre_yorunge", "zuhre", {"zuhre_yorunge": 1}, 3.0, {"beceri": true, "nisan": Vector2(-300, 0)}, "hasar", {"dizi": [Vector2(92, 0)]}],
		["zuhre_tam", "zuhre", {"zuhre_tam": 1}, 0.4, oz, "usu"],
		["zuhre_takim", "zuhre", {"zuhre_takim": 1}, 3.0, sal, "e_zincir"],
	]
	var denenen := {}
	for q in l:
		denenen[q[0]] = true
		await karsilastir(q[0], q[1], {"yet": q[2]}, q[3], q[4], q[5], q[6] if q.size() > 6 else {})
	for id in Gelisim.AGAC:
		for d in Gelisim.dugumler(id):
			if not denenen.has(d.id):
				dogrula("denenmemiş düğüm " + d.id, false)

# ================= efsaneler =================
func _efsane() -> void:
	var sal := {"saldir": true}
	var l := {
		"dag_deviren": ["toka", 2.5, sal, "e_g_patlama"], "kul_doguran": ["toka", 2.5, sal, "yan2", {"ozellik": [], "hazirla": func(s):
			s.z.dusmanlar[0].can = 30.0
			s.z.dusmanlar[0].yan = 3.0, "sonra": func(s): return {"yan2": s.olc.yan if s.z.dusmanlar.size() == 4 and s.z.dusmanlar.any(func(d): return d.yan > 0.0) else 0.0}, "dizi": [Vector2(62, 0), Vector2(140, 0), Vector2(200, 0), Vector2(200, 60), Vector2(300, 0)]}],
		"sekmec": ["yelda", 2.0, sal, "mermi"], "gok_tuyu": ["yelda", 3.0, sal, "e_sutun"],
		"doymaz_kazan": ["bakrac", 4.0, sal, "e_g_alan"], "savrulan_sini": ["bakrac", 2.5, sal, "m_kapak"],
		"gumbur": ["fitil", 2.0, sal, "e_g_patlama"], "dugun_alayi": ["fitil", 3.6, sal, "e_fisek"],
		"vizilti": ["cark", 2.5, sal, "m_yildiz", {"dizi": [Vector2(210, 0)]}], "miknatis": ["cark", 3.0, sal, "e_dalga"],
		"bulbul": ["nefes", 2.0, sal, "can", {"hazirla": func(s): s.o.can = 40.0}], "tas_catlatan": ["nefes", 4.0, sal, "sersem"],
		"kizil_yumak": ["ilmek", 6.0, sal, "delen"], "gelin_teli": ["ilmek", 2.0, sal, "e_zincir"],
		"ikiz_halka": ["susam", 2.0, sal, "m_simit"], "tas_firin": ["susam", 2.0, sal, "e_g_alan"],
		"yedi_ruzgar": ["poyraz", 2.5, sal, "hasar", {"dizi": [Vector2(62, 0), Vector2(-90, 0)], "sonra": func(s): return {"hasar": s.z.dusmanlar[1].maxcan - s.z.dusmanlar[1].can}}],
		"gelincik": ["poyraz", 4.0, sal, "can", {"ozellik": ["keskin"], "hazirla": func(s): s.o.can = 40.0}],
		"kuyruklu": ["zuhre", 4.0, sal, "delen"],
		"gece_gobegi": ["zuhre", 2.5, sal, "e_kuyu", {"can": 20.0}],
	}
	for e in Gelisim.EFSANELER:
		if not l.has(e):
			dogrula("denenmemiş efsane " + e, false)
			continue
		var q: Array = l[e]
		dogrula(e + " tipi", Veri.KAHRAMANLAR[q[0]].silah_tipi == Gelisim.EFSANELER[e].tip)
		await karsilastir(e, q[0], {"efsane": e}, q[1], q[2], q[3], q[4] if q.size() > 4 else {})

# ================= hayvanlar =================
func _hayvan() -> void:
	for id in Veri.HAYVANLAR:
		if id != "isil":
			await karsilastir("%s seviye 4 daha sert" % id, "toka", {"sev": 4}, 6.0, {}, "hasar", {"hayvan": id, "sev": 1})
	await karsilastir("comar 5 uluma", "toka", {"sev": 5}, 5.0, {}, "e_dalga", {"hayvan": "comar", "sev": 4})
	await karsilastir("comar 10 sıçrama", "toka", {"sev": 10}, 3.0, {}, "e_zincir", {"hayvan": "comar", "sev": 9})
	await karsilastir("topuz 5 çatlak", "toka", {"sev": 5}, 5.0, {}, "e_g_alan", {"hayvan": "topuz", "sev": 4})
	await karsilastir("topuz 10 dev savuruş", "toka", {"sev": 10}, 10.0, {}, "sersem", {"hayvan": "topuz", "sev": 9})
	await karsilastir("isil 5 şifa", "toka", {"sev": 5}, 6.0, {}, "can", {"hayvan": "isil", "sev": 4, "hazirla": func(s): s.o.can = 40.0})
	await karsilastir("isil 5 kabuk", "toka", {"sev": 5}, 1.0, {}, "kabuk", {"hayvan": "isil", "sev": 4})
	await karsilastir("isil 10 parlama", "toka", {"sev": 10}, 3.0, {}, "sersem", {"hayvan": "isil", "sev": 9, "hazirla": func(s): s.z.oda = s.z.u.odalar.filter(func(r): return r.tur == "boss")[0]})
	await karsilastir("kul 5 patlama", "toka", {"sev": 5}, 5.0, {}, "e_dalga", {"hayvan": "kul", "sev": 4})
	await karsilastir("kul 10 yelpaze", "toka", {"sev": 10}, 7.0, {}, "mermi", {"hayvan": "kul", "sev": 9})

# ================= iksirler =================
func _iksir() -> void:
	for id in Gelisim.IKSIRLER:
		var s := sahne("toka", {"iksir": {id: 3}, "kemer": ["", id]})
		var z = s.z
		var o = s.o
		dogrula(id + " kemerde en çok 2", int(o.kemer[1].adet) == 2)
		o.can = 30.0
		o.soguk = 60.0
		o.beceri_cd = 4.0
		var g0: float = z._guc(o)
		o.girdi.iksir = 2
		oyna(s, 0.1)
		dogrula(id + " düştü", int(o.kemer[1].adet) == 1 and Gelisim.iksir_sayisi(id) == 2)
		var c0: float = o.can
		match id:
			"nar": dogrula("nar iyileştirdi", o.can > 60.0)
			"serin":
				dogrula("serin sıfırladı", o.soguk < 0.5)
				oyna(s, 3.0)
				dogrula("serin tutuyor", o.soguk < 0.5)
			"ruzgar": dogrula("ruzgar hızlandırdı", GelisimEtki.hiz(o) > 1.1 and GelisimEtki.atak_suresi(o) < 0.9)
			"tas":
				z.oyuncu_vur(o, 10.0, Vector2.LEFT)
				dogrula("tas korudu", is_equal_approx(c0 - o.can, 6.5), str(c0 - o.can))
			"kor": dogrula("kor güçlendirdi", z._guc(o) > g0 * 1.2)
			"cosku": dogrula("cosku doldurdu", o.beceri_cd <= 0.0 and o.ozel >= 50.0)
		o.girdi.iksir = 2
		oyna(s, 0.05)
		dogrula(id + " arka arkaya içilmiyor", int(o.kemer[1].adet) == 1)
		oyna(s, 4.2)
		o.girdi.iksir = 2
		oyna(s, 0.05)
		dogrula(id + " beklemeden sonra içildi", int(o.kemer[1].adet) == 0 and Gelisim.iksir_sayisi(id) == 1)
		await bitir(s)

# ================= veri ve kayıt =================
func _veri() -> void:
	_temiz()
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for id in Veri.KAHRAMANLAR:
		var agac: Array = Gelisim.dugumler(id)
		dogrula(id + " ağacı", Gelisim.AGAC[id].size() >= 5 and agac.all(func(d): return Ikon.new() != null))
		dogrula(id + " efsanesi", Gelisim.efsaneler(Veri.KAHRAMANLAR[id].silah_tipi).size() == 2)
		# rastgele öğrenerek bütün puanlar harcanabilmeli
		Kayit.veri.kahramanlar[id].seviye = 23
		for i in 200:
			Gelisim.ogren(id, agac[r.randi() % agac.size()].id)
		dogrula(id + " puan", Gelisim.puan(id) <= 2 and Gelisim.harcanan(id, Gelisim.yetenekler(id)) <= 22, "kalan %d" % Gelisim.puan(id))
	Kayit.veri.altin = 5000
	dogrula("sıfırlama", Gelisim.sifirla("toka") and Gelisim.puan("toka") == 22 and int(Kayit.veri.altin) < 5000)
	dogrula("üst kat kapalı", not Gelisim.ogren("toka", "toka_ikiz"))
	# demirci
	var c: Dictionary = Kayit.silahi("toka")
	dogrula("çırak silahı dövülür", Gelisim.dov("toka", c) and int(Kayit.silahi("toka").arti) == 1 and Kayit.veri.canta.size() == 1)
	Kayit.veri.altin = 99999
	Kayit.veri.hurda = 4
	c = Kayit.silahi("toka")
	for i in 20:
		Gelisim.dov("toka", c)
	dogrula("hurda bitince durur", int(c.arti) == 5 and int(Kayit.veri.hurda) == 1, "arti %d hurda %d" % [c.arti, Kayit.veri.hurda])
	Kayit.veri.hurda = 100
	for i in 20:
		Gelisim.dov("toka", c)
	dogrula("+10 sınırı", int(c.arti) == 10 and is_equal_approx(float(c.guc), snappedf(1.0 + 10 * Gelisim.ARTI_GUC, 0.01)), str(c.guc))
	var al0 := int(Kayit.veri.altin)
	var hu0 := int(Kayit.veri.hurda)
	dogrula("parçalama", Gelisim.parcala(int(c.id)) and int(Kayit.veri.altin) > al0 and int(Kayit.veri.hurda) > hu0 and int(Kayit.kahraman("toka").silah) == 0, "+%d altın +%d hurda" % [int(Kayit.veri.altin) - al0, int(Kayit.veri.hurda) - hu0])
	var s: Dictionary
	while s.is_empty() or int(s.nadirlik) < 3:
		s = Veri.silah_uret(r, "yay", 3, 1)
	dogrula("efsane kendiliğinden etkili", s.has("efsane"), "%s / %s" % [s.ad, s.get("efsane", "")])
	Kayit.silah_ekle(s)
	Kayit.veri.elmas = 100
	var oz0: Array = s.ozellikler.duplicate()
	var e0: String = s.efsane
	dogrula("özellik değişti", Gelisim.ozellik_degistir(s, 0, r) and s.ozellikler[0] != oz0[0] and s.ozellikler[1] == oz0[1] and (s.ad as String).begins_with(Veri.OZELLIKLER[s.ozellikler[0]].ad), s.ad)
	dogrula("efsane değişti", Gelisim.efsane_degistir(s) and s.efsane != e0 and int(Kayit.veri.elmas) == 100 - Gelisim.OZELLIK_ELMAS - Gelisim.EFSANE_ELMAS)
	# hayvan
	Kayit.veri.elmas = 1000
	dogrula("olmayan hayvan gelişmez", not Gelisim.hayvan_gelistir("kul"))
	Kayit.veri.hayvanlar = ["kul"]
	for i in 30:
		Gelisim.hayvan_gelistir("kul")
	dogrula("hayvan 10 olur", Gelisim.hayvan_seviyesi("kul") == 10 and int(Kayit.veri.elmas) == 1000 - Gelisim.HAYVAN_ELMAS.reduce(func(a, b): return a + b, 0), "harcanan %d" % (1000 - int(Kayit.veri.elmas)))
	print("BILGI +10 toplam %d altın %d hurda" % [range(10).reduce(func(b, i): return b + Gelisim.arti_altin(i), 0), range(10).reduce(func(b, i): return b + Gelisim.arti_hurda(i), 0)])

## 0.5.1 biçimindeki bir kaydı diskten açar.
func _kayit() -> void:
	var yol := Kayit.YOL
	var eski := {"altin": 1234.0, "secili": "yelda", "kahramanlar": {"toka": {"seviye": 23, "xp": 10, "silah": 4}, "yelda": {"seviye": 7, "xp": 0, "silah": 0}},
		"canta": [{"id": 4, "tip": "cekic", "ad": "Yakan Balyoz", "bicim": 1, "nadirlik": 3, "guc": 2.6, "ozellikler": ["yakan", "seri"]}, {"id": 5, "tip": "yay", "ad": "Kavis", "bicim": 0, "nadirlik": 0, "guc": 1.1, "ozellikler": []}],
		"elmas": 44, "hayvanlar": ["comar"], "hayvan": "comar", "ilk_boss": {"ayaz_3": true}, "sayac": 5, "acilan": {"ayaz": 4, "egrelti": 2}, "ses": true, "ses_surum": 1, "acik": ["toka", "yelda"], "gorevler": [], "derinlik": {"ayaz": 3}, "hepsi_acik": false, "ayar": {"muzik": 0.5}}
	var f := FileAccess.open(yol, FileAccess.WRITE)
	f.store_string(JSON.stringify(eski))
	f.close()
	var k = load("res://scripts/kayit.gd").new()
	k._ready()
	var v: Dictionary = k.veri
	k.free()
	DirAccess.remove_absolute(yol)
	Kayit.veri = v
	dogrula("eski kayıt açıldı", int(v.altin) == 1234 and v.has("iksirler") and v.has("kemer") and int(v.hurda) == 0)
	dogrula("geçmiş seviyelerin puanı", Gelisim.puan("toka") == 22 and Gelisim.puan("yelda") == 6 and Gelisim.puan("zuhre") == 0)
	dogrula("eski efsaneye etki geldi", Gelisim.EFSANELER[Kayit.silahi("toka").efsane].tip == "cekic", str(Kayit.silahi("toka").get("efsane")))
	dogrula("eski hayvan 1. seviye", Gelisim.hayvan_seviyesi("comar") == 1)
	# yeni kayıt gidip gelince bozulmaz, fazla puan harcanmış ağaç geri verilir
	v.yetenek = {"toka": {"kol": 4.0, "toka_kor": 1.0, "yok_boyle": 1}, "yelda": {"kol": 4, "kok": 4}, "eski_kahraman": {}}
	v.canta[0].arti = 3.0
	v.canta[0].ham = 2.6
	v = JSON.parse_string(JSON.stringify(v))
	Kayit.veri = v
	Gelisim.kayit_onar(v)
	dogrula("ağaç onarıldı", v.yetenek.toka == {"kol": 4, "toka_kor": 1} and v.yetenek.yelda.is_empty() and not v.yetenek.has("eski_kahraman"), str(v.yetenek))
	dogrula("artı gücü yeniden hesaplandı", is_equal_approx(float(v.canta[0].guc), snappedf(2.6 * (1.0 + 3 * Gelisim.ARTI_GUC), 0.01)))
	var s := sahne("toka")
	await bitir(s)
	_temiz()

# ================= kamp ve ekranlar =================
func _bas(k: int, kare := 3) -> void:
	t._tus(k, true)
	await t._bekle(kare)
	t._tus(k, false)
	await t._bekle(2)

func _fizik(n: int) -> void:
	for i in n:
		await t.get_tree().physics_frame

func _bul(kok: Node, metin: String) -> Button:
	for b in kok.find_children("*", "Button", true, false):
		if (b.text as String).strip_edges().begins_with(metin) and not b.is_queued_for_deletion():
			return b
	return null

## İstasyonun yanına gerçek tuşlarla yürür.
func _yuru(k, hedef: Vector2) -> bool:
	for i in 240:
		var f: Vector2 = hedef - k.poz
		if f.length() < 0.7:
			break
		var tus := []
		if f.x > 0.25: tus.append(KEY_D)
		if f.x < -0.25: tus.append(KEY_A)
		if f.y > 0.25: tus.append(KEY_S)
		if f.y < -0.25: tus.append(KEY_W)
		for q in tus: t._tus(q, true)
		await t._bekle(4)
		for q in tus: t._tus(q, false)
	await t._bekle(3)
	return k.poz.distance_to(hedef) < 1.4

func _zengin() -> void:
	_temiz()
	var r := RandomNumberGenerator.new()
	r.seed = 3
	Kayit.veri.altin = 8420
	Kayit.veri.elmas = 236
	Kayit.veri.hurda = 14
	Kayit.veri.secili = "toka"
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.veri.acilan = {"ayaz": 4, "egrelti": 4, "kizil": 4, "demirkale": 4}
	Kayit.veri.hayvanlar = ["comar", "kul", "topuz"]
	Kayit.veri.hayvan = "comar"
	Kayit.veri.hayvan_sev = {"comar": 6, "kul": 10, "topuz": 3}
	Kayit.veri.iksirler = {"nar": 3, "kor": 1, "tas": 2}
	Kayit.veri.kemer = ["nar", "kor"]
	for id in Veri.KAHRAMANLAR:
		Kayit.veri.kahramanlar[id].seviye = 14
	for i in 9:
		var s := Veri.silah_uret(r, "cekic", 5, i % 2)
		if i == 4:
			s = Veri.silah_uret(r, "cekic", 6, 1)
			while int(s.nadirlik) < 3:
				s = Veri.silah_uret(r, "cekic", 6, 1)
		Kayit.silah_ekle(s)
	for s in Kayit.veri.canta:
		if int(s.nadirlik) == 3:
			Kayit.kusan("toka", int(s.id))
	for d in ["kol", "kol", "kok", "toka_kor", "toka_artci", "cosku", "toka_nasir"]:
		Gelisim.ogren("toka", d)

func _kamp() -> void:
	_temiz()
	Kayit.veri.altin = 600
	Kayit.veri.elmas = 60
	Kayit.veri.kahramanlar.toka.seviye = 6
	var ana = load("res://scripts/ana.gd").new()
	ana.set_meta("testten", true)
	t.add_child(ana)
	await t._bekle(3)
	var h = ana._ekran
	h._basla()
	await t._bekle(3)
	_bul(h._ui, "Kamp").pressed.emit()
	await t._bekle(5)
	var k = ana._ekran
	dogrula("haritadan kampa", k.get_script().resource_path.ends_with("kamp.gd"))
	var p0: Vector2 = k.poz
	await _bas(KEY_SPACE, 8)
	dogrula("zıplama", k._zip >= 0.0)
	await t._bekle(30)
	k.poz = p0
	for s in k.ISTASYONLAR:
		if s.id == "harita":
			continue
		var vardi: bool = await _yuru(k, s.poz)
		dogrula("yürüyerek " + s.id, vardi and k._yakin.get("id", "") == s.id, "%s -> %s" % [k.poz.round(), k._yakin.get("id", "yok")])
		if s.id == "demirci":
			t._foto("kamp_yaklas")
		await _bas(KEY_E)
		if not s.tanis.is_empty():
			dogrula(s.id + " tanışma", k._konusma != null)
			if s.id == "demirci":
				await t._bekle(8)
				t._foto("kamp_konusma")
			await _bas(KEY_E)
			await _bas(KEY_E)
		dogrula(s.id + " ekranı açıldı", k._ekran != null and k._ekran.get_script().resource_path == k.EKRANLAR[s.ekran])
		if k._ekran == null:
			continue
		var e = k._ekran
		match s.id:
			"demirci":
				var b := _bul(e, "Döv, +1")
				b.pressed.emit()
				await t._bekle(3)
				var sl := Veri.baslangic_silahi("cekic")
				sl.guc = 0.5
				Kayit.silah_ekle(sl)
				e.yenile()
				await t._bekle(4)
				var kart: PanelContainer = e.find_children("*", "ScrollContainer", true, false)[0].get_child(0).get_child(1)
				for basili in [true, false]:  # listeden gerçek fare tıklaması
					var f := InputEventMouseButton.new()
					f.button_index = MOUSE_BUTTON_LEFT
					f.pressed = basili
					f.position = kart.get_global_rect().position + Vector2(50, 40)
					f.global_position = f.position
					t.get_viewport().push_input(f, true)
				await t._bekle(4)
				dogrula("listeden silah seçildi", int(e._silah.id) == int(sl.id))
				_bul(e, "Parçala").pressed.emit()
				await t._bekle(3)
				dogrula("demircide parçalandı", int(Kayit.veri.hurda) == 1 and Kayit.veri.canta.size() == 1)
				dogrula("demircide dövüldü", Gelisim.arti(Kayit.silahi("toka")) == 1 and int(Kayit.veri.altin) == 600 - Gelisim.arti_altin(0))
			"iksir":
				_bul(e, "Al (45").pressed.emit()
				await t._bekle(3)
				dogrula("iksir alındı ve takıldı", Gelisim.iksir_sayisi("nar") == 1 and Kayit.veri.kemer[0] == "nar")
			"yetenek":
				e.find_child("ogren", true, false).pressed.emit()
				await t._bekle(3)
				dogrula("yetenek öğrenildi", int(Gelisim.yetenekler("toka").get("toka_kor", 0)) == 1)
			"market":
				_bul(e, "Al (12").pressed.emit()
				await t._bekle(3)
				dogrula("marketten hayvan", Kayit.veri.hayvan == "comar")
			"hayvan":
				_bul(e, "Büyüt (4").pressed.emit()
				await t._bekle(3)
				dogrula("hayvan büyüdü", Gelisim.hayvan_seviyesi("comar") == 2)
			"kahramanlar":
				var b: Button = e.find_child("yetenekler", true, false)
				b.pressed.emit()
				await t._bekle(3)
				var y = e.get_child(e.get_child_count() - 1)
				dogrula("kahramanlardan yetenek", y is GelisimEkrani)
				_bul(y, "Kahramanlara dön").pressed.emit()
				await t._bekle(3)
				Kayit.veri.secili = "yelda"
		_bul(e, "Kampa dön").pressed.emit()
		await t._bekle(4)
		dogrula(s.id + " kapandı", k._ekran == null and k._dunya.visible)
	dogrula("kahraman değişti", k._kahraman.tur == "yelda" and k._oturan.has("toka") and k._hayvan != null)
	# dışarıdan istasyon ekleme
	k.ek_istasyonlar.append({"id": "deneme", "ad": "Yabancı", "kisi": "Yabancı", "fig": "k_sakine", "poz": k.BOS_YERLER[0], "ekran": "", "selam": ["Merhaba"], "tanis": [], "sozler": ["Bir", "İki"]})
	ana.kamp()
	await t._bekle(4)
	k = ana._ekran
	k.poz = k.BOS_YERLER[0] + Vector2(-0.9, 0)
	await t._bekle(3)
	await _bas(KEY_E)
	var ilk: String = k._satir_yazi.text if k._konusma else ""
	await _bas(KEY_E)
	dogrula("ek istasyon konuşuyor", ilk == "Bir" and k._satir_yazi.text == "İki")
	await _bas(KEY_E)
	dogrula("ek istasyon kapandı", k._konusma == null and k._ekran == null)
	k.ek_istasyonlar.clear()
	k.poz = Vector2(-4.0, 3.0)
	await _yuru(k, Vector2(-6.5, 3.6))
	await _bas(KEY_E)
	await _bas(KEY_E)
	await _bas(KEY_E)
	await t._bekle(3)
	dogrula("köprüden haritaya", ana._ekran.get_script().resource_path.ends_with("harita.gd"))
	# zindanda gerçek tuşla iksir; nimet penceresindeki 1 tuşu iksir içirmez
	Kayit.veri.iksirler = {"nar": 2}
	ana.zindan("ayaz", 1)
	await _fizik(12)
	var z = ana._ekran
	var o = z.oyuncular[0]
	z.hud.nimet_sec(["guc", "can", "hiz"])
	await _fizik(40)
	t._tus(KEY_1, true)
	await _fizik(12)
	t._tus(KEY_1, false)
	await _fizik(3)
	dogrula("nimet tuşu iksir içirmedi", z.nim(o, "guc") == 1 and int(o.kemer[0].adet) == 2)
	o.can = 20.0
	t._tus(KEY_1, true)
	await _fizik(12)
	t._tus(KEY_1, false)
	dogrula("1 tuşu iksir içirdi", int(o.kemer[0].adet) == 1 and Gelisim.iksir_sayisi("nar") == 1 and o.can > 40.0)
	t._foto("zindan_kemer")
	ana.queue_free()
	await t._bekle(3)

## Bekleme kareleri çizilmez, yalnızca görüntüden önceki son kareler çizilir.
func _cek(ad: String) -> void:
	RenderingServer.render_loop_enabled = true
	await t._bekle(5)
	t._foto(ad)
	RenderingServer.render_loop_enabled = false

func _ekran() -> void:
	if DisplayServer.get_name() == "headless":
		print("ekran kısmı görüntü ister, atlandı")
		return
	RenderingServer.render_loop_enabled = false  # yalnızca --fixed-fps 60 ile; oyuna GPU parçacığı eklenirse kaldır
	_zengin()
	var k = load("res://scripts/kamp.gd").new()
	t.add_child(k)
	await t._bekle(30)
	await _cek("kamp")
	for q in [["kamp_sol", Vector2(-5.0, 0.2)], ["kamp_ust", Vector2(0.4, -3.2)], ["kamp_sag", Vector2(5.4, 1.2)], ["kamp_alt", Vector2(1.0, 5.5)]]:
		k.poz = q[1]
		await t._bekle(3)
		k._kamera(1.0)
		await t._bekle(3)
		await _cek(q[0])
	k.konus(k.ISTASYONLAR[1])
	await t._bekle(3)
	await _cek("kamp_konusma")
	k._konusma_kapat()
	print("BILGI kamp çizim çağrısı ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	for ad in ["demirci", "iksir", "hayvan", "yetenek", "market", "kahramanlar"]:
		k.ekran_ac(ad, "Getir bakalım, ne körelmiş?" if ad == "demirci" else "")
		await t._bekle(8)
		await _cek("ekran_" + ad)
		k.ekran_kapat()
		await t._bekle(2)
	k.queue_free()
	_temiz()
	var h = load("res://scripts/harita.gd").new()
	t.add_child(h)
	await t._bekle(8)
	await _cek("giris")
	h.queue_free()
	await t._bekle(2)
	k = load("res://scripts/kamp.gd").new()
	k._son_yer = Vector2(-1.6, 3.6)
	t.add_child(k)
	await t._bekle(12)
	await _cek("kamp_bos")
	k.queue_free()

# ================= denge ölçümü =================
## Botun koşusuna gelişim ekler: gelisim=1 [arti=8] [efsane=ad] [hsev=10] [iksir=0]
func ayarla(a: Dictionary) -> void:
	var id: String = a.kahraman
	Kayit.veri.yetenek[id] = agac_doldur(id, int(a.seviye))
	var s := Kayit.silahi(id).duplicate(true)
	if a.has("efsane"):
		s.nadirlik = 3
		s.efsane = a.efsane
	s.ham = s.guc
	s.arti = int(a.get("arti", 0))
	s.guc = Gelisim.arti_gucu(s, s.arti)
	Kayit.silah_ekle(s)
	Kayit.kusan(id, int(s.id))
	if a.get("hayvan", "") != "":
		Kayit.veri.hayvan_sev[a.hayvan] = int(a.get("hsev", 1))
	if a.get("iksir", "1") != "0":
		Kayit.veri.iksirler = {"nar": 5, "kor": 5}
		Kayit.veri.kemer = ["nar", "kor"]

## Puanları önce kahramana özel düğümlere, kalanı hasar ve cana dağıtır.
func agac_doldur(id: String, seviye: int) -> Dictionary:
	var y := {}
	var sira: Array = Gelisim.AGAC[id] + Gelisim.ORTAK
	var oldu := true
	while oldu:
		oldu = false
		for d in sira:
			if Gelisim.ogrenilir(id, d, seviye, y):
				y[d.id] = int(y.get(d.id, 0)) + 1
				oldu = true
				break
	return y

## Son bölüm seviyesinde sabit kuklalara 24 sn saldırınca verilen hasar.
func _olc(id: String, ay: Dictionary) -> float:
	var s := sahne(id, {"seviye": 22, "guc": 3.3, "can": 800.0, "dizi": [Vector2(62, 0), Vector2(120, 50), Vector2(150, -45)] if not t.a.has("tek") else [Vector2(80, 0)]}.merged(ay, true))
	for d in s.z.dusmanlar:
		d.can = 1e6
	var olc := {}
	for i in 24:
		for kisa in 5:  # özel güç 12 sn'de bir; dolum hızı ölçülmez
			s.o.ozel = 100.0 if i % 12 == 3 and kisa == 0 else 0.0
			olc = oyna(s, 0.2, {"saldir": true, "beceri": true, "ozel": i % 12 == 3 and kisa == 0, "nisan": Vector2(90, 0), "yalniz_hasar": true})
	await bitir(s)
	return olc.hasar

func _guc() -> void:
	var toplam := {}
	var kl: PackedStringArray = (t.a.get("kahramanlar", ",".join(Veri.KAHRAMANLAR.keys())) as String).split(",")
	for id in kl:
		var ef: Array = Gelisim.efsaneler(Veri.KAHRAMANLAR[id].silah_tipi)
		var y := agac_doldur(id, 22)
		var arti := 3.3 * (1.0 + Gelisim.ARTI_GUC * 8)
		var l := {"arti8": {"guc": arti}, "yetenek": {"yet": y}, "hepsi": {"guc": arti, "yet": y, "efsane": ef[0]}}
		if t.a.has("tek"):  # boss gibi tek hedef
			pass
		elif t.a.has("ayri"):  # her düğüm ve efsane tek tek
			l = {}
			for d in Gelisim.AGAC[id]:
				l[d.id] = {"yet": {d.id: 1}}
			for e in ef:
				l[e] = {"efsane": e}
		else:
			for h in ["comar", "topuz", "kul"]:
				l[h + "1"] = {"hayvan": h, "sev": 1}
				l[h + "10"] = {"hayvan": h, "sev": 10}
		var bos := await _olc(id, {})
		var yaz := ""
		for ad in l:
			var o := await _olc(id, l[ad]) / bos
			toplam[ad] = float(toplam.get(ad, 0.0)) + o / kl.size()
			yaz += "  %s %.2f" % [ad, o]
		print("GUC %-7s sn başına %5.0f %s" % [id, bos / 24.0, yaz])
	if not t.a.has("ayri"):
		print("GUC ortalama ", toplam)

## Zindandaki etkilerin görüntüsü.
func _etki() -> void:
	var l := [
		["ocak", "toka", {"yet": {"toka_ocak": 1, "toka_kor": 1, "toka_artci": 1}, "efsane": "dag_deviren", "hayvan": "comar", "sev": 10}, 2.55, {"saldir": true}],
		["yorunge", "zuhre", {"yet": {"zuhre_yorunge": 1}, "efsane": "kuyruklu", "hayvan": "isil", "sev": 10, "iksir": {"nar": 2, "kor": 1}, "kemer": ["nar", "kor"]}, 2.0, {"saldir": true, "beceri": true}],
		["sini", "bakrac", {"yet": {"bakrac_sicak": 1}, "efsane": "savrulan_sini", "hayvan": "topuz", "sev": 10}, 1.5, {"saldir": true}],
		["kul", "fitil", {"yet": {"fitil_misket": 1, "fitil_kuyruk": 1}, "efsane": "gumbur", "hayvan": "kul", "sev": 10}, 2.3, {"saldir": true}],
	]
	for q in l:
		var s := sahne(q[1], q[2])
		s.o.girdi.iksir = 2
		oyna(s, q[3], q[4])
		s.z.gor.guncelle(DT)
		for i in 30: s.z.gor._kamera(0.1)
		s.z.hud._duy = {}
		s.z.hud.queue_redraw()
		await _cek("etki_" + q[0])
		await bitir(s)
