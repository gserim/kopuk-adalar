extends RefCounted
## Yayın hazırlığının denemeleri. --test modul=test_yayin kisim=olcum,...

var t  # oto_test düğümü
var hata := 0

func calis(tt) -> void:
	t = tt
	var kisim: String = t.a.get("kisim", "hepsi")
	for k in ["olcum", "bakis", "dokum", "dokum_kamp", "profil", "takilma", "ceviri", "tur", "kol", "kayit", "kalite"]:
		if k in kisim.split(","):
			await call("_" + k)
	print("YAYIN bitti hata=", hata)

func _bekle(n: int) -> void:
	for i in n:
		await t.get_tree().process_frame

# ---------- başarım ölçümü ----------
## Ekransız çalışınca betik süresi, opengl3 ile çizim çağrısı ölçülür. Aynı tohum ve botla önce/sonra karşılaştırılır.
func _olcum() -> void:
	var ekransiz := DisplayServer.get_name() == "headless"
	RenderingServer.render_loop_enabled = false
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.veri.hayvanlar = Veri.HAYVANLAR.keys()
	Kayit.veri.hayvan = "comar"
	for b in Veri.BOLGELER:
		Kayit.veri.acilan[b] = 4
		Kayit.veri.ilk_boss[b + "_3"] = true
	for e in [["harita", "res://scripts/harita.gd"], ["kamp", "res://scripts/kamp.gd"]]:
		if t.a.has("ada") and t.a.ada != "yok":
			break
		var h = load(e[1]).new()
		t.add_child(h)
		if e[0] == "harita":
			h._basla()
		await _bekle(150)
		await _olc(e[0], h, 90)
		h.queue_free()
		await _bekle(3)
	for b in Veri.BOLGELER:
		if t.a.has("ada") and t.a.ada != b:
			continue
		Kayit.veri.secili = "toka"
		Kayit.kahraman("toka").seviye = 26
		var sl := Veri.baslangic_silahi("cekic")
		sl.guc = 1.6
		Kayit.silah_ekle(sl)
		Kayit.kusan("toka", int(sl.id))
		var z = load("res://scripts/zindan.gd").new()
		z.kur(b, 3, 7)
		z.bot = self
		seed(11)
		t.add_child(z)
		var c := []
		var p := []
		var s := []
		var en := 0
		var kare := 0
		while not z.bitti and z.sure < 150.0:
			var t0 := Time.get_ticks_usec()  # ekransızda bir karenin tamamı betik ve düğüm işidir
			await t.get_tree().process_frame
			var sure_ms := (Time.get_ticks_usec() - t0) / 1000.0
			kare += 1
			if z.durdu:
				if not OtoOda.pencere(t, z):
					if not z.hud.secenekler.is_empty(): z.hud._sec(0)
					else: z.hud._kapat()
				continue
			z.ben().can = z.ben().maxcan
			if z.dusmanlar.size() < 4:
				continue
			en = maxi(en, z.dusmanlar.size())
			if ekransiz:
				s.append(sure_ms)
			elif kare % int(t.a.get("ara", "40")) == 0:
				RenderingServer.force_draw(false)
				c.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				p.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		_yaz(b, c, p, s, en)
		z.queue_free()
		await _bekle(3)

func dusun(zz, o, dt: float) -> void:
	t.dusun(zz, o, dt)

func _olc(ad: String, _h, n: int) -> void:
	var c := []
	var p := []
	var s := []
	for i in n:
		var t0 := Time.get_ticks_usec()
		await t.get_tree().process_frame
		var sure_ms := (Time.get_ticks_usec() - t0) / 1000.0
		if DisplayServer.get_name() == "headless":
			s.append(sure_ms)
		elif i % 30 == 0:
			RenderingServer.force_draw(false)
			c.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			p.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	_yaz(ad, c, p, s, 0)

func _ort(l: Array) -> float:
	return 0.0 if l.is_empty() else float(l.reduce(func(a, b): return a + b, 0.0)) / l.size()

func _yaz(ad: String, c: Array, p: Array, s: Array, en: int) -> void:
	s.sort()
	print("OLCUM_Y %s cizim ort=%.0f en=%s ucgen ort=%.0f en=%s betik ort=%.3f p95=%.3f ornek=%d dusman_en=%d" % [ad, _ort(c), str(c.max()) if not c.is_empty() else "-", _ort(p), str(p.max()) if not p.is_empty() else "-", _ort(s), s[int(s.size() * 0.95)] if not s.is_empty() else 0.0, maxi(c.size(), s.size()), en])

# ---------- görüntü ----------
## Birkaç kare çizip kaydeder; beklerken çizim kapalıdır.
func _cek(ad: String, kare := 4) -> void:
	if t.a.has("tasma"):
		await _tasma(ad)
	if t.a.cikti == "" or DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	await _bekle(kare)
	t.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [t.a.cikti, ad])
	RenderingServer.render_loop_enabled = false

## Görüntü karşılaştırması: kamp ile her adada aynı an.
func _bakis() -> void:
	RenderingServer.render_loop_enabled = false
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.veri.hayvanlar = Veri.HAYVANLAR.keys()
	Kayit.veri.hayvan = "comar"
	seed(3)
	var h = load("res://scripts/kamp.gd").new()
	t.add_child(h)
	await _bekle(100)
	await _cek("kamp")
	h.queue_free()
	for b in Veri.BOLGELER:
		if t.a.has("ada") and t.a.ada != b:
			continue
		var z = load("res://scripts/zindan.gd").new()
		z.kur(b, 3, 7)
		z.bot = self
		seed(11)
		t.add_child(z)
		while not z.bitti and z.sure < 60.0:
			await t.get_tree().process_frame
			if z.durdu:
				if not OtoOda.pencere(t, z):
					if not z.hud.secenekler.is_empty(): z.hud._sec(0)
					else: z.hud._kapat()
				continue
			z.ben().can = z.ben().maxcan
			if z.dusmanlar.size() >= 5 and z.dusmanlar.filter(func(d): return d.durum != "dogus").size() >= 4:
				break
		await _cek("dovus_" + b, 2)
		z.queue_free()
		await _bekle(2)

## Kalabalık bir anda çizim çağrılarının nereden geldiğini yazar.
func _dokum() -> void:
	RenderingServer.render_loop_enabled = false
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.kahraman("toka").seviye = 26
	Kayit.veri.hayvan = "comar"
	Kayit.veri.hayvanlar = ["comar"]
	var z = load("res://scripts/zindan.gd").new()
	z.kur(t.a.get("ada", "egrelti"), 3, 7)
	z.bot = self
	seed(11)
	t.add_child(z)
	while not z.bitti and z.sure < 80.0:
		await t.get_tree().process_frame
		if z.durdu:
			if not OtoOda.pencere(t, z):
				if not z.hud.secenekler.is_empty(): z.hud._sec(0)
				else: z.hud._kapat()
			continue
		z.ben().can = z.ben().maxcan
		if z.sure > 20.0 and z.dusmanlar.size() >= 7:
			break
	z.durdu = true
	z.set_process(false)
	var say := func() -> int:
		RenderingServer.force_draw(false)
		return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	say.call()
	var hepsi: int = say.call()
	print("DOKUM hepsi=", hepsi, " dusman=", z.dusmanlar.size(), " etki=", z.etkiler.map(func(e): return e.tur))
	var gr := {}
	for c in z.gor.get_children():
		if not c is Node3D or c is Camera3D: continue
		var ad: String = c.get_class() + (":" + c.tur if c is Figur else "") + (":parsel" if c.has_meta("parsel") else "")
		if not gr.has(ad): gr[ad] = []
		gr[ad].append(c)
	for ad in gr:
		var once: Array = gr[ad].map(func(c): return c.visible)
		for c in gr[ad]: c.visible = false
		print("DOKUM   ", ad, " adet=", gr[ad].size(), " cizim=", hepsi - say.call())
		for i in gr[ad].size(): gr[ad][i].visible = once[i]
	z.hud.visible = false
	print("DOKUM   hud cizim=", hepsi - say.call())
	z.hud._portre.canli = false
	z.hud._portre._vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	print("DOKUM   hud+portre cizim=", hepsi - say.call())

## Bir sahnenin çocuklarını tek tek kapatıp çizim payını yazar.
func _dokum_kamp() -> void:
	RenderingServer.render_loop_enabled = false
	Kayit.veri.acik = Veri.KAHRAMANLAR.keys()
	Kayit.veri.hayvanlar = Veri.HAYVANLAR.keys()
	Kayit.veri.hayvan = "comar"
	for b in Veri.BOLGELER:
		Kayit.veri.acilan[b] = 4
	var h = load("res://scripts/%s.gd" % t.a.get("sahne", "kamp")).new()
	t.add_child(h)
	if h.has_method("_basla"): h._basla()
	await _bekle(130)
	h.set_process(false)
	var say := func() -> int:
		RenderingServer.force_draw(false)
		return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	say.call()
	var hepsi: int = say.call()
	print("DOKUM hepsi=", hepsi)
	var l: Array = h._dunya.get_children() + h._degisen.get_children() if h.get("_dunya") else h.get_children()
	for c in l:
		if c is Node3D and not c is Camera3D and c.visible and c != h.get("_degisen"):
			c.visible = false
			var f: int = hepsi - say.call()
			c.visible = true
			if f > 0: print("DOKUM   ", c.name, " ", c.get_class(), " ", c.tur if c is Figur else "", " ", f)
	h._ui.visible = false
	print("DOKUM   ui ", hepsi - say.call())

## Betik süresinin bölümlere dağılımı (ekransız çalıştır).
func _profil() -> void:
	RenderingServer.render_loop_enabled = false
	Kayit.kahraman("toka").seviye = 26
	Kayit.veri.hayvan = "comar"
	Kayit.veri.hayvanlar = ["comar"]
	var z = load("res://scripts/zindan.gd").new()
	z.kur(t.a.get("ada", "ayaz"), 3, 7)
	z.bot = self
	seed(11)
	t.add_child(z)
	z.set_physics_process(false)
	z.set_process(false)
	var s := {"bot": 0, "fizik": 0, "gorunum": 0, "figur": 0, "tanecik": 0, "kare": 0}
	var n := 0
	while not z.bitti and z.sure < 90.0:
		var t0 := Time.get_ticks_usec()
		await t.get_tree().process_frame
		var t1 := Time.get_ticks_usec()
		if z.durdu:
			if not OtoOda.pencere(t, z):
				if not z.hud.secenekler.is_empty(): z.hud._sec(0)
				else: z.hud._kapat()
			continue
		z.ben().can = z.ben().maxcan
		z._physics_process(1.0 / 60.0)
		var t2 := Time.get_ticks_usec()
		z.gor.guncelle(1.0 / 60.0)
		var t3 := Time.get_ticks_usec()
		z.gor._tanecikler()
		var t4 := Time.get_ticks_usec()
		z.hud.queue_redraw()
		if z.dusmanlar.size() >= 4:
			n += 1
			s.kare += t1 - t0
			s.fizik += t2 - t1
			s.gorunum += t3 - t2
			s.tanecik += t4 - t3
	for k in s: s[k] = snappedf(s[k] / 1000.0 / n, 0.001)
	print("PROFIL ms ", s, " n=", n)

## İlk dövüşteki en uzun kareler: ısıtmanın etkisi. isit=0 ile karşılaştır.
func _takilma() -> void:
	for b in Veri.BOLGELER:
		var a0 := Time.get_ticks_usec()
		var z = load("res://scripts/zindan.gd").new()
		z.kur(b, 1, 7)
		z.bot = self
		seed(11)
		t.add_child(z)
		var acilis := (Time.get_ticks_usec() - a0) / 1000.0
		for i in 6: await t.get_tree().process_frame
		var l := []
		while not z.bitti and z.sure < 40.0:
			var t0 := Time.get_ticks_usec()
			await t.get_tree().process_frame
			l.append((Time.get_ticks_usec() - t0) / 1000.0)
			if z.durdu:
				if not OtoOda.pencere(t, z):
					if not z.hud.secenekler.is_empty(): z.hud._sec(0)
					else: z.hud._kapat()
		l.sort()
		print("TAKILMA %s acilis=%.0f ms, en uzun kareler=%s" % [b, acilis, str(l.slice(-5).map(func(x): return snappedf(x, 0.1)))])
		z.queue_free()
		await _bekle(2)

# ================= çeviri =================
## Kodda geçen ama oyuncunun görmediği yazılar (düğüm adları, sınıf adları...). Yeni bir yazı burada değilse ve
## çeviri tablosunda da yoksa test onu listeler.
const GORUNMEZ := ["Hikaye", "HikayeBitti", "Ogretici", "Muzik", "Efekt", "Ortam", "Master", "Default", "Button", "Control",
	"ScrollContainer", "PanelContainer", "Label", "ColorRect", "T: ", "E: ", " (E)", " (Esc)", "LB", "RB", "©", "© ", "\n© ", "BICIM", "ID", "L", "R",
	"Türkçe", "English", "L1", "R1", "L2", "R2", "Esc", "Enter", "Shift", "Ctrl", "Alt", "Tab", "KOPUK", "ADALAR", "KOPUK ADALAR",
	"fig", "filiz", "ikiz", "serap", "Open Sans, SIL Open Font License 1.1\nCopyright 2020 The Open Sans Project Authors", "Zindan"]
const ALANLAR := ["ad", "acik", "unvan", "beceri", "ozel", "beceri_acik", "ozel_acik", "giris", "sonsuz", "ipucu", "dolu", "iyi", "kabuk", "hazine", "kisi", "yazi", "not", "yanan", "cogul", "tehlike"]

## scripts/ içindeki bütün yazı sabitleri: [dosya, satır no, yazı]
static func yazilar() -> Array:
	var l := []
	var alan := RegEx.create_from_string("\"(\\w+)\":\\s*$")
	var ikinci := RegEx.create_from_string("\\[(?:true|false|-?\\d+|\"\\w+\"|\"\\w+\" if [^\\]]*), $")  # [değer, "yazı"]
	var cizen := RegEx.create_from_string("(Cizim\\.yazi\\([^\"]*|etiket\\(|dugme\\(|simgeli\\(\"\\w*\", |duyuru\\(|\"m\": |_yazi\\(z, [^\"]*)$")
	for d in DirAccess.get_files_at("res://scripts"):
		if not d.ends_with(".gd") or d.begins_with("dil"):
			continue
		var no := 0
		for sat in FileAccess.get_file_as_string("res://scripts/" + d).split("\n"):
			no += 1
			var i := 0
			var kes := ""  # yazıların dışında kalan kod
			while i < sat.length():
				var h := sat[i]
				if h == "#":
					break
				if h != "\"":
					kes += h
					i += 1
					continue
				var j := i + 1
				while j < sat.length() and sat[j] != "\"":
					j += 2 if sat[j] == "\\" else 1
				var s := sat.substr(i + 1, j - i - 1).c_unescape()
				var once := sat.substr(0, i)
				var sonra := sat.substr(j + 1).strip_edges()
				if _gorunur(s, alan.search(once), cizen.search(once) != null or (ikinci.search(once) != null and ("_secenek(" in sat or "Girdi.satir(" in sat or "[[\"yuru\"" in sat or "l.append([" in sat or "var l := [[" in sat)), sonra.begins_with(":")):
					l.append([d, no, s])
				i = j + 1
	return l

static func _gorunur(s: String, alan: RegExMatch, cizilir: bool, anahtar: bool) -> bool:
	if s.to_lower() == s.to_upper() or anahtar or "://" in s or s in GORUNMEZ:
		return false
	if s.length() == 6 and s.is_valid_hex_number():  # renk
		return false
	if alan and alan.get_string(1) in ALANLAR:
		return s.length() > 2
	if cizilir:
		return true
	for h in s:
		if h in "çğıöşüÇĞİÖŞÜâîû":
			return true
	if RegEx.create_from_string("[\\\\/_<>=()\\[\\]]|%s_|_%").search(s):
		return false
	var ilk := s.strip_edges().left(1)
	return s.length() > 1 and (" " in s.strip_edges() or (ilk != ilk.to_lower() and not s.is_valid_html_color()))

func _ceviri() -> void:
	for d in Dil.DILLER:
		if d == "tr":
			continue
		Dil.sec(d)
		var eksik := {}
		for q in yazilar():
			var s: String = q[2]
			for o in Girdi.ONEK:
				s = s.trim_prefix(o)
			for o in Girdi.SONEK:
				s = s.trim_suffix(o)
			if not Dil.var_mi(s) and not eksik.has(s):
				eksik[s] = "%s:%d" % [q[0], q[1]]
		print("CEVIRI %s: %d yazı, %d eksik" % [d, yazilar().size(), eksik.size()])
		if t.a.has("dosya"):
			FileAccess.open(t.a.dosya, FileAccess.WRITE).store_string(JSON.stringify(eksik))
		for s in eksik.keys().slice(0, 400):
			print("  EKSIK %s  \"%s\"" % [eksik[s], s.c_escape()])
		hata += eksik.size()
	Dil.sec("tr")

# ================= ekran turu =================
func _dolu_kayit() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var v: Dictionary = Kayit.veri
	v.altin = 2450; v.elmas = 64; v.hurda = 11
	v.acik = ["toka", "yelda", "bakrac", "susam", "nefes", "ilmek", "poyraz"]
	v.hayvanlar = ["comar", "kul"]; v.hayvan = "kul"; v.hayvan_sev = {"kul": 6, "comar": 2}
	v.acilan = {"ayaz": 6, "egrelti": 4, "kizil": 4, "demirkale": 4}
	v.derinlik = {"ayaz": 5, "egrelti": 3, "kizil": 3, "demirkale": 3}
	v.zor_acilan = {"ayaz": 2}
	for b in Veri.BOLGELER:
		for i in range(1, 4): v.ilk_boss["%s_%d" % [b, i]] = true
	for id in v.acik:
		v.kahramanlar[id].seviye = 14
	v.yetenek = {"toka": {"kol": 4, "toka_kor": 1, "toka_artci": 1}}
	v.iksirler = {"nar": 3, "kor": 1}; v.kemer = ["nar", "kor"]
	for tip in ["cekic", "yay", "kapak"]:
		for i in 4: Kayit.silah_ekle(Veri.silah_uret(r, tip, 4, 1))
	v.canta[0].nadirlik = 3
	Gelisim.silah_tamamla(v.canta[0], r)
	v.canta[0].arti = 6
	v.canta[0].ham = v.canta[0].guc
	Kayit.kusan("toka", int(v.canta[1].id))
	for tur in Veri.DUSMANLAR.keys().slice(0, 14): v.canavar[tur] = 23
	v.basarim.sayac = {"yen": 420, "boss": 7, "bolum": 9, "bolum:toka": 4, "bolum:yelda": 3, "seri": 61, "sandik": 12}
	v.hikaye = ["giris", "ayaz_son", "katil_susam"]
	v.hikaye_yeni = ["egrelti_son"]
	v.rekor = {"ayaz": {"liste": [{"kahraman": "toka", "kat": 2, "sure": 188.0, "seri": 74, "oldurulen": 61}, {"kahraman": "yelda", "kat": 1, "sure": 201.0, "seri": 40, "oldurulen": 48}], "sure": {"1": 92.0, "2": 121.0, "z1": 144.0}, "seri": 74, "hasar": 23456}}
	v.tanisilan = []

## Bütün ekranları gezer. dil=en/tr, buyuk=1 yazı boyu, kol=1 kol simgeleri. Karşılığı bulunamayan yazıları listeler.
func _tur() -> void:
	RenderingServer.render_loop_enabled = false
	Dil.sec(t.a.get("dil", "tr"))
	Cizim.yazi_boyu = int(t.a.get("buyuk", "0"))
	Girdi.kol = t.a.has("kol")
	Kayit.gorev_tamamla_listesi()
	var yalniz: PackedStringArray = t.a.get("yalniz", "").split(",", false)
	var iste := func(ad: String) -> bool: return yalniz.is_empty() or Array(yalniz).any(func(q): return ad.begins_with(q))
	if iste.call("giris"):
		var h0 = load("res://scripts/harita.gd").new()
		t.add_child(h0)
		await _bekle(20)
		await _cek("giris")
		h0.queue_free()
	_dolu_kayit()
	if iste.call("harita"):
		var h = load("res://scripts/harita.gd").new()
		t.add_child(h)
		h._basla()
		await _bekle(150)
		await _cek("harita")
		h._ada_sec("demirkale")
		await _bekle(6)
		await _cek("harita_son")
		Zor.secili = true
		h._ada_sec("ayaz")
		await _bekle(6)
		await _cek("harita_zor")
		Zor.secili = false
		for s in Ayarlar.SAYFALAR:
			Ayarlar._son = s[0]
			Arayuz.ayarlar(h._ui)
			await _bekle(3)
			await _cek("harita_ayar_" + s[0])
			h._ui.get_node("Ayarlar").free()
		Yapanlar.ac(h._ui)
		await _bekle(3)
		await _cek("harita_yapanlar")
		h.queue_free()
	if iste.call("kamp"):
		var k = load("res://scripts/kamp.gd").new()
		t.add_child(k)
		await _bekle(30)
		await _cek("kamp")
		for s in kamp_istasyonlari():
			k.poz = s.poz + Vector2(0, 0.9)
			await _bekle(40)
			await _cek("kamp_" + s.id)
		k.konus(k._ist[0])
		await _bekle(5)
		await _cek("kamp_konusma")
		k.queue_free()
	for e in [["demirci", "demirci"], ["iksir", "iksir"], ["hayvan", "hayvan_ekrani"], ["yetenek", "yetenek"], ["market", "market"], ["kahramanlar", "kahramanlar"], ["gunluk", "gunluk"]]:
		if not iste.call(e[0]):
			continue
		var s = load("res://scripts/%s.gd" % e[1]).new()
		if s is GelisimEkrani: s.geri_yazi = "Kampa dön"
		t.add_child(s)
		await _bekle(6)
		match e[0]:
			"demirci":
				s._silah = Kayit.veri.canta[0]
				s.yenile()
				await _bekle(4)
				await _cek("demirci")
			"market":
				await _cek("market")
				s._ac(1)
				s._kutu.t = 0.85
				await _bekle(20)
				await _cek("market_kutu")
			"kahramanlar":
				for id in Veri.KAHRAMANLAR:
					s._bakilan = id
					if Kayit.veri.acik.has(id): Kayit.veri.secili = id
					s._kur()
					await _bekle(2)
					await _cek("kahramanlar_" + id, 3)
				Kayit.veri.secili = "toka"
				KostumEkrani.ac(s, "toka", func(): pass)
				await _bekle(3)
				await _cek("kahramanlar_kostum")
			"gunluk":
				for q in s.SAYFALAR:
					s.ac(q[0])
					await _bekle(4)
					await _cek("gunluk_" + q[0])
			"yetenek":
				for id in Kayit.veri.acik if t.a.has("hepsi") else ["toka"]:
					s._kahraman = id
					s._secili = ""
					s.yenile()
					await _bekle(3)
					await _cek("yetenek_" + id)
			_: await _cek(e[0])
		s.queue_free()
		await _bekle(2)
	if iste.call("sahne"):
		Hikaye.zorla = true
		var b := Control.new()
		t.add_child(b)
		var enuzun := []
		for id in VeriHikaye.SAHNELER:
			for st in VeriHikaye.SAHNELER[id].satir: enuzun.append([Dil.c(st[1]).length(), id, VeriHikaye.SAHNELER[id].satir.find(st)])
		enuzun.sort_custom(func(p, q): return p[0] > q[0])
		for q in enuzun.slice(0, 2) + [[0, "ayaz_son", 5]]:
			var hk := Hikaye.oynat(b, q[1])
			hk.no = q[2] - 1
			hk.harf = 9999.0
			hk.ilerle()
			hk.harf = 9999.0
			await _bekle(30)
			await _cek("sahne_%s_%d" % [q[1], q[2]])
			hk.free()
		Hikaye.zorla = false
		b.queue_free()
	if iste.call("zindan"):
		await _tur_zindan()
	print("TUR dil=%s bulunamayan=%d" % [Dil.dil, Dil.eksik.size()])
	for s in Dil.eksik.keys():  # lisans metinleri ve yapanın adı çevrilmez
		if s.begins_with("Copyright") or s.begins_with("Godot Engine 4") or s.begins_with("Open Sans") or s == Yapanlar.YAPAN:
			Dil.eksik.erase(s)
	for s in Dil.eksik:
		print("  BULUNAMADI \"%s\"" % (s as String).c_escape())
	hata += Dil.eksik.size()

static func kamp_istasyonlari() -> Array:
	return load("res://scripts/kamp.gd").istasyonlar()

func _zin(b: String, bolum: int, tohum := 7, zor := false):
	var z = load("res://scripts/zindan.gd").new()
	z.zor_mod = zor
	z.kur(b, bolum, tohum)
	t.add_child(z)
	return z

func _tur_zindan() -> void:
	var z = _zin("ayaz", 1)
	Kayit.veri.acilan.ayaz = 1
	z.hud.add_child(_ogretici(z))
	await _bekle(30)
	await _cek("zindan_giris")
	for ad in ["saldir", "kac", "beceri", "ozel", "mangal", "sandik"]:
		var o: Ogretici = z.hud.get_node("Og")
		o.set_process(false)
		o._simdi = ad
		o._t = 1.0
		o.queue_redraw()
		z.hud._duy = {}
		await _bekle(3)
		await _cek("zindan_ogretici_" + ad, 2)
	z.hud.get_node("Og").free()
	z.hud.mola_ac()
	await _bekle(20)
	await _cek("zindan_mola")
	z.hud._kapat()
	z.hud.nimet_sec(["can", "beceri", "firtina"])
	await _bekle(30)
	await _cek("zindan_nimet")
	z.hud._kapat()
	for q in Veri.NIMETLER.keys().slice(0, 11): z.ben().nimet[q] = 1
	z.hud.silah_bulundu(z.ben(), Kayit.veri.canta[0])
	await _bekle(20)
	await _cek("zindan_silah")
	z.hud._kapat()
	z.queue_free()
	z = _zin("egrelti", 3)
	z.altin = 300
	z.lanetler = ["agir"]
	var tuc := {"tur": "tuccar", "mallar": Odalar._mallar(z)}
	HudOda.tuccar_ac(z.hud, tuc)
	await _bekle(20)
	await _cek("zindan_tuccar")
	z.hud._kapat()
	HudOda.lanet_ac(z.hud, {"lanet": Odalar.LANETLER.keys()[0], "durum": 0})
	await _bekle(20)
	await _cek("zindan_lanet")
	z.hud._kapat()
	z.queue_free()
	Kayit.veri.acilan.ayaz = 6
	for q in [["egrelti", false], ["kizil", true], ["demirkale", false]]:  # boss göstergesi ve duyuru
		z = _zin(q[0], 3, 7, q[1])
		var bo = z.u.odalar.filter(func(r): return r.tur == "boss")[0]
		z.ben().poz = z.orta(z.u.merkez(bo)) + Vector2(0, 150)
		z.ben().ozel = 100.0
		for r in z.u.odalar: r.gorundu = true
		await _bekle(150)
		z.ben().can = z.ben().maxcan
		await _cek("zindan_boss_" + q[0])
		z.queue_free()
		await _bekle(2)
	z = _zin("ayaz", 5)
	z.oldurulen = 41; z.en_seri = 73; z.xp_toplam = 322; z.altin = 210; z.sure = 141.0
	z.ben().ist = {"hasar": 23411.0, "alinan": 211.0, "en_sert": 311.0, "beceri": 14, "ozel": 3, "kacinma": 22}
	await _bekle(5)
	Kayit.veri.gorevler[0].sayi = Kayit.veri.gorevler[0].hedef
	z.bitir(true)
	await _bekle(20)
	await _cek("zindan_sonuc")
	z.queue_free()
	z = _zin("kizil", 2)
	z.altin = 90
	z.bitir(false)
	await _bekle(20)
	await _cek("zindan_yenilgi")
	z.queue_free()

func _ogretici(z) -> Ogretici:
	var o := Ogretici.new()
	o.name = "Og"
	o.z = z
	return o

# ---------- taşma denetimi ----------
var _gorulen := {}
## Ekrandan ya da kendi kutusundan taşan pencere, düğme ve yazıları bildirir (tasma=1, ekransız çalışır).
func _tasma(ad: String) -> void:
	var ekran: Rect2 = t.get_viewport().get_visible_rect()
	Cizim.denetim = func(k: CanvasItem, poz: Vector2, metin: String, boy: int, orta: bool):
		var g := Cizim.font().get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		var r := Rect2(poz - Vector2(g / 2.0 if orta else 0.0, boy), Vector2(g, boy))
		if k is Control:
			var i := Rect2(Vector2.ZERO, k.size)
			var pay := 10.0 if k is Button else 3.0
			if k.size.x > 30.0 and k.size.x < 1200.0 and (r.position.x < i.position.x - pay or r.end.x > i.end.x + pay) and k.is_visible_in_tree():
				_bildir(ad, "çizilen yazı kutusundan taşıyor: \"%s\" (%d > %d)" % [metin, g, k.size.x])
			elif k.size.x >= 1200.0 and k.is_visible_in_tree() and (r.position.x < 0.0 or r.end.x > ekran.size.x) and r.position.y > 0.0 and r.end.x > 0.0 and r.position.x < ekran.size.x and not k.has_method("sonuc") and not ad.begins_with("kamp"):  # kampta uzaktaki adlar kadrajdan çıkabilir
				_bildir(ad, "çizilen yazı ekrandan taşıyor: \"%s\"" % metin)
	for c in t.find_children("*", "Control", true, false):
		c.queue_redraw()
	await _bekle(2)
	Cizim.denetim = Callable()
	for c in t.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.is_queued_for_deletion() or Odak._kaydirma(c) != null:
			continue
		var r: Rect2 = c.get_global_rect()
		if (c is PanelContainer or c is Button or c is Label) and r.size.x > 0 and not ekran.grow(1).encloses(r) and not (c is Button and c.name == "Sohbet"):
			_bildir(ad, "%s ekrandan taşıyor: %s %s" % [c.get_class(), str(r), c.text if c is Button or c is Label else ""])
	for c in t.find_children("*", "Label", true, false):  # sabit boyutlu kartlardaki yazılar
		if c.is_visible_in_tree() and c.autowrap_mode != TextServer.AUTOWRAP_OFF and not c.get_parent() is Container and c.get_line_count() * c.get_line_height() > c.size.y + 6 and c.text != "":
			_bildir(ad, "yazı kutusuna sığmıyor: \"%s\"" % c.text)

func _bildir(ad: String, m: String) -> void:
	if not _gorulen.has(ad + m):
		_gorulen[ad + m] = true
		hata += 1
		print("  TASMA %s: %s" % [ad, m])

# ================= oyun kolu =================
func _dugme(n: int, basili: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = n
	e.pressed = basili
	Input.parse_input_event(e)

func _eksen(n: int, x: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = n
	e.axis_value = x
	Input.parse_input_event(e)

func _bas(n: int, sonra := 25) -> void:
	_dugme(n, true)
	await _bekle(3)
	_dugme(n, false)
	await _bekle(sonra)

func _dogru(ad: String, kosul: bool, ek := "") -> void:
	print("KOL %s %s %s" % ["gecti" if kosul else "KALDI", ad, ek])
	if not kosul:
		hata += 1

## Seçimi istenen yazılı düğmeye yön düğmeleriyle götürür; fare ya da doğrudan çağrı yoktur.
func _git(yazi: String) -> bool:
	var o: Odak = Odak._ben
	for deneme in 30:
		o._tara()
		var hedef: Control = null
		for c in o._aday:
			if c is Button and yazi in c.text:
				hedef = c
		if hedef == null:
			return false
		if o.sec == hedef:
			return true
		if not o._gecerli():
			await _bas(12, 14)
			continue
		var f: Vector2 = hedef.get_global_rect().get_center() - o.sec.get_global_rect().get_center()
		var once := o.sec
		var y := (14 if f.x > 0 else 13) if absf(f.x) > absf(f.y) * 1.6 else (12 if f.y > 0 else 11)
		await _bas(y, 14)
		if o.sec == once:
			await _bas((12 if f.y > 0 else 11) if y in [13, 14] else (14 if f.x > 0 else 13), 14)
	return false

## Başlık, kamp, harita, zindan, güç seçimi ve bölüm sonu yalnızca kol olaylarıyla oynanır.
func _kol() -> void:
	Kayit.kahraman("toka").seviye = 9
	Hikaye.zorla = true
	Kayit.veri.hikaye = VeriHikaye.SAHNELER.keys().filter(func(q): return q != "giris")
	var ana = load("res://scripts/ana.gd").new()
	ana.set_meta("testten", true)
	t.add_child(ana)
	await _bekle(20)
	_dogru("başlıkta kol tanındı", await _git("Kamp") and Girdi.kol)
	await _bas(0, 40)
	_dogru("başlıktan kampa", ana._ekran.get_script().resource_path.ends_with("kamp.gd"))
	var k = ana._ekran
	var dem: Vector2 = k._ist[0].poz + Vector2(0.4, 0.9)
	for i in 400:
		var f: Vector2 = dem - k.poz
		if f.length() < 0.35 or not k._yakin.is_empty() and k._yakin.id == "demirci": break
		f = f.normalized()
		_eksen(0, f.x); _eksen(1, f.y)
		await _bekle(1)
	_eksen(0, 0.0); _eksen(1, 0.0)
	await _bekle(5)
	_dogru("sol çubukla demirciye yürüdü", k._yakin.get("id", "") == "demirci")
	await _bas(0, 10)
	_dogru("alt düğme konuşturdu", k._konusma != null)
	for i in 4:
		if k._konusma: await _bas(0, 12)
	await _bekle(20)
	_dogru("demirci ekranı açıldı", k._ekran != null)
	await _bas(10, 20)
	_dogru("R1 kahraman değiştirdi", k._ekran._kahraman == "yelda")
	await _bas(1, 30)
	_dogru("geri düğmesi kampa döndürdü", k._ekran == null)
	await _bas(6, 40)
	_dogru("başlat düğmesi haritaya geçirdi", ana._ekran.get_script().resource_path.ends_with("harita.gd"))
	var h = ana._ekran
	h._gecis = 1.0
	await _bas(10, 20)
	_dogru("R1 ada değiştirdi", h.secili == "egrelti")
	await _bas(9, 20)
	_dogru("ayarlar düğmesine gidildi", await _git("Ayarlar"))
	await _bas(0, 30)
	var ay = h._ui.get_node_or_null("Ayarlar")
	_dogru("ayarlar açıldı", ay != null)
	Ayarlar._son = "genel"
	ay.sayfa("genel")
	await _bas(10, 12)
	await _bas(10, 12)
	_dogru("R1 sekme değiştirdi", ay._sayfa == "ses")
	await _bas(12, 14); await _bas(12, 14)
	var once: float = Kayit.veri.ayar.muzik
	for i in 6:
		if Odak._ben.sec is Slider: break
		await _bas(12, 14)
	await _bas(13, 14)
	_dogru("sürgü kolla kaydı", float(Kayit.veri.ayar.muzik) < once or float(Kayit.veri.ayar.efekt) < 0.9)
	await _bas(10, 12)
	Odak._ben._merkez = Vector2.INF
	var dug: Button = null
	for b in ay.find_children("*", "Button", true, false):
		if b.custom_minimum_size == Vector2(114, 42) and not b.disabled: dug = b  # son satır: ipucu, kol sütunu
	Odak._ben._tara()
	Odak._ben._sec_ayarla(dug)
	await _bas(0, 20)
	_dogru("yeni tuş bekleniyor", not ay._bekleyen.is_empty(), str(ay._bekleyen))
	await _bas(8, 20)
	_dogru("ipucu düğmesi R3 oldu", Girdi.kodlar("ipucu", true)[0] == "d8")
	Girdi.sifirla()
	await _bas(1, 30)
	_dogru("geri düğmesi ayarları kapattı", h._ui.get_node_or_null("Ayarlar") == null)
	_dogru("bölüm düğmesine gidildi", await _git("1. bölüm"))
	await _bas(0, 40)
	var z = ana._ekran
	_dogru("zindan açıldı", z.get("oyuncular") != null)
	_dogru("açılış sahnesi oynuyor", z.has_node("Hikaye"))
	for i in 60:
		if not z.has_node("Hikaye"): break
		await _bas(0, 4)
	await _bekle(20)
	_dogru("sahne alt düğmeyle bitti", not z.has_node("Hikaye") and not z.durdu)
	await _bas(6, 20)
	_dogru("başlat düğmesi molayı açtı", z.durdu and z.hud._pencere != null)
	await _bas(1, 20)
	_dogru("geri düğmesi molayı kapattı", not z.durdu)
	var sec := 0
	var pencere := 0
	var son := {}
	var bek := 0
	var nisanli := 0
	while is_instance_valid(z) and not z.bitti and z.sure < 330.0:
		await t.get_tree().process_frame
		if z.durdu:
			for q in son: _dugme(q, false)
			son = {}
			_eksen(0, 0.0); _eksen(1, 0.0)
			bek += 1
			if bek > 30:
				bek = 0
				if not z.hud.secenekler.is_empty(): sec += 1
				else: pencere += 1
				await _bas(0 if not z.hud.secenekler.is_empty() else 1, 10)
			continue
		var o = z.ben()
		o.can = maxf(o.can, o.maxcan * 0.5)
		t.dusun(z, o, 1.0 / 60.0)
		var g: Dictionary = o.girdi.duplicate()
		_eksen(0, g.yon.x); _eksen(1, g.yon.y)
		for q in [[2, g.saldir], [1, g.beceri], [3, g.ozel], [0, g.kac], [10, g.etkiles and int(z.sure * 5.0) % 2 == 0]]:
			if q[1] != son.has(q[0]):
				_dugme(q[0], q[1])
				if q[1]: son[q[0]] = true
				else: son.erase(q[0])
		if Girdi._hedef != null: nisanli += 1
		if t.a.has("iz") and int(z.sure / 10.0) != int((z.sure - 1.0 / 60.0) / 10.0): OtoOda.iz(z)
	for q in son: _dugme(q, false)
	_eksen(0, 0.0); _eksen(1, 0.0)
	_dogru("bölüm kolla bitti", z.bitti and z.ben().can > 0.0, "sure=%.0f güç seçimi=%d öbür pencere=%d yenilen=%d otomatik nişan karesi=%d" % [z.sure, sec, pencere, z.oldurulen, nisanli])
	_dogru("güçler kolla seçildi", sec > 0 and z.ben().nimet.size() > 0)
	await _bekle(40)
	_dogru("bölüm sonunda haritaya dön", await _git("Haritaya dön"))
	await _bas(0, 40)
	_dogru("haritaya dönüldü", ana._ekran.get_script().resource_path.ends_with("harita.gd"))
	# kollu nişan: sağ çubuk
	Hikaye.zorla = false
	ana.zindan("ayaz", 1)
	await _bekle(10)
	z = ana._ekran
	_eksen(2, 0.0); _eksen(3, -1.0)
	await _bekle(6)
	_dogru("sağ çubuk nişan aldı", z.ben().bak.dot(Vector2.UP) > 0.95)
	_eksen(3, 0.0)
	Odak._ben._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _bekle(5)
	_dogru("odak gidince mola", z.durdu and z.hud._pencere.has_meta("mola"))
	for tur in ["market", "gunluk", "kahramanlar"]:
		ana.call(tur)
		await _bekle(40)
		await _bas(1, 30)
		_dogru("%s ekranından geri" % tur, ana._ekran.get_script().resource_path.ends_with("harita.gd"))
	t._tus(KEY_W, true)
	await _bekle(3)
	t._tus(KEY_W, false)
	_dogru("klavyeye basınca simgeler döndü", not Girdi.kol)
	ana.queue_free()
	Hikaye.zorla = false

# ================= kayıt =================
func _yaz_dosya(yer: String, m: String) -> void:
	var f := FileAccess.open(yer, FileAccess.WRITE)
	f.store_string(m)
	f.close()

func _kayit() -> void:
	var y := "user://deneme_kayit.json"
	for e in ["", ".yedek", ".gecici", ".bozuk"]: DirAccess.remove_absolute(y + e)
	Kayit.yol = y
	Kayit.yazma = true
	Kayit.yukle()
	_dogru("dosya yokken boş kayıt", int(Kayit.veri.altin) == 0 and Kayit.kurtarildi == "")
	Kayit.veri.altin = 100
	Kayit.kaydet()
	Kayit.veri.altin = 200
	Kayit.kaydet()
	_dogru("geçici dosya kalmaz, yedek bir öncekidir", not FileAccess.file_exists(y + ".gecici") and int(Kayit._coz(y).altin) == 200 and int(Kayit._coz(y + ".yedek").altin) == 100)
	var tam := FileAccess.get_file_as_string(y)
	for q in [["yarım kalmış", tam.left(tam.length() / 2)], ["boş", ""], ["sıfır dolu", "\u0001\u0001\u0001"], ["başka bir şey", "[1,2,3]"], ["türü bozuk", "{\"altin\": 5, \"kahramanlar\": null}"]]:
		Kayit.veri.altin = 100
		Kayit._saglam = false
		_yaz_dosya(y + ".yedek", tam.replace("\"altin\":200", "\"altin\":100"))
		_yaz_dosya(y, q[1])
		Kayit.yukle()
		_dogru("%s dosyada yedekten döndü" % q[0], Kayit.kurtarildi == "yedek" and int(Kayit.veri.altin) == 100, "altin=%d" % int(Kayit.veri.altin))
		Kayit.kaydet()
		_dogru("sonraki kayıt bozuğu yedeğin üstüne yazmadı", Kayit._coz(y) != null and Kayit._coz(y + ".yedek") != null and FileAccess.file_exists(y + ".bozuk"))
	DirAccess.remove_absolute(y)
	Kayit.yukle()
	_dogru("asıl dosya silinmişse yedekten döndü", Kayit.kurtarildi == "yedek" and int(Kayit.veri.altin) == 100)
	_yaz_dosya(y, "{")
	_yaz_dosya(y + ".yedek", "{")
	Kayit.yukle()
	_dogru("ikisi de bozuksa yeni kayıt, bozuğu saklar", Kayit.kurtarildi == "sifir" and int(Kayit.veri.altin) == 0 and FileAccess.file_exists(y + ".bozuk"))
	# deneme düğmesi açık kalmış eski kayıt
	var v: Dictionary = Kayit._bos()
	v.hepsi_acik = true
	v.acilan = {"ayaz": 2, "demirkale": 3}
	v.ilk_boss = {"ayaz_1": true, "demirkale_1": true, "demirkale_2": true}
	v.altin = 777
	v.ayar = {"muzik": 0.4, "efekt": 0.9, "sarsinti": true, "yuksek": false}
	_yaz_dosya(y, JSON.stringify(v))
	Kayit.normal_say = true
	Kayit.yukle()
	_dogru("deneme düğmesi kapandı, kilitler normale döndü", not Kayit.veri.hepsi_acik and not Kayit.bolge_acik("egrelti") and not Kayit.bolge_acik("demirkale"))
	_dogru("ilerleme silinmedi", int(Kayit.veri.acilan.demirkale) == 3 and int(Kayit.veri.altin) == 777 and Kayit.veri.ilk_boss.has("demirkale_2"))
	for b in ["ayaz", "egrelti", "kizil"]: Kayit.veri.ilk_boss[b + "_3"] = true
	_dogru("sırası gelince ada kaldığı yerden açıldı", Kayit.bolge_acik("demirkale"))
	_dogru("eski grafik ayarı çevrildi", Kalite.duzey() == 0 and is_equal_approx(float(Kayit.veri.ayar.muzik), 0.4) and Kayit.veri.ayar.has("dil"))
	var h := Control.new()
	t.add_child(h)
	Ayarlar._son = "genel"
	var a := Ayarlar.ac(h)
	await _bekle(2)
	_dogru("normal sürümde deneme düğmesi yok", a.find_children("*", "Label", true, false).all(func(l): return not "Deneme" in l.text))
	h.queue_free()
	Kayit.normal_say = false
	for e in ["", ".yedek", ".gecici", ".bozuk"]: DirAccess.remove_absolute(y + e)
	Kayit.yol = Kayit.YOL
	Kayit.yazma = false

## Üç kalite düzeyi, çözünürlük ölçeği ve renk körü dostu uyarılar aynı karede.
func _kalite() -> void:
	RenderingServer.render_loop_enabled = false
	var z = _zin("egrelti", 3)
	z.set_physics_process(false)
	var d := []
	for q in [["buzcuk", Vector2(150, -40)], ["taskafa", Vector2(-170, 30)]]:
		z._dusman_koy(q[0], z.ben().poz + q[1])
		var c = z.dusmanlar[-1]
		c.durum = "hazir"
		c.td = 0.38
		c.hedef = Vector2.RIGHT if q[0] == "taskafa" else Vector2.LEFT
		d.append(c)
	z.etkiler.append({"tur": "tehlike", "poz": z.ben().poz + Vector2(0, 110), "bicim": "daire", "r0": 0.0, "r": 90.0, "aci": 0.0, "t": 0.6, "vakit": 1.0, "kal": 0.4, "sure": 1.4, "model": "", "gen": 1.0, "uz": 1.0})
	z.hud._duy = {}
	await _bekle(12)
	z.hud._duy = {}
	for n in [2, 1, 0]:
		Kalite.duzey_sec(n)
		await _cek("kalite_%d" % n)
		_dogru("kalite %d uygulandı" % n, z.gor._sis.visible == (n >= 1) and (Kalip.malzeme().next_pass != null) == (n >= 1) and t.get_viewport().msaa_3d == n)
	Kalite.duzey_sec(2)
	Kayit.veri.ayar.olcek = 0.5
	Kalite.uygula(false)
	await _cek("kalite_olcek50")
	Kayit.veri.ayar.olcek = 1.0
	Kalite.uygula(false)
	Kayit.veri.ayar.uyari_rengi = true
	for c in d: c.uyari = {}
	z.etkiler[0].erase("_n")
	z.etkiler[0] = z.etkiler[0].duplicate()
	await _bekle(3)
	await _cek("kalite_uyari")
	z.queue_free()
