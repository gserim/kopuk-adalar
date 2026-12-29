extends Node3D
## Giriş ekranı ve dünya haritası: bulutların üstünde, halat köprülerle bağlı kopuk adalar.

signal gir(bolge: String, bolum: int)
signal kahramanlar
signal market
signal gunluk
signal kamp
signal birlikte

const KAMP := Vector3(0, -0.2, 2.2)
static var _son_ada := "ayaz"
static var _acildi := false  # giriş ekranı yalnızca ilk açılışta görünür
var t := 0.0
var baslikta := true
var secili := "ayaz"
var _uzer := ""
var _adalar := {}
var _kam: Camera3D
var _hahraman: Figur
var _hayvan: Figur
var _alev: MeshInstance3D
var _isik: OmniLight3D
var _bulut: MultiMeshInstance3D
var _ui: Control
var _harita_ui: Control
var _baslik_ui: Control
var _panel: PanelContainer
var _gorev: VBoxContainer
var _gp: PanelContainer
var _gecis := 0.0
var _surum: Button

func _ready() -> void:
	secili = _son_ada
	baslikta = not _acildi
	_gecis = 0.0 if baslikta else 1.0
	_sahne()
	Kalite.sahne(self)
	_arayuz()
	Ses.ortam(0.35, 0.35 if baslikta else 0.12)

# ---------- sahne ----------
func _sahne() -> void:
	var we := WorldEnvironment.new()
	var e := Portre.ortam(Color.BLACK)
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://golge/gok.gdshader")
	e.sky.sky_material = sm
	e.sky.radiance_size = Sky.RADIANCE_SIZE_32
	e.ambient_light_color = Color("8f86c8")
	e.ambient_light_energy = 0.62
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 0.9
	e.tonemap_white = 5.0
	if Kayit.veri.ayar.yuksek:
		e.glow_enabled = true
		e.glow_intensity = 0.5
		e.glow_hdr_threshold = 1.0
	we.environment = e
	add_child(we)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var g := DirectionalLight3D.new()
	g.rotation_degrees = Vector3(-34, -48, 0)
	g.light_color = Color("ffcf9e")
	g.light_energy = 0.95
	g.shadow_enabled = true
	g.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	g.directional_shadow_max_distance = 40.0
	g.shadow_opacity = 0.7
	add_child(g)
	_kam = Camera3D.new()
	_kam.fov = 36
	add_child(_kam)
	for id in Veri.BOLGELER:
		_adalar[id] = _ada(id, Veri.BOLGELER[id].poz)
	_adalar["kamp"] = _ada("kamp", KAMP)
	var k := Kalip.new()
	for id in Veri.BOLGELER:
		_kopru(k, KAMP, Veri.BOLGELER[id].poz, 1.25, 1.85)
	_mesh(self, k)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var s := SphereMesh.new()
	s.radius = 1.0; s.height = 2.0; s.radial_segments = 16; s.rings = 8
	mm.mesh = s
	mm.instance_count = 420
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 420:
		var b := r.randf_range(0.6, 1.9)
		var uz := r.randf_range(-26, 9)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(b * 1.7, b * 0.5, b)), Vector3(r.randf_range(-24, 24), r.randf_range(-5.2, -3.4) - maxf(0.0, uz) * 0.05, uz)))
		mm.set_instance_color(i, Color("f6c3b4").lerp(Color("b99ad0"), r.randf()))
	_bulut = MultiMeshInstance3D.new()
	_bulut.multimesh = mm
	_bulut.material_override = Kalip.malzeme(false)
	_bulut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bulut)

func _mesh(ust: Node3D, k: Kalip, kontur := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = k.bitir()
	m.material_override = Kalip.malzeme(kontur)
	ust.add_child(m)
	return m

func _kopru(k: Kalip, a: Vector3, b: Vector3, ra: float, rb: float) -> void:
	var y := (b - a) * Vector3(1, 0, 1)
	var d := y.normalized()
	a += d * ra
	b -= d * rb
	var n := int(a.distance_to(b) / 0.21)
	var aci := rad_to_deg(atan2(d.x, d.z))
	for i in n + 1:
		var u := float(i) / n
		var p := a.lerp(b, u) + Vector3(0, 0.12 - sin(PI * u) * 0.55, 0)
		k.kutu(p, Vector3(0.62, 0.055, 0.15), Color("a9774c").darkened(0.18 * (i % 3) / 2.0), Vector3(0, aci, 0))
		for s in [-1.0, 1.0]:
			var q: Vector3 = p + Vector3(d.z, 0, -d.x) * 0.3 * s
			k.kure(q + Vector3(0, 0.3, 0), Vector3(0.028, 0.028, 0.13), Color("5f4036"), Vector3(0, aci, 0))
			if i % 4 == 0:
				k.boru(q + Vector3(0, 0.15, 0), 0.025, 0.34, Color("5f4036"))

func _ada(id: String, p: Vector3) -> Node3D:
	var d := Node3D.new()
	d.position = p
	add_child(d)
	var g := 1.3 if id == "kamp" else 1.95
	var ust: Color = {"ayaz": Color("eaf4fc"), "egrelti": Color("6fae4e"), "kizil": Color("d07b45"), "demirkale": Color("9198ae"), "kamp": Color("93b45c")}[id]
	var tas: Color = {"ayaz": Color("5f74a6"), "egrelti": Color("73564c"), "kizil": Color("96463a"), "demirkale": Color("4f5570"), "kamp": Color("73564c")}[id]
	var k := Kalip.new()
	k.kure(Vector3(0, -0.02, 0), Vector3(g, 0.2, g), ust)
	k.boru(Vector3(0, -0.14, 0), g * 0.97, 0.16, ust.darkened(0.25))
	for i in 5:
		var u := i / 4.0
		var n := 9 - i * 2 if i < 4 else 1
		for j in n:
			var a := j * TAU / n + i * 0.7
			var yc := g * lerpf(0.74, 0.0, u)
			k.kaya(Vector3(cos(a) * yc, -0.4 - u * g * 1.1, sin(a) * yc), Vector3(g * 0.4, g * 0.36, g * 0.4) * lerpf(1.0, 0.72, u), tas.darkened(0.12 * u + 0.05 * (j % 3)), i * 5 + j)
	var h := func(x: float, z_: float, y := 0.16) -> Vector3: return Vector3(x, y, z_)
	match id:
		"ayaz":
			for q in [[-0.6, -0.5, 0.3, 1.9, 6], [-0.15, -0.75, 0.24, 1.3, -10], [-1.05, -0.15, 0.2, 0.95, 16], [0.25, -0.35, 0.16, 0.7, -18]]:
				k.kristal(Vector3(q[0], q[3] / 2 + 0.05, q[1]), q[2], q[3], Color("7fd0f0"), Vector3(4, q[4] * 5, q[4])).kristal(Vector3(q[0] + 0.12, q[3] / 3, q[1] + 0.14), q[2] * 0.6, q[3] * 0.65, Color("c9f1fd"), Vector3(8, 30, q[4] - 8))
			for q in [[1.0, -0.4, 1.0], [1.3, 0.25, 0.75], [0.7, -0.95, 0.85], [-1.35, 0.5, 0.7]]:
				for i in 3:
					k.koni(Vector3(q[0], 0.3 + i * 0.24 * q[2], q[1]), (0.34 - i * 0.08) * q[2], 0.38 * q[2], Color("3d7a78")).koni(Vector3(q[0], 0.38 + i * 0.24 * q[2], q[1]), (0.25 - i * 0.06) * q[2], 0.27 * q[2], Color("f4fbff"))
			var f := Figur.yap("buzcuk")
			f.position = Vector3(0.35, 0.17, 0.75)
			f.scale = Vector3.ONE * 0.62
			f.rotation.y = -0.4
			d.add_child(f)
			d.set_meta("canavar", f)
		"egrelti":
			for q in [[-1.2, -0.3, 1.0], [1.15, -0.6, 1.25], [0.75, 0.9, 0.75], [-0.9, 0.95, 0.7], [1.45, 0.35, 0.8]]:
				k.boru(Vector3(q[0], 0.35 * q[2], q[1]), 0.06 * q[2], 0.6 * q[2], Color("6a4a3e"))
				for i in 8:
					var a := i * TAU / 8
					for j in 3: k.kure(Vector3(q[0] + cos(a) * (0.14 + j * 0.15) * q[2], (0.72 - j * j * 0.05) * q[2], q[1] + sin(a) * (0.14 + j * 0.15) * q[2]), Vector3(0.11, 0.045, 0.07) * q[2], Color("4fae62") if i % 2 else Color("3f9a52"), Vector3(0, -rad_to_deg(a), -14 - j * 12))
			# sırtı yapraklı, uzun boyunlu sürüngen
			var tu := Color("e08a5a")
			k.kure(Vector3(-0.1, 0.62, -0.1), Vector3(0.55, 0.34, 0.33), tu)
			for i in 6: k.kure(Vector3(0.36 + i * 0.075, 0.72 + i * 0.16, -0.1), 0.17 - i * 0.012, tu)
			k.kure(Vector3(0.93, 1.6, -0.1), Vector3(0.21, 0.14, 0.14), tu).kure(Vector3(0.98, 1.65, 0.03), 0.03, Color("1b1f3b")).kure(Vector3(0.98, 1.65, -0.23), 0.03, Color("1b1f3b"))
			for i in 5: k.kure(Vector3(-0.6 - i * 0.12, 0.55 - i * 0.06, -0.1), 0.15 - i * 0.024, tu)
			for x in [-0.4, 0.18]:
				for z_ in [-0.28, 0.08]: k.boru(Vector3(x, 0.3, z_), 0.1, 0.42, tu.darkened(0.15))
			for i in 5: k.koni(Vector3(-0.45 + i * 0.18, 1.0 - absf(i - 2.0) * 0.05, -0.1), 0.09, 0.24, Color("3f9a72"), Vector3(0, 0, 8 - i * 4))
		"kizil":
			for q in [[-0.85, -0.45, 0.45, 0.95], [0.6, -0.55, 0.38, 1.65], [1.15, 0.05, 0.3, 0.75]]:
				for i in 4: k.kaya(Vector3(q[0], 0.12 + q[3] * (i + 0.4) / 4.0, q[1]), Vector3(q[2] * (1.12 - i * 0.05), q[3] / 5.5, q[2] * (1.12 - i * 0.05)), Color("b4553a") if i % 2 == 0 else Color("e59a62"), i)
				k.boru(Vector3(q[0], q[3] + 0.06, q[1]), q[2] * 0.82, 0.12, Color("e8a56c"))
			k.kure(Vector3(-0.15, 0.12, 0.75), Vector3(0.52, 0.27, 0.42), Color("a8593c"))
			for i in 4: k.koni(Vector3(-0.42 + i * 0.18, 0.4, 0.98), 0.055, 0.3, Color("ffe9c4"), Vector3(28, 0, 0))
			for x in [-0.28, 0.02]: k.kure(Vector3(x, 0.32, 1.05), 0.05, Color("ffe36b"))
		"demirkale":
			var du := Color("8d95b0")
			k.kutu(Vector3(0, 0.55, -0.45), Vector3(1.7, 0.95, 0.7), du)
			for i in 6: k.kutu(Vector3(-0.72 + i * 0.29, 1.1, -0.13), Vector3(0.16, 0.18, 0.12), du)
			for x in [-0.98, 0.98]:
				k.boru(Vector3(x, 0.8, -0.4), 0.34, 1.5, du.lightened(0.1)).koni(Vector3(x, 1.85, -0.4), 0.45, 0.72, Color("b0483f")).halka(Vector3(x, 1.5, -0.4), 0.35, du.darkened(0.25), Vector3.ZERO, 0.8).kutu(Vector3(x, 1.05, -0.07), Vector3(0.1, 0.24, 0.05), Color("ffcf5c"))
			k.kutu(Vector3(0, 0.38, -0.08), Vector3(0.44, 0.6, 0.06), Color("3b3f58")).kure(Vector3(0, 0.68, -0.08), Vector3(0.22, 0.2, 0.04), Color("3b3f58"))
			for x in [-0.6, -0.1, 0.45]:
				k.kure(Vector3(x, 0.3, 0.75 + absf(x) * 0.2), Vector3(0.13, 0.16, 0.12), Color("6f7896")).kure(Vector3(x, 0.52, 0.75 + absf(x) * 0.2), 0.16, Color("c8cede")).kutu(Vector3(x, 0.52, 0.9 + absf(x) * 0.2), Vector3(0.2, 0.045, 0.05), Color("ffcf5c")).boru(Vector3(x + 0.19, 0.5, 0.78 + absf(x) * 0.2), 0.018, 0.75, Color("6a4a3e"))
		"kamp":
			k.koni(Vector3(-0.72, 0.6, -0.28), 0.52, 1.0, Color("e06a35")).koni(Vector3(-0.6, 0.42, 0.05), 0.24, 0.62, Color("4b2f48"), Vector3(-14, 0, 0))
			for i in 6: k.kutu(Vector3(-0.72 + cos(i * 1.047) * 0.36, 0.5, -0.28 + sin(i * 1.047) * 0.36), Vector3(0.03, 0.9, 0.03), Color("ffd08a"), Vector3(sin(i * 1.047) * 24, 0, cos(i * 1.047) * -24 * -1))
			k.boru(Vector3(0.78, 0.22, -0.5), 0.13, 0.55, Color("7a5238"), Vector3(90, 25, 0)).kutu(Vector3(0.2, 0.25, -0.75), Vector3(0.32, 0.26, 0.26), Color("a5703f"), Vector3(0, 18, 0))
			for i in 5: k.kaya(Vector3(0.72 + cos(i * 1.257) * 0.2, 0.2, 0.25 + sin(i * 1.257) * 0.2), Vector3.ONE * 0.09, Color("6b7082"), i)
			for i in 3: k.boru(Vector3(0.72, 0.23, 0.25), 0.045, 0.36, Color("5a3b2a"), Vector3(80, i * 60, 0))
			_alev = _mesh(d, Kalip.new().koni(Vector3(0, 0.24, 0), 0.15, 0.48, Color("ff7a1f")).koni(Vector3(0.08, 0.15, 0.03), 0.09, 0.3, Color("ff9a2b")).koni(Vector3(0, 0.14, 0.05), 0.09, 0.28, Color("ffe36b")), false)
			_alev.position = Vector3(0.72, 0.24, 0.25)
			var am := StandardMaterial3D.new()
			am.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			am.vertex_color_use_as_albedo = true
			am.vertex_color_is_srgb = true
			_alev.material_override = am
			_isik = OmniLight3D.new()
			_isik.light_color = Color("ff9a4a")
			_isik.omni_range = 3.2
			_isik.position = Vector3(0.72, 0.85, 0.4)
			d.add_child(_isik)
			var kid: String = Kayit.veri.secili
			_hahraman = Figur.yap(kid, Kayit.silahi(kid))
			_hahraman.position = Vector3(0.08, 0.17, 0.42)
			_hahraman.scale = Vector3.ONE * 0.92
			d.add_child(_hahraman)
			if Kayit.veri.hayvan != "":
				_hayvan = GelisimGorunum.hayvan(Kayit.veri.hayvan, Gelisim.hayvan_seviyesi(Kayit.veri.hayvan))
				_hayvan.position = Vector3(-0.48, 0.17, 0.72)
				_hayvan.rotation.y = 0.3
				_hayvan.scale = Vector3.ONE * 0.85
				d.add_child(_hayvan)
	_mesh(d, k)
	if id != "kamp" and id != "ayaz":
		var b := Kalip.new()
		for i in 7: b.kure(Vector3(-1.7 + i * 0.57, 0.35 + 0.16 * sin(i * 2.1), 1.05 + 0.35 * cos(i * 1.7)), Vector3(0.6, 0.27, 0.42), Color("d9c4e6"))
		var bm := _mesh(d, b, false)
		bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bm.visible = not Kayit.bolge_acik(id)
		d.set_meta("bulut", bm)
	return d

# ---------- arayüz ----------
func _arayuz() -> void:
	var kat := CanvasLayer.new()
	add_child(kat)
	_ui = Control.new()
	_ui.theme = Arayuz.tema()
	kat.add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.draw.connect(_ciz)
	_ui.set_meta("yenile", func():
		_panel_kur()
		for id in _adalar:
			if id != "kamp" and _adalar[id].has_meta("bulut"):
				_adalar[id].get_meta("bulut").visible = not Kayit.bolge_acik(id))
	_ui.gui_input.connect(_fare)
	_ui.set_meta("sekme", func(y: int):  # kolla ada seçimi
		if baslikta: return
		var l: Array = Veri.BOLGELER.keys()
		_ada_sec(l[posmod(l.find(secili) + y, l.size())]))
	# giriş
	_baslik_ui = VBoxContainer.new()
	_baslik_ui.add_theme_constant_override("separation", 8)
	_baslik_ui.custom_minimum_size.x = 250
	for q in [["Oyna", func(): _basla()], ["Birlikte oyna", func(): _git(birlikte)], ["Kamp", func(): _git(kamp)], ["Kahramanlar", func(): _git(kahramanlar)], ["Market", func(): _git(market)], ["Ayarlar", func(): Arayuz.ayarlar(_ui)], ["Çıkış", func(): get_tree().quit()]]:
		var b := Arayuz.dugme(q[0], q[1])
		b.add_theme_font_size_override("font_size", 26 if q[0] == "Oyna" else 20)
		_baslik_ui.add_child(b)
	_ui.add_child(_baslik_ui)
	_surum = Arayuz.dugme("Yapanlar", func(): Yapanlar.ac(_ui))
	_surum.add_theme_font_size_override("font_size", 15)
	_ui.add_child(_surum)
	_surum.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 18)
	_surum.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_surum.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_surum.visible = baslikta
	# harita
	_harita_ui = Control.new()
	_harita_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_harita_ui)
	_harita_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 12)
	_harita_ui.add_child(ust)
	ust.add_child(Arayuz.simgeli("kalp", "Birlikte", func(): birlikte.emit()))
	ust.add_child(Arayuz.simgeli("alev", "Kamp", func(): kamp.emit()))
	ust.add_child(Arayuz.simgeli("kilic", "Kahramanlar", func(): kahramanlar.emit()))
	ust.add_child(Arayuz.simgeli("para", "Market", func(): market.emit()))
	ust.add_child(HaritaEk.gunluk_dugmesi(self))
	ust.add_child(Arayuz.simgeli("disli", "Ayarlar", func(): Arayuz.ayarlar(_ui)))
	ust.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	ust.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var gp := PanelContainer.new()
	_gp = gp
	gp.add_theme_stylebox_override("panel", Arayuz.kutu(Color("1a1e42", 0.88), 16, Color("e0b66a"), 3, 14))
	gp.custom_minimum_size.x = 264
	_harita_ui.add_child(gp)
	_gorev = VBoxContainer.new()
	_gorev.add_theme_constant_override("separation", 7)
	gp.add_child(_gorev)
	_gorev_kur()
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", Arayuz.kutu(Color("1a1e42", 0.93), 18, Color("e0b66a"), 4, 20))
	_harita_ui.add_child(_panel)
	_panel_kur()
	HaritaEk.kur(self)
	_harita_ui.visible = not baslikta
	_baslik_ui.visible = baslikta

func _git(s: Signal) -> void:
	_acildi = true
	s.emit()

func _basla() -> void:
	_acildi = true
	baslikta = false
	_baslik_ui.visible = false
	_surum.visible = false
	_harita_ui.visible = true
	_harita_ui.modulate.a = 0.0
	create_tween().tween_property(_harita_ui, "modulate:a", 1.0, 0.7).set_delay(0.6)
	Hikaye.sira(self)
	Ses.cal("nimet", 0, 0.0)
	Ses.ortam(0.35, 0.12)

func _gorev_kur() -> void:
	for c in _gorev.get_children():
		_gorev.remove_child(c)
		c.queue_free()
	_gorev.add_child(Arayuz.etiket("Görevler", 21, Arayuz.VURGU))
	for i in Kayit.veri.gorevler.size():
		var g: Dictionary = Kayit.veri.gorevler[i]
		_gorev.add_child(Arayuz.etiket(Kayit.gorev_yazisi(g), 15, Color("eef0ff"), true))
		if int(g.sayi) >= int(g.hedef):
			_gorev.add_child(Arayuz.dugme("Ödülü al: %s" % _odul(g), func():
				Kayit.gorev_al(i)
				Ses.cal("sandik")
				_gorev_kur.call_deferred()))
		else:
			var c := Control.new()
			c.custom_minimum_size.y = 20
			c.draw.connect(func():
				var w := c.size.x - 112.0
				c.draw_style_box(Arayuz.kutu_d(Color("10132c"), 6, Color("05071a"), 2, 0), Rect2(0, 4, w, 13))
				var o := float(g.sayi) / float(g.hedef)
				if o > 0.02:
					c.draw_style_box(Arayuz.kutu_d(Color("7de08a"), 4, Color("7de08a"), 0, 0), Rect2(2, 6, (w - 4) * o, 9))
				Cizim.yazi(c, Vector2(w / 2, 16), "%d/%d" % [int(g.sayi), int(g.hedef)], 12, Color.WHITE, true, 4)
				Cizim.yazi(c, Vector2(w + 8, 16), _odul(g), 14, Color("ffe9a8") if int(g.altin) > 0 else Color("b9f4ff"), false, 4))
			_gorev.add_child(c)

func _odul(g: Dictionary) -> String:
	var p: PackedStringArray = []
	if int(g.altin) > 0:
		p.append("%d altın" % int(g.altin))
	if int(g.elmas) > 0:
		p.append("%d elmas" % int(g.elmas))
	return " + ".join(p)

func _panel_kur() -> void:
	for c in _panel.get_children():
		_panel.remove_child(c)
		c.queue_free()
	var b: Dictionary = Veri.BOLGELER[secili]
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(Arayuz.etiket(b.ad, 30, Arayuz.VURGU))
	var l := Arayuz.etiket(b.yazi, 17, Color("dfe3ff"), true)
	l.custom_minimum_size.x = 560
	v.add_child(l)
	if HaritaEk.panel(self, v):
		pass
	elif Kayit.bolge_acik(secili):
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.set_meta("odak_ilk", true)
		var acilan := int(Kayit.veri.acilan.get(secili, 1))
		var son := int(b.bolum_sayisi)
		for i in range(1, son + 1):
			var acik: bool = i <= acilan
			var d := Arayuz.simgeli("kilic" if acik else "kilit", "%d. bölüm" % i, func(): gir.emit(secili, i))
			d.disabled = not acik
			h.add_child(d)
		v.add_child(h)
		HaritaEk.sonsuz(self, v)
		if acilan <= son:
			v.add_child(Arayuz.etiket("Üçüncü bölümü bitirince yeni ada ve %s açılır." % b.sonsuz if secili != "demirkale" else "Üçüncü bölümü bitirince %s açılır." % b.sonsuz, 14, Color("aab0dc")))
	else:
		v.add_child(Arayuz.etiket("Kilitli. Önce %s adasının üçüncü bölümünü bitir." % Veri.BOLGELER[b.onceki].ad, 16, Color("ffd9a0")))
	_panel.add_child(v)
	_panel.reset_size()
	_panel.reset_size.call_deferred()  # sarılan yazıların boyu ancak yerleşince belli olur

func _ada_ekran(id: String, y := 0.0) -> Vector2:
	return _kam.unproject_position(_adalar[id].position + Vector3(0, y, 0))

func _fare(e: InputEvent) -> void:
	if baslikta or not e is InputEventMouse:
		return
	_uzer = ""
	var en := 120.0
	for id in Veri.BOLGELER:
		var l: float = ((e.position - _ada_ekran(id, 0.2)) * Vector2(0.8, 1.0)).length()
		if l < en:
			en = l
			_uzer = id
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _uzer != "" and _uzer != secili:
		Ses.cal("tik")
		_ada_sec(_uzer)

func _ada_sec(id: String) -> void:
	secili = id
	_son_ada = id
	_panel_kur()

func _process(dt: float) -> void:
	t += dt
	_gecis = move_toward(_gecis, 0.0 if baslikta else 1.0, dt / 1.7)
	var u := smoothstep(0.0, 1.0, _gecis)
	var a := KAMP + Vector3(-0.95, 0.85, 0)
	var p0 := KAMP + Vector3(-0.55 + sin(t * 0.25) * 0.15, 1.25, 4.6)
	var hed := Vector3(0, -0.95, -0.7)
	var p1 := Vector3(sin(t * 0.15) * 0.25, 8.4, 13.6)
	_kam.look_at_from_position(p0.lerp(p1, u), a.lerp(hed, u))
	for id in _adalar:
		var d: Node3D = _adalar[id]
		var taban: Vector3 = KAMP if id == "kamp" else Veri.BOLGELER[id].poz
		if id != "kamp":
			d.position.y = taban.y + sin(t * 0.7 + taban.x) * 0.06 + (0.12 if id == _uzer else 0.0)
		if d.has_meta("bulut"):
			d.get_meta("bulut").position.x = sin(t * 0.3 + taban.x) * 0.18
		if d.has_meta("canavar"):
			var f: Figur = d.get_meta("canavar")
			f.position.y = 0.17 + absf(sin(t * 3.0)) * 0.12
	_hahraman.kahraman_anim({"faz": t * 5.0})
	_hahraman.rotation.y = lerpf(-0.25, 0.0, u) + sin(t * 0.5) * 0.12
	if _hayvan:
		_hayvan.yuru_anim(t * 5.0, 0.0)
		_hayvan.kanat_anim(t, 14.0)
	_alev.scale = Vector3(1.0 + 0.1 * sin(t * 9.0), 1.0 + 0.22 * sin(t * 13.0), 1.0)
	_alev.rotation.y = t * 1.7
	_isik.light_energy = 1.2 + 0.4 * sin(t * 11.0) + 0.3 * sin(t * 17.0)
	_bulut.position.x = sin(t * 0.03) * 3.0
	var s := _ui.size
	_baslik_ui.position = Vector2(s.x * 0.1, s.y * 0.42)
	_panel.position = Vector2(maxf(296.0, (s.x - _panel.size.x) / 2), s.y - _panel.size.y - 16)
	_gp.reset_size()
	_gp.position = Vector2(16, s.y - _gp.size.y - 16)
	HaritaEk.adim(self)
	_ui.queue_redraw()

func _ciz() -> void:
	var s := _ui.size
	if _gecis < 0.6:
		var a := 1.0 - _gecis / 0.6
		var k0 := Color(0.03, 0.03, 0.12, 0.66 * a)
		_ui.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x * 0.52, 0), Vector2(s.x * 0.52, s.y), Vector2(0, s.y)]), PackedColorArray([k0, Color(k0, 0), Color(k0, 0), k0]))
		var m := Vector2(s.x * 0.1, s.y * 0.23)
		Cizim.yazi(_ui, m + Vector2(0, 6), "KOPUK", 86, Color(0.05, 0.05, 0.2, a), false, 26)
		Cizim.yazi(_ui, m + Vector2(0, 86), "ADALAR", 86, Color(0.05, 0.05, 0.2, a), false, 26)
		Cizim.yazi(_ui, m, "KOPUK", 86, Color(1.0, 0.89, 0.66, a), false, 14)
		Cizim.yazi(_ui, m + Vector2(0, 80), "ADALAR", 86, Color(0.66, 0.9, 1.0, a), false, 14)
		Cizim.yazi(_ui, Vector2(_surum.position.x - 64, s.y - 32), "Sürüm %s" % Ayarlar.surum(), 14, Color(0.9, 0.88, 1.0, a * 0.85), true, 4)
		return
	var b := (_gecis - 0.6) / 0.4
	Cizim.yazi(_ui, Vector2(28, 54), "KOPUK ADALAR", 34, Color(1.0, 0.89, 0.66, b), false, 10)
	Ikon.ciz(_ui, "para", Vector2(42, 84), 15)
	Cizim.yazi(_ui, Vector2(62, 91), str(int(Kayit.veri.altin)), 20, Color("ffe9a8"), false)
	Cizim.elmas(_ui, Vector2(152, 84), 11)
	Cizim.yazi(_ui, Vector2(170, 91), str(int(Kayit.veri.elmas)), 20, Color("b9f4ff"), false)
	for id in Veri.BOLGELER:
		var acik: bool = Kayit.bolge_acik(id)
		var p := _ada_ekran(id, -0.75)
		if id == secili:
			var q := _ada_ekran(id, 2.35) + Vector2(0, sin(t * 4.0) * 5.0)
			Cizim.sekil(_ui, PackedVector2Array([q + Vector2(-15, -16), q + Vector2(15, -16), q + Vector2(0, 8)]), Arayuz.VURGU, 3.0)
		Cizim.yazi(_ui, p, Veri.BOLGELER[id].ad, 28 if id == _uzer else 25, Color.WHITE if acik else Color("ddd6ee"), true, 9)
		if not acik:
			Cizim.yazi(_ui, p + Vector2(0, 22), "kilitli", 16, Color("ffd9a0"), true, 6)
