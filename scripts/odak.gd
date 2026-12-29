class_name Odak
extends CanvasLayer
## Menülerde oyun kolu ve ok tuşlarıyla gezinme. Ekranların bundan haberi olması gerekmez: en üstte duran tam ekran
## katmanın içindeki bütün düğme, sürgü ve yazı kutuları bulunur, seçili olana çerçeve çizilir. Ayrıca son kullanılan
## aygıtı izler, kol düğmelerini Girdi eylemlerine çevirir, pencere odağı gidince tek kişilik oyunu durdurur.
##
## İsteğe bağlı ipuçları (set_meta):
##   "geri": Callable        katmanda geri tuşu bunu çağırır ("geri" sinyali olan ekranlarda gerekmez)
##   "sekme": Callable(yon)  L1/R1 bunu -1 ya da 1 ile çağırır
##   "tikla": Callable       düğme olmayan ama seçilebilen Control
##   "odak_ilk": true        katman açılınca seçim bu Control'de ya da içindeki ilk düğmede başlar
##   "odak_yok": true        katman kendi girdisini yönetir; kabul ve geri InputEventAction olarak gider

static var _ben: Odak
var goster := false  # çerçeve görünsün mü: kol ya da ok tuşu kullanılınca açılır, fare oynayınca kapanır
var sec: Control
var _katman: Control
var _aday: Array[Control] = []
var _sekme: Callable
var _merkez := Vector2.INF
var _yas := 0.0  # üstteki katmanın yaşı
var _ara := 0.0
var _tekrar := 0.0
var _cubuk_yon := Vector2.ZERO
var _eksen := {}  # tetiklerin son hâli
var _cerceve := Rect2()
var _c: Control
var t := 0.0

static func kur(ust: Node) -> void:
	if _ben != null and is_instance_valid(_ben):
		return
	_ben = Odak.new()
	ust.add_child(_ben)
	Girdi.kur()

## Ekranda düğmeli bir pencere ya da menü açık mı?
static func pencere_acik() -> bool:
	if _ben == null or not is_instance_valid(_ben):
		return false
	var k = _ben._katman
	if _ben._ara <= -0.1 or (k != null and (not is_instance_valid(k) or k.is_queued_for_deletion() or not k.is_visible_in_tree())):
		_ben._tara()
	return _ben._katman != null

func _ready() -> void:
	layer = 95
	process_mode = PROCESS_MODE_ALWAYS
	_c = Control.new()
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_c)
	_c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_c.draw.connect(_ciz)
	Input.joy_connection_changed.connect(func(_id: int, bagli: bool):
		if not bagli and Girdi.kol:
			_mola())

# ================= tarama =================
func _tara() -> void:
	_ara = 0.0
	var once := _katman
	_katman = null
	_aday.clear()
	_sekme = Callable()
	var l := []  # [katman no, sıra, Control]
	_gez(get_tree().root, 0, l)
	l.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var ekran := get_viewport().get_visible_rect()
	var ilk := -1
	for i in range(l.size() - 1, -1, -1):
		var c: Control = l[i][2]
		if c.mouse_filter == Control.MOUSE_FILTER_STOP and not c is BaseButton and c.get_global_rect().grow(4).encloses(ekran):
			ilk = i
			break
	if ilk >= 0:
		_katman = l[ilk][2]
		for i in range(ilk, l.size()):
			var c: Control = l[i][2]
			if c.has_meta("sekme"):
				_sekme = c.get_meta("sekme")
			if _secilir(c):
				_aday.append(c)
	if _katman != once:
		_yas = 0.0
		sec = null
		_merkez = Vector2.INF

func _gez(n: Node, kat: int, l: Array) -> void:
	for c in n.get_children():
		if c == self or c.is_queued_for_deletion():
			continue
		if c is CanvasLayer:
			if c.visible:
				_gez(c, c.layer, l)
		elif c is Control:
			if c.visible:
				l.append([kat, l.size(), c])
				_gez(c, kat, l)
		elif not n is Node3D and not n is Node2D and not c is SubViewport:  # ekranların kökü; sahnenin içine inilmez
			_gez(c, kat, l)

func _secilir(c: Control) -> bool:
	if c.has_meta("tikla"):
		return true
	if c is BaseButton:
		return not c.disabled and c.mouse_filter != Control.MOUSE_FILTER_IGNORE
	return c is Slider or (c is LineEdit and c.editable)

static func _kaydirma(c: Control) -> ScrollContainer:
	var p := c.get_parent()
	while p is Control:
		if p is ScrollContainer:
			return p
		p = p.get_parent()
	return null

func _gecerli() -> bool:
	return sec != null and is_instance_valid(sec) and _aday.has(sec)

func _ilk() -> Control:
	if _merkez != Vector2.INF:  # ekran yeniden kuruldu: aynı yerdeki düğme
		var en: Control = null
		for c in _aday:
			if en == null or c.get_global_rect().get_center().distance_to(_merkez) < en.get_global_rect().get_center().distance_to(_merkez):
				en = c
		return en
	for c in _aday:
		var p: Node = c
		while p is Control:
			if p.has_meta("odak_ilk"):
				return c
			p = p.get_parent()
	return _aday[0] if not _aday.is_empty() else null

func _sec_ayarla(c: Control, sesli := true) -> void:
	if c == sec:
		return
	if sec != null and is_instance_valid(sec):
		sec.mouse_exited.emit()
	sec = c
	if c == null:
		return
	if sesli and not c is BaseButton:
		Ses.cal("uzerine", -4)
	c.mouse_entered.emit()
	var k := _kaydirma(c)
	if k:
		k.ensure_control_visible(c)
	_merkez = c.get_global_rect().get_center()

# ================= gezinme =================
func _git(yon: Vector2) -> void:
	_tara()
	if _aday.is_empty():
		return
	goster = true
	if not _gecerli():
		_sec_ayarla(_ilk())
		return
	if sec is Slider and yon.y == 0.0:
		sec.value += sec.step * (2.0 if sec.max_value / sec.step > 15.0 else 1.0) * yon.x
		return
	var r := sec.get_global_rect()
	var kay := _kaydirma(sec)
	var en: Control = null
	var puan := INF
	for c in _aday:
		if c == sec:
			continue
		var q := c.get_global_rect()
		var ck := _kaydirma(c)
		if ck and ck != kay and not ck.get_global_rect().intersects(q):
			continue  # başka bir listenin görünmeyen satırı
		var d := q.get_center() - r.get_center()
		var ileri := d.dot(yon)
		if ileri < 6.0:
			continue
		var bos: float  # yön boyunca kenarlar arası boşluk
		var yan: float  # öbür eksende örtüşmeme
		if yon.x != 0.0:
			bos = maxf(0.0, (q.position.x - r.end.x) if yon.x > 0.0 else (r.position.x - q.end.x))
			yan = maxf(0.0, maxf(q.position.y - r.end.y, r.position.y - q.end.y))
		else:
			bos = maxf(0.0, (q.position.y - r.end.y) if yon.y > 0.0 else (r.position.y - q.end.y))
			yan = maxf(0.0, maxf(q.position.x - r.end.x, r.position.x - q.end.x))
		var p := bos + ileri * 0.25 + yan * 2.6 + absf(d.dot(yon.orthogonal())) * 0.12 + (90.0 if ck != kay else 0.0)
		if p < puan:
			puan = p
			en = c
	if en:
		_sec_ayarla(en)
	elif kay:
		kay.scroll_vertical += int(yon.y * 90.0)

func _kabul() -> void:
	_tara()
	if _yas < 0.3:  # dövüşte basılan tuş yeni açılan pencerede seçim yapmasın
		return
	if not _gecerli():
		goster = true
		_sec_ayarla(_ilk())
		return
	if not goster:
		goster = true
		return
	_merkez = sec.get_global_rect().get_center()
	if sec.has_meta("tikla"):
		(sec.get_meta("tikla") as Callable).call()
	elif sec is LineEdit:
		sec.grab_focus()
	elif sec is BaseButton:
		if sec.toggle_mode:
			sec.button_pressed = not sec.button_pressed
		sec.pressed.emit()
	_ara = 0.0

func _geri() -> void:
	_tara()
	var p: Node = _katman
	while p != null:
		if p.has_meta("geri"):
			(p.get_meta("geri") as Callable).call()
			return
		if p.has_signal("geri"):
			Ses.cal("tik")
			p.emit_signal("geri")
			return
		p = p.get_parent()
	_esc()

func _esc() -> void:  # Esc'i bilen bütün ekranlar kolun geri ve mola düğmesini de böylece bilir
	for b in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_ESCAPE
		e.physical_keycode = KEY_ESCAPE
		e.pressed = b
		_gonder(e)

var _yapay := false
func _gonder(e: InputEvent) -> void:
	_yapay = true
	get_viewport().push_input(e)
	_yapay = false

func _eylem(ad: String) -> void:
	var e := InputEventAction.new()
	e.action = ad
	e.pressed = true
	_gonder(e)

# ================= olaylar =================
func _aygit(kolda: bool) -> void:
	if Girdi.kol == kolda:
		return
	Girdi.kol = kolda
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if kolda else Input.MOUSE_MODE_VISIBLE
	get_tree().call_group("tus_simgesi", "queue_redraw")

func _input(e: InputEvent) -> void:
	if _yapay:
		return
	if e is InputEventMouseMotion:
		if e.relative.length() > 2.0:
			_aygit(false)
			goster = false
	elif e is InputEventMouseButton:
		_aygit(false)
		goster = false
	elif e is InputEventKey:
		if not e.pressed:
			return
		_aygit(false)
		_klavye(e)
	elif e is InputEventJoypadButton:
		Girdi.cihaz = e.device
		_aygit(true)
		if e.pressed:
			_kol_dugmesi("d%d" % e.button_index)
			get_viewport().set_input_as_handled()
	elif e is InputEventJoypadMotion:
		if absf(e.axis_value) > 0.4:
			Girdi.cihaz = e.device
			_aygit(true)
		if e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			var basili: bool = e.axis_value > 0.5
			if basili and not _eksen.get(e.axis, false):
				_kol_dugmesi("e%d+" % e.axis)
			_eksen[e.axis] = basili

## Ok tuşları ve Enter yalnızca menüde iş görür; oyunda ve kampta yürürken dokunmaz.
func _klavye(e: InputEventKey) -> void:
	var y: Vector2 = {KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN, KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT}.get(e.physical_keycode, Vector2.ZERO)
	var enter: bool = e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]
	if y == Vector2.ZERO and not enter:
		return
	_tara()
	var f := get_viewport().gui_get_focus_owner()
	if _katman == null or _katman.has_meta("odak_yok") or f is LineEdit or f is TextEdit:
		return
	if y != Vector2.ZERO:
		_git(y)
	elif not e.echo and goster and _gecerli():
		_kabul()

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE and not _yapay:
		_tara()  # Esc'i kendi dinlemeyen ekranlar (market, kahramanlar, tüccar...) da geri dönsün
		var p: Node = _katman
		while p != null:
			if p.has_meta("geri") or p.has_signal("geri"):
				_geri()
				return
			p = p.get_parent()

func _kol_dugmesi(kd: String) -> void:
	_tara()
	if _katman == null:
		if kd == "d0":  # kampta konuşmak için alışılmış düğme
			_eylem("kabul")
		elif kd == "d1":
			_eylem("geri")
		for ad in Girdi.EYLEM:
			if kd in Girdi.kodlar(ad, true):
				if ad == "mola":
					_esc()
				else:
					_eylem(ad)
		return
	var ozel := _katman.has_meta("odak_yok")
	match kd:
		"d0":
			if ozel: _eylem("kabul")
			else: _kabul()
		"d1", "d6":
			if ozel: _eylem("geri")
			else: _geri()
		"d9", "d10":
			if _sekme.is_valid():
				Ses.cal("tik")
				_sekme.call(-1 if kd == "d9" else 1)
				_ara = 0.0
		"d11", "d12", "d13", "d14":
			if not ozel:
				_git([Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][int(kd.substr(1)) - 11])
				_tekrar = 0.38

func _process(dt: float) -> void:
	t += dt
	_yas += dt
	_ara -= dt
	if not Girdi.kol and not goster:
		if _c.visible:
			_c.visible = false
		return
	if _ara <= -0.12:
		_tara()
		if _katman != null and not _katman.has_meta("odak_yok") and not _gecerli() and (Girdi.kol or goster):
			goster = true
			_sec_ayarla(_ilk(), false)
	if _katman != null and Girdi.kol and not _katman.has_meta("odak_yok"):
		var y := Girdi.cubuk(false)
		for i in 4:
			if Input.is_joy_button_pressed(Girdi.cihaz, 11 + i):
				y = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][i]
		var yon := Vector2.ZERO
		if y.length() > 0.55:
			yon = Vector2(signf(y.x), 0) if absf(y.x) > absf(y.y) else Vector2(0, signf(y.y))
		_tekrar -= dt
		if yon == Vector2.ZERO:
			_tekrar = 0.0
		elif yon != _cubuk_yon or _tekrar <= 0.0:
			if not (yon != _cubuk_yon and _tekrar > 0.3):  # yön düğmesi olayı zaten işlendi
				_git(yon)
				_tekrar = 0.38 if yon != _cubuk_yon else 0.13
		_cubuk_yon = yon
		var kay := Girdi.cubuk(true).y  # sağ çubuk listeyi kaydırır
		if absf(kay) > 0.2:
			var k := _kaydirma(sec) if _gecerli() else null
			if k == null:
				for c in _katman.find_children("*", "ScrollContainer", true, false):
					if c.is_visible_in_tree():
						k = c
			if k:
				k.scroll_vertical += int(kay * 900.0 * dt)
	_c.visible = true
	_c.queue_redraw()

func _ciz() -> void:
	if _katman == null or not is_instance_valid(_katman) or _katman.has_meta("odak_yok"):
		_cerceve = Rect2()
		return
	if goster and _gecerli() and sec.is_visible_in_tree():
		var r := sec.get_global_rect().grow(5.0 + sin(t * 5.0) * 1.5)
		var k := _kaydirma(sec)
		if k:
			r = r.intersection(k.get_global_rect().grow(6))
		_cerceve = r if _cerceve.size == Vector2.ZERO or _cerceve.get_center().distance_to(r.get_center()) < 3.0 else Rect2(_cerceve.position.lerp(r.position, 0.4), _cerceve.size.lerp(r.size, 0.4))
		var s := Arayuz.kutu_d(Color(1, 1, 1, 0.07), 17, Color("05071a"), 6, 0)
		_c.draw_style_box(s, _cerceve.grow(1))
		_c.draw_style_box(Arayuz.kutu_d(Color(1, 1, 1, 0.0), 16, Color("7df3ff"), 4, 0), _cerceve)
		if sec.tooltip_text != "":
			var g := Cizim.gen(sec.tooltip_text, 15) + 22.0
			var p := Vector2(clampf(r.get_center().x - g / 2.0, 6.0, _c.size.x - g - 6.0), r.end.y + 5.0 if r.end.y < _c.size.y - 40.0 else r.position.y - 33.0)
			_c.draw_style_box(Arayuz.kutu_d(Color("05071a"), 8, Color("7df3ff"), 2, 0), Rect2(p, Vector2(g, 27)))
			Cizim.yazi(_c, p + Vector2(g / 2.0, 19), sec.tooltip_text, 15, Color.WHITE, true, 0)
	if Girdi.kol:
		var l := [["kabul", "seç"]]
		if _geri_var():
			l.append(["geri", "geri"])
		if _sekme.is_valid():
			l.append(["sekme_sol", ""])
			l.append(["sekme_sag", "sekme"])
		var w := 0.0
		for q in l:
			w += Girdi.gen(q[0], 9.0) + 6.0 + (Cizim.gen(q[1], 13) + 14.0 if q[1] != "" else 0.0)
		var p := Vector2(_c.size.x - w - 10.0, _c.size.y - 25.0)
		_c.draw_style_box(Arayuz.kutu_d(Color(0.02, 0.03, 0.1, 0.78), 9, Color(0, 0, 0, 0), 0, 0), Rect2(p, Vector2(w + 6.0, 24)))
		var x := p.x + 8.0
		for q in l:
			var gn := Girdi.gen(q[0], 9.0)
			Girdi.ciz(_c, q[0], Vector2(x + gn / 2.0, p.y + 12.0), 9.0)
			x += gn + 6.0
			if q[1] != "":
				Cizim.yazi(_c, Vector2(x, p.y + 17.0), q[1], 13, Color("e4dcf4"), false, 0)
				x += Cizim.gen(q[1], 13) + 14.0

func _geri_var() -> bool:
	var p: Node = _katman
	while p != null:
		if p.has_meta("geri") or p.has_signal("geri") or p.has_meta("mola"):
			return true
		p = p.get_parent()
	return false

# ================= pencere odağı =================
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT or n == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_mola()

## Tek kişilik zindanda, pencere açık değilse mola verir. Ortak oyunda dünya durmaz.
func _mola() -> void:
	for ust in get_tree().get_nodes_in_group("zindan"):
		if ust.oyuncular.size() == 1 and ust.bot == null and not ust.durdu and not ust.bitti:
			ust.hud.mola_ac()
