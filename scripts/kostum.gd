class_name Kostum
## Kostümler: yalnızca görünüş değiştirir, güce etkisi yoktur. Kahramanın kendi modeli kurulurken renkleri
## değiştirilir (renk), bazı parçaları çıkarılır (sil) ve yeni parçalar eklenir (_ek). Hepsi aynı ağa girer,
## yani çizim yükü artmaz. Figur önbelleği "kahraman:kostüm" anahtarıyla tutulur.

## kaynak: {"elmas": fiyat} | {"basarim": başarım kimliği} | {"zor": ada kimliği}
const LISTE := {
	"toka_kor": {"kim": "toka", "ad": "Kor Ustası", "acik": "Ocağın başında bütün gece kalanların önlüğü.", "kaynak": {"zor": "kizil"},
		"renk": {"2f9c95": "6b2433", "8b5a3a": "34343f", "5f3b26": "ff8a3b", "d9592b": "3d2b2f", "5a3b33": "2b2b35"}, "sil": ["c98b3a", "8df0b8"]},
	"toka_kar": {"kim": "toka", "ad": "Kar Küreyici", "acik": "Kapının önü her sabah yeniden kapanıyor. Olsun.", "kaynak": {"elmas": 18},
		"renk": {"2f9c95": "4f8fd0", "8b5a3a": "3a6fae", "5f3b26": "dfe9f2", "5a3b33": "3f4a66"}, "sil": ["c98b3a", "8df0b8"]},
	"yelda_cicek": {"kim": "yelda", "ad": "Bahar Kervanı", "acik": "Yol boyu topladığı çiçekler tacına sığmamış.", "kaynak": {"basarim": "temiz2"},
		"renk": {"e2b23a": "7fbf5a", "2d5f86": "f7c9dc", "6a4030": "4f6b3a"}, "sil": ["b8324a", "fff3e0"]},
	"yelda_gece": {"kim": "yelda", "ad": "Gece Kervanı", "acik": "Yıldızlara bakıp yolu şaşırmayan tek kişi.", "kaynak": {"elmas": 22},
		"renk": {"e2b23a": "2f3568", "2d5f86": "c9d4ee", "6a4030": "3b3f63"}, "sil": ["b8324a", "fff3e0"]},
	"bakrac_cay": {"kim": "bakrac", "ad": "Çay Saati", "acik": "Dövüş uzarsa demlenir. Kimseye sormadan şeker atmaz.", "kaynak": {"elmas": 20},
		"renk": {"7b4f9c": "3f7a5a", "2fb3b0": "e8c25a", "d98a4a": "3f86c8", "4a3a55": "35503f"}, "sil": []},
	"bakrac_gumus": {"kim": "bakrac", "ad": "Kale Kapısı", "acik": "Demirkale'nin hurdalığından, iki günde parlatıldı.", "kaynak": {"zor": "demirkale"},
		"renk": {"7b4f9c": "3a4a7c", "f2e3c6": "b9c3d6", "2fb3b0": "d1443c", "d98a4a": "cfd6e6", "4a3a55": "565f7a"}, "sil": []},
	"fitil_bando": {"kim": "fitil", "ad": "Bando Şefi", "acik": "Trampet yok ama gürültü konusunda eksiği de yok.", "kaynak": {"basarim": "boss2"},
		"renk": {"4b3a78": "c2303f", "37b5e0": "fff4dc"}, "sil": ["ffe36b", "ff9a2b"], "kes": 0.42},
	"fitil_yagmur": {"kim": "fitil", "ad": "Yağmur Önlemi", "acik": "Fişekçinin tek korkusu ıslak fitildir.", "kaynak": {"elmas": 24},
		"renk": {"4b3a78": "ffd23c", "f2c23c": "3f86c8", "37b5e0": "fff4dc", "e8478c": "2fa3b8"}, "sil": ["ffe36b", "ff9a2b"], "kes": 0.42},
	"cark_ari": {"kim": "cark", "ad": "Arıcı", "acik": "Kovanların saati şaşmaz, tamir istemez. Hayran.", "kaynak": {"zor": "egrelti"},
		"renk": {"5b9a4d": "f4c93a", "f0dcae": "fff4dc", "8a5f3e": "e8d9a8", "6d4a30": "d9c68a", "d6a648": "e8a02e"}, "sil": []},
	"cark_dalgic": {"kim": "cark", "ad": "Derin Dalgıç", "acik": "Suya düşen bir saati aramaya inmişti, hâlâ arıyor.", "kaynak": {"elmas": 26},
		"renk": {"f0dcae": "3f6a8c", "5b9a4d": "2f4a6e", "d6a648": "e8b85a", "55402f": "6b6f7c"}, "sil": ["8a5f3e", "6d4a30"]},
	"nefes_kirlangic": {"kim": "nefes", "ad": "Kırlangıç", "acik": "Her bahar aynı saçağa döner, aynı ezgiyle.", "kaynak": {"basarim": "bestiyer2"},
		"renk": {"2c7f86": "2b3558", "f1e6cf": "fff4e8", "ffe9a8": "c9d4ee", "8e6ad0": "4a3038", "3b3357": "c8763a"}, "sil": []},
	"nefes_mercan": {"kim": "nefes", "ad": "Mercan", "acik": "Neyin içinde deniz sesi var, kabuğun içinde ney.", "kaynak": {"elmas": 22},
		"renk": {"2c7f86": "f2785c", "f1e6cf": "fff0d8", "ffe9a8": "9fe8e0", "8e6ad0": "2f8f96", "3b3357": "a8483a"}, "sil": []},
	"ilmek_ugur": {"kim": "ilmek", "ad": "Uğur Böceği", "acik": "Benekler tek tek işlendi, sayısı sır.", "kaynak": {"basarim": "takim2"},
		"renk": {"f3e4c4": "2f2f3a", "c2503a": "d8342c", "f4d35e": "2b2b35", "3fa7a0": "2b2b35", "2a3566": "3b2c3f", "e8d3a8": "2b2b35", "7a3f34": "2b2b35"}, "sil": ["e86aa6", "f79ac6"]},
	"ilmek_kis": {"kim": "ilmek", "ad": "Kış Dokuması", "acik": "Üç koyunun iki kışlık emeği.", "kaynak": {"zor": "ayaz"},
		"renk": {"f3e4c4": "6f9fd8", "c2503a": "33507f", "f4d35e": "fffdf4", "3fa7a0": "fffdf4", "e86aa6": "e8f1fa", "f79ac6": "b9d4ee", "7a3f34": "8a5a3c"}, "sil": []},
	"susam_kaptan": {"kim": "susam", "ad": "Vapur Kaptanı", "acik": "Simidi martıya değil, önce tayfaya.", "kaynak": {"elmas": 20},
		"renk": {"5a4632": "26305a", "d1443c": "e8c25a", "4a3528": "2b2f45"}, "sil": ["a5703f", "7d5230", "c9823e"]},
	"susam_pasta": {"kim": "susam", "ad": "Pasta Ustası", "acik": "Mumları üflemek serbest, dilimi büyük kesmek yasak.", "kaynak": {"basarim": "hayvan2"},
		"renk": {"f5efe0": "fff6f4", "3d74b8": "f2a0b8", "d1443c": "7fcfbe", "5a4632": "c86a86", "a5703f": "f7f2ea", "7d5230": "f2a0b8", "4a3528": "8a5a5f"}, "sil": ["c9823e"]},
	"poyraz_kartal": {"kim": "poyraz", "ad": "Kartal Kanadı", "acik": "Zirvede bulduğu tüyleri geri vermek için gezdirir.", "kaynak": {"elmas": 24},
		"renk": {"39415c": "6a4a32", "f0f3f6": "f0e2c0", "eef1f4": "d9c49a", "23c1c9": "d8902f", "dfe7ee": "5a3a26", "9fb0bd": "4a3020", "2a2f45": "4a3626"}, "sil": []},
	"poyraz_firtina": {"kim": "poyraz", "ad": "Gök Gürültüsü", "acik": "Şimşek çakınca saymaya başla. Üçe varamazsın.", "kaynak": {"basarim": "sonsuz2"},
		"renk": {"39415c": "2f3348", "f0f3f6": "ffd84a", "eef1f4": "474d6b", "23c1c9": "ffd84a", "dfe7ee": "8fd0ff", "9fb0bd": "5f8fd0", "e8c25a": "9aa3bd"}, "sil": []},
	"zuhre_dolunay": {"kim": "zuhre", "ad": "Dolunay", "acik": "Ayda bir gece giyilir. Bu gece o gece.", "kaynak": {"elmas": 30},
		"renk": {"26306e": "dfe5f7", "f3c85a": "8f9fd6", "813a8f": "35406f", "9df0ff": "ffffff", "463a78": "8f9fd6", "ff9d5c": "fff4c8", "7fe0ff": "c9d4ee", "c7f08a": "b9a8f0"}, "sil": []},
	"zuhre_gunes": {"kim": "zuhre", "ad": "Öğle Güneşi", "acik": "Gölgesi yok, soranlara başka bir yerde olduğunu söylüyor.", "kaynak": {"basarim": "azgin2"},
		"renk": {"26306e": "e8762e", "f3c85a": "fff0a0", "813a8f": "7a2a2e", "9df0ff": "ff5a3a", "463a78": "a8482a", "7fe0ff": "ffe36b", "c7f08a": "ff7a3a"}, "sil": []},
}

static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

# ---------- sahiplik ----------
static func kahramanin(kim: String) -> Array:
	return LISTE.keys().filter(func(k): return LISTE[k].kim == kim)

static func var_mi(id: String) -> bool:
	return id == "" or (Kayit.veri.kostumler as Array).has(id)

## Kahramanın üstündeki kostüm; "" kendi kıyafeti demektir.
static func secili(kim: String) -> String:
	var id: String = Kayit.veri.kostum.get(kim, "")
	return id if LISTE.has(id) and var_mi(id) else ""

static func giy(kim: String, id: String) -> void:
	if var_mi(id):
		Kayit.veri.kostum[kim] = id
		Kayit.kaydet()

static func ver(id: String) -> void:
	if LISTE.has(id) and not var_mi(id):
		Kayit.veri.kostumler.append(id)

static func satin_al(id: String) -> bool:
	var f := int(LISTE[id].kaynak.get("elmas", 0))
	if f <= 0 or var_mi(id) or int(Kayit.veri.elmas) < f:
		return false
	Kayit.veri.elmas = int(Kayit.veri.elmas) - f
	ver(id)
	giy(LISTE[id].kim, id)
	return true

## Kostümün nasıl alınacağını anlatan kısa yazı.
static func yol(id: String) -> String:
	var k: Dictionary = LISTE[id].kaynak
	if k.has("elmas"):
		return "%d elmas" % int(k.elmas)
	if k.has("zor"):
		return "%s adasını zor modda bitir" % Veri.BOLGELER[k.zor].ad
	return "Başarım: %s" % Basarim.LISTE[k.basarim].ad

# ---------- görünüş ----------
## Figur.parca buradan geçirir: parçanın renklerini değiştirir, eklerini koyar.
static func giydir(id: String, parca: String, k: Kalip) -> void:
	if not LISTE.has(id):
		return
	var q: Dictionary = LISTE[id]
	var sil: Array = q.sil.map(func(c): return Color(c))
	var bulunan := {}  # aynı renk binlerce noktada geçer, bir kez aranır
	for i in k.c.size():
		var c := k.c[i]
		if not bulunan.has(c):
			bulunan[c] = _yeni_renk(c, q.renk, sil)
		k.c[i] = bulunan[c]
	var kes: float = q.get("kes", 9.0) if parca == "bas" else 9.0  # bu yüksekliğin üstü şapka altında kalır, atılır
	if not sil.is_empty() or kes < 9.0:
		var yeni := PackedInt32Array()
		for i in range(0, k.i.size(), 3):
			if k.c[k.i[i]].a > 0.0 and k.v[k.i[i]].y < kes:
				yeni.append_array(k.i.slice(i, i + 3))
		k.i = yeni
	_ek(id, parca, k)

## Saydam dönerse o renkteki parça silinir. darkened/lightened ile türetilmiş tonlar da tanınır.
static func _yeni_renk(c: Color, renk: Dictionary, sil: Array) -> Color:
	for s in sil:
		if not is_nan(_ton(c, s)):
			return Color(0, 0, 0, 0)
	for tur in 2:
		for a in renk:
			var k := Color(a)
			if tur == 0 and absf(c.r - k.r) + absf(c.g - k.g) + absf(c.b - k.b) < 0.012:
				return Color(renk[a])
			if tur == 1:
				var t := _ton(c, k)
				if not is_nan(t):
					return Color(renk[a]).darkened(-t) if t < 0.0 else Color(renk[a]).lightened(t)
	return c

## c, k renginin ne kadar açılmış (+) ya da koyulmuş (-) hali? Değilse NAN.
static func _ton(c: Color, k: Color) -> float:
	if c.is_equal_approx(k):
		return 0.0
	for yon in [-1.0, 1.0]:
		var a := []
		for i in 3:
			if yon < 0.0:
				if k[i] > 0.02: a.append(1.0 - c[i] / k[i])
			elif k[i] < 0.98: a.append((c[i] - k[i]) / (1.0 - k[i]))
		if a.size() == 3 and a.max() - a.min() < 0.004 and a.min() > 0.0 and a.max() < 0.3:
			return yon * a[0]
	return NAN

## Küçük bir kalıbı döndürüp yerine koyar.
static func _koy(k: Kalip, a: Kalip, p: Vector3, r := Vector3.ZERO) -> void:
	var b := Basis.from_euler(r * PI / 180.0)
	var ilk := k.v.size()
	for j in a.v.size():
		k.v.append(b * a.v[j] + p)
		k.n.append(b * a.n[j])
		k.c.append(a.c[j])
	for j in a.i:
		k.i.append(ilk + j)

static func _cicek(k: Kalip, p: Vector3, renk: Color, b := 1.0) -> void:
	for i in 5:
		k.kure(p + V(cos(i * 1.257) * 0.034, sin(i * 1.257) * 0.034, 0) * b, 0.026 * b, renk)
	k.kure(p + p.normalized() * 0.016 * b, 0.024 * b, Color("ffe36b"))

static func _tuy(k: Kalip, p: Vector3, r: Vector3, boy: float, renk: Color, uc: Color) -> void:
	_koy(k, Kalip.new().kure(V(0, -boy * 0.5, 0), V(boy * 0.26, boy * 0.55, 0.022), renk).kure(V(0, -boy * 0.86, 0.004), V(boy * 0.17, boy * 0.2, 0.024), uc), p, r)

static func _ek(id: String, ad: String, k: Kalip) -> void:
	var kol := ad in ["kolL", "kolR"]
	var s := 1.0 if ad.ends_with("L") else -1.0  # dışa bakan yön
	var ay := ad in ["ayakL", "ayakR"]
	match id:
		"toka_kor":
			var me := Color("8d93a3"); var kor := Color("ff9a3b")
			if ad == "bas":  # yukarı kaldırılmış kaynak maskesi
				_koy(k, Kalip.new().kutu(V(0, 0, 0), V(0.42, 0.34, 0.05), me).kutu(V(0, 0.17, -0.03), V(0.36, 0.05, 0.1), me.darkened(0.2)).kutu(V(0, -0.02, 0.03), V(0.28, 0.12, 0.02), Color("2b2b35")).kutu(V(0, -0.02, 0.042), V(0.22, 0.07, 0.01), kor), V(0, 0.4, 0.13), V(-50, 0, 0))
				for x in [-0.27, 0.27]: k.boru(V(x, 0.19, 0.02), 0.06, 0.05, me.darkened(0.3), V(0, 0, 90))
				for i in 3: k.koni(V(-0.08 + i * 0.08, 0.38, -0.2), 0.05, 0.16, kor if i == 1 else Color("ff6a2b"), V(-40, 0, 12 - i * 12))
			elif ad == "govde":
				for q in [[-0.07, 0.07, 24], [0.05, 0.02, -30], [-0.03, -0.14, 40], [0.09, -0.12, -14]]: k.kutu(V(q[0], q[1], 0.183), V(0.075, 0.016, 0.012), kor, V(0, 0, q[2]))
				for x in [-0.09, 0.09]: k.kutu(V(x, 0.15, 0.09), V(0.045, 0.12, 0.12), Color("2b2b35"), V(-28, 0, 0))
			elif kol:
				k.kure(V(0.015 * s, 0.045, 0), V(0.11, 0.07, 0.11), me).halka(V(0, -0.13, 0), 0.066, kor, Vector3.ZERO, 0.9)
		"toka_kar":
			var ku := Color("f7fbff"); var de := Color("8a5a3c")
			if ad == "bas":
				k.kure(V(0, 0.19, -0.04), V(0.34, 0.3, 0.33), de).kure(V(0, 0.48, -0.05), V(0.07, 0.035, 0.07), de.lightened(0.2))
				for i in 18: k.kure(V(sin(i * TAU / 18) * 0.32, 0.12 + 0.03 * cos(i * TAU / 18), cos(i * TAU / 18) * 0.31 - 0.01), V(0.075, 0.085, 0.07), ku)
				for x in [-1.0, 1.0]: k.kure(V(0.31 * x, -0.02, -0.03), V(0.06, 0.18, 0.13), de).kure(V(0.33 * x, -0.12, -0.02), V(0.055, 0.09, 0.11), ku)
			elif ad == "govde":
				for i in 12: k.kure(V(sin(i * TAU / 12) * 0.16, 0.2, cos(i * TAU / 12) * 0.15), 0.06, ku)
				for i in 14: k.kure(V(sin(i * TAU / 14) * 0.18, -0.19, cos(i * TAU / 14) * 0.17), 0.055, ku)
				k.kutu(V(0, 0.05, 0.19), V(0.03, 0.24, 0.02), ku)
			elif kol:
				for i in 7: k.kure(V(sin(i * 0.9) * 0.055, -0.13, cos(i * 0.9) * 0.055), 0.03, ku)
				k.kure(V(0, -0.195, 0), V(0.08, 0.075, 0.085), Color("d1443c"))
		"yelda_cicek":
			var re := [Color("ff8fb8"), Color("fffaf0"), Color("ffb04a"), Color("c78bf0")]
			if ad == "bas":
				for i in 14:
					var a := i * TAU / 14
					var p := V(sin(a) * 0.325, 0.17 + 0.02 * sin(i * 2.0), cos(a) * 0.3 - 0.03)
					k.kure(p, V(0.06, 0.03, 0.06), Color("4f9a4a"), V(0, rad_to_deg(a), 0))
					var alt := Kalip.new()
					_cicek(alt, V(0, 0, 0.03), re[i % 4], 1.35 if i % 2 == 0 else 1.0)
					_koy(k, alt, p, V(0, rad_to_deg(a), 0))
				for x in [-0.27, 0.27]: _cicek(k, V(x, -0.44, 0.05), re[0], 1.2)
			elif ad == "govde":
				for i in 9:
					var a := i * TAU / 9
					var alt := Kalip.new()
					_cicek(alt, V(0, 0, 0.02), re[(i + 1) % 4], 1.15)
					_koy(k, alt, V(sin(a) * 0.28, -0.13 + 0.05 * (i % 2), cos(a) * 0.28), V(0, rad_to_deg(a), 0))
		"yelda_gece":
			var ge := Color("2f3568"); var gu := Color("e6ecfb")
			if ad == "bas":
				k.kure(V(0, 0.07, -0.07), V(0.365, 0.34, 0.325), ge).koni(V(0, 0.32, -0.26), 0.14, 0.34, ge, V(-60, 0, 0)).kure(V(0, 0.4, -0.42), 0.05, gu)
				k.kure(V(0, 0.13, 0.18), V(0.24, 0.06, 0.1), Color("f1eee6"))
				for i in 9:  # hilal iğne
					var u := lerpf(-1.9, 1.9, i / 8.0)
					k.kure(V(0.02 + -cos(u) * 0.07, 0.27 + sin(u) * 0.075, 0.24 - absf(sin(u)) * 0.012), 0.022 * (1.15 - absf(u) * 0.42), Color("ffe9a8"))
				for q in [V(0.22, 0.27, 0.13), V(-0.25, 0.22, 0.13), V(-0.16, 0.37, 0.03), V(0.32, 0.12, 0.04)]: k.kure(q, 0.018, gu)
			elif ad == "govde":
				for i in 11: k.kristal(V(sin(i * 2.4) * lerpf(0.31, 0.2, i / 11.0), -0.16 + i * 0.025, cos(i * 2.4) * lerpf(0.31, 0.2, i / 11.0)), 0.022, 0.05, Color("ffe9a8") if i % 2 else gu)
		"bakrac_cay":
			var em := Color("3f86c8"); var be := Color("fffaf0")
			if ad == "bas":  # başındaki kap mavi emaye çaydanlık
				for i in 5: k.kure(V(0.33 + i * 0.045, 0.19 + i * 0.042, 0), 0.075 - i * 0.008, em)
				k.halka(V(-0.36, 0.24, 0), 0.11, em.darkened(0.2), V(90, 0, 0), 1.3)
				for q in [V(0.12, 0.3, 0.22), V(-0.13, 0.27, 0.23), V(0, 0.24, 0.29), V(0.22, 0.24, 0.2), V(-0.24, 0.27, 0.12), V(0.02, 0.36, 0.14)]: k.kure(q, 0.026, be)
				k.boru(V(0, 0.42, 0), 0.02, 0.06, em).kure(V(0, 0.47, 0), 0.045, Color("d1443c"))
				for i in 3: k.kure(V(0.53 + i * 0.03, 0.45 + i * 0.075, 0.01 * i), 0.035 + i * 0.012, Color("f4f8ff"))
			elif ad == "govde":  # önlükte ince belli bardak
				k.boru(V(0, 0.07, 0.262), 0.045, 0.05, Color("c0392b")).boru(V(0, 0.02, 0.268), 0.032, 0.05, Color("c0392b")).boru(V(0, -0.02, 0.268), 0.04, 0.04, Color("a52f22")).boru(V(0, -0.045, 0.268), 0.07, 0.012, be)
		"bakrac_gumus":
			var gu := Color("cfd6e6"); var ki := Color("d1443c")
			if ad == "bas":
				for i in 8: k.kure(V(0, 0.46 - i * i * 0.006, 0.16 - i * 0.062), V(0.035, 0.1, 0.06), ki if i % 2 == 0 else ki.lightened(0.18))
				for x in [-1.0, 1.0]: k.kutu(V(0.29 * x, -0.02, 0.07), V(0.05, 0.26, 0.16), gu, V(0, 0, 6 * x)).kure(V(0.32 * x, 0.12, 0.07), 0.035, Color("e8c25a"))
				k.kutu(V(0, 0.13, 0.33), V(0.06, 0.1, 0.05), gu.darkened(0.2))
			elif ad == "govde":
				k.boru(V(0, 0.04, 0.23), 0.12, 0.05, gu, V(90, 0, 0)).halka(V(0, 0.04, 0.255), 0.1, Color("e8c25a"), V(90, 0, 0), 0.6).kure(V(0, 0.04, 0.26), 0.04, ki)
			elif kol:
				k.kure(V(0.02 * s, 0.05, 0), V(0.125, 0.085, 0.125), gu).halka(V(0.02 * s, 0.03, 0), 0.115, Color("e8c25a"), Vector3.ZERO, 0.7).boru(V(0, -0.12, 0), 0.07, 0.07, gu.darkened(0.1))
			elif ay:
				k.boru(V(0, -0.08, 0), 0.075, 0.12, gu)
		"fitil_bando":
			var al := Color("f2c23c"); var ko := Color("2b2b3f")
			if ad == "bas":
				k.boru(V(0, 0.41, -0.06), 0.235, 0.28, ko).boru(V(0, 0.3, -0.06), 0.25, 0.06, al).boru(V(0, 0.55, -0.06), 0.25, 0.05, al)
				k.kure(V(0, 0.265, 0.14), V(0.21, 0.025, 0.15), Color("15161f"), V(14, 0, 0)).boru(V(0, 0.43, 0.175), 0.065, 0.03, al, V(90, 0, 0)).kure(V(0, 0.43, 0.195), 0.033, Color("d1443c"))
				for i in 5: k.kure(V(0, 0.59 + i * 0.045, 0.1 - i * 0.022), V(0.055 - i * 0.006, 0.06, 0.055 - i * 0.006), Color("fffaf0") if i < 4 else Color("ff8fb8"))
			elif ad == "govde":
				for y in [0.12, 0.05, -0.02]:
					var g := lerpf(0.2, 0.12, (y + 0.02) / 0.14)
					k.kutu(V(0, y, g + 0.03), V(0.15, 0.022, 0.03), al, V(-20, 0, 0))
					for x in [-0.075, 0.075]: k.kure(V(x, y, g + 0.035), 0.022, al)
			elif kol:
				k.boru(V(0.01 * s, 0.065, 0), 0.1, 0.03, al)
				for i in 8: k.boru(V(0.01 * s + sin(i * PI / 4) * 0.09, 0.03, cos(i * PI / 4) * 0.09), 0.012, 0.06, al.lightened(0.2))
				k.halka(V(0, -0.13, 0), 0.062, al, Vector3.ZERO, 1.0).kure(V(0, -0.195, 0), 0.074, Color("fffaf0"))
		"fitil_yagmur":
			var sa := Color("ffd23c"); var ma := Color("3f86c8")
			if ad == "bas":
				k.kure(V(0, 0.16, -0.04), V(0.355, 0.24, 0.34), sa).boru(V(0, 0.13, -0.02), 0.42, 0.03, sa.darkened(0.1))
				k.boru(V(0, 0.47, -0.06), 0.018, 0.3, Color("8a5a3c"))
				for i in 8:  # başında minik şemsiye
					var a := i * TAU / 8
					var alt := Kalip.new().kure(V(0, -0.03, 0.19), V(0.135, 0.035, 0.17), ma if i % 2 == 0 else Color("fffaf0"), V(24, 0, 0))
					_koy(k, alt, V(0, 0.66, -0.06), V(0, rad_to_deg(a), 0))
				k.kure(V(0, 0.7, -0.06), 0.035, sa)
			elif ad == "govde":
				for y in [0.08, -0.05]: k.kutu(V(0, y, lerpf(0.24, 0.17, (y + 0.05) / 0.13)), V(0.09, 0.028, 0.05), Color("8a5a3c"))
				for q in [V(0.2, -0.13, 0.13), V(-0.21, -0.06, 0.1), V(-0.13, -0.17, 0.2)]: k.kure(q, V(0.02, 0.03, 0.02), Color("bfe8ff"))
			elif ay:
				k.boru(V(0, -0.05, 0), 0.078, 0.1, ma).halka(V(0, 0.0, 0), 0.076, Color("fffaf0"), Vector3.ZERO, 0.7)
		"cark_ari":
			var ko := Color("3a2f2a"); var ha := Color("e8d9a8")
			if ad == "bas":
				k.boru(V(0, 0.13, -0.01), 0.47, 0.03, ha).boru(V(0, 0.24, -0.02), 0.24, 0.17, ha).halka(V(0, 0.17, -0.02), 0.245, ko, Vector3.ZERO, 0.9)
				for i in 16:  # şapkadan sarkan tül
					var a := lerpf(0.75, TAU - 0.75, i / 15.0)
					k.boru(V(sin(a) * 0.43, -0.03, cos(a) * 0.43), 0.007, 0.3, Color("6b6f7c"))
				for j in 2:
					for i in 26:
						var a := lerpf(0.75, TAU - 0.75, i / 25.0)
						k.kure(V(sin(a) * 0.43, 0.04 - j * 0.14, cos(a) * 0.43), V(0.05, 0.007, 0.007), Color("6b6f7c"), V(0, rad_to_deg(a), 0))
				for q in [V(0.38, 0.32, 0.2), V(-0.34, 0.44, 0.05), V(0.1, 0.47, 0.22)]:
					k.kure(q, V(0.05, 0.038, 0.038), Color("ffc93c")).kure(q + V(0.012, 0, 0), V(0.014, 0.041, 0.041), ko).kure(q + V(-0.03, 0, 0), V(0.012, 0.036, 0.036), ko).kure(q + V(0, 0.045, 0.02), V(0.022, 0.03, 0.012), Color("e8f6ff")).kure(q + V(0, 0.045, -0.02), V(0.022, 0.03, 0.012), Color("e8f6ff"))
			elif ad == "govde":
				for y in [-0.01, -0.12]: k.halka(V(0, y - 0.03, 0.01), 0.225 if y > -0.1 else 0.215, ko, Vector3.ZERO, 0.45)
				k.boru(V(0.17, -0.13, 0.16), 0.055, 0.1, Color("e8902e")).boru(V(0.17, -0.07, 0.16), 0.06, 0.03, Color("fffaf0"))
			elif ad == "donen":
				for i in 7:
					var p := Vector3.ZERO if i == 0 else V(cos(i * PI / 3) * 0.1, sin(i * PI / 3) * 0.1, 0)
					k.boru(p + V(0, 0, -0.045), 0.05, 0.05, Color("ffcf5c") if i % 2 == 0 else Color("f0a83a"), V(90, 0, 0))
		"cark_dalgic":
			var ba := Color("d98a4a")
			if ad == "bas":
				k.kure(V(0, 0.05, -0.07), V(0.37, 0.36, 0.335), ba).halka(V(0, -0.01, 0.17), 0.3, ba.darkened(0.2), V(90, 0, 0), 1.6)
				for i in 8: k.kure(V(cos(i * PI / 4 + 0.39) * 0.31, -0.01 + sin(i * PI / 4 + 0.39) * 0.31, 0.215), 0.026, Color("ffe0a8"))
				k.boru(V(0, 0.42, -0.06), 0.07, 0.07, ba.darkened(0.2)).kure(V(0, 0.47, -0.06), 0.05, ba)
				for x in [-1.0, 1.0]: k.boru(V(0.37 * x, 0.05, -0.05), 0.1, 0.05, ba.darkened(0.2), V(0, 0, 90)).boru(V(0.39 * x, 0.05, -0.05), 0.065, 0.05, Color("9fdcea"), V(0, 0, 90))
			elif ad == "govde":
				k.halka(V(0, 0.17, 0), 0.2, ba, Vector3.ZERO, 2.0)
				for x in [-0.1, 0.1]: k.boru(V(x, 0.0, -0.22), 0.085, 0.3, Color("8d93a3")).kure(V(x, 0.15, -0.22), 0.085, Color("8d93a3"))
				k.kutu(V(0, -0.14, 0.2), V(0.18, 0.08, 0.06), Color("6b6f7c"))
			elif kol: k.halka(V(0, -0.13, 0), 0.066, ba, Vector3.ZERO, 1.2)
			elif ay: k.kutu(V(0, -0.175, 0.05), V(0.17, 0.06, 0.25), Color("6b6f7c"))
		"nefes_kirlangic":
			var la := Color("2b3558"); var be := Color("fffaf0")
			if ad == "bas":
				k.kure(V(0, 0.2, 0.13), V(0.25, 0.14, 0.16), la).koni(V(0, 0.2, 0.33), 0.06, 0.15, Color("f0a03a"), V(90, 0, 0))
				for x in [-1.0, 1.0]: k.kure(V(0.12 * x, 0.25, 0.25), 0.035, be).kure(V(0.125 * x, 0.255, 0.28), 0.02, Color("1b1f3b"))
			elif ad == "govde":
				k.kure(V(0, 0.14, 0.09), V(0.13, 0.09, 0.09), Color("d1443c"))
				for x in [-1.0, 1.0]: _tuy(k, V(0.06 * x, -0.08, -0.2), V(38, 0, 12 * x), 0.42, la, Color("7f93c8"))
			elif kol:
				for i in 4: _tuy(k, V(0.055 * s, -0.01 - i * 0.045, -0.015), V(0, 0, (34 - i * 5) * s), 0.3 - i * 0.02, la.lightened(0.06 * i), be)
		"nefes_mercan":
			var me := Color("ff9a86"); var ka := Color("fff0d8")
			if ad == "bas":
				for x in [-1.0, 1.0]:
					var alt := Kalip.new().boru(V(0, 0.1, 0), 0.035, 0.24, me).kure(V(0, 0.22, 0), 0.04, me)
					for q in [[0.05, 0.13, -42], [-0.05, 0.18, 38]]: alt.boru(V(q[0], q[1] + 0.03, 0), 0.026, 0.14, me, V(0, 0, q[2])).kure(V(q[0] * 1.95, q[1] + 0.085, 0), 0.032, Color("ffd0c0"))
					_koy(k, alt, V(0.18 * x, 0.27, 0.02), V(-8, 0, -26 * x))
				for i in 5: k.kure(V((i - 2) * 0.05, 0.31 - absf(i - 2.0) * 0.012, 0.2), V(0.026, 0.06, 0.03), ka if i % 2 == 0 else Color("ffd0a8"), V(-20, 0, -(i - 2) * 16))
			elif ad == "govde":
				k.halka(V(0, -0.27, 0), 0.3, Color("2fa3a8"), Vector3.ZERO, 1.0).halka(V(0, -0.2, 0), 0.275, Color("9fe8e0"), Vector3.ZERO, 0.6)
				for x in [-0.13, 0.13]:
					for i in 5: k.kure(V(x + (i - 2) * 0.022, 0.05, 0.17), V(0.014, 0.045, 0.02), ka, V(0, 0, -(i - 2) * 18))
			elif kol: k.halka(V(0, -0.12, 0), 0.066, Color("9fe8e0"), Vector3.ZERO, 1.2)
		"ilmek_ugur":
			var ki := Color("d8342c"); var ko := Color("2b2b35")
			if ad == "govde":
				k.kure(V(0, 0.02, -0.17), V(0.27, 0.28, 0.19), ki).kutu(V(0, 0.03, -0.355), V(0.018, 0.42, 0.02), ko).kure(V(0, 0.22, -0.17), V(0.18, 0.09, 0.14), ko)
				for x in [-1.0, 1.0]:
					for q in [[0.11, 0.12, 0.05], [0.15, -0.03, 0.055], [0.08, -0.14, 0.045]]: k.kure(V(q[0] * x, q[1], -0.17 - 0.19 * sqrt(maxf(0.0, 1.0 - pow(q[0] / 0.27, 2) - pow((q[1] - 0.02) / 0.28, 2)))), V(q[2], q[2], 0.025), ko)
			elif ad == "bas":
				for x in [-1.0, 1.0]: k.boru(V(0.11 * x, 0.42, 0.06), 0.012, 0.24, ko, V(14, 0, -18 * x)).kure(V(0.15 * x, 0.54, 0.09), 0.045, ki)
			elif kol: k.kure(V(0.04 * s, 0.0, 0.03), V(0.045, 0.045, 0.06), ki)
		"ilmek_kis":
			var ki := Color("d1443c"); var be := Color("fffdf4")
			if ad == "bas":
				for i in 13:
					var a := lerpf(-1.5, 1.5, i / 12.0)
					k.kure(V(sin(a) * 0.345, cos(a) * 0.33, 0.0), V(0.04, 0.03, 0.045), ki, V(0, 0, -rad_to_deg(a)))
				for x in [-1.0, 1.0]: k.kure(V(0.345 * x, -0.02, 0.0), V(0.075, 0.115, 0.115), be).kure(V(0.39 * x, -0.02, 0.0), V(0.045, 0.07, 0.07), ki)
			elif ad == "govde":
				k.halka(V(0, 0.19, 0), 0.165, ki, Vector3.ZERO, 2.2)
				for i in 5: k.kutu(V(0.12, 0.1 - i * 0.065, 0.195), V(0.1, 0.066, 0.035), ki if i % 2 == 0 else be, V(-4, 0, -4))
				for i in 4: k.kutu(V(0.085 + i * 0.025, -0.23, 0.195), V(0.012, 0.05, 0.02), be)
				for i in 3:  # göğüste kar tanesi
					k.kutu(V(-0.09, 0.02, 0.17), V(0.012, 0.1, 0.02), be, V(0, 0, i * 60))
		"susam_kaptan":
			var la := Color("26305a"); var be := Color("fffaf0"); var al := Color("e8c25a")
			if ad == "bas":
				k.boru(V(0, 0.29, -0.03), 0.3, 0.12, la).boru(V(0, 0.38, -0.03), 0.37, 0.09, be).kure(V(0, 0.42, -0.03), V(0.36, 0.06, 0.36), be).halka(V(0, 0.25, -0.03), 0.3, al, Vector3.ZERO, 0.6)
				k.kure(V(0, 0.22, 0.22), V(0.22, 0.025, 0.15), Color("15161f"), V(16, 0, 0))
				k.kutu(V(0, 0.32, 0.275), V(0.018, 0.11, 0.02), al).kutu(V(0, 0.355, 0.275), V(0.07, 0.018, 0.02), al)
				for i in 5: k.kure(V((i - 2) * 0.026, 0.272 + absf(i - 2.0) * 0.011, 0.278), 0.014, al)
			elif ad == "govde":
				k.kutu(V(0.09, 0.14, 0.17), V(0.09, 0.16, 0.05), la, V(-20, 0, 24)).kutu(V(-0.09, 0.14, 0.17), V(0.09, 0.16, 0.05), la, V(-20, 0, -24))
				for y in [0.03, -0.05]:
					for x in [-0.15, 0.15]: k.kure(V(x, y, 0.2), 0.02, al)
			elif kol:
				k.kure(V(0, 0, 0), 0.08, la).boru(V(0, -0.08, 0), 0.065, 0.14, la).kutu(V(0.01 * s, 0.075, 0), V(0.13, 0.03, 0.13), al).halka(V(0, -0.12, 0), 0.066, al, Vector3.ZERO, 0.8).halka(V(0, -0.09, 0), 0.066, al, Vector3.ZERO, 0.6)
		"susam_pasta":
			if ad == "bas":
				var kr := Color("fff3e6"); var pe := Color("f59ab8")
				k.boru(V(0, 0.405, 0), 0.3, 0.1, pe).boru(V(0, 0.5, 0), 0.2, 0.1, kr)
				for q in [[0.3, 0.455, 14], [0.2, 0.55, 9]]:
					for i in q[2]: k.kure(V(cos(i * TAU / q[2]) * q[0] * 0.95, q[1], sin(i * TAU / q[2]) * q[0] * 0.95), q[0] * 0.16, kr if q[2] == 14 else pe)
				for i in 3:
					var a := i * TAU / 3 + 0.5
					k.boru(V(cos(a) * 0.09, 0.61, sin(a) * 0.09), 0.018, 0.13, [Color("7fcfbe"), Color("ffd34d"), Color("8fb8f0")][i]).koni(V(cos(a) * 0.09, 0.71, sin(a) * 0.09), 0.028, 0.07, Color("ff9a2b"))
				for i in 6: k.kure(V(cos(i * TAU / 6 + 0.3) * 0.25, 0.47, sin(i * TAU / 6 + 0.3) * 0.25), 0.032, Color("d1343c"))
			elif ad == "govde":
				k.kutu(V(0, -0.03, 0.225), V(0.2, 0.22, 0.03), Color("fffaf0"))
				for i in 5: k.kure(V(-0.08 + i * 0.04, -0.14, 0.24), 0.026, Color("fffaf0"))
				k.kure(V(0, 0.0, 0.243), V(0.035, 0.03, 0.012), Color("d1343c"))
		"poyraz_kartal":
			var ka := Color("7a5236"); var uc := Color("f4e6c8")
			if ad == "govde":
				for j in 2:
					for i in 11:
						var a := (i + 0.5 * j) * TAU / 11
						if absf(angle_difference(a, 0.0)) < 0.35:
							continue
						_tuy(k, V(sin(a) * (0.15 + j * 0.03), 0.2 - j * 0.06, cos(a) * (0.13 + j * 0.03)), V(-28, rad_to_deg(a), 0), 0.2 + j * 0.03, ka if j else ka.lightened(0.15), uc if j else Color("d8902f"))
			elif ad == "bas":
				for i in 3: _tuy(k, V((i - 1) * 0.07, 0.2, -0.2), V(150, 0, (i - 1) * 18), 0.36 - absf(i - 1.0) * 0.05, [uc, Color("d8902f"), uc][i], ka)
				k.halka(V(0, 0.12, -0.02), 0.315, Color("d8902f"), V(6, 0, 0), 0.6)
			elif kol:
				for i in 3: _tuy(k, V(0.05 * s, 0.05 - i * 0.05, -0.01), V(0, 0, (30 - i * 6) * s), 0.24, ka.lightened(0.08 * i), uc)
		"poyraz_firtina":
			var ce := Color("9aa3bd"); var si := Color("ffd84a")
			var sim := func(p: Vector3, b: float, r := Vector3.ZERO):
				_koy(k, Kalip.new().kutu(V(0.02, 0.05, 0) * b, V(0.035, 0.1, 0.02) * b, si, V(0, 0, -32)).kutu(V(0, 0, 0) * b, V(0.09, 0.03, 0.02) * b, si, V(0, 0, 12)).kutu(V(-0.02, -0.055, 0) * b, V(0.03, 0.11, 0.02) * b, si, V(0, 0, -32)), p, r)
			if ad == "bas":
				k.halka(V(0, 0.09, -0.01), 0.31, ce, V(6, 0, 0), 1.3).kutu(V(0, 0.12, 0.29), V(0.16, 0.13, 0.04), ce)
				sim.call(V(0, 0.12, 0.315), 0.8)
				for x in [-1.0, 1.0]:
					for i in 3: k.koni(V(0.31 * x, 0.13 + i * 0.05, -0.02 - i * 0.07), 0.045 - i * 0.006, 0.24, si if i == 1 else ce, V(-52, 0, -24 * x))
			elif ad == "govde":
				k.kure(V(0, 0.06, 0.06), V(0.19, 0.15, 0.14), ce).kutu(V(0, -0.12, 0.17), V(0.2, 0.1, 0.05), ce.darkened(0.2))
				sim.call(V(0, 0.07, 0.205), 1.5)
			elif kol:
				k.kutu(V(0.04 * s, 0.06, 0), V(0.18, 0.06, 0.2), ce, V(0, 0, -22 * s)).kutu(V(0.075 * s, 0.0, 0), V(0.15, 0.05, 0.18), ce.darkened(0.18), V(0, 0, -38 * s)).koni(V(0.13 * s, 0.09, 0), 0.03, 0.14, si, V(0, 0, -50 * s)).boru(V(0, -0.11, 0), 0.07, 0.08, ce)
			elif ay: k.boru(V(0, -0.08, 0), 0.075, 0.12, ce)
		"zuhre_dolunay":
			var gu := Color("f4f1dc")
			if ad == "bas":  # başının ardında dolunay
				k.boru(V(0, 0.14, -0.28), 0.47, 0.04, gu, V(90, 0, 0)).boru(V(0, 0.14, -0.28), 0.5, 0.025, Color("b9c6ee"), V(90, 0, 0))
				for q in [[-0.36, 0.27, 0.05], [-0.28, 0.42, 0.035], [0.33, 0.4, 0.045], [0.42, 0.22, 0.028], [0.05, 0.52, 0.04], [-0.12, 0.02, 0.09], [0.16, 0.24, 0.07], [0.1, -0.16, 0.05]]:
					k.boru(V(q[0], q[1], -0.28), q[2], 0.052, Color("d9d6c2"), V(90, 0, 0))
				for x in [-1.0, 1.0]: k.kristal(V(0.52 * x, 0.5, -0.22), 0.03, 0.11, Color("ffffff")).kristal(V(0.52 * x, 0.5, -0.22), 0.03, 0.11, Color("ffffff"), V(0, 0, 90))
			elif ad == "govde":
				for i in 7: k.kure(V(sin(i * 0.9) * 0.31, -0.25, cos(i * 0.9) * 0.31), 0.035 + 0.012 * (i % 3), gu)
				k.halka(V(0, -0.12, 0), 0.265, Color("8f9fd6"), V(5, 0, 4), 0.5)
			elif kol: k.kure(V(0.03 * s, 0.03, 0), V(0.1, 0.07, 0.1), Color("8f9fd6")).halka(V(0, -0.13, 0), 0.066, gu, Vector3.ZERO, 0.9)
		"zuhre_gunes":
			var sa := Color("ffd23c")
			if ad == "bas":  # güneş tacı
				k.halka(V(0, 0.1, -0.22), 0.36, sa, V(90, 0, 0), 0.9)
				for i in 15:
					var a := lerpf(-0.35, PI + 0.35, i / 14.0)
					var b := 0.24 if i % 2 == 0 else 0.15
					k.koni(V(cos(a) * (0.38 + b * 0.5), 0.1 + sin(a) * (0.38 + b * 0.5), -0.22), 0.05 if i % 2 == 0 else 0.038, b, sa if i % 2 == 0 else Color("ff9a3b"), V(0, 0, rad_to_deg(a) - 90))
			elif ad == "govde":
				k.boru(V(0, 0.02, 0.2), 0.075, 0.03, sa, V(76, 0, 0))
				for i in 8: k.koni(V(cos(i * PI / 4) * 0.1, 0.02 + sin(i * PI / 4) * 0.1, 0.205), 0.024, 0.06, Color("fff0a0"), V(0, 0, rad_to_deg(i * PI / 4) - 90))
				for i in 12: k.koni(V(sin(i * PI / 6) * 0.32, -0.24, cos(i * PI / 6) * 0.32), 0.05, 0.14, sa if i % 2 == 0 else Color("ff5a3a"), V(-14 * cos(i * PI / 6), 0, 14 * sin(i * PI / 6)))
			elif kol: k.kure(V(0.03 * s, 0.03, 0), V(0.1, 0.07, 0.1), sa).halka(V(0, -0.13, 0), 0.066, sa, Vector3.ZERO, 1.0)
