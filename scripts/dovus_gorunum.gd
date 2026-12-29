class_name DovusGorunum
extends RefCounted
## Dövüşün 3B görüntüsü: boss duruşları, yerdeki saldırı uyarıları, vuruş parlaması, dağılan gövdeler, evre ışığı.
## Kurallar boss.gd ve vurus.gd içinde; burası yalnızca z'deki düz verileri çizer.

const S := 1.0 / 64.0
const UYARI := Color(1.0, 0.25, 0.2)
## Evre ışıkları: [güneş rengi, ortam rengi, güneş şiddeti çarpanı]
const ISIK := {
	"koca_boynuz": [[Color("9fc4ff"), Color("86a8e8"), 0.95], [Color("c9b8ff"), Color("8a7fd8"), 0.8]],
	"yosunsirt": [[Color("f4e6a0"), Color("a4bca0"), 0.88], [Color("d4e08a"), Color("8a9ec0"), 0.76]],
	"kum_ana": [[Color("ffdcc0"), Color("b8a4c0"), 0.9], [Color("f0b8d0"), Color("9088c0"), 0.8]],
	"civata": [[Color("ffd8c0"), Color("b098b8"), 0.95], [Color("ffb098"), Color("9880b0"), 0.85]],
}
var g  # gorunum.gd
var _gunes: DirectionalLight3D
var _ort: Environment
var _tint := 0.0
var _hedef: Array = []

func _init(gor) -> void:
	g = gor

# ---------- evre ışığı ----------
func guncelle(dt: float) -> void:
	if _gunes == null:
		for n in g.get_children():
			if n is DirectionalLight3D: _gunes = n
			elif n is WorldEnvironment: _ort = n.environment
	var h: Array = []
	for d in g.z.dusmanlar:
		if ISIK.has(d.tur) and d.esik > 0:
			h = ISIK[d.tur][d.esik - 1]
	if not h.is_empty():
		_hedef = h
	_tint = move_toward(_tint, 0.0 if h.is_empty() else 1.0, dt * 0.8)
	if _hedef.is_empty() or _gunes == null:
		return
	_gunes.light_color = (g.tema.gunes as Color).lerp(_hedef[0], _tint)
	_gunes.light_energy = g.tema.gunes_e * lerpf(1.0, _hedef[2], _tint)
	_ort.ambient_light_color = (g.tema.ort as Color).lerp(_hedef[1], _tint)
	if _tint <= 0.0:
		_hedef = []

# ---------- vuruş tepkisi ve saldırı hazırlığı ----------
## _dusman sonunda çağrılır: vuruş yönüne devrilme, hazırlanırken çömelip titreme.
func canavar(d, f: Figur, dt: float) -> void:
	if Boss.benim(d):
		_boss(d, f, dt)
	elif d.durum == "hazir":
		var h := clampf(d.td / 0.45, 0.0, 1.0)
		f.scale *= Vector3(1.0 + 0.09 * h, 1.0 - 0.13 * h, 1.0 + 0.09 * h)
		f.position.x += sin(d.t * 70.0) * 0.018 * h
	if d.sars > 0.0:
		var y: Vector2 = d.sars_yon.rotated(f.rotation.y)  # figürün kendi yönüne göre
		var a: float = d.sars * d.sars * (0.1 if d.boss else 0.42)
		f.rotation.x += y.y * a
		f.rotation.z -= y.x * a
		f.position += Vector3(d.sars_yon.x, 0, d.sars_yon.y) * d.sars * (0.03 if d.boss else 0.1)

func _boss(d, f: Figur, dt: float) -> void:
	var td: float = d.td
	var y := func(ad: String, r: Vector3, k := 0.25):
		if f.par.has(ad): f.par[ad].rotation = f.par[ad].rotation.lerp(r, k)
	var nefes := sin(d.t * 5.0)
	if d.durum == "evre":  # büzülür, sonra şaha kalkıp kükrer
		var b := clampf(td / 0.6, 0.0, 1.0)
		var k := clampf((td - 0.65) / 0.15, 0.0, 1.0) * clampf((2.0 - td) / 0.4, 0.0, 1.0)
		f.scale = Vector3(1.0 + 0.1 * b * (1.0 - k), 1.0 - 0.14 * b * (1.0 - k) + 0.1 * k, 1.0 + 0.1 * b * (1.0 - k))
		f.position.x += sin(d.t * 80.0) * 0.03 * (b * (1.0 - k) + k * 0.6)
		y.call("bas", Vector3(0.5 * b * (1.0 - k) - 0.7 * k, 0, 0), 0.4)
		if d.tur == "civata":
			f.par.kolR.rotation = f.par.kolR.rotation.lerp(Vector3(-2.9 * k - 0.4, 0, -0.2), 0.3)
			f.par.kolL.rotation = Vector3(-2.6 * k, 0, 0.3)
	match d.tur:
		"koca_boynuz":
			if d.durum == "yar":
				var h := clampf(td / 0.6, 0.0, 1.0)
				var v := clampf((td - 0.78) / 0.14, 0.0, 1.0)
				f.rotation.x = -0.42 * h * (1.0 - v) + 0.2 * v
				y.call("bas", Vector3(-0.5 * h * (1.0 - v) + 0.95 * v, 0, 0), 0.4)
			elif d.durum == "saplandi":
				f.rotation.x = 0.2 * clampf((1.9 - td) / 0.3, 0.0, 1.0)
				y.call("bas", Vector3(0.95, 0, sin(d.t * 14.0) * 0.12), 0.4)
			elif d.durum == "cig":
				f.rotation.x = -0.3 * clampf(td / 0.35, 0.0, 1.0) * clampf((5.0 - td), 0.0, 1.0)
				y.call("bas", Vector3(-0.55 + 0.08 * sin(d.t * 22.0), 0, 0))
			elif d.durum == "yorgun":
				y.call("bas", Vector3(0.5 + 0.06 * nefes, 0, 0))
		"yosunsirt":
			if d.durum == "kok":
				var t := fmod(td, 0.54) / 0.54
				f.rotation.x = -0.2 * sin(PI * t)
				for ad in ["ayakL", "ayakR"]: f.par[ad].rotation.x = -0.9 * sin(PI * t)
				y.call("bas", Vector3(0.3, 0, 0))
			elif d.durum == "nefes_al":
				f.par.govde.scale = Vector3.ONE * (1.0 + 0.12 * clampf(td / 1.0, 0.0, 1.0))
				y.call("bas", Vector3(-0.55, 0, sin(d.t * 26.0) * 0.05))
			elif d.durum == "nefes":
				f.par.govde.scale = Vector3.ONE * (1.12 - 0.12 * clampf(td / 2.6, 0.0, 1.0))
				y.call("bas", Vector3(0.28 + sin(d.t * 30.0) * 0.04, 0, 0), 0.4)
			elif d.durum == "yorgun":
				y.call("bas", Vector3(0.55 + 0.08 * nefes, 0, 0.1 * nefes))
		"kum_ana":
			var dis: bool = d.durum in ["girdap", "yorgun", "evre"]
			if dis:
				f.par.govde.visible = true
				f.par.bas.visible = true
				var sal := sin(d.t * (7.0 if d.durum == "girdap" else 2.1))
				var egik := 0.0
				if d.durum == "yorgun": egik = 0.8 * clampf(td / 0.4, 0.0, 1.0)
				f.par.govde.position.y = 0.1 - 0.35 * egik
				f.par.bas.position = Vector3(sal * 0.16, 2.05 - 0.75 * egik, 0.3 + 0.75 * egik)
				f.par.govde.rotation = Vector3(0.05 + 0.25 * egik, 0, -sal * 0.07)
				f.par.bas.rotation = Vector3(0.25 + 0.75 * egik + (-0.5 if d.durum == "evre" else 0.0), 0, sal * 0.1)
				f.par.tumsek.position.y = -0.05
				if d.durum == "girdap": f.par.tumsek.rotation.y = d.t * 6.0
			elif d.durum == "dikis":
				f.par.tumsek.position.y = 0.12
				f.par.tumsek.scale = Vector3.ONE * 1.15
			if d.durum != "dikis": f.par.tumsek.scale = Vector3.ONE
		"civata":
			match d.durum:
				"hat":
					y.call("kolR", Vector3(-2.7, 0, -0.1), 0.3)
					y.call("bas", Vector3(-0.15, 0, 0))
				"kazan":
					f.position.x += sin(d.t * 75.0) * 0.025
					f.par.kolL.rotation = Vector3(-0.3, 0, 0.75)
					y.call("kolR", Vector3(-0.5, 0, -0.75), 0.3)
					f.par.govde.scale = Vector3.ONE * (1.0 + 0.07 * clampf(td / 1.2, 0.0, 1.0) + 0.02 * sin(d.t * 40.0))
				"yorgun":
					f.par.govde.rotation.x = lerpf(f.par.govde.rotation.x, 0.28, 0.2)
					f.par.bas.rotation = Vector3(0.4 + 0.05 * nefes, 0, 0)
					f.par.kolL.rotation = Vector3(0.25, 0, 0.1)
			if d.durum != "yorgun": f.par.govde.rotation.x = lerpf(f.par.govde.rotation.x, 0.0, 0.2)
			if d.durum != "kazan": f.par.govde.scale = Vector3.ONE
	_zirh(d, f)
	if d.esik > 0 and randf() < 0.1 * d.esik and not d.durum in ["gomulu", "dikis"] and dt > 0.0:  # evre buharı
		g.z._parca(d.poz + Vector2(randf_range(-30, 30), 0), 1, Color(Boss.EVRE[d.tur].zirh, 0.7), 40, 7, -240)

## Zırh: gövdenin çevresinde dönen plakalar. Kırıldıkça eksilir.
func _zirh(d, f: Figur) -> void:
	if not f.has_meta("zirh"):
		if d.zirh <= 0.0:
			return
		var h := Node3D.new()
		f.add_child(h)
		for i in 10:
			var p := MeshInstance3D.new()
			p.mesh = _kalip("plaka_" + d.tur)
			p.material_override = Kalip.malzeme()
			h.add_child(p)
		f.set_meta("zirh", h)
	var h: Node3D = f.get_meta("zirh")
	h.visible = d.zirh > 0.0 and not d.durum in g.z.GIZLI or d.durum == "evre"
	if not h.visible:
		return
	h.rotation.y = d.t * 0.8 - f.rotation.y
	var n := ceili(10.0 * d.zirh / maxf(1.0, d.zirh_tam))
	for i in 10:
		var p := h.get_child(i) as Node3D
		p.visible = i < n
		var a := i * TAU / 10.0
		p.position = Vector3(cos(a) * 1.12, 0.75 + 0.45 * (i % 2) + 0.05 * sin(d.t * 3.0 + i), sin(a) * 1.12)
		p.rotation.y = -a + PI / 2
		p.scale = Vector3.ONE * (1.0 + 0.25 * d.parla)

# ---------- yerdeki tehlikeler ----------
## Çizdiyse true döner; gorunum.gd kendi etkilerine geçmeden önce sorar.
func etki(e: Dictionary) -> bool:
	match e.tur:
		"tehlike": _tehlike(e)
		"nefes": _nefes(e)
		"girdap": _girdap(e)
		"carpma": _carpma(e)
		"enkaz": _enkaz(e)
		_: return false
	return true

func _tehlike(e: Dictionary) -> void:
	if e.t < 0.0:
		return
	var n: Node3D = g._dugum(e, func():
		var h := Node3D.new()
		h.add_child(_sekil(e, Color(UYARI, 0.15)))
		h.add_child(_sekil(e, Color(1.0, 0.36, 0.16, 0.34)))
		h.add_child(_cerceve(e))
		if e.model != "":
			var b := _patlak(e)
			b.visible = false
			h.add_child(b)
		return h)
	n.position = g.yer(e.poz, 0.04)
	n.rotation.y = g._yon(Vector2.from_angle(e.aci))
	var q := clampf(e.t / e.vakit, 0.0, 1.0)
	var uyari: bool = e.t < e.vakit
	for i in 3:
		n.get_child(i).visible = uyari
	if uyari:
		var dolu := n.get_child(1) as MeshInstance3D
		var hizli := 0.12 * sin(e.t * 26.0) if q > 0.7 else 0.0  # vurmadan önce hızla yanıp söner
		dolu.material_override.albedo_color.a = 0.3 + 0.12 * q + hizli
		match e.bicim:
			"serit": dolu.scale = Vector3(e.gen * S * q + 0.001, 1, e.uz * S)
			"halka": dolu.scale = Vector3.ONE
			"dilim": dolu.scale = Vector3(e.r * S * q + 0.001, 1, e.r * S * q + 0.001)
			_: dolu.scale = Vector3(e.r * S * q + 0.001, 1, e.r * S * q + 0.001)
		dolu.position.y = 0.012
	elif n.get_child_count() > 3:
		_patlak_oynat(e, n.get_child(3), clampf((e.t - e.vakit) / e.kal, 0.0, 1.0))
	if uyari and e.model == "cig" and n.get_child_count() > 3 and q > 0.55:  # kar kütlesi vurmadan önce görünür
		_patlak_oynat(e, n.get_child(3), -(1.0 - q) / 0.45)

func _sekil(e: Dictionary, r: Color) -> MeshInstance3D:
	var n: MeshInstance3D
	match e.bicim:
		"serit":
			n = g._yassi("serit", r)
			n.scale = Vector3(e.gen * S, 1, e.uz * S)
			n.position.z = e.uz * S * 0.5
		"halka": n = _ozel("simit_%d_%d" % [int(e.r0), int(e.r)], r, func(): return _simit(e.r0 * S, e.r * S, PI))
		"dilim":
			n = _ozel("yelpaze_%d" % int(e.gen * 100), r, func(): return _simit(0.0, 1.0, e.gen))
			n.scale = Vector3(e.r * S, 1, e.r * S)
		_:
			n = g._yassi("disk", r)
			n.scale = Vector3(e.r * S, 1, e.r * S)
	return n

func _cerceve(e: Dictionary) -> Node3D:
	var h := Node3D.new()
	var r := Color(1.0, 0.45, 0.3, 0.9)
	if e.bicim == "serit":
		for x in [-1.0, 1.0]:
			var n: MeshInstance3D = g._yassi("serit", r)
			n.scale = Vector3(0.05, 1, e.uz * S)
			n.position = Vector3(x * e.gen * S * 0.5, 0.01, e.uz * S * 0.5)
			h.add_child(n)
	elif e.bicim == "dilim":
		for x in [-1.0, 1.0]:
			var n: MeshInstance3D = g._yassi("serit", r)
			n.scale = Vector3(0.05, 1, e.r * S)
			n.position = Vector3(sin(e.gen * x), 0, cos(e.gen * x)) * e.r * S * 0.5
			n.rotation.y = e.gen * x
			h.add_child(n)
	else:
		for q in ([e.r, e.r0] if e.bicim == "halka" else [e.r]):
			var n: MeshInstance3D = g._yassi("halka", Color(0.75, 1.0, 0.8, 0.95) if q == e.r0 and e.bicim == "halka" else r)  # güvenli iç çember açık renk
			n.scale = Vector3(q * S, q * S * 0.25, q * S)
			h.add_child(n)
	return h

func _ozel(ad: String, r: Color, kur: Callable) -> MeshInstance3D:
	if not g._mesh.has("y_" + ad):
		g._mesh["y_" + ad] = kur.call()
	return g._yassi(ad, r)

func _simit(r0: float, r1: float, yarim: float) -> ArrayMesh:
	var k := Kalip.new()
	var n := maxi(10, int(44 * yarim / PI))
	for i in n:
		var a := lerpf(-yarim, yarim, float(i) / n)
		var b := lerpf(-yarim, yarim, float(i + 1) / n)
		var va := Vector3(sin(a), 0, cos(a))
		var vb := Vector3(sin(b), 0, cos(b))
		k.dortgen(va * r1, vb * r1, vb * r0, va * r0, Vector3.UP, Color.WHITE)
	return k.bitir()

func _kalip(ad: String) -> ArrayMesh:
	if not g._mesh.has(ad):
		var k := Kalip.new()
		match ad:
			"p_buz": k.kristal(Vector3(0, 0.42, 0), 0.17, 1.05, Color("a8e4ff"), Vector3(6, 0, 5)).kristal(Vector3(0.17, 0.2, 0.05), 0.11, 0.55, Color("dff6ff"), Vector3(8, 30, -26)).kristal(Vector3(-0.16, 0.18, -0.04), 0.11, 0.5, Color("7fcdf2"), Vector3(-6, 10, 28))
			"p_cig":
				k.kaya(Vector3.ZERO, Vector3(0.42, 0.36, 0.42), Color("f4f9ff"), 1).kaya(Vector3(0.34, -0.06, 0.1), Vector3(0.24, 0.22, 0.24), Color("d5e6f8"), 3).kaya(Vector3(-0.3, -0.08, -0.12), Vector3(0.26, 0.2, 0.24), Color("e6f1fc"), 4)
			"p_kok":  # içe kıvrılan kök dişleri
				for i in 6:
					var a := i * TAU / 6.0
					var y := Vector3(cos(a), 0, sin(a))
					var boy := 0.62 + 0.24 * (i % 2)
					k.boru(y * 0.36 + Vector3(0, boy * 0.42, 0), 0.075, boy, Color("7a5436") if i % 2 else Color("946a44"), Vector3(sin(a) * -16, 0, cos(a) * 16))
					k.koni(y * 0.2 + Vector3(0, boy * 1.08, 0), 0.075, 0.42, Color("5f4029"), Vector3(sin(a) * -38, 0, cos(a) * 38))
				k.koni(Vector3(0, 0.55, 0), 0.13, 1.2, Color("86603c")).kure(Vector3(0, 0.03, 0), Vector3(0.52, 0.1, 0.52), Color("5a4230")).kure(Vector3(0.2, 0.62, 0.3), Vector3(0.13, 0.03, 0.08), Color("7fbf4a"), Vector3(0, 40, 20))
			"p_kum": k.kaya(Vector3(0, 0.12, 0), Vector3(0.34, 0.4, 0.34), Color("d9a066"), 2).kaya(Vector3(0.28, 0.06, 0.12), Vector3(0.2, 0.24, 0.2), Color("b87c4c"), 5).koni(Vector3(-0.2, 0.3, 0), 0.12, 0.6, Color("e8bd84"), Vector3(0, 0, 14))
			"p_gulle": k.kure(Vector3.ZERO, 0.17, Color("2f3544")).kure(Vector3(0, 0, -0.2), Vector3(0.14, 0.14, 0.22), Color("ff8a3b")).kure(Vector3(0, 0, -0.44), Vector3(0.09, 0.09, 0.2), Color("ffd98a"))
			"p_buhar": k.kure(Vector3.ZERO, 0.3, Color("fff1e2")).kure(Vector3(0.2, 0.12, 0.05), 0.2, Color("ffd2a8")).kure(Vector3(-0.18, 0.1, -0.06), 0.21, Color("ffe3c8"))
			"p_dis": k.koni(Vector3(0, 0.5, 0), 0.2, 1.1, Color("fff4dc"), Vector3(24, 0, 0)).kure(Vector3(0, 0.02, -0.06), Vector3(0.28, 0.14, 0.2), Color("8f4c3f"))
			"plaka_koca_boynuz": k.kristal(Vector3.ZERO, 0.2, 0.62, Color("bfeaff")).kristal(Vector3(0, -0.5, 0), 0.2, 0.4, Color("8fd4f6"), Vector3(180, 0, 0))
			"plaka_yosunsirt": k.kaya(Vector3.ZERO, Vector3(0.24, 0.3, 0.12), Color("8d9484"), 3).kure(Vector3(0, 0.18, 0.02), Vector3(0.2, 0.1, 0.13), Color("7fb84a"))
			"plaka_kum_ana": k.kutu(Vector3.ZERO, Vector3(0.36, 0.46, 0.1), Color("d9a066"), Vector3(0, 0, 45)).kristal(Vector3(0, 0, 0.06), 0.1, 0.3, Color("5fd0c0"))
			"plaka_civata":
				k.kutu(Vector3.ZERO, Vector3(0.38, 0.5, 0.07), Color("a9b3c8")).kutu(Vector3(0, 0, 0.04), Vector3(0.26, 0.36, 0.04), Color("9c2f3a"))
				for x in [-0.15, 0.15]:
					for y in [-0.2, 0.2]: k.kure(Vector3(x, y, 0.05), 0.032, Color("f0c14a"))
		g._mesh[ad] = k.bitir()
	return g._mesh[ad]

## Vuruş anında yerden çıkan ya da şerit boyunca akan yığın: tek çizimde bütün parçalar.
func _patlak(e: Dictionary) -> MultiMeshInstance3D:
	var yer: Array = []
	var r := RandomNumberGenerator.new()
	r.seed = int(e.poz.x * 7.0 + e.poz.y * 13.0 + e.aci * 100.0)
	match e.bicim:
		"serit":
			var ak: bool = e.model in ["cig", "gulle"]
			var sira := maxi(1, int(e.gen * S / (0.8 if e.model != "gulle" else 0.95)))
			var n := int(e.uz * S / (0.55 if not ak else 2.1))
			for i in n:
				for j in sira:
					yer.append([Vector3((j + 0.5) * e.gen * S / sira - e.gen * S * 0.5 + r.randf_range(-0.12, 0.12), 0.0, (i + r.randf_range(0.25, 0.75)) * e.uz * S / n), r.randf_range(0.75, 1.25)])
		"halka":
			for i in 34:
				yer.append([Vector3.BACK.rotated(Vector3.UP, i * TAU / 34.0) * r.randf_range(e.r0 + 24.0, e.r) * S, r.randf_range(0.9, 1.7)])
		_:
			var n := 11 if e.model == "dis" else maxi(1, int(pow(e.r * S, 2) * 1.6))
			for i in n:
				if e.model == "dis": yer.append([Vector3.BACK.rotated(Vector3.UP, i * TAU / n) * e.r * S * 0.85, 1.4, i * TAU / n + PI])
				elif n == 1: yer.append([Vector3.ZERO, e.r * S * 1.25])
				else: yer.append([Vector3.BACK.rotated(Vector3.UP, i * 2.4) * e.r * S * sqrt((i + 0.5) / n) * 0.9, r.randf_range(0.8, 1.4)])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _kalip("p_" + e.model)
	mm.instance_count = yer.size()
	for i in yer.size():
		var b := Basis(Vector3.UP, yer[i][2] if yer[i].size() > 2 else (0.0 if e.model == "gulle" else r.randf() * TAU)).scaled(Vector3.ONE * yer[i][1])
		mm.set_instance_transform(i, Transform3D(b, yer[i][0]))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Kalip.malzeme(e.model != "buhar")
	return n

func _patlak_oynat(e: Dictionary, n: Node3D, q: float) -> void:
	n.visible = true
	match e.model:
		"cig":  # yukarıdan düşer, sonra şerit boyunca kayıp batar
			n.position = Vector3(0, 0.3 + maxf(0.0, -q) * 7.0 - maxf(0.0, q - 0.4) * 1.2, maxf(0.0, q) * 1.3)
		"gulle":
			n.position = Vector3(0, 0.55, lerpf(-1.4, 1.6, q))
			n.scale = Vector3.ONE * (1.0 if q < 0.8 else maxf(0.01, (1.0 - q) * 5.0))
		"buhar":
			n.position.y = 0.2 + q * 1.5
			n.scale = Vector3(1.0 + q * 0.12, maxf(0.05, 1.0 - q), 1.0 + q * 0.12)
		"dis":
			n.scale = Vector3(1.0 - 0.45 * minf(1.0, q * 4.0), 1.5 * minf(1.0, q * 5.0) * (1.0 - maxf(0.0, q - 0.6) * 2.4) + 0.01, 1.0 - 0.45 * minf(1.0, q * 4.0))
		_:
			n.scale.y = minf(1.0, q * 7.0) * 1.15 - 0.15 * minf(1.0, q * 3.0) + 0.01
			n.position.y = -1.3 * maxf(0.0, q - 0.55) / 0.45

func _nefes(e: Dictionary) -> void:
	var n: Node3D = g._dugum(e, func():
		var h := Node3D.new()
		h.add_child(_sekil(e, Color(0.62, 0.85, 0.2, 0.3)))
		h.add_child(_cerceve(e))
		for i in 26: h.add_child(g._yassi("kure", Color(e.renk, 0.5)))
		return h)
	n.position = g.yer(e.poz, 0.05)
	n.rotation.y = g._yon(Vector2.from_angle(e.aci))
	var a := clampf(e.t * 5.0, 0.0, 1.0) * clampf((e.sure - e.t) * 4.0, 0.0, 1.0)
	n.get_child(0).material_override.albedo_color.a = 0.3 * a
	for i in 26:
		var q: float = fmod(e.t * 1.5 + i * 0.137, 1.0)
		var c := n.get_child(2 + i) as MeshInstance3D
		var ac: float = sin(i * 2.4) * e.gen * 0.85
		c.position = Vector3(sin(ac), 0, cos(ac)) * (0.9 + q * (e.r * S - 1.1)) + Vector3(0, 0.75 - 0.35 * q + 0.12 * sin(i + e.t * 6.0), 0)
		c.scale = Vector3.ONE * (0.1 + q * 0.42)
		c.material_override.albedo_color.a = 0.5 * a * (1.0 - q * 0.75)

func _girdap(e: Dictionary) -> void:
	var n: Node3D = g._dugum(e, func():
		var h := Node3D.new()
		h.add_child(g._yassi("disk", Color(0.55, 0.33, 0.18, 0.34)))
		for i in 4: h.add_child(g._yassi("halka", e.renk))
		for k in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _kalip("p_kum")
			mm.instance_count = 21
			for i in 21:
				var u := (i / 3) / 6.0
				var a := (i % 3) * TAU / 3.0 + u * 2.6 + k * 0.5
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * (0.34 + 0.3 * u)), Vector3(cos(a), 0, sin(a)) * e.r * S * (0.3 + 0.68 * u)))
			var m := MultiMeshInstance3D.new()
			m.multimesh = mm
			m.material_override = Kalip.malzeme(false)
			h.add_child(m)
		return h)
	var a := clampf(e.t * 3.0, 0.0, 1.0) * clampf((e.sure - e.t) * 4.0, 0.0, 1.0)
	n.position = g.yer(e.poz, 0.03)
	var r: float = e.r * S
	n.get_child(0).scale = Vector3(r * a + 0.01, 1, r * a + 0.01)
	for i in 4:
		var q: float = 1.0 - fmod(e.t * 0.8 + i * 0.25, 1.0)
		n.get_child(1 + i).scale = Vector3(r * q + 0.01, r * 0.2, r * q + 0.01)
		n.get_child(1 + i).material_override.albedo_color.a = 0.55 * a * (1.0 - q * 0.6)
	for k in 2:
		n.get_child(5 + k).rotation.y = -e.t * (2.4 + k * 1.3)
		n.get_child(5 + k).scale = Vector3(1.0, a, 1.0)

# ---------- vuruş ve ölüm ----------
## Vuruş parlaması: vuruş yönüne uzayan yıldız; kritikte daha büyük ve altın rengi.
func _carpma(e: Dictionary) -> void:
	var q := clampf(e.t / e.sure, 0.0, 1.0)
	var n: Node3D = g._dugum(e, func(): return _ozel("yildiz_%d" % (8 if e.get("kritik", false) else 5), (e.renk as Color).lightened(0.45), func(): return _yildiz(8 if e.get("kritik", false) else 5)), "carpma%d%s" % [int(e.get("kritik", false)), (e.renk as Color).to_html()])
	n.position = g.yer(e.poz, e.y)
	n.basis = Basis(Vector3.RIGHT, 0.88) * Basis(Vector3.UP, g._yon(Vector2.from_angle(e.yon)))  # kameraya dönük
	n.scale = Vector3.ONE * e.boy * (0.55 + 0.75 * sqrt(q))
	n.material_override.albedo_color.a = 1.0 - q * q
	n.material_override.no_depth_test = true

func _yildiz(kol: int) -> ArrayMesh:
	var k := Kalip.new()
	for i in kol:
		var a := i * TAU / kol
		var u := 1.45 if i == 0 else (0.85 if i % 2 else 0.62)
		var y := Vector3(sin(a), 0, cos(a))
		var s := Vector3(cos(a), 0, -sin(a)) * 0.13
		k.dortgen(y * 0.06 - s, y * u, y * 0.06 + s, Vector3.ZERO, Vector3.UP, Color.WHITE)
	return k.bitir()

func _enkaz(e: Dictionary) -> void:
	var f: Figur = g._dugum(e, func():
		var y := Figur.yap(e.model)
		if y.par.has("tumsek"): y.par.tumsek.visible = false
		var r := RandomNumberGenerator.new()
		r.seed = e.tohum
		var h := {}
		var yon := Vector3(cos(e.yon), 0, sin(e.yon)).rotated(Vector3.UP, -g._yon(Vector2.from_angle(e.bakis)))
		for ad in y.par:
			if y.par[ad].get_parent() == y:
				var p: Vector3 = y.par[ad].position
				h[ad] = {"p": p, "h": (yon * r.randf_range(1.6, 3.6) + Vector3(p.x * 2.2 + r.randf_range(-1, 1), 0, p.z * 2.2 + r.randf_range(-1, 1))) * e.guc * (0.8 if e.boss else 1.0), "y": r.randf_range(3.2, 5.6) + (1.2 if e.boss else 0.0), "d": Vector3(r.randf_range(-9, 9), r.randf_range(-5, 5), r.randf_range(-9, 9)) * (0.45 if e.boss else 1.0)}
		y.set_meta("h", h)
		return y)
	f.position = g.yer(e.poz)
	f.rotation.y = g._yon(Vector2.from_angle(e.bakis))
	f.scale = Vector3.ONE * e.boy
	f.parla(e.t < 0.07, e.boss)
	var h: Dictionary = f.get_meta("h")
	var kucul := clampf((e.sure - e.t) / 0.3, 0.01, 1.0)
	var t: float = e.t
	for ad in h:
		var u: Dictionary = h[ad]
		var y: float = u.p.y + u.y * t - 7.5 * t * t
		var yerde: float = minf(t, (u.y + sqrt(u.y * u.y + 30.0 * maxf(0.0, u.p.y - 0.12))) / 15.0)  # yere değdiği an
		f.par[ad].position = Vector3(u.p.x, 0, u.p.z) + u.h * yerde * (1.0 - 0.18 * yerde) + Vector3(0, maxf(0.12, y), 0)
		f.par[ad].rotation = u.d * yerde
		f.par[ad].scale = Vector3.ONE * kucul

# ---------- gösterge ----------
## Boss can çubuğunun altına zırhı, üstüne evre işaretlerini çizer. k: hud, p: çubuğun sol üstü, gn: genişliği.
static func boss_gostergesi(k: Control, d, p: Vector2, gn: float) -> void:
	if not Boss.benim(d):
		return
	for i in 3:
		var m := p + Vector2(gn + 22 + i * 20, 12)
		k.draw_circle(m, 8.0, Color("05071a"), true, -1, true)
		k.draw_circle(m, 5.5, Color("ffb765") if i <= d.esik else Color("4a4f7a"), true, -1, true)
	if d.zirh > 0.0:
		var r: Color = Boss.EVRE[d.tur].zirh
		k.draw_rect(Rect2(p + Vector2(14, 27), Vector2(gn - 28, 10)), Color("05071a"))
		k.draw_rect(Rect2(p + Vector2(16, 29), Vector2((gn - 32) * clampf(d.zirh / d.zirh_tam, 0.0, 1.0), 6)), r)
		Cizim.yazi(k, p + Vector2(gn / 2, 52), "Zırh: açık verince vur", 14, r, true, 5)
	elif d.durum in Boss.ACIK:
		Cizim.yazi(k, p + Vector2(gn / 2, 44), "Açık verdi, vur!", 17, Color("ffe36b"), true, 6)
