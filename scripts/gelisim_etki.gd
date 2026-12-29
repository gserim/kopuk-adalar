class_name GelisimEtki
## Kalıcı gelişimin zindandaki uygulaması: yetenekler, efsane silahlar, iksirler, hayvan seviyesi.
## zindan.gd yalnızca buradaki fonksiyonları çağırır. Durum oyuncuda (yet, gel, kemer, iksir_t),
## düşmanda ve hayvanda (gel) düz değerlerle durur.

static func yt(o, ad: String) -> int:
	return int(o.yet.get(ad, 0))

static func ef(o) -> String:
	return o.silah.get("efsane", "")

## Her n. çağrıda true döner.
static func _say(o, ad: String, n: int) -> bool:
	o.gel[ad] = int(o.gel.get(ad, 0)) + 1
	if o.gel[ad] >= n:
		o.gel[ad] = 0
		return true
	return false

static func _acik(o, ad: String) -> bool:  # süreli etki sürüyor mu
	return float(o.gel.get(ad, 0.0)) > 0.0

static func _gecerli(z, d) -> bool:
	return d.can > 0.0 and not d.durum in z.GIZLI

static func _yakindakiler(z, p: Vector2, r: float, haric = null) -> Array:
	var l: Array = z.dusmanlar.filter(func(d): return d != haric and _gecerli(z, d) and d.poz.distance_to(p) < r + d.r * 0.5)
	l.sort_custom(func(a, b): return a.poz.distance_squared_to(p) < b.poz.distance_squared_to(p))
	return l

static func _sersem(d, sure: float) -> void:
	if d.boss:
		d.usu = maxf(d.usu, sure)
	else:
		d.sersem = maxf(d.sersem, sure)

# ---------- ek hasar (kendisi yeni etki doğurmaz, özel gücü doldurmaz) ----------
static func _vur(z, d, hasar: float, yon: Vector2, itme: float, o) -> void:
	var once: bool = o.gel.get("ic", false)
	var oz: float = o.ozel
	o.gel.ic = true
	z.vur(d, hasar * Gelisim.ETKI_CARPAN, yon, itme, o, true)
	o.gel.ic = once
	o.ozel = oz

static func _patlat(z, p: Vector2, r: float, carpan: float, o, renk: Color, sersem := 0.0) -> void:
	var once: bool = o.gel.get("ic", false)
	var oz: float = o.ozel
	o.gel.ic = true
	z.patlat(p, r, z._guc(o) * carpan * Gelisim.ETKI_CARPAN, o, renk, sersem)
	o.gel.ic = once
	o.ozel = oz

## Gecikmeli patlama. ek: yan, usu (sn)
static func _gecikmeli(z, o, p: Vector2, r: float, sure: float, carpan: float, renk: Color, ek := {}) -> void:
	z.etkiler.append({"tur": "g_patlama", "poz": p, "r": r, "t": 0.0, "sure": sure, "carpan": carpan, "renk": renk, "sahip": o}.merged(ek))

## Yerde kalan dost alan. ek: yan, usu (sn), sifa (tik başına can oranı), cek (hız), izle (sahibini takip eder)
static func _alan(z, o, p: Vector2, r: float, sure: float, carpan: float, renk: Color, ek := {}) -> void:
	z.etkiler.append({"tur": "g_alan", "poz": p, "r": r, "t": 0.0, "sure": sure, "tik": 0.15, "carpan": carpan, "renk": renk, "sahip": o}.merged(ek))

static func _yazi(z, p: Vector2, m: String, c: Color) -> void:
	z.yazilar.append({"p": p, "y": 1.5, "m": m, "t": 0.0, "c": c, "b": 18})

## Yetenekten doğan küçük fişek; patlaması özel gücü doldurmaz.
static func _ek_fisek(z, o, p: Vector2, sure: float, r: float, carpan: float) -> Dictionary:
	z._fisek_at(o, p, sure, r, carpan)
	z.etkiler.back().ek = true
	return z.etkiler.back()

# ---------- oyuncu ----------
static func oyuncu_hazirla(_z, o) -> void:
	o.yet = Kayit.veri.yetenek.get(o.id, {}).duplicate()
	o.kemer = Gelisim.kemer_hazirla()
	o.maxcan *= can_carpani(o)
	o.can = o.maxcan

static func can_carpani(o) -> float:
	return 1.0 + Gelisim.KOK_CAN * yt(o, "kok")

static func guc(o) -> float:
	var c := 1.0 + Gelisim.KOL_HASAR * yt(o, "kol")
	if o.iksir_t.has("kor"):
		c *= 1.0 + float(Gelisim.IKSIRLER.kor.deger)
	if _acik(o, "ikram_t"):
		c *= 1.18
	return c

static func hiz(o) -> float:
	return 1.0 + float(Gelisim.IKSIRLER.ruzgar.deger) if o.iksir_t.has("ruzgar") else 1.0

## Saldırı süresini kısaltan çarpan.
static func atak_suresi(o) -> float:
	var c := 1.0
	if o.iksir_t.has("ruzgar"):
		c /= 1.0 + float(Gelisim.IKSIRLER.ruzgar.deger)
	if yt(o, "ilmek_isinan"):
		c /= 1.0 + 0.18 * float(o.gel.get("isi", 0.0))
	return c

## Her karede, oyuncu işlenmeden önce.
static func oyuncu(z, o, dt: float) -> void:
	for ad in o.gel:
		if (ad as String).ends_with("_t"):
			o.gel[ad] = maxf(0.0, float(o.gel[ad]) - dt)
	for id in o.iksir_t.keys():
		o.iksir_t[id] -= dt
		if o.iksir_t[id] <= 0.0:
			o.iksir_t.erase(id)
	if o.iksir_t.has("serin"):
		o.soguk = 0.0
	if not o.iksir_t.is_empty() and z.rng.randf() < 0.2:
		z._parca(o.poz + Vector2(z.rng.randf_range(-14, 14), -10), 1, Gelisim.IKSIRLER[o.iksir_t.keys()[0]].renk, 20, 5, -140)
	if yt(o, "cevik"):  # bekleme biraz daha hızlı akar
		o.kac_cd = maxf(0.0, o.kac_cd - dt * (1.0 / (1.0 - Gelisim.CEVIK_SURE * yt(o, "cevik")) - 1.0))
	var n := int(o.girdi.get("iksir", 0))
	if n > 0:
		o.girdi.iksir = 0
		iksir_ic(z, o, n - 1)
	match o.id:
		"yelda":
			var bekledi := float(o.gel.get("sabir", 0.0))
			if o.sal >= 0.0 and bekledi > 0.0:
				o.gel.sabir_hazir = bekledi
			o.gel.sabir = 0.0 if o.sal >= 0.0 else bekledi + dt
		"ilmek":
			o.gel.isi = clampf(float(o.gel.get("isi", 0.0)) + (dt / 2.5 if o.sal >= 0.0 else -dt * 1.5), 0.0, 1.0)
		"bakrac":
			_siper(z, o, dt)

static func _siper(z, o, dt: float) -> void:
	if o.kalkan_t > 0.0:
		o.gel.siper = true
		if o.birikim > 0.0:
			o.gel.yuttu = true
		if yt(o, "bakrac_sicak"):
			o.gel.sicak = float(o.gel.get("sicak", 0.0)) - dt
			if o.gel.sicak <= 0.0:
				o.gel.sicak = 0.4
				z.etkiler.append({"tur": "dalga", "poz": o.poz, "r": 135.0, "t": 0.0, "sure": 0.35, "renk": Color("ff8a3b")})
				for d in _yakindakiler(z, o.poz, 135.0):
					d.yan = maxf(d.yan, 2.0)
					_vur(z, d, z._guc(o) * 0.35, (d.poz - o.poz).normalized(), 40.0, o)
	elif o.gel.get("siper", false):
		o.gel.siper = false
		if o.gel.get("yuttu", false) and yt(o, "bakrac_kalayli"):
			o.kabuk = true
			_yazi(z, o.poz, "Kalaylandı", Color("cfe3f5"))
		o.gel.yuttu = false

# ---------- iksir ----------
## Tuş basılınca bir kez 1 veya 2 döner. Nimet penceresinde basılı kalan tuş iksir içirmez.
static func iksir_tusu(z) -> int:
	var simdi := Engine.get_physics_frames()
	var ara := simdi - int(z._kullanildi.get("iksir_an", simdi))
	z._kullanildi["iksir_an"] = simdi
	var r := 0
	for i in Gelisim.KEMER_GOZ:
		var b := Girdi.basili("iksir%d" % (i + 1))
		var yeni: bool = z._yeni("iksir%d" % i, b)
		if yeni and ara < 20:
			r = i + 1
	return r

static func iksir_ic(z, o, goz: int) -> void:
	if goz >= o.kemer.size() or o.can <= 0.0 or z.bitti or _acik(o, "iksir_ara_t"):
		return
	var k: Dictionary = o.kemer[goz]
	if k.id == "" or int(k.adet) <= 0:
		return
	k.adet = int(k.adet) - 1
	o.gel.iksir_ara_t = Gelisim.IKSIR_ARA
	if o == z.ben():  # yalnızca bu bilgisayardaki oyuncunun kaydından düşer
		Gelisim.iksir_ekle(k.id, -1)
	elif z.ag:
		z.ag.kisiye(o, ["iksir", k.id])
	var v: Dictionary = Gelisim.IKSIRLER[k.id]
	match k.id:
		"nar": o.can = minf(o.maxcan, o.can + o.maxcan * float(v.deger))
		"cosku":
			o.beceri_cd = 0.0
			o.ozel = minf(100.0, o.ozel + float(v.deger))
	if float(v.sure) > 0.0:
		o.iksir_t[k.id] = float(v.sure)
	z.Ses_cal("iksir_ic", 2)
	z._parca(o.poz + Vector2(0, -26), 22, v.renk, 170, 6, -150)
	_yazi(z, o.poz, v.ad, v.renk)

# ---------- saldırı ----------
## Saldırının vurduğu ya da atışın çıktığı karede bir kez çalışır.
static func saldiri(z, o, v: Dictionary) -> void:
	if not o.vurdu:
		o.gel.saldirdi = false
		o.gel.son_sal = o.sal
		return
	var yeni: bool = not o.gel.get("saldirdi", false) or o.sal < float(o.gel.get("son_sal", 0.0))
	o.gel.saldirdi = true
	o.gel.son_sal = o.sal
	if not yeni:
		return
	var agir: bool = o.kombo == 2
	var e := ef(o)
	var m: Dictionary = z.mermiler.back() if not z.mermiler.is_empty() and v.silah_tipi in ["yay", "zemberek", "simit", "usturlap", "tabanca", "ney"] else {}
	match v.silah_tipi:
		"cekic":
			if agir:
				if yt(o, "toka_kor"):
					for d in _yakindakiler(z, o.poz + o.bak * 55.0, 75.0):
						d.yan = maxf(d.yan, 2.0)
				if yt(o, "toka_ocak") and _say(o, "ocak", 2):
					_alan(z, o, o.poz + o.bak * 95.0, 82.0, 3.0, 0.16, Color("ff8a3b"))
				if e == "dag_deviren":
					for i in 3:
						_gecikmeli(z, o, o.poz + o.bak * (120.0 + i * 72.0), 58.0, 0.12 + i * 0.13, 0.45, Color("d9b48a"))
		"yay":
			if yt(o, "yelda_temren") and _say(o, "temren", 4):
				m.delici = true
				m.hasar *= 1.15
			if yt(o, "yelda_sabir") and float(o.gel.get("sabir_hazir", 0.0)) >= 1.0:
				m.delici = true
				m.hasar *= 2.5
				m.gen = 18.0
				z.etkiler.append({"tur": "dalga", "poz": o.poz + o.bak * 30.0, "r": 46.0, "t": 0.0, "sure": 0.25, "renk": Color("ffe9a8")})
			o.gel.sabir_hazir = 0.0
			if e == "gok_tuyu" and _say(o, "gok", 6):
				for d in _yakindakiler(z, o.poz, 420.0).slice(0, 3):
					z.etkiler.append({"tur": "sutun", "poz": d.poz, "t": 0.0, "sure": 0.3})
					_vur(z, d, z._guc(o) * 1.0, Vector2.ZERO, 0.0, o)
		"kapak":
			if agir and yt(o, "bakrac_cin"):
				z.etkiler.append({"tur": "dalga", "poz": o.poz, "r": 125.0, "t": 0.0, "sure": 0.3, "renk": Color("ffd08a")})
				for d in _yakindakiler(z, o.poz, 125.0):
					_sersem(d, 0.45)
			if agir and e == "savrulan_sini":
				z.mermiler.append({"tur": "simit", "model": "kapak", "ek": true, "poz": o.poz + o.bak * 24.0, "hiz": o.bak * 620.0, "hasar": z._guc(o) * 0.75 * Gelisim.ETKI_CARPAN, "dost": true, "omur": 2.0, "gidis": 0.38, "sahip": o, "vurulan": [], "delici": true, "gen": 20.0})
		"boru":
			var f: Dictionary = z.etkiler.back()
			f.ana = true
			if yt(o, "fitil_misket") and _say(o, "misket", 3):
				f.misket = true
			if e == "dugun_alayi" and _say(o, "alay", 4):
				for i in 6:
					var h: Vector2 = f.poz + Vector2.from_angle(TAU * i / 6.0) * 70.0
					_ek_fisek(z, o, h, float(f.sure) + 0.12 + i * 0.05, 48.0, 0.25)
		"tabanca":
			if yt(o, "cark_sek") and _say(o, "sek", 5):
				m.sek = 2
			if e == "vizilti" and _say(o, "viz", 8):
				z.mermiler.append({"tur": "yildiz", "tek": true, "ek": true, "poz": o.poz + o.bak * 28.0, "hiz": o.bak.rotated(0.5) * 540.0, "hasar": z._guc(o) * 2.4 * Gelisim.ETKI_CARPAN, "dost": true, "omur": 1.3, "sahip": o, "vurulan": [], "gen": 15.0})
		"ney":
			m.ana = true
			if yt(o, "nefes_uclu") and _say(o, "uclu", 3):
				for y in [-0.32, 0.32]:
					var q: Dictionary = m.duplicate()
					q.hiz = (m.hiz as Vector2).rotated(y)
					q.vurulan = []
					q.hasar = float(m.hasar) * 0.36 * Gelisim.ETKI_CARPAN
					q.erase("ana")
					q.ek = true
					z.mermiler.append(q)
		"zemberek":
			if yt(o, "ilmek_uclu") and _say(o, "uclu", 6):
				for y in [-0.18, 0.18]:
					var q: Dictionary = m.duplicate()
					q.hasar = float(m.hasar) * 0.5
					q.ek = true
					q.hiz = (m.hiz as Vector2).rotated(y)
					q.vurulan = []
					z.mermiler.append(q)
		"simit":
			m.ana = true
			if e == "ikiz_halka":
				var q: Dictionary = m.duplicate()
				q.hiz = (m.hiz as Vector2).rotated(0.36)
				q.vurulan = []
				q.hasar = float(m.hasar) * 0.25
				q.ek = true
				m.hiz = (m.hiz as Vector2).rotated(-0.06)
				z.mermiler.append(q)
		"yatagan":
			if agir and yt(o, "poyraz_hilal"):
				z.mermiler.append({"tur": "dalga", "ek": true, "poz": o.poz + o.bak * 26.0, "hiz": o.bak * 520.0, "hasar": z._guc(o) * 0.7 * Gelisim.ETKI_CARPAN, "dost": true, "omur": 0.45, "sahip": o, "vurulan": [], "delici": true, "gen": 22.0})
		"usturlap":
			if yt(o, "zuhre_ikiz") and _say(o, "ikiz", 3):
				var q: Dictionary = m.duplicate()
				q.hiz = (m.hiz as Vector2).rotated(0.45)
				q.vurulan = []
				q.hasar = float(m.hasar) * 0.45
				q.ek = true
				m.hiz = (m.hiz as Vector2).rotated(-0.2)
				z.mermiler.append(q)
			if e == "kuyruklu" and _say(o, "kuyruk", 5):
				m.delici = true
				m.hasar *= 1.5
				m.gen = 24.0
				m.boy = 1.9

# ---------- beceri ve özel güç ----------
static func beceri(z, o) -> void:
	var dolu: bool = o.can >= o.maxcan * 0.9
	z._beceri(o)
	match o.id:
		"toka":
			if yt(o, "toka_artci"):
				_gecikmeli(z, o, o.poz, 160.0, 0.5, 0.9, Color("ffd08a"))
			if yt(o, "toka_nasir"):
				o.gel.nasir_t = 4.0
		"yelda":
			if yt(o, "yelda_genis"):
				for i in [-3, 3]:
					z._ok_at(o, o.bak.rotated(i * 0.17), 1.05)
			if yt(o, "yelda_geri"):
				o.kac_t = 0.16
				o.kac_yon = -o.bak
				o.korunma = maxf(o.korunma, 0.35)
		"nefes":
			if yt(o, "nefes_ninni"):
				for d in _yakindakiler(z, o.poz, 230.0):
					_sersem(d, 1.2)
			if yt(o, "nefes_tasan") and dolu:
				o.kabuk = true
		"susam":
			if yt(o, "susam_bes"):
				for i in [-2, 2]:
					z.yerdekiler.append({"tur": "simit", "poz": o.poz, "hiz": Vector2.from_angle(o.bak.angle() + i * 0.9) * 330.0, "deger": 0, "t": 0.0})
			if yt(o, "susam_tepsi"):
				_patlat(z, o.poz, 130.0, 1.5, o, Color("ffb04a"))
				for d in _yakindakiler(z, o.poz, 130.0):
					d.yan = maxf(d.yan, 2.5)
		"poyraz":
			o.gel.adim_t = 0.45
			if yt(o, "poyraz_iz"):
				for i in 4:
					_gecikmeli(z, o, o.poz + o.bak * (30.0 + i * 72.0), 52.0, 0.5 + i * 0.07, 0.8, Color("7ff0f5"))
		"zuhre":
			if yt(o, "zuhre_yorunge"):
				z.etkiler.append({"tur": "g_yorunge", "poz": o.poz, "r": 92.0, "t": 0.0, "sure": 5.0, "tik": 0.0, "sahip": o})

static func ozel(z, o) -> void:
	z._ozel(o)
	var son: Dictionary = z.etkiler.back() if not z.etkiler.is_empty() else {}
	match o.id:
		"toka":
			if yt(o, "toka_ikiz"):
				var y := _yakindakiler(z, son.poz, 420.0)
				z.etkiler.append({"tur": "ors", "poz": y.back().poz if not y.is_empty() else son.poz, "r": 125.0, "t": -0.4, "sure": 0.55, "sahip": o, "vurdu": false, "carpan": 0.45})
		"yelda":
			if yt(o, "yelda_gezgin"):
				son.sure += 0.8
		"bakrac":
			if yt(o, "bakrac_tasan"):
				son.sure += 1.5
		"susam":
			if yt(o, "susam_firin"):
				_alan(z, o, o.poz, 135.0, 6.0, 0.22, Color("ffae4a"), {"izle": true})
		"zuhre":
			if yt(o, "zuhre_tam"):
				son.sure += 0.6

# ---------- hasar ----------
static func vurus_once(z, d, hasar: float, o) -> float:
	o.gel.ozel_once = o.ozel
	if float(d.gel.get("yara", 0.0)) > z.t:
		hasar *= 1.18
		o.can = minf(o.maxcan, o.can + o.maxcan * 0.004)
	if float(d.gel.get("iz", 0.0)) > z.t:  # Çomar'ın uluması
		hasar *= 1.15
	if o.gel.get("ic", false):
		return hasar
	if _acik(o, "okuma_t"):
		o.gel.okuma_t = 0.0
		hasar *= 2.5
		z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 70.0, "t": 0.0, "sure": 0.25, "renk": Color("7ff0f5")})
	if ef(o) == "tas_catlatan" and d.usu > 0.0:
		hasar *= 1.25
	return hasar

static func vurus_sonra(z, d, hasar: float, kritik: bool, o) -> void:
	if yt(o, "cosku") and not o.gel.get("ic", false):
		o.ozel = minf(100.0, o.ozel + minf(hasar * 0.16, 6.0) * Gelisim.COSKU_OZEL * yt(o, "cosku"))
	if o.gel.get("ic", false):
		return
	if float(d.gel.get("bag", 0.0)) > z.t:
		for e in z.dusmanlar:
			if e != d and float(e.gel.get("bag", 0.0)) > z.t and _gecerli(z, e):
				z.etkiler.append({"tur": "zincir", "poz": d.poz, "son": e.poz, "t": 0.0, "sure": 0.15})
				e.can -= Boss.hasar_al(z, e, hasar * 0.12) if Boss.benim(e) else hasar * 0.12
				e.parla = 1.0
	match ef(o):
		"kul_doguran":
			if kritik:
				d.yan = maxf(d.yan, 3.0)
		"miknatis":
			d.gel.percin = int(d.gel.get("percin", 0)) + 1
			if d.gel.percin >= 8:
				d.gel.percin = 0
				_patlat(z, d.poz, 95.0, 0.95, o, Color("9fc4e8"))
		"gelin_teli":
			if _say(o, "tel", 3):
				var y := _yakindakiler(z, d.poz, 230.0, d)
				if not y.is_empty():
					z.etkiler.append({"tur": "zincir", "poz": d.poz, "son": y[0].poz, "t": 0.0, "sure": 0.25})
					_vur(z, y[0], hasar * 0.6, (d.poz - y[0].poz).normalized(), 90.0, o)
		"kizil_yumak":
			if _say(o, "yumak", 40):
				z.Ses_cal("ok", 2)
				for i in 16:
					var y := Vector2.from_angle(TAU * i / 16.0)
					z.mermiler.append({"tur": "igne", "ek": true, "poz": o.poz + y * 26.0, "hiz": y * 760.0, "hasar": z._guc(o) * 1.6 * Gelisim.ETKI_CARPAN, "dost": true, "omur": 0.42, "sahip": o, "vurulan": [], "delici": true})
		"tas_catlatan":
			d.gel.catlak = int(d.gel.get("catlak", 0)) + 1
			if d.gel.catlak >= 5:
				d.gel.catlak = 0
				_sersem(d, 0.8)
				z._parca(d.poz, 10, Color("d9d2c0"), 220, 6, 300)
		"bulbul":
			o.can = minf(o.maxcan, o.can + o.maxcan * 0.01)
		"doymaz_kazan":
			if _say(o, "kazan", 10):
				_alan(z, o, d.poz, 92.0, 2.8, 0.16, Color("ffb45e"), {"usu": 0.5, "sifa": 0.012})
		"yedi_ruzgar":
			if _say(o, "yedi", 7):
				z.Ses_cal("kilic", 3)
				for i in 2:
					z.etkiler.append({"tur": "kavis", "poz": o.poz + Vector2(0, -20), "aci": o.bak.angle() + PI * i, "r": 145.0, "t": 0.0, "sure": 0.25, "agir": false, "ters": false, "renk": Color("7ff0f5")})
				for q in _yakindakiler(z, o.poz, 145.0):
					_vur(z, q, z._guc(o) * 1.1, (q.poz - o.poz).normalized(), 200.0, o)
		"gelincik":
			if kritik:
				d.gel.yara = z.t + 4.0
				z._parca(d.poz + Vector2(0, -d.r), 10, Color("ff4a5a"), 180, 6, 200)

## Oyuncuya darbe gelirken, korunma hesaplanmadan önce.
static func darbe_geldi(z, o) -> void:
	if o.kac_t > 0.0 and yt(o, "poyraz_okuma") and o.can > 0.0 and not _acik(o, "okuma_t"):
		o.gel.okuma_t = 3.0
		_yazi(z, o.poz, "Okudun!", Color("7ff0f5"))

static func hasar_al(z, o, hasar: float, yon: Vector2) -> float:
	if _acik(o, "nasir_t") or _acik(o, "goz_t"):
		hasar *= 0.7
	if o.iksir_t.has("tas"):
		hasar *= 1.0 - float(Gelisim.IKSIRLER.tas.deger)
	if yt(o, "bakrac_tepme") and yon.dot(o.bak) < -0.2:
		var y := _yakindakiler(z, o.poz - yon * 50.0, 110.0)
		if not y.is_empty():
			_vur(z, y[0], hasar * 2.0, -yon, 420.0, o)
			z.etkiler.append({"tur": "itis", "poz": o.poz + o.bak * 30.0, "aci": o.bak.angle(), "r": 40.0, "t": 0.0, "sure": 0.18})
	return hasar

static func oldu(z, d) -> void:
	for o in z.oyuncular:
		if o.can <= 0.0:
			continue
		if yt(o, "poyraz_esinti") and _acik(o, "adim_t") and d.poz.distance_to(o.poz) < 260.0:
			o.beceri_cd = 0.0
		match ef(o):
			"kul_doguran":
				if d.yan > 0.0 and not d.boss:
					_patlat(z, d.poz, 100.0, 0.8, o, Color("ff7a3b"))
					for e in _yakindakiler(z, d.poz, 100.0, d):
						e.yan = maxf(e.yan, 3.0)
			"gece_gobegi":
				if not d.boss and z.etkiler.filter(func(e): return e.tur == "kuyu" and e.get("kucuk", false)).size() < 3:
					z.etkiler.append({"tur": "kuyu", "kucuk": true, "poz": d.poz, "r": 120.0, "t": 0.0, "sure": 1.3, "sahip": o, "tik": 0.1})

# ---------- mermi ----------
static func mermi_carpti(z, m: Dictionary, d) -> void:
	var o = m.sahip
	if m.get("ek", false):  # yetenekten doğan mermi özel gücü doldurmaz
		o.ozel = minf(o.ozel, float(o.gel.get("ozel_once", o.ozel)))
	var tur: String = m.get("tur", "ok")
	if tur == "ok" and ef(o) == "sekmec" and not m.has("sekti"):
		m.sekti = true
		_sektir(z, m, d, 0.45, {"sekti": true})
	elif int(m.get("sek", 0)) > 0:
		_sektir(z, m, d, 0.8, {"sek": int(m.sek) - 1})
	elif tur == "yildiz" and yt(o, "zuhre_takim") and not m.has("tek"):
		for e in _yakindakiler(z, d.poz, 260.0, d).slice(2, 4):
			z.etkiler.append({"tur": "zincir", "poz": d.poz, "son": e.poz, "t": 0.0, "sure": 0.22})
			_vur(z, e, float(m.hasar) * 0.5, (e.poz - d.poz).normalized(), 60.0, o)
	elif tur == "ates" and int(m.get("patlar", 0)) > 0:  # Kül'ün büyümüş ateşi
		z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 78.0, "t": 0.0, "sure": 0.25, "renk": Color("ff8a3b")})
		for e in _yakindakiler(z, d.poz, 78.0, d):
			_vur(z, e, float(m.hasar) * 0.6, (e.poz - d.poz).normalized(), 60.0, o)
			e.yan = maxf(e.yan, 2.0)
	elif m.get("buhar", false):
		z.etkiler.append({"tur": "dalga", "poz": d.poz, "r": 80.0, "t": 0.0, "sure": 0.22, "renk": Color("e8f0f5")})
		for e in _yakindakiler(z, d.poz, 80.0, d):
			_vur(z, e, float(m.hasar) * 0.8, (e.poz - d.poz).normalized(), 120.0, o)

static func _sektir(z, m: Dictionary, d, oran: float, ek: Dictionary) -> void:
	var y := _yakindakiler(z, d.poz, 270.0, d).filter(func(q): return not m.vurulan.has(q))
	if y.is_empty():
		return
	var q := m.duplicate()
	q.erase("_n")
	q.erase("delici")
	q.poz = d.poz + Vector2(0, -d.r * 0.4)
	q.hiz = (y[0].poz - d.poz).normalized() * (m.hiz as Vector2).length()
	q.hasar = float(m.hasar) * oran
	q.omur = 0.45
	q.vurulan = [d]
	q.ek = true
	z.mermiler.append(q.merged(ek, true))

static func mermi_bitti(z, m: Dictionary) -> void:
	if m.get("tur", "") == "dalga" and m.get("ana", false) and m.omur <= 0.0 and yt(m.sahip, "nefes_yanki"):
		var q := m.duplicate()
		q.erase("_n")
		q.erase("ana")
		q.hiz = -(m.hiz as Vector2)
		q.hasar = float(m.hasar) * 0.22
		q.ek = true
		q.omur = 0.55
		q.vurulan = []
		z.mermiler.append(q)

# ---------- kule, tuzak, uçan simit ----------
static func dunya(z, dt: float) -> void:
	for q in z.tuzaklar:
		if yt(q.sahip, "fitil_cazip"):
			for d in _yakindakiler(z, q.poz, 190.0):
				if not d.boss:
					z.yurut(d, (q.poz - d.poz).limit_length(95.0 * dt), d.r * 0.7)
	for k in z.kuleler:
		var o = k.sahip
		if k.geri >= 1.0 and yt(o, "cark_buhar"):  # bu karede ateş etti
			k.atis = int(k.get("atis", 0)) + 1
			if k.atis % 4 == 0:
				for i in range(z.mermiler.size() - 1, -1, -1):
					var m: Dictionary = z.mermiler[i]
					if m.get("tur", "") == "percin" and m.dost and m.poz.distance_to(k.poz) < 24.0:
						m.buhar = true
						break
		if yt(o, "cark_tamir") and o.can > 0.0 and o.poz.distance_to(k.poz) < 125.0:
			o.can = minf(o.maxcan, o.can + o.maxcan * 0.012 * dt)
			if not k.ek:
				k.omur += dt * 0.5
		if yt(o, "cark_yuruyen") and o.poz.distance_to(k.poz) > 170.0:
			z.yurut(k, (o.poz - k.poz).normalized() * 175.0 * dt, 12.0)
		if k.ek and yt(o, "cark_zil") and k.omur - k.t < 0.04 and not k.get("caldi", false):
			k.caldi = true
			_patlat(z, k.poz, 115.0, 2.2, o, Color("ffd34d"), 0.5)
	for m in z.mermiler:
		if m.get("tur", "") == "simit" and m.get("ana", false) and m.has("donus") and not m.has("dondu"):
			m.dondu = true
			if yt(m.sahip, "susam_genis"):
				m.gen = 26.0
				m.boy = 1.55
				m.hasar *= 1.1
			if ef(m.sahip) == "tas_firin":
				_alan(z, m.sahip, m.poz, 88.0, 1.6, 0.5, Color("ff9a4a"), {"yan": 1.0})

static func tuzak_patladi(z, q: Dictionary) -> void:
	if yt(q.sahip, "fitil_kuyruk"):
		_alan(z, q.sahip, q.poz, 105.0, 3.0, 0.4, Color("ff8ac0"), {"yan": 1.0})

static func simit_yedi(o) -> void:
	if yt(o, "susam_ikram"):
		o.gel.ikram_t = 5.0

# ---------- etkiler ----------
## etkiler döngüsünde her etki için, zindanın kendi işleminden önce çalışır.
static func etki(z, e: Dictionary, dt: float) -> void:
	if not e.has("sahip"):
		return
	var o = e.sahip
	var bitti: bool = e.t >= e.sure and not e.get("bitti", false)
	if bitti:
		e.bitti = true
	match e.tur:
		"g_patlama":
			if bitti:
				_patlat(z, e.poz, e.r, e.carpan, o, e.renk)
				for d in _yakindakiler(z, e.poz, e.r):
					d.yan = maxf(d.yan, float(e.get("yan", 0.0)))
					d.usu = maxf(d.usu, float(e.get("usu", 0.0)))
		"g_alan":
			if e.has("izle"):
				e.poz = o.poz
			e.tik -= dt
			if e.tik <= 0.0:
				e.tik = 0.4
				for d in _yakindakiler(z, e.poz, e.r):
					_vur(z, d, float(e.hayvan) if e.has("hayvan") else z._guc(o) * float(e.carpan), Vector2.ZERO, 0.0, o)
					d.yan = maxf(d.yan, float(e.get("yan", 0.0)))
					d.usu = maxf(d.usu, float(e.get("usu", 0.0)))
				if e.has("sifa"):
					for q in z.oyuncular:
						if q.can > 0.0 and q.poz.distance_to(e.poz) < e.r + 30.0:
							q.can = minf(q.maxcan, q.can + q.maxcan * float(e.sifa))
		"g_yorunge":
			e.poz = o.poz
			e.tik -= dt
			if e.tik <= 0.0:
				e.tik = 0.12
				for i in 3:
					var p: Vector2 = o.poz + Vector2.from_angle(e.t * 4.2 + TAU * i / 3.0) * float(e.r)
					for d in _yakindakiler(z, p, 24.0):
						if float(d.gel.get("yor", -9.0)) < z.t - 0.35:
							d.gel.yor = z.t
							_vur(z, d, z._guc(o) * 0.55, (d.poz - o.poz).normalized(), 90.0, o)
		"fisek":
			if bitti:
				if e.get("misket", false):
					for i in 3:
						_ek_fisek(z, o, e.poz + Vector2.from_angle(TAU * i / 3.0 + z.t) * 78.0, 0.3, 50.0, 0.25).bas = e.poz
				if e.get("ana", false) and ef(o) == "gumbur":
					_gecikmeli(z, o, e.poz, 82.0, 0.5, 0.32, Color("ffb04a"))
				if yt(o, "fitil_renk"):
					o.gel.renk = (int(o.gel.get("renk", 0)) + 1) % 3
					for d in _yakindakiler(z, e.poz, e.r):
						match int(o.gel.renk):
							0: d.yan = maxf(d.yan, 0.6)
							1: d.usu = maxf(d.usu, 2.0)
							2: _sersem(d, 0.5)
				if e.get("ek", false):
					_patlat(z, e.poz, e.r, e.carpan, o, e.renk)
					e.tur = "g_bitti"
					e.t = e.sure + 1.0
		"gosteri":
			if bitti and yt(o, "fitil_son"):
				var y := _yakindakiler(z, o.poz, 460.0)
				_ek_fisek(z, o, y[0].poz if not y.is_empty() else o.poz + o.bak * 120.0, 0.6, 175.0, 3.0)
		"yagmur":
			if yt(o, "yelda_gezgin"):
				var y := _yakindakiler(z, e.poz, 520.0)
				if not y.is_empty():
					e.poz = (e.poz as Vector2).move_toward(y[0].poz, 170.0 * dt)
		"kalay":
			if yt(o, "bakrac_tasan"):
				e.r = lerpf(185.0, 275.0, clampf(e.t / e.sure, 0.0, 1.0))
		"makara":
			if yt(o, "ilmek_goz"):
				o.gel.goz_t = 0.1
				for d in _yakindakiler(z, o.poz, 270.0):
					if not d.boss and d.poz.distance_to(o.poz) > 80.0:
						z.yurut(d, (o.poz - d.poz).normalized() * 170.0 * dt, d.r * 0.7)
		"ag":
			if bitti:
				if yt(o, "ilmek_kader"):
					for d in _yakindakiler(z, e.poz, e.r + 10.0):
						d.gel.bag = z.t + 4.0
				if yt(o, "ilmek_ag"):
					_alan(z, o, e.poz, 125.0, 4.0, 0.3, Color("f79ac6"), {"usu": 0.7})
		"kuyu":
			if bitti and yt(o, "zuhre_coken") and not e.get("kucuk", false):
				_patlat(z, e.poz, 165.0, 2.4, o, Color("a07cff"), 0.4)
		"kesik":
			if bitti and yt(o, "poyraz_son"):
				z.sarsinti = maxf(z.sarsinti, 9.0)
				z.Ses_cal("kilic", 5)
				for d in _yakindakiler(z, e.poz, 380.0):
					z.etkiler.append({"tur": "kavis", "poz": d.poz, "aci": z.rng.randf() * TAU, "r": 125.0, "t": 0.0, "sure": 0.3, "agir": true, "ters": false})
					_vur(z, d, z._guc(o) * 2.6, (d.poz - o.poz).normalized(), 200.0, o)
		"tutulma":
			if yt(o, "zuhre_tam"):
				for d in _yakindakiler(z, o.poz, 540.0):
					d.usu = maxf(d.usu, 0.3)
		"taksim":
			if bitti and yt(o, "nefes_perde"):
				_patlat(z, o.poz, 260.0, 2.8, o, Color("5cd9cc"), 0.8)

# ---------- evcil hayvan ----------
static func hayvan(z, h, dt: float) -> void:
	var o = h.sahip
	for ad in h.gel:
		if (ad as String).ends_with("_t"):
			h.gel[ad] = float(h.gel[ad]) - dt
	var vurdu: bool = h.vur_t >= 0.299 and not h.gel.get("vurdu", false)
	h.gel.vurdu = h.vur_t >= 0.299
	if h.seviye < int(Gelisim.HAYVAN_ESIK[0]) or o.can <= 0.0:
		return
	var usta: bool = h.seviye >= int(Gelisim.HAYVAN_ESIK[1])
	var hasar: float = hayvan_hasari(z, h)
	match h.tur:
		"comar":
			if vurdu:
				var y := _yakindakiler(z, h.poz, 220.0)
				if usta:
					for d in y.slice(1, 3):
						z.etkiler.append({"tur": "zincir", "poz": h.poz, "son": d.poz, "t": 0.0, "sure": 0.18})
						_vur(z, d, hasar * 0.7, (d.poz - h.poz).normalized(), 90.0, o)
				if _say(h, "ulu", 4):
					z.Ses_cal("hav", 2)
					z.etkiler.append({"tur": "dalga", "poz": h.poz, "r": 190.0, "t": 0.0, "sure": 0.5, "renk": Color("e6c08a")})
					for d in _yakindakiler(z, h.poz, 190.0):
						d.gel.iz = z.t + 3.0
						d.usu = maxf(d.usu, 3.0)
		"topuz":
			if vurdu:
				_alan(z, o, h.poz, 95.0, 2.5, 0.0, Color("f0a04a"), {"usu": 0.7, "hayvan": hasar * 0.2})
				if usta and _say(h, "dev", 3):
					z.sarsinti = maxf(z.sarsinti, 6.0)
					z.etkiler.append({"tur": "dalga", "poz": h.poz, "r": 200.0, "t": 0.0, "sure": 0.4, "renk": Color("ffcf7a")})
					for d in _yakindakiler(z, h.poz, 200.0):
						_vur(z, d, hasar, (d.poz - h.poz).normalized(), 320.0, o)
						_sersem(d, 1.1)
		"isil":
			if vurdu and o.can < o.maxcan:
				o.can = minf(o.maxcan, o.can + o.maxcan * 0.012)
			if float(h.gel.get("kabuk_t", 0.0)) <= 0.0 and not o.kabuk:
				h.gel.kabuk_t = 18.0
				o.kabuk = true
			if usta and z.oda and float(h.gel.get("par_t", 0.0)) <= 0.0:
				var y := _yakindakiler(z, h.poz, 170.0)
				if not y.is_empty():
					h.gel.par_t = 7.0
					z.etkiler.append({"tur": "dalga", "poz": h.poz, "r": 170.0, "t": 0.0, "sure": 0.45, "renk": Color("fff07a")})
					for d in y:
						_sersem(d, 0.9)
		"kul":
			if vurdu and not z.mermiler.is_empty():
				var m: Dictionary = z.mermiler.back()
				if m.get("tur", "") == "ates":
					m.patlar = 1
					if usta and _say(h, "yelpaze", 4):
						for y in [-0.35, 0.35]:
							var q := m.duplicate()
							q.hiz = (m.hiz as Vector2).rotated(y)
							q.vurulan = []
							z.mermiler.append(q)

static func hayvan_hasari(z, h) -> float:
	return float(Veri.HAYVANLAR[h.tur].hasar) * Gelisim.hayvan_carpani(h.seviye) * Veri.seviye_carpani(h.sahip.seviye) * (1.0 + 0.22 * (z.zor - 1)) * (1.0 + 0.6 * z.nim(h.sahip, "dost"))
