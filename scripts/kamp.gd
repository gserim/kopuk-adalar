extends Node3D
## Yürünen kamp adası. Seçili kahramanla dolaşılır, E ile istasyonlarla konuşulur, ekranları kampın üstünde açılır.
## Yeni istasyon (hikâye kişisi, kupa köşesi...) eklemek için ISTASYONLAR'a satır ekle ya da dışarıdan
## ek_istasyonlar.append({...}) de. Boş arsalar: BOS_YERLER.

signal harita

## id, ad: E yazısında görünen. fig: KampModel kişisi ("" ise kişi yok). poz: kişinin/konuşma noktasının yeri (x, z).
## yapi: KampModel.yapi adı ("" olabilir), yapi_poz, aci (derece). engel: [x, z, yarıçap] listesi.
## ekran: EKRANLAR anahtarı, "harita" ya da "" (yalnızca konuşur). selam: yaklaşınca, tanis: ilk konuşmada.
## İsteğe bağlı: kosul (Callable -> bool), kur (Callable(Node3D)) ile kendi modelini ekleme, yazi (sayı balonu, Callable -> String).
const ISTASYONLAR := [
	{"id": "demirci", "ad": "Demirci", "kisi": "Nalan Usta", "fig": "k_nalan", "poz": Vector2(-4.7, -1.5), "aci_kisi": 35.0, "yapi": "demirhane", "yapi_poz": Vector2(-6.4, -3.3), "aci": 26.0, "ekran": "demirci",
		"engel": [[-6.9, -4.1, 1.2], [-5.6, -3.1, 0.75], [-5.2, -4.2, 0.7], [-7.7, -2.5, 0.4]],
		"selam": ["Getir bakalım, ne körelmiş?", "Çekiç sesi bu kampın kalbi.", "Hurdanı atma, bana lazım."],
		"tanis": ["Ben Nalan. Bu örsü üç adadan sürükledim, buradan bir yere gitmem.", "Altın getir, silahını döveyim. İşine yaramayanı parçala, hurdası da işe yarar."]},
	{"id": "iksir", "ad": "İksirci", "kisi": "Dibek Dede", "fig": "k_dibek", "poz": Vector2(-2.0, -4.3), "aci_kisi": 10.0, "yapi": "iksirhane", "yapi_poz": Vector2(-3.3, -5.9), "aci": 14.0, "ekran": "iksir",
		"engel": [[-3.3, -6.0, 1.35], [-1.9, -5.7, 0.45]],
		"selam": ["Kokusuna bakma, işine bak evlat.", "Bu sefer patlamadı, iyiye işaret.", "Kaynamayan kazan dert kaynatır."],
		"tanis": ["Hoş geldin evlat. Bu kazanın içinde oturuyorum, kışın sıcak oluyor.", "Şişelerimi kemerine tak. Zindanda 1 ve 2 ile içersin, içmediğin sende kalır."]},
	{"id": "yetenek", "ad": "Anı Ağacı", "kisi": "", "fig": "", "poz": Vector2(1.0, -4.4), "yapi": "ani_agaci", "yapi_poz": Vector2(1.0, -6.0), "aci": 0.0, "ekran": "yetenek",
		"engel": [[1.0, -6.0, 0.75]], "selam": ["Her ip, öğrenilmiş bir şeyi hatırlatıyor."], "tanis": []},
	{"id": "market", "ad": "Çerçi", "kisi": "Çerçi Memiş", "fig": "k_memis", "poz": Vector2(3.4, -3.6), "aci_kisi": -10.0, "yapi": "pazar", "yapi_poz": Vector2(4.9, -4.5), "aci": -16.0, "ekran": "market",
		"engel": [[4.3, -4.4, 0.75], [5.5, -4.7, 0.75]],
		"selam": ["Kutu dedim mi içi sürprizli olacak!", "Dört ada gezdim, böyle tezgâh görmedim.", "Pazarlık yok, muhabbet bedava."],
		"tanis": ["Memiş derler, sırtımda dükkân taşırım. İçinde ne var, ben de bilmem.", "Kutuları altınla da elmasla da açarsın. Elmas dediğin canavarlardan çıkar, başka yerde satılmaz."]},
	{"id": "hayvan", "ad": "Hayvan Bakıcısı", "kisi": "Pıtır", "fig": "k_pitir", "poz": Vector2(5.6, -0.5), "aci_kisi": -40.0, "yapi": "agil", "yapi_poz": Vector2(7.4, -1.0), "aci": -24.0, "ekran": "hayvan",
		"engel": [[7.0, -2.3, 0.7], [8.2, -1.6, 0.7], [8.7, -0.4, 0.5]],
		"selam": ["Kaşı kulağının arkasını, seni bırakmaz!", "Bugün üç kere güldüler bana.", "Büyüyünce daha çok yiyorlar..."],
		"tanis": ["Ben Pıtır! Hayvanlar beni ablaları sanıyor.", "Elmasla büyüyorlar. Beşinci ve onuncu seviyede bambaşka oluyorlar, görürsün!"]},
	{"id": "kahramanlar", "ad": "Yoldaş Ateşi", "kisi": "", "fig": "", "poz": Vector2(0.0, 1.95), "yapi": "ocak", "yapi_poz": Vector2(0.0, 0.5), "aci": 0.0, "ekran": "kahramanlar", "r": 1.35,
		"engel": [[0.0, 0.5, 0.8]], "selam": ["Ateş sıcak, yer çok. Kim geliyor yola?"], "tanis": []},
	{"id": "harita", "ad": "Köprücü, haritaya geç", "kisi": "Sakine Kaptan", "fig": "k_sakine", "poz": Vector2(-6.5, 3.6), "aci_kisi": 60.0, "yapi": "kopru_kapisi", "yapi_poz": Vector2(-8.3, 3.0), "aci": 68.0, "ekran": "harita",
		"engel": [[-8.6, 2.2, 0.4], [-8.0, 3.8, 0.4]],
		"selam": ["Halatlar sağlam, yol açık.", "Rüzgâr dönmeden geç hadi.", "Hangi adaya bağlayayım?"],
		"tanis": ["Kaptanım ama gemim yok, köprülerim var. Dört adayı bu halatlar tutuyor.", "Hazır olunca söyle, seni istediğin adaya geçireyim."]},
]
const EKRANLAR := {"demirci": "res://scripts/demirci.gd", "iksir": "res://scripts/iksir.gd", "hayvan": "res://scripts/hayvan_ekrani.gd", "yetenek": "res://scripts/yetenek.gd", "market": "res://scripts/market.gd", "kahramanlar": "res://scripts/kahramanlar.gd"}
## Biten adaların kampa getirdikleri: yer, dönüş, yaklaşınca çıkan yazı
const ANILAR := {
	"ayaz": [Vector2(-8.3, -0.3), 20.0, "Ayaz'dan kalma buz. İçindeki ışık hiç sönmedi."],
	"egrelti": [Vector2(-5.9, -6.0), 0.0, "Eğrelti'nin sporlarından bitti, sulayan yok."],
	"kizil": [Vector2(7.6, 3.0), -20.0, "Kızıltoprak testileri. Suyu hep serin."],
	"demirkale": [Vector2(7.5, -4.7), -28.0, "Demirkale'nin çanı. Artık yalnızca yemeğe çağırıyor."],
}
const BOS_YERLER := [Vector2(4.6, 5.0), Vector2(-3.4, 5.9), Vector2(1.2, 6.6)]
const SOZLER := {
	"toka": ["Nalan Usta çekicime laf etti yine."], "yelda": ["Rüzgâr doğudan, ok atılmaz şimdi."], "bakrac": ["Bu tencere üç yemek, iki boss gördü."],
	"fitil": ["Ateşe fazla yaklaşmayayım, ceplerim dolu."], "cark": ["Fenerlerden biri 3 saniye geç yanıyor."], "nefes": ["Dinle, ateşin de bir makamı var."],
	"ilmek": ["Çadırın söküğünü diktim, haberin olsun."], "susam": ["Aç aç yola çıkılmaz, al bir tane."], "poyraz": ["Dağda ateş yakmazdık. Burası daha iyi."], "zuhre": ["Bu gece yıldızlar bizden yana."],
}
const YAPI := 10.5  # adanın yarı genişliği (x)
const DERIN := 8.8  # yarı derinliği (z)
const HIZ := 4.4

static var ek_istasyonlar: Array = []
static var _son_yer := Vector2(-1.6, 3.6)
static var _mesh := {}
var t := 0.0
var poz := Vector2.ZERO  # (x, z)
var hiz := Vector2.ZERO
var yon := Vector2(0, 1)
var _zip := -1.0
var _faz := 0.0
var _yuru := 0.0
var _adim := 0.0
var _dunya: Node3D
var _kam: Camera3D
var _kahraman: Figur
var _hayvan: Figur
var _hayvan_poz := Vector2.ZERO
var _hayvan_faz := 0.0
var _kisiler := {}  # istasyon id -> Figur
var _ist: Array = []  # bu ziyarette görünen istasyonlar
var _oturan := {}  # kahraman id -> Figur
var _gezen := {}  # yanında olmayan hayvanlar
var _degisen: Node3D  # ilerlemeyle değişen her şey
var _engel: Array = []
var _alev: MeshInstance3D
var _isik: OmniLight3D
var _korluk: OmniLight3D
var _kat: CanvasLayer
var _ui: Control
var _ekran: Control
var _konusma: PanelContainer
var _satir: Array = []
var _satir_yazi: Label
var _yakin := {}  # yanında durulan istasyon
var _balon := {}  # {k: anahtar, m: metin, t: süre}
var _sira := {}

static func istasyonlar() -> Array:
	return (ISTASYONLAR + ek_istasyonlar).filter(func(s): return not s.has("kosul") or s.kosul.call())

func _ready() -> void:
	poz = _son_yer
	_ist = istasyonlar()
	_dunya = Node3D.new()
	add_child(_dunya)
	_isik_kur()
	_zemin()
	_yapilar()
	_degisen = Node3D.new()
	_dunya.add_child(_degisen)
	_arayuz()
	kur()
	Kalite.sahne(self)
	_kamera(1.0)
	Ses.ortam(0.2, 0.3)

# ---------- sahne ----------
func _isik_kur() -> void:
	var we := WorldEnvironment.new()
	var e := Portre.ortam(Color.BLACK)
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://golge/gok.gdshader")
	e.sky.sky_material = sm
	e.sky.radiance_size = Sky.RADIANCE_SIZE_32
	e.ambient_light_color = Color("9a8fd0")
	e.ambient_light_energy = 0.62
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 0.92
	e.tonemap_white = 5.0
	if Kayit.veri.ayar.yuksek:
		e.glow_enabled = true
		e.glow_intensity = 0.55
		e.glow_hdr_threshold = 1.0
	we.environment = e
	_dunya.add_child(we)
	get_viewport().msaa_3d = Viewport.MSAA_4X if Kayit.veri.ayar.yuksek else Viewport.MSAA_DISABLED
	var g := DirectionalLight3D.new()
	g.rotation_degrees = Vector3(-42, -40, 0)
	g.light_color = Color("ffcf9e")
	g.light_energy = 0.85
	g.shadow_enabled = Kayit.veri.ayar.yuksek
	g.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	g.directional_shadow_max_distance = 30.0
	g.shadow_opacity = 0.7
	_dunya.add_child(g)
	_kam = Camera3D.new()
	_kam.fov = 38
	_kam.far = 80
	_dunya.add_child(_kam)

func _koy(ad: String, kur_: Callable, ust: Node3D = null, kontur := true) -> MeshInstance3D:
	if not _mesh.has(ad):
		_mesh[ad] = (kur_.call() as Kalip).bitir()
	var m := MeshInstance3D.new()
	m.mesh = _mesh[ad]
	m.material_override = Kalip.malzeme(kontur)
	(ust if ust else _dunya).add_child(m)
	return m

static func _isikli(renk_enerji := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color(renk_enerji, renk_enerji, renk_enerji)
	return m

func _zemin() -> void:
	_koy("zemin", func():
		var k := Kalip.new()
		var ot := Color("86a655"); var tas := Color("73564c")
		k.ekle("silindir", Vector3(0, -0.25, 0), Vector3(YAPI, 0.5, DERIN), ot)
		for i in 46:  # kenardaki ot kümeleri köşeli diski gizler
			var a := i * TAU / 46
			k.kure(Vector3(cos(a) * YAPI * 0.99, -0.2, sin(a) * DERIN * 0.99), Vector3(0.85, 0.24 + 0.07 * (i % 3), 0.75), ot.darkened(0.05 * (i % 4)))
		for i in 6:  # altta sarkan kaya
			var u := i / 5.0
			var n := 14 - i * 2 if i < 5 else 1
			for j in n:
				var a := j * TAU / n + i * 0.6
				k.kaya(Vector3(cos(a) * YAPI * lerpf(0.82, 0.0, u), -2.45 - u * 5.0, sin(a) * DERIN * lerpf(0.82, 0.0, u)), Vector3(2.4, 1.7, 2.2) * lerpf(1.0, 0.75, u), tas.darkened(0.1 * u + 0.05 * (j % 3)), i * 5 + j)
		return k)
	_koy("yol", func():  # düz lekeler: konturu yok
		var k := Kalip.new()
		var top := Color("c9a878")
		var r := RandomNumberGenerator.new()
		r.seed = 8
		for i in 34:
			var a := r.randf() * TAU
			var u := sqrt(r.randf()) * 0.9
			k.ekle("silindir", Vector3(cos(a) * YAPI * u, 0.0, sin(a) * DERIN * u), Vector3(r.randf_range(0.5, 1.5), 0.012 + i * 0.0006, r.randf_range(0.4, 1.0)), Color("91b05c") if i % 2 else Color("7d9f50"))
		k.ekle("silindir", Vector3(0, 0, 0.5), Vector3(3.3, 0.066, 2.9), top)
		for s in ISTASYONLAR:
			if s.id == "kahramanlar":
				continue
			for i in 9:
				var p: Vector2 = Vector2(0, 0.5).lerp(s.poz, 0.3 + i * 0.09)
				k.ekle("silindir", Vector3(p.x + sin(i * 1.7 + p.y) * 0.14, 0, p.y), Vector3(0.62, 0.046 + 0.0016 * i, 0.5), top.darkened(0.035 * (i % 2)))
		return k, null, false).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_koy("bitki", func():
		var k := Kalip.new()
		for q in [[-9.0, -2.6, 1.1], [-8.4, -4.6, 0.95], [-4.6, -7.5, 1.0], [-0.9, -7.8, 1.15], [3.3, -7.4, 1.0], [5.9, -6.6, 0.95], [9.3, 1.2, 0.95], [-9.3, 5.0 - 3.6, 0.8]]:
			KampModel._agac(k, Vector3(q[0], 0, q[1]), q[2], [Color("7fae52"), Color("5f9a5c"), Color("a8b04e")][int(absf(q[0])) % 3], int(q[0]))
		var r := RandomNumberGenerator.new()
		r.seed = 21
		for i in 90:
			var a := r.randf() * TAU
			var u := r.randf_range(0.5, 0.95)
			var p := Vector3(cos(a) * YAPI * u, 0, sin(a) * DERIN * u)
			if i % 3:
				for j in 3: k.kristal(p + Vector3((j - 1) * 0.07, 0.09, 0), 0.03, 0.2 + 0.05 * (j % 2), Color("6f9648"), Vector3(0, 0, -(j - 1) * 18))
			else:
				k.kristal(p + Vector3(0, 0.08, 0), 0.02, 0.16, Color("5c8a44")).ekle("kristal", p + Vector3(0, 0.2, 0), Vector3(0.075, 0.07, 0.075), [Color("ff8aa8"), Color("ffe08a"), Color("c9a2ff"), Color("ffffff")][i % 4], Vector3(180, 0, 0))
		return k)
	var mm := MultiMesh.new()  # bulut denizi
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var s := SphereMesh.new()
	s.radius = 1.0; s.height = 2.0; s.radial_segments = 14; s.rings = 7
	mm.mesh = s
	mm.instance_count = 260
	var r := RandomNumberGenerator.new()
	r.seed = 15
	for i in 260:
		var b := r.randf_range(1.0, 2.6)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(b * 1.8, b * 0.5, b)), Vector3(r.randf_range(-30, 30), r.randf_range(-7.5, -5.0), r.randf_range(-34, 14))))
		mm.set_instance_color(i, Color("f6c3b4").lerp(Color("b99ad0"), r.randf()))
	var bu := MultiMeshInstance3D.new()
	bu.multimesh = mm
	bu.material_override = Kalip.malzeme(false)
	bu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bu.name = "bulut"
	_dunya.add_child(bu)
	# ateş
	_alev = _koy("alev", func(): return Kalip.new().koni(Vector3(0, 0.36, 0), 0.27, 0.8, Color("ff7a1f")).koni(Vector3(0.16, 0.24, 0.06), 0.17, 0.52, Color("ff9a2b")).koni(Vector3(-0.14, 0.2, 0.05), 0.15, 0.44, Color("ff9a2b")).koni(Vector3(0, 0.22, 0.09), 0.16, 0.48, Color("ffe36b")), null, false)
	_alev.material_override = _isikli()
	_alev.position = Vector3(0, 0.22, 0.5)
	_alev.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_isik = OmniLight3D.new()
	_isik.light_color = Color("ff9a4a")
	_isik.omni_range = 6.5
	_isik.position = Vector3(0, 1.3, 0.6)
	_dunya.add_child(_isik)
	_korluk = OmniLight3D.new()  # demirhane ocağı
	_korluk.light_color = Color("ff7a3a")
	_korluk.omni_range = 2.6
	_korluk.position = Vector3(-6.75, 0.8, -3.0)
	_dunya.add_child(_korluk)

func _yapilar() -> void:
	for s in _ist:
		if s.get("yapi", "") != "":
			var m := _koy("y_" + s.yapi, func(): return KampModel.yapi(s.yapi))
			m.position = Vector3(s.yapi_poz.x, 0, s.yapi_poz.y)
			m.rotation_degrees.y = s.get("aci", 0.0)
		if s.has("kur"):
			var d := Node3D.new()
			d.position = Vector3(s.poz.x, 0, s.poz.y)
			_dunya.add_child(d)
			s.kur.call(d)
		if s.get("fig", "") != "":
			var f := KampModel.kisi(s.fig)
			f.position = Vector3(s.poz.x, 0, s.poz.y)
			f.rotation_degrees.y = s.get("aci_kisi", 0.0)
			f.set_meta("aci", s.get("aci_kisi", 0.0))
			f.scale = Vector3.ONE * (1.08 if s.fig != "k_pitir" else 0.88)
			_dunya.add_child(f)
			_kisiler[s.id] = f

## İlerlemeyle değişen kısım: kahraman, hayvan, ateş başındakiler, ada anıları, fenerler. Ekran kapanınca yenilenir.
func kur() -> void:
	for c in _degisen.get_children():
		_degisen.remove_child(c)
		c.queue_free()
	_oturan.clear()
	_gezen.clear()
	_engel = []
	for s in _ist:
		_engel.append_array(s.get("engel", []))
		if s.get("fig", "") != "":
			_engel.append([s.poz.x, s.poz.y, 0.42])
	var id: String = Kayit.veri.secili
	_kahraman = Figur.yap(id, Kayit.silahi(id))
	_degisen.add_child(_kahraman)
	_hayvan = null
	if Kayit.veri.hayvan != "":
		_hayvan = GelisimGorunum.hayvan(Kayit.veri.hayvan, Gelisim.hayvan_seviyesi(Kayit.veri.hayvan))
		_degisen.add_child(_hayvan)
		_hayvan_poz = poz + Vector2(-0.8, 0.3)
	var i := 0
	for h in Kayit.veri.hayvanlar:
		if h != Kayit.veri.hayvan:
			var f := GelisimGorunum.hayvan(h, Gelisim.hayvan_seviyesi(h))
			f.position = Vector3(6.6 + i * 0.75, 0, -0.75 + 0.45 * (i % 2))
			_degisen.add_child(f)
			_gezen[h] = f
			i += 1
	# ateş başı: açılmış öbür kahramanlar kütüklerde oturur (ön taraf oyuncuya boş kalır)
	var l: Array = Kayit.veri.acik.filter(func(q): return q != id)
	var kutuk: Array[Transform3D] = []
	for j in l.size():
		var u := (j + 0.5) / maxf(l.size(), 5.0) if l.size() >= 5 else 0.5 + (j - (l.size() - 1) / 2.0) * 0.2
		var a := PI * lerpf(-1.16, 0.16, u)
		var p := Vector2(cos(a) * 2.45, 0.5 + sin(a) * 2.1)
		var bak := atan2(-p.x, 0.5 - p.y)
		kutuk.append(Transform3D(Basis(Vector3.UP, bak), Vector3(p.x, 0, p.y)))
		var f := Figur.yap(l[j])
		f.position = Vector3(p.x, 0.1, p.y)
		f.rotation.y = bak
		_degisen.add_child(f)
		_oturan[l[j]] = f
		_engel.append([p.x, p.y, 0.5])
	_degisen.add_child(Kalite.coklu(_koy("kutuk", func(): return Kalip.new().boru(Vector3(0, 0.13, 0), 0.17, 0.72, Color("8a5a3c"), Vector3(0, 0, 90)).boru(Vector3(0.365, 0.13, 0), 0.135, 0.02, Color("e0b98a"), Vector3(0, 0, 90)).boru(Vector3(-0.365, 0.13, 0), 0.135, 0.02, Color("e0b98a"), Vector3(0, 0, 90))), kutuk))
	for ada in ANILAR:
		if Gelisim.ada_bitti(ada):
			var q: Array = ANILAR[ada]
			var m := _koy("a_" + ada, func(): return KampModel.yapi("ani_" + ada), _degisen)
			m.position = Vector3(q[0].x, 0, q[0].y)
			m.rotation_degrees.y = q[1]
			_engel.append([q[0].x, q[0].y, 0.85])
			if ada == "ayaz":
				var li := OmniLight3D.new()
				li.light_color = Color("7fd8ff")
				li.light_energy = 1.1
				li.omni_range = 3.0
				li.position = Vector3(q[0].x, 1.2, q[0].y + 0.3)
				_degisen.add_child(li)
	# ateşin çevresindeki direkler: bitirilen her bölüm için bir fener yanar
	var yanan := Gelisim.biten_bolum()
	var di := Kalip.new()
	var is_ := Kalip.new()
	for k in 6:
		var a := PI / 6 + k * PI / 3
		var a2 := a + PI / 3
		var p := Vector3(cos(a) * 4.25, 0, 0.5 + sin(a) * 3.55)
		var p2 := Vector3(cos(a2) * 4.25, 0, 0.5 + sin(a2) * 3.55)
		di.boru(p + Vector3(0, 1.0, 0), 0.055, 2.0, Color("7a5238")).kure(p + Vector3(0, 2.02, 0), 0.09, Color("e8a13b"))
		_engel.append([p.x, p.z, 0.2])
		for q in 13:
			var u := q / 12.0
			var eg := rad_to_deg(atan(-cos(PI * u) * PI * 0.42 / p.distance_to(p2)))
			di.kutu(p.lerp(p2, u) + Vector3(0, 1.95 - sin(PI * u) * 0.42, 0), Vector3(0.37, 0.026, 0.026), Color("4a3428"), Vector3(0, -rad_to_deg(atan2(p2.z - p.z, p2.x - p.x)), eg))
		for q in 2:
			var no := k * 2 + q
			var u := 0.33 + q * 0.34
			var f := p.lerp(p2, u) + Vector3(0, 1.95 - sin(PI * u) * 0.42 - 0.2, 0)
			var c: Color = [Color("ffbe4a"), Color("ff6f61"), Color("4fc8f0"), Color("9be05a")][no % 4]
			var kal := is_ if no < yanan else di
			kal.kure(f, Vector3(0.12, 0.145, 0.12), c if no < yanan else Color("565070"))
			di.boru(f + Vector3(0, 0.15, 0), 0.06, 0.04, Color("4a3428")).boru(f - Vector3(0, 0.15, 0), 0.05, 0.03, Color("4a3428"))
	for q in [[di, true], [is_, false]]:
		var m := MeshInstance3D.new()
		m.mesh = q[0].bitir()
		m.material_override = Kalip.malzeme() if q[1] else _isikli(1.1)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_degisen.add_child(m)

# ---------- arayüz ----------
func _arayuz() -> void:
	_kat = CanvasLayer.new()
	add_child(_kat)
	_ui = Control.new()
	_ui.theme = Arayuz.tema()
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.draw.connect(_ciz)
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 12)
	_ui.add_child(ust)
	_ui.set_meta("yenile", func(): kur())
	ust.add_child(Arayuz.simgeli("adim", "Harita", func(): harita.emit()))
	ust.add_child(Arayuz.simgeli("disli", "Ayarlar", func(): Arayuz.ayarlar(_ui)))
	ust.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	ust.grow_horizontal = Control.GROW_DIRECTION_BEGIN

func _mesgul() -> bool:
	return _ekran != null or _konusma != null or _ayarda()

func _ayarda() -> bool:  # ayar penceresi açık mı
	return _ui.get_children().any(func(c): return c is ColorRect and not c.is_queued_for_deletion())

func _unhandled_input(e: InputEvent) -> void:
	if _ayarda():
		return
	if Girdi.mi(e, "mola") or (_konusma and Girdi.mi(e, "geri")):
		if _konusma:
			_konusma_kapat()
		elif _ekran:
			ekran_kapat()
		else:
			harita.emit()
	elif _ekran:
		return
	elif Girdi.mi(e, "etkiles") or Girdi.mi(e, "kabul"):
		if _konusma:
			_konusma_ilerle()
		elif not _yakin.is_empty():
			konus(_yakin)
	elif Girdi.mi(e, "kac") and _zip < 0.0 and not _konusma:
		_zip = 0.0
		Ses.cal("savur", -8)

## İstasyonla konuşur: ilk seferde tanışma, sonra doğrudan ekranı.
func konus(s: Dictionary) -> void:
	if s.get("fig", "") != "":
		Ses.cal("v_halk", 0, 0.15)
	var ilk: bool = not Kayit.veri.tanisilan.has(s.id) and not s.get("tanis", []).is_empty()
	if ilk:
		Kayit.veri.tanisilan.append(s.id)
	if ilk or s.get("ekran", "") == "":
		_konusma_ac(s, s.tanis if ilk else s.get("sozler", s.selam))
	else:
		ekran_ac(s.ekran, _soz(s))

func _soz(s: Dictionary) -> String:
	if s.get("fig", "") == "" or s.selam.is_empty():
		return ""
	_sira[s.id] = int(_sira.get(s.id, 0)) + 1
	return s.selam[int(_sira[s.id]) % s.selam.size()]

func _konusma_ac(s: Dictionary, satirlar: Array) -> void:
	_satir = satirlar.duplicate()
	_konusma = PanelContainer.new()
	_konusma.set_meta("s", s)
	_konusma.add_theme_stylebox_override("panel", Arayuz.kutu(Color("2a1f3c", 0.96), 18, Color("e0b66a"), 4, 16))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	if s.get("fig", "") != "":
		KampModel.kisi(s.fig).free()  # model depoda olsun
		var p := Portre.yap(s.fig, {}, Vector2i(260, 260), true)
		p.custom_minimum_size = Vector2(120, 120)
		h.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.add_child(Arayuz.etiket(s.get("kisi", s.ad), 22, Arayuz.VURGU))
	_satir_yazi = Arayuz.etiket("", 18, Color("f4ecff"), true)
	_satir_yazi.custom_minimum_size = Vector2(520, 56)
	v.add_child(_satir_yazi)
	v.add_child(Arayuz.dugme("Devam (E)", _konusma_ilerle))
	h.add_child(v)
	_konusma.add_child(h)
	_ui.add_child(_konusma)
	_konusma.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 24)
	_konusma.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_konusma.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_konusma_ilerle()

func _konusma_ilerle() -> void:
	if _satir.is_empty():
		var s: Dictionary = _konusma.get_meta("s")
		_konusma_kapat()
		if s.get("ekran", "") != "":
			ekran_ac(s.ekran, _soz(s))
		return
	_satir_yazi.text = _satir.pop_front()
	Ses.cal("v_halk", -2, 0.15)

func _konusma_kapat() -> void:
	_konusma.queue_free()
	_konusma = null

func ekran_ac(ad: String, soz := "") -> void:
	if ad == "harita":
		_son_yer = poz
		harita.emit()
		return
	_ekran = load(EKRANLAR[ad]).new()
	_ekran.geri_yazi = "Kampa dön"
	if soz != "" and _ekran is GelisimEkrani:
		_ekran.soz = soz
	_ekran.geri.connect(ekran_kapat)
	_kat.add_child(_ekran)
	_dunya.visible = false
	_ui.visible = false
	Ses.ortam(0.0, 0.0)

func ekran_kapat() -> void:
	_ekran.queue_free()
	_ekran = null
	_dunya.visible = true
	_ui.visible = true
	Ses.ortam(0.2, 0.3)
	Kayit.kaydet()
	kur()

# ---------- yürüyüş ----------
func _sikistir(p: Vector2) -> Vector2:
	for e in _engel:
		var f := p - Vector2(e[0], e[1])
		var r: float = e[2] + 0.28
		if f.length() < r:
			p = Vector2(e[0], e[1]) + (f.normalized() if f.length() > 0.001 else Vector2.DOWN) * r
	var u := (p / Vector2(YAPI * 0.93, DERIN * 0.92)).length()
	return p / u if u > 1.0 else p

func _physics_process(dt: float) -> void:
	if _ekran:
		return
	var y := Vector2.ZERO
	if not _mesgul():
		y = Girdi.yurume()
	hiz = hiz.lerp(y * HIZ, 1.0 - exp(-14.0 * dt))
	poz = _sikistir(poz + hiz * dt)
	_son_yer = poz
	if y != Vector2.ZERO:
		yon = y
		_adim += hiz.length() * dt
		if _adim > 0.95 and _zip < 0.0:
			_adim = 0.0
			Ses.cal("adim_ot%d" % (randi() % 3 + 1), -10, 0.12)
	_yuru = lerpf(_yuru, 1.0 if y != Vector2.ZERO else 0.0, 1.0 - exp(-14.0 * dt))
	_faz += dt * (13.0 if y != Vector2.ZERO else 5.0)
	if _zip >= 0.0:
		_zip += dt / 0.42
		if _zip >= 1.0:
			_zip = -1.0
	var hf := poz - _hayvan_poz
	if hf.length() > 0.95:
		_hayvan_poz += hf.normalized() * minf(hf.length() - 0.9, dt * (2.0 + hf.length() * 2.6))
	_hayvan_faz += dt * (15.0 if hf.length() > 1.0 else 5.0)
	# en yakın istasyon
	_yakin = {}
	var en := 99.0
	for s in _ist:
		var l: float = poz.distance_to(s.poz)
		if l < float(s.get("r", 1.75)) and l < en:
			en = l
			_yakin = s
	_balon_sec()

func _balon_sec() -> void:
	var k := ""
	var m := ""
	if not _yakin.is_empty():
		k = _yakin.id
		m = _yakin.selam[int(_sira.get(k, 0)) % _yakin.selam.size()] if not _yakin.selam.is_empty() else ""
	else:
		for id in _oturan:
			var p: Vector3 = _oturan[id].position
			if poz.distance_to(Vector2(p.x, p.z)) < 1.25:
				k = "k_" + id
				m = SOZLER[id][0]
		for ada in ANILAR:
			if Gelisim.ada_bitti(ada) and poz.distance_to(ANILAR[ada][0]) < 1.9:
				k = "a_" + ada
				m = ANILAR[ada][2]
	if _balon.get("k", "") != k:
		_balon = {"k": k, "m": m, "t": 0.0}

func _kamera(k: float) -> void:
	var h := Vector3(clampf(poz.x, -6.0, 6.0), 0.55, clampf(poz.y, -4.6, 4.2) - 0.7)
	var p := h + Vector3(0, 6.6, 8.0)
	_kam.position = _kam.position.lerp(p, k)
	_kam.look_at(_kam.position - Vector3(0, 6.6, 8.0))

func _process(dt: float) -> void:
	t += dt
	if _ekran:
		return
	_balon.t = float(_balon.get("t", 0.0)) + dt
	_kamera(1.0 - exp(-6.0 * dt))
	_kahraman.position = Vector3(poz.x, sin(PI * maxf(0.0, _zip)) * 0.75, poz.y)
	_kahraman.rotation.y = lerp_angle(_kahraman.rotation.y, atan2(yon.x, yon.y), 1.0 - exp(-14.0 * dt))
	_kahraman.kahraman_anim({"faz": _faz, "yuru": _yuru})
	if _hayvan:
		var hf := poz - _hayvan_poz
		_hayvan.position = Vector3(_hayvan_poz.x, 0.08 * sin(t * 3.0) + 0.08 if Kayit.veri.hayvan in ["kul", "isil"] else 0.0, _hayvan_poz.y)
		_hayvan.rotation.y = lerp_angle(_hayvan.rotation.y, atan2(hf.x, hf.y), 1.0 - exp(-8.0 * dt))
		_hayvan.yuru_anim(_hayvan_faz, 1.0 if hf.length() > 1.0 else 0.0)
		_hayvan.kanat_anim(t, 16.0 if Kayit.veri.hayvan == "kul" else 40.0)
	for id in _kisiler:
		var f: Figur = _kisiler[id]
		f.kahraman_anim({"faz": t * 4.0 + f.position.x})
		var fark := poz - Vector2(f.position.x, f.position.z)
		f.rotation.y = lerp_angle(f.rotation.y, atan2(fark.x, fark.y) if fark.length() < 3.4 else deg_to_rad(f.get_meta("aci")), 1.0 - exp(-5.0 * dt))
		if id == "demirci" and fark.length() > 3.4:  # kimse yokken çekiç sallar
			f.par.kolR.rotation.x = -1.2 + 0.9 * maxf(0.0, sin(t * 4.2))
	for id in _oturan:
		var f: Figur = _oturan[id]
		f.kahraman_anim({"faz": t * 4.0 + f.position.x * 3.0})
		for a in ["ayakL", "ayakR"]: f.par[a].rotation.x = -1.25
		f.par.kolL.rotation.x = -0.7
		f.par.kolR.rotation.x = -0.7 + 0.12 * sin(t * 2.0 + f.position.x)
	for h in _gezen:
		var f: Figur = _gezen[h]
		f.yuru_anim(t * 5.0 + f.position.x, 0.0)
		f.kanat_anim(t, 14.0)
		f.rotation.y = -0.5 + 0.5 * sin(t * 0.6 + f.position.x)
	_alev.scale = Vector3(1.0 + 0.1 * sin(t * 9.0), 1.0 + 0.2 * sin(t * 13.0), 1.0)
	_alev.rotation.y = t * 1.7
	_isik.light_energy = 1.7 + 0.4 * sin(t * 11.0) + 0.3 * sin(t * 17.0)
	_korluk.light_energy = 1.3 + 0.4 * sin(t * 7.0)
	_dunya.get_node("bulut").position.x = sin(t * 0.03) * 3.0
	_ui.queue_redraw()

func _ekranda(p: Vector2, y: float) -> Vector2:
	return _kam.unproject_position(Vector3(p.x, y, p.y))

func _ciz() -> void:
	Cizim.yazi(_ui, Vector2(28, 54), "KAMP", 34, Color(1.0, 0.89, 0.66), false, 10)
	Ikon.ciz(_ui, "para", Vector2(42, 84), 15)
	Cizim.yazi(_ui, Vector2(62, 91), str(int(Kayit.veri.altin)), 20, Color("ffe9a8"), false)
	Cizim.elmas(_ui, Vector2(152, 84), 11)
	Cizim.yazi(_ui, Vector2(170, 91), str(int(Kayit.veri.elmas)), 20, Color("b9f4ff"), false)
	if _konusma:
		return
	for s in _ist:  # uzaktan görünen adlar
		var u := poz.distance_to(s.poz)
		if _yakin.get("id", "") != s.id and s.id != "kahramanlar":
			Cizim.yazi(_ui, _ekranda(s.poz if s.get("fig", "") != "" else s.yapi_poz, 1.75 if s.get("fig", "") != "" else 3.9), s.get("kisi", "") if s.get("kisi", "") != "" else s.ad, 15, Color(1, 1, 1, clampf(1.6 - u * 0.12, 0.35, 0.9)), true, 5)
	var p := Gelisim.puan(Kayit.veri.secili)
	if p > 0:
		var m := _ekranda(Vector2(1.0, -6.0), 4.45) + Vector2(0, sin(t * 3.0) * 4.0)
		if m.y > 60.0:
			Cizim.elips(_ui, m, 16, 16, Color("7de08a"), 2.5)
			Cizim.yazi(_ui, m + Vector2(0, 6), str(p), 17, Cizim.KONTUR, true, 0)
		Ikon.ciz(_ui, "yelpaze", Vector2(42, 118), 13)
		Cizim.yazi(_ui, Vector2(62, 124), "%d yetenek puanı" % p, 16, Color("a6f0c6"), false)
	if _balon.get("m", "") != "" and _balon.t > 0.12:
		var k: String = _balon.k
		var yer := poz
		var yuk := 1.95
		if not _yakin.is_empty():
			yer = _yakin.poz if _yakin.get("fig", "") != "" else poz
			yuk = 2.0 if _yakin.get("fig", "") != "" else 1.7
		elif k.begins_with("k_"):
			var q: Vector3 = _oturan[k.substr(2)].position
			yer = Vector2(q.x, q.z)
			yuk = 1.65
		else:
			yer = ANILAR[k.substr(2)][0]
			yuk = 2.5
		var a := clampf((_balon.t - 0.12) * 6.0, 0.0, 1.0)
		var g := Cizim.gen(_balon.m, 16) + 32.0
		var m := _ekranda(yer, yuk) - Vector2(0, 8.0 * a)
		m.x = clampf(m.x, g / 2 + 12, _ui.size.x - g / 2 - 12)
		_ui.draw_style_box(Arayuz.kutu_d(Color(1.0, 0.96, 0.86, a), 14, Color(Cizim.KONTUR, a), 3, 0), Rect2(m - Vector2(g / 2, 38), Vector2(g, 36)))
		_ui.draw_colored_polygon(PackedVector2Array([m + Vector2(-8, -4), m + Vector2(8, -4), m + Vector2(0, 7)]), Color(1.0, 0.96, 0.86, a))
		Cizim.yazi(_ui, m + Vector2(0, -14), _balon.m, 16, Color("3a2a4a", a), true, 0)
	if not _yakin.is_empty():
		var m := Vector2(_ui.size.x / 2, _ui.size.y - 74)
		var g := Cizim.gen(_yakin.ad, 22) + 78.0
		_ui.draw_style_box(Arayuz.kutu_d(Color("1a1e42", 0.93), 16, Color("e0b66a"), 3, 0), Rect2(m - Vector2(g / 2, 28), Vector2(g, 48)))
		Girdi.ciz(_ui, "kabul" if Girdi.kol else "etkiles", m + Vector2(-g / 2 + 28, -4), 14.0)
		Cizim.yazi(_ui, m + Vector2(-g / 2 + 54, 4), _yakin.ad, 22, Color("ffe3b0"), false, 6)
	Girdi.satir(_ui, Vector2(_ui.size.x / 2, _ui.size.y - 16), [["yuru", "yürü"], ["kabul" if Girdi.kol else "etkiles", "konuş"], ["kac", "zıpla"], ["mola", "harita"]])
