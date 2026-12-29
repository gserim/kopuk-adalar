class_name Girdi
## Oyunun tek girdi haritası: klavye, fare ve oyun kolu tuşları, kolla nişan, ekrandaki tuş simgeleri.
## Yeni bir tuş gerekiyorsa EYLEM'e satır ekle, kodda Girdi.basili("ad") ya da Girdi.mi(olay, "ad") kullan.
## Kod biçimi: k<fiziksel tuş>, f<fare düğmesi>, d<kol düğmesi>, e<kol ekseni><+ ya da ->. Değişenler Kayit ayar.tuslar içinde durur.

## ad: [ayarlarda görünen yazı, klavye ve fare, oyun kolu]. İlk kod ekranda gösterilen ve ayarlardan değiştirilendir.
static var EYLEM := {
	"yukari": ["Yukarı yürü", [_k(KEY_W), _k(KEY_UP)], []],
	"asagi": ["Aşağı yürü", [_k(KEY_S), _k(KEY_DOWN)], []],
	"sol": ["Sola yürü", [_k(KEY_A), _k(KEY_LEFT)], []],
	"sag": ["Sağa yürü", [_k(KEY_D), _k(KEY_RIGHT)], []],
	"saldir": ["Saldır", ["f1"], ["d2", "e5+"]],
	"beceri": ["Beceri", ["f2"], ["d1", "e4+"]],
	"ozel": ["Özel güç", [_k(KEY_Q)], ["d3"]],
	"kac": ["Kaçın", [_k(KEY_SPACE)], ["d0", "d9"]],
	"etkiles": ["Etkileş", [_k(KEY_E)], ["d10", "d11"]],
	"iksir1": ["Birinci iksir", [_k(KEY_1)], ["d13"]],
	"iksir2": ["İkinci iksir", [_k(KEY_2)], ["d14"]],
	"soz": ["Söz söyle", [_k(KEY_V)], ["d12"]],
	"mola": ["Mola ver", [_k(KEY_ESCAPE)], ["d6"]],
	"ipucu": ["İpuçlarını kapat", [_k(KEY_T)], ["d4"]],
}
const SABIT := ["mola"]  # klavyede Esc her zaman moladır, değiştirilemez
const OLU := 0.22  # çubuğun ölü bölgesi
static var kol := false  # son kullanılan oyun kolu mu (simgeler ve nişan buna bakar)
static var cihaz := 0
static var _tus := {}  # ad -> [klavye kodları, kol kodları]
static var _hedef = null  # kolla nişan alınan düşman
static var _kilit := false  # "aç kapa" saldırı ayarı

static func _k(tus: int) -> String:
	return "k%d" % tus

# ================= harita =================
static func kur() -> void:
	_tus.clear()
	var ozel: Dictionary = Kayit.veri.ayar.get("tuslar", {})
	for ad in EYLEM:
		_tus[ad] = [EYLEM[ad][1].duplicate(), EYLEM[ad][2].duplicate()]
		for i in 2:
			var kod = ozel.get("%s:%d" % [ad, i])
			if kod is String and _gecerli(kod):
				_tus[ad][i] = [kod]
		if not InputMap.has_action(ad):
			InputMap.add_action(ad)
	for ad in ["kabul", "geri"]:
		if not InputMap.has_action(ad):
			InputMap.add_action(ad)

static func _gecerli(kod: String) -> bool:
	return kod.length() > 1 and kod[0] in ["k", "f", "d", "e"]

static func kodlar(ad: String, kolda: bool) -> Array:
	if _tus.is_empty():
		kur()
	return _tus[ad][1 if kolda else 0]

static func _kod_basili(kod: String) -> bool:
	var n := int(kod.substr(1))
	match kod[0]:
		"k": return Input.is_physical_key_pressed(n)
		"f": return Input.is_mouse_button_pressed(n)
		"d": return Input.is_joy_button_pressed(cihaz, n)
		"e": return Input.get_joy_axis(cihaz, absi(n)) * (-1.0 if kod.ends_with("-") else 1.0) > 0.5
	return false

## Eylemin tuşu şu an basılı mı (klavye, fare ya da kol).
static func basili(ad: String) -> bool:
	return kodlar(ad, false).any(_kod_basili) or kodlar(ad, true).any(_kod_basili)

## Olayın tuş kodu; basma olayı değilse "".
static func kod(e: InputEvent) -> String:
	if e is InputEventKey and e.pressed and not e.echo:
		return "k%d" % (e.physical_keycode if e.physical_keycode != 0 else e.keycode)
	if e is InputEventMouseButton and e.pressed and e.button_index != MOUSE_BUTTON_WHEEL_UP and e.button_index != MOUSE_BUTTON_WHEEL_DOWN:
		return "f%d" % e.button_index
	if e is InputEventJoypadButton and e.pressed:
		return "d%d" % e.button_index
	if e is InputEventJoypadMotion and absf(e.axis_value) > 0.6:
		return "e%d%s" % [e.axis, "-" if e.axis_value < 0.0 else "+"]
	return ""

## Bu olay o eylemin basılması mı? Kol düğmeleri odak.gd'den InputEventAction olarak gelir.
static func mi(e: InputEvent, ad: String) -> bool:
	if e is InputEventAction:
		return e.pressed and e.action == ad
	return EYLEM.has(ad) and (e is InputEventKey or e is InputEventMouseButton) and kod(e) in kodlar(ad, false)

## Yeni tuş atar. Tuş başka bir eylemdeyse ikisi yer değiştirir.
static func ata(ad: String, kolda: bool, yeni: String) -> void:
	var i := int(kolda)
	var t: Dictionary = Kayit.veri.ayar.tuslar
	var eski: String = kodlar(ad, kolda)[0]
	for q in EYLEM:
		if q != ad and kodlar(q, kolda).has(yeni):
			if kodlar(q, kolda).size() > 1 and kodlar(q, kolda)[0] != yeni:
				t["%s:%d" % [q, i]] = kodlar(q, kolda)[0]
			else:
				t["%s:%d" % [q, i]] = eski
	t["%s:%d" % [ad, i]] = yeni
	kur()

static func sifirla() -> void:
	Kayit.veri.ayar.tuslar = {}
	kur()

# ================= oyuncu girdisi =================
static func cubuk(sagdaki: bool) -> Vector2:
	if Kayit.veri.ayar.get("cubuk_ters", false):
		sagdaki = not sagdaki
	var v := Vector2(Input.get_joy_axis(cihaz, JOY_AXIS_RIGHT_X if sagdaki else JOY_AXIS_LEFT_X), Input.get_joy_axis(cihaz, JOY_AXIS_RIGHT_Y if sagdaki else JOY_AXIS_LEFT_Y))
	var l := v.length()
	return Vector2.ZERO if l < OLU else v / l * minf(1.0, (l - OLU) / (0.9 - OLU))

## Yürüme yönü: klavye tam hız, çubuk itildiği kadar.
static func yurume() -> Vector2:
	var y := Vector2(int(basili("sag")) - int(basili("sol")), int(basili("asagi")) - int(basili("yukari"))).normalized()
	if y == Vector2.ZERO and kol:
		y = cubuk(false)
		if y.length() > 0.85:
			y = y.normalized()
	return y

## Zindandaki oyuncunun girdi sözlüğünü doldurur (zindan.gd _girdi_oku çağırır).
static func oku(z, o) -> void:
	var g: Dictionary = o.girdi
	g.yon = yurume()
	g.nisan = _kol_nisan(z, o, g.yon) if kol else z.gor.fare() - o.poz
	g.saldir = basili("saldir")
	if Kayit.veri.ayar.get("saldiri_kilidi", false):
		if z._yeni("kilit", g.saldir):
			_kilit = not _kilit
		if z.oda == null and z.dusmanlar.is_empty() and not g.saldir:
			_kilit = false  # dövüş bitince boşa sallamasın
		g.saldir = _kilit
	g.beceri = basili("beceri")
	g.ozel = basili("ozel")
	g.kac = basili("kac")
	g.etkiles = z._yeni("etkiles", basili("etkiles"))
	g.iksir = GelisimEtki.iksir_tusu(z)
	if Odak.pencere_acik():  # ortak oyunda dünya durmaz; menüde basılan tuş kahramana gitmesin
		g.merge({"yon": Vector2.ZERO, "saldir": false, "beceri": false, "ozel": false, "kac": false, "etkiles": false, "iksir": 0}, true)

## Sağ çubuk itiliyse oraya bakar (küçük sapmayı düşmana çeker). Bırakılınca yürünen yöne en uygun yakın düşmanı seçer.
static func _kol_nisan(z, o, yon: Vector2) -> Vector2:
	var c := cubuk(true)
	var elle := c.length() > 0.3
	var bak: Vector2 = c.normalized() if elle else (yon.normalized() if yon != Vector2.ZERO else o.bak)
	var menzil := 520.0 if elle else maxf(330.0, Veri.KAHRAMANLAR[o.id].menzil * 1.35)
	var en = null
	var puan := INF
	for d in z.dusmanlar:
		if d.can <= 0.0 or d.durum in z.GIZLI:
			continue
		var f: Vector2 = d.poz - o.poz
		var uz := maxf(1.0, f.length() - d.r)
		var ac := absf(bak.angle_to(f))
		if uz > menzil or (elle and ac > 0.26) or not z.gorur(o.poz, d.poz):
			continue
		var p := uz * (1.0 + 0.45 * ac) * (0.7 if d == _hedef else 1.0)  # hedef her karede değişip durmasın
		if p < puan:
			puan = p
			en = d
	_hedef = en
	if en:
		return en.poz - o.poz
	if elle:
		return bak * (90.0 + 230.0 * c.length())
	# dövüş yokken vurulacak şeye döner: yakılmamış kaynak, çatlak duvar. Yürürken yalnızca önündekine.
	for m in z.mangallar + z.gizliler:
		if (m.acik if m.has("acik") else m.yanik > 0.0):
			continue
		var f: Vector2 = m.poz - o.poz
		if f.length() < 110.0 and (yon == Vector2.ZERO or absf(bak.angle_to(f)) < 1.3):
			return f
	return bak * 120.0

# ================= tuş adları ve simgeleri =================
const _AD := {KEY_SPACE: "Boşluk", KEY_ESCAPE: "Esc", KEY_ENTER: "Enter", KEY_SHIFT: "Shift", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_TAB: "Tab", KEY_UP: "Yukarı ok", KEY_DOWN: "Aşağı ok", KEY_LEFT: "Sol ok", KEY_RIGHT: "Sağ ok", KEY_BACKSPACE: "Silme"}
const _FARE := {1: "Sol tık", 2: "Sağ tık", 3: "Orta tık", 8: "Fare 4", 9: "Fare 5"}
const _KOL := {0: "Alt düğme", 1: "Sağ düğme", 2: "Sol düğme", 3: "Üst düğme", 4: "Seçim", 6: "Başlat", 7: "Sol çubuğa bas", 8: "Sağ çubuğa bas", 9: "L1", 10: "R1", 11: "Yön yukarı", 12: "Yön aşağı", 13: "Yön sol", 14: "Yön sağ"}
const _EKSEN := {"4+": "L2", "5+": "R2"}

static func kod_adi(kd: String) -> String:
	var n := int(kd.substr(1))
	match kd[0]:
		"k":
			if _AD.has(n):
				return _AD[n]
			var y := DisplayServer.keyboard_get_keycode_from_physical(n) if DisplayServer.get_name() != "headless" else n
			return OS.get_keycode_string(y if y != 0 else n)
		"f": return _FARE.get(n, "Fare %d" % n)
		"d": return _KOL.get(n, "Düğme %d" % n)
		"e": return _EKSEN.get(kd.substr(1), "Eksen %s" % kd.substr(1))
	return "?"

## Eylemin o an gösterilecek kodu. "yuru" ve "nisan" çubuk ya da fare için ortak adlardır.
static func gosterilen(ad: String) -> String:
	match ad:
		"yuru":
			if kol: return "cL"
			var s := ""
			for q in ["yukari", "sol", "asagi", "sag"]:
				s += kod_adi(kodlar(q, false)[0])
			return "y" + (s if s.length() == 4 else "Yürüme tuşları")
		"nisan": return "cR" if kol else "yFare"
		"kabul": return "d0" if kol else _k(KEY_ENTER)
		"geri": return "d1" if kol else _k(KEY_ESCAPE)
		"sekme_sol": return "d9"
		"sekme_sag": return "d10"
	return kodlar(ad, kol)[0]

static func _yazili(kd: String) -> String:  # düz tuş kapağına yazılacak yazı, çizimli simgelerde ""
	match kd[0]:
		"y": return kd.substr(1)
		"c": return ""
		"d": return kod_adi(kd) if int(kd.substr(1)) in [9, 10] or int(kd.substr(1)) > 14 else ""
	return kod_adi(kd)

## Simgenin genişliği (yükseklik 2r).
static func gen(ad: String, r := 11.0) -> float:
	return _kod_gen(gosterilen(ad), r)

static func _kod_gen(kd: String, r: float) -> float:
	var y := _yazili(kd)
	return r * 2.2 if y == "" else maxf(r * 2.2, Cizim.gen(y, int(r * 1.35)) + r)

## Tuş simgesini m merkezine çizer. Kol simgeleri markasızdır: dört düğmeden hangisiyse o dolu görünür.
static func ciz(k: CanvasItem, ad: String, m: Vector2, r := 11.0, saydam := 1.0) -> void:
	kod_ciz(k, gosterilen(ad), m, r, saydam)

static func kod_ciz(k: CanvasItem, kd: String, m: Vector2, r := 11.0, a := 1.0) -> void:
	var koyu := Color(Color("05071a"), a)
	var acik := Color(Color("f2ead8"), a)
	var g := _kod_gen(kd, r)
	var y := _yazili(kd)
	if y != "":
		k.draw_style_box(Arayuz.kutu_d(acik, int(r * 0.8) if kd[0] in ["d", "e"] else int(r * 0.5), koyu, 2, 0), Rect2(m - Vector2(g / 2, r), Vector2(g, r * 2)))
		Cizim.yazi(k, m + Vector2(0, r * 0.5), y, int(r * 1.35), Color(Color("23274f"), a), true, 0)
		return
	k.draw_circle(m, r * 1.1, koyu, true, -1, true)
	k.draw_circle(m, r * 0.95, Color(Color("3a3f6a"), a), true, -1, true)
	if kd[0] == "c":  # çubuk
		k.draw_circle(m, r * 0.62, acik, true, -1, true)
		Cizim.yazi(k, m + Vector2(0, r * 0.38), kd[1], int(r * 1.05), Color(Color("23274f"), a), true, 0)
		return
	var n := int(kd.substr(1))
	if n in [0, 1, 2, 3]:
		for i in 4:
			var p: Vector2 = m + [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1)][i] * r * 0.5
			k.draw_circle(p, r * (0.36 if i == n else 0.2), Color(Color("ffb84d"), a) if i == n else Color(Color("8d94c9"), a), true, -1, true)
	elif n in [11, 12, 13, 14]:
		for i in 4:
			var yon: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][i]
			var c := m + yon * r * 0.45
			k.draw_rect(Rect2(c - Vector2.ONE * r * 0.23, Vector2.ONE * r * 0.46), Color(Color("ffb84d"), a) if i == n - 11 else Color(Color("8d94c9"), a))
	elif n == 6:
		for i in 3:
			k.draw_line(m + Vector2(-r * 0.45, (i - 1) * r * 0.36), m + Vector2(r * 0.45, (i - 1) * r * 0.36), acik, r * 0.16)
	elif n == 4:
		for q in [Vector2(-0.42, -0.35), Vector2(-0.12, -0.05)]:
			k.draw_rect(Rect2(m + q * r, Vector2(0.56, 0.44) * r), acik, false, r * 0.13)
	else:  # çubuğa basma
		k.draw_circle(m, r * 0.5, Color(Color("ffb84d"), a), true, -1, true)
		Cizim.yazi(k, m + Vector2(0, r * 0.35), "L" if n == 7 else "R", int(r * 0.9), Color(Color("23274f"), a), true, 0)

## "E: aç" gibi yazılar için: önünde güncel tuşun simgesi olan yazı (Cizim.yazi çağırır).
const ONEK := {"E: ": "etkiles", "T: ": "ipucu"}
static func ipucu(k: CanvasItem, poz: Vector2, ad: String, metin: String, boy: int, renk: Color, orta: bool, kontur: int) -> void:
	var r := boy * 0.62
	var g := gen(ad, r) + 7.0
	if orta:
		poz.x -= (g + Cizim.gen(metin, boy)) / 2.0
	ciz(k, ad, poz + Vector2((g - 7.0) / 2.0, -boy * 0.36), r, renk.a)
	Cizim.yazi(k, poz + Vector2(g, 0), metin, boy, renk, false, kontur)

## Yan yana simge ve yazılar: [["yuru", "yürü"], ...]. x ortası m'dedir, m.y yazının taban çizgisidir.
static func satir(k: CanvasItem, m: Vector2, l: Array, boy := 14, renk := Color("e4dcf4")) -> void:
	var r := boy * 0.72
	var g := -18.0
	for q in l:
		g += gen(q[0], r) + 6.0 + Cizim.gen(q[1], boy) + 18.0
	var x := m.x - g / 2.0
	for q in l:
		var w := gen(q[0], r)
		ciz(k, q[0], Vector2(x + w / 2.0, m.y - boy * 0.36), r)
		Cizim.yazi(k, Vector2(x + w + 6.0, m.y), q[1], boy, renk, false, 4)
		x += w + 6.0 + Cizim.gen(q[1], boy) + 18.0

## Mola penceresindeki tuş özeti.
static func ozet() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(520, 104)
	c.add_to_group("tus_simgesi")
	c.draw.connect(func():
		var l := [["yuru", "yürü"], ["nisan", "nişan al"], ["saldir", "saldır"], ["beceri", "beceri"], ["ozel", "özel güç"], ["kac", "kaçın"], ["etkiles", "aç, konuş"], ["iksir1", "iksir iç"], ["iksir2", "iksir iç"]]
		for i in l.size():
			var p := Vector2((i % 3) * c.size.x / 3.0, 20.0 + (i / 3) * 34.0)
			var w := gen(l[i][0], 11.0)
			ciz(c, l[i][0], p + Vector2(w / 2.0 + 2.0, -6.0), 11.0)
			Cizim.yazi(c, p + Vector2(w + 10.0, 0), l[i][1], 16, Color("e8eaff"), false, 0))
	return c

## Düğme yazısının sonundaki "(E)", "(Esc)" yerine güncel tuşun simgesini koyar (Arayuz.dugme çağırır).
const SONEK := {" (E)": "etkiles", " (Esc)": "mola"}
static func dugmeye(b: Button, metin: String) -> void:
	for s in SONEK:
		if metin.ends_with(s):
			var ad: String = SONEK[s]
			metin = metin.trim_suffix(s)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.add_to_group("tus_simgesi")
			b.custom_minimum_size.x = Cizim.gen(metin, 18) + 92.0
			b.draw.connect(func(): ciz(b, ad, Vector2(b.size.x - 18.0 - gen(ad, 11.0) / 2.0, b.size.y / 2.0 - 1.5), 11.0))
	b.text = metin
