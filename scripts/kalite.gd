class_name Kalite
## Görüntü ayarları (kalite düzeyi, pencere, kare sınırı, uyarı renkleri) ve başarım yardımcıları.

# ---------- ayarlar ----------
## Kalite düzeyi (ayar.kalite): 0 düşük, 1 orta, 2 yüksek. ayar.yuksek eski kodun baktığı kısa yoldur (kalite >= 1).
const OLCEKLER := [0.5, 0.65, 0.75, 0.85, 1.0]
const KARELER := [0, 30, 60, 90, 120, 144]
static var _kontur: Material
static var _sahne: WeakRef

static func duzey() -> int:
	return int(Kayit.veri.ayar.get("kalite", 2))

static func duzey_sec(n: int) -> void:
	Kayit.veri.ayar.kalite = n
	Kayit.veri.ayar.yuksek = n >= 1
	uygula()

## Pencere, kare sınırı, çözünürlük ölçeği ve malzemeler. Oyun açılırken ve ayar değişince çağrılır.
static func uygula(pencere := true) -> void:
	var a: Dictionary = Kayit.veri.ayar
	var kok := (Engine.get_main_loop() as SceneTree).root
	kok.scaling_3d_scale = clampf(float(a.get("olcek", 1.0)), 0.4, 1.0)
	var m := Kalip.malzeme()
	if _kontur == null:
		_kontur = m.next_pass
	m.next_pass = _kontur if duzey() >= 1 else null
	RenderingServer.directional_shadow_atlas_set_size(2048 if duzey() >= 2 else 1024, true)
	var g = _sahne.get_ref() if _sahne else null
	if g != null:
		_sahne_ayarla(g)
	if not pencere or DisplayServer.get_name() == "headless":
		return
	Engine.max_fps = int(a.get("kare", 0))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if a.get("vsync", true) else DisplayServer.VSYNC_DISABLED)
	var tam: bool = a.get("tam_ekran", false)
	if tam != (kok.mode == Window.MODE_FULLSCREEN):
		kok.mode = Window.MODE_FULLSCREEN if tam else Window.MODE_WINDOWED

static func tam_ekran_degis() -> void:
	Kayit.veri.ayar.tam_ekran = not (Engine.get_main_loop() as SceneTree).root.mode == Window.MODE_FULLSCREEN
	Kayit.kaydet()
	uygula()

## 3B sahne kurulunca çağrılır (gorunum, kamp, harita); ışığı, parıltıyı, parçacıkları düzeye göre ayarlar.
static func sahne(kok: Node3D) -> void:
	_sahne = weakref(kok)
	_sahne_ayarla(kok)

static func _sahne_ayarla(kok: Node3D) -> void:
	var d := duzey()
	if kok.is_inside_tree():
		kok.get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][d]
	for n in kok.get_children() + (kok.get("_dunya").get_children() if kok.get("_dunya") else []):
		if n is WorldEnvironment:
			if not n.has_meta("isima"):
				n.set_meta("isima", n.environment.glow_intensity)
			n.environment.glow_enabled = d >= 2
		elif n is DirectionalLight3D:
			n.shadow_enabled = d >= 1
		elif n is CPUParticles3D:
			if not n.has_meta("adet"):
				n.set_meta("adet", n.amount)
			var adet: int = maxi(1, int(int(n.get_meta("adet")) * [0.34, 0.67, 1.0][d]))
			if n.amount != adet:
				n.amount = adet
	if kok.get("_sis"):
		kok.get("_sis").visible = d >= 1

## Renk körü dostu uyarılar: yerdeki kırmızı işaretler koyu mavi, çerçeveleri sarı olur (gorunum._yassi çağırır).
static func uyari(r: Color) -> Color:
	if not Kayit.veri.ayar.get("uyari_rengi", false) or r.s < 0.6 or r.v < 0.7 or (r.h > 0.055 and r.h < 0.94):
		return r
	return Color(1.0, 0.95, 0.25, 1.0) if r.a > 0.7 else Color(0.08, 0.26, 1.0, minf(1.0, r.a * 1.15))

const PARSEL := 20.0  # dekor parselinin kenarı (kare)

const GOLGESIZ := ["ot", "nilufer", "saz", "sarmasik", "sarkit_buz"]  # gölgesi zaten görünmeyen ince dekor

## {ad: [Transform3D]} listesini parsellere böler: [[ad, [Transform3D]], ...]
static func dekor_bol(d: Dictionary) -> Array:
	var c := []
	for ad in d:
		if not d[ad] is Array:
			continue
		var b := {}
		for x in d[ad]:
			var p := Vector2i(floori(x.origin.x / PARSEL), floori(x.origin.z / PARSEL))
			if not b.has(p):
				b[p] = []
			b[p].append(x)
		for p in b:
			c.append([ad, b[p]])
	return c

## Aynı modelin kopyalarını tek çağrıda çizen düğüm; ornek yalnızca ağı ve malzemesi için kullanılır, sonra silinir.
static func coklu(ornek: MeshInstance3D, yer: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = ornek.mesh
	mm.instance_count = yer.size()
	for i in yer.size():
		mm.set_instance_transform(i, yer[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = ornek.material_override
	ornek.free()
	return n

# ---------- ısıtma ----------
## Zindan açılırken perde daha kapalıyken adanın bütün figür, mermi ve etki ağlarını kurar, malzemelerini birkaç kare
## görünmeyecek kadar küçük çizdirir; ilk dövüşte gölgelendirici derleme ve ağ kurma takılması olmaz.
const ISIT_MODEL := ["alev", "altin", "kalp", "elmas", "yem", "sandik", "sandik_kapak", "buz", "mezar", "kule", "kule_bas", "tuzak", "diken", "ors", "fisek", "m_ok", "m_percin", "m_igne", "m_simit", "m_yildiz", "m_ates", "m_buz", "m_kaya", "m_gulle", "m_tukuruk", "m_bolt", "m_igneli"]
static func isit(g) -> void:
	var h := Node3D.new()
	var b: Dictionary = Veri.BOLGELER[g.z.bolge]
	var l := []
	for t in b.havuz + b.havuz2 + [b.boss, b.ara]:
		if not l.has(t):
			l.append(t)
	for t in l:
		var f := Figur.yap(t)
		f.parla(true)
		h.add_child(f)
	for ad in ISIT_MODEL + [g.tema.kapi]:
		h.add_child(g._nesne(ad))
	for ad in ["disk", "halka", "serit", "sutun", "kure", "dilim", "kavis"]:
		h.add_child(g._yassi(ad, Color(1, 1, 1, 0.3)))
	var d: MeshInstance3D = g._yassi("disk", Color(1, 1, 1, 0.3))
	d.material_override.no_depth_test = true
	h.add_child(d)
	for m in [g._kristal_malz(), g._alev_malz(), Kalip.malzeme(false)]:
		var n: MeshInstance3D = g._nesne("altin")
		n.material_override = m
		h.add_child(n)
	h.scale = Vector3.ONE * 0.004
	h.position = g._hedef
	g.add_child(h)
	for i in 4:
		await g.get_tree().process_frame
		if not is_instance_valid(h):
			return
	h.queue_free()
