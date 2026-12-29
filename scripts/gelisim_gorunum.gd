class_name GelisimGorunum
## Gelişim etkilerinin 3B görüntüsü: yetenek alanları, savrulan kapak, hayvanların seviyeyle gelen süsleri.
## g: gorunum.gd örneği (yardımcıları onun _dugum, _yassi, _nesne fonksiyonlarıdır)

static var _mesh := {}

static func _v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

## Kendi etki türlerimizi çizer; tanımadığı türde false döner.
static func etki(g, e: Dictionary) -> bool:
	if not (e.tur as String).begins_with("g_"):
		return false
	var z = g.z
	var q := clampf(e.t / e.sure, 0.0, 1.0)
	var r: float = e.r * g.S
	match e.tur:
		"g_patlama":  # dolan ince halka
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				h.add_child(g._yassi("halka", Color(e.renk, 0.7)))
				h.add_child(g._yassi("disk", Color(e.renk, 0.2)))
				return h)
			n.position = g.yer(e.poz, 0.06)
			n.get_child(0).scale = Vector3(r, r * 0.3, r)
			n.get_child(1).scale = Vector3(r * q + 0.01, 1, r * q + 0.01)
		"g_alan":
			var a := clampf(e.t * 6.0, 0.0, 1.0) * clampf((e.sure - e.t) * 2.5, 0.0, 1.0)
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				h.add_child(g._yassi("disk", e.renk))
				h.add_child(g._yassi("halka", (e.renk as Color).lightened(0.35)))
				for i in 5: h.add_child(g._yassi("kure", (e.renk as Color).lightened(0.25)))
				return h)
			n.position = g.yer(e.poz, 0.045)
			n.get_child(0).scale = Vector3(r * a + 0.01, 1, r * a + 0.01)
			n.get_child(0).material_override.albedo_color.a = 0.32 * a
			n.get_child(1).scale = Vector3(r * a + 0.01, r * 0.35, r * a + 0.01)
			n.get_child(1).material_override.albedo_color.a = 0.75 * a
			for i in 5:
				var b: float = fmod(z.t * 1.1 + i * 0.31, 1.0)
				var c := n.get_child(2 + i) as MeshInstance3D
				c.position = Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * r * a * 0.85 * sqrt((i + 0.5) / 5.0) + Vector3(0, b * 0.35, 0)
				c.scale = Vector3.ONE * (0.03 + 0.07 * (1.0 - b))
				c.material_override.albedo_color.a = (1.0 - b) * a
		"g_yorunge":
			var n: Node3D = g._dugum(e, func():
				var h := Node3D.new()
				for i in 3: h.add_child(g._nesne("m_yildiz"))
				return h)
			n.position = g.yer(e.poz, 0.6)
			for i in 3:
				var c := n.get_child(i) as Node3D
				var a: float = e.t * 4.2 + TAU * i / 3.0
				c.position = Vector3(cos(a), 0, sin(a)) * r
				c.rotation.y = -a
				c.scale = Vector3.ONE * clampf((e.sure - e.t) * 3.0, 0.05, 1.0)
	return true

## Hazır listede olmayan mermi modelleri.
static func mermi(_g, m: Dictionary) -> MeshInstance3D:
	var ad := "%s_%d" % [m.model, int(m.sahip.silah.get("bicim", 0))]
	if not _mesh.has(ad):
		var k := Kalip.new()
		k.boru(_v(0, 0, 0), 0.34, 0.06, Color("c98a3a")).kure(_v(0, 0.03, 0), _v(0.3, 0.1, 0.3), Color("ffae3d")).kure(_v(0, 0.13, 0), 0.06, Color("8a5a3c"))
		_mesh[ad] = k.bitir()
	var n := MeshInstance3D.new()
	n.mesh = _mesh[ad]
	n.material_override = Kalip.malzeme()
	return n

# ================= hayvan süsleri =================
static func hayvan_boy(sev: int) -> float:
	return 1.0 + 0.022 * (sev - 1)

static func hayvan(tur: String, sev: int) -> Figur:
	var f := Figur.yap(tur)
	sus_tak(f, sev)
	return f

## 3: boyunbağı, 5: kilim heybe ya da zırh, 8: sırt kristalleri, 10: başının üstünde dönen yıldız halkası
static func sus_tak(f: Figur, sev: int) -> void:
	f.scale = Vector3.ONE * hayvan_boy(sev)
	for q in [[3, "bas"], [5, "govde"], [8, "govde"], [10, "bas"]]:
		if sev < q[0]:
			continue
		var ad := "sus_%s_%d" % [f.tur, q[0]]
		if not _mesh.has(ad):
			_mesh[ad] = _sus(f.tur, q[0]).bitir()
		var m := MeshInstance3D.new()
		m.mesh = _mesh[ad]
		m.material_override = Kalip.malzeme()
		f.par[q[1]].add_child(m)
		if q[0] == 10:  # yuru_anim "donen" adlı parçayı kendi z ekseninde çevirir
			var yat := Node3D.new()
			yat.rotation.x = -PI / 2
			yat.position.y = {"comar": 0.33, "topuz": 0.31, "kul": 0.42, "isil": 0.42}[f.tur]
			f.par[q[1]].remove_child(m)
			yat.add_child(m)
			f.par[q[1]].add_child(yat)
			f.par["donen"] = m

static func _sus(tur: String, sev: int) -> Kalip:
	var k := Kalip.new()
	var al := Color("ffc940")
	match sev:
		3:
			var c: Color = {"comar": Color("2f9c95"), "topuz": Color("d1443c"), "kul": Color("3d74b8"), "isil": Color("e8478c")}[tur]
			var y: Vector3 = {"comar": _v(0, -0.17, 0.02), "topuz": _v(0, -0.12, -0.06), "kul": _v(0, -0.2, 0.0), "isil": _v(0, -0.14, -0.02)}[tur]
			var g: float = {"comar": 0.15, "topuz": 0.15, "kul": 0.15, "isil": 0.12}[tur]
			k.halka(y, g, c, _v(12, 0, 0), 1.5)
			k.kristal(y + _v(0, -0.07, g + 0.02), 0.08, 0.15, c.lightened(0.1), _v(168, 36, 0))
			k.kure(y + _v(0, -0.01, g + 0.05), 0.035, al)
		5:
			match tur:
				"comar", "topuz":  # sırta atılmış kilim
					var g := 0.165 if tur == "comar" else 0.24
					var h := 0.145 if tur == "comar" else 0.2
					for i in 5:
						var a := lerpf(-1.25, 1.25, i / 4.0)
						k.kutu(_v(sin(a) * g, cos(a) * h + 0.015, -0.05), _v(0.1 if tur == "comar" else 0.14, 0.022, 0.2), [Color("b8324a"), Color("f2c23c"), Color("2f6f9c"), Color("f2c23c"), Color("b8324a")][i], _v(0, 0, -rad_to_deg(a)))
					for x in [-1.0, 1.0]: k.kutu(_v(x * (g + 0.02), -0.03, -0.05), _v(0.05, 0.12, 0.15), Color("8b5a3a")).kure(_v(x * (g + 0.05), -0.03, -0.05), 0.022, al)
				"kul":  # göğüs pulu ve omuzluk
					for i in 3: k.kristal(_v(0, 0.08 - i * 0.09, 0.17 - absf(i - 1.0) * 0.015), 0.07, 0.11, al, _v(195, 0, 0))
					for x in [-1.0, 1.0]: k.kure(_v(0.17 * x, 0.12, 0.0), _v(0.075, 0.05, 0.08), al).kristal(_v(0.2 * x, 0.18, 0.0), 0.03, 0.1, Color("fff3d8"), _v(0, 0, -30 * x))
				"isil":  # fener kafesi
					for i in 6: k.kutu(_v(cos(i * 1.047) * 0.17, -0.1, -0.15 + sin(i * 1.047) * 0.2), _v(0.018, 0.3, 0.018), Color("6a4b2e"))
					k.halka(_v(0, 0.05, -0.15), 0.15, al, Vector3.ZERO, 0.8).halka(_v(0, -0.26, -0.15), 0.14, al, Vector3.ZERO, 0.8)
		8:
			var c: Color = {"comar": Color("7fd0f0"), "topuz": Color("c478ff"), "kul": Color("ff5f8a"), "isil": Color("8df0b8")}[tur]
			var y0: float = {"comar": 0.17, "topuz": 0.24, "kul": 0.1, "isil": 0.1}[tur]
			for i in 3:
				var p := _v(0, y0 + 0.05 - absf(i - 1.0) * 0.02, 0.1 - i * 0.12)
				if tur == "kul": p = _v(0, 0.16 - i * 0.1, -0.17)
				if tur == "isil": p = _v((i - 1) * 0.08, 0.13, -0.02)
				k.kristal(p, 0.045, 0.17 - absf(i - 1.0) * 0.04, c, _v(-60 if tur == "kul" else -12, 0, -(i - 1) * (22 if tur == "isil" else 0)))
		10:  # z ekseninde dönecek halka: XY düzleminde
			k.halka(Vector3.ZERO, 0.17, al, _v(90, 0, 0), 0.5)
			for i in 5:
				var a := i * TAU / 5
				k.kristal(_v(cos(a) * 0.17, sin(a) * 0.17, 0.03), 0.035, 0.1, Color("fff3b0"), _v(90, 0, 0)).kure(_v(cos(a + 0.63) * 0.17, sin(a + 0.63) * 0.17, 0), 0.02, Color("ff7ab0"))
	return k
