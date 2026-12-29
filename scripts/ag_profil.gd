class_name AgProfil
## Odaya giren oyuncunun kahraman bilgisi: kendi kaydından hazırlanır, oda sahibinde sınırlardan geçirilir.
## Oda sahibi her arkadaş için "gölge kayıt" tutar; zindan kodu o oyuncu adına çalışırken Kayit.veri yerine o konur (Ortak.gec).

const AD_BOY := 14
const SEVIYE := 99
const ZOR_SINIR := 60  # silah gücü sınırı: bu zorlukta çıkabilecek en güçlü silah

static func ad_temizle(v: Variant) -> String:
	if not v is String:
		return "Yolcu"
	var s := ""
	for c in (v as String).left(60):
		var k := c.unicode_at(0)
		if k >= 32 and k != 127 and not (k >= 0x80 and k < 0xA0) and not (k >= 0x200B and k <= 0x202E) and not (k >= 0x2060 and k <= 0x206F) and k != 0xFEFF:
			s += c
	s = s.strip_edges().left(AD_BOY)
	return s if s != "" else "Yolcu"

static func benim() -> Dictionary:
	var v: Dictionary = Kayit.veri
	var id: String = v.secili
	return {"ad": ad_temizle(v.coop.ad), "kahraman": id, "seviye": int(Kayit.kahraman(id).seviye), "xp": int(Kayit.kahraman(id).xp), "silah": Kayit.silahi(id).duplicate(true),
		"yet": v.yetenek.get(id, {}).duplicate(), "kemer": Gelisim.kemer_hazirla(), "hayvan": v.hayvan, "hsev": Gelisim.hayvan_seviyesi(v.hayvan) if v.hayvan != "" else 1, "kostum": Kostum.secili(id)}

static func _sayi(v: Variant, enk: float, enb: float, yoksa: float) -> float:
	return clampf(float(v), enk, enb) if (v is int or v is float) and is_finite(float(v)) else yoksa

static func silah(v: Variant, tip: String) -> Dictionary:
	if not v is Dictionary or v.get("tip") != tip:
		return Veri.baslangic_silahi(tip)
	var n := int(_sayi(v.get("nadirlik"), 0, 3, 0))
	var arti := int(_sayi(v.get("arti"), 0, Gelisim.ARTI_EN_COK, 0))
	var en: float = Veri.NADIRLIK[n].guc * 1.12 * (1.0 + 0.12 * (ZOR_SINIR - 1))
	var s := {"id": int(_sayi(v.get("id"), 0, 1e9, 0)), "tip": tip, "ad": ad_silah(v.get("ad"), tip), "bicim": int(_sayi(v.get("bicim"), 0, 2, 0)), "nadirlik": n,
		"guc": _sayi(v.get("guc"), 0.1, en * (1.0 + Gelisim.ARTI_GUC * arti), 1.0), "ozellikler": []}
	if v.get("ozellikler") is Array:
		for q in v.ozellikler:
			if q is String and Veri.OZELLIKLER.has(q) and not s.ozellikler.has(q) and s.ozellikler.size() < [0, 1, 1, 2][n]:
				s.ozellikler.append(q)
	if arti > 0:
		s.arti = arti
		s.ham = _sayi(v.get("ham"), 0.1, en, s.guc)
	if n == 3 and v.get("efsane") is String and Gelisim.EFSANELER.has(v.efsane) and Gelisim.EFSANELER[v.efsane].tip == tip:
		s.efsane = v.efsane
	return s

static func ad_silah(v: Variant, tip: String) -> String:
	return (v as String).left(40) if v is String and v != "" else Veri.SILAH_ADLARI[tip][0]

## Gelen bilgiyi sınırlar; tanınmayan alanlar düşer. Kahraman bile geçersizse boş döner.
static func temizle(p: Variant) -> Dictionary:
	if not p is Dictionary or not p.get("kahraman") is String or not Veri.KAHRAMANLAR.has(p.kahraman):
		return {}
	var id: String = p.kahraman
	var s := {"ad": ad_temizle(p.get("ad")), "kahraman": id, "seviye": int(_sayi(p.get("seviye"), 1, SEVIYE, 1)), "yet": {}, "kemer": [], "hayvan": "", "hsev": 1, "kostum": ""}
	s.xp = int(_sayi(p.get("xp"), 0, Veri.gereken_xp(s.seviye) - 1, 0))
	s.silah = silah(p.get("silah"), Veri.KAHRAMANLAR[id].silah_tipi)
	if p.get("yet") is Dictionary:
		for d in Gelisim.dugumler(id):
			var n := int(_sayi(p.yet.get(d.id), 0, int(d.en), 0))
			if n > 0:
				s.yet[d.id] = n
		if Gelisim.harcanan(id, s.yet) > s.seviye - 1:
			s.yet = {}
	for i in Gelisim.KEMER_GOZ:
		var k: Variant = p.kemer[i] if p.get("kemer") is Array and i < p.kemer.size() else null
		var var_: bool = k is Dictionary and k.get("id") is String and Gelisim.IKSIRLER.has(k.id) and not s.kemer.any(func(q): return q.id == k.id)
		s.kemer.append({"id": k.id if var_ else "", "adet": int(_sayi(k.get("adet"), 0, Gelisim.KEMER_ADET, 0)) if var_ else 0})
	if p.get("hayvan") is String and Veri.HAYVANLAR.has(p.hayvan):
		s.hayvan = p.hayvan
		s.hsev = int(_sayi(p.get("hsev"), 1, Gelisim.HAYVAN_EN_COK, 1))
	if p.get("kostum") is String and Kostum.LISTE.has(p.kostum) and Kostum.LISTE[p.kostum].kim == id:
		s.kostum = p.kostum
	return s

## Temizlenmiş bilgiden, zindanın okuyacağı bütün alanları olan geçici bir kayıt kurar.
static func golge(p: Dictionary) -> Dictionary:
	var v: Dictionary = Kayit._bos()
	var id: String = p.kahraman
	v.secili = id
	v.acik = [id]
	v.elmas = 0
	v.sayac = maxi(1, int(p.silah.id))
	v.kahramanlar[id] = {"seviye": p.seviye, "xp": p.xp, "silah": 0}
	if int(p.silah.id) > 0:
		p.silah["_haber"] = true  # zaten onun (Ortak._birak)
		v.canta = [p.silah]
		v.kahramanlar[id].silah = int(p.silah.id)
	v.yetenek[id] = p.yet.duplicate()
	v.hayvan = p.hayvan
	v.hayvan_sev[p.hayvan] = p.hsev
	v.kemer = p.kemer.map(func(q): return q.id)
	for q in p.kemer:
		if q.id != "":
			v.iksirler[q.id] = q.adet
	if p.kostum != "":
		v.kostumler = [p.kostum]
		v.kostum[id] = p.kostum
	return v
