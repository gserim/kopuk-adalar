extends Node3D
## Zor mod koşullarının 3B görüntüsü. gorunum.gd'nin çocuğudur ve z'yi yalnızca okur.

var z
var g
var _d := {}  # tek düğümler
var _havuz := {"tohum": [], "gulle": [], "bag": [], "kabuk": [], "sancak": []}
var _ruzgar: MultiMeshInstance3D
var _serap: StandardMaterial3D

func _ready() -> void:
	g = get_parent()
	_serap = g._saydam(Color(1.0, 0.85, 0.55, 0.45))

func _process(_dt: float) -> void:
	if z == null or z.kosullar.is_empty():
		return
	var k: Dictionary = z.kosul_d
	for d in z.dusmanlar:
		if d._n == null or not is_instance_valid(d._n):
			continue
		if d.ek.has("iri"):
			d._n.scale *= 1.2
		if d.ek.has("serap"):
			d._n.position.x += sin(z.t * 13.0 + d.ek.no) * 0.05
			d._n.scale.y *= 1.0 + 0.07 * sin(z.t * 9.0 + d.ek.no)
			for m in d._n.cizilen():
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				m.material_overlay = _serap
	_listele("tohum", k.tohumlar, _tohum)
	_listele("gulle", k.gulleler, _gulle)
	_listele("kabuk", z.dusmanlar.filter(func(d): return float(d.ek.get("kabuk", 0.0)) > 0.0 and not d.durum in z.GIZLI), _kabuk)
	_listele("sancak", z.dusmanlar.filter(func(d): return d.ek.has("sancak") and not d.durum in z.GIZLI), _sancak)
	_listele("bag", z.dusmanlar.filter(func(d): return int(d.ek.get("es", 0)) > int(d.ek.get("no", 0)) and Zor._bul(z, d.ek.es) != null), _bag)
	_gezen(k)
	_firtina(k)

## Havuzdaki düğümleri listeye göre açar kapatır; is(düğüm, öge) her biri için çağrılır.
func _listele(ad: String, l: Array, is_: Callable) -> void:
	var h: Array = _havuz[ad]
	while h.size() < l.size():
		var n := _kur(ad)
		add_child(n)
		h.append(n)
	for i in h.size():
		h[i].visible = i < l.size()
		if i < l.size():
			is_.call(h[i], l[i])

func _kalip(k: Kalip, kontur := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = k.bitir()
	m.material_override = Kalip.malzeme(kontur)
	return m

func _kur(ad: String) -> Node3D:
	var a := Node3D.new()
	match ad:
		"tohum":
			var k := Kalip.new().kure(Vector3(0, 0.12, 0), Vector3(0.15, 0.17, 0.15), Color("8a5a3c")).koni(Vector3(0, 0.29, 0), 0.06, 0.12, Color("6a4030"))
			for s in [-1.0, 1.0]: k.kure(Vector3(0.09 * s, 0.38, 0), Vector3(0.11, 0.03, 0.06), Color("8fe05a"), Vector3(0, 0, 24 * s))
			a.add_child(_kalip(k))
			a.add_child(g._yassi("halka", Color("9ad86a")))
		"gulle":
			a.add_child(_kalip(Kalip.new().kure(Vector3(0, 0.2, 0), 0.2, Color("3b3f58")).boru(Vector3(0.05, 0.42, 0), 0.025, 0.14, Color("d9b98a"), Vector3(0, 0, -20)).kure(Vector3(0.08, 0.5, 0), 0.05, Color("ffd34d"))))
			a.add_child(g._yassi("disk", Color(1.0, 0.3, 0.2, 0.3)))
			a.add_child(g._yassi("halka", Color(1.0, 0.4, 0.25, 0.9)))
		"kabuk":
			a.add_child(g._yassi("kure", Color(g.tema.kabuk_renk, 0.5)))
			var k := Kalip.new()
			for i in 9: k.kristal(Vector3(cos(i * 2.4) * 0.62, 0.55 * sin(i * 1.7), sin(i * 2.4) * 0.62), 0.12, 0.34, (g.tema.kabuk_renk as Color).lightened(0.2), Vector3(rad_to_deg(sin(i * 2.4)) * 1.1, 0, -rad_to_deg(cos(i * 2.4)) * 1.1))
			a.add_child(_kalip(k, false))
		"sancak":
			var k := Kalip.new().boru(Vector3(0, 0.75, -0.18), 0.028, 1.5, Color("8a5a3c")).kure(Vector3(0, 1.53, -0.18), 0.06, Color("ffcf5c"))
			for i in 5: k.kutu(Vector3(0.07 + i * 0.1, 1.24 - 0.012 * i, -0.18 + 0.03 * sin(i * 1.5)), Vector3(0.105, 0.4 - i * 0.045, 0.03), Color("d1343c") if i % 2 == 0 else Color("ffe9a8"))
			a.add_child(_kalip(k))
			a.add_child(g._yassi("halka", Color("ff6a5a")))
		"bag":
			var k := Kalip.new()
			for i in 10: k.kure(Vector3(sin(i * 1.9) * 0.035, sin(i * 2.3) * 0.03, (i + 0.5) / 10.0), Vector3(0.035, 0.035, 0.062), Color("4f9a4a") if i % 2 else Color("6fbf5a")).kure(Vector3(0.07 * (1 if i % 2 else -1), 0.03, (i + 0.5) / 10.0), Vector3(0.06, 0.015, 0.035), Color("8fe05a"))
			a.add_child(_kalip(k, false))
	return a

func _tohum(n: Node3D, q) -> void:
	n.position = g.yer(q.poz)
	var u := clampf(q.t / 6.0, 0.0, 1.0)
	n.get_child(0).scale = Vector3.ONE * (0.8 + 0.7 * u) * (1.0 + (0.1 * sin(z.t * 20.0) if u > 0.7 else 0.0))
	n.get_child(1).position.y = 0.04
	n.get_child(1).scale = Vector3.ONE * (0.62 * (1.0 - u) + 0.05)

func _gulle(n: Node3D, q) -> void:
	n.position = g.yer(q.poz)
	var u := clampf(q.t / 1.4, 0.0, 1.0)
	n.get_child(0).scale = Vector3.ONE * (1.0 + 0.12 * sin(q.t * (14.0 + 26.0 * u)))
	var r: float = 100.0 / z.T
	n.get_child(1).position.y = 0.03
	n.get_child(1).scale = Vector3(r * u + 0.01, 1, r * u + 0.01)
	n.get_child(2).position.y = 0.04
	n.get_child(2).scale = Vector3(r, 0.5, r)

func _kabuk(n: Node3D, d) -> void:
	n.position = g.yer(d.poz, 0.42)
	n.rotation.y = d.ek.no * 1.3
	var o := clampf(d.ek.kabuk / d.ek.kabuk0, 0.0, 1.0)
	n.scale = Vector3.ONE * d.r / 17.0 * (0.5 + 0.08 * o)
	n.get_child(0).scale = Vector3(1, 1.15, 1)
	n.get_child(0).material_override.albedo_color.a = 0.18 + 0.4 * o
	n.get_child(1).visible = o > 0.45

func _sancak(n: Node3D, d) -> void:
	n.position = d._n.position if d._n else g.yer(d.poz)
	n.rotation.y = sin(z.t * 2.0) * 0.2
	n.get_child(1).position.y = 0.05
	n.get_child(1).scale = Vector3.ONE * (0.62 + 0.05 * sin(z.t * 6.0))

func _bag(n: Node3D, d) -> void:
	var e = Zor._bul(z, d.ek.es)
	var a: Vector3 = g.yer(d.poz, 0.4)
	var b: Vector3 = g.yer(e.poz, 0.4)
	n.position = a
	n.rotation.y = atan2(b.x - a.x, b.z - a.z)
	n.scale = Vector3(1, 1, maxf(0.1, a.distance_to(b)))

func _gezen(k: Dictionary) -> void:
	var ad := ""
	for q in ["bulut", "ogle", "isik"]:
		if z.kosullar.has(q): ad = q
	if ad == "":
		return
	if not _d.has("gezen"):
		var a := Node3D.new()
		var renk: Color = {"bulut": Color(0.6, 0.85, 0.2, 0.3), "ogle": Color(0.08, 0.06, 0.2, 0.5), "isik": Color(1.0, 0.92, 0.5, 0.34)}[ad]
		a.add_child(g._yassi("disk", renk))
		a.add_child(g._yassi("halka", Color(renk.lightened(0.2), 0.75)))
		if ad == "bulut":
			for i in 9: a.add_child(g._yassi("kure", Color("a8d84a") if i % 2 else Color("7fb83a")))
		elif ad == "ogle":  # gölgeyi yapan bulut
			var bu := Kalip.new()
			for i in 7: bu.kure(Vector3(cos(i * 0.9) * 0.9, 0.12 * sin(i * 2.0), sin(i * 0.9) * 0.6), Vector3(0.62, 0.34, 0.5), Color("fff4e2"))
			var m := _kalip(bu, false)
			m.position.y = 5.4
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			a.add_child(m)
		else:
			var h: MeshInstance3D = g._yassi("sutun", Color(1.0, 0.95, 0.65, 0.12))
			h.position.y = 2.4
			a.add_child(h)
		add_child(a)
		_d.gezen = a
	var n: Node3D = _d.gezen
	n.visible = k.yer != Vector2.INF
	if not n.visible:
		return
	var r: float = Zor.YARICAP[ad] / z.T
	n.position = g.yer(k.yer, 0.03)
	n.get_child(0).scale = Vector3(r, 1, r)
	n.get_child(1).scale = Vector3(r, 0.5, r)
	if ad == "bulut":
		for i in 9:
			var c := n.get_child(2 + i) as MeshInstance3D
			var a: float = i * 2.4 + z.t * 0.35
			c.position = Vector3(cos(a), 0, sin(a)) * r * 0.78 * sqrt((i + 0.5) / 9.0) + Vector3(0, 0.45 + 0.12 * sin(z.t * 1.7 + i), 0)
			c.scale = Vector3(0.5, 0.34, 0.5) * (0.9 + 0.15 * sin(z.t * 2.0 + i))
			c.material_override.albedo_color.a = 0.3
	elif ad == "isik":
		n.get_child(2).scale = Vector3(r, 4.8, r)

func _firtina(k: Dictionary) -> void:
	if not z.kosullar.has("firtina"):
		return
	if _ruzgar == null:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var b := BoxMesh.new()
		b.size = Vector3(0.05, 0.02, 1.5)
		mm.mesh = b
		mm.instance_count = 70
		_ruzgar = MultiMeshInstance3D.new()
		_ruzgar.multimesh = mm
		_ruzgar.material_override = g._saydam(Color(1.0, 0.9, 0.7, 0.4))
		_ruzgar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ruzgar.custom_aabb = AABB(Vector3(-500, -10, -500), Vector3(1000, 20, 1000))
		add_child(_ruzgar)
	_ruzgar.visible = k.ruzgar != Vector2.ZERO
	if not _ruzgar.visible:
		return
	var m: Vector3 = g.yer(z.ben().poz)
	var y := Vector3(k.ruzgar.x, 0, k.ruzgar.y)
	var yan := Vector3(-y.z, 0, y.x)
	var b2 := Basis.looking_at(y)
	_ruzgar.material_override.albedo_color.a = 0.42 * clampf((5.4 - k.ruzgar_t) * 2.0, 0.12, 1.0) * clampf(k.ruzgar_t * 2.0, 0.0, 1.0)
	for i in 70:
		var u := fposmod(i * 0.377 + z.t * (0.75 + 0.35 * fmod(i * 0.31, 1.0)), 1.0)
		_ruzgar.multimesh.set_instance_transform(i, Transform3D(b2, m + y * lerpf(-11.0, 11.0, u) + yan * (fmod(i * 7.13, 18.0) - 9.0) + Vector3(0, 0.25 + fmod(i * 0.53, 1.9), 0)))
