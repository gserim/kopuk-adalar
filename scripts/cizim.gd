class_name Cizim
## Karakter, canavar ve eşya çizimleri. Resim dosyası yok, her şey kodla çiziliyor.
## Bütün figürlerin başlangıç noktası (0,0) ayak hizasıdır, yukarısı eksi y.

const KONTUR := Color("1b1f3b")
static var parlak := 0.0  # 0..1, vurulunca beyaza parlama
static var taban := Transform2D.IDENTITY
static var _birim := PackedVector2Array()
static var _font: FontVariation

# ---------- yardımcılar ----------
static func basla(k: CanvasItem, poz: Vector2, olcek := Vector2.ONE, don := 0.0) -> void:
	taban = Transform2D(don, olcek, 0.0, poz)
	k.draw_set_transform_matrix(taban)

static func yerel(k: CanvasItem, poz: Vector2, don := 0.0, olcek := Vector2.ONE) -> void:
	k.draw_set_transform_matrix(taban * Transform2D(don, olcek, 0.0, poz))

static func don(k: CanvasItem) -> void:
	k.draw_set_transform_matrix(taban)

static func bitir(k: CanvasItem) -> void:
	k.draw_set_transform_matrix(Transform2D.IDENTITY)
	parlak = 0.0

static func rk(c: Color) -> Color:
	return c.lerp(Color(1, 1, 1, c.a), parlak) if parlak > 0.0 else c

static func sekil(k: CanvasItem, n: PackedVector2Array, renk: Color, kal := 2.5) -> void:
	k.draw_colored_polygon(n, rk(renk))
	if kal > 0.0:
		var c := n.duplicate()
		c.append(n[0])
		c.append(n[1])
		k.draw_polyline(c, KONTUR, kal, true)

static func p(d: Array) -> PackedVector2Array:
	var n := PackedVector2Array()
	for i in range(0, d.size(), 2):
		n.append(Vector2(d[i], d[i + 1]))
	return n

static func elips(k: CanvasItem, m: Vector2, rx: float, ry: float, renk: Color, kal := 2.5, aci := 0.0) -> void:
	if _birim.is_empty():
		for i in 22:
			_birim.append(Vector2.from_angle(TAU * i / 22.0))
	var n := PackedVector2Array()
	n.resize(22)
	var ca := cos(aci)
	var sa := sin(aci)
	for i in 22:
		var x := _birim[i].x * rx
		var y := _birim[i].y * ry
		n[i] = m + Vector2(x * ca - y * sa, x * sa + y * ca)
	sekil(k, n, renk, kal)

static func golge(k: CanvasItem, rx: float) -> void:
	elips(k, Vector2.ZERO, rx, rx * 0.36, Color(0.08, 0.1, 0.25, 0.28), 0.0)

static func goz(k: CanvasItem, m: Vector2, r: float) -> void:
	elips(k, m, r * 0.8, r, KONTUR, 0.0)
	k.draw_circle(m + Vector2(r * 0.25, -r * 0.35), r * 0.33, Color.WHITE)

static func font() -> Font:
	if _font == null:
		_font = FontVariation.new()
		_font.base_font = ThemeDB.fallback_font
		_font.variation_embolden = 0.9
	return _font

## Ayarlardaki yazı boyu: küçük yazılar daha çok, başlıklar neredeyse hiç büyümez.
static var yazi_boyu := 0
static var denetim := Callable()  # test: taşan yazıları yakalamak için
static func boyut(b: int) -> int:
	return b if yazi_boyu == 0 or b > 24 else b + roundi(clampf((26 - b) * 0.2, 1.0, 3.0))

## Yazının ekrandaki genişliği; çevirisi ve yazı boyu ayarıyla birlikte.
static func gen(metin: String, boy: int) -> float:
	return font().get_string_size(Dil.c(metin), HORIZONTAL_ALIGNMENT_LEFT, -1, boyut(boy)).x

static func yazi(k: CanvasItem, poz: Vector2, metin: String, boy: int, renk := Color.WHITE, orta := true, kontur := 6) -> void:
	var f := font()
	if metin.length() > 3 and metin[1] == ":" and Girdi.ONEK.has(metin.substr(0, 3)):  # "E: aç" güncel tuşun simgesiyle çizilir
		Girdi.ipucu(k, poz, Girdi.ONEK[metin.substr(0, 3)], metin.substr(3), boy, renk, orta, kontur)
		return
	metin = Dil.c(metin)
	boy = boyut(boy)
	if denetim.is_valid():
		denetim.call(k, poz, metin, boy, orta)
	if orta:
		poz.x -= f.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x / 2.0
	if kontur > 0:
		k.draw_string_outline(f, poz, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, kontur, Color(KONTUR, renk.a))
	k.draw_string(f, poz, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)

# ---------- silahlar (sap elde (0,0), +x yönünde uzanır) ----------
static func silah(k: CanvasItem, s: Dictionary, gerilme := 0.0) -> void:
	var renk: Color = Veri.NADIRLIK[int(s.nadirlik)].renk
	var koyu := renk.darkened(0.3)
	if s.tip == "cekic":
		sekil(k, p([-12, -2.5, 38, -2.5, 38, 2.5, -12, 2.5]), Color("8a5a3c"), 2.0)
		match int(s.bicim):
			0:
				sekil(k, p([30, -15, 50, -15, 50, 15, 30, 15]), renk)
				sekil(k, p([30, -15, 50, -15, 50, -9, 30, -9]), koyu, 1.5)
				sekil(k, p([30, 9, 50, 9, 50, 15, 30, 15]), koyu, 1.5)
			1:
				sekil(k, p([28, -19, 52, -14, 52, 14, 28, 19, 33, 0]), renk)
				k.draw_circle(Vector2(43, 0), 5, koyu)
			2:
				sekil(k, p([28, -12, 36, -20, 52, -12, 52, 10, 28, 16]), renk)
				sekil(k, p([52, -12, 62, -2, 52, 10]), koyu)
	elif s.tip == "kapak":
		var b := int(s.bicim)
		var ry: float = [21.0, 25.0, 23.0][b]
		elips(k, Vector2(2, 0), 9, ry, koyu)
		elips(k, Vector2(5, 0), 8, ry * 0.86, renk, 2.0)
		if b == 1:
			for i in [-1, 0, 1]:
				k.draw_circle(Vector2(6, i * 11), 2.6, koyu)
		elif b == 2:
			sekil(k, p([8, -9, 20, 0, 8, 9]), koyu, 2.0)
		if b != 1:
			elips(k, Vector2(13, 0), 4, 5.5, Color("8a5a3c"), 2.0)
	elif s.tip == "boru":
		var b := int(s.bicim)
		var kal: float = [7.0, 6.0, 10.0][b]
		for y in ([-6.0, 6.0] if b == 1 else [0.0]):
			sekil(k, p([-14, y - kal, 30, y - kal, 30, y + kal, -14, y + kal]), renk)
			sekil(k, p([26, y - kal - 2, 34, y - kal - 2, 34, y + kal + 2, 26, y + kal + 2]), koyu, 2.0)
			sekil(k, p([2, y - kal, 8, y - kal, 8, y + kal, 2, y + kal]), koyu, 1.5)
		sekil(k, p([-4, kal, 3, kal, 1, kal + 10, -6, kal + 10]), Color("8a5a3c"), 2.0)
	elif s.tip == "tabanca":
		var b := int(s.bicim)
		sekil(k, p([-6, 0, 3, 0, 0, 14, -8, 14]), Color("8a5a3c"), 2.0)
		sekil(k, p([-9, -8, 16, -8, 16, 4, -9, 4]), renk)
		sekil(k, p([16, -5, 28, -5, 28, 1, 16, 1]), koyu, 2.0)
		if b == 0:
			elips(k, Vector2(2, -10), 6, 6, koyu, 2.0)
		elif b == 1:
			sekil(k, p([-6, -8, 6, -8, 4, -18, -4, -18]), koyu, 2.0)
		else:
			sekil(k, p([-9, -13, 12, -13, 16, -8, -9, -8]), koyu, 2.0)
	elif s.tip == "zemberek":
		sekil(k, p([-14, -3, 20, -3, 20, 3, -14, 3]), Color("8a5a3c"), 2.0)
		var n := PackedVector2Array()
		for i in 13:
			var a := lerpf(-1.0, 1.0, i / 12.0)
			n.append(Vector2(18.0 - 9.0 * a * a, a * 18.0))
		k.draw_polyline(n, KONTUR, 8.0, true)
		k.draw_polyline(n, renk, 4.5, true)
		for i in 2 + int(s.bicim):
			elips(k, Vector2(-8 + i * 6, 0), 2.4, 5.5, koyu, 1.5)
	elif s.tip == "simit":
		k.draw_arc(Vector2(4, 0), 14, 0, TAU, 30, KONTUR, 13.0, true)
		k.draw_arc(Vector2(4, 0), 14, 0, TAU, 30, Color("c9823e"), 8.5, true)
		for i in 9:
			k.draw_circle(Vector2(4, 0) + Vector2.from_angle(i * 0.7) * 14, 1.3, Color("fff0c8"))
		for i in 3 + int(s.bicim):
			var y := Vector2.from_angle(TAU * i / (3 + int(s.bicim)) + 0.4)
			sekil(k, PackedVector2Array([Vector2(4, 0) + y * 20 + y.orthogonal() * 4, Vector2(4, 0) + y * 29, Vector2(4, 0) + y * 20 - y.orthogonal() * 4]), renk, 1.8)
	elif s.tip == "yatagan":
		sekil(k, p([-16, -3, -2, -3, -2, 3, -16, 3]), Color("8a5a3c"), 2.0)
		sekil(k, p([0, -5, 12, -9, 24, -5, 36, -6, 46, -12, 42, 0, 30, 4, 18, 4, 8, 1, 0, 5]), renk)
		sekil(k, p([-3, -8, 2, -8, 2, 8, -3, 8]), Color("e8c25a"), 2.0)
		if int(s.bicim) > 0:
			k.draw_line(Vector2(8, -3), Vector2(34, -1), koyu, 2.0, true)
	elif s.tip == "usturlap":
		k.draw_line(Vector2(-22, 0), Vector2(-8, 0), KONTUR, 7.0, true)
		k.draw_line(Vector2(-22, 0), Vector2(-8, 0), Color("8a5a3c"), 3.5, true)
		k.draw_arc(Vector2(8, 0), 16, 0, TAU, 32, KONTUR, 8.0, true)
		k.draw_arc(Vector2(8, 0), 16, 0, TAU, 32, renk, 4.0, true)
		elips(k, Vector2(8, 0), 6, 15, Color(0, 0, 0, 0), 2.0, 0.6 + int(s.bicim) * 0.5)
		yildiz(k, Vector2(8, 0), 7, Color("ffe9a8"))
	elif s.tip == "ney":
		var b := int(s.bicim)
		var uz: float = [44.0, 38.0, 32.0][b]
		var kal: float = [3.2, 4.2, 5.0][b]
		sekil(k, p([0, -kal * 0.7, uz, -kal, uz, kal, 0, kal * 0.7]), renk, 2.0)
		sekil(k, p([-4, -kal - 0.5, 3, -kal - 0.5, 3, kal + 0.5, -4, kal + 0.5]), koyu, 1.6)
		for i in 5:
			k.draw_circle(Vector2(uz * (0.35 + i * 0.12), 0), 1.4, KONTUR)
		if b == 2:
			sekil(k, p([uz - 2, -kal, uz + 8, -kal - 5, uz + 8, kal + 5, uz - 2, kal]), koyu, 2.0)
	else:
		var g := 16.0 * gerilme
		var uc: float = [27.0, 31.0, 29.0][int(s.bicim)]
		k.draw_polyline(PackedVector2Array([Vector2(-3, -uc), Vector2(-3 - g, 0), Vector2(-3, uc)]), Color("fff6dc"), 1.8, true)
		var n := PackedVector2Array()
		for i in 13:
			var a := lerpf(-1.0, 1.0, i / 12.0)
			n.append(Vector2(13.0 * (1.0 - a * a) - 3.0, a * uc))
		k.draw_polyline(n, KONTUR, 9.0, true)
		k.draw_polyline(n, rk(renk), 5.0, true)
		if int(s.bicim) == 1:
			for y in [-14.0, 14.0]:
				sekil(k, p([6, y - 4, 17, y, 6, y + 4]), koyu, 1.5)
		elif int(s.bicim) == 2:
			sekil(k, p([-3, -uc, 8, -uc - 9, 3, -uc + 6]), koyu, 1.5)
			sekil(k, p([-3, uc, 8, uc + 9, 3, uc - 6]), koyu, 1.5)
		sekil(k, p([6, -6, 13, -6, 13, 6, 6, 6]), Color("8a5a3c"), 1.5)
		if gerilme > 0.05:
			ok_ciz(k, Vector2(14 - g, 0), renk)

static func ok_ciz(k: CanvasItem, m: Vector2, renk: Color) -> void:
	k.draw_line(m + Vector2(-16, 0), m + Vector2(14, 0), KONTUR, 5.0, true)
	k.draw_line(m + Vector2(-16, 0), m + Vector2(14, 0), Color("c99a62"), 2.4, true)
	sekil(k, PackedVector2Array([m + Vector2(11, -5), m + Vector2(23, 0), m + Vector2(11, 5)]), renk, 1.8)
	sekil(k, PackedVector2Array([m + Vector2(-20, -5), m + Vector2(-10, 0), m + Vector2(-20, 5)]), Color("f4efe2"), 1.5)

# ---------- harita süsü ----------
static func buzcuk(k: CanvasItem, poz: Vector2, s: float, t: float) -> void:
	basla(k, poz)
	golge(k, 20 * s)
	basla(k, poz + Vector2(0, -absf(sin(t * 3.5)) * 5.0), Vector2.ONE * s)
	_buzcuk(k, 0.0)
	bitir(k)

static func _buzcuk(k: CanvasItem, h: float) -> void:
	elips(k, Vector2(-8, -4), 6, 4.5, Color("3f6f9e"))
	elips(k, Vector2(8, -4), 6, 4.5, Color("3f6f9e"))
	sekil(k, p([-17, -9, -20, -26, -9, -41, 10, -44, 20, -28, 17, -9]), Color("8fd6f2"))
	sekil(k, p([-9, -41, 10, -44, 5, -32, -6, -30]), Color("d9f6ff"), 0.0)
	sekil(k, p([-17, -9, -20, -26, -6, -30, -5, -9]), Color("6cbce2"), 0.0)
	sekil(k, p([-22, -31, -16, -44, -4, -51, 12, -50, 22, -36, 13, -38, 6, -33, -2, -39, -12, -33]), Color("f6fcff"), 2.0)
	elips(k, Vector2(6, -23), 9.5, 9.5, Color("fffbe8"), 2.0)
	k.draw_circle(Vector2(9, -23), 4.6 - h * 1.5, Color("c0392b") if h > 0.0 else KONTUR)
	k.draw_line(Vector2(-3, -34), Vector2(13, -31 + h * 2.0), KONTUR, 3.0, true)
	k.draw_polyline(p([1, -12, 5, -14, 9, -12, 13, -14]), KONTUR, 2.0, true)

# ---------- eşya ve dekor ----------
static func elmas(k: CanvasItem, m: Vector2, r: float) -> void:
	sekil(k, PackedVector2Array([m + Vector2(-r * 0.6, -r * 0.8), m + Vector2(r * 0.6, -r * 0.8), m + Vector2(r, -r * 0.2), m + Vector2(0, r), m + Vector2(-r, -r * 0.2)]), Color("5fd3f5"), 2.0)
	k.draw_colored_polygon(PackedVector2Array([m + Vector2(-r * 0.45, -r * 0.6), m + Vector2(r * 0.3, -r * 0.6), m + Vector2(0, -r * 0.15), m + Vector2(-r * 0.6, -r * 0.2)]), Color("d9faff"))

static func disli(k: CanvasItem, m: Vector2, r: float, aci: float, renk: Color) -> void:
	var n := PackedVector2Array()
	for i in 32:
		n.append(m + Vector2.from_angle(aci + TAU * i / 32.0) * (r * 1.28 if i % 4 < 2 else r))
	sekil(k, n, renk, 2.0)
	k.draw_circle(m, r * 0.38, KONTUR)

static func yildiz(k: CanvasItem, m: Vector2, r: float, renk: Color) -> void:
	var n := PackedVector2Array()
	for i in 10:
		n.append(m + Vector2.from_angle(-PI / 2 + TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.52))
	sekil(k, n, renk, 1.5)

static func sandik(k: CanvasItem, poz: Vector2, olcek: float, renk: Color, acik: float, buz: float, titre := 0.0) -> void:
	basla(k, poz)
	golge(k, 30 * olcek)
	basla(k, poz + Vector2(sin(titre * 55.0) * 2.5 * minf(titre, 1.0), 0), Vector2.ONE * olcek)
	if acik > 0.0:
		sekil(k, p([-26, -26, -30, -26 - 22 * acik, 30, -26 - 22 * acik, 26, -26]), Color("5b3a52"))
		k.draw_colored_polygon(p([-24, -26, -60, -110, 60, -110, 24, -26]), Color(1, 0.93, 0.6, 0.25 * acik))
	sekil(k, p([-27, -28, 27, -28, 24, 0, -24, 0]), Color("9c5f7e"))
	for x in [-16.0, 16.0]:
		sekil(k, p([x - 4, -28, x + 4, -28, x + 3, 0, x - 3, 0]), renk, 1.8)
	if acik <= 0.0:
		sekil(k, p([-29, -28, -25, -42, 0, -47, 25, -42, 29, -28]), Color("b8728f"))
		for x in [-16.0, 16.0]:
			sekil(k, p([x - 4, -28, x * 0.92 - 4, -44, x * 0.92 + 4, -44, x + 4, -28]), renk, 1.8)
		elips(k, Vector2(0, -25), 7, 7, renk, 2.0)
		k.draw_circle(Vector2(0, -25), 2.4, KONTUR)
	if buz > 0.0:
		var c := Color(0.62, 0.9, 1.0, 0.62)
		sekil(k, PackedVector2Array([Vector2(-36, 4), Vector2(-38, -34 * buz - 4), Vector2(-18, -58 * buz), Vector2(8, -64 * buz), Vector2(34, -46 * buz), Vector2(38, 4)]), c, 2.5)
		k.draw_line(Vector2(-24, -40 * buz), Vector2(-10, -52 * buz), Color(1, 1, 1, 0.9), 4.0, true)

static func mangal(k: CanvasItem, poz: Vector2, yanik: bool, t: float) -> void:
	basla(k, poz)
	golge(k, 24)
	for x in [-13.0, 13.0]:
		k.draw_line(Vector2(x, -14), Vector2(x * 1.4, 0), KONTUR, 5.0, true)
	if yanik:
		for v in [[-9, 24, 0.0], [8, 28, 2.0], [0, 40, 4.0]]:
			var y: float = v[1] + sin(t * 11.0 + v[2]) * 5.0
			sekil(k, p([v[0] - 9, -20, v[0] + sin(t * 7.0 + v[2]) * 4.0, -20 - y, v[0] + 9, -20]), Color("ff8a2b"), 0.0)
			sekil(k, p([v[0] - 5, -20, v[0] + sin(t * 9.0 + v[2]) * 3.0, -20 - y * 0.6, v[0] + 5, -20]), Color("ffe05c"), 0.0)
	sekil(k, p([-22, -24, 22, -24, 15, -10, -15, -10]), Color("7a4b46"))
	k.draw_line(Vector2(-20, -21), Vector2(20, -21), Color("ffb03b") if yanik else Color("a9b6cc"), 3.0)
	bitir(k)

static func cam(k: CanvasItem, poz: Vector2, s: float, ust: Color, alt: Color) -> void:
	basla(k, poz, Vector2.ONE * s)
	golge(k, 22)
	sekil(k, p([-4, -14, 4, -14, 5, 0, -5, 0]), Color("6a4a3e"))
	for i in 3:
		var y := -10.0 - i * 18.0
		var g := 25.0 - i * 6.0
		sekil(k, p([-g, y, 0, y - 32, g, y, g * 0.4, y + 4, -g * 0.4, y + 4]), alt)
		sekil(k, p([-g * 0.55, y - 14, 0, y - 32, g * 0.55, y - 14, g * 0.2, y - 9, -g * 0.15, y - 12]), ust, 0.0)
	bitir(k)

static func kristal(k: CanvasItem, poz: Vector2, s: float) -> void:
	basla(k, poz, Vector2.ONE * s)
	golge(k, 20)
	sekil(k, p([-18, 0, -22, -24, -10, 0]), Color("6cbce2"))
	sekil(k, p([-10, 0, -8, -40, 2, -52, 10, -36, 9, 0]), Color("8fd6f2"))
	sekil(k, p([1, 0, 2, -52, 10, -36, 9, 0]), Color("c9f1fd"), 0.0)
	sekil(k, p([7, 0, 18, -28, 20, 0]), Color("a9e3f7"))
	bitir(k)
