class_name Kosu
## Bir bölümlük koşunun defteri: kim ne kadar vurdu, en çok ne kullandı, hangi rekorlar kırıldı.
## zindan.gd'nin çağırdığı bağlantılar burada toplanır; koşulların kuralları zor.gd içindedir.
## Oyuncuya özel sayılar Oyuncu.ist sözlüğünde düz sayı olarak durur.

static func yeni_ist() -> Dictionary:
	return {"hasar": 0.0, "alinan": 0.0, "en_sert": 0.0, "beceri": 0, "ozel": 0, "kacinma": 0}

## Zindan.kur sonunda.
static func kur(z) -> void:
	Zor.kur(z)
	z.ozet = {}

## Zindan sahneye girince: koşulların görüntüsünü kurar, kahramana bir laf ettirir.
static func hazir(z) -> void:
	if not z.kosullar.is_empty():
		var n = load("res://scripts/zor_gorunum.gd").new()
		n.z = z
		z.gor.add_child(n)
		var adlar: Array = z.kosullar.map(func(k): return Zor.KOSULLAR[k].ad)
		var bl: Dictionary = Veri.BOLGELER[z.bolge]
		z.hud.duyuru("%s, zor %d. bölüm" % [bl.ad, z.bolum] if z.zor_mod else "%s, %d. kat" % [bl.sonsuz, z.bolum - int(bl.bolum_sayisi)], "Koşullar: " + ", ".join(adlar), 3.6)
	Bildirim.laf(z.ben().id, "basla", 1.6)

static func adim(z, dt: float) -> void:
	Zor.adim(z, dt)
	laf(z)

static func laf(z) -> void:
	if z.oda and z.oda.tur == "boss" and not z.ozet.has("boss_laf"):
		z.ozet.boss_laf = true
		Bildirim.laf(z.ben().id, "boss", 2.4)
	if z.ben().can > 0.0 and z.ben().can < z.ben().maxcan * 0.25 and not z.ozet.has("can_laf"):
		z.ozet.can_laf = true
		Bildirim.laf(z.ben().id, "can", 0.1)

## Düşman doğunca. Karşılaşılan her canavar günlüğe işlenir.
static func dusman(z, d) -> void:
	gunluk(d)
	Zor.dusman(z, d)

static func gunluk(d) -> void:
	var c: Dictionary = Kayit.veri.canavar
	if not c.has(d.tur):
		c[d.tur] = 0
		if Hikaye.acik():
			Bildirim.yaz("goz", "Günlüğe yeni sayfa", Veri.DUSMANLAR[d.tur].ad)

static func vurus(o, hasar: float) -> void:
	o.ist.hasar += hasar
	o.ist.en_sert = maxf(o.ist.en_sert, hasar)

## true dönerse ganimet verilmez (serap).
static func oldu(z, d) -> bool:
	if not d.ek.has("serap"):
		Kayit.veri.canavar[d.tur] = int(Kayit.veri.canavar.get(d.tur, 0)) + 1
		if z.ag:
			z.ag.esit.olay(["yenildi", d.tur])
	return Zor.oldu(z, d)

static func oda_bitti(z) -> void:
	if z.oda.tur == "boss" and not z.oda_hasar:
		Kayit.olay("temiz_boss")

## Zindan.bitir içinden, kayıt yazılmadan ve derinlik güncellenmeden önce.
static func bitir(z, kazandi: bool) -> void:
	var o = z.ben()
	Kayit.olay("hasar", int(o.ist.hasar))
	Kayit.olay("en_sert", int(o.ist.en_sert), true)
	Kayit.olay("kacinma", int(o.ist.kacinma))
	Kayit.olay("nimet", o.nimet.values().reduce(func(a, b): return a + int(b), 0))
	if kazandi:
		Kayit.olay("bolum")
		Kayit.olay("bolum:" + o.id)
		if o.can > 0.0 and o.can < o.maxcan * 0.1:
			Kayit.olay("son_nefes")
		if z.sure < 150.0:
			Kayit.olay("hizli")
	z.ozet.rekor = Rekor.isle(z, kazandi, roundi(o.ist.hasar)) if z.ag == null else []  # rekorlar tek kişilik oyunundur
	z.ozet.kazandi = kazandi

# ---------- bölüm sonu özeti ----------
static func en_cok(o) -> String:
	var v: Dictionary = Veri.KAHRAMANLAR[o.id]
	var b := int(o.ist.beceri)
	var q := int(o.ist.ozel)
	if b + q == 0:
		return "Yalnız silahın"
	return "%s, %d kez" % ([v.beceri, b] if b >= q else [v.ozel, q])

static func ozet(z) -> Control:
	var o = z.ben()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 8)
	for q in [["yumruk", "Verdiğin hasar", _bin(o.ist.hasar)], ["kilic", "En sert vuruş", _bin(o.ist.en_sert)], ["kalkan", "Aldığın hasar", _bin(o.ist.alinan)], ["ruzgar", "Kaçınma", str(int(o.ist.kacinma))]]:
		g.add_child(_kutu(q[0], q[1], q[2]))
	v.add_child(g)
	v.add_child(Arayuz.etiket("En çok kullandığın: " + en_cok(o), 16, Color("cfd4f2")))
	var r := GridContainer.new()
	r.columns = 3
	r.add_theme_constant_override("h_separation", 26)
	r.add_theme_constant_override("v_separation", 2)
	for q in z.ozet.get("rekor", []):
		r.add_child(Arayuz.etiket(q.ad, 16, Color("aab0dc")))
		r.add_child(Arayuz.etiket(q.simdi, 17, Color("ffe9a8") if q.yeni else Color.WHITE))
		var yazi: String = "rekorun %s" % q.once if q.once != "" else ""
		if q.yeni:
			yazi = "ilk kaydın" if q.once == "" else "yeni rekor, önceki %s" % q.once
		r.add_child(Arayuz.etiket(yazi, 15, Color("7de08a") if q.yeni and q.once != "" else Color("aab0dc")))
	v.add_child(r)
	return v

static func _bin(x: float) -> String:
	var n := roundi(x)
	return str(n) if n < 10000 else "%s bin" % (str(snappedf(n / 1000.0, 0.1)).replace(".", ","))

static func _kutu(ikon: String, ad: String, deger: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(128, 58)
	c.draw.connect(func():
		c.draw_style_box(Arayuz.kutu_d(Color("1a1e42"), 10, Color("5a62a8"), 2, 0), Rect2(Vector2.ZERO, c.size))
		Ikon.ciz(c, ikon, Vector2(20, 21), 11)
		Cizim.yazi(c, Vector2(37, 28), deger, 18, Color.WHITE, false, 4)
		Cizim.yazi(c, Vector2(c.size.x / 2, 49), ad, 13, Color("aab0dc"), true, 0))
	return c
