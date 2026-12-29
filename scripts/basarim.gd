class_name Basarim
## Başarımlar: bir kez kazanılan küçük hedefler. Kayit.olay ile gelen olayları sayar; "durum" adlı olaylar ise
## sayılmaz, kayıttan okunur (açık kahraman sayısı gibi), böylece eski kayıtlarda da hakkıyla açılır.
## Ödülü oyuncu Günlük ekranından kendisi alır; süresi yoktur.

const LISTE := {
	# dövüş
	"ilk": {"ad": "İlk Adım", "acik": "İlk bölümünü bitir", "ikon": "adim", "olay": "bolum", "hedef": 1, "altin": 60},
	"yen1": {"ad": "Süpürge", "acik": "100 canavar yen", "ikon": "kilic", "olay": "yen", "hedef": 100, "altin": 80},
	"yen2": {"ad": "Kapı Önü Temiz", "acik": "750 canavar yen", "ikon": "kilic", "olay": "yen", "hedef": 750, "altin": 250},
	"yen3": {"ad": "Adaların Derdi", "acik": "2500 canavar yen", "ikon": "kilic", "olay": "yen", "hedef": 2500, "elmas": 10},
	"azgin1": {"ad": "Sakin Ol Bakalım", "acik": "10 azgın canavar yen", "ikon": "alev", "olay": "azgin", "hedef": 10, "elmas": 4},
	"azgin2": {"ad": "Azgın Terbiyecisi", "acik": "60 azgın canavar yen", "ikon": "alev", "olay": "azgin", "hedef": 60, "kostum": "zuhre_gunes"},
	"boss1": {"ad": "Boy Ölçüsü", "acik": "5 boss yen", "ikon": "kupa", "olay": "boss", "hedef": 5, "elmas": 5},
	"boss2": {"ad": "Büyük Lokma", "acik": "25 boss yen", "ikon": "kupa", "olay": "boss", "hedef": 25, "kostum": "fitil_bando"},
	"seri1": {"ad": "Ritim Tuttu", "acik": "50 vuruşluk seri yap", "ikon": "nota", "olay": "seri", "hedef": 50, "altin": 120},
	"seri2": {"ad": "Davul Zurna", "acik": "150 vuruşluk seri yap", "ikon": "nota", "olay": "seri", "hedef": 150, "elmas": 6},
	"temiz1": {"ad": "Toz Kondurmam", "acik": "5 odayı hasar almadan bitir", "ikon": "kalkan", "olay": "temiz", "hedef": 5, "altin": 150},
	"temiz2": {"ad": "Pırıl Pırıl", "acik": "30 odayı hasar almadan bitir", "ikon": "kalkan", "olay": "temiz", "hedef": 30, "kostum": "yelda_cicek"},
	"temiz_boss": {"ad": "Saçım Bile Bozulmadı", "acik": "Bir boss'u hiç hasar almadan yen", "ikon": "kalkan", "olay": "temiz_boss", "hedef": 1, "elmas": 6},
	"ozel": {"ad": "Öfke Kontrolü", "acik": "Özel gücünü 100 kez kullan", "ikon": "gunes", "olay": "ozel", "hedef": 100, "altin": 150},
	"kacinma": {"ad": "Orada Değildim", "acik": "250 kez kaçın", "ikon": "ruzgar", "olay": "kacinma", "hedef": 250, "altin": 150},
	"sert": {"ad": "Örs Gibi", "acik": "Tek vuruşta 1000 hasar ver", "ikon": "ors", "olay": "en_sert", "hedef": 1000, "elmas": 4},
	"hasar": {"ad": "Yorulan Kollar", "acik": "Toplam 500.000 hasar ver", "ikon": "yumruk", "olay": "hasar", "hedef": 500000, "elmas": 6},
	"nefes": {"ad": "Ucu Ucuna", "acik": "Bir bölümü canın yüzde onun altındayken bitir", "ikon": "kalp", "olay": "son_nefes", "hedef": 1, "elmas": 5},
	"hizli": {"ad": "Rüzgârın Önünde", "acik": "Bir bölümü iki buçuk dakikadan kısa sürede bitir", "ikon": "simsek", "olay": "hizli", "hedef": 1, "elmas": 4},
	# keşif
	"ayaz": {"ad": "Ayaz Çözüldü", "acik": "Ayaz'ın üçüncü bölümünü bitir", "ikon": "kar", "olay": "durum_ayaz", "hedef": 3, "altin": 120},
	"egrelti": {"ad": "Yosun Bağlamaz", "acik": "Eğrelti'nin üçüncü bölümünü bitir", "ikon": "damla", "olay": "durum_egrelti", "hedef": 3, "altin": 180},
	"kizil": {"ad": "Kumdan Kale Değil", "acik": "Kızıltoprak'ın üçüncü bölümünü bitir", "ikon": "gunes", "olay": "durum_kizil", "hedef": 3, "altin": 240},
	"demirkale": {"ad": "Kale Düştü", "acik": "Demirkale'nin üçüncü bölümünü bitir", "ikon": "kalkan", "olay": "durum_demirkale", "hedef": 3, "elmas": 8},
	"sandik1": {"ad": "Kapak Kaldıran", "acik": "10 sandık aç", "ikon": "kilit", "olay": "sandik", "hedef": 10, "altin": 120},
	"sandik2": {"ad": "Gıcırdayan Menteşe", "acik": "50 sandık aç", "ikon": "kilit", "olay": "sandik", "hedef": 50, "elmas": 6},
	"kaynak": {"ad": "Kimse Üşümesin", "acik": "60 mangal, çiçek, testi ya da çan çalıştır", "ikon": "alev", "olay": "mangal", "hedef": 60, "altin": 150},
	"altin": {"ad": "Kese Ağırlaştı", "acik": "Zindanlarda 5000 altın topla", "ikon": "para", "olay": "altin", "hedef": 5000, "elmas": 5},
	"nimet": {"ad": "Köz Koleksiyoncusu", "acik": "60 köz gücü seç", "ikon": "gunes", "olay": "nimet", "hedef": 60, "altin": 180},
	"bestiyer1": {"ad": "Meraklı", "acik": "8 ayrı canavarla tanış", "ikon": "goz", "olay": "durum_canavar", "hedef": 8, "altin": 100},
	"bestiyer2": {"ad": "Hepsinin Adını Bilir", "acik": "Günlükteki bütün canavarlarla tanış", "ikon": "goz", "olay": "durum_canavar", "hedef": -1, "kostum": "nefes_kirlangic"},
	"tuccar": {"ad": "Pazarlık Payı", "acik": "Gezgin tüccar Fokur'la 5 kez karşılaş", "ikon": "para", "olay": "tuccar", "hedef": 5, "altin": 150},
	"lanet": {"ad": "Uyarmıştım", "acik": "5 lanetli sandık aç", "ikon": "kilit", "olay": "lanet", "hedef": 5, "elmas": 5},
	"tuzak": {"ad": "Bastığın Yere Bak", "acik": "5 tuzaklı geçidi tamamla", "ikon": "adim", "olay": "tuzak", "hedef": 5, "altin": 180},
	"savunma": {"ad": "Emanete Sahip Çık", "acik": "5 dalga savunmasını kazan", "ikon": "kalkan", "olay": "savunma", "hedef": 5, "elmas": 5},
	"gizli": {"ad": "Duvarın Arkası", "acik": "5 gizli oda bul", "ikon": "goz", "olay": "gizli", "hedef": 5, "altin": 180},
	"araboss": {"ad": "Önce Şununla Başla", "acik": "8 ara boss yen", "ikon": "kupa", "olay": "araboss", "hedef": 8, "elmas": 6},
	# ekip
	"ekip1": {"ad": "Çay Koyun", "acik": "Ekipte 4 kahraman olsun", "ikon": "pati", "olay": "durum_ekip", "hedef": 4, "altin": 120},
	"ekip2": {"ad": "Tam Kadro", "acik": "Bütün kahramanları ekibe al", "ikon": "pati", "olay": "durum_ekip", "hedef": 10, "elmas": 12},
	"takim1": {"ad": "Sırayla", "acik": "5 ayrı kahramanla bölüm bitir", "ikon": "adim", "olay": "durum_takim", "hedef": 5, "elmas": 6},
	"takim2": {"ad": "Herkesin Eli Taşın Altında", "acik": "10 ayrı kahramanla bölüm bitir", "ikon": "adim", "olay": "durum_takim", "hedef": 10, "kostum": "ilmek_ugur"},
	"seviye1": {"ad": "Boy Attı", "acik": "Bir kahramanı 10. seviyeye çıkar", "ikon": "kanat", "olay": "durum_seviye", "hedef": 10, "altin": 120},
	"seviye2": {"ad": "Ustası Oldu", "acik": "Bir kahramanı 25. seviyeye çıkar", "ikon": "kanat", "olay": "durum_seviye", "hedef": 25, "elmas": 8},
	"hayvan1": {"ad": "Pati İzi", "acik": "Bir evcil hayvan al", "ikon": "pati", "olay": "durum_hayvan", "hedef": 1, "altin": 80},
	"hayvan2": {"ad": "Küçük Bir Çiftlik", "acik": "Dört evcil hayvanın olsun", "ikon": "pati", "olay": "durum_hayvan", "hedef": 4, "kostum": "susam_pasta"},
	"efsane": {"ad": "Eline Yakıştı", "acik": "Efsane bir silah bul", "ikon": "simsek", "olay": "durum_efsane", "hedef": 1, "elmas": 4},
	"gardirop": {"ad": "Gardırop Kapanmıyor", "acik": "6 kostümün olsun", "ikon": "gomlek", "olay": "durum_kostum", "hedef": 6, "elmas": 5},
	"sohbet": {"ad": "Laf Lafı Açtı", "acik": "Kampta 5 sohbet dinle", "ikon": "konus", "olay": "durum_sohbet", "hedef": 5, "altin": 150},
	"final": {"ad": "Nane Meselesi", "acik": "Son mektubu oku", "ikon": "zarf", "olay": "durum_final", "hedef": 1, "elmas": 10},
	# zor ve sonsuz
	"zor1": {"ad": "Küslere İnat", "acik": "Zor modda bir bölüm bitir", "ikon": "zor", "olay": "durum_zor", "hedef": 1, "elmas": 5},
	"zor2": {"ad": "Barıştırıcı", "acik": "Zor modun 12 bölümünü bitir", "ikon": "zor", "olay": "durum_zor", "hedef": 12, "elmas": 25},
	"sonsuz1": {"ad": "Dibi Görünmüyor", "acik": "Sonsuz modda 4. katı bitir", "ikon": "girdap", "olay": "durum_sonsuz", "hedef": 4, "elmas": 5},
	"sonsuz2": {"ad": "Dibi Yokmuş", "acik": "Sonsuz modda 10. katı bitir", "ikon": "girdap", "olay": "durum_sonsuz", "hedef": 10, "kostum": "poyraz_firtina"},
	"sonsuz3": {"ad": "Dört Bir Yana", "acik": "Her adada sonsuz modun 2. katını bitir", "ikon": "girdap", "olay": "durum_her_ada", "hedef": 2, "elmas": 8},
}

static func hedef(id: String) -> int:
	var h := int(LISTE[id].hedef)
	return h if h > 0 else Veri.DUSMANLAR.size()  # yeni canavar eklenince kendiliğinden büyür

static func deger(id: String) -> int:
	var o: String = LISTE[id].olay
	return _durum(o) if o.begins_with("durum_") else int(Kayit.veri.basarim.sayac.get(o, 0))

static func bitti(id: String) -> bool:
	return (Kayit.veri.basarim.bitti as Array).has(id)

static func alindi(id: String) -> bool:
	return (Kayit.veri.basarim.alinan as Array).has(id)

static func alinacak() -> int:
	return LISTE.keys().filter(func(id): return bitti(id) and not alindi(id)).size()

static func _durum(o: String) -> int:
	var v: Dictionary = Kayit.veri
	match o:
		"durum_ekip": return Veri.KAHRAMANLAR.keys().filter(func(k): return v.acik.has(k)).size()
		"durum_takim": return Veri.KAHRAMANLAR.keys().filter(func(k): return int(v.basarim.sayac.get("bolum:" + k, 0)) > 0).size()
		"durum_seviye": return Veri.KAHRAMANLAR.keys().map(func(k): return int(v.kahramanlar[k].seviye)).max()
		"durum_hayvan": return v.hayvanlar.size()
		"durum_efsane": return v.canta.filter(func(s): return int(s.nadirlik) >= 3).size()
		"durum_kostum": return v.kostumler.size()
		"durum_canavar": return Veri.DUSMANLAR.keys().filter(func(k): return v.canavar.has(k)).size()
		"durum_sohbet": return v.hikaye.filter(func(s): return str(s).begins_with("sohbet_")).size()
		"durum_final": return int(v.hikaye.has("final"))
		"durum_zor": return Veri.BOLGELER.keys().reduce(func(t, b): return t + mini(3, int(v.zor_acilan.get(b, 1)) - 1), 0)
		"durum_sonsuz": return Veri.BOLGELER.keys().map(func(b): return Rekor.kat(b)).max()
		"durum_her_ada": return Veri.BOLGELER.keys().map(func(b): return Rekor.kat(b)).min()
	var ada := o.trim_prefix("durum_")
	if Veri.BOLGELER.has(ada):
		for n in range(int(Veri.BOLGELER[ada].bolum_sayisi), 0, -1):
			if v.ilk_boss.has("%s_%d" % [ada, n]):
				return n
	return 0

## Kayit.olay her olayı buraya da geçirir.
static func olay(ad: String, n := 1, en_cok := false) -> void:
	var s: Dictionary = Kayit.veri.basarim.sayac
	s[ad] = maxi(int(s.get(ad, 0)), n) if en_cok else int(s.get(ad, 0)) + n
	for id in LISTE:
		if LISTE[id].olay == ad:
			_bak(id)

## Kayıttan okunan başarımları gözden geçirir. Haritaya dönünce ve bölüm bitince çağrılır.
static func denetle() -> void:
	var l: Array = LISTE.keys().filter(func(id): return _bak(id, true))
	if not l.is_empty():
		Kayit.kaydet()
	if l.size() > 3:  # eski kayıtta bir anda çok sayıda başarım açılır, tek bildirim yeter
		Bildirim.yaz("kupa", "%d başarım tamamlandı" % l.size(), "Ödüllerin Günlük'te bekliyor")
	else:
		for id in l:
			Bildirim.basarim(id)

static func _bak(id: String, sessiz := false) -> bool:
	if bitti(id) or deger(id) < hedef(id):
		return false
	Kayit.veri.basarim.bitti.append(id)
	if not sessiz:
		Bildirim.basarim(id)
	return true

static func odul_yazisi(id: String) -> String:
	var q: Dictionary = LISTE[id]
	if q.has("kostum"):
		var k: Dictionary = Kostum.LISTE[q.kostum]
		return "%s kostümü: %s" % [Veri.KAHRAMANLAR[k.kim].ad, k.ad]
	return "%d elmas" % int(q.elmas) if q.has("elmas") else "%d altın" % int(q.altin)

static func odul_al(id: String) -> bool:
	if not bitti(id) or alindi(id):
		return false
	var q: Dictionary = LISTE[id]
	Kayit.veri.basarim.alinan.append(id)
	Kayit.veri.altin = int(Kayit.veri.altin) + int(q.get("altin", 0))
	Kayit.veri.elmas = int(Kayit.veri.elmas) + int(q.get("elmas", 0))
	if q.has("kostum"):
		Kostum.ver(q.kostum)
	Kayit.kaydet()
	return true
