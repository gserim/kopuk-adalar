class_name Ortak
## Birlikte oynamanın kuralları: kim adına çalışıldığı (kayıt, kese, pencere), ortak ödüller, düşme ve kaldırma,
## hedef seçimi, kalabalığa göre zorluk, kısa sözler. Tek kişilik oyunda (z.ag == null) hepsi hiçbir şey yapmadan döner.
## Görüntüsü ortak_gorunum.gd, göstergeleri ve pencereleri hud_ortak.gd içinde.

# ================= DENGE =================
## Kişi sayısına göre: canavar canı, boss canı, dalgadaki canavar sayısı, canavar hasarı, kişi başına altın ve tecrübe.
## Herkes bütün altını ve tecrübeyi aldığı için "odul" düşer; yoksa kalabalık oynamak kesenin en kısa yolu olurdu.
const OLCEK := {
	1: {"can": 1.0, "boss": 1.0, "sayi": 1.0, "hasar": 1.0, "odul": 1.0},
	2: {"can": 1.5, "boss": 2.1, "sayi": 1.4, "hasar": 1.3, "odul": 0.74},
	3: {"can": 1.9, "boss": 3.3, "sayi": 1.7, "hasar": 1.5, "odul": 0.6},
	4: {"can": 2.3, "boss": 4.6, "sayi": 1.95, "hasar": 1.65, "odul": 0.52},
}
const KALDIR_SURE := [2.5, 3.5, 5.0]  # her düşüşte kaldırmak uzar
const KOZ_SURE := [35.0, 25.0, 16.0]  # yerde kalan köz söndükten sonra ancak dövüş bitince kaldırılır
const KALKAN_CAN := [0.45, 0.35, 0.25]  # kalkarken canı
const KALDIR_UZAK := 78.0
const NEFES_YARDIM := 0.4  # Şifa Nefesi yakındaki düşeni bu kadar kaldırır
const SUSAM_OZEL := 0.5
const SIMIT_YARDIM := 0.25
const TAKSIM_YARDIM := 0.14  # saniyede
const SECIM_SURE := 20.0  # seçmeyene bu sürede kendiliğinden bir güç verilir
const SECIM_KORUMA := 9.0  # seçerken en çok bu kadar korunur
const CIKIS_SURE := 9.0  # biri ışığa girince ötekilerin gelmesi için süre
const SOZ_SURE := 3.2
const SOZLER := ["Buradan gidelim!", "Arkanı kollarım", "Bir soluk alalım", "Çabuk, çorba soğuyor!"]  # yukarı, sağ, aşağı, sol

# ---------- kim adına ----------
static var kim = null  # şu an adına çalışılan oyuncu; null: herkes
static var _yigin: Array = []
static var _gercek := {}  # oda sahibinin kendi kaydı, altını ve elması; yığın doluyken burada bekler

static func asil(z):
	return z.oyuncular[z.ag.sira]

## Bundan sonraki kayıt, kese ve pencere işleri o oyuncu içindir. don() ile geri alınır; iç içe çağrılabilir.
static func gec(z, o) -> void:
	if z.ag == null or z.ag.kip != Ag.SUNUCU:
		return
	_birak(z)
	_yigin.append(kim)
	kim = o
	_yukle(z)

static func don(z) -> void:
	if z.ag == null or _yigin.is_empty():
		return
	_birak(z)
	kim = _yigin.pop_back()
	_yukle(z)
	if _yigin.is_empty():
		_gercek = {}

## Geçerli oyuncunun kesesini yerine yazar, kazandıklarını bilgisayarına haber verir.
static func _birak(z) -> void:
	if kim == null or kim == asil(z):
		_gercek = {"veri": Kayit.veri, "yazma": Kayit.yazma, "altin": z.altin, "elmas": z.elmas, "xp": z.xp_toplam}
		return
	var v: Dictionary = Kayit.veri
	kim.kese = z.altin
	if int(v.elmas) != 0:
		z.ag.kisiye(kim, ["elmas", int(v.elmas)])
		v.elmas = 0
	for s in v.canta:
		if not s.has("_haber"):  # penceresi açılan silah zaten bildirildi
			s["_haber"] = true
			z.ag.kisiye(kim, ["canta", s])

static func _yukle(z) -> void:
	if kim == null or kim == asil(z):
		Kayit.veri = _gercek.veri
		Kayit.yazma = _gercek.yazma
		z.altin = _gercek.altin
		z.elmas = _gercek.elmas
		z.xp_toplam = _gercek.xp
		z.yerel = z.ag.sira
		return
	z.yerel = z.oyuncular.find(kim)
	Kayit.veri = z.ag.kisiler[0].golgeler[z.yerel]
	Kayit.yazma = false  # gölge kayıt asla dosyaya yazılmaz
	z.altin = kim.kese

## Yarım kalan gec() varsa (betik hatası gibi) gerçek kaydı geri koyar; her adımda çağrılır.
static func sifirla(z) -> void:
	if _gercek.is_empty():
		return
	Kayit.veri = _gercek.veri
	Kayit.yazma = _gercek.yazma
	if z != null and is_instance_valid(z):
		z.altin = _gercek.altin
		z.elmas = _gercek.elmas
		z.xp_toplam = _gercek.xp
		z.yerel = z.ag.sira
	_yigin.clear()
	_gercek = {}
	kim = null
	push_warning("Ortak: kapanmamış oyuncu bağlamı geri alındı")

## Zindan kurulurken bütün oyuncuları ekler; her birini kendi bilgisinden.
static func oyunculari_kur(z) -> void:
	var gercek: Dictionary = Kayit.veri
	var golgeler: Array = z.ag.get_meta("profiller").map(func(p): return AgProfil.golge(p))
	for i in golgeler.size():
		Kayit.veri = golgeler[i]
		z._oyuncu_ekle(Kayit.veri.secili)
		var o = z.oyuncular[-1]
		o.ad = z.ag.get_meta("profiller")[i].ad
		o.poz += [Vector2.ZERO, Vector2(46, 0), Vector2(-46, 0), Vector2(0, 46)][i % 4]
	Kayit.veri = gercek
	if z.ag.kip == Ag.SUNUCU:
		z.ag.kisiler[0].golgeler = golgeler
	z.yerel = z.ag.sira
	z.ortak = {"cikis": 0.0}

# ---------- ortak kazanç ----------
## Ödülü paylaşacaklar: tek kişilikte yalnız bulan, birlikte oyunda herkes.
static func paylasan(z, o) -> Array:
	return [o] if z.ag == null else z.oyuncular.filter(func(q): return not q.ayrildi)

static func altin_paylas(z, e: Dictionary) -> void:
	for q in paylasan(z, null):
		gec(z, q)
		z.altin += roundi(e.deger * float(OLCEK[kisi(z)].odul) * (1.0 + 0.35 * z.nim(q, "altin")) * Odalar.altin_carpani(z) + z.rng.randf() - 0.5)  # küsurat şansa kalır, küçük paralar da doğru bölünür
		don(z)

static func xp_haber(z, o, xp: int) -> void:
	z.ag.kisiye(o, ["xp", xp])

static func boss_bitti(z) -> void:
	for o in z.oyuncular:
		z.ag.kisiye(o, ["boss_odulu"])
		if o.can <= 0.0 and not o.ayrildi:  # sandığı ve ışığı kimse kaçırmasın
			kalk(z, o, null)

## Bu bölüm bu bilgisayarda açıksa ilerleme yazılır. Arkadaşının ileri bölümüne konuk gelen yalnızca kazancını alır.
static func ilerler(z) -> bool:
	if z.ag == null or z.ag.kip == Ag.SUNUCU:
		return true
	if z.zor_mod:
		return Zor.acik() and z.bolum <= Zor.acilan(z.bolge)
	return Kayit.bolge_acik(z.bolge) and z.bolum <= int(Kayit.veri.acilan.get(z.bolge, 1))

static func tezgah(o, t: Dictionary) -> Dictionary:
	if not o.tezgah.has(t.oda):
		o.tezgah[t.oda] = {"oda": t.oda, "poz": t.poz, "mallar": []}
	return o.tezgah[t.oda]

# ---------- kalabalığa göre zorluk ----------
static func kisi(z) -> int:
	return clampi(z.oyuncular.filter(func(o): return not o.ayrildi).size(), 1, 4)

static func sayi(z, n: int) -> int:
	return n if z.ag == null else roundi(n * OLCEK[kisi(z)].sayi)

static func hasar_carpani(z) -> float:
	return 1.0 if z.ag == null else OLCEK[kisi(z)].hasar

static func odul(z, n: int) -> int:
	return n if z.ag == null else maxi(1, roundi(n * OLCEK[kisi(z)].odul))

static func can_carpani(z, boss: bool) -> float:
	return 1.0 if z.ag == null else OLCEK[kisi(z)]["boss" if boss else "can"]

## Canavarın hedefi: yakındaki, ama kalabalık tek kişiye yığılmaz ve saldırı sırasında hedef değişmez.
static func hedef(z, d):
	var simdi: int = d.ek.get("kim", -1)
	var o = z.oyuncular[simdi] if simdi >= 0 and simdi < z.oyuncular.size() else null
	var kalan: float = d.ek.get("kim_t", 0.0) - 0.0167
	d.ek.kim_t = kalan
	if o != null and o.can > 0.0 and (kalan > 0.0 or d.durum != "yuru"):
		return o
	var en = null
	var puan := INF
	for q in z.oyuncular:
		if q.can <= 0.0:
			continue
		var p: float = q.poz.distance_to(d.poz)
		p += 55.0 * z.dusmanlar.reduce(func(n, e): return n + int(e != d and e.ek.get("kim", -1) == z.oyuncular.find(q)), 0) / maxf(1.0, z.dusmanlar.size() / float(kisi(z)))
		if q.id == "bakrac":  # koruyucu üstüne çeker
			p *= 0.72 if q.kalkan_t <= 0.0 else 0.4
		if q == o:
			p *= 0.85
		if p < puan:
			puan = p
			en = q
	if en != null:
		d.ek.kim = z.oyuncular.find(en)
		d.ek.kim_t = z.rng.randf_range(1.2, 2.6)
	return en

## Dövüş başlayınca kapının dışında kalan (düşmüş olanlar da) girenin yanına gelir.
static func topla(z, r) -> void:
	var on = null
	for o in z.oyuncular:
		if o.can > 0.0 and r.rect.grow(-1).has_point(z.hucre(o.poz)):
			on = o
			break
	if on == null:
		return
	for o in z.oyuncular:
		if o != on and not o.ayrildi and not r.rect.grow(-1).has_point(z.hucre(o.poz)):
			z._parca(o.poz, 12, Color("ffe9a8"), 160, 6, -120)
			o.poz = _yanina(z, on.poz, r)
			z._parca(o.poz, 12, Color("ffe9a8"), 160, 6, -120)
	for h in z.hayvanlar:
		h.poz = h.sahip.poz
	for o in z.oyuncular:
		if o == asil(z):
			z.hud.oda_kapat()
		else:
			z.ag.kisiye(o, ["pencere_kapat"])

static func _yanina(z, p: Vector2, r) -> Vector2:
	for i in range(1, 40):
		var q := p + Vector2.from_angle(i * 2.4) * (30.0 + i * 3.0)
		if z._sigar(q, 15.0) and r.rect.grow(-1).has_point(z.hucre(q)) and not z.oyuncular.any(func(o): return o.poz.distance_to(q) < 26.0):
			return q
	return p

# ---------- düşme ve kaldırma ----------
static func _sirada(l: Array, n: int) -> float:
	return l[clampi(n - 1, 0, l.size() - 1)]

static func kaldirma_suresi(o) -> float:
	return _sirada(KALDIR_SURE, o.dusme)

static func koz_suresi(o) -> float:
	return _sirada(KOZ_SURE, o.dusme)

static func dustu(z, o) -> void:
	o.dusme += 1
	o.dus_t = koz_suresi(o)
	o.kaldir = 0.0
	o.sal = -1.0
	o.kac_t = 0.0
	o.kalkan_t = 0.0
	o.gizli = 0.0
	o.kesilen = null
	o.hiz = Vector2.ZERO
	if z.oyuncular.any(func(q): return q.can > 0.0):
		z.Ses_cal("yenilgi", -8)
		for q in z.oyuncular:
			z.hud.duyuru_kime(q, "Düştün!" if q == o else "%s düştü!" % o.ad, "Arkadaşın yanına gelip seni kaldırabilir" if q == o else "Yanına git ve kaldır", 2.4)

static func kalk(z, o, yardim) -> void:
	o.can = o.maxcan * _sirada(KALKAN_CAN, o.dusme)
	o.korunma = 2.2
	o.soguk = minf(o.soguk, 40.0)
	o.kaldir = 0.0
	o.dus_t = 0.0
	z.Ses_cal("sifa", 4)
	z._parca(o.poz + Vector2(0, -10), 26, Color("ffb04a"), 230, 7, -160)
	z.etkiler.append({"tur": "dalga", "poz": o.poz, "r": 120.0, "t": 0.0, "sure": 0.45, "renk": Color("ffcf7a")})
	z.hud.duyuru_kime(o, "Ayaktasın!", "%s seni kaldırdı" % yardim.ad if yardim else "", 1.4)

static func _yardim(z, o, n: float) -> void:
	if o.can > 0.0 or o.ayrildi:
		return
	o.kaldir += n
	o.dus_t = minf(koz_suresi(o), o.dus_t + 8.0)
	z._parca(o.poz + Vector2(0, -14), 10, Color("8df0c0"), 120, 6, -140)

## Destekçiler düşene uzaktan yetişir: Şifa Nefesi kaldırmayı hızlandırır, Fırından Taze közü tazeler.
static func beceri(z, o) -> void:
	if o.id == "nefes":
		for q in z.oyuncular:
			if q.can <= 0.0 and q.poz.distance_to(o.poz) < 230.0:
				_yardim(z, q, NEFES_YARDIM)

static func ozel(z, o) -> void:
	if o.id == "susam":
		for q in z.oyuncular:
			if q.can <= 0.0 and q.poz.distance_to(o.poz) < 500.0:
				_yardim(z, q, SUSAM_OZEL)

## Oda sahibinde her adımın sonunda.
static func adim(z, dt: float) -> void:
	for o in z.oyuncular:
		o.soz_t = maxf(0.0, o.soz_t - dt)
		if o.soz_t <= 0.0:
			o.soz = -1
		_secim(z, o, dt)
		if o.can <= 0.0 and not o.ayrildi and not z.bitti:
			_dusen(z, o, dt)
	if z.bitti:
		return
	if z.oyuncular.all(func(o): return o.can <= 0.0):
		z.bitir(false)
	elif z.ortak.cikis > 0.0:
		z.ortak.cikis -= dt
		var gelen: Array = z.oyuncular.filter(func(o): return o.can > 0.0)
		if z.ortak.cikis <= 0.0 or gelen.all(func(o): return o.poz.distance_to(z.portal) < 130.0):
			z.ortak.cikis = -1.0
			z.bitir(true)

static func _dusen(z, o, dt: float) -> void:
	var taksim := false
	for e in z.etkiler:
		if e.tur == "taksim" and e.poz.distance_to(o.poz) < e.r:
			taksim = true
	for i in range(z.yerdekiler.size() - 1, -1, -1):  # yanına düşen simidi yer
		var e: Dictionary = z.yerdekiler[i]
		if e.tur == "simit" and e.t > 0.45 and e.poz.distance_to(o.poz) < 150.0:
			e.poz = e.poz.move_toward(o.poz, dt * 420.0)
			if e.poz.distance_to(o.poz) < 24.0:
				z.yerdekiler.remove_at(i)
				z.Ses_cal("sifa", -6)
				_yardim(z, o, SIMIT_YARDIM)
	var kalkar: bool = o.dus_t > 0.0 or z.oda == null
	if taksim:
		o.kaldir += TAKSIM_YARDIM * dt
	elif z.oda != null:
		o.dus_t = maxf(0.0, o.dus_t - dt)
	var tutan = null
	for q in z.oyuncular:
		if q.can > 0.0 and q.girdi.get("tut", false) and q.poz.distance_to(o.poz) < KALDIR_UZAK:
			tutan = q
			if q.parla > 0.85:  # kaldırırken darbe yedi
				if o.kaldir > 0.15:
					z.yazilar.append({"p": o.poz, "y": 1.2, "m": "Bölündü", "t": 0.0, "c": Color("ff9a8a"), "b": 20})
				o.kaldir = 0.0
				tutan = null
				break
	if tutan != null and kalkar:
		o.kaldir += dt / kaldirma_suresi(o)
		if z.rng.randf() < 0.25:
			z._parca(o.poz + Vector2(z.rng.randf_range(-16, 16), -6), 1, Color("ffb04a"), 30, 5, -160)
	elif not taksim:
		o.kaldir = maxf(0.0, o.kaldir - dt * 0.1)
	if o.kaldir >= 1.0:
		if kalkar or taksim:
			kalk(z, o, tutan)
		else:
			o.kaldir = 0.9

## Güç seçen oyun durmadan seçer: kısa süre korunur, çok beklerse güç kendiliğinden gelir.
static func _secim(z, o, dt: float) -> void:
	if o.secimler.is_empty() or z.bitti:
		return
	o.secim_t -= dt
	if o.secim_t > SECIM_SURE - SECIM_KORUMA and o.can > 0.0:
		o.korunma = maxf(o.korunma, 0.1)
	if o.secim_t <= 0.0 or o.ayrildi:
		var l: Array = o.secimler.pop_front()
		o.secim_t = SECIM_SURE
		gec(z, o)
		z.nimet_al(l[z.rng.randi() % l.size()])
		don(z)
		if o == asil(z):
			z.hud.nimet_kapat()
		else:
			z.ag.kisiye(o, ["nimet_bitti"])

## Işığa giren çıkışı başlatır; herkes gelince ya da süre dolunca bölüm biter.
static func cikis_hazir(z) -> bool:
	if z.ortak.cikis < 0.0:
		return true
	if z.ortak.cikis == 0.0:
		if z.oyuncular.filter(func(o): return o.can > 0.0).size() <= 1:
			return true
		z.ortak.cikis = CIKIS_SURE
		z.Ses_cal("nimet", 0)
	return false

static func ayrildi(z, sira: int) -> void:
	if sira < 0 or sira >= z.oyuncular.size() or z.oyuncular[sira].ayrildi:
		return
	var o = z.oyuncular[sira]
	o.ayrildi = true
	o.can = 0.0
	o.secimler.clear()
	o.girdi.merge({"yon": Vector2.ZERO, "saldir": false, "beceri": false, "ozel": false, "kac": false, "tut": false}, true)
	for ad in ["hayvanlar", "kuleler", "tuzaklar"]:
		var l = z.get(ad)
		for i in range(l.size() - 1, -1, -1):
			if l[i].sahip == o:
				l.remove_at(i)
	for i in range(z.etkiler.size() - 1, -1, -1):  # üstünde dönen etkileri de gider
		if z.etkiler[i].get("sahip") == o and (z.etkiler[i].tur in AgEsit.IZLEYEN or z.etkiler[i].has("izle")):
			z.etkiler.remove_at(i)
	z._parca(o.poz, 24, Color("cfd4f2"), 200, 7, -100)
	if not z.bitti:
		z.hud.duyuru("%s ayrıldı" % o.ad, "Canavarlar sayınıza göre azalır", 2.2)
		z.ag.esit.olay(["duyuru", "%s ayrıldı" % o.ad, "Canavarlar sayınıza göre azalır", 2.2])

# ---------- girdi, söz, kamera ----------
## Birlikte oyuna özel tuşların tek yeri.
static func tuslar(z, g: Dictionary) -> void:
	g.tut = Girdi.basili("etkiles") and not Odak.pencere_acik()
	z.hud.soz_tusu(Girdi.basili("soz"), g.nisan)

## Pencere açıkken kahraman durur; oyun sürer.
static func girdi_son(z, o, dt: float) -> void:
	if o != z.ben():
		return
	z.hud.pencere_t = 0.3 if z.durdu else maxf(0.0, z.hud.pencere_t - dt)
	if z.durdu:
		o.girdi.merge({"yon": Vector2.ZERO, "saldir": false, "beceri": false, "ozel": false, "kac": false, "etkiles": false, "tut": false, "iksir": 0}, true)
	elif z.hud.pencere_t > 0.0:  # seçim tuşu iksir içirmesin, tıklama vurdurmasın
		o.girdi.merge({"saldir": false, "etkiles": false, "iksir": 0}, true)

static func soyle(z, o, no: int, yer: Vector2) -> void:
	if no < 0 or no >= SOZLER.size() or o.soz_t > SOZ_SURE - 0.8:
		return
	o.soz = no
	o.soz_t = SOZ_SURE
	z.Ses_cal("uzerine", 2)
	if no == 0 and yer.is_finite() and yer.distance_to(o.poz) < 1200.0:  # gösterdiği yer
		z.etkiler.append({"tur": "dalga", "poz": yer, "r": 90.0, "t": 0.0, "sure": 0.8, "renk": Veri.KAHRAMANLAR[o.id].renk})

## Düşenin kamerası ayaktaki en yakın arkadaşı izler.
static func izlenen(z):
	var o = z.ben()
	if o.can > 0.0 or z.bitti:
		return o
	var en = null
	for q in z.oyuncular:
		if q.can > 0.0 and (en == null or q.poz.distance_to(o.poz) < en.poz.distance_to(o.poz)):
			en = q
	return en if en != null else o
