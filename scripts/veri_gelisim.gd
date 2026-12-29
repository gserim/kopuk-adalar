class_name Gelisim
## Kalıcı gelişimin verisi ve saf hesapları: silah artırma, iksir, hayvan seviyesi, yetenek ağacı, efsane etkileri.
## Oyundaki uygulaması gelisim_etki.gd içinde, ekranları gelisim_ekrani.gd'den türer.

# ================= DENGE: bütün ana çarpanlar burada =================
const ARTI_EN_COK := 10
const ARTI_GUC := 0.02  # demircide her artı silah gücüne bunu ekler (+10 = %20)
const ARTI_ALTIN := 70.0  # ilk artının altını
const ARTI_ARTIS := 1.38  # her artıda fiyat çarpanı (+10'a kadar toplam ~4400)
const HURDA_ESIK := 3  # bu artıdan sonra hurda da gerekir
const HURDA_VERIR := [1, 2, 4, 9]  # parçalanan silahın nadirliğine göre
const HURDA_IADE := 0.6  # parçalanan silaha harcanmış hurdanın geri dönen payı
const ALTIN_IADE := 0.5  # parçalanan silaha harcanmış altının geri dönen payı
const OZELLIK_ELMAS := 5  # bir özelliği yeniden dokutmak
const EFSANE_ELMAS := 10  # efsane etkisini öbürüyle değiştirmek

const ETKI_CARPAN := 0.7  # yetenek ve efsanelerin doğurduğu bütün ek hasarların ortak çarpanı
const KOL_HASAR := 0.015  # ortak yetenek: aşama başına hasar
const KOK_CAN := 0.03  # ortak yetenek: aşama başına can
const CEVIK_SURE := 0.07  # ortak yetenek: kaçınma bekleme süresi
const COSKU_OZEL := 0.06  # ortak yetenek: özel güç dolumu
const KAT_ESIGI := [0, 4, 9]  # yetenek katının açılması için ağaca harcanmış puan
const SIFIRLA_TABAN := 60  # yetenek sıfırlamanın altını: taban + harcanan puan başına
const SIFIRLA_PUAN := 12

const HAYVAN_EN_COK := 10
const HAYVAN_HASAR := 0.06  # seviye başına hayvan hasarı
const HAYVAN_ELMAS := [4, 6, 9, 12, 16, 21, 27, 34, 41]  # 1->2, 2->3 ... 9->10 (hayvan başına toplam 170)
const HAYVAN_ESIK := [5, 10]  # yeteneğin geliştiği seviyeler

const KEMER_GOZ := 2
const KEMER_ADET := 2  # her göz zindana en çok bu kadar iksir taşır
const IKSIR_ARA := 4.0  # iki iksir arasındaki bekleme (sn)

const SESLER := ["ors_ses", "iksir_ic", "tel_dokun", "v_halk", "sise"]

# ================= iksirler =================
const IKSIRLER := {
	"nar": {"ad": "Nar Şerbeti", "fiyat": 45, "renk": Color("ff5f6d"), "sure": 0.0, "deger": 0.35, "acik": "Canının %35'ini hemen doldurur."},
	"serin": {"ad": "Yayla Ayranı", "fiyat": 35, "renk": Color("e9f6ff"), "sure": 14.0, "deger": 0.0, "acik": "Ada tehlikesini sıfırlar, 14 sn dolmasını engeller."},
	"ruzgar": {"ad": "Rüzgâr Şurubu", "fiyat": 50, "renk": Color("7fe3d2"), "sure": 10.0, "deger": 0.18, "acik": "10 sn boyunca %18 daha hızlı yürür ve vurursun."},
	"tas": {"ad": "Taş Hoşafı", "fiyat": 60, "renk": Color("b9a58c"), "sure": 8.0, "deger": 0.35, "acik": "8 sn boyunca aldığın hasar %35 azalır."},
	"kor": {"ad": "Kor Macunu", "fiyat": 70, "renk": Color("ff9a3b"), "sure": 10.0, "deger": 0.25, "acik": "10 sn boyunca hasarın %25 artar."},
	"cosku": {"ad": "Dağ Kekiği", "fiyat": 90, "renk": Color("b58cff"), "sure": 0.0, "deger": 50.0, "acik": "Beceriyi hemen hazırlar, özel gücün yarısını doldurur."},
}

# ================= hayvanlar =================
## Seviye 5 ve 10'da hayvanın yeteneği değişir; 3, 5, 8 ve 10'da görünüşü.
const HAYVAN_GELISIM := {
	"comar": ["Her 4. ısırıktan sonra ulur: yakındaki düşmanlar 3 sn yavaşlar ve %15 fazla hasar alır.", "Isırınca durmaz, yakındaki iki düşmana daha atılır."],
	"topuz": ["Vurduğu yerde 2,5 sn çatlak bırakır; üstündekiler yavaşlar ve hasar alır.", "Her 3. savuruşu dev olur: iki kat geniş alan, daha uzun sersemletme."],
	"isil": ["İyileştirmesi iki katına çıkar, 18 sn'de bir sana darbe yutan kabuk verir.", "7 sn'de bir parlar: çevrendeki düşmanlar 0,9 sn kör olup sersemler."],
	"kul": ["Ateş topu çarpınca patlar, yanındakileri de yakar.", "Her 4. atışta yelpaze gibi üç ateş topu birden püskürtür."],
}

# ================= yetenek ağacı =================
## kat: 0-2 (KAT_ESIGI ile açılır), en: en çok aşama, bedel: aşama başına puan
const ORTAK := [
	{"id": "kol", "ad": "Bilek Gücü", "ikon": "yumruk", "kat": 0, "en": 4, "bedel": 1, "acik": "Aşama başına hasar +%1,5"},
	{"id": "kok", "ad": "Derin Kök", "ikon": "kalp", "kat": 0, "en": 4, "bedel": 1, "acik": "Aşama başına en yüksek can +%3"},
	{"id": "cevik", "ad": "Çevik Topuk", "ikon": "adim", "kat": 1, "en": 3, "bedel": 1, "acik": "Aşama başına kaçınma %7 daha çabuk hazır olur"},
	{"id": "cosku", "ad": "Coşkun Su", "ikon": "gunes", "kat": 1, "en": 3, "bedel": 1, "acik": "Aşama başına özel güç %6 daha hızlı dolar"},
]
const AGAC := {
	"toka": [
		{"id": "toka_kor", "ad": "Kor Başlık", "ikon": "alev", "kat": 0, "en": 1, "bedel": 1, "acik": "Her ağır vuruş (üçüncü) düşmanları 2 sn yakar."},
		{"id": "toka_artci", "ad": "Artçı", "ikon": "dalga", "kat": 1, "en": 1, "bedel": 2, "acik": "Yer Sarsan yarım saniye sonra aynı yerde bir kez daha sarsar."},
		{"id": "toka_nasir", "ad": "Nasırlı Eller", "ikon": "kalkan", "kat": 1, "en": 1, "bedel": 2, "acik": "Yer Sarsan'dan sonra 4 sn %30 daha az hasar alırsın."},
		{"id": "toka_ikiz", "ad": "İkiz Örs", "ikon": "ors", "kat": 2, "en": 1, "bedel": 3, "acik": "Kızgın Örs'ün ardından yakındaki bir düşmana daha küçük bir örs düşer."},
		{"id": "toka_ocak", "ad": "Ocak Yüreği", "ikon": "firin", "kat": 2, "en": 1, "bedel": 3, "acik": "Her ikinci ağır vuruş önünde 3 sn yanan kor çatlağı açar."},
	],
	"yelda": [
		{"id": "yelda_temren", "ad": "Uzun Temren", "ikon": "kilic", "kat": 0, "en": 1, "bedel": 1, "acik": "Her dördüncü ok daha sert vurur ve düşmanları delip geçer."},
		{"id": "yelda_genis", "ad": "Geniş Yelpaze", "ikon": "yelpaze", "kat": 1, "en": 1, "bedel": 2, "acik": "Yelpaze beş yerine yedi ok atar."},
		{"id": "yelda_geri", "ad": "Geri Sekme", "ikon": "kanat", "kat": 1, "en": 1, "bedel": 2, "acik": "Yelpaze atınca geriye sıçrarsın, o sırada darbe almazsın."},
		{"id": "yelda_gezgin", "ad": "Gezgin Yağmur", "ikon": "yagmur", "kat": 2, "en": 1, "bedel": 3, "acik": "Yıldız Yağmuru en yakın düşmanın peşinden gider ve daha uzun sürer."},
		{"id": "yelda_sabir", "ad": "Tutulan Nefes", "ikon": "goz", "kat": 2, "en": 1, "bedel": 3, "acik": "1 sn ok atmazsan sıradaki ok iki buçuk kat vurur ve deler."},
	],
	"bakrac": [
		{"id": "bakrac_cin", "ad": "Çınlayan Kapak", "ikon": "nota", "kat": 0, "en": 1, "bedel": 1, "acik": "Ağır vuruş çevrendeki herkesi kısa süre sersemletir."},
		{"id": "bakrac_sicak", "ad": "Sıcak Siper", "ikon": "alev", "kat": 1, "en": 1, "bedel": 2, "acik": "Siper sırasında yakınındaki düşmanlar yanar."},
		{"id": "bakrac_kalayli", "ad": "Kalaylı Gömlek", "ikon": "kalkan", "kat": 1, "en": 1, "bedel": 2, "acik": "Siper bir darbe yuttuysa bitince üstünde bir darbelik kabuk kalır."},
		{"id": "bakrac_tasan", "ad": "Taşan Kalay", "ikon": "damla", "kat": 2, "en": 1, "bedel": 3, "acik": "Erimiş Kalay zamanla yayılır ve 1,5 sn daha uzun sürer."},
		{"id": "bakrac_tepme", "ad": "Geri Tepme", "ikon": "yumruk", "kat": 2, "en": 1, "bedel": 3, "acik": "Önden gelen darbeyi vurana iki katıyla geri çarparsın."},
	],
	"fitil": [
		{"id": "fitil_misket", "ad": "Misket", "ikon": "bomba", "kat": 0, "en": 1, "bedel": 1, "acik": "Her üçüncü fişek patlayınca üç küçük fişek saçar."},
		{"id": "fitil_kuyruk", "ad": "Yanık İz", "ikon": "alev", "kat": 1, "en": 1, "bedel": 2, "acik": "Yer Fişeği patladığı yerde 3 sn yanan bir iz bırakır."},
		{"id": "fitil_cazip", "ad": "Cazip Fitil", "ikon": "girdap", "kat": 1, "en": 1, "bedel": 2, "acik": "Kurulu Yer Fişekleri yakındaki düşmanları kendine çeker."},
		{"id": "fitil_son", "ad": "Son Alkış", "ikon": "gunes", "kat": 2, "en": 1, "bedel": 3, "acik": "Büyük Gösteri dev bir fişekle biter."},
		{"id": "fitil_renk", "ad": "Renk Cümbüşü", "ikon": "fisek", "kat": 2, "en": 1, "bedel": 3, "acik": "Fişeklerin sırayla yakar, yavaşlatır ve sersemletir."},
	],
	"cark": [
		{"id": "cark_sek", "ad": "Seken Perçin", "ikon": "simsek", "kat": 0, "en": 1, "bedel": 1, "acik": "Her beşinci perçin iki düşmana daha seker."},
		{"id": "cark_buhar", "ad": "Buhar Ağzı", "ikon": "bomba", "kat": 1, "en": 1, "bedel": 2, "acik": "Bekçilerin her dördüncü atışı hedefte patlar."},
		{"id": "cark_tamir", "ad": "Tamir Eli", "ikon": "kalp", "kat": 1, "en": 1, "bedel": 2, "acik": "Bekçinin yanında durunca canın dolar, bekçi daha uzun yaşar."},
		{"id": "cark_zil", "ad": "Paydos Zili", "ikon": "nota", "kat": 2, "en": 1, "bedel": 3, "acik": "Fazla Mesai'nin ek bekçileri süreleri dolunca patlar."},
		{"id": "cark_yuruyen", "ad": "Yürüyen Bekçi", "ikon": "kule", "kat": 2, "en": 1, "bedel": 3, "acik": "Bekçiler uzaklaşınca peşinden gelir."},
	],
	"nefes": [
		{"id": "nefes_yanki", "ad": "Yankı", "ikon": "nota", "kat": 0, "en": 1, "bedel": 1, "acik": "Ses dalgası yolun sonunda zayıflayarak geri döner."},
		{"id": "nefes_ninni", "ad": "Ninni", "ikon": "kar", "kat": 1, "en": 1, "bedel": 2, "acik": "Şifa Nefesi yakındaki düşmanları 1,2 sn uyuklatır."},
		{"id": "nefes_tasan", "ad": "Taşan Nefes", "ikon": "kalkan", "kat": 1, "en": 1, "bedel": 2, "acik": "Şifa Nefesi'ni canın doluyken üflersen bir darbelik kabuk verir."},
		{"id": "nefes_perde", "ad": "Son Perde", "ikon": "dalga", "kat": 2, "en": 1, "bedel": 3, "acik": "Büyük Taksim, herkesi savuran güçlü bir sesle biter."},
		{"id": "nefes_uclu", "ad": "Üç Kamış", "ikon": "yelpaze", "kat": 2, "en": 1, "bedel": 3, "acik": "Her üçüncü üfleyişte üç dalga birden çıkar."},
	],
	"ilmek": [
		{"id": "ilmek_uclu", "ad": "Üçlü İğne", "ikon": "yelpaze", "kat": 0, "en": 1, "bedel": 1, "acik": "Her altıncı atışta yanlara iki küçük iğne daha çıkar."},
		{"id": "ilmek_kader", "ad": "Ortak İplik", "ikon": "ag", "kat": 1, "en": 1, "bedel": 2, "acik": "Düğüm'le bağlananlardan birine vurunca hasarın bir kısmı öbürlerine de geçer."},
		{"id": "ilmek_ag", "ad": "Kalan İp", "ikon": "iplik", "kat": 1, "en": 1, "bedel": 2, "acik": "Düğüm yerde 4 sn yavaşlatan ve hırpalayan bir ağ bırakır."},
		{"id": "ilmek_goz", "ad": "Fırtına Gözü", "ikon": "girdap", "kat": 2, "en": 1, "bedel": 3, "acik": "Makara Fırtınası düşmanları içeri çeker, sen de %30 daha az hasar alırsın."},
		{"id": "ilmek_isinan", "ad": "Isınan Yay", "ikon": "alev", "kat": 2, "en": 1, "bedel": 3, "acik": "Durmadan atarsan zemberek gittikçe hızlanır (en çok %18)."},
	],
	"susam": [
		{"id": "susam_genis", "ad": "Kabaran Hamur", "ikon": "simit", "kat": 0, "en": 1, "bedel": 1, "acik": "Simit dönüş yolunda kabarır: daha geniş ve daha sert vurur."},
		{"id": "susam_bes", "ad": "Bol Tabla", "ikon": "kalp", "kat": 1, "en": 1, "bedel": 2, "acik": "Sıcak Simit üç yerine beş simit bırakır."},
		{"id": "susam_tepsi", "ad": "Kızgın Tepsi", "ikon": "alev", "kat": 1, "en": 1, "bedel": 2, "acik": "Sıcak Simit bırakırken çevrendeki düşmanları yakıp iter."},
		{"id": "susam_firin", "ad": "Gezen Fırın", "ikon": "firin", "kat": 2, "en": 1, "bedel": 3, "acik": "Fırından Taze sürerken çevrende seninle yürüyen kızgın bir halka olur."},
		{"id": "susam_ikram", "ad": "İkram", "ikon": "yumruk", "kat": 2, "en": 1, "bedel": 3, "acik": "Yerden simit yiyen 5 sn %18 fazla vurur."},
	],
	"poyraz": [
		{"id": "poyraz_hilal", "ad": "Rüzgâr Hilali", "ikon": "ruzgar", "kat": 0, "en": 1, "bedel": 1, "acik": "Her üçüncü vuruş ileri doğru bir rüzgâr kesiği yollar."},
		{"id": "poyraz_esinti", "ad": "Çifte Esinti", "ikon": "kanat", "kat": 1, "en": 1, "bedel": 2, "acik": "Rüzgâr Adımı ile düşman yenersen beceri hemen yeniden hazır olur."},
		{"id": "poyraz_iz", "ad": "Keskin İz", "ikon": "kilic", "kat": 1, "en": 1, "bedel": 2, "acik": "Rüzgâr Adımı'nın geçtiği yol yarım saniye sonra patlayarak kesilir."},
		{"id": "poyraz_son", "ad": "Son Kesik", "ikon": "simsek", "kat": 2, "en": 1, "bedel": 3, "acik": "Bin Kesik biterken çevredeki herkes bir kez daha ağır biçilir."},
		{"id": "poyraz_okuma", "ad": "Rüzgârı Okumak", "ikon": "goz", "kat": 2, "en": 1, "bedel": 3, "acik": "Bir darbeyi kaçınarak atlatırsan sıradaki vuruşun iki buçuk kat vurur."},
	],
	"zuhre": [
		{"id": "zuhre_ikiz", "ad": "İkiz Yıldız", "ikon": "gunes", "kat": 0, "en": 1, "bedel": 1, "acik": "Her üçüncü atışta iki yıldız birden çıkar."},
		{"id": "zuhre_coken", "ad": "Çöken Kuyu", "ikon": "girdap", "kat": 1, "en": 1, "bedel": 2, "acik": "Çekim Kuyusu kapanırken içindekileri patlatır."},
		{"id": "zuhre_yorunge", "ad": "Yörünge", "ikon": "goz", "kat": 1, "en": 1, "bedel": 2, "acik": "Çekim Kuyusu açınca 5 sn çevrende üç yıldız döner."},
		{"id": "zuhre_tam", "ad": "Tam Tutulma", "ikon": "kar", "kat": 2, "en": 1, "bedel": 3, "acik": "Tutulma biraz uzar ve karanlıktaki herkesi yavaşlatır."},
		{"id": "zuhre_takim", "ad": "Takımyıldız", "ikon": "simsek", "kat": 2, "en": 1, "bedel": 3, "acik": "Yıldızların iki yerine dört düşmana sıçrar."},
	],
}

# ================= efsane etkileri =================
const EFSANELER := {
	"dag_deviren": {"tip": "cekic", "ad": "Dağ Deviren", "acik": "Ağır vuruş, baktığın yöne ilerleyen üç taş patlaması yollar."},
	"kul_doguran": {"tip": "cekic", "ad": "Kül Doğuran", "acik": "Kritik vuruş yakar. Yanan düşman ölünce patlayıp yanındakileri tutuşturur."},
	"sekmec": {"tip": "yay", "ad": "Sekmeç", "acik": "Oklar vurduğu düşmandan yakındaki bir başkasına seker."},
	"gok_tuyu": {"tip": "yay", "ad": "Gök Tüyü", "acik": "Her altıncı atışta yakındaki üç düşmanın tepesine ışık oku iner."},
	"doymaz_kazan": {"tip": "kapak", "ad": "Doymaz Kazan", "acik": "Her onuncu vuruşta yere çorba taşar: düşmanları haşlar, seni iyileştirir."},
	"savrulan_sini": {"tip": "kapak", "ad": "Savrulan Sini", "acik": "Ağır vuruşta kapağın bir kopyası fırlar, düşmanları biçip geri döner."},
	"gumbur": {"tip": "boru", "ad": "Gümbür", "acik": "Fişeğin düştüğü yer yarım saniye sonra bir kez daha gümler."},
	"dugun_alayi": {"tip": "boru", "ad": "Düğün Alayı", "acik": "Her dördüncü atışta hedefin çevresine altı küçük fişek daha yağar."},
	"vizilti": {"tip": "tabanca", "ad": "Vızıltı", "acik": "Her sekizinci perçinle birlikte hedefini kovalayan parlak bir kıvılcım uçar."},
	"miknatis": {"tip": "tabanca", "ad": "Mıknatıs", "acik": "Aynı düşmana saplanan sekiz perçin birden sökülüp çevresini patlatır."},
	"bulbul": {"tip": "ney", "ad": "Bülbül Sesi", "acik": "Ses dalgasının değdiği her düşman canının %1'ini doldurur."},
	"tas_catlatan": {"tip": "ney", "ad": "Taş Çatlatan", "acik": "Yavaşlamış düşmana %25 fazla vurur, her beşinci değişte sersemletir."},
	"kizil_yumak": {"tip": "zemberek", "ad": "Kızıl Yumak", "acik": "Her kırkıncı vuruşta yumak çözülür, dört yana on altı iğne saçılır."},
	"gelin_teli": {"tip": "zemberek", "ad": "Gelin Teli", "acik": "Her üçüncü iğne, vurduğu düşmandan yakındakine tel gerer; hasar ona da geçer."},
	"ikiz_halka": {"tip": "simit", "ad": "İkiz Halka", "acik": "Yanında ikinci, daha hafif bir simit de fırlatırsın."},
	"tas_firin": {"tip": "simit", "ad": "Taş Fırın", "acik": "Simit yolun sonuna varınca orada kızgın bir fırın halkası bırakır."},
	"yedi_ruzgar": {"tip": "yatagan", "ad": "Yedi Rüzgâr", "acik": "Her yedinci vuruşta kılıç çevrende tam bir tur döner."},
	"gelincik": {"tip": "yatagan", "ad": "Gelincik", "acik": "Kritik vuruş yara açar: 4 sn boyunca %18 fazla hasar alır, sana can verir."},
	"kuyruklu": {"tip": "usturlap", "ad": "Kuyruklu Yıldız", "acik": "Her beşinci atışta düşmanları delip geçen, bir buçuk kat vuran iri bir yıldız çıkar."},
	"gece_gobegi": {"tip": "usturlap", "ad": "Gece Göbeği", "acik": "Yendiğin düşmanın yerinde kısa süre küçük bir çekim kuyusu açılır."},
}

# ================= saf hesaplar =================
static func efsaneler(tip: String) -> Array:
	return EFSANELER.keys().filter(func(q): return EFSANELER[q].tip == tip)

## Yeni üretilen silahı tamamlar: efsane nadirlikteyse etkisini seçer.
static func silah_tamamla(s: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if int(s.nadirlik) == 3 and not s.has("efsane"):
		var l := efsaneler(s.tip)
		s.efsane = l[rng.randi() % l.size()]
	return s

static func arti(s: Dictionary) -> int:
	return int(s.get("arti", 0))

static func arti_yazi(s: Dictionary) -> String:
	return " +%d" % arti(s) if arti(s) > 0 else ""

## Silahın n artıdaki gücü. "ham" demirciye uğramadan önceki güçtür.
static func arti_gucu(s: Dictionary, n: int) -> float:
	return snappedf(float(s.get("ham", s.guc)) * (1.0 + ARTI_GUC * n), 0.01)

static func arti_altin(n: int) -> int:
	return int(round(ARTI_ALTIN * pow(ARTI_ARTIS, n) / 5.0)) * 5

static func arti_hurda(n: int) -> int:
	return maxi(0, n - HURDA_ESIK + 1)

## Parçalayınca dönen {hurda, altin}
static func parca_degeri(s: Dictionary) -> Dictionary:
	var h := 0
	var al := 0
	for i in arti(s):
		h += arti_hurda(i)
		al += arti_altin(i)
	return {"hurda": int(HURDA_VERIR[int(s.nadirlik)]) + int(h * HURDA_IADE), "altin": int(al * ALTIN_IADE)}

## Satınca da demircide harcanan altının yarısı geri gelir.
static func satis_fiyati(s: Dictionary) -> int:
	return int(Veri.SATIS[int(s.nadirlik)]) + int(parca_degeri(s).altin)

static func hayvan_bedeli(sev: int) -> int:
	return int(HAYVAN_ELMAS[sev - 1]) if sev < HAYVAN_EN_COK else 0

static func hayvan_carpani(sev: int) -> float:
	return 1.0 + HAYVAN_HASAR * (sev - 1)

static func dugumler(id: String) -> Array:
	return ORTAK + AGAC[id]

static func dugum(id: String, d: String) -> Dictionary:
	for q in dugumler(id):
		if q.id == d:
			return q
	return {}

static func harcanan(id: String, secilen: Dictionary) -> int:
	var n := 0
	for q in dugumler(id):
		n += int(secilen.get(q.id, 0)) * int(q.bedel)
	return n

## Her seviye bir puandır; eski kayıtlar geçmiş seviyelerinin puanını kendiliğinden alır.
static func kalan_puan(id: String, seviye: int, secilen: Dictionary) -> int:
	return maxi(0, seviye - 1 - harcanan(id, secilen))

static func ogrenilir(id: String, d: Dictionary, seviye: int, secilen: Dictionary) -> bool:
	return int(secilen.get(d.id, 0)) < int(d.en) and harcanan(id, secilen) >= int(KAT_ESIGI[int(d.kat)]) and kalan_puan(id, seviye, secilen) >= int(d.bedel)

static func sifirla_bedeli(id: String, secilen: Dictionary) -> int:
	return SIFIRLA_TABAN + SIFIRLA_PUAN * harcanan(id, secilen)

# ================= kayıtla ilgili işler (Kayit.veri üzerinde) =================
static func bos_kayit() -> Dictionary:
	return {"iksirler": {}, "kemer": ["", ""], "yetenek": {}, "hayvan_sev": {}, "hurda": 0, "tanisilan": []}

## Eski kayıtları tamamlar: efsane silahlara etki verir, artıların gücünü güncel çarpanla yeniden hesaplar.
static func kayit_onar(v: Dictionary) -> void:
	for s in v.canta:
		if int(s.nadirlik) == 3 and not EFSANELER.has(s.get("efsane", "")):
			var l := efsaneler(s.tip)
			s.efsane = l[int(s.id) % l.size()]
		if arti(s) > 0:
			s.guc = arti_gucu(s, arti(s))
	while v.kemer.size() < KEMER_GOZ:
		v.kemer.append("")
	for i in v.kemer.size():
		if not IKSIRLER.has(v.kemer[i]):
			v.kemer[i] = ""
	for id in v.yetenek.keys():  # değişen ağaçta karşılığı kalmayan ya da puanı aşan seçimler geri verilir
		if not AGAC.has(id):
			v.yetenek.erase(id)
			continue
		var y: Dictionary = v.yetenek[id]
		for q in y.keys():
			var d := dugum(id, q)
			if d.is_empty():
				y.erase(q)
			else:
				y[q] = clampi(int(y[q]), 0, int(d.en))
		if harcanan(id, y) > int(v.kahramanlar[id].seviye) - 1:
			v.yetenek[id] = {}

static func yetenekler(id: String) -> Dictionary:
	if not Kayit.veri.yetenek.has(id):
		Kayit.veri.yetenek[id] = {}
	return Kayit.veri.yetenek[id]

static func puan(id: String) -> int:
	return kalan_puan(id, int(Kayit.kahraman(id).seviye), yetenekler(id))

static func ogren(id: String, d: String) -> bool:
	var y := yetenekler(id)
	if not ogrenilir(id, dugum(id, d), int(Kayit.kahraman(id).seviye), y):
		return false
	y[d] = int(y.get(d, 0)) + 1
	Kayit.kaydet()
	return true

static func sifirla(id: String) -> bool:
	var f := sifirla_bedeli(id, yetenekler(id))
	if harcanan(id, yetenekler(id)) == 0 or int(Kayit.veri.altin) < f:
		return false
	Kayit.veri.altin = int(Kayit.veri.altin) - f
	Kayit.veri.yetenek[id] = {}
	Kayit.kaydet()
	return true

## Çantadaki silahı bir artı yükseltir. Çırak silahı (id 0) önce çantaya alınıp kuşanılır.
static func dov(kahraman: String, s: Dictionary) -> bool:
	var n := arti(s)
	if n >= ARTI_EN_COK or int(Kayit.veri.altin) < arti_altin(n) or int(Kayit.veri.hurda) < arti_hurda(n):
		return false
	Kayit.veri.altin = int(Kayit.veri.altin) - arti_altin(n)
	Kayit.veri.hurda = int(Kayit.veri.hurda) - arti_hurda(n)
	if int(s.id) == 0:
		Kayit.silah_ekle(s)
		Kayit.kusan(kahraman, int(s.id))
	if not s.has("ham"):
		s.ham = s.guc
	s.arti = n + 1
	s.guc = arti_gucu(s, n + 1)
	Kayit.kaydet()
	return true

static func ozellik_degistir(s: Dictionary, i: int, rng: RandomNumberGenerator) -> bool:
	if i >= s.ozellikler.size() or int(Kayit.veri.elmas) < OZELLIK_ELMAS:
		return false
	var havuz: Array = Veri.OZELLIKLER.keys().filter(func(q): return not s.ozellikler.has(q))
	Kayit.veri.elmas = int(Kayit.veri.elmas) - OZELLIK_ELMAS
	var eski: String = Veri.OZELLIKLER[s.ozellikler[i]].ad
	s.ozellikler[i] = havuz[rng.randi() % havuz.size()]
	if i == 0:
		s.ad = (s.ad as String).replace(eski + " ", Veri.OZELLIKLER[s.ozellikler[0]].ad + " ")
	Kayit.kaydet()
	return true

static func efsane_degistir(s: Dictionary) -> bool:
	if not s.has("efsane") or int(Kayit.veri.elmas) < EFSANE_ELMAS:
		return false
	Kayit.veri.elmas = int(Kayit.veri.elmas) - EFSANE_ELMAS
	var l := efsaneler(s.tip)
	s.efsane = l[(l.find(s.efsane) + 1) % l.size()]
	Kayit.kaydet()
	return true

static func parcala(sid: int) -> bool:
	for i in Kayit.veri.canta.size():
		var s: Dictionary = Kayit.veri.canta[i]
		if int(s.id) == sid:
			var d := parca_degeri(s)
			Kayit.veri.hurda = int(Kayit.veri.hurda) + int(d.hurda)
			Kayit.veri.altin = int(Kayit.veri.altin) + int(d.altin)
			Kayit.veri.canta.remove_at(i)
			for k in Kayit.veri.kahramanlar:
				if int(Kayit.kahraman(k).silah) == sid:
					Kayit.kahraman(k).silah = 0
			Kayit.kaydet()
			return true
	return false

static func iksir_sayisi(id: String) -> int:
	return int(Kayit.veri.iksirler.get(id, 0))

## n eksi de olabilir. Tüccar, sandık veya görev ödülü de bunu kullanabilir.
static func iksir_ekle(id: String, n := 1) -> void:
	Kayit.veri.iksirler[id] = maxi(0, iksir_sayisi(id) + n)

static func iksir_al(id: String) -> bool:
	var f: int = IKSIRLER[id].fiyat
	if int(Kayit.veri.altin) < f:
		return false
	Kayit.veri.altin = int(Kayit.veri.altin) - f
	iksir_ekle(id)
	if not Kayit.veri.kemer.has(id):  # boş göz varsa kendiliğinden takılır
		var b: int = Kayit.veri.kemer.find("")
		if b >= 0:
			Kayit.veri.kemer[b] = id
	Kayit.kaydet()
	return true

static func kemere_tak(goz: int, id: String) -> void:
	var diger: int = Kayit.veri.kemer.find(id)
	if id != "" and diger >= 0 and diger != goz:  # aynı iksir iki göze birden takılmaz, yer değiştirir
		Kayit.veri.kemer[diger] = Kayit.veri.kemer[goz]
	Kayit.veri.kemer[goz] = id
	Kayit.kaydet()

## Zindana giren oyuncunun kemeri: [{id, adet}, {id, adet}]
static func kemer_hazirla() -> Array:
	var l := []
	for id in Kayit.veri.kemer:
		l.append({"id": id, "adet": mini(KEMER_ADET, iksir_sayisi(id)) if id != "" else 0})
	return l

static func hayvan_seviyesi(id: String) -> int:
	return clampi(int(Kayit.veri.hayvan_sev.get(id, 1)), 1, HAYVAN_EN_COK)

static func hayvan_gelistir(id: String) -> bool:
	var s := hayvan_seviyesi(id)
	if not Kayit.veri.hayvanlar.has(id) or s >= HAYVAN_EN_COK or int(Kayit.veri.elmas) < hayvan_bedeli(s):
		return false
	Kayit.veri.elmas = int(Kayit.veri.elmas) - hayvan_bedeli(s)
	Kayit.veri.hayvan_sev[id] = s + 1
	Kayit.kaydet()
	return true

static func ada_bitti(id: String) -> bool:
	var son := int(Veri.BOLGELER[id].bolum_sayisi)
	return int(Kayit.veri.acilan.get(id, 1)) > son or Kayit.veri.ilk_boss.has("%s_%d" % [id, son])

## Bütün adalarda bitirilmiş hikâye bölümü sayısı (0-12); kamptaki fenerler buna göre yanar.
static func biten_bolum() -> int:
	var n := 0
	for id in Veri.BOLGELER:
		n += clampi(int(Kayit.veri.acilan.get(id, 1)) - 1, 0, int(Veri.BOLGELER[id].bolum_sayisi))
	return n
