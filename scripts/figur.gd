class_name Figur
extends Node3D
## Oynar parçalı 3B figür. Modeller +Z yönüne bakar, bir birim bir zemin karesidir.
## Tasarımların tamamı bu oyuna aittir; hazır model yoktur.

const GOZ := Color("1b1f3b")
static var _depo := {}
static var _beyaz: StandardMaterial3D
static var _beyaz_hafif: StandardMaterial3D
var tur := ""
var tip := ""
var kostum := ""
var anahtar := ""  # ağ önbelleğindeki adı: "toka" veya "toka:kostüm"
var par := {}  # parça adı -> MeshInstance3D
var birlesik: FigurBirlesik  # parçaları tek çağrıda çizen ağ
var _parla := false

static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

func parca(ad: String, p: Vector3, k: Kalip = null, ust: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.position = p
	m.material_override = Kalip.malzeme()
	if k:
		if kostum != "": Kostum.giydir(kostum, ad, k)
		m.mesh = k.bitir()
	(ust if ust else self).add_child(m)
	par[ad] = m
	return m

## Aynı figür ikinci kez istenince ağlar yeniden kurulmaz.
## giyim "?" ise kahramanın kayıtta seçili kostümü kullanılır.
static func yap(t: String, silah := {}, giyim := "?") -> Figur:
	var f := Figur.new()
	f.tur = t
	f.kostum = Kostum.secili(t) if giyim == "?" else giyim
	f.anahtar = t if f.kostum == "" else t + ":" + f.kostum
	if _depo.has(f.anahtar):
		for d in _depo[f.anahtar]:
			var m := MeshInstance3D.new()
			m.mesh = d[2]
			m.position = d[1]
			m.material_override = Kalip.malzeme()
			(f.par[d[3]] if d[3] != "" else f).add_child(m)
			f.par[d[0]] = m
	else:
		if f.has_method("_" + t): f.call("_" + t)
		elif Veri.DUSMANLAR.has(t) or t == "fokur": Figur2.kur(f, t)
		else: Kisiler.kur(f, t)
		var l := []
		for ad in f.par:
			var ust := ""
			for q in f.par:
				if f.par[q] == f.par[ad].get_parent():
					ust = q
			l.append([ad, f.par[ad].position, f.par[ad].mesh, ust])
		_depo[f.anahtar] = l
	FigurBirlesik.kur(f)
	if not silah.is_empty():
		f.silah_tak(silah)
	return f

func silah_tak(s: Dictionary) -> void:
	for ad in ["silah", "silah2"]:
		if par.has(ad):
			par[ad].queue_free()
			par.erase(ad)
	tip = s.tip
	var el: Node3D = par.kolR if not tip in ["yay", "kapak"] else par.kolL
	_silah_dugumu("silah", s, el)
	if tip == "zemberek":
		_silah_dugumu("silah2", s, par.kolL)

func _silah_dugumu(ad: String, s: Dictionary, el: Node3D) -> void:
	var an := "s_%s_%d_%d" % [s.tip, int(s.bicim), int(s.nadirlik)]
	if not _depo.has(an):
		_depo[an] = silah_kalibi(s).bitir()
	var m := MeshInstance3D.new()
	m.mesh = _depo[an]
	m.material_override = Kalip.malzeme()
	m.position = V(0, -0.2, 0)
	m.rotation.x = PI / 2
	el.add_child(m)
	par[ad] = m

func parla(b: bool, hafif := false) -> void:
	if b == _parla:
		return
	_parla = b
	if _beyaz == null:
		_beyaz = StandardMaterial3D.new()
		_beyaz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_beyaz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_beyaz.albedo_color = Color(1, 1, 1, 0.75)
		_beyaz_hafif = _beyaz.duplicate()
		_beyaz_hafif.albedo_color.a = 0.28
	for m in cizilen():
		m.material_overlay = (_beyaz_hafif if hafif else _beyaz) if b else null

## Gerçekten çizilen ağlar: birleşik gövde ile sonradan takılan silah ve parçalar.
func cizilen() -> Array:
	return [birlesik] + par.values().filter(func(p): return not birlesik._parca.has(p))

# ================= silahlar (+Z yönünde uzanır) =================
static func silah_kalibi(s: Dictionary) -> Kalip:
	var k := Kalip.new()
	var r: Color = Veri.NADIRLIK[int(s.nadirlik)].renk
	var ko := r.darkened(0.35)
	var ah := Color("8a5a3c")
	var b := int(s.bicim)
	match s.tip:
		"cekic":
			k.boru(V(0, 0, 0.24), 0.028, 0.72, ah, V(90, 0, 0))
			if b == 0:
				k.kutu(V(0, 0, 0.58), V(0.2, 0.42, 0.22), r)
				k.kutu(V(0, 0.17, 0.58), V(0.24, 0.09, 0.26), ko)
				k.kutu(V(0, -0.17, 0.58), V(0.24, 0.09, 0.26), ko)
			elif b == 1:
				k.boru(V(0, 0, 0.58), 0.13, 0.44, r)
				k.boru(V(0, 0.2, 0.58), 0.17, 0.08, ko)
				k.boru(V(0, -0.2, 0.58), 0.17, 0.08, ko)
			else:
				k.kutu(V(0, 0.05, 0.58), V(0.22, 0.3, 0.24), r)
				k.koni(V(0, -0.2, 0.58), 0.13, 0.26, ko, V(180, 0, 0))
		"yay":
			for i in 11:
				var a := lerpf(-1.0, 1.0, i / 10.0)
				k.kure(V(0, a * 0.36, 0.14 * (1.0 - a * a)), V(0.035, 0.055, 0.035), r if i in [0, 1, 9, 10] else (ko if i in [4, 5, 6] else r))
			k.boru(V(0, 0, 0), 0.008, 0.72, Color("fff6dc"))
			if b > 0:
				for y in [-0.36, 0.36]:
					k.koni(V(0, y * 1.1, 0.03), 0.05, 0.14, ko, V(0 if y > 0 else 180, 0, 0))
		"kapak":
			k.boru(V(0, 0, 0.05), 0.3 + b * 0.02, 0.06, ko, V(90, 0, 0))
			k.kure(V(0, 0, 0.06), V(0.27, 0.27, 0.09), r)
			k.kure(V(0, 0, 0.16), 0.055, ah)
			if b > 0:
				for i in 6:
					k.kure(V(cos(i * TAU / 6) * 0.2, sin(i * TAU / 6) * 0.2, 0.12), 0.03, ko)
		"boru":
			for x in ([-0.09, 0.09] if b == 1 else [0.0]):
				var yc := 0.12 if b == 2 else 0.085
				k.boru(V(x, 0, 0.14), yc, 0.6, r, V(90, 0, 0))
				k.boru(V(x, 0, 0.42), yc * 1.25, 0.08, ko, V(90, 0, 0))
				k.boru(V(x, 0, 0.45), yc * 0.8, 0.05, GOZ, V(90, 0, 0))
				k.boru(V(x, 0, 0.02), yc * 1.12, 0.06, ko, V(90, 0, 0))
		"tabanca":
			k.kutu(V(0, 0.02, 0.1), V(0.12, 0.14, 0.32), r)
			k.boru(V(0, 0.02, 0.32), 0.04, 0.18, ko, V(90, 0, 0))
			k.kutu(V(0, -0.09, 0.02), V(0.08, 0.16, 0.09), ah)
			if b == 0: k.boru(V(0, 0.12, 0.08), 0.07, 0.1, ko, V(0, 0, 90))
			else: k.kutu(V(0, 0.13, 0.08), V(0.09, 0.12 if b == 1 else 0.06, 0.2), ko)
		"ney":
			k.boru(V(0, 0, 0.24), 0.032 + b * 0.008, 0.62 - b * 0.06, r, V(90, 0, 0))
			for i in 5:
				k.halka(V(0, 0, 0.1 + i * 0.09), 0.038 + b * 0.008, ko, V(90, 0, 0))
			if b == 2: k.koni(V(0, 0, 0.55), 0.09, 0.14, ko, V(-90, 0, 0))
		"zemberek":  # tek elle tutulan yaylı iğne atar
			k.kutu(V(0, 0, 0.08), V(0.07, 0.08, 0.34), ah)
			for i in 9:
				var a := lerpf(-1.0, 1.0, i / 8.0)
				k.kure(V(a * 0.2, 0.02, 0.24 - 0.09 * a * a), V(0.035, 0.028, 0.028), r)
			for i in 3: k.halka(V(0, 0.06, 0.0 + i * 0.05), 0.045, ko, V(90, 0, 0))
			if b > 0: k.kure(V(0, 0.05, 0.27), 0.04 + 0.01 * b, ko)
		"simit":  # susamlı halka
			k.ekle("kalin_halka", V(0, 0, 0.1), V(0.13, 0.13, 0.13), Color("c9823e"))
			for i in 10: k.kure(V(cos(i * 0.628) * 0.125, 0.045, 0.1 + sin(i * 0.628) * 0.125), 0.016, Color("fff0c8"))
			for i in 3 + b: k.kristal(V(cos(i * TAU / (3 + b)) * 0.19, 0, 0.1 + sin(i * TAU / (3 + b)) * 0.19), 0.035, 0.1, r, V(90, -rad_to_deg(i * TAU / (3 + b)) + 90, 0))
		"yatagan":  # iki kavisli kılıç
			k.boru(V(0, 0, 0.0), 0.035, 0.2, ah, V(90, 0, 0))
			k.kure(V(0, 0, -0.12), 0.055, Color("e8c25a"))
			k.kutu(V(0, 0, 0.11), V(0.06, 0.16, 0.05), Color("e8c25a"))
			for i in 9:
				var u := i / 8.0
				var y := sin(u * TAU * 0.8) * (0.05 + b * 0.012)
				k.kutu(V(0, y, 0.18 + u * 0.62), V(0.03, lerpf(0.1, 0.13, sin(u * PI)) * (1.0 if i < 8 else 0.55), 0.1), r if i % 2 == 0 or b == 0 else r.lightened(0.2), V(-cos(u * TAU * 0.8) * 22.0, 0, 0))
		"usturlap":  # gökyüzü ölçüm aleti
			k.boru(V(0, 0, 0.04), 0.022, 0.24, ah, V(90, 0, 0))
			k.halka(V(0, 0, 0.36), 0.19, r, V(0, 0, 90))
			k.halka(V(0, 0, 0.36), 0.13, ko, V(0, 0, 40 + b * 25))
			k.kure(V(0, 0, 0.36), 0.06, Color("ffe9a8"))
			for i in 4 + b: k.kristal(V(0, cos(i * TAU / (4 + b)) * 0.24, 0.36 + sin(i * TAU / (4 + b)) * 0.24), 0.03, 0.09, r.lightened(0.2), V(rad_to_deg(i * TAU / (4 + b)), 0, 0))
	return k

# ================= kahramanlar =================
func _iskelet(govde: Kalip, bas: Kalip, kol: Color, ten: Color, ayak: Color, alcak := 0.0) -> void:
	parca("govde", V(0, 0.36, 0), govde)
	parca("bas", V(0, 0.82 - alcak, 0), bas)
	for s in [["L", 1.0], ["R", -1.0]]:
		parca("ayak" + s[0], V(0.1 * s[1], 0.2, 0), Kalip.new().boru(V(0, -0.07, 0), 0.06, 0.16, ayak.darkened(0.15)).kure(V(0, -0.15, 0.035), V(0.085, 0.06, 0.12), ayak))
		parca("kol" + s[0], V(0.22 * s[1], 0.5 - alcak * 0.5, 0), Kalip.new().kure(V(0, 0, 0), 0.075, kol).boru(V(0, -0.08, 0), 0.06, 0.14, kol).kure(V(0, -0.19, 0), 0.07, ten))

func _yuz(k: Kalip, ten: Color, gozlu := true) -> Kalip:
	k.kure(V(0, 0, 0), V(0.3, 0.265, 0.28), ten)
	k.kure(V(0.29, -0.03, 0), 0.055, ten).kure(V(-0.29, -0.03, 0), 0.055, ten)
	for x in [-0.11, 0.11]:
		if gozlu:
			k.kure(V(x, -0.02, 0.262), V(0.038, 0.056, 0.022), GOZ)
			k.kure(V(x + 0.012, 0.005, 0.28), 0.014, Color.WHITE)
		k.kure(V(x * 1.65, -0.095, 0.21), V(0.045, 0.028, 0.02), ten.lerp(Color("ff6a5a"), 0.4))
	k.kure(V(0, -0.115, 0.254), V(0.035, 0.012, 0.012), GOZ)
	return k

func _toka() -> void:
	var ten := Color("f3bd92"); var sac := Color("d9592b")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.23, 0.17), Color("2f9c95"))
	g.kutu(V(0, -0.02, 0.13), V(0.26, 0.32, 0.1), Color("8b5a3a")).kutu(V(0, -0.06, 0.19), V(0.14, 0.09, 0.02), Color("5f3b26"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.05), V(0.325, 0.28, 0.29), sac).kure(V(0, 0.33, -0.12), 0.13, sac)
	b.kure(V(-0.1, 0.18, 0.17), V(0.16, 0.08, 0.1), sac, V(0, 0, 18)).kure(V(0.12, 0.17, 0.17), V(0.15, 0.08, 0.1), sac, V(0, 0, -18))
	b.halka(V(0, 0.11, -0.01), 0.3, GOZ, V(8, 0, 0), 0.8)
	for x in [-0.1, 0.1]:
		b.boru(V(x, 0.17, 0.27), 0.095, 0.07, Color("c98b3a"), V(78, 0, 0)).boru(V(x, 0.18, 0.305), 0.065, 0.02, Color("8df0b8"), V(78, 0, 0))
	_iskelet(g, b, Color("2f9c95"), ten, Color("5a3b33"))

func _yelda() -> void:
	var ten := Color("a96a45"); var sac := Color("f1eee6"); var be := Color("b8324a")
	var g := Kalip.new().etek(V(0, -0.01, 0), 0.32, 0.36, Color("e2b23a")).halka(V(0, -0.12, 0), 0.285, Color("2d5f86"), V(0, 0, 0), 0.7)
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.04, -0.05), V(0.32, 0.27, 0.29), sac).kure(V(0, 0.13, 0.17), V(0.24, 0.07, 0.11), sac)
	for x in [-0.27, 0.27]:
		for i in 4: b.kure(V(x, -0.12 - i * 0.1, -0.02), 0.07 - i * 0.007, sac)
	b.kure(V(0, 0.17, -0.02), V(0.31, 0.23, 0.29), be).halka(V(0, 0.14, 0), 0.29, be.lightened(0.25), V(0, 0, 0), 1.3).kure(V(0, 0.43, -0.02), 0.095, Color("fff3e0"))
	_iskelet(g, b, Color("e2b23a"), ten, Color("6a4030"))

func _bakrac() -> void:
	var ten := Color("e3a97c"); var sac := Color("8f8a96"); var ba := Color("d98a4a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.29, 0.25, 0.23), Color("7b4f9c")).kure(V(0, 0.03, 0.09), V(0.17, 0.2, 0.17), Color("f2e3c6"))
	g.halka(V(0, -0.07, 0), 0.25, Color("2fb3b0"), V(0, 0, 0), 1.7)
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0, -0.06), V(0.34, 0.28, 0.28), sac)
	for x in [-0.11, 0.11]: b.kutu(V(x, 0.075, 0.27), V(0.1, 0.03, 0.03), GOZ, V(0, 0, -x * 120))
	b.kure(V(0, 0.16, 0), V(0.31, 0.24, 0.3), ba).boru(V(0, 0.15, 0), 0.36, 0.05, ba.darkened(0.2)).kure(V(0, 0.4, 0), V(0.08, 0.04, 0.08), ba.darkened(0.2))
	_iskelet(g, b, Color("7b4f9c"), ten, Color("4a3a55"))

func _fitil() -> void:
	var ten := Color("f6cfae"); var sac := Color("e8478c")
	var g := Kalip.new().etek(V(0, -0.02, 0), 0.27, 0.4, Color("4b3a78")).halka(V(0, 0, 0), 0.19, Color("f2c23c"), V(0, 0, 0), 1.2).halka(V(0, -0.14, 0), 0.24, Color("f2c23c"), V(0, 0, 0), 1.2).halka(V(0, 0.18, 0), 0.13, Color("37b5e0"), V(0, 0, 0), 1.6)
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.05), V(0.33, 0.28, 0.29), sac)
	for i in 5: b.koni(V(-0.2 + i * 0.1, 0.13, 0.22), 0.07, 0.17, sac, V(150, 0, -20 + i * 10))
	for i in 5: b.kure(V(0, 0.32 + i * 0.075, -0.06 - i * i * 0.012), 0.085 - i * 0.012, sac)
	b.kure(V(0, 0.71, -0.26), 0.07, Color("ffe36b"))
	for i in 5: b.koni(V(cos(i * 1.257) * 0.09, 0.71 + sin(i * 1.257) * 0.09, -0.26), 0.035, 0.08, Color("ff9a2b"), V(0, 0, rad_to_deg(i * 1.257) - 90))
	b.kutu(V(0, -0.06, 0.285), V(0.13, 0.045, 0.02), Color("fff0d0")).kutu(V(0, -0.13, 0.25), V(0.13, 0.05, 0.03), Color.WHITE)
	_iskelet(g, b, Color("4b3a78"), ten, Color("f2c23c"))

func _cark() -> void:
	var ten := Color("e8b48c"); var ak := Color("f3efe6")
	var g := Kalip.new().kure(V(0, -0.02, 0), V(0.23, 0.22, 0.19), Color("f0dcae")).kure(V(0, -0.08, 0.01), V(0.24, 0.17, 0.2), Color("5b9a4d")).kutu(V(0, 0.03, 0.15), V(0.2, 0.18, 0.08), Color("5b9a4d"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, -0.02, -0.08), V(0.31, 0.24, 0.24), ak)
	b.kure(V(0, -0.19, 0.17), V(0.23, 0.17, 0.12), ak).kure(V(0, -0.32, 0.15), V(0.14, 0.14, 0.09), ak)
	b.kure(V(-0.08, -0.1, 0.28), V(0.1, 0.045, 0.04), ak.darkened(0.06), V(0, 0, -14)).kure(V(0.08, -0.1, 0.28), V(0.1, 0.045, 0.04), ak.darkened(0.06), V(0, 0, 14)).kure(V(0, -0.05, 0.3), 0.055, Color("e09070"))
	b.kure(V(0, 0.15, -0.02), V(0.32, 0.16, 0.31), Color("8a5f3e")).kure(V(0, 0.1, 0.25), V(0.2, 0.03, 0.15), Color("6d4a30"))
	b.halka(V(-0.11, -0.01, 0.28), 0.075, Color("d6a648"), V(90, 0, 0), 1.4)
	_iskelet(g, b, Color("f0dcae"), ten, Color("55402f"), 0.08)
	var d := Kalip.new().boru(V(0, 0, 0), 0.15, 0.07, Color("d6a648"), V(90, 0, 0)).boru(V(0, 0, -0.03), 0.06, 0.06, Color("8a5f3e"), V(90, 0, 0))
	for i in 8: d.kutu(V(cos(i * PI / 4) * 0.17, sin(i * PI / 4) * 0.17, 0), V(0.07, 0.06, 0.07), Color("d6a648"), V(0, 0, i * 45))
	parca("donen", V(0, 0.4, -0.24), d)

func _nefes() -> void:
	var ten := Color("c98a62"); var pel := Color("2c7f86")
	var g := Kalip.new().etek(V(0, -0.07, 0), 0.31, 0.5, pel).kutu(V(0, -0.05, 0.19), V(0.11, 0.42, 0.06), Color("f1e6cf"), V(-14, 0, 0))
	for q in [V(0.17, -0.1, 0.16), V(-0.18, -0.02, 0.13), V(-0.2, -0.2, 0.17), V(0.2, -0.23, 0.17)]: g.kure(q, 0.028, Color("ffe9a8"))
	var b := _yuz(Kalip.new(), ten, false)
	for x in [-0.11, 0.11]: b.kutu(V(x, -0.02, 0.27), V(0.085, 0.022, 0.02), GOZ, V(0, 0, -x * 90))
	b.kure(V(0, 0.04, -0.07), V(0.36, 0.33, 0.32), pel).koni(V(0, 0.34, -0.22), 0.15, 0.34, pel, V(-48, 0, 0))
	b.kure(V(0.07, 0.15, 0.2), V(0.16, 0.07, 0.09), Color("8e6ad0"), V(0, 0, -22)).kure(V(-0.13, 0.13, 0.2), V(0.1, 0.07, 0.09), Color("8e6ad0"), V(0, 0, 26))
	_iskelet(g, b, pel, ten, Color("3b3357"))

func _ilmek() -> void:
	var ten := Color("e9b58e"); var sac := Color("2a3566"); var ki := Color("c2503a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.24, 0.17), Color("f3e4c4")).etek(V(0, -0.1, 0), 0.28, 0.22, ki)
	for i in 8:
		var a := i * TAU / 8
		g.kutu(V(sin(a) * 0.235, -0.12, cos(a) * 0.235), V(0.07, 0.07, 0.03), Color("f4d35e") if i % 2 == 0 else Color("3fa7a0"), V(0, rad_to_deg(a), 45))
	g.kutu(V(0.1, 0.06, 0.13), V(0.1, 0.24, 0.07), ki).kutu(V(-0.1, 0.06, 0.13), V(0.1, 0.24, 0.07), ki)
	# sırtta yün yumağı
	g.kure(V(0, 0.05, -0.25), 0.15, Color("e86aa6"))
	for r in [V(0, 0, 0), V(60, 0, 30), V(110, 0, -40)]: g.halka(V(0, 0.05, -0.25), 0.145, Color("f79ac6"), r, 0.5)
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.05), V(0.33, 0.27, 0.29), sac)
	for x in [-0.25, 0.25]: b.kure(V(x, -0.1, 0.03), V(0.1, 0.18, 0.16), sac)
	b.kure(V(0, 0.14, 0.18), V(0.25, 0.075, 0.1), sac).kure(V(0, 0.32, -0.09), V(0.14, 0.12, 0.13), sac)
	for s in [-1.0, 1.0]:
		b.boru(V(0, 0.36, -0.09), 0.014, 0.56, Color("e8d3a8"), V(0, 0, 48 * s)).kure(V(-0.21 * s, 0.55, -0.09), 0.04, Color("f4d35e") if s > 0 else Color("3fa7a0"))
	_iskelet(g, b, Color("f3e4c4"), ten, Color("7a3f34"))

func _susam() -> void:
	var ten := Color("d99a6c"); var si := Color("c9823e")
	var g := Kalip.new().kure(V(0, -0.01, 0), V(0.27, 0.25, 0.23), Color("f5efe0"))
	for y in [0.1, 0.0]: g.halka(V(0, y, 0), 0.235 if y > 0.05 else 0.255, Color("3d74b8"), V(0, 0, 0), 0.7)
	g.halka(V(0, -0.11, 0), 0.24, Color("d1443c"), V(0, 0, 0), 1.6).kutu(V(0.17, 0.02, 0.1), V(0.12, 0.3, 0.16), Color("5a4632")).kutu(V(-0.17, 0.02, 0.1), V(0.12, 0.3, 0.16), Color("5a4632"))
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.06, -0.05), V(0.32, 0.25, 0.28), Color("3c2a22"))
	b.kure(V(-0.06, -0.09, 0.28), V(0.075, 0.03, 0.03), Color("3c2a22"), V(0, 0, 14)).kure(V(0.06, -0.09, 0.28), V(0.075, 0.03, 0.03), Color("3c2a22"), V(0, 0, -14))
	# başının üstünde simit tablası
	b.halka(V(0, 0.27, 0), 0.15, Color("d1443c"), V(0, 0, 0), 1.3).boru(V(0, 0.33, 0), 0.4, 0.05, Color("a5703f")).halka(V(0, 0.35, 0), 0.37, Color("7d5230"), V(0, 0, 0), 0.5)
	for i in 5:
		var a := i * TAU / 5
		b.ekle("kalin_halka", V(cos(a) * 0.21, 0.4, sin(a) * 0.21), V(0.11, 0.11, 0.11), si)
	for i in 3: b.ekle("kalin_halka", V(0.02 * i, 0.46 + i * 0.075, 0), V(0.115, 0.115, 0.115), si.lightened(0.08 * i))
	_iskelet(g, b, Color("f5efe0"), ten, Color("4a3528"))

func _poyraz() -> void:
	var ten := Color("cf9468"); var sac := Color("dfe7ee"); var tu := Color("23c1c9")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.24, 0.17), Color("39415c")).kutu(V(0, 0.02, 0.14), V(0.08, 0.32, 0.06), Color("f0f3f6")).halka(V(0, -0.1, 0), 0.19, Color("e8c25a"), V(0, 0, 0), 1.1)
	g.kure(V(0.1, -0.17, 0), V(0.13, 0.12, 0.14), Color("eef1f4")).kure(V(-0.1, -0.17, 0), V(0.13, 0.12, 0.14), Color("eef1f4"))
	g.halka(V(0, 0.18, 0), 0.17, tu, V(0, 0, 0), 1.8)
	var b := _yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.05), V(0.325, 0.27, 0.29), sac)
	# rüzgârla geriye yatmış saç
	for q in [[-0.18, 0.2, 40.0], [0.0, 0.27, 0.0], [0.18, 0.2, -40.0], [-0.1, 0.1, 25.0], [0.1, 0.1, -25.0]]: b.koni(V(q[0], q[1], -0.24), 0.11, 0.36, sac, V(-62, 0, q[2]))
	b.koni(V(0.1, 0.14, 0.24), 0.08, 0.2, sac, V(150, 0, -35)).koni(V(-0.06, 0.15, 0.25), 0.08, 0.19, sac, V(155, 0, -20))
	b.kutu(V(-0.11, 0.07, 0.275), V(0.11, 0.028, 0.02), Color("9fb0bd"), V(0, 0, -16)).kutu(V(0.11, 0.07, 0.275), V(0.11, 0.028, 0.02), Color("9fb0bd"), V(0, 0, 16))
	b.kutu(V(0.15, -0.07, 0.262), V(0.08, 0.02, 0.02), Color("a8563f"), V(0, 0, 50))
	_iskelet(g, b, Color("39415c"), ten, Color("2a2f45"))
	var at := Kalip.new()
	for i in 6: at.kutu(V(0, -0.02 * i, -0.06 - i * 0.1), V(0.15 - i * 0.012, 0.035, 0.12), tu if i % 2 == 0 else tu.lightened(0.18))
	parca("atki", V(0.07, 0.53, -0.14), at)

func _zuhre() -> void:
	var ten := Color("8a5a44"); var ce := Color("26306e"); var al := Color("f3c85a")
	var g := Kalip.new().etek(V(0, -0.07, 0), 0.33, 0.5, ce).halka(V(0, -0.29, 0), 0.32, al, V(0, 0, 0), 0.5).halka(V(0, 0.15, 0), 0.16, al, V(0, 0, 0), 1.1)
	for i in 9:
		var a := i * 2.4
		var y := -0.24 + i * 0.04
		var yc := lerpf(0.32, 0.17, (y + 0.32) / 0.5)
		g.kure(V(sin(a) * yc, y, cos(a) * yc), 0.022 + 0.01 * (i % 2), al)
	var b := _yuz(Kalip.new(), ten)
	var sac := Color("5a2f8f").lerp(Color("c84f8f"), 0.35)
	b.kure(V(0, 0.05, -0.06), V(0.34, 0.29, 0.3), sac)
	for x in [-0.27, 0.27]:
		b.kure(V(x, 0.2, -0.06), 0.13, sac).halka(V(x * 0.9, 0.16, -0.05), 0.075, al, V(0, 0, x * 170))
	b.kure(V(-0.09, 0.16, 0.18), V(0.17, 0.08, 0.1), sac, V(0, 0, 20)).kure(V(0.1, 0.16, 0.18), V(0.16, 0.08, 0.1), sac, V(0, 0, -20))
	b.kristal(V(0, 0.17, 0.29), 0.035, 0.09, Color("9df0ff"))
	_iskelet(g, b, ce, ten, Color("463a78"))
	var d := Kalip.new().kure(V(0.46, 0.02, 0), 0.07, Color("ff9d5c")).kure(V(-0.32, 0.04, 0.36), 0.05, Color("7fe0ff")).kure(V(-0.2, -0.02, -0.42), 0.06, Color("c7f08a")).halka(V(0.46, 0.02, 0), 0.105, al, V(20, 0, 20), 0.35)
	parca("donen", V(0, 1.02, 0), d)

# ================= buz canavarları =================
func _buzcuk() -> void:
	var g := Kalip.new().kutu(V(0, 0, 0), V(0.42, 0.44, 0.38), Color("7fcdf0"), V(0, 8, 3)).kutu(V(0.12, 0.05, 0.03), V(0.22, 0.28, 0.38), Color("b9ecfd"), V(0, -6, 10))
	g.kure(V(0, 0.24, -0.01), V(0.29, 0.13, 0.27), Color("d8e6f2")).kure(V(0.15, 0.2, 0.13), 0.1, Color("d8e6f2")).kure(V(-0.18, 0.19, 0.08), 0.1, Color("d8e6f2"))
	g.kure(V(0, 0.02, 0.2), V(0.15, 0.15, 0.07), Color("fffbe8")).kure(V(0, 0.02, 0.255), V(0.07, 0.075, 0.03), GOZ).kure(V(0.02, 0.05, 0.28), 0.02, Color.WHITE)
	g.kutu(V(0, 0.17, 0.22), V(0.26, 0.05, 0.08), Color("4f8fc0"), V(12, 0, -8))
	parca("govde", V(0, 0.36, 0), g)
	for x in [-1.0, 1.0]: parca("ayak" + ("L" if x > 0 else "R"), V(0.12 * x, 0.15, 0), Kalip.new().kure(V(0, -0.08, 0.02), V(0.09, 0.07, 0.11), Color("3f6f9e")))

func _kiragi() -> void:
	var mor := Color("a99ff0")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.26, 0.27, 0.24), mor).kure(V(0, -0.07, 0.1), V(0.17, 0.17, 0.16), Color("eceaff"))
	for x in [-0.1, 0.1]: g.kure(V(x, 0.07, 0.19), V(0.1, 0.11, 0.06), Color("fff9d8")).kure(V(x, 0.07, 0.245), V(0.045, 0.055, 0.02), GOZ)
	g.koni(V(0, -0.02, 0.27), 0.045, 0.12, Color("ffb03b"), V(110, 0, 0))
	for i in 9:
		var a := PI * (i / 8.0)
		g.kristal(V(cos(a) * 0.26, sin(a) * 0.26 + 0.02, -0.06), 0.06, 0.24, Color("dff6ff") if i % 2 == 0 else Color("9fe0f7"), V(-15, 0, rad_to_deg(a) - 90))
	parca("govde", V(0, 0.72, 0), g)
	for x in [-1.0, 1.0]:
		var k := Kalip.new()
		for i in 3: k.kure(V((0.1 + i * 0.07) * x, -0.02 * i, 0), V(0.13, 0.035, 0.12 - i * 0.02), mor.darkened(0.15))
		parca("kanat" + ("L" if x > 0 else "R"), V(0.2 * x, 0.74, 0), k)

func _sarkit() -> void:
	var g := Kalip.new().kure(V(0, 0, 0), V(0.27, 0.23, 0.31), Color("6b7bb4")).kure(V(0, -0.05, 0.24), V(0.15, 0.13, 0.15), Color("dfc9b8")).kure(V(0, -0.04, 0.39), 0.045, GOZ)
	for x in [-0.08, 0.08]: g.kure(V(x, 0.02, 0.355), V(0.03, 0.04, 0.02), GOZ)
	for i in 5:
		for j in 7:
			var a := lerpf(-1.25, 1.25, j / 6.0)
			var b := lerpf(-1.5, 0.75, i / 4.0)
			var y := V(sin(a) * cos(b), cos(a) * cos(b), sin(b))
			var bz := Basis(Quaternion(Vector3.UP, y.normalized()))
			g.kristal(y * V(0.3, 0.27, 0.32), 0.055, 0.26, Color("bdeefd") if (i + j) % 2 == 0 else Color("7cc9e8"), bz.get_euler() * 180.0 / PI)
	parca("govde", V(0, 0.32, 0), g)
	for x in [-1.0, 1.0]: parca("ayak" + ("L" if x > 0 else "R"), V(0.14 * x, 0.12, 0), Kalip.new().kure(V(0, -0.05, 0.14), V(0.07, 0.06, 0.09), Color("49557f")).kure(V(0, -0.05, -0.14), V(0.07, 0.06, 0.09), Color("49557f")))

func _koca_boynuz() -> void:
	var yun := Color("c3d4e8"); var ta := Color("56608e")
	var g := Kalip.new()
	for q in [[0, 0, 0, 0.62], [0.32, 0.12, 0.35, 0.4], [-0.32, 0.12, 0.35, 0.4], [0.35, 0.1, -0.35, 0.42], [-0.35, 0.1, -0.35, 0.42], [0, 0.32, 0.25, 0.42], [0, 0.34, -0.3, 0.44], [0, -0.1, -0.62, 0.38], [0.4, -0.15, 0, 0.38], [-0.4, -0.15, 0, 0.38]]:
		g.kure(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.92, q[3]), yun)
	for q in [[0, 0.8, 0.3, 0.17, 0.7, 12], [0.22, 0.72, -0.1, 0.15, 0.6, -8], [-0.24, 0.72, -0.15, 0.15, 0.62, -8], [0.02, 0.76, -0.5, 0.17, 0.75, -24]]:
		g.kristal(V(q[0], q[1], q[2]), q[3], q[4], Color("74cdf0"), V(q[5], 30, -q[0] * 50)).kristal(V(q[0] + 0.05, q[1] - 0.05, q[2] + 0.06), q[3] * 0.7, q[4] * 0.7, Color("c4f0fe"), V(q[5] + 10, 0, -q[0] * 90))
	parca("govde", V(0, 1.02, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0.1), V(0.3, 0.32, 0.36), ta).kure(V(0, -0.16, 0.38), V(0.2, 0.17, 0.2), Color("8d97c4")).kure(V(0, 0.2, 0), V(0.32, 0.2, 0.28), yun)
	for x in [-1.0, 1.0]:
		b.kure(V(0.15 * x, 0.04, 0.38), V(0.065, 0.075, 0.05), Color("ffe36b")).kure(V(0.15 * x, 0.03, 0.425), 0.032, Color("b3261e")).kutu(V(0.15 * x, 0.13, 0.41), V(0.17, 0.05, 0.06), GOZ, V(0, 0, 20 * x)).kure(V(0.07 * x, -0.15, 0.565), 0.03, GOZ)
		for i in 15:
			var u := i / 14.0
			var a := 1.9 + u * 4.7
			var yc := lerpf(0.34, 0.14, u)
			b.kure(V((0.3 + u * 0.3) * x, 0.1 + sin(a) * yc, -0.08 - cos(a) * yc), lerpf(0.15, 0.035, u), Color("7fd6f5") if i % 2 == 0 else Color("c4f0fe"))
	parca("bas", V(0, 1.05, 0.72), b)
	for q in [["ayakL", 0.3, 0.38], ["ayakR", -0.3, 0.38], ["ayakL2", 0.3, -0.42], ["ayakR2", -0.3, -0.42]]:
		parca(q[0], V(q[1], 0.6, q[2]), Kalip.new().boru(V(0, -0.24, 0), 0.13, 0.5, ta).boru(V(0, -0.52, 0.01), 0.17, 0.16, Color("2f3557")))

# ================= Eğrelti canavarları =================
func _cirpan() -> void:  # yaprak yeleli küçük avcı
	var tu := Color("2fa79a"); var ka := Color("f3e2a4"); var ya := Color("ff9a3d")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.17, 0.18, 0.27), tu).kure(V(0, -0.05, 0.05), V(0.13, 0.14, 0.2), ka)
	for i in 4: g.kutu(V(0, 0.16, 0.1 - i * 0.1), V(0.035, 0.05, 0.05), ya, V(30, 0, 0))
	parca("govde", V(0, 0.44, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.18, 0.165, 0.19), tu).kure(V(0, -0.05, 0.19), V(0.11, 0.08, 0.14), tu.lightened(0.12)).kure(V(0, -0.1, 0.17), V(0.09, 0.035, 0.12), ka)
	for x in [-1.0, 1.0]:
		b.kure(V(0.1 * x, 0.05, 0.12), V(0.055, 0.065, 0.045), Color("fff4b8")).kure(V(0.115 * x, 0.05, 0.155), V(0.022, 0.045, 0.015), GOZ).kutu(V(0.1 * x, 0.115, 0.14), V(0.1, 0.03, 0.05), tu.darkened(0.35), V(0, 0, 22 * x))
		for i in 2: b.koni(V(0.045 * x, -0.12, 0.22 + i * 0.06), 0.016, 0.05, Color.WHITE, V(180, 0, 0))
	for i in 5: b.kure(V((i - 2) * 0.07, 0.17 + 0.03 * (2 - absi(i - 2)), -0.09), V(0.035, 0.14, 0.03), Color("7ec850") if i % 2 == 0 else ya, V(-35, 0, -(i - 2) * 20))
	parca("bas", V(0, 0.68, 0.22), b)
	for x in [-1.0, 1.0]:
		parca("ayak" + ("L" if x > 0 else "R"), V(0.11 * x, 0.34, -0.03), Kalip.new().kure(V(0, -0.04, 0), V(0.08, 0.13, 0.1), tu.darkened(0.1)).boru(V(0, -0.2, 0.02), 0.03, 0.2, ka.darkened(0.1)).kure(V(0, -0.31, 0.06), V(0.06, 0.03, 0.1), ka.darkened(0.1)))
		parca("kol" + ("L" if x > 0 else "R"), V(0.14 * x, 0.46, 0.18), Kalip.new().boru(V(0, -0.05, 0.03), 0.024, 0.14, tu, V(-30, 0, 0)).kure(V(0, -0.12, 0.07), 0.03, ka))
	var k := Kalip.new()
	for i in 6: k.kure(V(0, 0.01 * i, -0.05 - i * 0.08), 0.1 - i * 0.014, tu)
	k.kure(V(0, 0.1, -0.52), V(0.09, 0.02, 0.1), Color("7ec850"), V(20, 0, 0))
	parca("kuyruk", V(0, 0.46, -0.2), k)

func _tukuren() -> void:  # yaprak yakalı, şişkin gerdanlı kertenkele
	var tu := Color("8a5fae"); var ka := Color("d8f07a")
	parca("govde", V(0, 0.36, 0), Kalip.new().kure(V(0, 0, 0), V(0.23, 0.21, 0.29), tu).kure(V(0, 0.02, 0.16), V(0.17, 0.18, 0.14), ka).kure(V(0.1, 0.16, -0.1), 0.05, ka).kure(V(-0.08, 0.18, -0.02), 0.04, ka).kure(V(0.0, 0.17, -0.2), 0.045, ka))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.19, 0.16, 0.18), tu).kure(V(0, -0.03, 0.17), V(0.13, 0.1, 0.11), tu.lightened(0.15)).kure(V(0, -0.03, 0.275), V(0.05, 0.045, 0.02), GOZ)
	for i in 9:
		var a := PI * (i / 8.0)
		b.kure(V(cos(a) * 0.27, sin(a) * 0.27 - 0.02, -0.07), V(0.075, 0.15, 0.02), Color("5fb04a") if i % 2 == 0 else Color("ff7f9a"), V(0, 0, rad_to_deg(a) - 90))
	for x in [-1.0, 1.0]: b.kure(V(0.12 * x, 0.12, 0.08), 0.075, ka).kure(V(0.135 * x, 0.13, 0.145), V(0.03, 0.045, 0.015), GOZ)
	parca("bas", V(0, 0.66, 0.2), b)
	_dort_ayak(0.17, 0.15, 0.2, tu.darkened(0.12), 0.055)
	var k := Kalip.new()
	for i in 6: k.kure(V(0, sin(i * 0.9) * 0.07, -0.05 - i * 0.07), 0.09 - i * 0.012, tu)
	parca("kuyruk", V(0, 0.34, -0.26), k)

func _taskafa() -> void:  # kubbe kafalı tosun
	var tu := Color("c8703c"); var ka := Color("f0d49a"); var ta := Color("9aa0a8")
	parca("govde", V(0, 0.46, -0.05), Kalip.new().kure(V(0, 0, 0), V(0.25, 0.25, 0.33), tu).kure(V(0, -0.07, 0.08), V(0.19, 0.19, 0.25), ka).kutu(V(0, 0.22, -0.05), V(0.06, 0.05, 0.4), tu.darkened(0.3)))
	var b := Kalip.new().kure(V(0, -0.03, 0.05), V(0.2, 0.17, 0.2), tu).kaya(V(0, 0.13, 0.0), V(0.24, 0.17, 0.24), ta, 3).kure(V(0, -0.09, 0.19), V(0.13, 0.08, 0.1), ka)
	for x in [-1.0, 1.0]:
		b.kure(V(0.12 * x, 0.0, 0.18), V(0.05, 0.05, 0.035), Color("fff4c8")).kure(V(0.125 * x, -0.005, 0.21), 0.024, GOZ).kutu(V(0.12 * x, 0.05, 0.2), V(0.12, 0.035, 0.05), ta.darkened(0.4), V(0, 0, 20 * x)).kure(V(0.045 * x, -0.07, 0.285), 0.014, GOZ)
		for i in 3: b.koni(V(0.2 * x, 0.07 - i * 0.05, -0.08), 0.03, 0.09, ka, V(0, 0, -90 * x))
	parca("bas", V(0, 0.66, 0.3), b)
	for x in [-1.0, 1.0]: parca("ayak" + ("L" if x > 0 else "R"), V(0.14 * x, 0.32, -0.04), Kalip.new().kure(V(0, -0.04, 0), V(0.1, 0.14, 0.12), tu.darkened(0.1)).boru(V(0, -0.2, 0), 0.055, 0.2, tu.darkened(0.2)).kure(V(0, -0.29, 0.05), V(0.085, 0.04, 0.12), tu.darkened(0.3)))
	var k := Kalip.new()
	for i in 5: k.kure(V(0, -0.01 * i, -0.05 - i * 0.08), 0.12 - i * 0.02, tu)
	parca("kuyruk", V(0, 0.46, -0.33), k)

func _yosunsirt() -> void:  # sırtında orman taşıyan dev
	var tu := Color("6d7f5a"); var ka := Color("c9c08a"); var mo := Color("6fa83a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.72, 0.52, 0.95), tu).kure(V(0, -0.18, 0.1), V(0.58, 0.4, 0.8), ka).kure(V(0, 0.2, -0.05), V(0.66, 0.44, 0.84), mo)
	for i in 9: g.kaya(V(sin(i * 2.4) * 0.5, 0.42 - absf(sin(i * 2.4)) * 0.16, -0.7 + i * 0.17), V(0.17, 0.13, 0.17), Color("8d9484"), i)
	for q in [[0.1, 0.62, 0.3, 0.3, 0.4], [-0.3, 0.55, -0.1, 0.24, 0.32], [0.28, 0.56, -0.35, 0.27, 0.36], [-0.1, 0.62, -0.6, 0.2, 0.28], [-0.36, 0.5, 0.42, 0.16, 0.22]]:
		g.boru(V(q[0], q[1] + q[4] * 0.4, q[2]), q[3] * 0.28, q[4], Color("f2e8cf")).kure(V(q[0], q[1] + q[4] * 0.95, q[2]), V(q[3], q[3] * 0.55, q[3]), Color("e2574c"))
		for j in 4: g.kure(V(q[0] + cos(j * 1.6) * q[3] * 0.6, q[1] + q[4] * 0.95 + q[3] * 0.38, q[2] + sin(j * 1.6) * q[3] * 0.6), q[3] * 0.15, Color("fff2d8"))
	for i in 5:
		for j in 3: g.kure(V(0.45 * (1 if i % 2 else -1) + cos(i * 1.3 + j * 2.1) * 0.15, 0.55 + j * 0.03, -0.5 + i * 0.25 + sin(j * 2.1) * 0.15), V(0.05, 0.03, 0.17), Color("4f9a3c"), V(-25, i * 70 + j * 120, 0))
	parca("govde", V(0, 0.98, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0.12), V(0.3, 0.27, 0.36), tu).kure(V(0, -0.1, 0.42), V(0.2, 0.17, 0.2), ka).koni(V(0, 0.08, 0.62), 0.08, 0.26, Color("f4ead0"), V(60, 0, 0)).kure(V(0, 0.2, -0.02), V(0.27, 0.13, 0.27), mo)
	for x in [-1.0, 1.0]:
		b.kure(V(0.19 * x, 0.06, 0.38), V(0.055, 0.065, 0.045), Color("ffe36b")).kure(V(0.2 * x, 0.06, 0.42), 0.028, Color("8f1f14")).kutu(V(0.19 * x, 0.14, 0.4), V(0.16, 0.055, 0.08), tu.darkened(0.45), V(0, 0, 18 * x)).koni(V(0.24 * x, 0.24, 0.2), 0.07, 0.42, Color("f4ead0"), V(48, 0, -14 * x)).kure(V(0.07 * x, -0.06, 0.6), 0.025, GOZ)
	parca("bas", V(0, 0.92, 0.92), b)
	for q in [["ayakL", 0.42, 0.5], ["ayakR", -0.42, 0.5], ["ayakL2", 0.42, -0.5], ["ayakR2", -0.42, -0.5]]:
		var k := Kalip.new().boru(V(0, -0.28, 0), 0.19, 0.55, tu.darkened(0.15)).kure(V(0, -0.54, 0.03), V(0.23, 0.12, 0.25), tu.darkened(0.3))
		for i in 3: k.kure(V((i - 1) * 0.11, -0.58, 0.25), 0.05, ka)
		parca(q[0], V(q[1], 0.66, q[2]), k)
	var ku := Kalip.new()
	for i in 8: ku.kure(V(0, -0.02 * i, -0.08 - i * 0.15), 0.27 - i * 0.022, tu)
	ku.kaya(V(0, -0.12, -1.35), V(0.32, 0.26, 0.3), Color("8d9484"), 2)
	for i in 6: ku.koni(V(cos(i * 1.05) * 0.3, -0.12 + sin(i * 1.05) * 0.26, -1.35), 0.07, 0.24, Color("f4ead0"), V(0, 0, rad_to_deg(i * 1.05) - 90))
	parca("kuyruk", V(0, 0.98, -0.8), ku)

# ================= Kızıltoprak canavarları =================
func _kazgan() -> void:  # madenci köstebek
	var tu := Color("6d4a4f"); var bu := Color("ff9fa6")
	parca("govde", V(0, 0.34, 0), Kalip.new().kure(V(0, 0, 0), V(0.25, 0.3, 0.23), tu).kure(V(0, -0.04, 0.09), V(0.17, 0.22, 0.16), Color("b98f7e")))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.19, 0.2), tu).kure(V(0, -0.05, 0.17), V(0.12, 0.09, 0.13), Color("b98f7e")).kure(V(0, -0.03, 0.3), 0.055, bu)
	b.kure(V(0, 0.11, -0.01), V(0.22, 0.13, 0.21), Color("e0a53a")).boru(V(0, 0.09, 0), 0.24, 0.035, Color("b9822a")).boru(V(0, 0.17, 0.17), 0.065, 0.07, Color("8a8f9c"), V(75, 0, 0)).kure(V(0, 0.18, 0.205), 0.045, Color("fff6b0"))
	for x in [-1.0, 1.0]:
		b.kure(V(0.1 * x, 0.0, 0.17), V(0.03, 0.03, 0.02), GOZ)
		for i in 2: b.boru(V(0.17 * x, -0.05 + i * 0.03, 0.2), 0.006, 0.16, GOZ, V(0, 0, 80 + i * 16 * x))
	parca("bas", V(0, 0.68, 0.06), b)
	for x in [-1.0, 1.0]:
		var k := Kalip.new().kure(V(0, 0, 0), 0.08, tu).kure(V(0.04 * x, -0.06, 0.1), V(0.12, 0.05, 0.12), bu)
		for i in 4: k.koni(V(0.04 * x + (i - 1.5) * 0.055, -0.07, 0.24), 0.024, 0.13, Color("fff2d8"), V(95, 0, 0))
		parca("kol" + ("L" if x > 0 else "R"), V(0.24 * x, 0.42, 0.05), k)
		parca("ayak" + ("L" if x > 0 else "R"), V(0.11 * x, 0.12, 0), Kalip.new().kure(V(0, -0.05, 0.05), V(0.08, 0.05, 0.12), bu))
	var t2 := Kalip.new()
	for i in 7: t2.kaya(V(cos(i * 0.9) * 0.24, 0.05, sin(i * 0.9) * 0.24), V(0.17, 0.13, 0.17), Color("c08355") if i % 2 else Color("a86c44"), i)
	t2.kaya(V(0, 0.1, 0), V(0.26, 0.17, 0.26), Color("cf9462"), 4)
	parca("tumsek", V(0, 0, 0), t2)

func _akrep() -> void:  # kıskaçlı, kristal iğneli
	var tu := Color("c23f4c"); var ko := Color("8a2536")
	var g := Kalip.new().kure(V(0, 0, 0.05), V(0.25, 0.14, 0.24), tu)
	for i in 3: g.kure(V(0, 0.02, -0.13 - i * 0.09), V(0.21 - i * 0.04, 0.12 - i * 0.015, 0.1), ko if i % 2 == 0 else tu)
	for x in [-1.0, 1.0]:
		g.kure(V(0.09 * x, 0.1, 0.22), 0.06, Color("fff0c0")).kure(V(0.095 * x, 0.105, 0.27), 0.03, GOZ)
		for i in 3: g.boru(V(0.28 * x, -0.06, 0.1 - i * 0.13), 0.025, 0.28, ko, V(0, 0, 52 * x)).kure(V(0.17 * x, 0.02, 0.1 - i * 0.13), 0.04, ko)
	parca("govde", V(0, 0.24, 0), g)
	for x in [-1.0, 1.0]:
		parca("kol" + ("L" if x > 0 else "R"), V(0.2 * x, 0.25, 0.2), Kalip.new().boru(V(0.07 * x, 0, 0.08), 0.035, 0.22, ko, V(70, 40 * x, 0)).kure(V(0.12 * x, 0.01, 0.24), V(0.11, 0.08, 0.13), tu).koni(V(0.06 * x, 0.01, 0.4), 0.05, 0.18, tu, V(90, 0, 12 * x)).koni(V(0.18 * x, 0.01, 0.38), 0.045, 0.16, ko, V(90, 0, -12 * x)))
	var k := Kalip.new()
	for i in 7:
		var a := i * 0.42
		k.kure(V(0, sin(a) * 0.38 + i * 0.03, -0.1 - (1.0 - cos(a)) * 0.0 - sin(a * 0.9) * 0.18 + i * 0.045), 0.085 - i * 0.005, tu if i % 2 else ko)
	k.kristal(V(0, 0.52, 0.3), 0.06, 0.24, Color("ffd34d"), V(115, 0, 0))
	parca("kuyruk", V(0, 0.28, -0.28), k)

func _cakil() -> void: _tas_cocuk(1.0)
func _cakilcik() -> void: _tas_cocuk(0.58)

func _tas_cocuk(o: float) -> void:  # taşlardan oluşmuş yaratık
	var ta := Color("b9714a"); var ko := Color("8f4c33")
	var g := Kalip.new().kaya(V(0, 0, 0) * o, V(0.32, 0.33, 0.28) * o, ta, 1).kaya(V(0.13, 0.2, -0.05) * o, V(0.19, 0.16, 0.19) * o, ko, 2).kaya(V(-0.17, 0.15, -0.08) * o, V(0.16, 0.18, 0.16) * o, ta.lightened(0.12), 3)
	for x in [-0.11, 0.11]: g.kure(V(x, 0.05, 0.265) * o, V(0.06, 0.07, 0.035) * o, Color("ffe36b")).kure(V(x, 0.045, 0.3) * o, 0.028 * o, GOZ)
	g.kutu(V(0, -0.1, 0.27) * o, V(0.17, 0.035, 0.03) * o, GOZ).kutu(V(0, 0.135, 0.27) * o, V(0.3, 0.05, 0.07) * o, ko, V(12, 0, 0)).kristal(V(0.02, 0.4, 0.0) * o, 0.07 * o, 0.22 * o, Color("5fd0c0"), V(0, 0, 12)).kristal(V(-0.1, 0.36, -0.05) * o, 0.05 * o, 0.15 * o, Color("8fe8d8"), V(0, 0, 32))
	parca("govde", V(0, 0.5, 0) * o, g)
	for x in [-1.0, 1.0]:
		parca("kol" + ("L" if x > 0 else "R"), V(0.34 * x, 0.55, 0.02) * o, Kalip.new().kaya(V(0.02 * x, -0.06, 0) * o, V(0.1, 0.13, 0.1) * o, ko, 4).kaya(V(0.05 * x, -0.26, 0.05) * o, V(0.16, 0.16, 0.16) * o, ta, 5))
		parca("ayak" + ("L" if x > 0 else "R"), V(0.15 * x, 0.22, 0) * o, Kalip.new().kaya(V(0, -0.1, 0.02) * o, V(0.13, 0.14, 0.15) * o, ko, 0))

func _kum_ana() -> void:  # toprağın altındaki dev
	var tu := Color("d08a5e"); var ka := Color("f2d0a0"); var ko := Color("8f4c3f")
	var g := Kalip.new()
	for i in 6:
		var y := i * 0.33
		g.kure(V(0, y, sin(i * 0.5) * 0.12), V(0.62 - i * 0.02, 0.27, 0.6 - i * 0.02), tu if i % 2 == 0 else tu.darkened(0.13)).kure(V(0, y, sin(i * 0.5) * 0.12 + 0.16), V(0.45, 0.24, 0.47), ka)
		for x in [-1.0, 1.0]: g.koni(V(0.6 * x, y + 0.05, sin(i * 0.5) * 0.12), 0.09, 0.28, ko, V(0, 0, -68 * x))
		g.kristal(V(0, y + 0.1, sin(i * 0.5) * 0.12 - 0.55), 0.1, 0.4, Color("5fd0c0"), V(-55, 0, 0))
	parca("govde", V(0, 0.1, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.63, 0.5, 0.58), tu).kure(V(0, -0.08, 0.36), V(0.42, 0.32, 0.26), ko).kure(V(0, -0.08, 0.5), V(0.33, 0.24, 0.16), Color("3a1420"))
	for i in 12:
		var a := i * TAU / 12
		b.koni(V(cos(a) * 0.36, -0.08 + sin(a) * 0.27, 0.58), 0.05, 0.2, Color("fff4dc"), V(90 + sin(a) * 38, 0, cos(a) * 45 * -1.0) if false else V(90, 0, 0))
	for x in [-1.0, 1.0]:
		b.kure(V(0.33 * x, 0.27, 0.36), 0.115, Color("ffe36b")).kure(V(0.35 * x, 0.28, 0.455), 0.05, Color("7a1420")).kutu(V(0.33 * x, 0.4, 0.38), V(0.27, 0.08, 0.14), ko, V(0, 0, 20 * x)).kure(V(0.5 * x, 0.12, 0.25), 0.06, Color("ffe36b")).koni(V(0.42 * x, 0.5, -0.1), 0.12, 0.5, ko, V(-28, 0, -26 * x))
	parca("bas", V(0, 2.05, 0.3), b)
	var t2 := Kalip.new()
	for i in 12: t2.kaya(V(cos(i * TAU / 12) * 0.78, 0.06, sin(i * TAU / 12) * 0.78), V(0.32, 0.26, 0.32), Color("cf9462") if i % 2 else Color("a86c44"), i)
	parca("tumsek", V(0, 0, 0), t2)

# ================= Demirkale birlikleri =================
func _asker(renk: Color, tul: Color, iri := 1.0) -> void:
	var ce := Color("b9c2d4"); var ko := Color("5b6478")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.22, 0.23, 0.19) * iri, ce).kure(V(0, 0.02, 0.06), V(0.17, 0.18, 0.15) * iri, ce.lightened(0.15)).halka(V(0, -0.1, 0), 0.19 * iri, Color("7a4b35"), V(0, 0, 0), 1.2).etek(V(0, -0.18, 0), 0.24 * iri, 0.16, renk)
	g.kutu(V(0, 0.03, 0.2 * iri), V(0.09, 0.12, 0.03), renk)
	parca("govde", V(0, 0.38, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.26, 0.25, 0.25), ce).kutu(V(0, -0.01, 0.23), V(0.34, 0.075, 0.06), GOZ).boru(V(0, 0.02, 0), 0.265, 0.045, ko).kutu(V(0, -0.09, 0.235), V(0.045, 0.14, 0.05), ko)
	for x in [-1.0, 1.0]: b.kure(V(0.085 * x, -0.01, 0.262), V(0.035, 0.028, 0.015), Color("ffcf4d")).boru(V(0.26 * x, 0.0, 0), 0.06, 0.05, ko, V(0, 0, 90))
	for i in 5: b.kure(V(0, 0.26 + 0.03 * sin(i * 0.8), 0.12 - i * 0.09), V(0.045, 0.09, 0.07), tul)
	parca("bas", V(0, 0.79, 0), b)
	for s in [["L", 1.0], ["R", -1.0]]:
		parca("kol" + s[0], V(0.23 * s[1] * iri, 0.49, 0), Kalip.new().kure(V(0, 0.01, 0), V(0.1, 0.09, 0.1), ko).boru(V(0, -0.09, 0), 0.055, 0.15, ce).kure(V(0, -0.19, 0), 0.07, Color("7a4b35")))
		parca("ayak" + s[0], V(0.1 * s[1], 0.2, 0), Kalip.new().boru(V(0, -0.06, 0), 0.065, 0.17, ko).kure(V(0, -0.15, 0.03), V(0.085, 0.055, 0.12), ce.darkened(0.2)))

func _muhafiz() -> void:
	_asker(Color("a8323c"), Color("d8434a"))
	var k := Kalip.new().kutu(V(0, 0, 0.05), V(0.42, 0.56, 0.06), Color("8b96ad")).kutu(V(0, 0, 0.085), V(0.33, 0.47, 0.04), Color("a8323c")).kure(V(0, 0.02, 0.12), V(0.09, 0.09, 0.05), Color("f0c14a"))
	for x in [-0.18, 0.18]:
		for y in [-0.24, 0.24]: k.kure(V(x, y, 0.09), 0.03, Color("f0c14a"))
	parca("kalkan", V(0.1, 0.42, 0.3), k)
	parca("mizrak", V(0, -0.19, 0), Kalip.new().boru(V(0, 0, 0.18), 0.02, 0.95, Color("7a5238"), V(90, 0, 0)).koni(V(0, 0, 0.75), 0.06, 0.2, Color("dfe6f2"), V(90, 0, 0)), par.kolR)

func _nisanci() -> void:
	_asker(Color("2f6f8f"), Color("4fb0d8"), 0.92)
	par.bas.position.y = 0.76
	parca("yay", V(0, -0.2, 0), Kalip.new().kutu(V(0, 0, 0.12), V(0.07, 0.08, 0.5), Color("7a5238")).boru(V(0, 0.07, 0.02), 0.03, 0.22, Color("5b6478"), V(90, 0, 0)).kure(V(0.12, 0.02, 0.27), V(0.13, 0.025, 0.03), Color("b9c2d4"), V(0, 25, 0)).kure(V(-0.12, 0.02, 0.27), V(0.13, 0.025, 0.03), Color("b9c2d4"), V(0, -25, 0)).koni(V(0, 0.05, 0.42), 0.03, 0.12, Color("ff6b5a"), V(90, 0, 0)), par.kolR)

func _topcu() -> void:
	_asker(Color("6a7a35"), Color("c9a83a"), 1.2)
	parca("top", V(0, 0.62, -0.2), Kalip.new().boru(V(0, 0.08, 0.05), 0.15, 0.5, Color("4a5162"), V(35, 0, 0)).halka(V(0, 0.29, 0.2), 0.155, Color("f0c14a"), V(35, 0, 0), 1.2).boru(V(0, 0.285, 0.195), 0.11, 0.04, GOZ, V(35, 0, 0)).halka(V(0, -0.05, -0.04), 0.155, Color("2f3544"), V(35, 0, 0), 1.2))
	parca("gulle", V(0, -0.24, 0.02), Kalip.new().kure(V(0, 0, 0.04), 0.12, Color("2f3544")).boru(V(0, 0.12, 0.04), 0.03, 0.05, Color("f0c14a")), par.kolR)

func _civata() -> void:  # buharlı zırhın içindeki komutan
	var ce := Color("a9b3c8"); var ko := Color("4f586d"); var al := Color("f0c14a"); var ki := Color("9c2f3a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.62, 0.58, 0.5), ce).kure(V(0, 0.05, 0.14), V(0.48, 0.45, 0.42), ce.lightened(0.12)).halka(V(0, -0.3, 0), 0.5, ko, V(0, 0, 0), 1.6).boru(V(0, -0.45, 0), 0.4, 0.28, ko)
	g.boru(V(0, 0.02, 0.52), 0.2, 0.1, al, V(90, 0, 0)).boru(V(0, 0.02, 0.56), 0.145, 0.06, Color("ff8a3b"), V(90, 0, 0))
	for i in 6: g.kure(V(cos(i * 1.047) * 0.19, 0.02 + sin(i * 1.047) * 0.19, 0.58), 0.032, ko)
	for x in [-1.0, 1.0]:
		g.boru(V(0.26 * x, 0.55, -0.35), 0.1, 0.62, ko, V(-10, 0, 0)).halka(V(0.26 * x, 0.84, -0.4), 0.11, al, V(-10, 0, 0), 1.0)
		g.kutu(V(0.33 * x, -0.42, 0.24), V(0.26, 0.36, 0.1), ki)
		for i in 3: g.kure(V(0.38 * x, 0.25 - i * 0.18, 0.42), 0.035, al)
	parca("govde", V(0, 1.12, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.31, 0.3, 0.3), ce).kutu(V(0, 0.0, 0.27), V(0.42, 0.1, 0.09), GOZ).boru(V(0, 0.05, 0), 0.325, 0.06, ko).kure(V(0, -0.15, 0.24), V(0.2, 0.07, 0.09), Color("f3efe6")).kure(V(0.15, -0.13, 0.25), V(0.12, 0.045, 0.05), Color("f3efe6"), V(0, 0, 25)).kure(V(-0.15, -0.13, 0.25), V(0.12, 0.045, 0.05), Color("f3efe6"), V(0, 0, -25))
	for x in [-1.0, 1.0]: b.kure(V(0.11 * x, 0, 0.315), V(0.045, 0.032, 0.02), Color("ff5a3b"))
	b.boru(V(0, 0.34, 0), 0.05, 0.12, al).kutu(V(0, 0.46, 0), V(0.34, 0.09, 0.09), al, V(0, 45, 0)).kutu(V(0, 0.46, 0), V(0.34, 0.09, 0.09), al, V(0, -45, 0)).kure(V(0, 0.52, 0), 0.07, ki)
	parca("bas", V(0, 1.84, 0.08), b)
	for s in [["L", 1.0], ["R", -1.0]]:
		parca("kol" + s[0], V(0.66 * s[1], 1.36, 0), Kalip.new().kure(V(0, 0.02, 0), V(0.25, 0.23, 0.25), ki).halka(V(0, -0.02, 0), 0.23, al, V(0, 0, 0), 0.6).boru(V(0, -0.27, 0), 0.11, 0.4, ko).kure(V(0, -0.5, 0), 0.18, ce))
		parca("ayak" + s[0], V(0.27 * s[1], 0.66, 0), Kalip.new().boru(V(0, -0.2, 0), 0.13, 0.45, ko).kure(V(0, -0.18, 0.06), V(0.16, 0.13, 0.15), ce).kutu(V(0, -0.52, 0.07), V(0.32, 0.22, 0.5), ce.darkened(0.12)))
	var k := Kalip.new().boru(V(0, 0, 0), 0.05, 0.4, Color("7a4b35"), V(90, 0, 0)).kutu(V(0, 0, 0.24), V(0.42, 0.1, 0.1), al).kutu(V(0, 0, 0.95), V(0.07, 0.26, 1.35), Color("dfe6f2")).koni(V(0, 0, 1.72), 0.13, 0.26, Color("dfe6f2"), V(90, 0, 0))
	for i in 5: k.kutu(V(0, -0.15, 0.5 + i * 0.24), V(0.06, 0.09, 0.1), ko, V(45, 0, 0))
	parca("kilic", V(0, -0.5, 0), k, par.kolR)
	par.kilic.rotation.x = PI / 2

# ================= evcil hayvanlar =================
func _comar() -> void:
	var tu := Color("e6c08a"); var kr := Color("4a3a34")
	parca("govde", V(0, 0.27, 0), Kalip.new().kure(V(0, 0, 0), V(0.16, 0.15, 0.25), tu).kure(V(0, 0.02, 0.15), V(0.15, 0.15, 0.13), Color("f7ead0")))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.19, 0.17, 0.18), tu).kure(V(0, -0.05, 0.15), V(0.11, 0.09, 0.11), kr).kure(V(0, -0.01, 0.26), 0.035, GOZ)
	for x in [-1.0, 1.0]: b.kure(V(0.08 * x, 0.04, 0.155), V(0.028, 0.035, 0.02), GOZ).kure(V(0.17 * x, 0.03, -0.01), V(0.06, 0.12, 0.08), kr, V(0, 0, 25 * x))
	b.halka(V(0, -0.16, -0.05), 0.12, Color("b8324a"), V(20, 0, 0), 1.3)
	for i in 7: b.koni(V(cos(i * 0.9) * 0.155, -0.16, -0.05 + sin(i * 0.9) * 0.155), 0.025, 0.07, Color("d6dbe6"), V(0, -rad_to_deg(i * 0.9), -90))
	b.kure(V(0.03, -0.13, 0.22), V(0.03, 0.045, 0.015), Color("ff7a8a"))
	parca("bas", V(0, 0.46, 0.24), b)
	_dort_ayak(0.09, 0.14, 0.18, tu, 0.045)
	var k := Kalip.new()
	for i in 6: k.kure(V(0, sin(i * 0.8) * 0.09 + i * 0.012, -0.03 - i * 0.02 + cos(i * 0.8) * 0.05), 0.05 - i * 0.003, tu)
	parca("kuyruk", V(0, 0.38, -0.23), k)

func _dort_ayak(x: float, z: float, y: float, renk: Color, yc: float) -> void:
	for q in [["ayakL", 1, 1], ["ayakR", -1, 1], ["ayakL2", 1, -1], ["ayakR2", -1, -1]]:
		parca(q[0], V(x * q[1], y, z * q[2]), Kalip.new().boru(V(0, -y * 0.45, 0), yc, y * 0.8, renk).kure(V(0, -y + 0.035, 0.02), V(yc * 1.2, 0.04, yc * 1.5), renk.darkened(0.15)))

func _topuz() -> void:  # kuyruğu topuzlu yavru dinozor
	var ye := Color("4fb8a0"); var pl := Color("f0a04a")
	var g := Kalip.new().kure(V(0, 0, 0), V(0.25, 0.17, 0.31), ye).kure(V(0, 0.06, -0.01), V(0.23, 0.15, 0.28), Color("2f8f86"))
	for i in 4:
		for j in 3: g.kristal(V(-0.13 + j * 0.13, 0.19 - absf(j - 1.0) * 0.05, 0.18 - i * 0.12), 0.05, 0.13, pl, V(-8, 20 * i, (1 - j) * 28))
	for x in [-1.0, 1.0]:
		for i in 3: g.koni(V(0.25 * x, 0.0, 0.14 - i * 0.14), 0.04, 0.13, Color("fff0c8"), V(0, 0, -100 * x))
	parca("govde", V(0, 0.27, 0), g)
	var b := Kalip.new().kure(V(0, 0, 0), V(0.16, 0.14, 0.18), ye).kure(V(0, -0.04, 0.13), V(0.11, 0.08, 0.08), ye.lightened(0.25))
	for x in [-1.0, 1.0]: b.kure(V(0.09 * x, 0.04, 0.12), V(0.035, 0.045, 0.025), GOZ).kure(V(0.1 * x, 0.055, 0.14), 0.013, Color.WHITE).koni(V(0.12 * x, 0.11, -0.05), 0.04, 0.12, pl, V(-20, 0, -30 * x))
	parca("bas", V(0, 0.33, 0.34), b)
	_dort_ayak(0.15, 0.16, 0.16, ye.darkened(0.1), 0.06)
	var k := Kalip.new()
	for i in 4: k.kure(V(0, i * 0.015, -0.06 - i * 0.08), 0.075 - i * 0.01, ye)
	k.kure(V(0, 0.06, -0.42), V(0.14, 0.11, 0.11), pl)
	for x in [-1.0, 1.0]: k.koni(V(0.15 * x, 0.06, -0.42), 0.045, 0.1, Color("fff0c8"), V(0, 0, -90 * x))
	parca("kuyruk", V(0, 0.27, -0.26), k)

func _kul() -> void:  # yavru ejderha
	var kr := Color("ef6f4d"); var ka := Color("ffe2ae")
	parca("govde", V(0, 0.62, 0), Kalip.new().kure(V(0, 0, 0), V(0.18, 0.21, 0.18), kr).kure(V(0, -0.03, 0.07), V(0.13, 0.17, 0.13), ka).kure(V(0.09, -0.19, 0.05), V(0.06, 0.06, 0.09), kr).kure(V(-0.09, -0.19, 0.05), V(0.06, 0.06, 0.09), kr))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.21, 0.18, 0.2), kr).kure(V(0, -0.06, 0.16), V(0.13, 0.09, 0.1), kr.lightened(0.18))
	for x in [-1.0, 1.0]:
		b.kure(V(0.1 * x, 0.03, 0.165), V(0.045, 0.06, 0.03), Color("fff8dc")).kure(V(0.1 * x, 0.03, 0.193), V(0.02, 0.045, 0.012), GOZ).kure(V(0.04 * x, -0.03, 0.255), 0.014, GOZ)
		b.koni(V(0.11 * x, 0.2, -0.05), 0.04, 0.16, ka, V(-25, 0, -18 * x)).kure(V(0.21 * x, 0.02, -0.03), V(0.07, 0.035, 0.09), Color("ffb04a"), V(0, 0, 30 * x))
	parca("bas", V(0, 0.92, 0.05), b)
	for x in [-1.0, 1.0]:
		var k := Kalip.new().boru(V(0.16 * x, 0.06, 0), 0.02, 0.34, kr.darkened(0.2), V(0, 0, -72 * x))
		for i in 3: k.kure(V((0.1 + i * 0.09) * x, -0.03 + i * 0.015, -0.02), V(0.075, 0.12 - i * 0.02, 0.015), Color("ffb04a"))
		parca("kanat" + ("L" if x > 0 else "R"), V(0.12 * x, 0.7, -0.1), k)
	var k := Kalip.new()
	for i in 5: k.kure(V(0, -0.02 * i + i * i * 0.012, -0.05 - i * 0.07), 0.07 - i * 0.01, kr)
	k.koni(V(0, 0.14, -0.4), 0.06, 0.16, Color("ffd24a")).koni(V(0, 0.12, -0.4), 0.075, 0.1, Color("ff8a2b"))
	parca("kuyruk", V(0, 0.5, -0.13), k)

func _isil() -> void:  # fener böceği
	parca("govde", V(0, 0.75, 0), Kalip.new().kure(V(0, 0, 0.02), V(0.13, 0.13, 0.13), Color("6a4b8f")).kure(V(0, -0.1, -0.15), V(0.16, 0.17, 0.19), Color("fff07a")).halka(V(0, -0.1, -0.15), 0.155, Color("ffc93c"), V(35, 0, 0), 0.6))
	var b := Kalip.new().kure(V(0, 0, 0), V(0.18, 0.165, 0.17), Color("8a66b8"))
	for x in [-1.0, 1.0]:
		b.kure(V(0.08 * x, 0.01, 0.135), V(0.055, 0.07, 0.035), GOZ).kure(V(0.095 * x, 0.04, 0.165), 0.018, Color.WHITE).boru(V(0.07 * x, 0.2, 0.03), 0.012, 0.16, GOZ, V(10, 0, -20 * x)).kure(V(0.1 * x, 0.29, 0.045), 0.04, Color("fff07a")).kure(V(0.13 * x, -0.06, 0.11), V(0.035, 0.02, 0.02), Color("ff9ac0"))
	parca("bas", V(0, 0.93, 0.12), b)
	for x in [-1.0, 1.0]: parca("kanat" + ("L" if x > 0 else "R"), V(0.06 * x, 0.86, -0.05), Kalip.new().kure(V(0.17 * x, 0.04, -0.04), V(0.17, 0.02, 0.09), Color("d9f4ff"), V(0, 15 * x, 15 * x)))

# ================= animasyon =================
func yuru_anim(faz: float, yuru: float) -> void:
	var s := sin(faz)
	for a in ["ayakL", "ayakR2"]:
		if par.has(a): par[a].rotation.x = s * 0.75 * yuru
	for a in ["ayakR", "ayakL2"]:
		if par.has(a): par[a].rotation.x = -s * 0.75 * yuru
	if par.has("kuyruk"):
		par.kuyruk.rotation.y = sin(faz * 0.9) * 0.4
	if par.has("donen"):
		if tur == "zuhre": par.donen.rotation = Vector3(0.12, faz * 0.35, 0.1)
		else: par.donen.rotation.z = faz * 0.3
	if par.has("atki"):
		par.atki.rotation = Vector3(-0.25 + 0.45 * yuru + sin(faz * 1.3) * 0.12, sin(faz * 0.7) * 0.25, 0)

func kanat_anim(t: float, hiz := 14.0) -> void:
	if par.has("kanatL"):
		var a := sin(t * hiz) * 0.6
		par.kanatL.rotation.z = a + 0.15
		par.kanatR.rotation.z = -a - 0.15

## d: faz, yuru, saldiri (-1 boşta), kombo, siper
func kahraman_anim(d: Dictionary) -> void:
	var faz: float = d.get("faz", 0.0)
	var y: float = d.get("yuru", 0.0)
	var sal: float = d.get("saldiri", -1.0)
	var kombo: int = d.get("kombo", 0)
	yuru_anim(faz, y)
	var zip := absf(sin(faz)) * 0.07 * y + sin(faz * 0.5) * 0.012 * (1.0 - y)
	var b0: float = _depo[anahtar][1][1].y
	par.govde.position.y = 0.36 + zip
	par.bas.position.y = b0 + zip * 1.2
	par.bas.rotation.x = -0.2 + sin(faz * 0.5) * 0.03
	par.govde.rotation = Vector3(0.12 * y, 0, sin(faz) * 0.05 * y)
	par.kolL.rotation = Vector3(sin(faz) * 0.6 * y, 0, 0.18)
	par.kolR.rotation = Vector3(-sin(faz) * 0.6 * y, 0, -0.18)
	if not par.has("silah"):
		return
	var sl: MeshInstance3D = par.silah
	var e := 1.0 - pow(1.0 - maxf(sal, 0.0), 3.0)
	match tip:
		"cekic", "yatagan":
			par.kolR.rotation = Vector3(-0.75 + sin(faz * 0.5) * 0.05, 0, -0.5)
			sl.rotation = Vector3(-1.15 if tip == "cekic" else 0.35, 0, -0.35)
			if sal >= 0.0:
				if kombo == 2:
					par.kolR.rotation = Vector3(lerpf(-3.3, -0.9, e), 0, 0)
					sl.rotation.x = lerpf(0.6, PI / 2, e)
				else:
					var a := lerpf(-1.9, 1.5, e) * (-1.0 if kombo == 1 else 1.0)
					par.kolR.rotation = Vector3(-PI / 2, a, 0)
					par.kolR.rotation_order = EULER_ORDER_YXZ
					sl.rotation = Vector3(PI / 2, 0, PI / 2)
					par.govde.rotation.y = a * 0.35
				par.kolL.rotation.x = -0.7
		"kapak":
			var it := sin(PI * minf(1.0, sal * 1.15)) if sal >= 0.0 else 0.0
			par.kolL.rotation = Vector3(-1.35, -0.55 + it * 0.3, 0)
			par.kolL.rotation_order = EULER_ORDER_YXZ
			sl.position.y = -0.2 - it * (0.4 if kombo == 2 else 0.25)
			sl.scale = Vector3.ONE * (1.45 if d.get("siper", false) else 1.05)
		"yay":
			par.kolL.rotation = Vector3(-PI / 2 if sal >= 0.0 else -1.1, -0.15, 0)
			sl.rotation = Vector3(PI / 2 if sal >= 0.0 else 1.1, 0, 0)
			if sal >= 0.0:
				par.kolR.rotation = Vector3(-PI / 2 + 0.5 * sal, 0.4, 0)
		"boru", "tabanca", "zemberek", "usturlap", "simit":
			var ger := (1.0 - sal) * 0.35 if sal >= 0.3 else 0.0
			if tip == "simit":
				par.kolR.rotation = Vector3(-0.8 if sal < 0.0 else lerpf(-2.6, -0.9, e), 0, -0.1)
				sl.visible = sal < 0.0 or sal < 0.35 or sal > 0.85
			elif tip == "zemberek":
				par.kolR.rotation = Vector3(-PI / 2 + (ger if kombo % 2 == 0 else 0.0), 0.12, 0)
				par.kolL.rotation = Vector3(-PI / 2 + (ger if kombo % 2 == 1 else 0.0), -0.12, 0)
			else:
				par.kolR.rotation = Vector3(-PI / 2 - ger, 0.1, 0)
				if tip == "boru": par.kolL.rotation = Vector3(-PI / 2, 0.75, 0)
		"ney":
			par.kolR.rotation = Vector3(-1.75, 0.75, 0)
			par.kolL.rotation = Vector3(-1.75, -0.75, 0)
			sl.rotation = Vector3(PI / 2 + 0.15, 0, 0)
			sl.position = V(0, -0.1, 0.06)
