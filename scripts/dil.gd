class_name Dil
## Çeviri. Oyunun kaynak dili Türkçedir; öbür diller "Türkçe yazı -> çeviri" tablolarıdır (DOSYALAR).
## Bağlantı iki yerden kurulur, ekran kodunun bir şey yapması gerekmez:
##   - Label ve Button yazıları Godot'un kendi çeviri düzeninden geçer (Ceviri sınıfı); dil değişince kendiliğinden yenilenir.
##   - Çizilen yazılar Cizim.yazi içinden, ölçüler Cizim.gen içinden geçer.
## Biçimli yazılarda tabloya kalıbın kendisi yazılır: "Al (%d elmas)": "Buy (%d gems)". Ekrana gelen "Al (12 elmas)" önce
## hangi kalıptan çıktığı bulunup o kalıbın çevirisiyle yeniden kurulur. %s yerine gelen parça da ayrıca çevrilir.
## Çeviride parçaların sırası değişecekse {1} {2} yazılır; String.format ile dolan {ad} parçaları iki yanda da aynen durur.
## Boşlukla biten yazılar ("Başarım: ") arkasına eklenen parçayla birlikte tanınır. Yeni yazı ekleyince: --test modul=test_yayin kisim=ceviri

const DILLER := {"tr": "Türkçe", "en": "English"}
const DOSYALAR := {"en": ["dil_en", "dil_en_veri", "dil_en_hikaye"]}  # scripts/ içindeki tablolar (const T)

static var dil := "tr"
static var eksik := {}  # çalışırken karşılığı bulunamayanlar (test bakar)
static var _tablo := {}
static var _kalip: Array = []  # [RegEx, çeviri parçaları, süzgeç yazısı]
static var _bellek := {}
static var _cikti := {}  # çevirinin kendisi; ikinci kez sorulursa eksik sayılmasın
static var _ceviri: Ceviri

class Ceviri extends Translation:
	func _get_message(s: StringName, _baglam: StringName) -> StringName:
		return StringName(Dil.c(String(s)))

## "" ise işletim sisteminin dili: Türkçeyse Türkçe, değilse İngilizce.
static func sec(kod: String) -> void:
	if not DILLER.has(kod):
		kod = "tr" if OS.get_locale_language() == "tr" else "en"
	dil = kod
	_bellek.clear()
	_cikti.clear()
	_tablo.clear()
	_kalip.clear()
	eksik.clear()
	birak()
	if dil != "tr":
		for d in DOSYALAR[dil]:
			var p := "res://scripts/%s.gd" % d
			if ResourceLoader.exists(p):
				_tablo.merge(load(p).T)
		for o in Veri.OZELLIKLER:  # "Yakan Tokmak" gibi özellikle başlayan silah adları
			var ad: String = Veri.OZELLIKLER[o].ad
			_tablo[ad + " "] = _tablo.get(ad, ad) + " "
		for k in _tablo.keys():
			if k != k.strip_edges():
				_tablo[k.strip_edges()] = _tablo[k].strip_edges()
				if k.ends_with(" "):
					_tablo[k + "%s"] = _tablo[k] + "%s"
		_kaliplari_kur()
		for k in _tablo:
			_cikti[_tablo[k]] = true
		_ceviri = Ceviri.new()
		_ceviri.locale = dil
		TranslationServer.add_translation(_ceviri)
	TranslationServer.set_locale(dil)

## Çeviriyi motordan söker; oyun kapanırken de çağrılır.
static func birak() -> void:
	if _ceviri != null:
		TranslationServer.remove_translation(_ceviri)
		_ceviri = null

const BICIM := "%(?:%|0?\\d*d|\\.\\d+f|s)|\\{[a-z]+\\}"

static func _kaliplari_kur() -> void:
	var bul := RegEx.create_from_string(BICIM)
	for k in _tablo:
		if (not "%" in k and not "{" in k) or not _harfli(bul.sub(k, "", true)):
			continue
		var m := bul.search_all(k)
		if m.all(func(q): return q.get_string() == "%%"):  # yüzde işareti tek başına da biçimlidir: "100%%"
			continue
		var r := "(?s)^"
		var i := 0
		var harf := 0
		var enuzun := ""
		var tur := []
		for q in m:
			var ara: String = (k as String).substr(i, q.get_start() - i)
			r += _kacis(ara)
			harf += ara.length()
			if ara.length() > enuzun.length(): enuzun = ara
			i = q.get_end()
			var b: String = q.get_string()
			if b == "%%":
				r += "%"
			elif b.ends_with("d"):
				r += "(-?\\d+)"
				tur.append("d")
			elif b.ends_with("f"):
				r += "(-?\\d+(?:\\.\\d+)?)"
				tur.append("f")
			else:
				r += "(.*?)"
				tur.append("s" if b == "%s" else b)
		var son: String = (k as String).substr(i)
		harf += son.length()
		if son.length() > enuzun.length(): enuzun = son
		_kalip.append([RegEx.create_from_string(r + _kacis(son) + "$"), _parcala(_tablo[k], tur), enuzun, harf - tur.count("s") * 0.5])
	_kalip.sort_custom(func(a, b): return a[3] > b[3])  # en belirgin kalıp önce denenir

static func _kacis(s: String) -> String:
	var c := ""
	for h in s:
		c += "\\" + h if h in ".*+?()[]{}|^$\\/" else h
	return c

## Çeviriyi [yazı, parça no, yazı, ...] dizisine böler; {n} varsa sıra ondan gelir.
static func _parcala(s: String, tur: Array) -> Array:
	var l := []
	var no := 0
	var i := 0
	var yer := RegEx.create_from_string("\\{(\\d)\\}|" + BICIM)
	for q in yer.search_all(s):
		l.append(s.substr(i, q.get_start() - i))
		i = q.get_end()
		if q.get_string() == "%%":
			l.append(l.pop_back() + "%")
			l.append(-1)
		elif q.get_string(1) != "":
			l.append(int(q.get_string(1)) - 1)
		elif q.get_string().begins_with("{"):
			l.append(tur.find(q.get_string()))
		else:
			l.append(no)
			no += 1
	l.append(s.substr(i))
	return l

## Yazıyı seçili dile çevirir; karşılığı yoksa olduğu gibi döner.
static func c(s: String) -> String:
	if dil == "tr" or s == "" or s.is_valid_int():
		return s
	var b = _bellek.get(s)
	if b != null:
		return b
	var y := _bul(s)
	if y == "":
		y = _gevsek(s)
	if y == "":
		y = s
		if not _cikti.has(s) and _harfli(s) and s.length() > 2 and not s in OZEL_AD and eksik.size() < 500:
			eksik[s] = true
	elif y != s:
		_cikti[y] = true
	if _bellek.size() > 4000:
		_bellek.clear()
		_cikti.clear()
		for k in _tablo:
			_cikti[_tablo[k]] = true
	_bellek[s] = y
	return y

const OZEL_AD := ["KOPUK", "ADALAR", "KOPUK ADALAR", "Kopuk Adalar", "Türkçe", "English", "WASD", "Esc", "Enter", "Shift", "Ctrl", "Alt", "Tab"]

static func _harfli(s: String) -> bool:
	return s.to_lower() != s.to_upper()

## "" dönerse karşılığı yoktur. Kalıbın içine gelen parçalar da bilinmiyorsa o kalıp kabul edilmez.
static func _bul(s: String) -> String:
	if _tablo.has(s):
		return _tablo[s]
	if not _harfli(s):
		return s.replace(",", ".") if s.count(",") == 1 and s.replace(",", "").is_valid_int() else s
	if _cikti.has(s):
		return s
	var k := s.strip_edges()
	if k.length() != s.length():  # simgeli düğmelerin başındaki boşluk korunur
		var i := s.find(k)
		var y := _bul(k)
		if y != "":
			return s.substr(0, i) + y + s.substr(i + k.length())
	for q in _kalip:
		if q[2] != "" and not q[2] in s:
			continue
		var m: RegExMatch = q[0].search(s)
		if m == null:
			continue
		var c_ := ""
		var tam := true
		for p in q[1]:
			if p is String:
				c_ += p
			elif p >= 0:
				var y := _bul(m.get_string(p + 1)) if m.get_string(p + 1) != "" else ""
				if y == "" and m.get_string(p + 1) != "":
					tam = false
					break
				c_ += y
		if tam:
			return c_
	if s.begins_with("“") and s.ends_with("”"):
		var y := _bul(s.substr(1, s.length() - 2))
		return "" if y == "" else "“" + y + "”"
	var ar := s.rfind(" +")
	if ar > 0 and s.substr(ar + 2).is_valid_int():  # artılı silah adı
		var y := _bul(s.left(ar))
		return "" if y == "" else y + s.substr(ar)
	for ay in ["\n", ", ", " + "]:  # satırlar ve listeler
		if ay in s:
			var c2 := Array(s.split(ay)).map(func(w): return _bul(w) if w != "" else " ")
			if not c2.has(""):
				return ay.join(PackedStringArray(c2)).replace(ay + " " + ay, ay + ay)
	for ay in [[". ", 1], [": ", 0]]:  # art arda eklenmiş cümleler ve "ad: açıklama"
		var i := s.find(ay[0])
		while i > 0:
			var sol := _bul(s.left(i + ay[1]))
			var sag := _bul(s.substr(i + 2)) if sol != "" else ""
			if sag != "":
				return sol + (ay[0] as String).substr(ay[1]) + sag
			i = s.find(ay[0], i + 1)
	var pa := s.rfind(" (")
	if pa > 0 and s.ends_with(")"):
		var sol := _bul(s.left(pa))
		var sag := _bul(s.substr(pa + 2, s.length() - pa - 3)) if sol != "" else ""
		if sag != "":
			return sol + " (" + sag + ")"
	return ""

## Son çare: kalıbı tanınan ama içindeki parça (oyuncu adı gibi) bilinmeyen yazı; parça olduğu gibi kalır.
static func _gevsek(s: String) -> String:
	for q in _kalip:
		var m: RegExMatch = q[0].search(s) if q[2] == "" or q[2] in s else null
		if m != null and q[3] >= 4.0:
			var c_ := ""
			for p in q[1]:
				if p is String:
					c_ += p
				elif p >= 0:
					c_ += c(m.get_string(p + 1))
			return c_
	return ""

## Görünmeyen ya da çevrilmeyen yazılar için tabloda karşılık aranmaz; test bunu kullanır.
static func var_mi(s: String) -> bool:
	return not _harfli(RegEx.create_from_string(BICIM).sub(s, "", true)) or _tablo.has(s) or _tablo.has(s.strip_edges())
