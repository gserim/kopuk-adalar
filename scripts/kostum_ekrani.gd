class_name KostumEkrani
extends ColorRect
## Bir kahramanın kostümlerini yan yana gösteren pencere. Kahramanlar ekranının üstüne açılır.

var kim := ""
var sonra: Callable
var _orta: CenterContainer

static func ac(ust: Control, kim_: String, sonra_: Callable) -> KostumEkrani:
	var e := KostumEkrani.new()
	e.kim = kim_
	e.sonra = sonra_
	e.color = Color(0.03, 0.04, 0.12, 0.8)
	e.theme = Arayuz.tema()
	ust.add_child(e)
	e.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return e

func _ready() -> void:
	_orta = CenterContainer.new()
	add_child(_orta)
	_orta.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	set_meta("geri", kapat)
	_kur()

func _kur() -> void:
	for c in _orta.get_children():
		_orta.remove_child(c)
		c.queue_free()
	var pc := PanelContainer.new()
	_orta.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)
	var u := HBoxContainer.new()
	var b := Arayuz.etiket("%s için kostümler" % Veri.KAHRAMANLAR[kim].ad, 28, Arayuz.VURGU)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	u.add_child(b)
	u.add_child(Arayuz.simgeli("elmas", str(int(Kayit.veri.elmas)), func(): pass))
	(u.get_child(1) as Button).disabled = true
	(u.get_child(1) as Button).add_theme_color_override("font_disabled_color", Color("e8fbff"))
	v.add_child(u)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	h.add_child(_kart(""))
	for id in Kostum.kahramanin(kim):
		h.add_child(_kart(id))
	v.add_child(Arayuz.etiket("Kostüm yalnızca görünüşü değiştirir, gücü değil.", 15, Color("aab0dc")))
	var k := Arayuz.dugme("Tamam", kapat)
	k.size_flags_horizontal = SIZE_SHRINK_END
	v.add_child(k)

func _kart(id: String) -> Control:
	var ustunde: bool = Kostum.secili(kim) == id
	var bende: bool = Kostum.var_mi(id)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(290, 0)
	pc.add_theme_stylebox_override("panel", Arayuz.kutu(Arayuz.ORTA if ustunde else Color("1a1e42"), 18, Arayuz.VURGU if ustunde else Color("5a62a8"), 4 if ustunde else 3, 14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	pc.add_child(v)
	var p := Portre.yap(kim, Kayit.silahi(kim), Vector2i(480, 480), false, true, id)
	p.kamera(Vector3(0, 1.2, 3.7), Vector3(0, 0.76, 0))
	p.custom_minimum_size = Vector2(0, 250)
	v.add_child(p)
	v.add_child(Arayuz.etiket(Kostum.LISTE[id].ad if id != "" else "Kendi kıyafeti", 21, Veri.KAHRAMANLAR[kim].renk))
	var l := Arayuz.etiket(Kostum.LISTE[id].acik if id != "" else "Yola çıktığı günden beri üstünde.", 15, Color("e8eaff"), true)
	l.custom_minimum_size = Vector2(250, 44)
	v.add_child(l)
	if ustunde:
		var e := Arayuz.etiket("Üstünde", 17, Color("7de08a"))
		e.custom_minimum_size.y = 46
		e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(e)
	elif bende:
		v.add_child(Arayuz.dugme("Giy", func():
			Kostum.giy(kim, id)
			Ses.cal("kur", 0)
			_kur.call_deferred()))
	elif Kostum.LISTE[id].kaynak.has("elmas"):
		var d := Arayuz.simgeli("elmas", "Al: %s" % Kostum.yol(id), func():
			if Kostum.satin_al(id):
				Ses.cal("elmas", 3)
				Basarim.denetle()
				_kur.call_deferred())
		d.disabled = int(Kayit.veri.elmas) < int(Kostum.LISTE[id].kaynak.elmas) or not Kayit.veri.acik.has(kim)
		v.add_child(d)
	else:
		var y := Arayuz.etiket(Kostum.yol(id), 16, Color("ffd9a0"), true)
		y.custom_minimum_size = Vector2(250, 46)
		y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(y)
	return pc

func kapat() -> void:
	sonra.call()
	queue_free()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		kapat()
