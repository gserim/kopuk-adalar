class_name AgEsit
extends RefCounted
## Zindan durumunun arkadaşlara taşınması ve orada yürütülmesi.
##
## İki akış var (saniyede 20 kez, ADIM fizik adımında bir):
##   olay  - güvenli ve sıralı: doğan, değişen, silinen her şey ile duyuru, ödül, müzik gibi tek seferlik işler.
##           Sözlük ve nesnelerin bütün alanları kendiliğinden izlenir; yeni eklenen anahtar için burada iş yoktur.
##   anlık - kaybolabilir: konum, bakış, can gibi sürekli değişenler ile ses, parça ve hasar yazıları.
## Kendi kendine ilerleyen alanlar (t, omur, giden merminin yeri) iki tarafta da ilerlet() ile yürür; oda sahibi
## yalnızca karşı taraftaki tahmin saptığında haber verir.
##
## Yeni liste eklemek: LISTELER'e adını, kendi kendine ilerliyorsa ilerlet()'e kuralını, gereksizse GIZLE'ye anahtarını yaz.

const ADIM := 3
const TEKRAR := 3  # değişen anlık alan kaç pakette üst üste gider (kayba karşı)
const TAZELE := 40  # her canlının bütün alanları bu kadar pakette bir yenilenir
const PAKET := 1150  # tek ağ çerçevesine sığsın

const LISTELER := ["mangallar", "sandiklar", "yerdekiler", "mermiler", "kuleler", "tuzaklar", "etkiler", "dogacak", "tehlikeler", "tuccarlar", "lanetliler", "gizliler", "tabelalar", "tohumlar", "gulleler"]
const KOSULDA := ["tohumlar", "gulleler"]  # z.kosul_d içindeki listeler
const TEKLER := ["koz", "tuzak_d", "kosul_d", "ortak"]  # tek sözlükler
enum {L_OYUNCU = 20, L_DUSMAN, L_HAYVAN, L_EK, L_IKSIR, L_TEK, L_GENEL = 30, L_OLAY}
enum {ANAHTAR_SIL, EKLE, DEGIS, SIL}
enum {A_OYUNCU = 1, A_DUSMAN, A_HAYVAN, A_PARCA, A_TANE, A_KIVILCIM, A_SES, A_YAZI, A_SARSINTI}

## Gönderilmeyen anahtarlar. "*" her listede geçerli.
const GIZLE := {
	"*": ["vurulan", "tik", "carpan"],
	"mermiler": ["hasar", "gidis", "ana", "ek", "sahip", "sekti", "sek", "donus", "dondu", "patlar", "buhar", "tek"],
	"yerdekiler": ["deger"],
	"kuleler": ["ates", "atis", "caldi"],
	"etkiler": ["kalan", "ana", "misket", "bitti", "kozda", "hayvan", "sifa"],
	"dogacak": [],
	"tuccarlar": ["mallar"],
	"gizliler": ["bekle"],
	"ek": ["yuk", "yuk_t", "koz", "kin", "son", "yeni", "omur", "kim", "kim_t", "bas", "don"],
	"koz": ["dalga_t"],
	"tuzak_d": ["vakit", "sira"],
	"kosul_d": ["tohumlar", "gulleler", "serap", "no", "ikiz", "hedef", "oda", "sancak"],
}
## Doğan ögede bulunması şart alanlar: görüntü bunları sormadan okur, eksikse paket bozuktur.
const GEREK := {"mangallar": ["yanik"], "sandiklar": ["buz", "acik", "acildi"], "yerdekiler": ["tur", "t", "hiz"], "mermiler": ["hiz", "omur", "dost"], "kuleler": ["t", "omur", "aci", "geri"], "etkiler": ["tur", "t", "sure"], "dogacak": ["tur", "t"],
	"tehlikeler": ["tip", "yon", "uz", "gen", "t", "uyari", "sure", "model"], "tuccarlar": ["oda"], "lanetliler": ["oda", "lanet", "durum", "acik"], "gizliler": ["oda", "no", "yon", "acik", "parla"], "tabelalar": ["oda", "ana", "tur", "kapi", "durum"],
	"koz": ["poz", "can", "maxcan", "t", "sure", "durum", "oda", "parla"], "tuzak_d": ["poz", "t", "sure", "durum", "oda", "muhurler"]}
const TOL := {"t": 0.12, "omur": 0.3, "geri": 0.4, "aci": 0.02, "yanik": 0.5, "acik": 0.3, "parla": 0.2, "ruzgar_t": 0.3, "kabuk": 1.0, "gen": 2.0, "uz": 4.0, "cikis": 0.4, "buz": 0.08}
const TOL_KONUM := {"yerdekiler": 20.0, "mermiler": 5.0, "etkiler": 2.0, "kuleler": 2.0}
const IZLEYEN := ["makara", "tutulma", "taksim", "g_yorunge"]  # sahibinin üstünde duran etkiler

const OYUNCU_ALAN := ["id", "kostum", "seviye", "maxcan", "silah", "nimet", "kemer", "beceri_tam", "kese", "dusme", "ayrildi", "soz"]
const DUSMAN_ALAN := ["tur", "boss", "azgin", "r", "maxcan", "durum", "isaret", "esik", "zirh_tam", "sayac", "yon"]
const HAYVAN_ALAN := ["tur", "seviye", "sahip"]
## Anlık alanlar: [ad, tür, saniyedeki değişim]. Türler: k konum, a/A yön, y sayı, s 0-100, o 0-1, i küçük tam sayı, z süre, p tepe (yalnız yükselince)
const OYUNCU_ANLIK := [["poz", "k"], ["bak", "a"], ["can", "y"], ["sal", "e"], ["soguk", "s"], ["ozel", "s"], ["bayrak", "i"], ["parla", "p", -5.0], ["kac_t", "z", -1.0], ["korunma", "z", -1.0], ["kombo", "i"],
	["beceri_cd", "z", -1.0], ["kac_cd", "z", -1.0], ["kalkan_t", "z", -1.0], ["guc_t", "z", -1.0], ["gizli", "z", -1.0], ["birikim", "y"], ["dus_t", "z", -1.0], ["kaldir", "o"], ["mesai_t", "z", -1.0]]
const DUSMAN_ANLIK := [["poz", "k"], ["bakis", "a"], ["can", "y"], ["parla", "p", -7.0], ["ez", "p", -6.0], ["sars", "p", -5.0], ["hedef", "A"], ["td", "z", 1.0], ["t", "t", 1.0], ["usu", "z", -1.0], ["sersem", "z", -1.0], ["zirh", "y"], ["sars_yon", "a"]]
const HAYVAN_ANLIK := [["poz", "k"], ["bak", "a"], ["yuru", "o"], ["vur_t", "z", -1.0]]

var ag: Ag
var basladi := false
var tutarsiz := 0  # istemci: canlı listesi oda sahibininkiyle uyuşmayan denetim sayısı
var denetim := 0
var deneme := false  # test: bozuk pakette bağlantı kapanmasın
var _say := 0
var _no := 0

# oda sahibi
var _yazilar := {}
var _sonkimlik := 0
var _golge := {}  # liste adı -> {no: son bilinen alanlar}
var _asil := {}  # liste adı -> {no: nesne}
var _damga := {}
var _gecer := {}
var _kimlik := {}  # nesnenin bellek numarası -> no
var _anlik := {}  # nesne no -> {son, kac}
var _son_t := 0.0
var _olaylar: Array = []
var _kayitlar := {}
var _sus: Array = []  # bu aralıkta biriken parça, ses, yazı kayıtları
var _adet := {}
var _seri := {"seri": 0}

# istemci
var _bekleyen: Array = []
var _okunan := []
var _ogeler := {}  # liste adı -> {no: nesne}
var _saat := 0.0
var _fark := -1e9  # oda sahibinin saati ile buradaki saat arasındaki en iyi tahmin
var _gecikme := 0.075
var _gec_kalma := 0.0
var _ornek := {}  # nesne no -> [[t, konum], ...]
var _son_paket := -1
var _girdi_no := 0
var _gecmis: Array = []  # [no, tahmini konum]
var _son_girdiler: Array = []
var _once := {}
var _tp := Vector2.INF  # önceden hesaplanan gerçek konum; çizilen konum buna yumuşakça yaklaşır
var _kay := Vector2.ZERO
var _yer := Vector2.INF
var sapma := 0.0  # ölçüm: son düzeltmenin boyu
var sapma_top := 0.0
var sapma_say := 0
var sicrama := 0

# ---------- ortak ----------
static func zindan_ozeti(z) -> int:
	return hash([z.u.kare, z.u.g, z.bolge, z.bolum, z.zor_mod, z.oyuncular.map(func(o): return o.id)]) & 0x7fffffff

static func _liste(z, ad: String) -> Array:
	return z.kosul_d.get(ad, []) if ad in KOSULDA else z.get(ad)

## Oda sahibi haber vermeden de iki tarafta aynı ilerleyen alanlar.
static func ilerlet(ad: String, e: Dictionary, dz: float) -> void:
	match ad:
		"mermiler":
			if e.has("omur"): e.omur -= dz
			if e.has("hiz") and e.has("poz"): e.poz += e.hiz * dz
			if e.has("gen") and e.get("tur") == "dalga": e.gen += dz * 38.0
		"yerdekiler":
			if e.has("t"): e.t += dz
			if e.has("hiz") and e.has("poz"):
				e.hiz *= exp(-4.0 * dz)
				e.poz += e.hiz * dz
		"etkiler", "tuzaklar", "tehlikeler", "tohumlar", "gulleler":
			if e.has("t"): e.t += dz
		"kuleler":
			if e.has("t"): e.t += dz
			if e.has("geri"): e.geri = maxf(0.0, e.geri - dz * 8.0)
		"dogacak":
			if e.has("t"): e.t -= dz
		"mangallar":
			if e.has("yanik"): e.yanik = maxf(0.0, e.yanik - dz)
		"sandiklar":
			if e.get("acildi", false): e.acik = minf(1.0, float(e.get("acik", 0.0)) + dz * 4.0)
		"lanetliler":
			if e.get("durum", 0) is int and e.get("durum", 0) == 2: e.acik = minf(1.0, float(e.get("acik", 0.0)) + dz * 3.0)
		"gizliler":
			if e.has("parla"): e.parla = maxf(0.0, e.parla - dz * 4.0)
		"koz":
			if e.has("parla"): e.parla = maxf(0.0, e.parla - dz * 5.0)
			if e.has("t") and e.get("durum", 0) == 0: e.t += dz
		"tuzak_d":
			if e.has("t") and e.get("durum", 0) == 0: e.t += dz
		"kosul_d":
			if e.has("ruzgar_t"): e.ruzgar_t -= dz
		"ortak":
			if e.has("cikis"): e.cikis = maxf(0.0, e.cikis - dz)
		"iksir_t":
			for k in e: e[k] -= dz
		"genel":
			if e.has("odak_t"): e.odak_t -= dz

static var _ses_ad: Array = []
static func _sesler() -> Array:
	if _ses_ad.is_empty():
		_ses_ad = Ses._depo.keys()
	return _ses_ad

static func _temiz(v: Variant) -> Variant:
	if v is Dictionary:
		var d := {}
		for k in v:
			if not AgKod.ozel(k):
				d[k] = _temiz(v[k])
		return d
	if v is Array:
		return v.map(func(q): return _temiz(q))
	return v

# =================================================== oda sahibi ===================================================
func _nesne_no(o) -> Array:
	if not is_instance_valid(o):
		return []
	var i: int = ag.z.oyuncular.find(o) if o is Object and o.get("girdi") != null else -1
	if i >= 0:
		return [L_OYUNCU, i]
	var n: int = _kimlik.get(o.get_instance_id(), -1)
	return [] if n < 0 else [L_DUSMAN if o.get("azgin") != null else L_HAYVAN, n]

func olay(l: Array) -> void:
	_olaylar.append(l)

func kayit_olayi(ad: String, n: int, en_cok: bool) -> void:
	var k := ad + ("^" if en_cok else "")
	_kayitlar[k] = maxi(int(_kayitlar.get(k, 0)), n) if en_cok else int(_kayitlar.get(k, 0)) + n

func _sus_yaz(tur: int, en_cok: int) -> AgKod.Yaz:
	_adet[tur] = int(_adet.get(tur, 0)) + 1
	if _adet[tur] > en_cok:
		return null
	var y := AgKod.Yaz.new()
	y.u8(tur)
	_sus.append(y)
	return y

func parca(p: Vector2, n: int, renk: Color, hiz: float, boy: float, yer: float) -> void:
	var y := _sus_yaz(A_PARCA, 26)
	if y:
		y.konum(p); y.u8(mini(n, 255)); y.renk(renk); y.oran(renk.a)
		y.u8(int(minf(hiz / 4.0, 255.0))); y.u8(int(minf(boy * 8.0, 255.0))); y.s.put_8(clampi(roundi(yer / 5.0), -127, 127))

func tane(p: Vector2, h: Vector2, renk: Color) -> void:
	var y := _sus_yaz(A_TANE, 8)
	if y:
		y.konum(p); y.yarim(h.x); y.yarim(h.y); y.renk(renk)

func kivilcim(p: Vector2, yon: Vector2, n: int, renk: Color, hiz: float, r: float) -> void:
	var y := _sus_yaz(A_KIVILCIM, 16)
	if y:
		y.konum(p); y.aci(yon); y.u8(n if yon != Vector2.ZERO else n | 128); y.renk(renk); y.u8(int(minf(hiz / 4.0, 255.0))); y.u8(int(minf(r, 255.0)))

func ses(ad: String, db: float, oynama: float) -> void:
	var i: int = _sesler().find(ad)
	var y := _sus_yaz(A_SES, 14) if i >= 0 else null
	if y:
		y.tam(i); y.s.put_8(clampi(roundi(db * 2.0), -127, 127)); y.oran(oynama)

func _yazi_topla(z) -> void:
	for q in z.yazilar:
		if q.has("_g"):
			continue
		q["_g"] = true
		var y := _sus_yaz(A_YAZI, 18)
		if y:
			y.konum(q.p); y.u8(int(clampf(q.y * 32.0, 0.0, 255.0))); y.renk(q.c); y.u8(int(q.b)); y.deger(int(q.m) if (q.m as String).is_valid_int() else q.m)

## Bölüm sonu gibi önemli haber sıradaki paketi beklemesin.
func hemen() -> void:
	_say = ADIM - 1

func sunucu_adim(z, _dt: float) -> void:
	basladi = true
	_say += 1
	_yazi_topla(z)
	if _say % ADIM != 0:
		return
	_no += 1
	var dz: float = z.t - _son_t
	_son_t = z.t
	var hedefler: Array = ag.kisiler.filter(func(k): return k.sira > 0 and k.sahne)
	# herkesin numarası önceden hazır olsun ki alanlar birbirini gösterebilsin
	for l in [z.dusmanlar, z.hayvanlar]:
		for d in l:
			if not _kimlik.has(d.get_instance_id()):
				_sonkimlik += 1
				_kimlik[d.get_instance_id()] = _sonkimlik
	var y := AgKod.Yaz.new()
	y.yazilar = _yazilar
	y.kim = _nesne_no
	y.u8(Ag.M_OLAY)
	y.u32(int(z.t * 1000.0))
	var bas := y.boy()
	_genel(y, z, dz)
	for i in z.oyuncular.size():
		var o = z.oyuncular[i]
		_nesne(y, L_OYUNCU, "oyuncular", i, o, OYUNCU_ALAN, [], dz)
		_sozluk(y, L_IKSIR, "iksir_t", i, o.iksir_t, dz)
	for d in z.dusmanlar:
		var n: int = _kimlik[d.get_instance_id()]
		_nesne(y, L_DUSMAN, "dusmanlar", n, d, DUSMAN_ALAN, DUSMAN_ANLIK, dz)
		_sozluk(y, L_EK, "ek", n, d.ek, dz)
	for h in z.hayvanlar:
		_nesne(y, L_HAYVAN, "hayvanlar", _kimlik[h.get_instance_id()], h, HAYVAN_ALAN, HAYVAN_ANLIK, dz)
	for i in LISTELER.size():
		var ad: String = LISTELER[i]
		for e in _liste(z, ad):
			_sozluk(y, i, ad, _sozluk_no(ad, e), e, dz)
	for i in TEKLER.size():
		_sozluk(y, L_TEK, TEKLER[i], i, z.get(TEKLER[i]), dz)
	_silinenler(y)
	for k in _kayitlar:
		_olaylar.append(["kayit", k.trim_suffix("^"), _kayitlar[k], k.ends_with("^")])
	_kayitlar.clear()
	if _no % TAZELE == 0:
		_olaylar.append(["ozet", _ozet(_asil)])
		if not z.bitti:  # bağlantı koparsa sonuç ekranı boş kalmasın
			for k in hedefler:
				k.giden.append(["ist", z.oyuncular[k.sira].ist])
	for l in _olaylar:
		y.u8(L_OLAY)
		y.deger(l)
	_olaylar.clear()
	if y.boy() > bas:
		var b := y.bitir()
		for k in hedefler:
			ag._yolla(k.id, b)
	for k in hedefler:
		if not k.giden.is_empty():
			ag._yolla(k.id, AgKod.paketle(Ag.M_KISI, k.giden))
			k.giden.clear()
	_anlik_yolla(z, dz, hedefler)
	if ag.es:
		ag.es.host.flush()

static func _ozet(asil: Dictionary) -> int:
	var h := 0
	for ad in LISTELER + ["dusmanlar", "hayvanlar"]:
		for n in asil.get(ad, {}):
			h = (h + (n * 31 + hash(ad)) % 1000003) % 1000000007
	return h

func _sozluk_no(ad: String, e: Dictionary) -> int:
	var n: int = e.get("_id", 0)
	if n == 0 or not is_same(_asil.get(ad, {}).get(n), e):  # kopyalanan mermi eski numarayı da taşır
		_sonkimlik += 1
		n = _sonkimlik
		e["_id"] = n
	return n

func _gecer_mi(ad: String, k: Variant) -> bool:
	var d: Dictionary = _gecer.get_or_add(ad, {})
	if not d.has(k):
		d[k] = not (AgKod.ozel(k) or String(k) in GIZLE["*"] or String(k) in GIZLE.get(ad, [])) if k is String or k is StringName else true
	return d[k]

func _farkli(ad: String, k: Variant, a: Variant, b: Variant) -> bool:
	match typeof(a):
		TYPE_FLOAT:
			if not (b is float or b is int):
				return true
			return absf(a - b) > TOL.get(k, 0.02 * maxf(1.0, absf(a)))
		TYPE_VECTOR2:
			if not b is Vector2:
				return true
			if not a.is_finite() or not b.is_finite():
				return a != b
			var tol: float = TOL_KONUM.get(ad, 1.0) if k == "poz" else (0.02 if a.length_squared() < 4.0 else 4.0)
			return a.distance_squared_to(b) > tol * tol
		TYPE_DICTIONARY, TYPE_ARRAY:
			return typeof(b) != typeof(a) or _temiz(a) != b
	return typeof(a) != typeof(b) or a != b

func _kaydet(ad: String, n: int, e: Variant) -> void:
	if not _asil.has(ad):
		_asil[ad] = {}
		_golge[ad] = {}
		_damga[ad] = {}
	_asil[ad][n] = e
	_golge[ad][n] = {}

func _sozluk(y: AgKod.Yaz, tur: int, ad: String, n: int, e: Dictionary, dz: float) -> void:
	var yeni: bool = not _asil.has(ad) or not _asil[ad].has(n)
	if yeni:
		_kaydet(ad, n, e)
	_damga[ad][n] = _no
	var g: Dictionary = _golge[ad][n]
	ilerlet(ad, g, dz)
	var l := []
	for k in e:
		if _gecer_mi(ad, k) and (not g.has(k) or _farkli(ad, k, e[k], g[k])):
			l.append(k)
	if ad == "etkiler" and not yeni and e.has("sahip") and (e.tur in IZLEYEN or e.has("izle")):
		l.erase("poz")
	if yeni or not l.is_empty():
		y.u8((EKLE if yeni else DEGIS) << 5 | tur)
		y.tam(n)
		y.tam(l.size())
		for k in l:
			y.deger(k)
			y.deger(e[k])
			g[k] = _temiz(e[k])
	if g.size() > 0:
		var sil := []
		for k in g:
			if not e.has(k):
				sil.append(k)
		if not sil.is_empty():
			y.u8(ANAHTAR_SIL << 5 | tur)
			y.tam(n)
			y.deger(sil)
			for k in sil: g.erase(k)

## Oyuncu, canavar ve hayvan: alan listesi elle verilir. Doğarken anlık alanlar da gider.
func _nesne(y: AgKod.Yaz, tur: int, ad: String, n: int, o, alanlar: Array, anlik: Array, _dz: float) -> void:
	var yeni: bool = not _asil.has(ad) or not _asil[ad].has(n)
	if yeni:
		_kaydet(ad, n, o)
	_damga[ad][n] = _no
	var g: Dictionary = _golge[ad][n]
	var l := []
	for k in alanlar:
		if not g.has(k) or _farkli(ad, k, o.get(k), g[k]):
			l.append(k)
	if yeni:
		for q in anlik:
			l.append(q[0])
	elif not l.is_empty() and "durum" in l:
		l.append("td")
		l.append("hedef")
	if l.is_empty():
		return
	y.u8((EKLE if yeni else DEGIS) << 5 | tur)
	y.tam(n)
	y.tam(l.size())
	for k in l:
		var v: Variant = o.get(k)
		y.deger(k)
		y.deger(v)
		if k in alanlar:
			g[k] = _temiz(v)

func _silinenler(y: AgKod.Yaz) -> void:
	for ad in _damga:
		var d: Dictionary = _damga[ad]
		var l := []
		for n in d:
			if d[n] != _no:
				l.append(n)
		if l.is_empty():
			continue
		var tur: int = {"oyuncular": L_OYUNCU, "dusmanlar": L_DUSMAN, "hayvanlar": L_HAYVAN, "ek": L_EK, "iksir_t": L_IKSIR}.get(ad, LISTELER.find(ad))
		for n in l:
			if ad == "dusmanlar" or ad == "hayvanlar":
				_kimlik.erase(_asil[ad][n].get_instance_id())
				_anlik.erase(n)
			d.erase(n)
			_asil[ad].erase(n)
			_golge[ad].erase(n)
			if ad != "ek":  # canavarla birlikte zaten gider
				y.u8(SIL << 5 | tur)
				y.tam(n)

func _genel(y: AgKod.Yaz, z, dz: float) -> void:
	_sozluk(y, L_GENEL, "genel", 0, {"oda": z.oda.id if z.oda else -1, "kapali": z.kapali.keys(), "muhur": z.muhur.keys(), "portal": z.portal, "lanetler": z.lanetler, "oldurulen": z.oldurulen, "seri": z.seri,
		"odak": z.odak, "odak_t": maxf(-1.0, z.odak_t), "yavas": z.yavas_t > 0.0,
		"odalar": z.u.odalar.map(func(r): return int(r.temiz) | int(r.aktif) << 1 | int(r.gorundu) << 2 | r.dalga << 3)}, dz)

# ---------- anlık akış ----------
static func bayrak(o) -> int:
	return int(o.isiniyor) | int(o.kabuk) << 1 | int(o.girdi.yon != Vector2.ZERO) << 2 | int(not o.secimler.is_empty()) << 3 | int(o.vurdu) << 4

func _anlik_kayit(y: AgKod.Yaz, tur: int, n: int, anahtar: int, o, alanlar: Array, dz: float) -> void:
	var d: Dictionary = _anlik.get_or_add(anahtar, {})
	if d.is_empty():
		d.son = []
		d.kac = PackedByteArray()
		d.son.resize(alanlar.size())
		d.kac.resize(alanlar.size())
	var tam: bool = (_no + n) % TAZELE == 0
	var maske := 0
	var son: Array = d.son
	for i in alanlar.size():
		var q: Array = alanlar[i]
		var v: Variant = bayrak(o) if q[0] == "bayrak" else o.get(q[0])
		var oncesi: Variant = son[i]
		var degisti := oncesi == null
		var x: Variant = v
		match q[1]:
			"k": x = clampi(roundi(v.x * 2.0), 0, 65535) << 16 | clampi(roundi(v.y * 2.0), 0, 65535)
			"a": x = roundi(v.angle() / TAU * 256.0) & 255
			"A": x = roundi(v.angle() / TAU * 16384.0) & 16383
			"s": x = roundi(v * 2.55)
			"o": x = roundi(v * 50.0)
			"e": x = 0 if v < 0.0 else roundi(v * 20.0) + 1
			"y": degisti = degisti or absf(v - oncesi) > maxf(0.3, absf(v) * 0.002) or (v == 0.0) != (oncesi == 0.0)
			"i": pass
			_:
				if not degisti:
					var hiz: float = q[2] * (0.55 if q[1] == "t" and o.usu > 0.0 else 1.0)
					oncesi += dz * hiz
					if hiz < 0.0:
						oncesi = maxf(0.0, oncesi)
					son[i] = oncesi
					degisti = v > oncesi + 0.15 if q[1] == "p" else absf(v - oncesi) > (0.12 if q[1] == "z" else 0.3)
		if q[1] in ["k", "a", "A", "s", "o", "e", "i"]:
			degisti = degisti or x != oncesi
		if degisti:
			son[i] = x
			d.kac[i] = 1 if q[1] == "p" else TEKRAR
		if d.kac[i] > 0 or (tam and q[1] != "p"):
			d.kac[i] = maxi(0, d.kac[i] - 1)
			maske |= 1 << i
			if q[1] in ["z", "t", "y", "p"]:
				son[i] = v
	if maske == 0:
		return
	y.u8(tur)
	y.tam(n)
	y.tam(maske)
	for i in alanlar.size():
		if maske >> i & 1:
			var q: Array = alanlar[i]
			var v: Variant = bayrak(o) if q[0] == "bayrak" else o.get(q[0])
			match q[1]:
				"k": y.konum(v)
				"a": y.aci(v)
				"A": y.aci2(v)
				"s": y.oran(v / 100.0)
				"o": y.oran(v)
				"e": y.u8(0 if v < 0.0 else 1 + int(clampf(v, 0.0, 1.0) * 254.0))
				"i": y.u8(int(v))
				"p": y.oran(v)
				_: y.yarim(v)

func _anlik_yolla(z, dz: float, hedefler: Array) -> void:
	var govdeler: Array[PackedByteArray] = []
	var y := AgKod.Yaz.new()
	var kayitlar: Array = []
	for i in z.oyuncular.size():
		kayitlar.append([A_OYUNCU, i, -1 - i, z.oyuncular[i], OYUNCU_ANLIK])
	for d in z.dusmanlar:
		var n: int = _kimlik[d.get_instance_id()]
		kayitlar.append([A_DUSMAN, n, n, d, DUSMAN_ANLIK])
	for h in z.hayvanlar:
		var n: int = _kimlik[h.get_instance_id()]
		kayitlar.append([A_HAYVAN, n, n, h, HAYVAN_ANLIK])
	for q in kayitlar:
		_anlik_kayit(y, q[0], q[1], q[2], q[3], q[4], dz)
		if y.boy() > PAKET - 90:
			govdeler.append(y.bitir())
			y = AgKod.Yaz.new()
	if z.sarsinti > 0.5:
		y.u8(A_SARSINTI)
		y.u8(int(minf(z.sarsinti * 10.0, 255.0)))
	for q in _sus:
		if y.boy() + q.boy() > PAKET:
			govdeler.append(y.bitir())
			y = AgKod.Yaz.new()
		y.s.put_data(q.bitir())
	_sus.clear()
	_adet.clear()
	govdeler.append(y.bitir())
	for k in hedefler:
		var o = z.oyuncular[k.sira]
		var b := AgKod.Yaz.new()
		b.u8(Ag.M_ANLIK)
		b.u16(_no)
		b.u32(int(z.t * 1000.0))
		b.u16(k.onay)
		b.s.put_float(o.poz.x); b.s.put_float(o.poz.y); b.yarim(o.hiz.x); b.yarim(o.hiz.y)
		var bas := b.bitir()
		for g in govdeler:
			ag._yolla(k.id, bas + g, false)

# ===================================================== istemci =====================================================
func al(b: PackedByteArray, o: AgKod.Oku) -> void:
	if ag.z == null:  # zindan daha açılmadı: sıralı olanlar beklesin
		if b[0] != Ag.M_ANLIK and _bekleyen.size() < 3000:
			_bekleyen.append(b)
		return
	if not _bekleyen.is_empty():
		_bekleyenler()
	match b[0]:
		Ag.M_OLAY: _olay_al(ag.z, o)
		Ag.M_KISI:
			var l: Variant = AgKod.ac(o)
			if l is Array:
				for q in l:
					if q is Array and not q.is_empty() and q[0] is String:
						_olay_isle(ag.z, q)
		Ag.M_ANLIK: _anlik_al(ag.z, o)
	if o.hata:
		ag.olcum.bozuk += 1
		if b[0] != Ag.M_ANLIK and not deneme:  # sıralı akış bir kez şaşınca gerisi güvenilmez
			ag._koptu("Oda sahibinden anlaşılmayan bilgi geldi.")

func _bekleyenler() -> void:
	var l := _bekleyen
	_bekleyen = []
	for b in l:
		var o := AgKod.Oku.new(b)
		o.u8()
		al(b, o)

## Zindan açılınca bir kez: listeler oda sahibinden gelecek, yerel kopyalar boşalır.
func istemci_hazir(z) -> void:
	for ad in LISTELER:
		_liste(z, ad).clear()
	z.hayvanlar.clear()
	for i in z.oyuncular.size():
		_koy("oyuncular", i, z.oyuncular[i])
	ag._yolla(1, AgKod.paketle(Ag.M_SAHNE, zindan_ozeti(z)))
	_bekleyenler()

func _koy(ad: String, n: int, e: Variant) -> void:
	_ogeler.get_or_add(ad, {})[n] = e

func bul(ad: String, n: int) -> Variant:
	return (_ogeler if ag.kip == Ag.ISTEMCI else _asil).get(ad, {}).get(n)

func _kim_bul(tur: int, n: int) -> Variant:
	return bul({L_OYUNCU: "oyuncular", L_DUSMAN: "dusmanlar", L_HAYVAN: "hayvanlar"}.get(tur, ""), n)

func _olay_al(z, o: AgKod.Oku) -> void:
	o.yazilar = _okunan
	o.kim = _kim_bul
	var tz := o.u32() / 1000.0
	_saat_isle(tz, false)
	var lag := clampf(z.t - tz, 0.0, 0.6)
	while o.var_mi():
		var b := o.u8()
		var is_ := b >> 5
		var tur := b & 31
		if b == L_OLAY:
			var l: Variant = o.deger()
			if not o.hata and l is Array and not l.is_empty() and l[0] is String:
				_olay_isle(z, l)
			continue
		var n := o.tam()
		if is_ == SIL:
			_sil(z, tur, n)
			continue
		if is_ == ANAHTAR_SIL:
			var l: Variant = o.deger()
			var e: Variant = _oge(z, tur, n, false)
			if l is Array and e is Dictionary:
				for k in l: e.erase(k)
			continue
		var k := o.tam()
		if k > 200:
			o.hata = true
		var d := {}
		for i in k:
			var ad: Variant = o.deger()
			var v: Variant = o.deger()
			if o.hata: break
			d[ad] = v
		if not o.hata and not _uygula(z, tur, n, d, lag, is_ == EKLE):
			o.hata = true

func _oge(z, tur: int, n: int, _yeni: bool) -> Variant:
	if tur < LISTELER.size():
		return bul(LISTELER[tur], n)
	match tur:
		L_OYUNCU: return bul("oyuncular", n)
		L_DUSMAN: return bul("dusmanlar", n)
		L_HAYVAN: return bul("hayvanlar", n)
		L_EK:
			var d = bul("dusmanlar", n)
			return d.ek if d else null
		L_IKSIR:
			var p = bul("oyuncular", n)
			return p.iksir_t if p else null
		L_TEK: return z.get(TEKLER[n]) if n < TEKLER.size() else null
	return null

static func _ayni_tur(a: Variant, b: Variant) -> bool:
	var x := typeof(a)
	var y := typeof(b)
	return x == y or x == TYPE_NIL or y == TYPE_NIL or (x in [TYPE_INT, TYPE_FLOAT] and y in [TYPE_INT, TYPE_FLOAT]) or (x in [TYPE_STRING, TYPE_STRING_NAME] and y in [TYPE_STRING, TYPE_STRING_NAME])

## Alanları yerine koyar. Türü tutmayan ya da eksik gelen bilgi reddedilir (false).
func _uygula(z, tur: int, n: int, d: Dictionary, lag: float, yeni: bool) -> bool:
	if tur == L_GENEL:
		return _genel_uygula(z, d)
	var e: Variant = _oge(z, tur, n, yeni)
	if e == null and yeni:
		if tur < LISTELER.size():
			if not d.get("poz") is Vector2 or not GEREK.get(LISTELER[tur], []).all(func(k): return d.has(k) and d[k] != null):
				return false
			if d.get("tur") is String and LISTELER[tur] == "dogacak" and not Veri.DUSMANLAR.has(d.tur):
				return false
			e = {"_id": n}
			_koy(LISTELER[tur], n, e)
			_liste(z, LISTELER[tur]).append(e)
		elif tur == L_DUSMAN and d.get("tur") is String and Veri.DUSMANLAR.has(d.tur):
			e = z.Dusman.new()
			_koy("dusmanlar", n, e)
		elif tur == L_HAYVAN and d.get("sahip") != null and Veri.HAYVANLAR.has(d.get("tur")):
			e = z.Hayvan.new()
			_koy("hayvanlar", n, e)
	if e == null:
		return not yeni
	if e is Dictionary:
		for k in d:
			if e.has(k) and not _ayni_tur(e[k], d[k]):
				return false
		if tur == L_TEK and not d.is_empty() and not GEREK.get(TEKLER[n], []).all(func(k): return d.has(k) or e.has(k)):
			return false
		if tur == L_TEK and TEKLER[n] == "kosul_d" and d.has("yer") and d.yer is Vector2 and d.yer.is_finite() and not yeni and (e.get("yer", Vector2.INF) as Vector2).is_finite():
			_yer = d.yer  # gezen daire kayarak gitsin
			d.erase("yer")
		for k in d:
			e[k] = d[k]
		_yetistir(LISTELER[tur] if tur < LISTELER.size() else "", e, d, lag)
		if tur < LISTELER.size() and LISTELER[tur] == "gizliler" and d.get("acik", false) and int(e.get("no", -1)) >= 0 and int(e.no) < z.u.gizli.size():
			z.u.ac(int(e.no))
		return true
	for k in d:
		if k is String and k in e and _ayni_tur(e.get(k), d[k]):
			if tur == L_OYUNCU and k == "kemer" and e == z.ben():
				_kemer(e, d[k])
			e.set(k, d[k])
	if yeni and tur == L_DUSMAN:
		z.dusmanlar.append(e)
		_ornek[n] = [[z.t, e.poz]]
		Kosu.gunluk(e)
	elif yeni and tur == L_HAYVAN:
		z.hayvanlar.append(e)
		_ornek[n] = [[z.t, e.poz]]
	if tur == L_OYUNCU:
		if d.has("soz"):
			e.soz_t = Ortak.SOZ_SURE
		if e == z.ben():
			z.altin = e.kese
	return true

func _kemer(o, yeni: Array) -> void:
	for i in mini(yeni.size(), o.kemer.size()):
		if int(yeni[i].adet) < int(o.kemer[i].adet):
			o.gel.iksir_ara_t = Gelisim.IKSIR_ARA

## Paket yoldayken geçen süreyi ekler: mermi ve uyarılar oda sahibindeki yerinden başlar.
func _yetistir(ad: String, e: Dictionary, d: Dictionary, lag: float) -> void:
	if lag <= 0.0 or not (d.has("poz") or d.has("t") or d.has("omur")):
		return
	var g := {}
	for k in ["t", "omur", "poz", "hiz"]:
		if d.has(k): g[k] = d[k]
	if g.has("poz") and not g.has("hiz") and e.get("hiz") is Vector2:
		g.hiz = e.hiz
	ilerlet(ad, g, lag)
	for k in ["t", "omur", "poz"]:
		if d.has(k): e[k] = g[k]

const GENEL_TUR := {"oda": TYPE_INT, "kapali": TYPE_ARRAY, "muhur": TYPE_ARRAY, "odalar": TYPE_ARRAY, "seri": TYPE_INT, "yavas": TYPE_BOOL, "lanetler": TYPE_ARRAY, "portal": TYPE_VECTOR2, "odak": TYPE_VECTOR2, "odak_t": TYPE_FLOAT, "oldurulen": TYPE_INT}
func _genel_uygula(z, d: Dictionary) -> bool:
	for k in d:
		if typeof(d[k]) != GENEL_TUR.get(k, typeof(d[k])):
			return false
	for k in d:
		var v: Variant = d[k]
		match k:
			"oda": z.oda = z.u.odalar[v] if v is int and v >= 0 and v < z.u.odalar.size() else null
			"kapali", "muhur":
				var y := {}
				for h in v:
					if h is Vector2i: y[h] = true
				z.set(k, y)
			"odalar":
				for i in mini(v.filter(func(q): return q is int).size(), z.u.odalar.size()):
					var r = z.u.odalar[i]
					r.temiz = v[i] & 1 == 1
					r.aktif = v[i] >> 1 & 1 == 1
					r.gorundu = v[i] >> 2 & 1 == 1
					r.dalga = v[i] >> 3
			"seri":
				if v > z.seri:
					z.seri_t = 3.0
					if v / 20 > z.seri / 20:
						z.hud.seri_parla()
				z.seri = v
				z.en_seri = maxi(z.en_seri, v)
			"yavas": z.yavas_t = 0.5 if v else 0.0
			"lanetler": z.lanetler = v.filter(func(q): return Odalar.LANETLER.has(q))
			"portal", "odak", "odak_t", "oldurulen": z.set(k, v)
	return true

func _sil(z, tur: int, n: int) -> void:
	if tur < LISTELER.size():
		var ad: String = LISTELER[tur]
		var e: Variant = bul(ad, n)
		var l := _liste(z, ad)
		for i in l.size():
			if is_same(l[i], e):
				l.remove_at(i)
				break
		_ogeler.get(ad, {}).erase(n)
		return
	var ad2: String = {L_DUSMAN: "dusmanlar", L_HAYVAN: "hayvanlar"}.get(tur, "")
	if ad2 != "":
		var e = bul(ad2, n)
		if e != null:
			z.get(ad2).erase(e)
		_ogeler.get(ad2, {}).erase(n)
		_ornek.erase(n)

## Tek seferlik işler. Tanınmayan ad atlanır; ileride eklenen olay eski tarafı bozmaz.
func _olay_isle(z, l: Array) -> void:
	var a: Variant = l[1] if l.size() > 1 else null
	match l[0]:
		"duyuru":
			if l.size() > 3: z.hud.duyuru(str(a), str(l[2]), float(l[3]))
		"muzik":
			if a is String and ResourceLoader.exists("res://sesler/%s.wav" % a): Ses.muzik(a)
		"kayit":
			if a is String and l.size() > 3: Kayit.olay(a, int(l[2]), l[3] == true)
		"yenildi":
			if Veri.DUSMANLAR.has(a): Kayit.veri.canavar[a] = int(Kayit.veri.canavar.get(a, 0)) + 1
		"xp":
			if a is int:
				z.xp_toplam += a
				Kayit.xp_ekle(z.ben().id, a)
		"elmas":
			if a is int:
				z.elmas += a
				Kayit.veri.elmas = int(Kayit.veri.elmas) + a
		"iksir":
			if Gelisim.IKSIRLER.has(a): Gelisim.iksir_ekle(a, -1)
		"canta":
			if a is Dictionary: Kayit.silah_ekle(AgProfil.silah(a, Veri.KAHRAMANLAR[z.ben().id].silah_tipi))
		"bulundu":
			if a is Dictionary:
				var s := AgProfil.silah(a, Veri.KAHRAMANLAR[z.ben().id].silah_tipi)
				var no := int(s.id)
				Kayit.silah_ekle(s)
				z.hud.silah_penceresi(s, no)
		"nimet":
			if a is Array and a.all(func(q): return Veri.NIMETLER.has(q)):
				z.ben().secimler.append(a)
				z.hud.nimet_sec(a)
		"nimet_bitti":
			z.ben().secimler.pop_front()
			z.hud.nimet_kapat()
		"tuccar":
			if a is Dictionary and a.get("mallar") is Array: z.hud.tuccar_ac(a)
		"lanet":
			var s: Variant = bul("lanetliler", a) if a is int else null
			if s != null: z.hud.lanet_ac(s)
		"pencere_kapat": z.hud.oda_kapat()
		"boss_odulu": z._boss_odulu()
		"ist":
			if a is Dictionary: _ist_al(z, a)
		"bitti":
			_bitis = [a == true, str(l[2]) if l.size() > 2 else ""]
		"ozet":
			denetim += 1
			if a != _ozet(_ogeler):
				tutarsiz += 1

var _bitis: Array = []

func _ist_al(z, a: Dictionary) -> void:
	for k in z.ben().ist:
		if a.get(k) is float or a.get(k) is int:
			z.ben().ist[k] = a[k]
	bitir(z)

## Sonuç ekranı, bu oyuncunun sayıları da gelince açılır.
func bitir(z) -> void:
	if _bitis.is_empty() or z.bitti:
		return
	if _bitis[1] != "":
		z.ozet.koptu = _bitis[1]
	ag._bitiyor = true
	z.bitir(_bitis[0])

# ---------- saat ----------
## Kaybolup yeniden yollanan sıralı paketler çok geç gelir; onlar konumların gecikme payını büyütmez.
func _saat_isle(tz: float, anlik := true) -> void:
	var f := tz - _saat
	if f > _fark or _fark - f > 1.0:
		_fark = f
	elif anlik:
		_gec_kalma = maxf(_gec_kalma, _fark - f)

func _anlik_al(z, o: AgKod.Oku) -> void:
	var no := o.u16()
	var tz := o.u32() / 1000.0
	var onay := o.u16()
	if not o._yeter(8):
		return
	var poz := Vector2(o.s.get_float(), o.s.get_float())
	var hiz := Vector2(o.yarim(), o.yarim())
	if o.hata or not poz.is_finite():
		o.hata = true
		return
	_saat_isle(tz)
	if _son_paket < 0 or Ag._yeni_mi(no, _son_paket):
		_son_paket = no
		_onayla(z, onay, poz, hiz)
		basladi = true
	var lag := clampf(z.t - tz, 0.0, 0.6)
	while o.var_mi():
		match o.u8():
			A_OYUNCU: _anlik_uygula(z, "oyuncular", o, OYUNCU_ANLIK, tz, lag)
			A_DUSMAN: _anlik_uygula(z, "dusmanlar", o, DUSMAN_ANLIK, tz, lag)
			A_HAYVAN: _anlik_uygula(z, "hayvanlar", o, HAYVAN_ANLIK, tz, lag)
			A_PARCA:
				var p := o.konum()
				var n := o.u8()
				var c := o.renk()
				c.a = o.oran()
				var h := o.u8() * 4.0
				var b := o.u8() / 8.0
				var yer := (o.s.get_8() if o._yeter(1) else 0) * 5.0
				if not o.hata: z._parca(p, n, c, h, b, yer)
			A_TANE:
				var p := o.konum()
				var h := Vector2(o.yarim(), o.yarim())
				var c := o.renk()
				if not o.hata: z._tane(p, h, c)
			A_KIVILCIM:
				var p := o.konum()
				var y := o.aci()
				var n := o.u8()
				var c := o.renk()
				var h := o.u8() * 4.0
				var r := float(o.u8())
				if not o.hata: Vurus.kivilcim(z, p, Vector2.ZERO if n & 128 else y, n & 127, c, h, r)
			A_SES:
				var i := o.tam()
				var db := (o.s.get_8() if o._yeter(1) else 0) / 2.0
				var oy := o.oran()
				var l := _sesler()
				if not o.hata and i < l.size() and lag < 0.3: Ses.cal(l[i], db, oy)
			A_YAZI:
				var p := o.konum()
				var y := o.u8() / 32.0
				var c := o.renk()
				var b := o.u8()
				var m: Variant = o.deger()
				if not o.hata and z.yazilar.size() < 90: z.yazilar.append({"p": p, "y": y, "m": str(m), "t": 0.0, "c": c, "b": b})
			A_SARSINTI: z.sarsinti = maxf(z.sarsinti, o.u8() / 10.0)
			_:
				o.hata = true

func _anlik_uygula(z, ad: String, o: AgKod.Oku, alanlar: Array, tz: float, lag: float) -> void:
	var n := o.tam()
	var maske := o.tam()
	var e = bul(ad, n)
	var benim: bool = e != null and e == z.ben()
	for i in alanlar.size():
		if not (maske >> i & 1):
			continue
		var q: Array = alanlar[i]
		var v: Variant = null
		match q[1]:
			"k": v = o.konum()
			"a": v = o.aci()
			"A": v = o.aci2()
			"s": v = o.oran() * 100.0
			"o", "p": v = o.oran()
			"e":
				var b := o.u8()
				v = -1.0 if b == 0 else (b - 1) / 254.0
			"i": v = o.u8()
			"z", "t":
				v = o.yarim()
				if v > 0.0: v = maxf(0.0, v + lag * q[2])
			_: v = o.yarim()
		if e == null or o.hata:
			continue
		if q[0] == "poz":
			if not benim: _ornekle(n if ad != "oyuncular" else -1 - n, tz, v)
		elif q[0] == "bayrak":
			e.isiniyor = v & 1 == 1
			e.kabuk = v >> 1 & 1 == 1
			e.set_meta("yuruyor", v >> 2 & 1 == 1)
			e.set_meta("seciyor", v >> 3 & 1 == 1)
			if not benim: e.vurdu = v >> 4 & 1 == 1
		elif benim and q[0] in ["bak", "sal", "kombo", "kac_t", "kac_cd"] and e.can > 0.0:
			if q[0] == "kac_cd" and e.kac_t <= 0.0 and absf(e.kac_cd - v) > 0.35: e.kac_cd = v
		else:
			if q[0] == "can" and benim: _can_degisti(z, e, v)
			e.set(q[0], v)

func _can_degisti(z, o, v: float) -> void:
	if v < o.can - 0.5 and not o.isiniyor and o.can - v > o.maxcan * 0.01:
		z.hud.hasar_goster((o.can - v) / o.maxcan)
	if v > 0.0 and o.can <= 0.0:
		_tp = Vector2.INF

func _ornekle(anahtar: int, tz: float, p: Vector2) -> void:
	var l: Array = _ornek.get_or_add(anahtar, [])
	if not l.is_empty():
		if tz <= l[-1][0] - 0.0005:
			return  # sırası geçmiş paket
		if l[-1][1].distance_to(p) > 170.0:  # ışınlandı: arada kayma
			l.clear()
		elif tz - l[-1][0] > 0.12:  # duruyordu, yeni yürümeye başladı
			l.append([tz - 0.05, l[-1][1]])
	l.append([tz, p])
	while l.size() > 8:
		l.pop_front()

static func _ara(l: Array, t: float) -> Vector2:
	for i in range(l.size() - 1, 0, -1):
		if l[i - 1][0] <= t:
			return (l[i - 1][1] as Vector2).lerp(l[i][1], clampf((t - l[i - 1][0]) / maxf(0.001, l[i][0] - l[i - 1][0]), 0.0, 1.0))
	return l[0][1]

# ---------- istemcinin her adımı ----------
func istemci_adim(z, dt: float) -> void:
	if not _bekleyen.is_empty():
		_bekleyenler()
	var hizli := dt * (0.28 if z.yavas_t > 0.0 else 1.0)
	z.yavas_t = maxf(0.0, z.yavas_t - dt)
	_saat += hizli
	var o = z.ben()
	if z.bot:
		z.bot.dusun(z, o, dt)
	else:
		z._girdi_oku(o)
	Ortak.girdi_son(z, o, dt)
	_girdi_gonder(o)
	if not basladi:
		return
	# saat: oda sahibinin saatini yumuşakça izler; paket takılırsa en çok 0,3 sn ileri gider
	_fark -= dt * 0.1
	_gec_kalma = maxf(0.0, _gec_kalma - dt * 0.04)
	_gecikme = lerpf(_gecikme, clampf(ADIM / 60.0 + 0.016 + _gec_kalma, 0.066, 0.25), 1.0 - exp(-2.0 * dt))
	var hedef := _saat + _fark
	var hata: float = hedef - z.t
	var dz: float = hizli * clampf(1.0 + hata * 4.0, 0.2, 2.0) if absf(hata) < 0.5 else maxf(0.0, hata)
	if ag.son_duyum > 0.35:
		dz = 0.0
	z.t += dz
	if not z.bitti:
		z.sure += dz
	if z.seri > 0:
		z.seri_t -= dz
	z.odak_t -= dz
	_canlilar(z, dz)
	_tahmin(z, o, dt)
	for ad in LISTELER:
		for e in _liste(z, ad):
			ilerlet(ad, e, dz)
	for e in z.etkiler:
		if e.get("sahip") != null and e.has("poz") and (e.get("tur") in IZLEYEN or e.has("izle")):
			e.poz = e.sahip.poz
	for ad in TEKLER:
		ilerlet(ad, z.get(ad), dz)
	if _yer.is_finite() and z.kosul_d.get("yer") is Vector2 and z.kosul_d.yer.is_finite():
		z.kosul_d.yer = z.kosul_d.yer.lerp(_yer, 1.0 - exp(-12.0 * dt))
	z._ortam_sesi()
	Kosu.laf(z)
	gorsel_adim(z, dt)

## Yalnızca görüntü olan şeyler; bağlantı koptuktan sonra da yürür.
static func gorsel_adim(z, dt: float) -> void:
	z.sarsinti = maxf(0.0, z.sarsinti - dt * 28.0)
	for i in range(z.parca.size() - 1, -1, -1):
		var q = z.parca[i]
		q.o -= dt
		q.p += q.h * dt
		q.h *= 1.0 - 3.0 * dt
		q.y += q.vy * dt
		q.vy -= q.g / 40.0 * dt
		if q.o <= 0.0:
			z.parca.remove_at(i)
	for i in range(z.yazilar.size() - 1, -1, -1):
		z.yazilar[i].t += dt
		if z.yazilar[i].t > 0.8:
			z.yazilar.remove_at(i)

func _sureler(e, alanlar: Array, dz: float) -> void:
	for q in alanlar:
		if q.size() > 2:
			var v: float = e.get(q[0])
			if q[2] > 0.0:
				e.set(q[0], v + dz * q[2] * (0.55 if q[1] == "t" and e.usu > 0.0 else 1.0))
			elif v > 0.0:
				e.set(q[0], maxf(0.0, v + dz * q[2]))

func _canlilar(z, dz: float) -> void:
	var t: float = z.t - _gecikme
	for i in z.oyuncular.size():
		var o = z.oyuncular[i]
		if o != z.ben():
			var p0: Vector2 = o.poz
			if _ornek.has(-1 - i):
				o.poz = _ara(_ornek[-1 - i], t)
			var yuruyor: bool = o.get_meta("yuruyor", false) and o.can > 0.0
			o.hiz = (o.poz - p0) / maxf(0.001, dz) if dz > 0.0 else Vector2.ZERO
			if yuruyor and o.kac_t <= 0.0 and p0.distance_to(o.poz) < 40.0:
				z._ayak_izi(o, p0.distance_to(o.poz))
			_canlandir(o, yuruyor, dz)
			_sureler(o, OYUNCU_ANLIK, dz)
		else:
			_sureler(o, OYUNCU_ANLIK, dz)
		o.gel.iksir_ara_t = maxf(0.0, float(o.gel.get("iksir_ara_t", 0.0)) - dz)
		o.soz_t = maxf(0.0, o.soz_t - dz)
		ilerlet("iksir_t", o.iksir_t, dz)
	for n in _ogeler.get("dusmanlar", {}):
		var d = _ogeler.dusmanlar[n]
		if _ornek.has(n):
			d.poz = _ara(_ornek[n], t)
		_sureler(d, DUSMAN_ANLIK, dz)
	for n in _ogeler.get("hayvanlar", {}):
		var h = _ogeler.hayvanlar[n]
		if _ornek.has(n):
			h.poz = _ara(_ornek[n], t)
		h.faz += dz * (6.0 + 10.0 * h.yuru)
		h.vur_t = maxf(0.0, h.vur_t - dz)

static func _canlandir(o, yuruyor: bool, dt: float) -> void:
	o.yuru = lerpf(o.yuru, 1.0 if yuruyor else 0.0, 1.0 - exp(-14.0 * dt))
	o.faz += dt * (13.0 if yuruyor else 5.0)

# ---------- kendi oyuncusunu önceden yürütme ----------
func _girdi_gonder(o) -> void:
	var g: Dictionary = o.girdi
	_girdi_no = (_girdi_no + 1) & 65535
	_son_girdiler.push_front([_girdi_no, g.duplicate()])
	while _son_girdiler.size() > 3:
		_son_girdiler.pop_back()
	ag.girdi_yolla(_son_girdiler)
	var maske := 0
	for i in Ag.BASILAN.size():
		var ad: String = Ag.BASILAN[i]
		var b: bool = int(g.iksir) == 1 if ad == "iksir1" else (int(g.iksir) == 2 if ad == "iksir2" else bool(g[ad]))
		if b and not (_once.get(ad, false)):
			maske |= 1 << i
		_once[ad] = b
	if maske:
		ag.bas_yolla(maske, g)

## Yürüme, kaçınma ve saldırı duruşu beklemeden burada başlar. Hasar, mermi ve beceri etkisi oda sahibinden gelir.
func _tahmin(z, o, dt: float) -> void:
	var g: Dictionary = o.girdi
	if _tp == Vector2.INF:
		_tp = o.poz
		_kay = Vector2.ZERO
	if o.can <= 0.0 or z.bitti:
		_kay *= exp(-10.0 * dt)
		o.poz = _tp + _kay
		_canlandir(o, false, dt)
		return
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	if (g.nisan as Vector2).length() > 4.0:
		o.bak = (g.nisan as Vector2).normalized()
	o.kombo_t = maxf(0.0, o.kombo_t - dt)
	if GelisimEtki.yt(o, "cevik"):
		o.kac_cd = maxf(0.0, o.kac_cd - dt * (1.0 / (1.0 - Gelisim.CEVIK_SURE * GelisimEtki.yt(o, "cevik")) - 1.0))
	o.poz = _tp
	var su: bool = z.u.al(z.hucre(o.poz)) == ZindanUret.KAYGAN and o.kac_t <= 0.0
	if g.kac and o.kac_cd <= 0.0 and o.kac_t <= 0.0:
		o.kac_t = 0.18
		o.kac_cd = 0.9
		o.kac_yon = g.yon if g.yon != Vector2.ZERO else o.bak
		o.set_meta("atil", 760.0)
	elif g.beceri and o.beceri_cd <= 0.0 and o.kac_t <= 0.0:  # kahramanı yerinden oynatan beceriler
		if o.id == "poyraz":
			o.kac_t = 0.2
			o.kac_yon = o.bak
			o.set_meta("atil", 1350.0)
			o.beceri_cd = 0.4  # asıl süre oda sahibinden gelir
		elif o.id == "yelda" and GelisimEtki.yt(o, "yelda_geri"):
			o.kac_t = 0.16
			o.kac_yon = -o.bak
			o.set_meta("atil", 760.0)
			o.beceri_cd = 0.4
	if o.kac_t > 0.0:
		o.hiz = o.kac_yon * o.get_meta("atil", 760.0)
	else:
		o.hiz = o.hiz.lerp(z._yuru_hizi(o, v, su, o.soguk >= 100.0 and z.bolge != "demirkale"), 1.0 - exp(-(3.2 if su and z.bolge == "ayaz" else 15.0) * dt))
	z.yurut(o, o.hiz * dt, 15.0)
	_tp = o.poz
	_gecmis.append([_girdi_no, _tp])
	while _gecmis.size() > 90:
		_gecmis.pop_front()
	_kay *= exp(-11.0 * dt)
	o.poz = _tp + _kay
	if g.yon != Vector2.ZERO and o.kac_t <= 0.0:
		z._ayak_izi(o, o.hiz.length() * dt)
	_canlandir(o, g.yon != Vector2.ZERO, dt)
	if o.sal < 0.0 and g.saldir:
		o.sal = 0.0
		o.vurdu = false
		o.kombo = (o.kombo + 1) % 3 if o.kombo_t > 0.0 else 0
	if o.sal >= 0.0:
		o.sal += dt / z._atak_suresi(o, v)
		if o.sal >= 1.0:
			o.sal = -1.0
			o.kombo_t = 0.45

## Oda sahibinin onayladığı girdiden sonraki yerimiz tuttu mu? Tutmadıysa fark yumuşakça kapanır.
func _onayla(z, no: int, poz: Vector2, hiz: Vector2) -> void:
	var o = z.ben()
	if _tp == Vector2.INF or o.can <= 0.0:
		_kay = (o.poz - poz).limit_length(200.0) if _tp != Vector2.INF and o.poz.distance_to(poz) < 200.0 else Vector2.ZERO
		_tp = poz
		_gecmis.clear()
		return
	while not _gecmis.is_empty() and Ag._yeni_mi(no, _gecmis[0][0]):
		_gecmis.pop_front()
	if _gecmis.is_empty() or _gecmis[0][0] != no:
		if _tp.distance_to(poz) > 200.0:
			_tp = poz
			_kay = Vector2.ZERO
		return
	var e: Vector2 = poz - _gecmis[0][1]
	sapma = e.length()
	sapma_top += sapma
	sapma_say += 1
	if sapma < 0.6:
		return
	for q in _gecmis:
		q[1] += e
	var once: Vector2 = o.poz
	o.poz = _tp + e
	_tp = o.poz if z._sigar(o.poz, 12.0) else poz
	if sapma > 150.0:
		_kay = Vector2.ZERO
		sicrama += 1
	else:
		_kay = once - _tp
	if sapma > 10.0:
		o.hiz = hiz
	o.poz = _tp + _kay
