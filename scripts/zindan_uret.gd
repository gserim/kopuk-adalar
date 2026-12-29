class_name ZindanUret
## Rastgele zindan: büyük ızgarada odalar yürütülür, aralarına düz koridorlar açılır.

const MX := 24  # bir oda hücresinin kare cinsinden boyu
const MY := 17
enum {BOS, ZEMIN, KAYGAN, ENGEL}

class Oda:
	var id := 0
	var hucre := Vector2i.ZERO
	var rect := Rect2i()
	var tur := "savas"  # bas, savas, hazine, boss, tuccar, lanet, tuzak, savunma, gizli, araboss
	var temiz := false
	var aktif := false
	var gorundu := false
	var dalga := 0
	var kapilar: Array[Vector2i] = []
	var bag: Array[int] = []
	var kapi := {}  # komşu oda no -> o komşuya açılan üç kapı karesi
	var es := -1  # yol ayrımındaki diğer seçenek
	var ana := -1  # yol ayrımının çıktığı oda
	var senaryo := 0  # savaş odasında dalga düzeni (Odalar.dalga)

var g := 0
var y := 0
var kare := PackedByteArray()
var odalar: Array[Oda] = []
var sus: Array = []  # {tip, hucre, s}
var mangal: Array = []  # Vector2i
var gizli: Array = []  # {oda, duvar: [kare], yon, hucreler: [kare]}; duvar kırılana kadar kareler boş kalır
var sandik: Array = []  # Vector2i
var rng := RandomNumberGenerator.new()
var sus_tip: Array = ["kristal", "cam"]

func al(h: Vector2i) -> int:
	if h.x < 0 or h.y < 0 or h.x >= g or h.y >= y:
		return BOS
	return kare[h.y * g + h.x]

func koy(h: Vector2i, v: int) -> void:
	kare[h.y * g + h.x] = v

## Boss'a giden ana yolun sırası. Dizi içindeki iki tür yol ayrımıdır: oyuncu yalnızca birine girebilir.
## Ayrımın bir yanı hep sakin (tüccar, lanet), öbür yanı hep hareketli (savunma, tuzak) olur.
func _plan(bolum: int) -> Dictionary:
	var sakin := ["tuccar", "lanet"]
	var hareketli := ["savunma", "tuzak"]
	if rng.randf() < 0.5: sakin.reverse()
	if rng.randf() < 0.5: hareketli.reverse()
	var ayrim := [sakin[0], hareketli[0]]
	if rng.randf() < 0.5: ayrim.reverse()
	if bolum == 1:
		return {"yol": [["savas", ayrim, "savas", "savas"], ["savas", "savas", ayrim, "savas"]][rng.randi() % 2], "yan": ["hazine"]}
	if bolum == 2:
		return {"yol": [["savas", ayrim, "savas", "araboss", "savas", "savas"], ["savas", "savas", ayrim, "savas", "araboss", "savas"], ["savas", "savas", "araboss", ayrim, "savas", "savas"]][rng.randi() % 3], "yan": ["hazine", sakin[1]]}
	var h: String = hareketli[1]
	return {"yol": [["savas", "savas", ayrim, "savas", "araboss", "savas", h, "savas"], ["savas", ayrim, "savas", h, "savas", "araboss", "savas", "savas"], ["savas", h, "savas", "araboss", ayrim, "savas", "savas", "savas"], ["savas", "savas", h, "savas", ayrim, "savas", "araboss", "savas"]][rng.randi() % 4], "yan": ["hazine", "hazine", sakin[1]]}

func uret(tohum: int, bolum: int) -> void:
	rng.seed = tohum
	var plan := _plan(bolum)
	while not _yerlestir(plan, bolum):
		pass
	_oy()

## Odaları ızgarada yürütür. Sıkışırsa false döner, baştan denenir.
func _yerlestir(plan: Dictionary, bolum: int) -> bool:
	var yonler: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT]
	odalar.clear()
	var yer := {}
	var kat := 1 if bolum < 3 else 2  # ana yolun yukarı ve aşağı açılabileceği satır
	_oda(Vector2i.ZERO, "bas", yer)
	var uc: Array[int] = [0]  # bir sonraki odanın bağlanacağı odalar
	var h := Vector2i.ZERO
	var zorunlu := Vector2i(999, 999)  # yol ayrımının birleştiği hücre
	for adim: Variant in plan.yol + ["boss"]:
		if adim is Array:
			var aday: Array = []
			for a: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
				for b: Vector2i in [Vector2i.UP, Vector2i.DOWN]:
					if not yer.has(h + a) and not yer.has(h + b) and not yer.has(h + a + b) and absi((h + b).y) <= kat:
						aday.append([a, b])
			if aday.is_empty():
				return false
			var s: Array = aday[rng.randi() % aday.size()]
			if rng.randf() < 0.5:
				s.reverse()
			var ilk := odalar.size()
			for i in 2:
				_oda(h + s[i], adim[i], yer)
				_bagla(uc[0], ilk + i)
				odalar[ilk + i].es = ilk + 1 - i
				odalar[ilk + i].ana = uc[0]
			uc = [ilk, ilk + 1]
			zorunlu = h + s[0] + s[1]
			continue
		if zorunlu.x < 999:
			h = zorunlu
			zorunlu = Vector2i(999, 999)
		else:
			var aday: Array[Vector2i] = []
			for d in yonler:
				if not yer.has(h + d) and absi((h + d).y) <= kat:
					aday.append(h + d)
			if aday.is_empty():
				return false
			h = aday[rng.randi() % aday.size()]
		_oda(h, adim, yer)
		for i in uc:
			_bagla(i, odalar.size() - 1)
		uc = [odalar.size() - 1]
	# yan kollar: hazine, ikinci sakin oda ve çatlak duvarın arkasındaki gizli oda
	var sira := odalar.filter(func(o): return o.tur in ["savas", "araboss"]).map(func(o): return o.id)
	for i in range(sira.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t = sira[i]; sira[i] = sira[j]; sira[j] = t
	for tur: String in ["gizli"] + plan.yan if rng.randf() < 0.7 else plan.yan:
		var oldu := false
		for i: int in sira:
			if odalar[i].bag.any(func(q): return not odalar[q].tur in ["bas", "savas", "araboss", "boss", "savunma", "tuzak"] and odalar[q].es < 0):
				continue  # her odadan en çok bir yan kol çıkar
			for d: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT] if tur == "gizli" else yonler:
				var hh: Vector2i = odalar[i].hucre + d
				if not yer.has(hh) and absi(hh.y) <= kat + 1:
					_oda(hh, tur, yer)
					_bagla(i, odalar.size() - 1)
					oldu = true
					break
			if oldu:
				break
		if not oldu:
			return false
	return true

func _oda(h: Vector2i, tur: String, yer: Dictionary) -> void:
	var o := Oda.new()
	o.id = odalar.size()
	o.hucre = h
	o.tur = tur
	yer[h] = o.id
	odalar.append(o)

func _bagla(a: int, b: int) -> void:
	odalar[a].bag.append(b)
	odalar[b].bag.append(a)

func _oy() -> void:
	var enk := Vector2i(999, 999)
	var enb := Vector2i(-999, -999)
	for o in odalar:
		enk = enk.min(o.hucre)
		enb = enb.max(o.hucre)
	g = (enb.x - enk.x + 1) * MX + 4
	y = (enb.y - enk.y + 1) * MY + 4
	kare.resize(g * y)
	kare.fill(BOS)
	for o in odalar:
		o.hucre -= enk
		var m := merkez(o)
		var a := Vector2i(rng.randi_range(6, 8), rng.randi_range(4, 5))
		var b := Vector2i(rng.randi_range(6, 8), rng.randi_range(4, 5))
		if o.tur == "boss":
			a = Vector2i(9, 6); b = Vector2i(9, 6)
		elif o.tur in ["tuzak", "savunma", "araboss"]:
			a = Vector2i(8, 5); b = Vector2i(8, 5)
		elif o.tur == "lanet":
			a = Vector2i(6, 4); b = Vector2i(6, 4)
		elif o.tur == "gizli":
			a = Vector2i(3, 2); b = Vector2i(3, 2)
		elif o.tur != "savas":
			a = Vector2i(4, 3); b = Vector2i(4, 3)
		o.rect = Rect2i(m - a, a + b + Vector2i.ONE)
		for yy in range(o.rect.position.y, o.rect.end.y):
			for xx in range(o.rect.position.x, o.rect.end.x):
				koy(Vector2i(xx, yy), ZEMIN)
		# köşeleri kır
		for kx in 2:
			for ky in 2:
				var n := rng.randi_range(1, 2)
				for i in n:
					for j in n - i:
						koy(Vector2i(o.rect.position.x + i if kx == 0 else o.rect.end.x - 1 - i, o.rect.position.y + j if ky == 0 else o.rect.end.y - 1 - j), BOS)
	for o in odalar:
		for bi in o.bag:
			if bi > o.id:
				_koridor(o, odalar[bi])
	for o in odalar:
		if o.tur == "gizli":
			_gizle(o)
		_dose(o)

## Gizli odanın ve koridorunun karelerini duvar gibi boş bırakır; duvar kırılınca ac() geri açar.
func _gizle(o: Oda) -> void:
	var on := odalar[o.bag[0]]
	var m := merkez(o)
	var hucreler: Array = []
	for yy in range(o.rect.position.y, o.rect.end.y):
		for xx in range(o.rect.position.x, o.rect.end.x):
			hucreler.append(Vector2i(xx, yy))
	var d := (merkez(on) - m).sign()
	var yan := Vector2i(d.y, d.x).abs()
	for i in [-1, 0, 1]:
		var c: Vector2i = m + yan * i
		while not on.rect.has_point(c):
			if not o.rect.has_point(c):
				hucreler.append(c)
			c += d
	hucreler = hucreler.filter(func(c): return al(c) != BOS)
	for c in hucreler:
		koy(c, BOS)
	gizli.append({"oda": o.id, "duvar": on.kapi[o.id].duplicate(), "yon": -d, "hucreler": hucreler})
	for c in on.kapi[o.id]:
		on.kapilar.erase(c)

func ac(i: int) -> void:
	for c in gizli[i].hucreler:
		koy(c, ZEMIN)

func merkez(o: Oda) -> Vector2i:
	return Vector2i(2 + o.hucre.x * MX + MX / 2, 2 + o.hucre.y * MY + MY / 2)

func _koridor(a: Oda, b: Oda) -> void:
	var ma := merkez(a)
	var mb := merkez(b)
	var d := (mb - ma).sign()
	var yan := Vector2i(d.y, d.x).abs()
	var h := ma
	while h != mb:
		for i in [-1, 0, 1]:
			var c: Vector2i = h + yan * i
			if al(c) == BOS:
				koy(c, ZEMIN)
		h += d
	a.kapi[b.id] = []
	b.kapi[a.id] = []
	for i in [-1, 0, 1]:
		var ca: Vector2i = ma + yan * i
		while a.rect.has_point(ca):
			ca += d
		a.kapilar.append(ca)
		a.kapi[b.id].append(ca)
		var cb: Vector2i = mb + yan * i
		while b.rect.has_point(cb):
			cb -= d
		b.kapilar.append(cb)
		b.kapi[a.id].append(cb)

func _dose(o: Oda) -> void:
	var m := merkez(o)
	var ic := o.rect.grow(-1)
	if o.tur == "savas" or o.tur == "boss":
		# kaygan buz gölcükleri
		for n in rng.randi_range(1, 2 if o.tur == "boss" else 3):
			var c := Vector2i(rng.randi_range(ic.position.x, ic.end.x - 1), rng.randi_range(ic.position.y, ic.end.y - 1))
			var r := rng.randf_range(1.6, 2.8)
			for yy in range(-3, 4):
				for xx in range(-3, 4):
					var h := c + Vector2i(xx, yy)
					if Vector2(xx, yy * 1.3).length() < r and o.rect.has_point(h) and al(h) == ZEMIN:
						koy(h, KAYGAN)
	if o.tur == "savas":
		o.senaryo = rng.randi() % 4 if o.id > 1 else 0
		if o.id == 2 and o.senaryo == 2:  # daha güç alınmadan özel canavar yığılmasın
			o.senaryo = 0
		if o.id > 1 and rng.randf() < 0.3:  # sütunlu salon: dört düzenli engel
			for kx in [-4, 4]:
				for ky in [-2, 2]:
					koy(m + Vector2i(kx, ky), ENGEL)
					sus.append({"tip": sus_tip[0], "hucre": m + Vector2i(kx, ky), "s": 1.15})
		for n in rng.randi_range(3, 5):
			var h := Vector2i(rng.randi_range(ic.position.x + 1, ic.end.x - 2), rng.randi_range(ic.position.y + 1, ic.end.y - 2))
			if absi(h.x - m.x) <= 1 or absi(h.y - m.y) <= 1 or _yakin_engel(h):
				continue
			koy(h, ENGEL)
			sus.append({"tip": sus_tip[0] if rng.randf() < 0.55 else sus_tip[1], "hucre": h, "s": rng.randf_range(0.95, 1.2)})
		var k := Vector2i(m.x + (3 if rng.randf() < 0.5 else -3), m.y + (2 if rng.randf() < 0.5 else -2))
		koy(k, ENGEL)
		for i in range(sus.size() - 1, -1, -1):
			if sus[i].hucre == k:
				sus.remove_at(i)
		mangal.append(k)
	elif o.tur == "boss":
		for d in [Vector2i(-6, -4), Vector2i(6, 4)]:
			koy(m + d, ENGEL)
			mangal.append(m + d)
	elif o.tur in ["araboss", "savunma"]:
		for d in [Vector2i(-6, -3), Vector2i(6, 3)] if o.tur == "araboss" else [Vector2i(5, -3)]:
			koy(m + d, ENGEL)
			mangal.append(m + d)
	elif o.tur in ["tuzak", "gizli"]:
		pass  # boş kalır: tuzak odasında koşacak yer, gizli odada sandığı Odalar koyar
	elif o.tur == "hazine":
		koy(m + Vector2i(0, -1), ENGEL)
		sandik.append(m + Vector2i(0, -1))
		koy(m + Vector2i(2, -1), ENGEL)
		mangal.append(m + Vector2i(2, -1))
	else:
		koy(m + Vector2i(-2, -2), ENGEL)
		mangal.append(m + Vector2i(-2, -2))

func _yakin_engel(h: Vector2i) -> bool:
	for yy in [-1, 0, 1]:
		for xx in [-1, 0, 1]:
			if al(h + Vector2i(xx, yy)) == ENGEL:
				return true
	return false
