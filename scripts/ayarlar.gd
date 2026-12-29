class_name Ayarlar
extends ColorRect
## Ayar penceresi: Genel, Görüntü, Ses ve Tuşlar sayfaları. Her ayar anında uygulanır, kapanınca kaydedilir.
## Yeni ayar: Kayit.AYAR'a varsayılanını yaz, ilgili sayfaya _secenek ya da _ackapa satırı ekle.

const SAYFALAR := [["genel", "Genel", "disli"], ["goruntu", "Görüntü", "goz"], ["ses", "Ses", "nota"], ["tus", "Tuşlar", "kilic"]]
static var _son := "genel"
var _ust: Node
var _sayfa := ""
var _govde: VBoxContainer
var _sekme := {}
var _ilk := []  # açılıştaki dil ve yazı boyu
var _bekleyen := []  # yeni tuşu beklenen satır: [eylem, kolda]
var _bekle_t := 0.0
var _ortu: Control

## Oyun açılırken bir kez: dil, tuşlar, görüntü. Otomatik testte dil Türkçedir, pencereye dokunulmaz.
static func baslat(ana: Node, test: bool) -> void:
	var a: Dictionary = Kayit.veri.ayar
	Dil.sec("tr" if test else a.dil)
	for s in OS.get_cmdline_user_args():
		if s.begins_with("dil="):
			Dil.sec(s.get_slice("=", 1))
	Cizim.yazi_boyu = 0 if test else int(a.yazi_boyu)
	Kalite.uygula(not test)
	Odak.kur(ana)

static func ac(ust: Node) -> Ayarlar:
	var e := Ayarlar.new()
	e._ust = ust
	e.name = "Ayarlar"
	ust.add_child(e)
	e.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return e

func _ready() -> void:
	color = Color(0.03, 0.04, 0.12, 0.8)
	theme = Arayuz.tema()
	_ilk = [Dil.dil, Cizim.yazi_boyu]
	set_meta("geri", kapat)
	set_meta("sekme", func(y: int):
		var l := SAYFALAR.map(func(q): return q[0])
		sayfa(l[posmod(l.find(_sayfa) + y, l.size())]))
	_kur()

func _kur() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var c := CenterContainer.new()
	add_child(c)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(880, 620)
	c.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)
	var u := HBoxContainer.new()
	u.add_theme_constant_override("separation", 10)
	v.add_child(u)
	var b := Arayuz.etiket("Ayarlar", 30, Arayuz.VURGU)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	u.add_child(b)
	for q in SAYFALAR:
		_sekme[q[0]] = Arayuz.simgeli(q[2], q[1], func(): sayfa(q[0]))
		u.add_child(_sekme[q[0]])
	_govde = VBoxContainer.new()
	_govde.size_flags_vertical = SIZE_EXPAND_FILL
	_govde.add_theme_constant_override("separation", 9)
	_govde.set_meta("odak_ilk", true)
	v.add_child(_govde)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 12)
	alt.add_child(Arayuz.dugme("Yapanlar", func(): Yapanlar.ac(self)))
	var s := Arayuz.etiket("Sürüm %s" % surum(), 14, Color("aab0dc"))
	s.size_flags_horizontal = SIZE_EXPAND_FILL
	alt.add_child(s)
	alt.add_child(Arayuz.dugme("Tamam", kapat))
	v.add_child(alt)
	sayfa(_son)

## Yüzde işareti Türkçede sayının önünde, İngilizcede arkasındadır.
static func yuzde(x: float) -> String:
	return ("%%%d" if Dil.dil == "tr" else "%d%%") % roundi(x * 100)

static func surum() -> String:
	return ProjectSettings.get_setting("application/config/version", "")

func sayfa(ad: String) -> void:
	_sayfa = ad
	_son = ad
	for q in _sekme:
		var n := Arayuz.kutu(Arayuz.VURGU if q == ad else Color("8d94c9"), 12, Cizim.KONTUR, 3, 8)
		n.content_margin_left = 16; n.content_margin_right = 16
		n.border_width_bottom = 6
		_sekme[q].add_theme_stylebox_override("normal", n)
	for c in _govde.get_children():
		_govde.remove_child(c)
		c.queue_free()
	call("_" + ad)

func kapat() -> void:
	Kayit.kaydet()
	queue_free()
	if _ilk != [Dil.dil, Cizim.yazi_boyu]:
		get_tree().call_group.call_deferred("ana", "tazele")

func _input(e: InputEvent) -> void:
	if _bekleyen.is_empty():
		return
	var kd := Girdi.kod(e)
	if kd == "":
		return
	get_viewport().set_input_as_handled()
	if kd == "k%d" % KEY_ESCAPE:
		_birak()
	elif _bekleyen[1] == (kd[0] in ["d", "e"]) and (kd[0] != "e" or kd in ["e4+", "e5+"]):
		Girdi.ata(_bekleyen[0], _bekleyen[1], kd)
		Ses.cal("nimet", 0, 0.0)
		_birak()

func _birak() -> void:
	_bekleyen = []
	_ortu.queue_free()
	sayfa("tus")

func _process(dt: float) -> void:
	if not _bekleyen.is_empty():
		_bekle_t -= dt
		if _bekle_t <= 0.0:
			_birak()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e.physical_keycode == KEY_ESCAPE and get_children().all(func(c): return not c is Yapanlar or c.is_queued_for_deletion()):
		get_viewport().set_input_as_handled()
		kapat()

# ================= satırlar =================
func _satir(ad: String, acik: String, sag: Control) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Color("1a1e42"), 12, Color("3b427c"), 2, 7))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	pc.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.size_flags_vertical = SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 0)
	v.add_child(Arayuz.etiket(ad, 18))
	if acik != "":
		v.add_child(Arayuz.etiket(acik, 13, Color("aab0dc"), true))
	h.add_child(v)
	sag.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(sag)
	_govde.add_child(pc)

## Basınca sıradaki değere geçen düğme. l: [[değer, yazı], ...]
func _secenek(ad: String, acik: String, l: Array, deger, degis: Callable) -> void:
	var no := 0
	for i in l.size():
		if l[i][0] == deger:
			no = i
	var b := Arayuz.dugme(l[no][1], func():
		degis.call(l[(no + 1) % l.size()][0])
		sayfa.call_deferred(_sayfa))
	b.custom_minimum_size = Vector2(250, 50)
	for q in ["normal", "hover", "pressed"]:  # noktalara yer açar
		var n: StyleBoxFlat = theme.get_stylebox(q, "Button").duplicate()
		n.content_margin_top = 4; n.content_margin_bottom = 18
		b.add_theme_stylebox_override(q, n)
	b.draw.connect(func():  # kaçıncı seçenekte olduğunu gösteren noktalar
		for i in l.size():
			b.draw_circle(Vector2(b.size.x / 2.0 + (i - (l.size() - 1) / 2.0) * 11.0, b.size.y - 13.0), 2.6, Cizim.KONTUR if i == no else Color(Cizim.KONTUR, 0.3), true, -1, true))
	_satir(ad, acik, b)

func _ackapa(ad: String, acik: String, anahtar: String, sonra := Callable()) -> void:
	var a: Dictionary = Kayit.veri.ayar
	_secenek(ad, acik, [[true, "açık"], [false, "kapalı"]], bool(a[anahtar]), func(x):
		a[anahtar] = x
		if sonra.is_valid():
			sonra.call())

func _surgu(ad: String, anahtar: String) -> void:
	var a: Dictionary = Kayit.veri.ayar
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var y := Arayuz.etiket("", 16, Color("ffe9a8"))
	y.custom_minimum_size.x = 52
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var s := HSlider.new()
	s.min_value = 0.0; s.max_value = 1.0; s.step = 0.05
	s.value = float(a[anahtar])
	s.custom_minimum_size = Vector2(300, 26)
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.focus_mode = FOCUS_NONE
	s.add_theme_stylebox_override("slider", Arayuz.kutu(Color("10132c"), 6, Cizim.KONTUR, 2, 4))
	s.add_theme_stylebox_override("grabber_area", Arayuz.kutu(Arayuz.VURGU, 6, Cizim.KONTUR, 2, 4))
	s.add_theme_stylebox_override("grabber_area_highlight", Arayuz.kutu(Arayuz.VURGU.lightened(0.2), 6, Cizim.KONTUR, 2, 4))
	var yaz := func(): y.text = yuzde(float(a[anahtar]))
	yaz.call()
	s.value_changed.connect(func(x: float):
		a[anahtar] = x
		yaz.call()
		Ses.uygula()
		if anahtar == "efekt":
			Ses.cal("altin", 0, 0.0))
	h.add_child(s)
	h.add_child(y)
	_satir(ad, "", h)

# ================= sayfalar =================
func _genel() -> void:
	var a: Dictionary = Kayit.veri.ayar
	var d := Dil.DILLER.keys().map(func(k): return [k, Dil.DILLER[k]])
	_secenek("Dil", "", d, Dil.dil, func(x):
		a.dil = x
		Dil.sec(x))
	_secenek("Yazı boyu", "Küçük yazıları büyütür.", [[0, "normal"], [1, "büyük"]], Cizim.yazi_boyu, func(x):
		a.yazi_boyu = x
		Cizim.yazi_boyu = x
		_kur.call_deferred())
	_ackapa("Ekran sarsıntısı", "", "sarsinti")
	_secenek("Tehlike işaretleri", "Renkleri ayırt etmek zorsa koyu mavi ve sarı daha kolay seçilir.", [[false, "kırmızı"], [true, "mavi ve sarı"]], bool(a.uyari_rengi), func(x): a.uyari_rengi = x)
	_secenek("Saldırı tuşu", "Aç kapa: bir kez basınca durmadan saldırır, yeniden basınca durur.", [[false, "basılı tut"], [true, "aç kapa"]], bool(a.saldiri_kilidi), func(x): a.saldiri_kilidi = x)
	if Kayit.gelistirici():
		_secenek("Deneme: bütün adalar", "", [[true, "açık"], [false, "kapalı"]], bool(Kayit.veri.hepsi_acik), func(x):
			Kayit.veri.hepsi_acik = x
			if _ust.has_meta("yenile"):
				(_ust.get_meta("yenile") as Callable).call())

func _goruntu() -> void:
	var a: Dictionary = Kayit.veri.ayar
	_secenek("Ekran", "F11 de değiştirir.", [[false, "pencere"], [true, "tam ekran"]], bool(a.tam_ekran), func(x):
		a.tam_ekran = x
		Kalite.uygula())
	_secenek("Görüntü kalitesi", "Düşükte gölge, kontur ve sis kapanır. Orta, çoğu tümleşik ekran kartına yeter.", [[0, "düşük"], [1, "orta"], [2, "yüksek"]], Kalite.duzey(), Kalite.duzey_sec)
	_secenek("Çözünürlük ölçeği", "Oyun yavaşsa düşür. Yazılar ve menüler net kalır.", Kalite.OLCEKLER.map(func(x): return [x, yuzde(x)]), float(a.olcek), func(x):
		a.olcek = x
		Kalite.uygula())
	_secenek("Kare sınırı", "", Kalite.KARELER.map(func(x): return [x, "sınırsız" if x == 0 else "saniyede %d" % x]), int(a.kare), func(x):
		a.kare = x
		Kalite.uygula())
	_ackapa("Dikey eşitleme", "Görüntüdeki yırtılmayı önler.", "vsync", Kalite.uygula)

func _ses() -> void:
	var a: Dictionary = Kayit.veri.ayar
	_secenek("Ses", "", [[true, "açık"], [false, "kapalı"]], bool(Kayit.veri.ses), func(x):
		Kayit.veri.ses = x
		Ses.uygula()
		Ses.cal("nimet", 2, 0.0))
	_surgu("Müzik", "muzik")
	_surgu("Ses efektleri", "efekt")
	var l := Array(AudioServer.get_output_device_list()).map(func(q): return [q, "sistem varsayılanı" if q == "Default" else str(q).left(26)])
	_secenek("Ses çıkışı", "", l, AudioServer.output_device, func(x):
		AudioServer.output_device = x
		a.cikis = x
		Ses.cal("nimet", 2, 0.0))

func _tus() -> void:
	var a: Dictionary = Kayit.veri.ayar
	var iz := GridContainer.new()
	iz.columns = 2
	iz.add_theme_constant_override("h_separation", 14)
	iz.add_theme_constant_override("v_separation", 6)
	for i in 2:
		var u := Control.new()
		u.custom_minimum_size = Vector2(0, 20)
		u.size_flags_horizontal = SIZE_EXPAND_FILL
		u.draw.connect(func():
			Cizim.yazi(u, Vector2(u.size.x - 178, 15), "klavye, fare", 13, Color("aab0dc"), true, 0)
			Cizim.yazi(u, Vector2(u.size.x - 56, 15), "oyun kolu", 13, Color("aab0dc"), true, 0))
		iz.add_child(u)
	for ad in Girdi.EYLEM:
		var h := HBoxContainer.new()
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_theme_constant_override("separation", 8)
		var e := Arayuz.etiket(Girdi.EYLEM[ad][0], 16)
		e.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(e)
		for kolda in [false, true]:
			h.add_child(_tus_dugmesi(ad, kolda))
		iz.add_child(h)
	_govde.add_child(iz)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 12)
	var y := Arayuz.etiket("Değiştirmek için tuşa bas. Kolla sol çubuk yürütür, sağ çubuk nişan alır; sağ çubuğu bırakırsan yakındaki düşman seçilir.", 14, Color("aab0dc"), true)
	y.size_flags_horizontal = SIZE_EXPAND_FILL
	alt.add_child(y)
	alt.add_child(Arayuz.dugme("Çubuklar: ters" if a.cubuk_ters else "Çubuklar: normal", func():
		a.cubuk_ters = not a.cubuk_ters
		sayfa.call_deferred("tus")))
	alt.add_child(Arayuz.dugme("Sıfırla", func():
		Girdi.sifirla()
		sayfa.call_deferred("tus")))
	_govde.add_child(alt)

func _tus_dugmesi(ad: String, kolda: bool) -> Button:
	var b := Arayuz.dugme("", func(): _bekle(ad, kolda))
	b.custom_minimum_size = Vector2(114, 42)
	for q in [["normal", Color("2a2f5c")], ["hover", Color("3b427c")], ["pressed", Color("23274f")], ["disabled", Color("1d2147")]]:
		b.add_theme_stylebox_override(q[0], Arayuz.kutu(q[1], 10, Color("5a62a8"), 2, 4))
	var l := Girdi.kodlar(ad, kolda)
	b.draw.connect(func():
		if l.is_empty():
			if ad in ["yukari", "asagi", "sol", "sag"]: Girdi.kod_ciz(b, "cL", b.size / 2.0, 12.0)
			return
		Girdi.kod_ciz(b, l[0], b.size / 2.0, 12.0))
	b.disabled = l.is_empty() or (ad in Girdi.SABIT and not kolda)
	return b

func _bekle(ad: String, kolda: bool) -> void:
	_bekleyen = [ad, kolda]
	_bekle_t = 8.0
	_ortu = ColorRect.new()
	_ortu.color = Color(0.03, 0.04, 0.12, 0.82)
	_ortu.set_meta("odak_yok", true)
	add_child(_ortu)
	_ortu.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_ortu.draw.connect(func():
		var m := _ortu.size / 2.0
		Cizim.yazi(_ortu, m, Girdi.EYLEM[ad][0], 34, Color("ffe3b0"), true, 8)
		Cizim.yazi(_ortu, m + Vector2(0, 44), "Oyun kolunda yeni düğmeye bas" if kolda else "Yeni tuşa ya da fare düğmesine bas", 20, Color.WHITE, true, 5)
		Cizim.yazi(_ortu, m + Vector2(0, 76), "Esc: vazgeç", 15, Color("aab0dc"), true, 4))
