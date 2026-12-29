class_name Bildirim
extends CanvasLayer
## Her ekranın üstünde duran küçük katman: başarım bildirimi (üst orta) ve kahraman lafı (sol alt).
## İlk ihtiyaçta kendini köke ekler; ekranlar arasında silinmez.

static var _ben: Bildirim
var _sira: Array = []  # {ikon, baslik, yazi, t}
var _laf := {}
var _c: Control
const SURE := 3.8

static func _al() -> Bildirim:
	if _ben == null or not is_instance_valid(_ben):
		_ben = Bildirim.new()
		_ben.layer = 70
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_ben)
	return _ben

static func yaz(ikon: String, baslik: String, yazi: String) -> void:
	_al()._sira.append({"ikon": ikon, "b": baslik, "y": yazi, "t": 0.0})

static func basarim(id: String) -> void:
	yaz(Basarim.LISTE[id].ikon, "Başarım: " + Basarim.LISTE[id].ad, "Ödülü Günlük'te: " + Basarim.odul_yazisi(id))
	_al()._sira[-1].ses = true

## Kahramana durumuna uygun kısa bir laf ettirir.
static func laf(kim: String, durum: String, gecikme := 0.0) -> void:
	if not Hikaye.acik() or not VeriHikaye.LAF.has(kim):
		return
	var l: Array = VeriHikaye.LAF[kim][durum]
	_al()._laf = {"kim": kim, "y": l[randi() % l.size()], "t": -gecikme}

func _ready() -> void:
	_c = Control.new()
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_c)
	_c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_c.draw.connect(_ciz)

func _process(dt: float) -> void:
	if not _sira.is_empty():
		var q: Dictionary = _sira[0]
		if q.t == 0.0 and q.has("ses"):
			Ses.cal("basarim", 0, 0.0)
		q.t += dt * (1.0 if _sira.size() < 4 else 2.0)
		if q.t > SURE:
			_sira.pop_front()
	if not _laf.is_empty():
		_laf.t += dt
		if _laf.t > 4.2:
			_laf = {}
	_c.queue_redraw()

func _ciz() -> void:
	var s := _c.size
	if not _sira.is_empty():
		var q: Dictionary = _sira[0]
		var a := smoothstep(0.0, 0.25, q.t) * (1.0 - smoothstep(SURE - 0.3, SURE, q.t))
		var g := maxf(Cizim.gen(q.b, 19), Cizim.gen(q.y, 15)) + 92.0
		var p := Vector2((s.x - g) / 2, 78.0 - 30.0 * (1.0 - a))
		var k := Arayuz.kutu(Color(0.1, 0.12, 0.26, 0.96 * a), 16, Color(0.88, 0.71, 0.42, a), 3, 0)
		_c.draw_style_box(k, Rect2(p, Vector2(g, 60)))
		if a > 0.5:
			Ikon.ciz(_c, q.ikon, p + Vector2(36, 30), 18)
		Cizim.yazi(_c, p + Vector2(66, 26), q.b, 19, Color(1.0, 0.85, 0.54, a), false, 4)
		Cizim.yazi(_c, p + Vector2(66, 47), q.y, 15, Color(1, 1, 1, a), false, 4)
	if not _laf.is_empty() and _laf.t > 0.0:
		var a := smoothstep(0.0, 0.2, _laf.t) * (1.0 - smoothstep(3.9, 4.2, _laf.t))
		var h: Dictionary = Veri.KAHRAMANLAR[_laf.kim]
		var g := maxf(Cizim.gen(_laf.y, 17), 90.0) + 36.0
		var p := Vector2(20.0 - 20.0 * (1.0 - a), s.y - 96.0)
		_c.draw_style_box(Arayuz.kutu_d(Color(1.0, 0.98, 0.92, 0.95 * a), 16, Color(h.renk, a), 3, 0), Rect2(p, Vector2(g, 60)))
		Cizim.yazi(_c, p + Vector2(18, 24), h.ad, 15, Color((h.renk as Color).darkened(0.35), a), false, 0)
		Cizim.yazi(_c, p + Vector2(18, 46), _laf.y, 17, Color(0.14, 0.15, 0.31, a), false, 0)
