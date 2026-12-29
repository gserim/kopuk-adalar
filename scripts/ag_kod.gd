class_name AgKod
## Birlikte oyunun ikili kodlayıcısı. Yalnızca düz değer taşır (sayı, yazı, bool, Vector2, Color, dizi, sözlük) ve
## numarayla oyuncu ya da canavar gösterebilir. Nesne ya da betik asla taşınmaz; bozuk veri okuyucuda "hata" bırakır, çökertmez.
## Ondalık sayılar iki bayta, konumlar yarım piksele, renkler üç bayta yuvarlanır.

enum {BOS, HAYIR, EVET, TAM, YARIM, ONDALIK, KONUM, YON, RENK, RENK_A, YAZI, YAZI_NO, YAZI_YENI, DIZI, SOZLUK, KARE, KIM, SONSUZ}
const KUCUK := 128  # bundan büyük etiket, 0-127 arası tam sayının kendisidir
const DERIN := 7
const EN_COK_OGE := 3000
const EN_UZUN_YAZI := 400

## Alt çizgiyle başlayan anahtarlar (görüntü düğümü, numara) bu bilgisayara özeldir, ağa çıkmaz.
static func ozel(k: Variant) -> bool:
	return (k is String or k is StringName) and String(k).begins_with("_")

class Yaz:
	var s := StreamPeerBuffer.new()
	var yazilar = null  # sıralı akışta tekrar eden yazılar numarayla gider: yazı -> no
	var kim: Callable  # nesne -> [tur, no] ya da []

	func boy() -> int:
		return s.get_position()

	func bitir() -> PackedByteArray:
		return s.data_array

	func u8(v: int) -> void: s.put_u8(v & 255)
	func u16(v: int) -> void: s.put_u16(v & 65535)
	func u32(v: int) -> void: s.put_u32(v)
	func yarim(v: float) -> void: s.put_half(clampf(v, -65000.0, 65000.0))

	## 0..1 arası değer bir baytta
	func oran(v: float) -> void: s.put_u8(int(roundf(clampf(v, 0.0, 1.0) * 255.0)))
	func aci(v: Vector2) -> void: s.put_u8(int(roundf(fposmod(v.angle(), TAU) / TAU * 256.0)) & 255)
	func aci2(v: Vector2) -> void: s.put_u16(int(roundf(fposmod(v.angle(), TAU) / TAU * 65536.0)) & 65535)

	func konum(v: Vector2) -> void:
		s.put_u16(clampi(roundi(v.x * 2.0), 0, 65535))
		s.put_u16(clampi(roundi(v.y * 2.0), 0, 65535))

	func tam(v: int) -> void:  # değişken uzunlukta, eksi olmayan
		while v >= 128:
			s.put_u8((v & 127) | 128)
			v >>= 7
		s.put_u8(v)

	func yazi(v: String) -> void:
		var b := v.left(EN_UZUN_YAZI).to_utf8_buffer()
		tam(b.size())
		if not b.is_empty():
			s.put_data(b)

	func renk(c: Color) -> void:
		s.put_u8(c.r8); s.put_u8(c.g8); s.put_u8(c.b8)

	func deger(v: Variant, derin := 0) -> void:
		match typeof(v):
			TYPE_BOOL: s.put_u8(EVET if v else HAYIR)
			TYPE_INT:
				if v >= 0 and v < KUCUK:
					s.put_u8(KUCUK + v)
				else:
					s.put_u8(TAM)
					tam(((v << 1) ^ (v >> 63)) & 0x7fffffffffffffff)
			TYPE_FLOAT:
				if absf(v) < 60000.0:
					s.put_u8(YARIM); s.put_half(v)
				else:
					s.put_u8(ONDALIK); s.put_float(v)
			TYPE_VECTOR2:
				if not v.is_finite():
					s.put_u8(SONSUZ)
				elif v.x >= 0.0 and v.y >= 0.0 and v.x < 32767.0 and v.y < 32767.0 and v.x + v.y > 8.0:
					s.put_u8(KONUM); konum(v)
				else:
					s.put_u8(YON); yarim(v.x); yarim(v.y)
			TYPE_VECTOR2I:
				s.put_u8(KARE); s.put_16(clampi(v.x, -32000, 32000)); s.put_16(clampi(v.y, -32000, 32000))
			TYPE_COLOR:
				if v.a >= 0.999:
					s.put_u8(RENK); renk(v)
				else:
					s.put_u8(RENK_A); renk(v); oran(v.a)
			TYPE_STRING, TYPE_STRING_NAME:
				if yazilar == null:
					s.put_u8(YAZI); yazi(v)
				elif yazilar.has(v):
					s.put_u8(YAZI_NO); tam(yazilar[v])
				elif yazilar.size() < 4000:
					yazilar[v] = yazilar.size()
					s.put_u8(YAZI_YENI); yazi(v)
				else:
					s.put_u8(YAZI); yazi(v)
			TYPE_ARRAY:
				if derin >= DERIN:
					s.put_u8(BOS)
					return
				s.put_u8(DIZI)
				var n := mini(v.size(), EN_COK_OGE)
				tam(n)
				for i in n: deger(v[i], derin + 1)
			TYPE_DICTIONARY:
				if derin >= DERIN:
					s.put_u8(BOS)
					return
				var k: Array = v.keys().filter(func(q): return not AgKod.ozel(q))  # görüntü düğümleri gitmez
				s.put_u8(SOZLUK)
				tam(mini(k.size(), EN_COK_OGE))
				for i in mini(k.size(), EN_COK_OGE):
					deger(k[i], derin + 1)
					deger(v[k[i]], derin + 1)
			TYPE_OBJECT:
				var q: Array = kim.call(v) if v != null and kim.is_valid() else []
				if q.is_empty():
					s.put_u8(BOS)
				else:
					s.put_u8(KIM); s.put_u8(q[0]); tam(q[1])
			_: s.put_u8(BOS)

class Oku:
	var s := StreamPeerBuffer.new()
	var n := 0
	var hata := false
	var yazilar = null  # dizi: no -> yazı
	var kim: Callable  # (tur, no) -> nesne ya da null
	var _oge := 0

	func _init(b: PackedByteArray) -> void:
		s.data_array = b
		n = b.size()

	func var_mi() -> bool:
		return not hata and s.get_position() < n

	func _yeter(k: int) -> bool:
		if hata or k < 0 or s.get_position() + k > n:
			hata = true
			return false
		return true

	func u8() -> int: return s.get_u8() if _yeter(1) else 0
	func u16() -> int: return s.get_u16() if _yeter(2) else 0
	func u32() -> int: return s.get_u32() if _yeter(4) else 0
	func i16() -> int: return s.get_16() if _yeter(2) else 0
	func oran() -> float: return u8() / 255.0
	func aci() -> Vector2: return Vector2.from_angle(u8() / 256.0 * TAU)
	func aci2() -> Vector2: return Vector2.from_angle(u16() / 65536.0 * TAU)
	func konum() -> Vector2: return Vector2(u16(), u16()) * 0.5
	func renk() -> Color: return Color8(u8(), u8(), u8())

	func _sonlu(v: float) -> float:
		if is_finite(v):
			return v
		hata = true
		return 0.0

	func yarim() -> float: return _sonlu(s.get_half()) if _yeter(2) else 0.0

	func tam() -> int:
		var v := 0
		for i in 9:
			var b := u8()
			v |= (b & 127) << (7 * i)
			if b < 128:
				return v
		hata = true
		return 0

	func yazi() -> String:
		var k := tam()
		if k > EN_UZUN_YAZI * 4 or not _yeter(k):
			hata = true
			return ""
		if k == 0:
			return ""
		var b: PackedByteArray = s.get_data(k)[1]
		if not utf8_mi(b):
			hata = true
			return ""
		return b.get_string_from_utf8()

	## Motor bozuk yazıda konsola hata döker; önceden bakılır.
	static func utf8_mi(b: PackedByteArray) -> bool:
		var i := 0
		while i < b.size():
			var c := b[i]
			var ek := 0 if c < 0x80 and c > 0 else (1 if c >= 0xC2 and c < 0xE0 else (2 if c >= 0xE0 and c < 0xF0 else (3 if c >= 0xF0 and c < 0xF5 else -1)))
			if ek < 0 or i + ek >= b.size():
				return false
			for j in ek:
				if b[i + 1 + j] & 0xC0 != 0x80:
					return false
			if (c == 0xE0 and b[i + 1] < 0xA0) or (c == 0xED and b[i + 1] > 0x9F) or (c == 0xF0 and b[i + 1] < 0x90) or (c == 0xF4 and b[i + 1] > 0x8F):
				return false
			i += ek + 1
		return true

	func deger(derin := 0) -> Variant:
		var e := u8()
		_oge += 1
		if hata or derin > DERIN or _oge > EN_COK_OGE * 4:
			hata = true
			return null
		if e >= KUCUK:
			return e - KUCUK
		match e:
			BOS: return null
			HAYIR: return false
			EVET: return true
			TAM:
				var v := tam()
				return (v >> 1) ^ -(v & 1)
			YARIM: return yarim()
			ONDALIK: return _sonlu(s.get_float()) if _yeter(4) else 0.0
			KONUM: return konum()
			YON: return Vector2(yarim(), yarim())
			SONSUZ: return Vector2.INF
			KARE: return Vector2i(i16(), i16())
			RENK: return renk()
			RENK_A:
				var c := renk()
				c.a = oran()
				return c
			YAZI: return yazi()
			YAZI_YENI:
				var y := yazi()
				if yazilar == null:
					hata = true
				else:
					yazilar.append(y)
				return y
			YAZI_NO:
				var i := tam()
				if yazilar == null or i >= yazilar.size():
					hata = true
					return ""
				return yazilar[i]
			DIZI:
				var k := tam()
				if k > EN_COK_OGE or k > n:
					hata = true
					return []
				var l := []
				for i in k:
					l.append(deger(derin + 1))
					if hata: break
				return l
			SOZLUK:
				var k := tam()
				var d := {}
				if k > EN_COK_OGE or k > n:
					hata = true
					return d
				for i in k:
					var ad: Variant = deger(derin + 1)
					var v: Variant = deger(derin + 1)
					if hata: break
					if ad is String or ad is int or ad is Vector2i:
						d[ad] = v
				return d
			KIM:
				var t := u8()
				var no := tam()
				if not kim.is_valid():
					hata = true
					return null
				return kim.call(t, no)
		hata = true
		return null

## Kısa yol: tek değeri paketler / açar. Açılamazsa null döner.
static func paketle(tur: int, v: Variant) -> PackedByteArray:
	var y := Yaz.new()
	y.u8(tur)
	y.deger(v)
	return y.bitir()

static func ac(o: Oku) -> Variant:
	var v: Variant = o.deger()
	return null if o.hata else v
