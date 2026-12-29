class_name Yapanlar
extends ColorRect
## Yapanlar ve lisanslar penceresi. Motorun ve içindeki bileşenlerin lisans metinleri motorun kendisinden okunur.

const YAPAN := "gserim"

static func ac(ust: Node) -> void:
	var e := Yapanlar.new()
	ust.add_child(e)
	e.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _ready() -> void:
	color = Color(0.03, 0.04, 0.12, 0.86)
	theme = Arayuz.tema()
	set_meta("geri", queue_free)
	var c := CenterContainer.new()
	add_child(c)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(860, 620)
	c.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	var ic := VBoxContainer.new()
	ic.add_theme_constant_override("separation", 6)
	v.add_child(load("res://scripts/gunluk.gd").kaydirma(ic))
	var orta := func(yazi: String, boy: int, renk: Color, ham := false):
		var l := Arayuz.etiket(yazi, boy, renk, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if ham:
			l.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		ic.add_child(l)
	orta.call("KOPUK ADALAR", 40, Color("ffe3b0"), true)
	orta.call("Sürüm %s" % Ayarlar.surum(), 15, Color("aab0dc"))
	orta.call("Tasarım, kod, çizim, ses ve müzik", 16, Color("aab0dc"))
	orta.call(YAPAN, 30, Color.WHITE, true)
	orta.call("Modeller, simgeler, sesler ve müzikler bu oyun için sıfırdan yapıldı.", 16, Color("e8eaff"))
	orta.call("Oyun motoru", 20, Arayuz.VURGU)
	orta.call("Godot Engine %s\ngodotengine.org/license" % Engine.get_version_info().string.get_slice("-", 0), 16, Color("e8eaff"), true)
	orta.call("Yazı tipi", 20, Arayuz.VURGU)
	orta.call("Open Sans, SIL Open Font License 1.1\nCopyright 2020 The Open Sans Project Authors", 16, Color("e8eaff"), true)
	orta.call("Godot Engine lisansı", 20, Arayuz.VURGU)
	orta.call(Engine.get_license_text(), 13, Color("cfd4f2"), true)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var hepsi: Button = Arayuz.dugme("Bütün lisans metinleri", func(): pass)
	hepsi.pressed.connect(func():  # uzun olduğu için istenince eklenir
		hepsi.visible = false
		orta.call("Motorun içindeki bileşenler", 20, Arayuz.VURGU)
		for q in Engine.get_copyright_info():
			var s: PackedStringArray = []
			for p in q.parts:
				s.append("© " + "\n© ".join(PackedStringArray(p.copyright)) + "\n" + str(p.license))
			orta.call(str(q.name) + "\n" + "\n".join(s), 13, Color("cfd4f2"), true)
		var l := Engine.get_license_info()
		for ad in l:
			orta.call(ad, 16, Arayuz.VURGU, true)
			orta.call(l[ad], 12, Color("aab0dc"), true))
	h.add_child(hepsi)
	var k := Arayuz.dugme("Kapat", queue_free)
	k.set_meta("odak_ilk", true)
	h.add_child(k)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		queue_free()
