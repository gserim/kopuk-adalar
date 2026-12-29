class_name Veri
## Oyunun bütün ayar ve içerik verisi. Yeni kahraman, canavar veya bölge eklerken ilk bakılacak yer.

const KAHRAMANLAR := {
	"toka": {
		"fiyat": 0, "puan": [3, 4, 2, 2], "ad": "Toka", "unvan": "Demirci çırağı", "silah_tipi": "cekic", "renk": Color("e8743b"),
		"can": 142.0, "hiz": 238.0, "hasar": 15.0, "atak_suresi": 0.40,
		"menzil": 78.0, "beceri": "Yer Sarsan", "beceri_cd": 5.0, "beceri_acik": "Çevresindeki herkesi savurup sersemletir",
		"ozel": "Kızgın Örs", "ozel_acik": "Gökten kor bir örs düşürür, düşmanları yakar",
		"acik": "Yakın dövüşçü. Dayanıklı, her üçüncü vuruşu ağırdır.",
	},
	"yelda": {
		"fiyat": 0, "puan": [3, 2, 4, 3], "ad": "Yelda", "unvan": "Kervan okçusu", "silah_tipi": "yay", "renk": Color("e2b23a"),
		"can": 92.0, "hiz": 255.0, "hasar": 12.0, "atak_suresi": 0.36,
		"menzil": 300.0, "beceri": "Yelpaze", "beceri_cd": 4.0, "beceri_acik": "Beş oku yelpaze gibi birden atar",
		"ozel": "Yıldız Yağmuru", "ozel_acik": "Seçtiğin alana iki saniye ok yağdırır",
		"acik": "Uzaktan vurur. Hızlı ama kırılgandır.",
	},
	"bakrac": {
		"fiyat": 500, "puan": [2, 5, 2, 3], "ad": "Bakraç", "unvan": "Kalaycı ustası", "silah_tipi": "kapak", "renk": Color("d98a4a"),
		"can": 165.0, "hiz": 215.0, "hasar": 13.5, "atak_suresi": 0.44, "menzil": 70.0,
		"beceri": "Siper", "beceri_cd": 7.0, "beceri_acik": "2 sn hiçbir şey işlemez, yediği hasarı patlatıp geri verir",
		"ozel": "Erimiş Kalay", "ozel_acik": "Düşmanları kendine çeker, yere yakan kalay döker",
		"acik": "Koruyucu. En dayanıklı kahraman, önden gelen hasarın dörtte birini keser.",
	},
	"fitil": {
		"fiyat": 1900, "puan": [4, 2, 3, 4], "ad": "Fitil", "unvan": "Havai fişekçi", "silah_tipi": "boru", "renk": Color("f0609e"),
		"can": 88.0, "hiz": 242.0, "hasar": 15.0, "atak_suresi": 0.62, "menzil": 270.0,
		"beceri": "Yer Fişeği", "beceri_cd": 3.5, "beceri_acik": "Üstüne basılınca patlayan tuzak kurar (en çok 3)",
		"ozel": "Büyük Gösteri", "ozel_acik": "Çevredeki düşmanların tepesine on fişek yağdırır",
		"acik": "Alan hasarı ustası. Fişekleri nişan aldığın yere düşüp patlar.",
	},
	"cark": {
		"fiyat": 3200, "puan": [4, 2, 3, 5], "ad": "Çark", "unvan": "Saat tamircisi", "silah_tipi": "tabanca", "renk": Color("79c267"),
		"can": 96.0, "hiz": 232.0, "hasar": 6.2, "atak_suresi": 0.21, "menzil": 250.0,
		"beceri": "Bekçi Kur", "beceri_cd": 6.0, "beceri_acik": "Kendi kendine ateş eden makine kurar (en çok 2)",
		"ozel": "Fazla Mesai", "ozel_acik": "Üç bekçi daha kurar, hepsi 6 sn çok hızlı ateş eder",
		"acik": "Alanı makineleriyle tutar. Tek başına zayıf, kurulunca çok güçlüdür.",
	},
	"nefes": {
		"fiyat": 1100, "puan": [3, 3, 3, 4], "ad": "Nefes", "unvan": "Gezgin neyzen", "silah_tipi": "ney", "renk": Color("5cc8c0"),
		"can": 102.0, "hiz": 242.0, "hasar": 11.0, "atak_suresi": 0.48, "menzil": 200.0,
		"beceri": "Şifa Nefesi", "beceri_cd": 9.0, "beceri_acik": "Kendini ve yakın dostlarını iyileştirir, ısıtır",
		"ozel": "Büyük Taksim", "ozel_acik": "4 sn çevresindeki düşmanları ağırlaştırıp yıpratır, dostlarını iyileştirir",
		"acik": "Destekçi. Ses dalgaları düşmanların içinden geçer ve onları yavaşlatır.",
	},
	"ilmek": {
		"fiyat": 1500, "puan": [4, 2, 5, 3], "ad": "İlmek", "unvan": "Halı dokuyucusu", "silah_tipi": "zemberek", "renk": Color("f79ac6"),
		"can": 90.0, "hiz": 256.0, "hasar": 5.4, "atak_suresi": 0.115, "menzil": 230.0,
		"beceri": "Düğüm", "beceri_cd": 6.0, "beceri_acik": "İp atıp düşmanları 1,5 sn yere bağlar",
		"ozel": "Makara Fırtınası", "ozel_acik": "Kendi etrafında dönüp her yana iğne yağdırır",
		"acik": "İki elinde yaylı zemberek var, durmadan iğne atar. En seri kahraman.",
	},
	"susam": {
		"fiyat": 800, "puan": [3, 4, 3, 3], "ad": "Susam", "unvan": "Sokak simitçisi", "silah_tipi": "simit", "renk": Color("e8a75a"),
		"can": 128.0, "hiz": 232.0, "hasar": 10.0, "atak_suresi": 0.5, "menzil": 190.0,
		"beceri": "Sıcak Simit", "beceri_cd": 9.0, "beceri_acik": "Yere üç simit bırakır, yiyen iyileşir ve ısınır",
		"ozel": "Fırından Taze", "ozel_acik": "6 sn bütün takım daha hızlı ve güçlü vurur, can kazanır",
		"acik": "Takımı besler. Fırlattığı simit düşmanları biçip geri döner.",
	},
	"poyraz": {
		"fiyat": 2500, "puan": [4, 3, 5, 4], "ad": "Poyraz", "unvan": "Dağ kılıççısı", "silah_tipi": "yatagan", "renk": Color("23c1c9"),
		"can": 116.0, "hiz": 262.0, "hasar": 10.6, "atak_suresi": 0.27, "menzil": 80.0,
		"beceri": "Rüzgâr Adımı", "beceri_cd": 4.0, "beceri_acik": "İleri atılıp yolundaki herkesi keser",
		"ozel": "Bin Kesik", "ozel_acik": "Gözden kaybolur, düşmandan düşmana sıçrayıp biçer",
		"acik": "Çevik kılıç ustası. Hızlı vurur, hiç durmadan yer değiştirir.",
	},
	"zuhre": {
		"fiyat": 4000, "puan": [5, 2, 3, 5], "ad": "Zühre", "unvan": "Gök müneccimi", "silah_tipi": "usturlap", "renk": Color("f3c85a"),
		"can": 88.0, "hiz": 238.0, "hasar": 11.0, "atak_suresi": 0.5, "menzil": 280.0,
		"beceri": "Çekim Kuyusu", "beceri_cd": 7.0, "beceri_acik": "Düşmanları bir noktaya çekip ezer",
		"ozel": "Tutulma", "ozel_acik": "Güneş kararır, düşmanların üstüne ışık sütunları iner",
		"acik": "Büyücü. Yıldızları hedefini kovalar ve yakındaki düşmanlara sıçrar.",
	},
}

const DUSMANLAR := {
	"buzcuk": {"ad": "Buzcuk", "can": 36.0, "hasar": 8.0, "hiz": 118.0, "r": 17.0, "xp": 5, "altin": 2},
	"kiragi": {"ad": "Kırağı", "can": 26.0, "hasar": 7.0, "hiz": 105.0, "r": 16.0, "xp": 7, "altin": 3},
	"sarkit": {"ad": "Sarkıt", "can": 50.0, "hasar": 12.0, "hiz": 95.0, "r": 20.0, "xp": 9, "altin": 4},
	"koca_boynuz": {"ad": "Koca Boynuz", "can": 3100.0, "hasar": 15.5, "hiz": 82.0, "r": 46.0, "xp": 80, "altin": 5, "boss": true},
	# Eğrelti
	"cirpan": {"ad": "Çırpan", "can": 38.0, "hasar": 10.5, "hiz": 150.0, "r": 16.0, "xp": 7, "altin": 2},
	"tukuren": {"ad": "Tüküren", "can": 35.0, "hasar": 10.5, "hiz": 92.0, "r": 18.0, "xp": 8, "altin": 3},
	"taskafa": {"ad": "Taşkafa", "can": 62.0, "hasar": 15.0, "hiz": 98.0, "r": 20.0, "xp": 10, "altin": 4},
	"yosunsirt": {"ad": "Yosunsırt", "can": 4100.0, "hasar": 19.0, "hiz": 66.0, "r": 52.0, "xp": 80, "altin": 5, "boss": true},
	# Kızıltoprak
	"kazgan": {"ad": "Kazgan", "can": 42.0, "hasar": 11.0, "hiz": 175.0, "r": 17.0, "xp": 9, "altin": 3},
	"akrep": {"ad": "Kıskaç", "can": 40.0, "hasar": 8.0, "hiz": 112.0, "r": 18.0, "xp": 9, "altin": 3},
	"cakil": {"ad": "Çakıl", "can": 78.0, "hasar": 13.0, "hiz": 74.0, "r": 22.0, "xp": 11, "altin": 4},
	"cakilcik": {"ad": "Çakılcık", "can": 20.0, "hasar": 7.0, "hiz": 128.0, "r": 13.0, "xp": 3, "altin": 1},
	"kum_ana": {"ad": "Kum Ana", "can": 2580.0, "hasar": 13.5, "hiz": 100.0, "r": 46.0, "xp": 85, "altin": 5, "boss": true},
	# Demirkale
	"muhafiz": {"ad": "Muhafız", "can": 54.0, "hasar": 10.0, "hiz": 94.0, "r": 18.0, "xp": 10, "altin": 3},
	"nisanci": {"ad": "Nişancı", "can": 33.0, "hasar": 9.5, "hiz": 92.0, "r": 16.0, "xp": 9, "altin": 3},
	"topcu": {"ad": "Topçu", "can": 44.0, "hasar": 10.0, "hiz": 64.0, "r": 20.0, "xp": 11, "altin": 4},
	# İkinci canavarlar (canavar2.gd). en_cok: aynı anda odada bulunabilecek sayı
	"kandil": {"ad": "Kandil", "ada": "ayaz", "can": 34.0, "hasar": 7.0, "hiz": 96.0, "r": 16.0, "xp": 9, "altin": 4, "en_cok": 1},
	"koruk": {"ad": "Körük", "ada": "ayaz", "can": 48.0, "hasar": 6.0, "hiz": 84.0, "r": 19.0, "xp": 9, "altin": 4, "en_cok": 2},
	"ekici": {"ad": "Ekici", "ada": "egrelti", "can": 40.0, "hasar": 11.0, "hiz": 88.0, "r": 18.0, "xp": 10, "altin": 4, "en_cok": 2},
	"asirgan": {"ad": "Aşırgan", "ada": "egrelti", "can": 44.0, "hasar": 7.0, "hiz": 190.0, "r": 15.0, "xp": 12, "altin": 5, "en_cok": 1},
	"serap": {"ad": "Serap", "ada": "kizil", "can": 40.0, "hasar": 11.0, "hiz": 92.0, "r": 17.0, "xp": 12, "altin": 5, "en_cok": 1},
	"patlangac": {"ad": "Patlangaç", "ada": "kizil", "can": 34.0, "hasar": 16.0, "hiz": 122.0, "r": 18.0, "xp": 9, "altin": 3, "en_cok": 3},
	"sancaktar": {"ad": "Sancaktar", "ada": "demirkale", "can": 60.0, "hasar": 10.0, "hiz": 100.0, "r": 17.0, "xp": 13, "altin": 5, "en_cok": 1},
	"kancaci": {"ad": "Kancacı", "ada": "demirkale", "can": 48.0, "hasar": 10.0, "hiz": 86.0, "r": 18.0, "xp": 12, "altin": 4, "en_cok": 2},
	# Ara boss'lar: 2. bölümden sonra, adanın ortasında
	"buzdede": {"ad": "Buz Dede", "ada": "ayaz", "can": 820.0, "hasar": 13.0, "hiz": 62.0, "r": 32.0, "xp": 38, "altin": 6, "ara": true, "ipucu": "Sarkıt yağdırınca yorulur"},
	"dikenana": {"ad": "Diken Ana", "ada": "egrelti", "can": 780.0, "hasar": 13.0, "hiz": 58.0, "r": 32.0, "xp": 38, "altin": 6, "ara": true, "ipucu": "Tomurcuğu kapalıyken hasar işlemez, açılınca vur"},
	"topac": {"ad": "Koca Topaç", "ada": "kizil", "can": 740.0, "hasar": 13.0, "hiz": 78.0, "r": 32.0, "xp": 40, "altin": 6, "ara": true, "ipucu": "Duvardan seker, durunca başı döner"},
	"kazan": {"ad": "Usta Kazan", "ada": "demirkale", "can": 800.0, "hasar": 12.0, "hiz": 66.0, "r": 33.0, "xp": 42, "altin": 7, "ara": true, "ipucu": "Buhar kollarının arasında onunla birlikte dön"},
	"civata": {"ad": "General Cıvata", "can": 6500.0, "hasar": 13.0, "hiz": 88.0, "r": 46.0, "xp": 95, "altin": 6, "boss": true},
}

## taban: bölgenin zorluk başlangıcı, onceki: açılması için bitirilmesi gereken ada.
## kural: ada tehlikesinin adı ve yazıları. tema: renk, ışık, hava ve model seçimleri.
const BOLGELER := {
	"ayaz": {
		"ad": "Ayaz", "poz": Vector3(-5.6, -0.4, 0.6), "bolum_sayisi": 3, "taban": 0, "onceki": "",
		"yazi": "Buz canavarlarının adası. Üşüdükçe yavaşlarsın, mangalları yakıp ısın.",
		"giris": "Odaları temizle, soğukta mangallara vurup ısın", "sonsuz": "Sonsuz Tipi", "sonsuz_ikon": "kar",
		"boss": "koca_boynuz", "ipucu": "Duvara toslatırsan sersemler", "havuz": ["buzcuk", "buzcuk", "kiragi", "sarkit"], "havuz2": ["kandil", "koruk"], "ara": "buzdede",
		"muzik": "muzik_zindan", "ortam": "ruzgar", "kukreme": "kukreme",
		"kural": {"artis": 2.2, "ikon": "kar", "iyi_ikon": "alev", "renk": Color("5fc0ea"), "dolu": "Donuyorsun! Mangal bul", "iyi": "Isınıyorsun", "kabuk": "Donmuş", "hazine": "Sandık donmuş, yanındaki mangalı yakarsan buzu çözülür"},
		"tema": {
			"tip": "buz", "zemin": Color("b4b3b4"), "zemin2": Color("9d9ea5"), "derz": Color("4a5a72"), "birikinti": Color("dfeaf4"),
			"duvar_ust": Color("dfeaf4"), "duvar_on": Color("9b9ca6"), "duvar_on2": Color("7f8290"), "bosluk": Color("0d1330"),
			"kar": 0.5, "ortu": Color(0.8, 0.86, 0.93), "beyaz": 1.0,
			"gunes": Color("c9d9ff"), "gunes_e": 0.72, "gunes_aci": Vector3(-50, -40, 0), "ort": Color("a9b6d6"), "ort_e": 0.6, "sis": Color("26376e"),
			"sus": ["kristal", "cam"], "isikli": {"kristal": Color("5fc4ff")}, "kaynak": "mangal", "kaynak_isik": Color("ff9a4a"), "kapi": "kapi",
			"hava": {"renk": Color(0.92, 0.97, 1.0, 0.8), "boy": 0.075, "yon": Vector3(-0.5, -1, 0.15), "yer": Vector3(-0.35, -0.15, 0), "hiz": [1.1, 2.3], "adet": 420},
			"sis_renk": Color(0.6, 0.74, 0.95), "sis_yogun": 0.34, "iz": Color(0.1, 0.16, 0.32, 0.34), "adim": "kar", "adim_su": "buz",
			"kirik": Color("dff6ff"), "olum": "buz_kir", "kabuk_renk": Color(0.65, 0.92, 1.0, 0.6), "ekran": Color(0.74, 0.9, 1.0),
		},
	},
	"egrelti": {
		"ad": "Eğrelti", "poz": Vector3(-2.9, 1.3, -4.6), "bolum_sayisi": 3, "taban": 2, "onceki": "ayaz",
		"yazi": "Dev bitkiler ve eski çağın sürüngenleri. Bataklık zehirler, şifa çiçeklerine vurup temizlen.",
		"giris": "Bataklıktan uzak dur, zehri şifa çiçekleriyle at", "sonsuz": "Sonsuz Orman", "sonsuz_ikon": "damla",
		"boss": "yosunsirt", "ipucu": "Kuyruğundan kaç, sporlar yere düşünce zehirli kalır", "havuz": ["cirpan", "cirpan", "tukuren", "taskafa"], "havuz2": ["ekici", "asirgan"], "ara": "dikenana",
		"muzik": "muzik_egrelti", "ortam": "ortam_orman", "kukreme": "kukre_dino",
		"kural": {"artis": 1.2, "ikon": "damla", "iyi_ikon": "kalp", "renk": Color("9ad83f"), "dolu": "Zehirlendin! Şifa çiçeği bul", "iyi": "Zehir atılıyor", "kabuk": "Sarmaşık sarmış", "hazine": "Sandığı sarmaşık sarmış, yanındaki çiçeği açarsan çözülür"},
		"tema": {
			"tip": "orman", "zemin": Color("bdb6a2"), "zemin2": Color("a9a28d"), "derz": Color("5d5a46"), "birikinti": Color("93ab6b"),
			"duvar_ust": Color("93b06a"), "duvar_on": Color("aaa391"), "duvar_on2": Color("8f8976"), "bosluk": Color("0b2420"),
			"kar": 0.4, "ortu": Color(0.46, 0.56, 0.32), "beyaz": 0.0,
			"gunes": Color("ffe6ae"), "gunes_e": 0.98, "gunes_aci": Vector3(-58, 35, 0), "ort": Color("b4c8b8"), "ort_e": 0.72, "sis": Color("1d4a3c"),
			"sus": ["mantar", "egrelti"], "isikli": {"mantar": Color("5affc8")}, "kaynak": "cicek", "kaynak_isik": Color("ff9ae0"), "kapi": "kapi_diken",
			"sivi": [Color(0.14, 0.2, 0.1), Color(0.33, 0.42, 0.2), Color(0.56, 0.66, 0.34), 0.05],
			"hava": {"renk": Color(0.85, 1.0, 0.55, 0.85), "boy": 0.05, "yon": Vector3(0.3, 0.5, 0.1), "yer": Vector3(0, 0.05, 0), "hiz": [0.1, 0.5], "adet": 170},
			"sis_renk": Color(0.55, 0.8, 0.55), "sis_yogun": 0.17, "iz": Color(0.12, 0.1, 0.03, 0.3), "adim": "ot", "adim_su": "su",
			"kirik": Color("c8e08a"), "olum": "olum_dino", "kabuk_renk": Color(0.3, 0.55, 0.15, 0.8), "ekran": Color(0.45, 0.75, 0.15),
		},
	},
	"kizil": {
		"ad": "Kızıltoprak", "poz": Vector3(3.1, 1.0, -4.4), "bolum_sayisi": 3, "taban": 4, "onceki": "egrelti",
		"yazi": "Çatlak kanyonlar ve toprağın altından çıkan canavarlar. Güneş yakar, su testilerini kırıp serinle.",
		"giris": "Sıcak bunaltır, testilere vurup serinle. Bataksı kumda yavaşlarsın", "sonsuz": "Sonsuz Çöl", "sonsuz_ikon": "gunes",
		"boss": "kum_ana", "ipucu": "Yalnızca topraktan çıkınca vurabilirsin", "havuz": ["kazgan", "akrep", "cakil", "akrep"], "havuz2": ["serap", "patlangac"], "ara": "topac",
		"muzik": "muzik_kizil", "ortam": "ortam_col", "kukreme": "kukre_solucan",
		"kural": {"artis": 2.6, "ikon": "gunes", "iyi_ikon": "damla", "renk": Color("ff9a3b"), "dolu": "Güneş çarptı! Su bul", "iyi": "Serinliyorsun", "kabuk": "Kuma gömülü", "hazine": "Sandık kuma gömülmüş, yanındaki testiyi kırarsan çıkar"},
		"tema": {
			"tip": "col", "zemin": Color("d9bfa6"), "zemin2": Color("c8ab90"), "derz": Color("8a6552"), "birikinti": Color("dec5a2"),
			"duvar_ust": Color("dcbb98"), "duvar_on": Color("cb9176"), "duvar_on2": Color("b07560"), "bosluk": Color("3a1a1e"),
			"kar": 0.4, "ortu": Color(0.82, 0.68, 0.5), "beyaz": 0.0,
			"gunes": Color("ffe6c4"), "gunes_e": 0.98, "gunes_aci": Vector3(-38, -58, 0), "ort": Color("cdb4b8"), "ort_e": 0.58, "sis": Color("7a3a2c"),
			"sus": ["kaktus", "kemik"], "isikli": {}, "kaynak": "testi", "kaynak_isik": Color("7fd8ff"), "kapi": "kapi_kaya",
			"sivi": [Color(0.56, 0.42, 0.3), Color(0.72, 0.57, 0.41), Color(0.86, 0.73, 0.55), 0.8],
			"hava": {"renk": Color(0.95, 0.75, 0.5, 0.6), "boy": 0.06, "yon": Vector3(1, -0.08, 0.1), "yer": Vector3(0.6, -0.05, 0), "hiz": [3.5, 6.5], "adet": 330},
			"sis_renk": Color(0.9, 0.66, 0.42), "sis_yogun": 0.22, "iz": Color(0.3, 0.12, 0.05, 0.32), "adim": "kum", "adim_su": "kum",
			"kirik": Color("e0a878"), "olum": "tas_kir", "kabuk_renk": Color(0.85, 0.62, 0.38, 0.85), "ekran": Color(1.0, 0.55, 0.2),
		},
	},
	"demirkale": {
		"ad": "Demirkale", "poz": Vector3(5.8, -0.5, 0.3), "bolum_sayisi": 3, "taban": 6, "onceki": "kizil",
		"yazi": "Minik ama zırhlı bir ordunun kalesi. Alarm dolarsa takviye gelir, çanlara vurup sustur.",
		"giris": "Muhafızlara arkadan vur, dikenli ızgaraya dikkat et", "sonsuz": "Sonsuz Kuşatma", "sonsuz_ikon": "kalkan",
		"boss": "civata", "ipucu": "Dönmesi bitince ve duvara çarpınca açık verir", "havuz": ["muhafiz", "nisanci", "muhafiz", "topcu"], "havuz2": ["sancaktar", "kancaci"], "ara": "kazan",
		"muzik": "muzik_demirkale", "ortam": "ortam_kale", "kukreme": "boru",
		"kural": {"artis": 1.7, "ikon": "goz", "iyi_ikon": "nota", "renk": Color("ff5a4a"), "dolu": "Alarm! Takviye geliyor", "iyi": "Alarm susuyor", "kabuk": "Zincirli", "hazine": "Sandık zincirli, yanındaki çanı çalarsan kilidi açılır"},
		"tema": {
			"tip": "kale", "zemin": Color("bdbcb8"), "zemin2": Color("a9a8a6"), "derz": Color("55555e"), "birikinti": Color("8e8f94"),
			"duvar_ust": Color("bcbbb8"), "duvar_on": Color("b3b1ae"), "duvar_on2": Color("98969a"), "bosluk": Color("14121f"),
			"kar": 0.0, "ortu": Color(0.3, 0.32, 0.36), "beyaz": 0.0,
			"gunes": Color("d6d2ee"), "gunes_e": 0.85, "gunes_aci": Vector3(-52, 28, 0), "ort": Color("b7aebb"), "ort_e": 0.74, "sis": Color("3a1f2c"),
			"sus": ["varil", "silahlik"], "isikli": {}, "kaynak": "can", "kaynak_isik": Color("ffe08a"), "kapi": "kapi_demir",
			"hava": {"renk": Color(1.0, 0.55, 0.2, 0.95), "boy": 0.045, "yon": Vector3(0.3, 1, 0), "yer": Vector3(0.15, 0.25, 0), "hiz": [0.3, 1.0], "adet": 130},
			"sis_renk": Color(0.5, 0.42, 0.5), "sis_yogun": 0.28, "iz": Color(0, 0, 0, 0), "adim": "tas", "adim_su": "tas",
			"kirik": Color("cfd6e6"), "olum": "metal_kir", "kabuk_renk": Color(0.45, 0.47, 0.55, 0.85), "ekran": Color(1.0, 0.12, 0.1),
		},
	},
}

const NADIRLIK := [
	{"ad": "Sıradan", "renk": Color("b9c3d6"), "guc": 1.0},
	{"ad": "Nadir", "renk": Color("57b8ff"), "guc": 1.22},
	{"ad": "Destansı", "renk": Color("c478ff"), "guc": 1.5},
	{"ad": "Efsane", "renk": Color("ffae3d"), "guc": 1.9},
]

const OZELLIKLER := {
	"yakan": {"ad": "Yakan", "acik": "Vurduğunu 3 sn yakar"},
	"buzlayan": {"ad": "Üşüten", "acik": "Vurduğunu yavaşlatır"},
	"emici": {"ad": "Can Çeken", "acik": "Hasarın %6'sı can olur"},
	"seri": {"ad": "Seri", "acik": "Saldırı hızı +%20"},
	"agir": {"ad": "Savuran", "acik": "Daha uzağa iter, hasar +%10"},
	"keskin": {"ad": "Keskin", "acik": "Kritik şansı +%15"},
}

const SILAH_ADLARI := {
	"cekic": ["Tokmak", "Balyoz", "Örs Başı"],
	"yay": ["Kavis", "Çatal Yay", "Kanat Yay"],
	"kapak": ["Kapak", "Sini", "Bakır Kalkan"],
	"boru": ["Fişeklik", "Çifte Boru", "Havan"],
	"tabanca": ["Perçinci", "Çivici", "Zımba"],
	"ney": ["Ney", "Kaval", "Mey"],
	"zemberek": ["Zemberek", "Çift Yay", "Mekik Atar"],
	"simit": ["Simit", "Çıtır Halka", "Taş Simit"],
	"yatagan": ["Yatağan", "Pala", "Dalgalı Kılıç"],
	"usturlap": ["Usturlap", "Gök Halkası", "Yıldız Çarkı"],
}
const PUAN_ADI := ["Hasar", "Dayanıklılık", "Hız", "Yetenek"]

## Oda temizlenince çıkan üç seçenek buradan gelir; etkisi o tur boyunca sürer.
const NIMETLER := {
	"guc": {"ad": "Keskin Köz", "ikon": "kilic", "nadir": 0, "acik": "Hasar +%15"},
	"can": {"ad": "Kalın Palto", "ikon": "kalp", "nadir": 0, "acik": "En yüksek can +%20, hemen iyileşirsin"},
	"hiz": {"ad": "Tüy Çizme", "ikon": "kanat", "nadir": 0, "acik": "Yürüme hızı +%10"},
	"seri": {"ad": "Hızlı Eller", "ikon": "yumruk", "nadir": 0, "acik": "Saldırı hızı +%12"},
	"soguk": {"ad": "İç Ateşi", "ikon": "alev", "nadir": 0, "acik": "Üşüme, zehir, sıcak ve alarm yarı hızda dolar"},
	"altin": {"ad": "Bereket", "ikon": "para", "nadir": 0, "acik": "Bulduğun altın +%35"},
	"zirh": {"ad": "Demir Gömlek", "ikon": "kalkan", "nadir": 0, "acik": "Aldığın hasar -%12"},
	"beceri": {"ad": "Taze Nefes", "ikon": "ruzgar", "nadir": 1, "acik": "Beceri %18 daha çabuk dolar"},
	"ozel": {"ad": "Taşan Öfke", "ikon": "gunes", "nadir": 1, "acik": "Özel güç %30 daha hızlı dolar"},
	"kritik": {"ad": "Şahin Gözü", "ikon": "goz", "nadir": 1, "acik": "Kritik şansı +%10"},
	"emici": {"ad": "Can Suyu", "ikon": "damla", "nadir": 1, "acik": "Verdiğin hasarın %3'ü can olur"},
	"yakan": {"ad": "Kıvılcım", "ikon": "alev", "nadir": 1, "acik": "Vuruşların %20 ihtimalle yakar"},
	"ayaz": {"ad": "Don Nefesi", "ikon": "kar", "nadir": 1, "acik": "Vuruşların %25 ihtimalle yavaşlatır"},
	"kabuk": {"ad": "Buz Kabuğu", "ikon": "kalkan", "nadir": 1, "acik": "Her odada ilk darbe sana işlemez"},
	"dost": {"ad": "Sadık Dost", "ikon": "pati", "nadir": 1, "acik": "Evcil hayvanının hasarı +%60"},
	"patlak": {"ad": "Kor Kalp", "ikon": "bomba", "nadir": 2, "acik": "Yendiğin düşman patlayıp çevresine vurur"},
	"ruh": {"ad": "İkinci Şans", "ikon": "tuy", "nadir": 2, "acik": "Düşersen bir kez canının yarısıyla kalkarsın"},
	"firtina": {"ad": "Yıldırım Eli", "ikon": "simsek", "nadir": 2, "acik": "Her beşinci vuruş yakındaki iki düşmana sıçrar"},
}
const TEK_NIMET := ["kabuk", "ruh", "firtina", "patlak"]

## {olay, sayılar, altın ödülü (hedefe göre), elmas}
const GOREVLER := {
	"yen": {"yazi": "%d canavar yen", "hedef": [40, 80, 120], "altin": [90, 170, 260], "elmas": 0},
	"sarkit": {"yazi": "%d Sarkıt yen", "hedef": [10, 20], "altin": [90, 180], "elmas": 0},
	"kiragi": {"yazi": "%d Kırağı yen", "hedef": [10, 20], "altin": [90, 180], "elmas": 0},
	"uzak": {"yazi": "Ayaz dışındaki adalarda %d canavar yen", "hedef": [40, 80], "altin": [160, 320], "elmas": 0},
	"azgin": {"yazi": "%d azgın canavar yen", "hedef": [3, 6], "altin": [0, 0], "elmas": 3},
	"boss": {"yazi": "%d boss yen", "hedef": [1, 3], "altin": [120, 320], "elmas": 2},
	"sandik": {"yazi": "%d sandık aç", "hedef": [2, 4], "altin": [100, 200], "elmas": 0},
	"mangal": {"yazi": "%d mangal yak", "hedef": [6, 12], "altin": [80, 150], "elmas": 0},
	"ozel": {"yazi": "Özel gücünü %d kez kullan", "hedef": [4, 8], "altin": [90, 170], "elmas": 0},
	"seri": {"yazi": "%d vuruşluk seri yap", "hedef": [40, 80], "altin": [110, 220], "elmas": 0},
	"temiz": {"yazi": "%d odayı hasar almadan bitir", "hedef": [1, 3], "altin": [120, 0], "elmas": 3},
	"altin": {"yazi": "Zindanda %d altın topla", "hedef": [250, 500], "altin": [100, 190], "elmas": 0},
}

const KUTU_FIYATI := 120  # altın
const ELMAS_KUTU := 8  # elmas

## Evcil hayvanlar marketten elmasla alınır, kahramanın yanında savaşır.
const HAYVANLAR := {
	"comar": {"ad": "Çomar", "tur": "Çoban köpeği yavrusu", "fiyat": 12, "hasar": 8.0, "sure": 0.75, "renk": Color("e6c08a"), "acik": "Düşmana atılıp ısırır, ısırdığını yavaşlatır."},
	"topuz": {"ad": "Topuz", "tur": "Topuz kuyruklu yavru dinozor", "fiyat": 20, "hasar": 17.0, "sure": 2.1, "renk": Color("4fb8a0"), "acik": "Kuyruğunu savurup çevresindekileri sersemletir."},
	"isil": {"ad": "Işıl", "tur": "Fener böceği", "fiyat": 25, "hasar": 6.0, "sure": 1.6, "renk": Color("fff07a"), "acik": "Yanında uçar, seni ısıtır, canını yavaşça doldurur."},
	"kul": {"ad": "Kül", "tur": "Yavru ejderha", "fiyat": 40, "hasar": 12.0, "sure": 1.0, "renk": Color("ef6f4d"), "acik": "Havadan ateş topu atar, vurduğunu yakar."},
}
const SATIS := [12, 30, 75, 180]

static func baslangic_silahi(tip: String) -> Dictionary:
	return {"id": 0, "tip": tip, "ad": "Çırak " + SILAH_ADLARI[tip][0], "bicim": 0, "nadirlik": 0, "guc": 1.0, "ozellikler": []}

## Rastgele silah üretir. sans: 0 normal, 1 boss sandığı gibi daha iyi kaynaklar.
static func silah_uret(rng: RandomNumberGenerator, tip: String, bolum: int, sans: int) -> Dictionary:
	var z := rng.randf()
	var n := 0
	if sans == 0:
		n = 3 if z < 0.03 else (2 if z < 0.14 else (1 if z < 0.46 else 0))
	else:
		n = 3 if z < 0.09 else (2 if z < 0.38 else 1)
	var havuz: Array = OZELLIKLER.keys()
	var oz: Array = []
	for i in [0, 1, 1, 2][n]:
		oz.append(havuz.pop_at(rng.randi() % havuz.size()))
	var bicim := rng.randi() % 3
	var ad: String = SILAH_ADLARI[tip][bicim]
	if not oz.is_empty():
		ad = OZELLIKLER[oz[0]].ad + " " + ad
	var guc: float = NADIRLIK[n].guc * rng.randf_range(0.95, 1.12) * (1.0 + 0.12 * (bolum - 1))
	return Gelisim.silah_tamamla({"id": 0, "tip": tip, "ad": ad, "bicim": bicim, "nadirlik": n, "guc": snappedf(guc, 0.01), "ozellikler": oz}, rng)

## Zorluk eğrisi: adanın tabanı + bölüm (1-9), sonsuz modda büyümeye devam eder.
## Can neredeyse doğrusal artar; hasar ortada hızlanıp sonda yavaşlar ki son ada aniden duvar olmasın.
const ZOR_HASAR := [1.0, 1.36, 1.8, 2.3, 2.8, 3.2, 3.5, 3.7, 3.85]

static func zor_can(zor: int, bolum: int) -> float:
	return (1.0 + 0.52 * (zor - 1)) * pow(1.13, maxi(0, bolum - 3))

static func zor_hasar(zor: int, bolum: int) -> float:
	var n := ZOR_HASAR.size()
	return (ZOR_HASAR[mini(zor, n) - 1] + 0.2 * maxi(0, zor - n)) * pow(1.09, maxi(0, bolum - 3))

static func gereken_xp(seviye: int) -> int:
	return int(40 * pow(seviye, 1.35))

static func seviye_carpani(seviye: int) -> float:
	return 1.0 + 0.08 * (seviye - 1)
