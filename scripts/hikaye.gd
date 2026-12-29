class_name Hikaye
extends CanvasLayer
## Konuşma sahnesi oynatıcısı: iki yanda 3B portre, altta harf harf yazılan kutu. Tıkla, boşluk veya Enter ilerletir,
## Esc ya da "Atla" sahneyi kapatır. Sahnelerin yazısı veri_hikaye.gd içindedir.

signal bitti

static var zorla := false  # testte sahneleri açmak için; otomatik testte (Kayit.yazma kapalıyken) sahne çıkmaz
const HIZ := 46.0  # saniyede harf

var satirlar: Array = []
var ad := ""
var no := -1
var harf := 0.0
var t := 0.0
var _portre := {}  # kim -> Portre
var _yer := ["", ""]  # sol, sağ
var _son_soz := {}
var _kok: Control
var _kutu: Control
var _yazi: Label
var _z = null
var _kapaniyor := false

# ---------- hangi sahne ne zaman ----------
static func acik() -> bool:
	return Kayit.yazma or zorla

static func gorulen(id: String) -> bool:
	return (Kayit.veri.hikaye as Array).has(id)

## Sahnenin şartı oluştu mu?
static func hazir(id: String) -> bool:
	var v: Dictionary = Kayit.veri
	match id:
		"giris": return true
		"final": return v.ilk_boss.has("demirkale_3")
		"senlik": return gorulen("final") and Veri.BOLGELER.keys().all(func(b): return v.ilk_boss.has("zor_%s_3" % b))
	var kim := id.get_slice("_", 1)
	if id.begins_with("katil_"):
		return v.acik.has(kim)
	if id.begins_with("sohbet_"):
		return v.acik.has(kim) and v.acik.has(VeriHikaye.SAHNELER[id].esi) and int(v.basarim.sayac.get("bolum:" + kim, 0)) >= 2
	return v.ilk_boss.has(id.get_slice("_", 0) + "_3")

## Kendiliğinden oynayacak sahneler. Sohbetler oyuncu isteyince açılır.
static func bekleyen(zindanda: bool) -> Array:
	return VeriHikaye.SAHNELER.keys().filter(func(id): return not gorulen(id) and VeriHikaye.SAHNELER[id].tur != "sohbet" and (id != "giris" or zindanda) and hazir(id))

static func sohbetler() -> Array:
	return VeriHikaye.SAHNELER.keys().filter(func(id): return not gorulen(id) and VeriHikaye.SAHNELER[id].tur == "sohbet" and hazir(id))

## Hikâyeden önceki kayıtlarda çoktan geçilmiş yerlerin sahneleri arka arkaya çıkmasın; Günlük'te "yeni" diye dursun.
static func eski_kayit() -> void:
	for id in VeriHikaye.SAHNELER:
		if id != "giris" and VeriHikaye.SAHNELER[id].tur != "sohbet" and hazir(id) and not gorulen(id):
			Kayit.veri.hikaye.append(id)
			Kayit.veri.hikaye_yeni.append(id)

## Yeni açılan ekranda (harita, zindan, kahramanlar) sırası gelen sahneyi oynatır.
static func sira(ekran: Node) -> void:
	if not acik() or ekran.get("baslikta") == true or ekran.has_node("Hikaye") or (ekran.get("bot") != null) or ekran.get("ag") != null:
		return
	var l := bekleyen(ekran.get("oyuncular") != null)
	if not l.is_empty():
		oynat(ekran, l[0]).bitti.connect(func(): sira.call_deferred(ekran))

static func oynat(ust: Node, id: String) -> Hikaye:
	var h := Hikaye.new()
	h.name = "Hikaye"
	h.layer = 60
	h.ad = VeriHikaye.SAHNELER[id].ad
	h.satirlar = VeriHikaye.SAHNELER[id].satir
	if ust.get("durdu") != null:
		h._z = ust
		ust.durdu = true
	if not gorulen(id):
		Kayit.veri.hikaye.append(id)
	Kayit.veri.hikaye_yeni.erase(id)
	Kayit.kaydet()
	ust.add_child(h)
	return h

static func kimlik(kim: String) -> Dictionary:
	if kim == "ben":
		kim = Kayit.veri.secili
	if Veri.KAHRAMANLAR.has(kim):
		return {"id": kim, "ad": Veri.KAHRAMANLAR[kim].ad, "renk": Veri.KAHRAMANLAR[kim].renk}
	if Kisiler.KIM.has(kim):
		return {"id": kim, "ad": Kisiler.KIM[kim].ad, "renk": Kisiler.KIM[kim].renk}
	return {"id": "", "ad": "", "renk": Color.WHITE}

# ---------- oynatıcı ----------
func _ready() -> void:
	_kok = Control.new()
	_kok.theme = Arayuz.tema()
	_kok.mouse_filter = Control.MOUSE_FILTER_STOP
	_kok.set_meta("odak_yok", true)  # kol düğmelerini aşağıda kendisi dinler
	add_child(_kok)
	_kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.draw.connect(_arka)
	_kok.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			ilerle())
	_kutu = Control.new()
	_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.add_child(_kutu)
	_kutu.draw.connect(_kutu_ciz)
	_yazi = Arayuz.etiket("", 22, Color("23274f"), true)
	_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kutu.add_child(_yazi)
	var b := Arayuz.dugme("Atla (Esc)", kapat)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_kok.add_child(b)
	_kok.modulate.a = 0.0
	create_tween().tween_property(_kok, "modulate:a", 1.0, 0.35)
	_yerlestir()
	ilerle()

func _input(e: InputEvent) -> void:
	if Girdi.mi(e, "kabul"):
		ilerle()
	elif Girdi.mi(e, "geri"):
		kapat()
	if e is InputEventKey:
		if e.physical_keycode == KEY_F11:
			return
		get_viewport().set_input_as_handled()
		if e.pressed and not e.echo:
			if e.physical_keycode == KEY_ESCAPE:
				kapat()
			elif e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E] or Girdi.mi(e, "etkiles"):
				ilerle()

## Yazı bitmemişse tamamlar, bitmişse sonraki satıra geçer.
func ilerle() -> void:
	if _kapaniyor:
		return
	if no >= 0 and harf < _yazi.text.length():
		harf = _yazi.text.length()
		return
	no += 1
	if no >= satirlar.size():
		kapat()
		return
	harf = 0.0
	_yazi.text = Dil.c(satirlar[no][1])  # harf harf açıldığı için uzunluğu çevirisinden sayılır
	_yazi.visible_characters = 0
	var k := kimlik(satirlar[no][0])
	if k.id != "":
		_cagir(k.id)
	Ses.cal("uzerine", -4)

func kapat() -> void:
	if _kapaniyor:
		return
	_kapaniyor = true
	var tw := create_tween()
	tw.tween_property(_kok, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		if _z != null and is_instance_valid(_z):
			_z.durdu = false
		name = "HikayeBitti"
		bitti.emit()
		queue_free())

## Konuşanı boş yana, yer yoksa en uzun süredir susanın yerine koyar.
func _cagir(id: String) -> void:
	_son_soz[id] = no
	if _yer.has(id):
		return
	var y := 0
	if _yer[0] != "":
		y = 1 if _yer[1] == "" or int(_son_soz[_yer[1]]) < int(_son_soz[_yer[0]]) else 0
	if _portre.has(_yer[y]):
		_portre[_yer[y]].visible = false
	_yer[y] = id
	if not _portre.has(id):
		var p := Portre.yap(id, Kayit.silahi(id) if Veri.KAHRAMANLAR.has(id) else {}, Vector2i(420, 420), true)
		p.kamera(Vector3(0, 1.2, 3.0), Vector3(0, 0.8, 0))  # uzun şapkalar ve geniş bulut da sığsın
		_kok.add_child(p)
		_kok.move_child(p, 0)
		_portre[id] = p
	var q: Portre = _portre[id]
	q.visible = true
	q.fig.rotation.y = 0.42 if y == 0 else -0.42
	q.set_meta("giris", 0.0)

func _yerlestir() -> void:
	var s := _kok.size
	var g := minf(1040.0, s.x - 60.0)
	_kutu.size = Vector2(g, 158)
	_kutu.position = Vector2((s.x - g) / 2, s.y - 158 - 26)
	_yazi.position = Vector2(34, 30)
	_yazi.size = Vector2(g - 68, 104)

func _process(dt: float) -> void:
	t += dt
	_yerlestir()
	var once := int(harf)
	if no >= 0 and no < satirlar.size():
		harf = minf(harf + dt * HIZ, _yazi.text.length())
		_yazi.visible_characters = int(harf)
		if int(harf) / 3 != once / 3 and harf < _yazi.text.length():
			Ses.cal("yazi", -9, 0.14)
	var konusan: String = kimlik(satirlar[mini(no, satirlar.size() - 1)][0]).id
	for y in 2:
		if _yer[y] == "":
			continue
		var p: Portre = _portre[_yer[y]]
		var gi := minf(1.0, float(p.get_meta("giris")) + dt * 4.0)
		p.set_meta("giris", gi)
		var bu: bool = _yer[y] == konusan
		var b := lerpf(float(p.get_meta("boy", 0.9)), 1.0 if bu else 0.86, 1.0 - exp(-9.0 * dt))
		p.set_meta("boy", b)
		p.modulate = p.modulate.lerp(Color(1, 1, 1, gi) if bu else Color(0.5, 0.52, 0.72, gi), 1.0 - exp(-9.0 * dt))
		var boy := 430.0 * b
		p.size = Vector2(boy, boy)
		var x := _kutu.position.x + 10.0 - 60.0 * (1.0 - gi) if y == 0 else _kutu.position.x + _kutu.size.x - boy - 10.0 + 60.0 * (1.0 - gi)
		var zip := absf(sin(t * 11.0)) * 7.0 if bu and harf < _yazi.text.length() else 0.0
		p.position = Vector2(x, _kutu.position.y - boy + 40.0 - zip)
	_kok.queue_redraw()
	_kutu.queue_redraw()

func _arka() -> void:
	var s := _kok.size
	_kok.draw_rect(Rect2(Vector2.ZERO, s), Color(0.04, 0.05, 0.16, 0.66))
	Cizim.yazi(_kok, Vector2(30, 46), ad, 26, Color("ffe3b0"), false, 8)

func _kutu_ciz() -> void:
	if no < 0 or no >= satirlar.size():
		return
	var k := kimlik(satirlar[no][0])
	var r := Rect2(Vector2.ZERO, _kutu.size)
	if k.id == "":
		_kutu.draw_style_box(Arayuz.kutu_d(Color("1a1e42", 0.96), 22, Color("e0b66a"), 4, 0), r)
		_yazi.add_theme_color_override("font_color", Color("ffeccb"))
		_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		_kutu.draw_style_box(Arayuz.kutu_d(Color("fff8e8", 0.98), 22, k.renk, 5, 0), r)
		_yazi.add_theme_color_override("font_color", Color("23274f"))
		_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var g := Cizim.gen(k.ad, 21) + 40.0
		var sag: bool = _yer[1] == k.id
		var p := Vector2(_kutu.size.x - g - 28.0 if sag else 28.0, -19.0)
		_kutu.draw_style_box(Arayuz.kutu_d((k.renk as Color).darkened(0.45), 14, k.renk, 3, 0), Rect2(p, Vector2(g, 38)))
		Cizim.yazi(_kutu, p + Vector2(g / 2, 27), k.ad, 21, Color.WHITE, true, 4)
	if harf >= _yazi.text.length():
		var m := Vector2(_kutu.size.x - 30, _kutu.size.y - 24 + sin(t * 5.0) * 3.0)
		_kutu.draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -6), m + Vector2(9, -6), m + Vector2(0, 7)]), Color("ffb84d"))
	Cizim.yazi(_kutu, Vector2(_kutu.size.x - 62, _kutu.size.y - 14), "%d/%d" % [no + 1, satirlar.size()], 13, Color("8d94c9"), true, 0)
