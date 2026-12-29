extends Node3D
## Zindanın 3B görünümü. Oynanış zindan.gd içinde piksel düzleminde yürür; burası onu sahneye yansıtır.
## Dönüşüm: 64 piksel = 1 birim, oyun düzlemindeki (x, y) sahnede (x, z) olur.

const S := 1.0 / 64.0
const KAM := Vector3(0, 8.7, 7.0)
var z
var kam: Camera3D
var _hedef := Vector3.ZERO
var _izlenen: Array = []
var _kare := 0
var _tanecik: MultiMeshInstance3D
var _kapi_mesh: ArrayMesh
var _mesh := {}
var _dekor := {}
var yuksek := true
var tema := {}
var _dikenler: MultiMeshInstance3D
var _diken_yer: Array = []
var _mesaleler: Array = []
var _yakin := 1.0
var _fener: OmniLight3D
var _kar: CPUParticles3D
var _sis: MeshInstance3D
var _izler: MultiMeshInstance3D
var _iz_no := 0
var _tas: ShaderMaterial
var _buz: ShaderMaterial
var dovus := DovusGorunum.new(self)
var oda_g: GorunumOda  # özel odalar ve ikinci canavarlar (gorunum_oda.gd)

func yer(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x * S, y, p.y * S)

## Kameranın arkasındaki ya da tam hizasındaki nokta sonsuza gider (yuvarlanan sayılarla çizilen çokgen bozulur);
## böyle noktalar ekranın altında, uzakta sayılır.
func ekran(p: Vector2, y := 0.0) -> Vector2:
	var q := yer(p, y)
	if (q - kam.global_position).dot(-kam.global_basis.z) < 0.5:
		return Vector2(get_viewport().get_visible_rect().size.x / 2.0 + (q.x - kam.global_position.x) * 60.0, 5000.0)
	return kam.unproject_position(q)

func onde(p: Vector2) -> bool:
	return not kam.is_position_behind(yer(p))

## Farenin zemindeki karşılığı (piksel düzleminde).
func fare() -> Vector2:
	var m := get_viewport().get_mouse_position()
	var a := kam.project_ray_origin(m)
	var d := kam.project_ray_normal(m)
	if d.y > -0.01:
		return Vector2.ZERO
	var q := a + d * ((0.35 - a.y) / d.y)
	return Vector2(q.x, q.z) / S

func _ready() -> void:
	oda_g = GorunumOda.new()
	oda_g.g = self
	oda_g.z = z
	tema = Veri.BOLGELER[z.bolge].tema
	yuksek = Kayit.veri.ayar.yuksek
	var we := WorldEnvironment.new()
	var e := Portre.ortam(tema.bosluk)
	e.ambient_light_color = tema.ort
	e.ambient_light_energy = tema.ort_e
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 0.98
	e.tonemap_white = 5.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.0
	e.adjustment_saturation = 1.1
	e.fog_enabled = true
	e.fog_light_color = tema.sis
	e.fog_density = 0.0
	e.fog_height = -0.6
	e.fog_height_density = 0.55
	if yuksek:
		e.glow_enabled = true
		e.glow_intensity = 0.55
		e.glow_bloom = 0.04
		e.glow_hdr_threshold = 1.05
	we.environment = e
	add_child(we)
	var g := DirectionalLight3D.new()  # ay ışığı
	g.rotation_degrees = tema.gunes_aci
	g.light_color = tema.gunes
	g.light_energy = tema.gunes_e
	g.shadow_enabled = yuksek
	g.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	g.directional_shadow_max_distance = 26.0
	g.shadow_opacity = 0.8
	g.shadow_blur = 1.4
	add_child(g)
	get_viewport().msaa_3d = Viewport.MSAA_4X if yuksek else Viewport.MSAA_DISABLED
	kam = Camera3D.new()
	kam.fov = 38
	kam.far = 60
	add_child(kam)
	_hedef = yer(z.ben().poz)
	_kamera(0.0)
	_fener = OmniLight3D.new()  # kahramanın yakınını okunur tutan yumuşak ışık
	_fener.light_color = Color("ffd9a6")
	_fener.light_energy = 0.4
	_fener.omni_range = 4.6
	_fener.omni_attenuation = 1.3
	add_child(_fener)
	_tas = Doku.golge("tas", {"kar": tema.kar, "kar_rengi": tema.ortu, "beyaz_ac": tema.beyaz})
	if tema.has("sivi"):
		_buz = Doku.golge("sivi", {"koyu": tema.sivi[0], "orta": tema.sivi[1], "acik": tema.sivi[2], "mat": tema.sivi[3]})
	else:
		_buz = Doku.golge("buz")
	_zemin_kur()
	_bulut_kur()
	_dekor_kur()
	_hava_kur()
	_iz_kur()
	_tanecik = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sm := SphereMesh.new()
	sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 8; sm.rings = 4
	mm.mesh = sm
	mm.instance_count = 270
	mm.visible_instance_count = 0
	_tanecik.multimesh = mm
	_tanecik.material_override = _saydam(Color.WHITE)
	_tanecik.material_override.vertex_color_use_as_albedo = true
	_tanecik.material_override.vertex_color_is_srgb = true
	_tanecik.custom_aabb = AABB(Vector3(-500, -10, -500), Vector3(1000, 40, 1000))
	add_child(_tanecik)
	Kalite.sahne(self)
	Kalite.isit(self)

func _kamera(dt: float) -> void:
	var o = z.ben() if z.ag == null else Ortak.izlenen(z)
	var h: Vector3 = yer(o.poz + (o.girdi.nisan as Vector2).limit_length(300) * 0.14, 0.4)
	if z.odak_t > 0.0:  # boss tanıtımı: kamera ona döner
		h = yer(z.odak, 0.6)
	_yakin = lerpf(_yakin, 0.78 if z.odak_t > 0.0 else 1.0, 1.0 - exp(-3.0 * dt))
	_hedef = _hedef.lerp(h, 1.0 - exp(-(3.4 if z.odak_t > 0.0 else 7.0) * dt)) if dt > 0.0 else h
	var s: float = z.sarsinti * 0.012 if Kayit.veri.ayar.sarsinti else 0.0
	kam.position = _hedef + KAM * _yakin + Vector3(randf_range(-s, s), randf_range(-s, s), 0)
	kam.look_at(kam.position - KAM.normalized())
	if _fener:
		_fener.position = yer(o.poz, 1.5)
	if _kar:
		_kar.position = _hedef + Vector3(-7 if tema.tip == "col" else 0, 5.5 if tema.tip == "buz" else 1.8, -1)
		_sis.position = Vector3(_hedef.x, 0.32, _hedef.z)

func _hava_kur() -> void:
	_kar = CPUParticles3D.new()
	var hv: Dictionary = tema.hava
	_kar.amount = int(hv.adet)
	_kar.lifetime = 4.2
	_kar.preprocess = 4.0
	_kar.local_coords = false
	_kar.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_kar.emission_box_extents = Vector3(12, 1.5 if tema.tip == "buz" else 2.4, 9)
	_kar.direction = hv.yon
	_kar.spread = 14.0
	_kar.gravity = hv.yer
	_kar.initial_velocity_min = hv.hiz[0]
	_kar.initial_velocity_max = hv.hiz[1]
	_kar.scale_amount_min = 0.4
	_kar.scale_amount_max = 1.25
	var q := QuadMesh.new()
	q.size = Vector2.ONE * hv.boy * (Vector2(3.5, 0.6) if tema.tip == "col" else Vector2.ONE)
	_kar.mesh = q
	var m := _saydam(hv.renk)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var gr := GradientTexture2D.new()
	gr.width = 32; gr.height = 32
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2(0.5, 0.5); gr.fill_to = Vector2(0.5, 0.0)
	gr.gradient = Gradient.new()
	gr.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	m.albedo_texture = gr
	_kar.material_override = m
	_kar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_kar)
	_sis = MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(34, 26)
	_sis.mesh = p
	_sis.material_override = Doku.golge("sis", {"yogun": tema.sis_yogun, "renk": tema.sis_renk})
	_sis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sis)

## Karda kalan ayak izleri: en son 160 adım görünür.
func _iz_kur() -> void:
	_izler = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var c := CylinderMesh.new()
	c.top_radius = 1.0; c.bottom_radius = 1.0; c.height = 0.004; c.radial_segments = 10; c.rings = 0
	mm.mesh = c
	mm.instance_count = 160
	mm.visible_instance_count = 0
	_izler.multimesh = mm
	_izler.material_override = _saydam(tema.iz)
	_izler.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_izler.custom_aabb = AABB(Vector3(-500, -10, -500), Vector3(1000, 40, 1000))
	add_child(_izler)

func iz_birak(p: Vector2, hiz: Vector2) -> void:
	var yan := hiz.normalized().orthogonal() * (6.5 if _iz_no % 2 == 0 else -6.5)
	var b := Basis(Vector3.UP, _yon(hiz)) * Basis.from_scale(Vector3(0.06, 1, 0.105))
	_izler.multimesh.set_instance_transform(_iz_no % 160, Transform3D(b, yer(p + yan, 0.022)))
	_iz_no += 1
	_izler.multimesh.visible_instance_count = mini(_iz_no, 160)

# ---------- hareketsiz sahne ----------
func _rast(h: Vector2i, n: int) -> float:
	return fposmod(sin(h.x * 127.1 + h.y * 311.7 + n * 74.7) * 43758.5453, 1.0)

func _acik(h: Vector2i) -> bool:
	return z.u.al(h) != ZindanUret.BOS

func _zemin_kur(alan := Rect2i(0, 0, 9999, 9999)) -> void:
	for yy in range(0, z.u.y, 9):
		for xx in range(0, z.u.g, 9):
			if not alan.intersects(Rect2i(xx, yy, 9, 9)):
				continue
			var k := Kalip.new()
			var b := Kalip.new()
			for y in range(yy, mini(yy + 9, z.u.y)):
				for x in range(xx, mini(xx + 9, z.u.g)):
					var h := Vector2i(x, y)
					if _acik(h):
						_kare_ekle(k, b, h)
					else:
						_duvar_ekle(k, h)
			for q in [[k, _tas], [b, _buz]]:
				if q[0].v.is_empty():
					continue
				var m := MeshInstance3D.new()
				m.mesh = q[0].bitir()
				m.material_override = q[1]
				m.set_meta("parsel", Vector2i(xx, yy))
				add_child(m)

## Noktanın duvara yakınlığından gelen karartma (1 açık, 0 dip).
func _ao(x: float, y: float) -> float:
	var a := 1.0
	for q in [Vector2(-0.45, 0), Vector2(0.45, 0), Vector2(0, -0.45), Vector2(0, 0.45)]:
		if not _acik(Vector2i(floori(x + q.x), floori(y + q.y))):
			a -= 0.3
	return clampf(a, 0.25, 1.0)

func _levha(k: Kalip, x0: float, y0: float, x1: float, y1: float, y: float, r: Color) -> void:
	var i := 0.028
	var alt := -0.09
	var c := [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]
	var ic := [Vector2(x0 + i, y0 + i), Vector2(x1 - i, y0 + i), Vector2(x1 - i, y1 - i), Vector2(x0 + i, y1 - i)]
	var ilk := k.v.size()
	for j in 4:
		k.v.append(Vector3(ic[j].x, y, ic[j].y)); k.n.append(Vector3.UP); k.c.append(Color(r, _ao(c[j].x, c[j].y)))
	k.i.append_array(PackedInt32Array([ilk, ilk + 1, ilk + 2, ilk, ilk + 2, ilk + 3]))
	for j in 4:
		var n := (j + 1) % 4
		var d: Vector2 = ((c[j] + c[n]) / 2 - (c[0] + c[2]) / 2).normalized()
		k.dortgen(Vector3(c[j].x, alt, c[j].y), Vector3(c[n].x, alt, c[n].y), Vector3(ic[n].x, y, ic[n].y), Vector3(ic[j].x, y, ic[j].y), Vector3(d.x, 0.8, d.y).normalized(), Color(r.darkened(0.26), 0.7))

func _kare_ekle(k: Kalip, b: Kalip, h: Vector2i) -> void:
	var a := _rast(h, 1)
	var p := Vector3(h.x, 0, h.y)
	if z.u.al(h) == ZindanUret.KAYGAN:
		if tema.tip == "kale":  # dikenli ızgara
			k.dortgen(p + Vector3(0, -0.1, 0), p + Vector3(1, -0.1, 0), p + Vector3(1, -0.1, 1), p + Vector3(0, -0.1, 1), Vector3.UP, Color(0.3, 0.29, 0.33, 0.6))
			for i in 4:
				k.kutu(p + Vector3(0.5, -0.035, 0.125 + i * 0.25), Vector3(1.0, 0.05, 0.06), Color("8a8d99"))
				k.kutu(p + Vector3(0.125 + i * 0.25, -0.035, 0.5), Vector3(0.06, 0.05, 1.0), Color("7a7d8a"))
			for i in 9:
				_diken_yer.append(p + Vector3(0.25 * (i % 3) + 0.25, 0, 0.25 * (i / 3) + 0.25))
			for q in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if z.u.al(h + q) != ZindanUret.KAYGAN:
					k.kutu(p + Vector3(0.5 + q.x * 0.47, 0.0, 0.5 + q.y * 0.47), Vector3(0.09 if q.x != 0 else 1.0, 0.07, 0.09 if q.y != 0 else 1.0), Color("c08a3a"))
			return
		b.dortgen(p + Vector3(0, -0.045, 0), p + Vector3(1, -0.045, 0), p + Vector3(1, -0.045, 1), p + Vector3(0, -0.045, 1), Vector3.UP, Color.WHITE)
		if tema.tip == "orman" and a > 0.72:  # nilüfer
			_dekor_ekle("nilufer", p + Vector3(0.3 + a * 0.3, -0.03, 0.4), 0.7 + a * 0.4, a * 30.0)
		for q in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if z.u.al(h + q) != ZindanUret.KAYGAN:
				for j in 3:
					var u := (j + 0.5) / 3.0 - 0.5 + (_rast(h, 60 + j + q.x * 5 + q.y * 9) - 0.5) * 0.2
					var m := p + Vector3(0.5 + q.x * 0.5 + (u if q.y != 0 else 0.0), -0.03, 0.5 + q.y * 0.5 + (u if q.x != 0 else 0.0))
					if tema.tip == "orman" and j == 1 and _rast(h, 66 + q.x + q.y * 2) > 0.5:
						_dekor_ekle("saz", m, 0.8 + _rast(h, 67) * 0.5, a * 20.0)
					k.kure(m, Vector3(0.24, 0.05 + 0.03 * _rast(h, 70 + j), 0.24), Color(tema.birikinti, 0.95))
		return
	# düzensiz taş döşeme
	var bol := int(a * 5.0)
	var par: Array
	match bol:
		0: par = [[0, 0, 1, 1]]
		1: par = [[0, 0, 1, 0.46], [0, 0.46, 1, 1]]
		2: par = [[0, 0, 0.55, 1], [0.55, 0, 1, 1]]
		3: par = [[0, 0, 0.6, 0.55], [0.6, 0, 1, 0.55], [0, 0.55, 0.38, 1], [0.38, 0.55, 1, 1]]
		_: par = [[0, 0, 0.44, 0.6], [0, 0.6, 0.44, 1], [0.44, 0, 1, 0.42], [0.44, 0.42, 1, 1]]
	for j in par.size():
		var f := _rast(h, 80 + j)
		var r: Color = (tema.zemin as Color).lerp(tema.zemin2, f)
		r = r.lightened((f - 0.5) * 0.18) if f > 0.5 else r.darkened((0.5 - f) * 0.34)
		_levha(k, h.x + par[j][0], h.y + par[j][1], h.x + par[j][2], h.y + par[j][3], (_rast(h, 90 + j) - 0.6) * 0.035, r)
	# duvar diplerinde birikmiş kar, ortada küçük kar yığınları ve taş kırıkları
	for q in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		if not _acik(h + q) and tema.tip != "kale":
			if tema.tip == "orman" and _rast(h, 107 + q.x + q.y * 2) > 0.45:
				_dekor_ekle("cali", p + Vector3(0.5 + q.x * 0.36, 0.0, 0.5 + q.y * 0.36), 0.7 + a * 0.5, a * 50.0)
			for j in 2:
				var u := (_rast(h, 100 + j + q.x * 3 + q.y * 7) - 0.5) * 0.9
				k.kure(p + Vector3(0.5 + q.x * 0.5 + (u if q.y != 0 else 0.0), 0.0, 0.5 + q.y * 0.5 + (u if q.x != 0 else 0.0)), Vector3(0.34, 0.12 + 0.12 * _rast(h, 104 + j), 0.34), Color(tema.birikinti, 0.9))
	var s := _rast(h, 7)
	if tema.tip == "orman" and s > 0.62:
		_dekor_ekle("ot", p + Vector3(0.25 + _rast(h, 2) * 0.5, 0, 0.25 + _rast(h, 3) * 0.5), 0.7 + s * 0.4, s * 60.0)
	elif tema.tip == "kale" and s > 0.985:
		k.boru(p + Vector3(0.5, 0.005, 0.5), 0.3, 0.02, Color("6a5a48")).halka(p + Vector3(0.5, 0.012, 0.5), 0.27, Color("a07a3c"), Vector3.ZERO, 0.2)
	elif s > 0.88 and tema.tip != "kale":
		k.kure(p + Vector3(0.3 + _rast(h, 2) * 0.4, -0.03, 0.3 + _rast(h, 3) * 0.4), Vector3(0.36, 0.07, 0.3), Color(tema.birikinti, 1.0))
	elif s < 0.07:
		for j in 3:
			k.kaya(p + Vector3(0.3 + _rast(h, 110 + j) * 0.5, 0.02, 0.3 + _rast(h, 114 + j) * 0.5), Vector3.ONE * (0.05 + 0.06 * _rast(h, 118 + j)), Color(tema.duvar_on, 1.0), j)

func _duvar_ekle(k: Kalip, h: Vector2i) -> void:
	var uzak := 9
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if _acik(h + Vector2i(dx, dy)):
				uzak = mini(uzak, maxi(absi(dx), absi(dy)))
	if uzak > 2:
		return
	var a := _rast(h, 5)
	var kuzey := _acik(h + Vector2i.DOWN) or _acik(h + Vector2i(0, 2))  # odanın arka duvarı
	var guney := _acik(h + Vector2i.UP) or _acik(h + Vector2i(0, -2))
	var y := 0.7 + a * 0.3
	if kuzey and not guney:
		y = 1.35 + a * 0.7
	elif guney:
		y = 0.28 + a * 0.14
	var m := Vector3(h.x + 0.5, 0, h.y + 0.5)
	var on := _acik(h + Vector2i.DOWN)
	var r1: Color = tema.duvar_on
	if tema.tip == "kale":
		_kale_duvari(k, h, m, y, a, uzak, on, kuzey and not guney)
		return
	if tema.tip == "col":
		_kanyon_duvari(k, h, m, y * 1.25, a, uzak, on)
		return
	# iç gövde + üstüne yığılmış kaya blokları
	k.kutu(m + Vector3(0, y / 2 - 0.45, 0), Vector3(1.0, y + 0.8, 1.0), Color(tema.duvar_on2, 0.55))
	var kat := maxi(1, roundi(y / 0.55))
	for i in kat:
		var b := y / kat
		for j in 2:
			var f := _rast(h, 200 + i * 7 + j)
			var kx := (j - 0.5) * 0.52 + (f - 0.5) * 0.22
			var kz := 0.36 if on else (0.0 if uzak == 2 else (_rast(h, 220 + i + j) - 0.5) * 0.5)
			for yn in ([Vector2i.ZERO] if on or uzak == 2 else [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]):
				if yn != Vector2i.ZERO and not _acik(h + yn):
					continue
				var kay := Vector3(kx, 0, kz) if yn == Vector2i.ZERO else (Vector3(yn.x * 0.36, 0, kx) if yn.x != 0 else Vector3(kx, 0, yn.y * 0.36))
				k.kaya(m + kay + Vector3(0, b * (i + 0.42), 0), Vector3(0.34 + f * 0.1, b * 0.62, 0.24 + f * 0.06), Color(r1.lerp(tema.duvar_on2, f), lerpf(0.45, 1.0, (i + 1.0) / kat)), int(f * 60.0))
	k.kure(m + Vector3(0, y - 0.03, 0), Vector3(0.8, 0.2, 0.8), Color(tema.duvar_ust, 1.0))
	k.kure(m + Vector3(a * 0.5 - 0.25, y + 0.03, _rast(h, 6) * 0.5 - 0.25), Vector3(0.6, 0.2, 0.55), Color(tema.duvar_ust, 1.0))
	if on:
		for i in 5:
			if _rast(h, 20 + i) > 0.35:
				var b := 0.12 + _rast(h, 30 + i) * 0.42
				_dekor_ekle("sarkit_buz" if tema.tip == "buz" else "sarmasik", m + Vector3(-0.42 + i * 0.2, y - 0.02, 0.55 + _rast(h, 36 + i) * 0.08), b, a * 6.0)
		if a > 0.955 and tema.tip == "buz":
			_dekor_ekle("bayrak", m + Vector3(0, y * 0.98, 0.7), 1.0, 0.0)
	if tema.tip == "orman":
		if uzak == 2 and a < 0.3 and not on:
			_dekor_ekle("egrelti_agac", m + Vector3(0, y - 0.1, 0), 0.9 + a * 1.6, a * 40.0)
		elif a > 0.55:
			_dekor_ekle("cali", m + Vector3(0, y + 0.05, 0), 0.8 + a * 0.6, a * 70.0)
	elif uzak == 2 and a < 0.34 and not on:
		_dekor_ekle("cam", m + Vector3(0, y + 0.02, 0), 0.85 + a * 1.4, a * 40.0)
	elif uzak == 2 and a > 0.93:
		_dekor_ekle("sutun_kirik", m + Vector3(0, y - 0.1, 0), 1.0, a * 90.0)

## Kızıltoprak: renkli toprak katmanlarından kanyon duvarı.
func _kanyon_duvari(k: Kalip, h: Vector2i, m: Vector3, y: float, a: float, uzak: int, on: bool) -> void:
	k.kutu(m + Vector3(0, y / 2 - 0.45, 0), Vector3(1.0, y + 0.8, 1.0), Color(tema.duvar_on2, 0.6))
	var kat := maxi(2, roundi(y / 0.24))
	for i in kat:
		var yy := y * (i + 0.5) / kat
		var f := _rast(Vector2i(i, 7), 3)  # katman rengi bütün duvarda aynı yükseklikte sürer
		var r := (tema.duvar_on as Color).lerp(tema.duvar_ust, f * 0.8) if i % 2 == 0 else (tema.duvar_on2 as Color).lerp(tema.duvar_on, f)
		var g := 1.03 + 0.09 * _rast(h, 300 + i) - 0.05 * float(i) / kat
		k.kutu(m + Vector3((_rast(h, 320 + i) - 0.5) * 0.06, yy, (_rast(h, 340 + i) - 0.5) * 0.06), Vector3(g, y / kat * 0.94, g), Color(r, lerpf(0.5, 1.0, (i + 1.0) / kat)), Vector3(0, (_rast(h, 360 + i) - 0.5) * 7.0, 0))
	k.kaya(m + Vector3(0, y, 0), Vector3(0.6, 0.14, 0.6), Color(tema.duvar_ust, 1.0), int(a * 50.0))
	if on and a > 0.5:
		k.kaya(m + Vector3(a - 0.75, 0.1, 0.6), Vector3(0.2, 0.17, 0.17), Color(tema.duvar_on, 0.9), int(a * 90.0))
	if uzak == 2 and a < 0.2 and not on:
		_dekor_ekle("kaktus", m + Vector3(0, y + 0.05, 0), 0.8 + a * 2.0, a * 60.0)
	elif uzak == 2 and a > 0.92:
		_dekor_ekle("kemik", m + Vector3(0, y + 0.05, 0), 0.9, a * 90.0)

## Demirkale: örülmüş taş duvar, mazgallar, meşaleler ve sancaklar.
func _kale_duvari(k: Kalip, h: Vector2i, m: Vector3, y: float, a: float, uzak: int, on: bool, arka: bool) -> void:
	y = 1.55 if arka else (0.95 if y > 0.6 else 0.42)
	k.kutu(m + Vector3(0, y / 2 - 0.45, 0), Vector3(1.0, y + 0.8, 1.0), Color((tema.duvar_on2 as Color).darkened(0.35), 0.7))
	var sira := maxi(1, roundi(y / 0.26))
	for i in sira:
		var yy := y * (i + 0.5) / sira
		for j in 2:
			var kx := (j - 0.5) * 0.5 + (0.125 if i % 2 else -0.125)
			var f := _rast(h, 400 + i * 3 + j)
			var r := Color((tema.duvar_on as Color).lerp(tema.duvar_on2, f), lerpf(0.55, 1.0, (i + 1.0) / sira))
			if on:
				k.kutu(m + Vector3(clampf(kx, -0.26, 0.26), yy, 0.5), Vector3(0.46, y / sira * 0.88, 0.1 + 0.05 * f), r)
			for yn in [-1, 1]:
				if _acik(h + Vector2i(yn, 0)):
					k.kutu(m + Vector3(yn * 0.5, yy, clampf(kx, -0.26, 0.26)), Vector3(0.1 + 0.05 * f, y / sira * 0.88, 0.46), r)
	k.kutu(m + Vector3(0, y, 0), Vector3(1.06, 0.12, 1.06), Color(tema.duvar_ust, 1.0))
	if uzak == 1 and y > 0.5 and (h.x + h.y) % 2 == 0:
		k.kutu(m + Vector3(0, y + 0.2, 0), Vector3(0.52, 0.34, 0.52), Color(tema.duvar_on, 1.0)).kutu(m + Vector3(0, y + 0.38, 0), Vector3(0.6, 0.06, 0.6), Color(tema.duvar_ust, 1.0))
	if on and arka:
		if h.x % 5 == 0:
			_dekor_ekle("mesale", m + Vector3(0, 1.0, 0.62), 1.0, 0.0)
			_mesaleler.append(m + Vector3(0, 1.35, 0.85))
		elif h.x % 5 == 2 and a > 0.35:
			_dekor_ekle("bayrak", m + Vector3(0, 1.42, 0.64), 0.95, 0.0)

func _bulut_kur() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var s := SphereMesh.new()
	s.radius = 1.0; s.height = 2.0; s.radial_segments = 14; s.rings = 7
	mm.mesh = s
	mm.instance_count = z.u.g * z.u.y / 12
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for i in mm.instance_count:
		var b := r.randf_range(1.2, 3.2)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(b * 1.5, b * 0.5, b)), Vector3(r.randf_range(-6, z.u.g + 6), r.randf_range(-5.5, -3.2), r.randf_range(-6, z.u.y + 6))))
		mm.set_instance_color(i, (tema.bosluk as Color).lightened(r.randf_range(0.1, 0.3)))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Kalip.malzeme(false)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func _model(ad: String) -> ArrayMesh:
	if not _mesh.has(ad):
		var k := Kalip.new()
		if ad in ["cali", "egrelti_agac", "sarmasik", "egrelti", "nilufer", "saz"]:
			k.kure_ad = "kure_az"  # yaprak yüzlercesi yan yana durur, az üçgenli küre yeter
		match ad:
			"cam":
				k.boru(Vector3(0, 0.12, 0), 0.08, 0.26, Color("6a4a3e"))
				for i in 3:
					var y := 0.4 + i * 0.3
					var g := 0.42 - i * 0.1
					k.koni(Vector3(0, y, 0), g, 0.46, Color("3d7a78")).koni(Vector3(0, y + 0.1, 0), g * 0.72, 0.32, Color("f4fbff"))
			"kristal":
				k.kristal(Vector3(0, 0.45, 0), 0.24, 0.95, Color("7fd0f0"), Vector3(4, 0, 6)).kristal(Vector3(0.24, 0.24, 0.08), 0.15, 0.55, Color("b9ecfd"), Vector3(10, 20, -28)).kristal(Vector3(-0.25, 0.2, 0.05), 0.15, 0.48, Color("a5e3f8"), Vector3(5, 40, 32)).kristal(Vector3(0.02, 0.2, 0.24), 0.13, 0.42, Color("d6f5ff"), Vector3(30, 0, 0))
			"ot":
				for i in 7: k.koni(Vector3(cos(i * 2.4) * 0.07, 0.12, sin(i * 2.4) * 0.07), 0.022, 0.26 + 0.08 * (i % 3), Color("6da63a") if i % 2 else Color("86bd4a"), Vector3(cos(i * 1.7) * 24, 0, sin(i * 1.7) * 24))
			"saz":
				for i in 5: k.boru(Vector3(cos(i * 1.3) * 0.08, 0.3, sin(i * 1.3) * 0.08), 0.012, 0.62 + 0.1 * (i % 2), Color("7f9a42"), Vector3(cos(i) * 7, 0, sin(i) * 7)).kure(Vector3(cos(i * 1.3) * 0.1, 0.62, sin(i * 1.3) * 0.1), Vector3(0.03, 0.09, 0.03), Color("7a4a2c"))
			"nilufer":
				k.kure(Vector3.ZERO, Vector3(0.24, 0.018, 0.24), Color("5c9a3f")).kure(Vector3(0.26, 0, 0.13), Vector3(0.15, 0.016, 0.15), Color("74b04c"))
				for i in 6: k.kure(Vector3(cos(i * 1.047) * 0.07, 0.06, sin(i * 1.047) * 0.07), Vector3(0.05, 0.03, 0.05), Color("ffb3d9"))
				k.kure(Vector3(0, 0.07, 0), 0.035, Color("ffe36b"))
			"cali":
				for i in 7:
					var a := i * TAU / 7
					for j in 3: k.kure(Vector3(cos(a) * (0.1 + j * 0.13), 0.18 + j * 0.05 - j * j * 0.045, sin(a) * (0.1 + j * 0.13)), Vector3(0.11, 0.022, 0.06 - j * 0.01), Color("4f9a3c") if (i + j) % 2 else Color("6cb84a"), Vector3(0, -rad_to_deg(a), 14 - j * 26))
			"egrelti_agac":
				for i in 5: k.boru(Vector3(sin(i * 0.7) * 0.05, 0.16 + i * 0.27, 0), 0.13 - i * 0.012, 0.3, Color("6a4f38") if i % 2 else Color("7c5f44"))
				for i in 10:
					var a := i * TAU / 10
					for j in 5: k.kure(Vector3(cos(a) * (0.16 + j * 0.2), 1.52 + 0.12 * sin(j * 0.8) - j * j * 0.045, sin(a) * (0.16 + j * 0.2)), Vector3(0.16, 0.03, 0.13 - j * 0.02), Color("3f8a3a") if i % 2 else Color("57a546"), Vector3(0, -rad_to_deg(a), 16 - j * 17))
				k.kure(Vector3(0, 1.5, 0), 0.15, Color("7c5f44"))
			"sarmasik":
				for i in 4: k.kure(Vector3(0.02 * sin(i * 2.0), -0.14 - i * 0.22, 0), Vector3(0.05, 0.13, 0.04), Color("4c8f38") if i % 2 else Color("69ad48"))
			"egrelti":
				for i in 8:
					var a := i * TAU / 8
					for j in 5: k.kure(Vector3(cos(a) * (0.08 + j * 0.13), 0.2 + 0.52 * sin((j + 0.6) * 0.52) - j * j * 0.022, sin(a) * (0.08 + j * 0.13)), Vector3(0.12, 0.028, 0.11 - j * 0.017), Color("3f9145") if i % 2 else Color("5fb352"), Vector3(0, -rad_to_deg(a), 48 - j * 27))
				k.kure(Vector3(0, 0.1, 0), Vector3(0.17, 0.15, 0.17), Color("6a4f38"))
			"mantar":
				for q in [[0, 0, 0.75, 0.36], [0.27, 0.12, 0.45, 0.22], [-0.24, 0.16, 0.36, 0.19], [0.05, -0.26, 0.5, 0.21]]:
					k.boru(Vector3(q[0], q[2] * 0.45, q[1]), q[3] * 0.24, q[2] * 0.95, Color("e6f5e8")).kure(Vector3(q[0], q[2], q[1]), Vector3(q[3], q[3] * 0.55, q[3]), Color("2fc4a0")).kure(Vector3(q[0], q[2] - 0.02, q[1]), Vector3(q[3] * 0.86, q[3] * 0.18, q[3] * 0.86), Color("b9ffe6"))
					for j in 4: k.kure(Vector3(q[0] + cos(j * 1.7) * q[3] * 0.55, q[2] + q[3] * 0.42, q[1] + sin(j * 1.7) * q[3] * 0.55), q[3] * 0.13, Color("eafff6"))
			"cicek", "cicek_acik":
				k.boru(Vector3(0, 0.24, 0), 0.045, 0.5, Color("4f8f3c"))
				for i in 4: k.kure(Vector3(cos(i * 1.57) * 0.22, 0.07, sin(i * 1.57) * 0.22), Vector3(0.2, 0.03, 0.1), Color("5fa648"), Vector3(0, -i * 90, 18))
				if ad == "cicek":
					for i in 6: k.kure(Vector3(cos(i * 1.047) * 0.07, 0.6, sin(i * 1.047) * 0.07), Vector3(0.075, 0.19, 0.075), Color("b85a9a") if i % 2 else Color("d274b4"))
				else:
					for i in 8: k.kure(Vector3(cos(i * PI / 4) * 0.25, 0.58, sin(i * PI / 4) * 0.25), Vector3(0.2, 0.04, 0.11), Color("ff8fd0") if i % 2 else Color("ffb3e2"), Vector3(0, -i * 45, 28))
					k.kure(Vector3(0, 0.58, 0), 0.12, Color("fff0a0"))
			"testi", "testi_kirik":
				k.halka(Vector3(0, 0.05, 0), 0.3, Color("8a5a44"), Vector3.ZERO, 0.8)
				if ad == "testi":
					k.kure(Vector3(0, 0.36, 0), Vector3(0.29, 0.31, 0.29), Color("c0693f")).boru(Vector3(0, 0.68, 0), 0.12, 0.18, Color("c0693f")).halka(Vector3(0, 0.78, 0), 0.13, Color("8a4a2f"), Vector3.ZERO, 0.8).halka(Vector3(0, 0.42, 0), 0.285, Color("3fa7c0"), Vector3.ZERO, 0.5).halka(Vector3(0, 0.3, 0), 0.29, Color("f0d09a"), Vector3.ZERO, 0.4)
					for x in [-1.0, 1.0]: k.halka(Vector3(0.24 * x, 0.6, 0), 0.1, Color("8a4a2f"), Vector3(90, 0, 0), 0.8)
				else:
					k.kure(Vector3(0, 0.12, 0), Vector3(0.29, 0.17, 0.29), Color("c0693f")).kure(Vector3(0, 0.2, 0), Vector3(0.24, 0.09, 0.24), Color("5fd0f5"))
					for i in 5: k.kaya(Vector3(cos(i * 1.257) * 0.4, 0.06, sin(i * 1.257) * 0.4), Vector3(0.1, 0.05, 0.08), Color("c0693f"), i)
			"can", "can_calan":
				for x in [-0.36, 0.36]: k.kutu(Vector3(x, 0.55, 0), Vector3(0.1, 1.1, 0.1), Color("7a5238")).kutu(Vector3(x, 0.04, 0), Vector3(0.2, 0.08, 0.34), Color("4f586d"))
				k.kutu(Vector3(0, 1.12, 0), Vector3(0.95, 0.11, 0.14), Color("8a5f3e")).ekle("etek", Vector3(0, 0.72, 0), Vector3(0.28, 0.46, 0.28), Color("e0aa3c")).kure(Vector3(0, 0.94, 0), Vector3(0.14, 0.09, 0.14), Color("e0aa3c")).halka(Vector3(0, 0.5, 0), 0.27, Color("b9822a"), Vector3.ZERO, 0.8).kure(Vector3(0, 0.45, 0), 0.075, Color("5b4028"))
			"kaktus":
				k.boru(Vector3(0, 0.45, 0), 0.15, 0.8, Color("5f9a55")).kure(Vector3(0, 0.86, 0), 0.15, Color("5f9a55"))
				for x in [-1.0, 1.0]: k.boru(Vector3(0.24 * x, 0.42 + 0.1 * x, 0), 0.075, 0.24, Color("5f9a55"), Vector3(0, 0, 90)).boru(Vector3(0.34 * x, 0.58 + 0.1 * x, 0), 0.08, 0.32, Color("6faa62")).kure(Vector3(0.34 * x, 0.75 + 0.1 * x, 0), 0.08, Color("6faa62"))
				for i in 14: k.koni(Vector3(cos(i * 2.4) * 0.16, 0.12 + i * 0.055, sin(i * 2.4) * 0.16), 0.014, 0.07, Color("fff4d0"), Vector3(sin(i * 2.4) * 90, 0, -cos(i * 2.4) * 90))
				k.kure(Vector3(0, 1.02, 0), Vector3(0.09, 0.06, 0.09), Color("ff7fb0"))
			"kemik":
				for i in 4:
					for x in [-1.0, 1.0]:
						for j in 4: k.kure(Vector3(sin(j * 0.75) * 0.34 * x, 0.08 + (1.0 - cos(j * 0.75)) * 0.36, -0.33 + i * 0.2), Vector3(0.055, 0.15, 0.05), Color("f0e4c8"), Vector3(0, 0, -j * 26 * x))
				k.kure(Vector3(0, 0.13, 0.52), Vector3(0.18, 0.15, 0.2), Color("f7eed8")).kure(Vector3(0.08, 0.16, 0.69), 0.04, Color("3a2420")).kure(Vector3(-0.08, 0.16, 0.69), 0.04, Color("3a2420"))
				for x in [-1.0, 1.0]: k.koni(Vector3(0.2 * x, 0.27, 0.45), 0.045, 0.24, Color("d9c8a0"), Vector3(0, 0, -62 * x))
			"varil":
				for q in [[0, 0, 0], [0.42, 0.1, 40]]:
					k.boru(Vector3(q[0], 0.3, q[1]), 0.22, 0.58, Color("8a5f3e")).halka(Vector3(q[0], 0.14, q[1]), 0.215, Color("4f586d"), Vector3.ZERO, 0.6).halka(Vector3(q[0], 0.46, q[1]), 0.215, Color("4f586d"), Vector3.ZERO, 0.6).boru(Vector3(q[0], 0.6, q[1]), 0.18, 0.03, Color("a87a50"))
				k.kutu(Vector3(-0.38, 0.18, 0.14), Vector3(0.36, 0.36, 0.36), Color("a5703f"), Vector3(0, 20, 0)).kutu(Vector3(-0.38, 0.18, 0.14), Vector3(0.39, 0.06, 0.39), Color("6f4a2c"), Vector3(0, 20, 0))
			"silahlik":
				k.kutu(Vector3(0, 0.5, 0), Vector3(0.95, 0.07, 0.1), Color("7a5238")).kutu(Vector3(0, 0.1, 0), Vector3(0.95, 0.08, 0.3), Color("6a4a30"))
				for x in [-0.45, 0.45]: k.kutu(Vector3(x, 0.32, 0), Vector3(0.08, 0.64, 0.12), Color("6a4a30"))
				for i in 4: k.boru(Vector3(-0.3 + i * 0.2, 0.55, 0.08), 0.02, 1.0, Color("a5703f"), Vector3(-7, 0, 0)).koni(Vector3(-0.3 + i * 0.2, 1.12, 0.01), 0.055, 0.2, Color("dfe6f2"), Vector3(-7, 0, 0))
			"mesale":
				k.kutu(Vector3(0, 0.0, -0.05), Vector3(0.1, 0.22, 0.08), Color("4f586d")).boru(Vector3(0, 0.14, 0.12), 0.035, 0.42, Color("6a4a30"), Vector3(32, 0, 0)).ekle("etek", Vector3(0, 0.33, 0.24), Vector3(0.09, 0.12, 0.09), Color("4f586d"), Vector3(180, 0, 0)).koni(Vector3(0, 0.52, 0.25), 0.075, 0.28, Color("ff9a2b")).koni(Vector3(0, 0.47, 0.27), 0.045, 0.16, Color("ffe36b"))
			"kapi_diken":
				for i in 5: k.kristal(Vector3(-0.4 + i * 0.2, 0.42, 0.08 * sin(i * 2.0)), 0.085, 1.0 - 0.16 * (i % 2), Color("4f7a35") if i % 2 else Color("6a9a3f"), Vector3(sin(i * 3.0) * 16, 0, cos(i * 2.1) * 18))
				for i in 9: k.koni(Vector3(-0.42 + i * 0.105, 0.2 + fmod(i * 0.37, 0.6), 0.1), 0.028, 0.15, Color("e8d9a0"), Vector3(70, i * 40, 0))
			"kapi_kaya":
				for i in 3: k.kaya(Vector3(-0.32 + i * 0.32, 0.32 + 0.1 * (i % 2), 0), Vector3(0.25, 0.5 + 0.12 * (i % 2), 0.24), Color("b5653f") if i % 2 else Color("cf8a58"), i + 1)
			"kapi_demir":
				for i in 5: k.boru(Vector3(-0.4 + i * 0.2, 0.55, 0), 0.035, 1.15, Color("5b6478")).koni(Vector3(-0.4 + i * 0.2, 1.2, 0), 0.05, 0.16, Color("8b96ad"))
				for y in [0.3, 0.85]: k.kutu(Vector3(0, y, 0), Vector3(1.0, 0.07, 0.07), Color("4a5162"))
			"m_kaya":
				k.kaya(Vector3.ZERO, Vector3.ONE * 0.18, Color("c98055"), 1)
			"m_gulle":
				k.kure(Vector3.ZERO, 0.15, Color("2f3544")).boru(Vector3(0, 0.15, 0), 0.03, 0.06, Color("f0c14a")).kure(Vector3(0, 0.21, 0), 0.04, Color("ff8a2b"))
			"m_tukuruk":
				k.kure(Vector3.ZERO, 0.13, Color("b4e34a")).kure(Vector3(0.08, 0.06, 0.04), 0.07, Color("d8f77a")).kure(Vector3(-0.07, -0.05, 0.06), 0.06, Color("8fc02f"))
			"m_bolt":
				k.boru(Vector3.ZERO, 0.022, 0.42, Color("7a5238"), Vector3(90, 0, 0)).koni(Vector3(0, 0, 0.28), 0.055, 0.16, Color("ff6b5a"), Vector3(90, 0, 0)).kutu(Vector3(0, 0, -0.18), Vector3(0.12, 0.012, 0.1), Color("cfd6e6"))
			"m_igneli":
				k.kristal(Vector3(0, 0, 0.06), 0.06, 0.26, Color("ffd34d"), Vector3(90, 0, 0)).kristal(Vector3(0, 0, -0.1), 0.06, 0.12, Color("ff9a3b"), Vector3(-90, 0, 0))
			"sarkit_buz":
				k.kristal(Vector3(0, -0.5, 0), 0.055 / 0.35, 1.0, Color("a9dcf4"), Vector3(180, 0, 0))
			"bayrak":
				k.boru(Vector3(0, 0, 0), 0.03, 0.9, Color("4a3a34"), Vector3(0, 0, 90))
				for i in 5: k.kutu(Vector3(-0.28 + i * 0.14, -0.42 + absf(i - 2.0) * 0.05, 0.02 + 0.02 * (i % 2)), Vector3(0.145, 0.8 - absf(i - 2.0) * 0.1, 0.025), Color("8c2f3f") if i % 2 == 0 else Color("a53c4b"))
				k.kure(Vector3(0, -0.34, 0.06), Vector3(0.13, 0.13, 0.03), Color("d9b25a"))
			"sutun_kirik":
				k.boru(Vector3(0, 0.1, 0), 0.34, 0.2, Color("6b7b96")).boru(Vector3(0, 0.55, 0), 0.24, 0.9, Color("8494ad")).kaya(Vector3(0.03, 1.02, 0), Vector3(0.25, 0.16, 0.25), Color("8494ad"), 2).kure(Vector3(0.02, 1.13, 0), Vector3(0.22, 0.08, 0.22), Color("eef5fb"))
				for i in 3: k.halka(Vector3(0, 0.3 + i * 0.25, 0), 0.235, Color("5b6a84"), Vector3.ZERO, 0.35)
			"mangal":
				for i in 3:
					var a := i * TAU / 3 + 0.5
					k.boru(Vector3(cos(a) * 0.2, 0.14, sin(a) * 0.2), 0.03, 0.34, Color("3a3340"), Vector3(sin(a) * 18, 0, -cos(a) * 18))
				k.etek(Vector3(0, 0.36, 0), 0.01, 0.01, Color("7a4b46")).ekle("etek", Vector3(0, 0.36, 0), Vector3(0.33, 0.24, 0.33), Color("8a544c"), Vector3(180, 0, 0)).halka(Vector3(0, 0.48, 0), 0.31, Color("5c3a3a"), Vector3.ZERO, 0.9)
				for i in 5: k.kure(Vector3(cos(i * 1.3) * 0.16, 0.49, sin(i * 1.3) * 0.16), 0.09, Color("3b2f35"))
			"alev":
				k.koni(Vector3(0, 0.26, 0), 0.2, 0.55, Color("ff7a1f")).koni(Vector3(0.13, 0.16, 0.05), 0.12, 0.34, Color("ff9a2b")).koni(Vector3(-0.13, 0.17, -0.03), 0.12, 0.36, Color("ff9a2b")).koni(Vector3(0, 0.16, 0.06), 0.13, 0.34, Color("ffe36b"))
			"sandik":
				k.kutu(Vector3(0, 0.2, 0), Vector3(0.78, 0.4, 0.52), Color("9c5f7e"))
				for x in [-0.27, 0.27]: k.kutu(Vector3(x, 0.2, 0), Vector3(0.1, 0.43, 0.56), Color("ffc940"))
			"sandik_kapak":
				k.ekle("silindir", Vector3(0, 0.0, 0.26), Vector3(0.26, 0.78, 0.2), Color("b8728f"), Vector3(0, 0, 90))
				for x in [-0.27, 0.27]: k.ekle("silindir", Vector3(x, 0.0, 0.26), Vector3(0.285, 0.1, 0.23), Color("ffc940"), Vector3(0, 0, 90))
				k.kutu(Vector3(0, -0.03, 0.54), Vector3(0.15, 0.17, 0.06), Color("ffe08a"))
			"buz":
				k.kutu(Vector3(0, 0.36, 0), Vector3(1.0, 0.74, 0.76), Color("a5e6fb"), Vector3(0, 6, 3))
			"kapi":
				for i in 3: k.kristal(Vector3(-0.32 + i * 0.32, 0.55 - (i % 2) * 0.12, 0), 0.23, 1.35 - (i % 2) * 0.25, Color("8fd6f2") if i % 2 == 0 else Color("b9ecfb"), Vector3(0, i * 25, -4 + i * 4))
			"kule":
				for i in 3:
					var a := i * TAU / 3
					k.boru(Vector3(cos(a) * 0.13, 0.13, sin(a) * 0.13), 0.028, 0.34, Color("8a6a4a"), Vector3(sin(a) * 28, 0, -cos(a) * 28))
			"kule_bas":
				k.kure(Vector3.ZERO, Vector3(0.18, 0.16, 0.18), Color("79c267")).boru(Vector3(0, 0, 0.24), 0.05, 0.22, Color("8d97ad"), Vector3(90, 0, 0)).boru(Vector3(0, 0, 0.34), 0.065, 0.05, Color("5f6880"), Vector3(90, 0, 0))
				for x in [-0.08, 0.08]: k.kure(Vector3(x, 0.07, 0.14), Vector3(0.05, 0.055, 0.03), Color("fff6d8")).kure(Vector3(x, 0.07, 0.17), 0.022, Color("1b1f3b"))
				k.boru(Vector3(0, 0.21, -0.02), 0.09, 0.05, Color("d6a648"), Vector3(90, 0, 0))
				for i in 6: k.kutu(Vector3(cos(i * 1.047) * 0.11, 0.21 + sin(i * 1.047) * 0.11, -0.02), Vector3(0.045, 0.045, 0.05), Color("d6a648"), Vector3(0, 0, i * 60))
			"tuzak":
				k.boru(Vector3(0, 0.05, 0), 0.2, 0.1, Color("5a3b66")).kure(Vector3(0, 0.1, 0), Vector3(0.14, 0.08, 0.14), Color("f0609e")).kure(Vector3(0, 0.19, 0), 0.04, Color("ffe36b"))
			"altin":
				k.boru(Vector3.ZERO, 0.14, 0.05, Color("ffc940"), Vector3(90, 0, 0)).boru(Vector3.ZERO, 0.09, 0.065, Color("ffe58a"), Vector3(90, 0, 0))
			"kalp":
				k.kure(Vector3(-0.07, 0.04, 0), 0.1, Color("ff5f72")).kure(Vector3(0.07, 0.04, 0), 0.1, Color("ff5f72")).koni(Vector3(0, -0.08, 0), 0.15, 0.2, Color("ff5f72"), Vector3(180, 0, 0))
			"elmas":
				k.kristal(Vector3(0, 0.05, 0), 0.13, 0.1, Color("b9f4ff")).kristal(Vector3(0, -0.09, 0), 0.13, 0.18, Color("5fd3f5"), Vector3(180, 0, 0))
			"yem":
				k.ekle("kalin_halka", Vector3.ZERO, Vector3(0.14, 0.14, 0.14), Color("c9823e"), Vector3(60, 0, 0))
			"m_ok":
				k.boru(Vector3(0, 0, 0), 0.018, 0.5, Color("c99a62"), Vector3(90, 0, 0)).koni(Vector3(0, 0, 0.3), 0.05, 0.14, Color("e4ecf6"), Vector3(90, 0, 0)).kutu(Vector3(0, 0, -0.22), Vector3(0.12, 0.012, 0.12), Color("f4efe2")).kutu(Vector3(0, 0, -0.22), Vector3(0.012, 0.12, 0.12), Color("f4efe2"))
			"m_percin":
				k.boru(Vector3.ZERO, 0.035, 0.16, Color("ffd98a"), Vector3(90, 0, 0)).koni(Vector3(0, 0, 0.11), 0.05, 0.08, Color("fff0c8"), Vector3(90, 0, 0))
			"m_igne":
				k.boru(Vector3.ZERO, 0.014, 0.36, Color("f0f4fa"), Vector3(90, 0, 0)).kure(Vector3(0, 0, -0.18), 0.032, Color("e86aa6")).kure(Vector3(0, 0, -0.3), Vector3(0.016, 0.016, 0.12), Color("f79ac6"))
			"m_simit":
				k.ekle("kalin_halka", Vector3.ZERO, Vector3(0.2, 0.2, 0.2), Color("c9823e"))
				for i in 10: k.kure(Vector3(cos(i * 0.628) * 0.19, 0.07, sin(i * 0.628) * 0.19), 0.022, Color("fff0c8"))
			"m_yildiz":
				k.kure(Vector3.ZERO, 0.11, Color("fff3b0"))
				for i in 5: k.koni(Vector3(cos(i * 1.257) * 0.14, sin(i * 1.257) * 0.14, 0), 0.05, 0.14, Color("ffc94a"), Vector3(0, 0, rad_to_deg(i * 1.257) - 90))
			"m_ates":
				k.kure(Vector3.ZERO, 0.12, Color("ff8a2b")).kure(Vector3(0, 0, 0.04), 0.08, Color("ffe36b")).koni(Vector3(0, 0, -0.18), 0.1, 0.26, Color("ff6a1f"), Vector3(-90, 0, 0))
			"m_buz":
				k.kristal(Vector3(0, 0, 0.08), 0.09, 0.26, Color("9be2f8"), Vector3(90, 0, 0)).kristal(Vector3(0, 0, -0.1), 0.09, 0.14, Color("c9f1fd"), Vector3(-90, 0, 0))
			"fisek":
				k.boru(Vector3.ZERO, 0.07, 0.26, Color("f0609e"), Vector3(90, 0, 0)).koni(Vector3(0, 0, 0.2), 0.1, 0.16, Color("fff0c8"), Vector3(90, 0, 0))
			"ors":
				k.kutu(Vector3(0, 0.12, 0), Vector3(0.9, 0.24, 0.6), Color("ff6a1f")).kutu(Vector3(0, 0.36, 0), Vector3(0.45, 0.3, 0.4), Color("ff7a2b")).kutu(Vector3(0, 0.66, 0), Vector3(1.2, 0.34, 0.6), Color("ff8a2b")).koni(Vector3(0.8, 0.68, 0), 0.22, 0.5, Color("ff8a2b"), Vector3(0, 0, -90)).kutu(Vector3(0, 0.84, 0), Vector3(1.1, 0.05, 0.5), Color("ffe05c"))
			"diken":
				k.kristal(Vector3(0, 0.2, 0), 0.13, 0.55, Color("bdeefd"))
			"mezar":
				k.kutu(Vector3(0, 0.25, 0), Vector3(0.42, 0.5, 0.14), Color("9aa8c4")).ekle("silindir", Vector3(0, 0.5, 0), Vector3(0.21, 0.14, 0.21), Color("9aa8c4"), Vector3(90, 0, 0))
			_: oda_g.model(ad, k)
		_mesh[ad] = k.bitir()
	return _mesh[ad]

func _nesne(ad: String, konturlu := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _model(ad)
	m.material_override = Kalip.malzeme(konturlu)
	return m

func _dekor_ekle(ad: String, p: Vector3, s: float, a: float) -> void:
	if not _dekor.has(ad):
		_dekor[ad] = []
	_dekor[ad].append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(minf(s, 0.35) / 0.35 * 0.35, s, minf(s, 0.35)) if ad == "sarkit_buz" else Vector3.ONE * s), p))

func _dekor_kur() -> void:
	for s in z.u.sus:
		_dekor_ekle(s.tip, yer(z.orta(s.hucre)), s.s, s.s * 20.0)
	for q in Kalite.dekor_bol(_dekor):  # ekran dışındaki parseller hiç çizilmesin
		var ad: String = q[0]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _model(ad)
		mm.instance_count = q[1].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, q[1][i])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		if ad in Kalite.GOLGESIZ:
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ad in ["kristal", "sarkit_buz"]:
			n.material_override = _kristal_malz()
		elif ad == "mantar":
			n.material_override = _kristal_malz(Color("1f9a78"), 0.32)
		elif ad == "mesale":
			n.material_override = _alev_malz()
		else:
			n.material_override = Kalip.malzeme(not ad in ["cam", "ot", "cali", "egrelti_agac", "sarmasik", "saz", "nilufer"])
		add_child(n)
	var i2 := 0
	for s in z.u.sus:  # kristaller çevresini hafif mavi aydınlatır
		if tema.isikli.has(s.tip) and yuksek:
			var l := OmniLight3D.new()
			l.light_color = tema.isikli[s.tip]
			l.light_energy = 0.6
			l.omni_range = 2.4
			l.position = yer(z.orta(s.hucre), 0.7)
			l.distance_fade_enabled = true
			l.distance_fade_begin = 13.0
			l.distance_fade_length = 4.0
			add_child(l)
			i2 += 1

	for q in _mesaleler:
		var l := OmniLight3D.new()
		l.light_color = Color("ff9a4a")
		l.light_energy = 2.2
		l.omni_range = 4.4
		l.position = q
		l.distance_fade_enabled = true
		l.distance_fade_begin = 13.0
		l.distance_fade_length = 4.0
		add_child(l)
	if not _diken_yer.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var d := Kalip.new().kristal(Vector3(0, 0.17, 0), 0.055, 0.42, Color("dfe6f2"))
		mm.mesh = d.bitir()
		mm.instance_count = _diken_yer.size()
		for i in _diken_yer.size():
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, _diken_yer[i]))
		_dikenler = MultiMeshInstance3D.new()
		_dikenler.multimesh = mm
		_dikenler.material_override = Kalip.malzeme()
		add_child(_dikenler)

func _kristal_malz(isima := Color("2f8fd0"), guc := 0.38) -> StandardMaterial3D:
	var kan := "krm" + isima.to_html()
	if not _mesh.has(kan):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.12
		m.metallic_specular = 0.8
		m.emission_enabled = true
		m.emission = isima
		m.emission_energy_multiplier = guc
		m.rim_enabled = true
		m.rim = 0.9
		_mesh[kan] = m
	return _mesh[kan]

# ---------- hareketli sahne ----------
func _saydam(r: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = r
	return m

func _yassi(ad: String, r: Color) -> MeshInstance3D:
	var an := "y_" + ad
	if not _mesh.has(an):
		var m: Mesh
		match ad:
			"disk":
				m = CylinderMesh.new(); m.top_radius = 1.0; m.bottom_radius = 1.0; m.height = 0.01; m.radial_segments = 40; m.rings = 0
			"halka":
				m = TorusMesh.new(); m.inner_radius = 0.93; m.outer_radius = 1.0; m.rings = 44; m.ring_segments = 6
			"serit":
				m = BoxMesh.new(); m.size = Vector3(1, 0.01, 1)
			"sutun":
				m = CylinderMesh.new(); m.top_radius = 1.0; m.bottom_radius = 1.0; m.height = 1.0; m.radial_segments = 20; m.cap_top = false; m.cap_bottom = false
			"kure":
				m = SphereMesh.new(); m.radius = 1.0; m.height = 2.0
			"dilim":
				var k := Kalip.new()
				for i in 14:
					var a := lerpf(-1.1, 1.1, i / 14.0)
					var b := lerpf(-1.1, 1.1, (i + 1) / 14.0)
					k.dortgen(Vector3(sin(a), 0, cos(a)), Vector3(sin(b), 0, cos(b)), Vector3(sin(b), 0, cos(b)) * 0.12, Vector3(sin(a), 0, cos(a)) * 0.12, Vector3.UP, Color.WHITE)
				m = k.bitir()
			"kavis":
				var k := Kalip.new()
				for i in 16:
					var a := lerpf(-1.2, 1.2, i / 16.0)
					var b := lerpf(-1.2, 1.2, (i + 1) / 16.0)
					var g0 := 0.42 * (i / 16.0)
					var g1 := 0.42 * ((i + 1) / 16.0)
					k.dortgen(Vector3(sin(a), 0, cos(a)), Vector3(sin(b), 0, cos(b)), Vector3(sin(b), 0, cos(b)) * (1.0 - g1), Vector3(sin(a), 0, cos(a)) * (1.0 - g0), Vector3.UP, Color.WHITE)
				m = k.bitir()
		_mesh[an] = m
	var n := MeshInstance3D.new()
	n.mesh = _mesh[an]
	n.material_override = _saydam(Kalite.uyari(r))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

## Oyun nesnesine bağlı düğümü verir; ilk seferde kurar. Nesne listeden çıkınca düğüm silinir.
## havuz verilirse düğüm silinmez, aynı adı isteyen sıradaki nesneye verilir (renk ada katılmalı).
var _havuz := {}
func _dugum(el, kur: Callable, havuz := "") -> Node3D:
	var n = el.get("_n")
	if n == null or not is_instance_valid(n):
		if havuz != "" and not _havuz.get(havuz, []).is_empty():
			n = _havuz[havuz].pop_back()
			n.visible = true
			el["_n"] = n
			_izlenen.append(n)
			n.set_meta("k", _kare)
			return n
		n = kur.call()
		if havuz != "":
			n.set_meta("havuz", havuz)
		if el is Dictionary:
			el["_n"] = n
		else:
			el._n = n
		add_child(n)
		_izlenen.append(n)
	n.set_meta("k", _kare)
	return n

func _yon(v: Vector2) -> float:
	return atan2(v.x, v.y)

func guncelle(dt: float) -> void:
	_kare += 1
	_kamera(dt)
	dovus.guncelle(dt)
	for o in z.oyuncular: _oyuncu(o, dt)
	for d in z.dusmanlar: _dusman(d, dt)
	for h in z.hayvanlar: _hayvan(h, dt)
	for m in z.mangallar: _mangal(m)
	for s in z.sandiklar: _sandik(s)
	for e in z.yerdekiler: _esya(e)
	for m in z.mermiler: _mermi(m)
	for k in z.kuleler: _kule(k)
	for q in z.tuzaklar: _dugum(q, func(): return _nesne("tuzak")).position = yer(q.poz)
	for e in z.etkiler: _etki(e)
	for d in z.dogacak:
		var n := _dugum(d, func():
			var h := Node3D.new()
			h.add_child(_yassi("halka", Color(0.35, 0.4, 0.85, 0.9)))
			h.add_child(_yassi("disk", Color(0.35, 0.4, 0.85, 0.45)))
			return h, "dogus")
		n.position = yer(d.poz, 0.03)
		var r := 1.2 if Veri.DUSMANLAR[d.tur].has("boss") else 0.42
		n.get_child(0).scale = Vector3(r, r * 0.4, r)
		n.get_child(1).scale = Vector3.ONE * r * clampf(1.0 - d.t, 0.02, 1.0)
	if _dikenler:
		_dikenler.position.y = -0.42 + 0.42 * z.diken_fazi()
	oda_g.guncelle(dt)
	if z.ag:
		OrtakGorunum.guncelle(self)
	_kapilar()
	_portal()
	_tanecikler()
	for i in range(_izlenen.size() - 1, -1, -1):
		var n: Node3D = _izlenen[i]
		if n.get_meta("k") != _kare:
			if n.has_meta("havuz"):
				n.visible = false
				if not _havuz.has(n.get_meta("havuz")):
					_havuz[n.get_meta("havuz")] = []
				_havuz[n.get_meta("havuz")].append(n)
			else:
				n.queue_free()
			_izlenen.remove_at(i)

func _oyuncu(o, _dt: float) -> void:
	var f: Figur = _dugum(o, func(): return Figur.yap(o.id, o.silah, o.kostum))
	if z.ag and OrtakGorunum.oyuncu(self, o, f):  # düşen ya da ayrılan arkadaş
		return
	if o.can <= 0.0:
		if not f.par.has("mezar"):
			for a in f.par: f.par[a].visible = false
			var m := _nesne("mezar")
			f.add_child(m)
			f.par["mezar"] = m
		return
	if f.get_meta("sid", -1) != int(o.silah.id):
		f.silah_tak(o.silah)
		f.set_meta("sid", int(o.silah.id))
	f.position = yer(o.poz)
	f.rotation.y = lerp_angle(f.rotation.y, _yon(o.bak), 0.5)
	f.visible = not (o.korunma > 0.0 and o.parla <= 0.0 and o.kac_t <= 0.0 and o.gizli <= 0.0 and fmod(z.t, 0.12) < 0.05) and o.gizli <= 0.0
	f.kahraman_anim({"faz": o.faz, "yuru": o.yuru, "saldiri": o.sal, "kombo": o.kombo, "siper": o.kalkan_t > 0.0})
	if o.kac_t > 0.0:
		f.rotation.x = 0.35
	else:
		f.rotation.x = 0.0
	f.parla(o.parla > 0.4)
	if not f.has_meta("sip"):
		var s := _yassi("kure", Color(1.0, 0.75, 0.35, 0.25))
		s.position.y = 0.6
		s.scale = Vector3.ONE * 0.82
		f.add_child(s)
		var g := _yassi("halka", Color("ffd34d"))
		g.position.y = 0.04
		f.add_child(g)
		f.set_meta("sip", s)
		f.set_meta("guc", g)
	var s2: MeshInstance3D = f.get_meta("sip")
	s2.visible = o.kalkan_t > 0.0 or o.kabuk
	s2.material_override.albedo_color = Color(1.0, 0.75, 0.35) if o.kalkan_t > 0.0 else Color(0.5, 0.85, 1.0)
	s2.material_override.albedo_color.a = 0.2 + minf(0.35, o.birikim / 100.0)
	var g2: MeshInstance3D = f.get_meta("guc")
	g2.visible = o.guc_t > 0.0
	g2.scale = Vector3.ONE * (0.55 + 0.05 * sin(z.t * 8.0))

func _dusman(d, dt: float) -> void:
	var f: Figur = _dugum(d, func(): return Figur.yap(d.tur))
	f.position = yer(d.poz)
	f.rotation.x = 0.0
	f.rotation.z = 0.0
	var hazir := clampf(d.td / 0.5, 0.0, 1.0) if d.durum in ["hazir", "tepin", "kukre"] else 0.0
	var b := 1.0
	if d.durum == "dogus":
		b = clampf(d.td / 0.3, 0.1, 1.0)
	f.scale = Vector3(1.0 + d.ez * 0.16, 1.0 - d.ez * 0.16, 1.0 + d.ez * 0.16) * b
	if d.azgin:
		f.scale *= 1.38
		if not f.has_meta("az"):
			var y := _yassi("halka", Color(1.0, 0.25, 0.3))
			y.position.y = 0.05
			f.add_child(y)
			var l := OmniLight3D.new()
			l.light_color = Color("ff4a4a")
			l.light_energy = 1.6
			l.omni_range = 2.2
			l.position.y = 0.8
			f.add_child(l)
			f.set_meta("az", y)
		f.get_meta("az").scale = Vector3.ONE * (0.5 + 0.05 * sin(z.t * 6.0))
	f.rotation.y = lerp_angle(f.rotation.y, _yon(d.bakis), 1.0 - exp(-12.0 * dt))
	var yuru := 1.0 if d.durum in ["yuru", "kos"] and d.sersem <= 0.0 else 0.0
	match d.tur:
		"buzcuk":
			f.position.y = absf(sin(d.t * 7.0)) * 0.16 * yuru
			f.yuru_anim(d.t * 14.0, yuru)
			f.par.govde.rotation.x = -0.35 * hazir if d.durum == "hazir" else (0.3 if d.durum == "dinlen" and d.td < 0.2 else 0.0)
		"kiragi":
			f.position.y = 0.06 + sin(d.t * 3.0) * 0.08
			f.kanat_anim(d.t, 11.0)
			f.par.govde.rotation.x = -0.4 * hazir
		"sarkit":
			f.yuru_anim(d.t * 12.0, yuru)
			if d.durum == "yuvarlan":
				f.par.govde.rotation.x += dt * 22.0
			else:
				f.par.govde.rotation.x = -0.25 * hazir
			f.position.x += sin(d.t * 60.0) * 0.03 * hazir
		"koca_boynuz":
			f.yuru_anim(d.t * (16.0 if d.durum == "kos" else 7.0), yuru * 0.7)
			var h := 0.0
			if d.durum == "hazir": h = 0.55 * hazir
			elif d.durum == "kos": h = 0.6
			elif d.durum == "sersem": h = 0.35 + sin(d.t * 5.0) * 0.1
			elif d.durum == "kukre": h = -0.5 * hazir
			f.par.bas.rotation.x = lerpf(f.par.bas.rotation.x, h, 0.2)
			f.rotation.x = 0.0
			if d.durum == "tepin":
				f.rotation.x = -0.32 * sin(PI * clampf(d.td / 0.7, 0.0, 1.0))
		_: _yeni_canavar(d, f, yuru, dt)
	dovus.canavar(d, f, dt)
	f.parla(d.parla > (0.8 if d.boss else 0.35), d.boss)
	_uyari(d, f)

## Eğrelti, Kızıltoprak ve Demirkale canavarlarının duruşları.
func _yeni_canavar(d, f: Figur, yuru: float, dt: float) -> void:
	if oda_g.canavar(d, f, yuru):
		return
	var td: float = d.td
	var h := clampf(td / 0.4, 0.0, 1.0)
	var y := func(ad: String, r: Vector3, k := 0.3):
		if f.par.has(ad):
			f.par[ad].rotation = f.par[ad].rotation.lerp(r, k)
	match d.tur:
		"cirpan":
			f.yuru_anim(d.t * 17.0, yuru)
			f.position.y = absf(sin(d.t * 8.5)) * 0.07 * yuru
			var u := 0.0
			if d.durum == "hazir": u = 0.45 * h
			elif d.durum == "atil":
				u = -0.35
				f.position.y = 0.42 * sin(PI * clampf(td / 0.28, 0.0, 1.0))
			y.call("govde", Vector3(u * 0.6, 0, 0))
			y.call("bas", Vector3(u, 0, sin(d.t * 3.0) * 0.1))
		"tukuren":
			f.yuru_anim(d.t * 11.0, yuru)
			y.call("bas", Vector3((-0.75 * h) if d.durum == "hazir" else (0.35 if td < 0.18 else 0.0), sin(d.t * 2.0) * 0.12, 0))
			f.par.govde.scale = Vector3.ONE * (1.0 + (0.14 * h if d.durum == "hazir" else 0.0))
		"taskafa":
			f.yuru_anim(d.t * (24.0 if d.durum == "yuvarlan" else 11.0), 1.0 if d.durum == "yuvarlan" else yuru)
			var u := 0.0
			if d.durum == "hazir": u = 0.3 + 0.15 * sin(d.t * 30.0)
			elif d.durum == "yuvarlan": u = 0.75
			y.call("bas", Vector3(u, 0, 0))
			y.call("govde", Vector3(u * 0.35, 0, 0))
		"yosunsirt":
			f.yuru_anim(d.t * (15.0 if d.durum == "kos" else 6.0), 0.6 if d.durum == "kos" else yuru * 0.55)
			var bu := 0.0
			if d.durum in ["kos", "hazirla"]: bu = 0.45
			elif d.durum == "kukre": bu = -0.5 * h
			elif d.durum == "sersem": bu = 0.4 + 0.1 * sin(d.t * 5.0)
			y.call("bas", Vector3(bu, 0, 0), 0.2)
			f.par.kuyruk.rotation.y = sin(d.t * 1.6) * 0.3
			if d.durum == "hazir": f.par.kuyruk.rotation.y = 1.1 * h
			elif d.durum == "savur":
				f.rotation.y += TAU * clampf(td / 0.42, 0.0, 1.0)
				f.par.kuyruk.rotation.y = -0.7
			f.par.govde.scale = Vector3.ONE * (1.0 + (0.07 * sin(td * 18.0) if d.durum == "spor" else 0.0))
		"kazgan":
			var goz: bool = not d.durum in ["gomulu", "gomulu_hazir"]
			for ad in f.par: f.par[ad].visible = goz or ad == "tumsek"
			f.par.tumsek.visible = not goz or td < 0.9
			f.par.tumsek.position.y = -0.04 + 0.05 * sin(d.t * 22.0)
			f.par.tumsek.rotation.y = d.t * 1.4
			if goz and d.durum == "dinlen":
				var c := clampf(td / 0.16, 0.0, 1.0)
				f.position.y = -0.8 * (1.0 - c) + 0.35 * sin(PI * clampf(td / 0.32, 0.0, 1.0)) - (0.9 * clampf((td - 1.7) / 0.2, 0.0, 1.0))
				f.par.kolL.rotation = Vector3(-2.2 + 1.7 * c + 0.3 * sin(d.t * 9.0), 0, 0)
				f.par.kolR.rotation = Vector3(-2.2 + 1.7 * c - 0.3 * sin(d.t * 9.0), 0, 0)
				f.par.tumsek.position.y -= f.position.y
		"akrep":
			f.position.y = absf(sin(d.t * 13.0)) * 0.025 * yuru
			f.par.kolL.rotation.y = 0.2 + sin(d.t * 5.0) * 0.18
			f.par.kolR.rotation.y = -0.2 - sin(d.t * 5.0 + 1.0) * 0.18
			y.call("kuyruk", Vector3((-0.5 * h) if d.durum == "hazir" else (0.45 if td < 0.2 else 0.0), 0, sin(d.t * 2.4) * 0.12))
		"cakil", "cakilcik":
			f.yuru_anim(d.t * (9.0 if d.tur == "cakil" else 16.0), yuru)
			var kk := 0.0
			if d.durum == "hazir": kk = -2.7 * h
			elif d.durum == "dinlen" and td < 0.4: kk = -0.5
			for ad in ["kolL", "kolR"]: f.par[ad].rotation.x = lerpf(f.par[ad].rotation.x, kk if kk != 0.0 else sin(d.t * 9.0 + (0.0 if ad == "kolL" else PI)) * 0.5 * yuru, 0.35)
			if d.tur == "cakilcik": f.position.y = absf(sin(d.t * 8.0)) * 0.1 * yuru
		"kum_ana":
			var dis: bool = d.durum in ["disarida", "dal", "sersem"]
			f.par.govde.visible = dis
			f.par.bas.visible = dis
			f.par.tumsek.rotation.y = d.t * 1.2
			f.par.tumsek.position.y = 0.03 * sin(d.t * 26.0) + (0.05 if not dis else -0.05)
			var c := 1.0
			if d.durum == "disarida": c = 1.0 - pow(1.0 - clampf(td / 0.3, 0.0, 1.0), 3.0)
			elif d.durum == "dal": c = 1.0 - clampf(td / 0.42, 0.0, 1.0)
			var sal := sin(d.t * 2.1)
			f.par.govde.position.y = 0.1 - 2.5 * (1.0 - c)
			f.par.bas.position = Vector3(sal * 0.16, 2.05 - 2.7 * (1.0 - c), 0.3 + 0.1 * sin(d.t * 1.7))
			f.par.govde.rotation = Vector3(0.05 * sin(d.t * 1.7), 0, -sal * 0.07)
			f.par.bas.rotation = Vector3(0.25 + 0.12 * sin(d.t * 3.3), 0, sal * 0.1)
		"muhafiz":
			f.yuru_anim(d.t * 10.0, yuru)
			f.par.kolL.rotation = Vector3(-1.2, -0.2, 0)
			var iter := 0.0
			var ka := Vector3(0.1, 0.42, 0.3)
			if d.durum == "hazir":
				iter = -0.35 * h
			elif d.durum == "dinlen":
				iter = 0.55 * (1.0 - clampf(td / 0.3, 0.0, 1.0))
				ka = Vector3(0.36, 0.34, 0.12)  # saldırıdan sonra kalkanı açık
			f.par.kalkan.position = f.par.kalkan.position.lerp(ka, 0.25)
			f.par.kolR.rotation = Vector3(-PI / 2 + 0.2, 0, 0)
			f.par.kolR.position.z = iter
			f.par.mizrak.rotation.x = PI / 2 - 0.2
		"nisanci":
			f.yuru_anim(d.t * 11.0, yuru)
			var nis := -PI / 2 if d.durum == "hazir" or td < 0.25 else -0.9
			y.call("kolR", Vector3(nis, 0.12, 0))
			y.call("kolL", Vector3(nis, -0.45, 0))
			f.par.yay.rotation.x = PI / 2
		"topcu":
			f.yuru_anim(d.t * 8.0, yuru)
			f.par.kolR.rotation.x = -0.5
			f.par.top.rotation.x = (-0.25 * h) if d.durum == "hazir" else (0.3 * maxf(0.0, 1.0 - td / 0.25))
			f.par.govde.rotation.x = 0.2 * h if d.durum == "hazir" else 0.0
		"civata":
			f.yuru_anim(d.t * (14.0 if d.durum == "kos" else 7.0), 0.7 if d.durum == "kos" else yuru * 0.6)
			f.par.kilic.rotation.x = PI / 2
			f.par.kolL.rotation = Vector3(sin(d.t * 7.0) * 0.3 * yuru, 0, 0.18)
			var kr := Vector3(-0.7 + sin(d.t * 7.0) * 0.1 * yuru, 0, -0.2)
			f.par.kolR.rotation_order = EULER_ORDER_YXZ
			var ters: float = -1.0 if d.sayac % 2 == 1 else 1.0
			match d.durum:
				"hazir": kr = Vector3(-PI / 2, -1.7 * ters * h, 0)
				"yorgun": kr = Vector3(-PI / 2 + 0.5 * h, 1.3, 0)
				"kos", "hazirla": kr = Vector3(-PI / 2, 0, 0)
				"top": f.par.kolL.rotation = Vector3(-2.4, 0, 0.2)
				"kukre":
					kr = Vector3(-2.9 * h, 0, 0)
					f.par.bas.rotation.x = -0.35 * h
				"don_hazir": kr = Vector3(-PI / 2, -1.2, 0)
				"don":
					kr = Vector3(-PI / 2, 0, 0)
					f.rotation.y = d.t * 17.0
				"sersem": f.par.bas.rotation.z = sin(d.t * 5.0) * 0.2
			if d.durum == "yuru":
				f.par.bas.rotation = Vector3.ZERO
			f.par.kolR.rotation = kr if d.durum == "hazir" else f.par.kolR.rotation.lerp(kr, 0.35)
			if d.durum in ["yuru", "kos", "don"] and z.rng.randf() < 0.12:
				z._parca(d.poz, 1, Color(0.8, 0.82, 0.9, 0.5), 30, 9, -260)

func _uyari(d, _f) -> void:
	if not d.isaret.is_empty():
		var i: Dictionary = d.isaret
		var q := clampf(d.td / maxf(0.05, i.sure), 0.12, 1.0)
		var w2 := _dugum(i, func(): return _yassi(i.tip, Color(1.0, 0.25, 0.2, 0.4))) as MeshInstance3D
		w2.material_override.albedo_color.a = 0.26 + 0.2 * q
		if i.tip == "disk":
			w2.scale = Vector3(i.r * q, 1, i.r * q)
			w2.position = yer(d.poz, 0.035)
		elif i.tip == "dilim":
			w2.scale = Vector3(i.r * q, 1, i.r * q)
			w2.rotation.y = _yon(d.hedef)
			w2.position = yer(d.poz, 0.035)
		else:
			w2.scale = Vector3(i.gen, 1, i.uz * q)
			w2.rotation.y = _yon(d.hedef)
			w2.position = yer(d.poz + d.hedef * i.uz * q * 32.0, 0.035)
		return
	if not d.durum in ["hazir", "tepin"] or not d.tur in ["buzcuk", "sarkit", "koca_boynuz", "taskafa", "cakilcik"]:
		return
	var ad: String = "disk" if d.tur in ["buzcuk", "cakilcik"] or d.durum == "tepin" else "serit"
	var w := _dugum(d.uyari, func(): return _yassi(ad, Color(1.0, 0.25, 0.2, 0.38))) as MeshInstance3D
	w.mesh = _yassi_mesh(ad)
	if ad == "disk":
		var r: float = 1.0 * clampf(d.td / 0.38, 0.2, 1.0) if d.durum == "hazir" else 2.1 * clampf(d.td / 0.7, 0.1, 1.0)
		w.scale = Vector3(r, 1, r)
		w.rotation.y = 0.0
		w.position = yer(d.poz, 0.03)
	else:
		var uz: float = (5.2 if d.tur in ["sarkit", "taskafa"] else 9.6) * clampf(d.td / 0.5, 0.2, 1.0)
		w.scale = Vector3(0.62 if d.tur in ["sarkit", "taskafa"] else 1.4, 1, uz)
		w.rotation.y = _yon(d.hedef)
		w.position = yer(d.poz + d.hedef * uz * 32.0, 0.03)

func _yassi_mesh(ad: String) -> Mesh:
	return _mesh["y_" + ad]

func _hayvan(h, dt: float) -> void:
	var f: Figur = _dugum(h, func(): return GelisimGorunum.hayvan(h.tur, h.seviye))
	var ucan: bool = h.tur in ["kul", "isil"]
	f.position = yer(h.poz, 0.1 * sin(z.t * 3.0) if ucan else 0.0)
	f.rotation.y = lerp_angle(f.rotation.y, _yon(h.bak), 1.0 - exp(-12.0 * dt))
	f.yuru_anim(h.faz, h.yuru)
	f.kanat_anim(z.t, 16.0 if h.tur == "kul" else 40.0)
	f.rotation.x = 0.0
	var v: float = clampf(h.vur_t / 0.3, 0.0, 1.0)
	match h.tur:
		"comar":
			f.position.y = 0.25 * sin(PI * v)
			f.par.bas.rotation.x = -0.5 * v
		"topuz":
			if v > 0.0: f.par.kuyruk.rotation.y = sin(v * TAU) * 1.2
			f.position.y = 0.3 * sin(PI * v)
		"kul": f.par.bas.rotation.x = -0.4 * v
		"isil": f.scale = Vector3.ONE * (1.0 + 0.2 * v) * GelisimGorunum.hayvan_boy(h.seviye)

## Ada tehlikesini azaltan kaynak: mangal, şifa çiçeği, su testisi ya da çan.
func _mangal(m) -> void:
	var tip: String = tema.kaynak
	var n := _dugum(m, func():
		var a := Node3D.new()
		a.add_child(_nesne(tip))
		var al: MeshInstance3D
		if tip == "mangal":
			al = _nesne("alev", false)
			al.position.y = 0.46
			al.material_override = _alev_malz()
		else:
			al = _nesne({"cicek": "cicek_acik", "testi": "testi_kirik", "can": "can_calan"}[tip])
		a.add_child(al)
		var l := OmniLight3D.new()
		l.light_color = tema.kaynak_isik
		l.omni_range = 5.6 if tip == "mangal" else 4.4
		l.omni_attenuation = 1.1
		l.position.y = 1.2
		a.add_child(l)
		var g := _yassi("disk", Color(tema.kaynak_isik, 0.07 if tip == "mangal" else 0.13))
		g.scale = Vector3(2.1, 1, 2.1)
		g.position.y = 0.025
		a.add_child(g)
		var h := _yassi("halka", tema.kaynak_isik)
		h.position.y = 0.06
		a.add_child(h)
		return a)
	n.position = yer(m.poz)
	var y: bool = m.yanik > 0.0
	n.get_child(0).visible = tip == "mangal" or not y
	for i in range(1, 5):
		n.get_child(i).visible = y
	if not y:
		return
	var al := n.get_child(1) as Node3D
	n.get_child(2).light_energy = (2.5 if tip == "mangal" else 1.3) + 0.35 * sin(z.t * 11.0) + 0.25 * sin(z.t * 17.3)
	var q := fmod(z.t * 0.8, 1.0)
	n.get_child(4).visible = tip != "mangal"
	n.get_child(4).scale = Vector3(2.1 * q + 0.01, 1, 2.1 * q + 0.01)
	n.get_child(4).material_override.albedo_color.a = 0.55 * (1.0 - q)
	match tip:
		"mangal":
			al.scale = Vector3(1.0 + 0.08 * sin(z.t * 9.0), 1.0 + 0.2 * sin(z.t * 13.0), 1.0)
			al.rotation.y = z.t * 2.0
		"cicek": al.scale = Vector3.ONE * (1.0 + 0.05 * sin(z.t * 3.0))
		"can": al.rotation.z = sin(z.t * 9.0) * 0.1 * clampf(m.yanik / 22.0, 0.0, 1.0)

func _alev_malz() -> StandardMaterial3D:
	if not _mesh.has("alevm"):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		_mesh["alevm"] = m
	return _mesh["alevm"]

func _sandik(s) -> void:
	var n := _dugum(s, func():
		var a := _nesne("sandik")
		var k := _nesne("sandik_kapak")
		k.position = Vector3(0, 0.41, -0.26)
		a.add_child(k)
		var b := _nesne("buz", false)
		b.material_override = _saydam(tema.kabuk_renk)
		a.add_child(b)
		return a)
	n.position = yer(s.poz)
	n.get_child(0).rotation.x = -1.9 * s.acik
	n.get_child(1).visible = s.buz > 0.0
	n.get_child(1).scale = Vector3.ONE * (0.6 + 0.4 * s.buz)

func _esya(e) -> void:
	var n := _dugum(e, func(): return _nesne({"altin": "altin", "kalp": "kalp", "elmas": "elmas", "simit": "yem"}[e.tur]), "esya_" + e.tur)
	n.position = yer(e.poz, 0.28 + 0.09 * absf(sin(z.t * 4.0 + e.poz.x)))
	n.rotation.y = z.t * 3.0 + e.poz.x
	n.scale = Vector3.ONE * (1.6 if e.tur == "elmas" else 1.0)

func _mermi(m) -> void:
	var tur: String = m.get("tur", "ok") if m.dost else m.get("tur", "buz")
	var n := _dugum(m, func():
		if tur == "dalga":
			var h := Node3D.new()
			for i in 3: h.add_child(_yassi("kavis", Color(0.55, 0.95, 0.88, 0.8)))
			return h
		return GelisimGorunum.mermi(self, m) if m.has("model") else _nesne("m_" + tur), "" if tur == "dalga" or m.has("model") else "mermi_" + tur)
	n.position = yer(m.poz, 0.5)
	n.scale = Vector3.ONE * float(m.get("boy", 1.0))
	if tur == "simit":
		n.rotation.y += 0.45
	else:
		n.rotation.y = _yon(m.hiz)
	if tur == "yildiz":
		n.rotation.z = z.t * 9.0
	elif tur == "dalga":
		for i in 3:
			var g: float = m.gen * S * 1.25 * (1.0 - i * 0.2)
			n.get_child(i).scale = Vector3(g, 1, g)
			n.get_child(i).position.z = -g * 0.5 - i * 0.16
			n.get_child(i).material_override.albedo_color.a = clampf(m.omur * 4.0, 0.0, 0.85)

func _kule(k) -> void:
	var n := _dugum(k, func():
		var a := _nesne("kule")
		var b := _nesne("kule_bas")
		b.position.y = 0.42
		a.add_child(b)
		return a)
	n.position = yer(k.poz)
	n.scale = Vector3.ONE * clampf(k.t / 0.25, 0.2, 1.0) * (1.0 if k.omur - k.t > 1.5 or fmod(z.t, 0.3) < 0.2 else 0.92)
	var b := n.get_child(0) as Node3D
	b.rotation.y = _yon(Vector2.from_angle(k.aci))
	b.position = Vector3(0, 0.42, 0) - b.basis.z * k.geri * 0.07

func _kapilar() -> void:
	for h in z.kapali:
		if z.muhur.has(h):
			continue
		if not _dekor.has(h):
			_dekor[h] = {"_n": null}
		_dugum(_dekor[h], func(): return _nesne(tema.kapi)).position = Vector3(h.x + 0.5, 0, h.y + 0.5)

func _portal() -> void:
	if z.portal == Vector2.INF:
		return
	if not _dekor.has("portal"):
		_dekor["portal"] = {"_n": null}
	var n := _dugum(_dekor["portal"], func():
		var h := Node3D.new()
		var s := _yassi("sutun", Color(1.0, 0.92, 0.6, 0.4))
		s.scale = Vector3(0.62, 4.0, 0.62)
		s.position.y = 2.0
		h.add_child(s)
		var d := _yassi("disk", Color("ffe9a8"))
		d.scale = Vector3(0.65, 1, 0.65)
		h.add_child(d)
		return h)
	n.position = yer(z.portal, 0.03)
	n.get_child(0).material_override.albedo_color.a = 0.35 + 0.1 * sin(z.t * 3.0)

func _etki(e) -> void:
	if GelisimGorunum.etki(self, e) or oda_g.etki(e):
		return
	var q := clampf(e.t / e.sure, 0.0, 1.0)
	var r: float = e.get("r", 0.0) * S
	if dovus.etki(e):
		return
	match e.tur:
		"dalga":
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("halka", e.renk))
				h.add_child(_yassi("disk", Color(e.renk, 0.3)))
				return h, "dalga" + (e.renk as Color).to_html())
			n.position = yer(e.poz, 0.12)
			for i in 2:
				n.get_child(i).scale = Vector3(r * q, 1.0 if i else r * 0.8, r * q)
				n.get_child(i).material_override.albedo_color.a = (1.0 - q) * (0.35 if i else 1.0)
		"kavis":
			var ren: Color = Color(1.0, 0.75, 0.35) if e.agir else e.get("renk", Color.WHITE)
			var n := _dugum(e, func(): return _yassi("kavis", ren), "kavis" + ren.to_html())
			n.position = yer(e.poz, 0.5)
			n.rotation = Vector3(0, _yon(Vector2.from_angle(e.aci)) + lerpf(-0.6, 0.5, q) * (-1.0 if e.ters else 1.0), PI if e.ters else 0.0)
			n.scale = Vector3.ONE * r
			n.material_override.albedo_color.a = 0.85 * (1.0 - q)
		"itis":
			var n := _dugum(e, func(): return _yassi("kavis", Color(1.0, 0.86, 0.6)), "itis")
			n.position = yer(e.poz + Vector2.from_angle(e.aci) * (24.0 * q - 16.0), 0.5)
			n.rotation.y = _yon(Vector2.from_angle(e.aci))
			n.scale = Vector3.ONE * r * 1.5
			n.material_override.albedo_color.a = 0.9 * (1.0 - q)
		"halka":
			var n := _dugum(e, func():
				var h := Node3D.new()
				for i in 30: h.add_child(_nesne("diken", false))
				return h)
			n.position = yer(e.poz)
			for i in 30:
				var d := n.get_child(i) as Node3D
				d.position = Vector3(cos(i * TAU / 30), 0, sin(i * TAU / 30)) * r * q
				d.scale = Vector3.ONE * (1.35 - q * 0.6)
		"havan":
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("halka", Color(1.0, 0.3, 0.22, 0.9)))
				h.add_child(_yassi("disk", Color(1.0, 0.25, 0.2, 0.3)))
				h.add_child(_nesne(e.model))
				return h)
			n.position = yer(e.poz, 0.04)
			n.get_child(0).scale = Vector3(r, r * 0.4, r)
			n.get_child(1).scale = Vector3(r * q + 0.01, 1, r * q + 0.01)
			var b0 := yer(e.bas, 0.9) - n.position
			n.get_child(2).position = b0.lerp(Vector3.ZERO, q) + Vector3(0, sin(PI * q) * (1.6 + b0.length() * 0.32), 0)
			n.get_child(2).rotation = Vector3(z.t * 7.0, z.t * 4.0, 0)
		"birikinti":
			var a := clampf(e.t * 6.0, 0.0, 1.0) * clampf((e.sure - e.t) * 1.5, 0.0, 1.0)
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("disk", e.renk))
				for i in 6: h.add_child(_yassi("kure", Color(e.renk, 0.8)))
				return h)
			n.position = yer(e.poz, 0.03)
			n.get_child(0).scale = Vector3(r * a + 0.01, 1, r * a + 0.01)
			n.get_child(0).material_override.albedo_color.a = 0.5 * a
			for i in 6:
				var g: float = fmod(z.t * 0.9 + i * 0.29, 1.0)
				var c := n.get_child(1 + i) as MeshInstance3D
				c.position = Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * r * 0.75 * sqrt((i + 0.5) / 6.0)
				c.scale = Vector3.ONE * (0.02 + g * 0.11)
				c.material_override.albedo_color.a = (1.0 - g) * a
		"ors", "yagmur", "ag", "fisek":
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("halka", Color(e.get("renk", Color("ffb84d")), 0.8)))
				h.add_child(_yassi("disk", Color(e.get("renk", Color("ffb84d")), 0.16)))
				if e.tur == "ors":
					h.add_child(_nesne("ors"))
				elif e.tur == "yagmur":
					for i in 16: h.add_child(_nesne("m_ok"))
				elif e.tur == "fisek":
					h.add_child(_nesne("fisek"))
				else:
					h.add_child(_yassi("kure", Color("f79ac6")))
				return h)
			n.position = yer(e.poz, 0.05)
			for i in 2: n.get_child(i).scale = Vector3(r, r * 0.3 if i == 0 else 1.0, r)
			if e.tur == "ors":
				var d := 1.0 - minf(1.0, e.t / 0.42)
				n.get_child(2).position.y = 9.0 * d * d
				n.get_child(2).scale = Vector3.ONE * 1.25
			elif e.tur == "yagmur":
				for i in 16:
					var f: float = z.t * 3.0 + i * 0.371
					var s := fmod(f, 1.0)
					var tn := floorf(f) + i * 17.0
					var ok := n.get_child(2 + i) as Node3D
					ok.position = Vector3(cos(tn * 2.4), 0, sin(tn * 2.4)) * r * sqrt(fmod(tn * 0.618, 1.0)) + Vector3(0, 6.0 * (1.0 - s), 0)
					ok.rotation = Vector3(PI / 2, 0, 0)
			else:
				var bas := yer(e.bas, 0.6) - n.position
				var y := func(u: float) -> Vector3: return bas.lerp(Vector3.ZERO, u) + Vector3(0, sin(PI * u) * (0.8 + bas.length() * 0.28), 0)
				var m := n.get_child(2) as Node3D
				var p1: Vector3 = y.call(q)
				var p2: Vector3 = y.call(minf(1.0, q + 0.05))
				m.position = p1
				if e.tur == "fisek" and p1.distance_to(p2) > 0.01:
					m.basis = Basis.looking_at(p1 - p2, Vector3.UP if absf((p1 - p2).normalized().y) < 0.98 else Vector3.RIGHT)
				elif e.tur == "ag":
					m.scale = Vector3.ONE * 0.16
		"dugum":
			var n := _dugum(e, func():
				var h := Node3D.new()
				for i in 3: h.add_child(_yassi("halka", Color("f79ac6")))
				for i in 6: h.add_child(_yassi("serit", Color("f79ac6")))
				return h)
			n.position = yer(e.poz, 0.08)
			for i in 3: n.get_child(i).scale = Vector3(r * (i + 1) / 3.0, r * 0.35, r * (i + 1) / 3.0)
			for i in 6:
				n.get_child(3 + i).scale = Vector3(0.05, 1, r * 2.0)
				n.get_child(3 + i).rotation.y = i * PI / 6
			for c in n.get_children(): c.material_override.albedo_color.a = 0.8 * (1.0 - q)
		"kalay":
			var a := clampf(e.t * 5.0, 0.0, 1.0) * clampf((e.sure - e.t) * 2.0, 0.0, 1.0)
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("disk", Color(0.82, 0.85, 0.93, 0.85)))
				h.add_child(_yassi("halka", Color(1.0, 0.6, 0.3)))
				for i in 10: h.add_child(_yassi("kure", Color(1.0, 0.6, 0.3, 0.9)))
				return h)
			n.position = yer(e.poz, 0.05)
			for i in 2:
				n.get_child(i).scale = Vector3(r * a + 0.01, 1.0 if i == 0 else r * 0.3, r * a + 0.01)
				n.get_child(i).material_override.albedo_color.a = 0.85 * a
			for i in 10:
				var b: float = fmod(z.t * 1.2 + i * 0.37, 1.0)
				var c := n.get_child(2 + i) as MeshInstance3D
				c.position = Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * r * a * sqrt((i + 0.5) / 10.0) * 0.9
				c.scale = Vector3.ONE * (0.03 + b * 0.16)
				c.material_override.albedo_color.a = (1.0 - b) * a
		"taksim", "kuyu", "makara", "tutulma":
			var renk: Color = {"taksim": Color("5cd9cc"), "kuyu": Color("8a5cff"), "makara": Color("f79ac6"), "tutulma": Color("ffd34d")}[e.tur]
			var n := _dugum(e, func():
				var h := Node3D.new()
				h.add_child(_yassi("disk", Color(renk, 0.17)))
				for i in 4: h.add_child(_yassi("halka", renk))
				if e.tur == "kuyu": h.add_child(_yassi("kure", Color(0.08, 0.04, 0.2, 0.95)))
				return h)
			n.position = yer(e.poz, 0.06)
			n.get_child(0).scale = Vector3(r, 1, r)
			for i in 4:
				var g: float = fmod(z.t * (0.7 if e.tur != "kuyu" else 1.1) + i * 0.25, 1.0)
				if e.tur == "kuyu": g = 1.0 - g
				n.get_child(1 + i).scale = Vector3(r * g + 0.01, r * 0.35, r * g + 0.01)
				n.get_child(1 + i).material_override.albedo_color.a = 0.75 * (1.0 - g if e.tur != "kuyu" else g * (1.0 - g) * 3.0)
			if e.tur == "kuyu":
				n.get_child(5).position.y = 0.55
				n.get_child(5).scale = Vector3.ONE * (0.26 + 0.04 * sin(z.t * 12.0))
		"sutun":
			var n := _dugum(e, func(): return _yassi("sutun", Color("fff0a8")))
			var w := 0.34 * (1.0 - q)
			n.scale = Vector3(w + 0.01, 8.0, w + 0.01)
			n.position = yer(e.poz, 4.0)
			n.material_override.albedo_color.a = 1.0 - q
		"zincir":
			var n := _dugum(e, func(): return _yassi("serit", Color("fff3b0")), "zincir")
			var a2 := yer(e.poz, 0.5)
			var b2 := yer(e.son, 0.5)
			n.position = (a2 + b2) / 2
			n.scale = Vector3(0.12 * (1.0 - q), 6.0, a2.distance_to(b2))
			n.rotation.y = _yon(e.son - e.poz)

func _tanecikler() -> void:
	var mm := _tanecik.multimesh
	var n := mini(z.parca.size(), 270)
	mm.visible_instance_count = n
	for i in n:
		var q = z.parca[i]
		var u: float = q.o / q.o0
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (q.b * S * (0.35 + 0.65 * u))), yer(q.p, maxf(0.04, q.y))))
		mm.set_instance_color(i, Color(q.c, q.c.a * minf(1.0, u * 1.6)))
