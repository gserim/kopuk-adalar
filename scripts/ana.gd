extends Node
## Ekranlar arası geçiş.

var _ekran: Node
var _perde := ColorRect.new()

func _ready() -> void:
	randomize()
	var kat := CanvasLayer.new()
	kat.layer = 100
	add_child(kat)
	_perde.color = Color("070a1e")
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kat.add_child(_perde)
	_perde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_window().min_size = Vector2i(960, 540)
	add_to_group("ana")
	var a := OS.get_cmdline_user_args()
	Ayarlar.baslat(self, a.has("--test"))
	if OS.has_feature("editor") and a.has("--test") and not has_meta("testten"):
		_perde.color.a = 0.0
		add_child(load("res://test/oto_test.gd").new())
		return
	harita()

func _exit_tree() -> void:
	if not has_meta("testten"):
		Dil.birak()

func _degis(y: Node) -> void:
	if _ekran:
		_ekran.queue_free()
	_ekran = y
	add_child(y)
	Hikaye.sira(y)
	_perde.color.a = 1.0
	create_tween().tween_property(_perde, "color:a", 0.0, 0.5)

func harita() -> void:
	Ag.kapat()
	Kayit.kaydet()
	Ses.muzik("muzik_harita")
	Ses.ruzgar_sec("ruzgar")
	var h = load("res://scripts/harita.gd").new()
	h.gir.connect(zindan)
	h.kahramanlar.connect(kahramanlar)
	h.market.connect(market)
	h.gunluk.connect(gunluk)
	h.kamp.connect(kamp)
	h.birlikte.connect(lobi)
	_degis(h)
	if Kayit.kurtarildi != "":
		Bildirim.yaz("kitap", "Kayıt onarıldı" if Kayit.kurtarildi == "yedek" else "Kayıt okunamadı", "Dosya bozuktu, bir önceki kayıttan devam ediyorsun." if Kayit.kurtarildi == "yedek" else "Yeni kayıt açıldı. Bozuk dosya kayit.json.bozuk adıyla duruyor.")
		Kayit.kurtarildi = ""

## Yürünen kamp; istasyon ekranlarını kendi üstünde açar.
func kamp() -> void:
	Kayit.kaydet()
	Ses.muzik("muzik_kamp")
	Ses.ruzgar_sec("ruzgar")
	var k = load("res://scripts/kamp.gd").new()
	k.harita.connect(harita)
	_degis(k)

func kahramanlar() -> void:
	Ses.ortam(0.0, 0.0)
	var k = load("res://scripts/kahramanlar.gd").new()
	k.geri.connect(harita)
	_degis(k)

func market() -> void:
	Ses.ortam(0.0, 0.0)
	var m = load("res://scripts/market.gd").new()
	m.geri.connect(harita)
	_degis(m)

func gunluk() -> void:
	Ses.ortam(0.0, 0.0)
	var g = load("res://scripts/gunluk.gd").new()
	g.geri.connect(harita)
	_degis(g)

func zindan(bolge: String, bolum: int) -> void:
	Ses.muzik(Veri.BOLGELER[bolge].muzik)
	Ses.ruzgar_sec(Veri.BOLGELER[bolge].ortam)
	var z = load("res://scripts/zindan.gd").new()
	z.zor_mod = Zor.secili
	z.kur(bolge, bolum, randi())
	z.cikis.connect(harita)
	z.yeniden.connect(func(): zindan(bolge, bolum))
	z.sonraki.connect(func(): zindan(bolge, bolum + 1))
	_degis(z)

## Birlikte oyun: oda ekranı ve oradan açılan ortak zindan.
func lobi() -> void:
	Kayit.kaydet()
	Ses.ortam(0.2, 0.0)
	Ses.muzik("muzik_harita")
	Ses.ruzgar_sec("ruzgar")
	var l = load("res://scripts/lobi.gd").new()
	l.geri.connect(harita)
	l.basla.connect(zindan_ortak)
	_degis(l)

func zindan_ortak(bilgi: Dictionary) -> void:
	Ses.muzik(Veri.BOLGELER[bilgi.bolge].muzik)
	Ses.ruzgar_sec(Veri.BOLGELER[bilgi.bolge].ortam)
	var a := Ag.ben
	var z = a.zindan(bilgi)
	z.cikis.connect(harita)
	if not a.lobiye.is_connected(lobi):
		a.lobiye.connect(lobi)
	_degis(z)
	a.hazirla(z)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e.physical_keycode == KEY_F11:
		Kalite.tam_ekran_degis()

## Dil ya da yazı boyu değişince açık menüyü yeniden kurar. Zindana dokunmaz.
func tazele() -> void:
	if _ekran == null:
		return
	for ad in ["harita", "kamp"]:
		if _ekran.get_script() == load("res://scripts/%s.gd" % ad):
			call(ad)
