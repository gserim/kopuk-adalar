# Geliştirme notları ve devam rehberi

Bu dosya, projeye yeni bir sohbette veya başka bir bilgisayarda devam ederken baştan anlatmamak için yazıldı. Son durum: **0.10.0**, 28 Aralık 2026.

## Proje kuralları

- Oyun özgündür. Tür olarak iş birliğine dayalı hack-and-slash zindan oyunlarından esinlenir, ama isim, karakter, harita, çizim, ses ve müzik hiçbir oyundan kopyalanmaz.
- Hazır varlık eklenmez; modeller, simgeler ve sesler kodla üretilir. Böylece ileride satışta lisans sorunu olmaz.
- Para birimleri yalnızca oyun içidir (altın, elmas). Gerçek para yok.
- Kod ve kaynak yazılar Türkçe, çeviriler `dil_*.gd` tablolarında. Değişken adları Türkçe karaktersiz yazılır (`dusman`, `kahraman`).
- Commit'ler yalnızca proje sahibinin adıyla atılır, ortak yazar satırı eklenmez.
- Motor sürümü 4.4.1, işleyici `gl_compatibility` (eski ekran kartları için).

## Dosyalar

| Dosya | Görevi |
|---|---|
| `ana.tscn`, `scripts/ana.gd` | Giriş noktası, ekranlar arası geçiş |
| `scripts/veri.gd` | **Bütün sayılar ve içerik:** kahramanlar, fiyatlar, canavarlar, adalar (renk, ışık, hava, kural), silahlar, nimetler, görevler, hayvanlar |
| `scripts/kayit.gd` | Kayıt (`user://kayit.json`), görevler, kahraman ve ada açma |
| `scripts/ses.gd` | Efekt, ortam sesi, müzik geçişi |
| `scripts/zindan_uret.gd` | Rastgele zindan üretimi |
| `scripts/zindan.gd` | **Oynanış:** oyuncu, saldırılar, beceriler, hayvanlar, mermiler, etkiler, odalar, Ayaz'ın sıradan canavarları |
| `scripts/canavar.gd` | Eğrelti, Kızıltoprak ve Demirkale canavarları |
| `scripts/boss.gd` | Dört boss: üç evre, zırh, açık verme, saldırılar ve yerdeki `tehlike` uyarıları |
| `scripts/vurus.gd` | Vuruş hissi: kıvılcım, duraklama, kritik ve ağır vuruş, ölünce dağılma (düz veri) |
| `scripts/dovus_gorunum.gd` | Boss duruşları, uyarılar, vuruş parlaması, dağılan gövdeler ve evre ışığının 3B çizimi |
| `scripts/ogretici.gd` | Ayaz 1'deki tek seferlik ipuçları (`Kayit.veri.ogretici`) |
| `scripts/odalar.gd` | Özel odaların kuralları: tüccar, lanet, tuzak, savunma, gizli oda, ara boss, yol ayrımı, dalga düzeni |
| `scripts/canavar2.gd` | Adaların ikinci canavarları ve ara boss'lar |
| `scripts/gorunum_oda.gd`, `hud_oda.gd` | Özel odaların 3B görüntüsü ile pencere ve göstergeleri |
| `scripts/figur2.gd` | İkinci canavarların, ara boss'ların ve tüccarın modelleri ile duruşları |
| `scripts/gorunum.gd` | Zindanın 3B sahnesi: zemin, duvar, dekor, hava, animasyon, etkiler |
| `scripts/figur.gd` | Kahraman, canavar, hayvan ve silah modelleri ile kahraman animasyonları |
| `scripts/kalip.gd` | Basit şekillerden tek model kuran yardımcı |
| `scripts/doku.gd`, `golge/` | Açılışta üretilen gürültü dokuları ve shader'lar |
| `scripts/harita.gd` | Giriş ekranı ve 3B dünya haritası |
| `scripts/kahramanlar.gd`, `market.gd`, `hud.gd`, `arayuz.gd`, `portre.gd` | Ekranlar ve ortak arayüz |
| `scripts/cizim.gd`, `ikon.gd` | 2B çizimler: silah kartı, sandık, simgeler |
| `araclar/ses_uret.py` | Bütün ses ve müzikleri üretir (`python3 araclar/ses_uret.py`, numpy ister) |
| `test/oto_test.gd`, `oto_oda.gd` | Oyunu kendi kendine oynatan bot, özel odalardaki davranışı |
| `scripts/veri_gelisim.gd` | **Kalıcı gelişim verisi ve denge sabitleri** (`Gelisim`): demirci, iksir, hayvan seviyesi, yetenek ağacı, efsaneler |
| `scripts/gelisim_etki.gd`, `gelisim_gorunum.gd` | Bunların zindandaki kuralları (`GelisimEtki`) ve 3B görüntüsü (`GelisimGorunum`) |
| `scripts/kamp.gd`, `kamp_model.gd` | Yürünen kamp, istasyonlar, kamp halkı ve yapı modelleri |
| `scripts/gelisim_ekrani.gd` | `demirci.gd`, `iksir.gd`, `hayvan_ekrani.gd`, `yetenek.gd` ekranlarının ortak gövdesi |
| `araclar/ses_kamp.py` | Kamp müziği ve gelişim sesleri (yardımcıları `ses_uret.py`'den alır) |
| `test/test_gelisim.gd` | Gelişim ve kampın otomatik denemeleri, denge ölçümü |
| `test/test_oda.gd` | Zindan üretimi fuzz testi, oda ve canavar görüntüleri |

## Bilinmesi gereken yapı

- **Oynanış ve görüntü ayrı.** `zindan.gd` iki boyutlu bir düzlemde, piksel birimiyle çalışır (bir kare 64 piksel). `gorunum.gd` bunu 3B'ye yansıtır: 64 piksel 1 birim, oyundaki (x, y) sahnede (x, z).
- **Oyuncular yalnızca `girdi` sözlüğüyle yönetilir** (yön, nisan, saldir, beceri, ozel, kac, etkiles). `oyuncular` bir dizi; birlikte oyunda aynı girdi ağdan gelir. HUD, kamera ve pencereler `z.ben()` ile bu bilgisayardaki oyuncuya bakar.
- **Fizik motoru kullanılmıyor.** Çarpışma `_sigar` ve `yurut` ile kare ızgarada yapılır.
- **Zorluk:** `zor = adanın tabanı + bölüm`. Tabanlar Ayaz 0, Eğrelti 2, Kızıltoprak 4, Demirkale 6. Can ve hasar `Veri.zor_can` ve `Veri.zor_hasar` eğrilerinden gelir, boss canı ayrıca `Boss.can_carpani` ile artar; üçüncü bölümden sonrası sonsuz moddur.
- **Boss evreleri:** can %66 ve %33'e inince boss `evre` durumuna geçer (2 sn dokunulmaz), sonra `Boss.EVRE` içindeki yeni saldırıyı yapar ve zırh kuşanır. Zırh hasarın çoğunu emer; `Boss.ACIK` durumlarında (sersem, yorgun, saplandı) daha çabuk kırılır, kırılınca boss sersemler ve kalp düşer. Çok hızlı eriyen boss'a direnç uygulanır (`DIRENC_HIZ`), böylece güçlü kahraman evreleri atlayamaz.
- **Yerdeki tehlike:** yeni saldırılar `Boss.tehlike(z, d, {...})` ile daire, halka, şerit ya da dilim uyarısı koyar. Görüntü, hasar ve botun kaçışı aynı veriden (`Boss.icinde`) çalışır; `t` eksi başlarsa uyarı o kadar geç çıkar.
- **Ada tehlikesi** kodda her adada `soguk` adıyla tutulur (soğuk, zehir, sıcak, alarm). Azaltan kaynak `mangallar` listesindedir (mangal, çiçek, testi, çan).
- **`KAYGAN` karesi** adaya göre değişir: buz, bataklık, bataksı kum, dikenli ızgara.
- **Görüntü düğümleri** oyun nesnesinin `_n` alanında saklanır; nesne listeden çıkınca düğüm kendiliğinden silinir.

## Kamp ve kalıcı gelişim

- **Denge** tek yerde: `veri_gelisim.gd` başındaki sabitler. `ETKI_CARPAN` yetenek ve efsanelerin doğurduğu bütün ek hasarı birden ayarlar; `ARTI_GUC`, `KOL_HASAR`, `KOK_CAN`, `HAYVAN_HASAR` ile iksirlerin `deger` alanı öbürleri.
- **Zindana bağlantı** yalnızca `GelisimEtki.xxx(self, ...)` çağrılarıdır. Durum `Oyuncu.yet` (öğrenilen düğümler), `gel` (sayaçlar; `_t` ile bitenler kendiliğinden azalır), `kemer`, `iksir_t`; `Dusman.gel`; `Hayvan.seviye`, `gel` alanlarında düz değerlerle durur. Yeni etki türleri `g_` ile başlar (`g_alan`, `g_patlama`, `g_yorunge`).
- Yetenekten doğan ek vuruşlar (`_vur`, `_patlat`, `"ek": true` mermiler) yeni etki doğurmaz ve özel gücü doldurmaz.
- **Yetenek puanı** saklanmaz, `seviye - 1 - harcanan` ile bulunur; eski kayıtlar puanlarını böyle alır.
- **Artılı silah:** `guc` güncel güçtür, `ham` ilk güç, `arti` 0-10. Kayıt açılırken `guc` yeniden hesaplanır, yani `ARTI_GUC` değişirse eski silahlar da uyar.
- **Yeni düğüm:** `AGAC`'a satır, `gelisim_etki.gd`'ye uygulama, `test_gelisim.gd` `_yetenek` listesine deneme (denenmeyen düğüm testte hata verir). Efsaneler de aynı.
- **Kampa istasyon eklemek:** `kamp.gd` `ISTASYONLAR`'a satır ya da `ek_istasyonlar.append({...})`. `ekran` boşsa yalnızca konuşur (`sozler`), `kur` ile kendi modelini koyabilir. Boş arsalar `BOS_YERLER`.
- Test: `--test modul=test_gelisim kisim=veri,kayit,iksir,yetenek,efsane,hayvan,kamp` (`--headless` ile çalışır), `kisim=ekran cikti=/klasor` görüntü alır, `kisim=guc [tek=1|ayri=1] [kahramanlar=toka,fitil]` güç kazancını ölçer. Bota gelişim vermek için: `gelisim=1 arti=6 efsane=dag_deviren hayvan=kul hsev=8`.

## Özel odalar

- **Üretim:** `ZindanUret._plan` bölümün oda sırasını verir. Dizi içindeki iki tür yol ayrımıdır; 2x2 karelik blokta yan yana kurulur, ikisi de aynı odada birleşir. `Oda.es` öbür seçenek, `Oda.kapi` komşuya göre kapı kareleri. Bir yana girilince öbürü göçer (`z.muhur`).
- **Gizli oda** kareleri baştan boş (duvar) durur, `u.gizli` içinde saklanır; duvar kırılınca `u.ac` açar, `gorunum_oda` o parselleri yeniden kurar.
- **Kurallar** `odalar.gd` içinde: `gir` (odaya giriş), `oda_isle` (oda sürerken), `isle` (her kare), `etkiles` (E). Durum `z` üzerinde: `koz`, `tuzak_d`, `tehlikeler`, `tuccarlar`, `lanetliler`, `lanetler`, `gizliler`, `tabelalar`, `muhur`.
- **Tehlikeler** (`z.tehlikeler`): `Odalar.serit` ve `Odalar.top` yerde uyarı gösterip vurur; ara boss'lar da kullanır.
- **Savunma:** canavarın hedefini `Odalar.hedef` seçer. Korunan nesne, canavar kodunu değiştirmemek için `z.koz_o` adlı yalancı bir oyuncuyla hedef gösterilir; ona gelen hasar `oyuncu_vur` içinden `z.koz`'a gider.
- **Yeni oda türü:** `ZindanUret._plan` ve boyu (`_oy`), `Odalar.TURLER`, `gir`, `oda_isle`, `HudOda.ikon`, botta `oto_oda.gd`.
- Görev ve başarım için `Kayit.olay` adları: `savunma`, `tuzak`, `araboss`, `gizli`, `lanet`, `tuccar`.

## Yeni içerik eklemek

- **Kahraman:** `veri.gd` (KAHRAMANLAR, gerekiyorsa SILAH_ADLARI), `figur.gd` (`_id()` modeli, `silah_kalibi`, `kahraman_anim`), `zindan.gd` (`_saldiri`, `_beceri`, `_ozel`), `ikon.gd` (BECERI), yeni silah tipiyse `cizim.gd` ve `arayuz.gd`.
- **Canavar:** `veri.gd` (DUSMANLAR ve adanın `havuz` listesi), `figur.gd` (`_id()`), `canavar.gd` (`isle`), `gorunum.gd` (`_yeni_canavar`), sesi `v_id`. Yerdeki saldırı uyarısı `d.isaret` ile verilir. Destekçi ya da tuzakçı türler `canavar2.gd`, `figur2.gd` ve adanın `havuz2` listesine gider; `en_cok` aynı anda kaç tane çıkacağını sınırlar.
- **Ada:** `veri.gd` (BOLGELER, `tema`), `gorunum.gd` (duvar ve dekor modelleri), `harita.gd` (`_ada`), müzik ve ortam sesi.
- **Ses:** `ses_uret.py`'ye ekle, betiği çalıştır, adını `ses.gd` içindeki `EFEKT` listesine yaz.

## Test

Bot, `=` ile verilen ayarlarla bir bölümü oynar ve `SONUC` satırı yazar:

```
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 -- --test bolge=egrelti kahraman=toka bolum=1 seviye=9 guc=1.5 tohum=5 hayvan=comar
```

- `cikti=/klasor` ekran görüntüsü de kaydeder. Bunun için `--headless` yerine `--rendering-driver opengl3` kullan.
- `modul=test_boss` dört boss'u üç evrede dener, bütün saldırıların çıktığına bakar (`boss=kum_ana`, `cikti=` ile görüntü).
- `modul=test_boss_sure kahraman=yelda` 12 boss'un süresini ve yenen hasarı ölçer (`bolge=`, `tekrar=`, `neden=1`).
- `modul=test_ogretici` öğreticiyi botla dener.
- `test/sefer.sh <godot> <kahraman>` bütün oyunu tek kayıtla oynar; `yenen=odalar+boss` en yüksek canın katı olarak yenen hasardır.
- `ekran=1` bütün menülerin görüntüsünü alır (yanında `cikti` ister, `--fixed-fps` istemez).
- `girdi=1` gerçek klavye, fare, market, kilit ve harita akışını dener. Ekran ister, `--headless` ile çalışmaz.
- `modul=test_oda` zindan üretimini dener (`adet=600` tohum). `kisim=model` yeni figürleri, `kisim=foto ada=ayaz tur=tuzak` bir oda türünü görüntüler (yanında `cikti`, opengl3 ve `--fixed-fps 60`).
- `iz=1` bot takılınca bakmak için beş saniyede bir durum yazar.
- Test gerçek kaydın üzerine yazmaz.

Üç evreli boss'lardan sonraki seferde Toka 12 bölümü kayıpsız, Yelda 4 kayıpla (Kızıltoprak 1-3 ve Demirkale 3, hepsi ikinci denemede geçildi) bitirdi; boss'lar 35-73 saniye sürdü, Çark gibi çok güçlü kahramanlarda 26-47. Kabaca beklenen seviyeler: Ayaz 1-9, Eğrelti 9-14, Kızıltoprak 14-18, Demirkale 18-23.

## Bilinen eksikler

- Windows sürümü üretildi ama geliştirme sırasında Windows'ta çalıştırılıp doğrulanmadı; geri bildirim bekleniyor.
- 0.5.1: eski kayıttan kalan "ses kapalı" ayarı sesi tamamen kesiyordu; düzeltildi, Ayarlar'a ses aç/kapat ve ses çıkışı seçimi eklendi.
- Seslerin seviyesi ölçüldü, kulakla ayarlanmadı.
- Oyun kolu, gerçek kolla değil yapay kol olaylarıyla denendi. Başarım ölçümü yazılımsal çizimle yapıldı, gerçek ekran kartında bakılmadı.
- Lisans henüz seçilmedi.

## Sıradaki adımlar

1. Oynayıp gelen geri bildirimle denge ve vuruş hissi ayarı.
2. **Birlikte oyunu iki gerçek bilgisayarda denemek** (Windows, Wi-Fi, güvenlik duvarı); kod tarafı hazır, aşağıdaki bölüme bak.
3. PLAN.md içindeki altı aşama bitti; yeni içerik fikirleri oynayanların yorumundan sonra.
4. Steam başvurusu: `yayin/KONTROL_LISTESI.md`.

Uzun vadeli plan ve ortak kurallar: [PLAN.md](PLAN.md)

## Hikâye, başarım, kostüm, zor mod, rekor (aşama 5)

| Dosya | Görevi |
|---|---|
| `scripts/veri_hikaye.gd`, `hikaye.gd` | Sahne yazıları, kahraman lafları, canavar günlüğü; sahneyi oynatan katman ve hangi sahnenin ne zaman çıkacağı (`hazir`, `sira`) |
| `scripts/kisiler.gd` | Oynanmayan kişilerin modelleri (Zarife, Küskün) |
| `scripts/gunluk.gd`, `basarim_ekrani.gd` | Günlük ekranı: hikâye, canavarlar, başarımlar, rekorlar |
| `scripts/basarim.gd` | Başarım listesi ve sayımı; `Kayit.olay` her olayı buraya da geçirir |
| `scripts/kostum.gd`, `kostum_ekrani.gd` | Kostüm verisi ve model değişikliği; seçme penceresi |
| `scripts/zor.gd`, `zor_gorunum.gd` | Zor mod ve sonsuz mod koşulları; kurallar ile görüntü ayrı |
| `scripts/rekor.gd`, `kosu.gd` | Rekorlar; bir bölümün istatistikleri ve zindanın çağırdığı bağlantılar |
| `scripts/bildirim.gd`, `harita_ek.gd`, `ikon_ek.gd` | Başarım bildirimi ve laf balonu; haritadaki ekler; yeni simgeler |

- **Hikâyenin özeti:** Tek toprak olan Bitişik, "çorbaya nane konur mu" kavgasında kimse özür dilemeyince dörde bölündü. Dört özür mektubunu birer boss tutuyor. Söylenmeyen lafları yiyen Küskün adlı bulut bundan büyüdü. Son mektupta Zarife naneyi kendisinin koyduğunu söyleyip özür dileyince Küskün küçülür, yuttuğu küslükleri bırakır ve zor mod açılır.
- **Yeni canavar:** `KAYITLAR` içine bir satır yaz; yoksa genel bir not görünür. Günlük listesi `DUSMANLAR`'dan kendiliğinden kurulur. Hiçbir adanın havuzunda olmayan canavara `"ada": "kizil"` yazılırsa o adanın altında çıkar.
- **Yeni kostüm:** `Kostum.LISTE` (renk eşlemesi `eski: yeni`, `sil` ile parça çıkarma) ve ek parça için `_ek`.
- **Yeni koşul:** `Zor.KOSULLAR`, `ADA` ya da `ORTAK` listesi, kuralı `zor.gd`, görüntüsü `zor_gorunum.gd`. Düşmana özel durum `d.ek` sözlüğünde, oda durumu `z.kosul_d` içinde düz değerle durur.
- **Otomatik testte sahne çıkmaz** (`Kayit.yazma` kapalıyken); açmak için `Hikaye.zorla = true`.
- **Test:** `--test modul=test_uzun kisim=mantik` ekransız çalışır; `kisim=kostum,sahne,ekran,kosul cikti=/klasor` görüntü alır (`--fixed-fps 60` ister). Zor mod botu: `--test bolge=ayaz bolum=3 zor=1 ...`

## Yayın hazırlığı: kol, çeviri, ayarlar, başarım (aşama 6)

| Dosya | Görevi |
|---|---|
| `scripts/girdi.gd` | Tek girdi haritası (`EYLEM`), tuş atama, kolla nişan, tuş simgeleri. `Girdi.basili("ad")`, olay için `Girdi.mi(e, "ad")` |
| `scripts/odak.gd` | Kol ve ok tuşlarıyla menü gezinmesi, seçim çerçevesi, geri ve sekme düğmeleri, odak gidince mola |
| `scripts/dil.gd`, `dil_en*.gd` | Çeviri düzeni ve İngilizce tabloları |
| `scripts/ayarlar.gd`, `yapanlar.gd` | Sekmeli ayar penceresi; yapanlar ve lisanslar |
| `scripts/kalite.gd` | Kalite düzeyi, pencere, kare sınırı, uyarı renkleri, dekor parselleri, zindan ısıtması |
| `scripts/figur_birlesik.gd` | Figürün parçalarını tek ağda çizer (her parça bir kemik) |
| `test/test_yayin.gd`, `test_gorsel.gd` | Aşağıdaki denemeler; mağaza görselleri |
| `yayin/` | Steam metinleri, içerik anketi notları, kontrol listesi, görseller (pakete girmez) |

- **Yeni ekran kolla nasıl çalışır:** Kendiliğinden. `Odak` en üstteki tam ekran, `MOUSE_FILTER_STOP` katmanı bulur ve içindeki bütün düğme, sürgü ve yazı kutularında gezinir. Geri düğmesi için ekranda `geri` sinyali ya da `set_meta("geri", Callable)`, L1/R1 için `set_meta("sekme", func(yon))` yeter. Düğme olmayan seçilebilir şeye `set_meta("tikla", Callable)`, ilk seçime `set_meta("odak_ilk", true)`.
- **Yeni yazı nasıl çevrilir:** Kodda Türkçe yazılır, `dil_en*.gd` içine satır eklenir; biçimliyse kalıbın kendisi (`"Al (%d elmas)": "Buy (%d gems)"`). Label ve Button yazıları Godot'un çeviri düzeninden, çizilen yazılar `Cizim.yazi`den geçer. Genişlik ölçerken `Cizim.gen(yazi, boy)` kullan, yoksa Türkçesi ölçülür. "E: aç" gibi yazıların başındaki tuş güncel tuşun simgesine dönüşür.
- **Yeni ayar:** varsayılanı `Kayit.AYAR`, satırı `ayarlar.gd`.
- **Kayıt** geçici dosyaya yazılıp yer değiştirir, bir öncekisi `.yedek` olur; bozuk dosya `.bozuk` adıyla saklanır.
- **Geliştirici düğmesi** ("Deneme: bütün adalar") yalnızca `-- --gelistirici` ya da `--test` ile görünür.
- **Çizilen kutular** için `Arayuz.kutu_d` (önbellekli, değiştirme), düğme ve panel stilleri için `Arayuz.kutu`.
- **Etki düğümleri:** `_dugum(e, kur, "ad")` üçüncü değerle havuza girer; görünüşü renge bağlıysa rengi ada kat.

Denemeler (`--test modul=test_yayin kisim=...`):

- `ceviri` bütün kodu tarar, İngilizcesi olmayan yazıları listeler. `tur dil=en` bütün ekranları gezer, çalışırken karşılığı bulunamayanı yazar; `tasma=1` ekrandan taşanı bildirir, `cikti=/klasor` (opengl3) görüntü alır, `buyuk=1` büyük yazı, `kol=1` kol simgeleri.
- `kol` başlıktan bölüm sonuna kadar yalnızca kol olaylarıyla oynar. `kayit` bozuk kaydı kurtarmayı dener.
- `olcum` her adada, haritada ve kampta çizim çağrısı ile üçgeni (opengl3), ekransız çalışınca kare süresini ölçer.
- `test_gorsel` mağaza görsellerini üretir, `araclar/steam_gorsel.py` başlığı yazar.

Test'te dil Türkçedir; başka dil için `dil=en`.

## Birlikte oyun (aşama 3)

Aynı ağda 2-4 kişi. Oda sahibi zindanı yürütür; arkadaşlar yalnızca girdilerini yollar, gelen durumu çizer. Tek kişilikte `z.ag` null'dır, `Ag` düğümü hiç kurulmaz.

| Dosya | Görevi |
|---|---|
| `scripts/ag.gd` | Bağlantı (ENet, 28460), ağda oda arama (UDP yayını, 28471-28473), sürüm denetimi, girdi, hız ve boyut sınırları |
| `scripts/ag_kod.gd` | İkili kodlayıcı; yalnız düz değer taşır, bozuk veride `hata` bırakır |
| `scripts/ag_profil.gd` | Gelen kahraman bilgisini sınırlar, ondan "gölge kayıt" kurar |
| `scripts/ag_esit.gd` | Durum eşitleme: güvenli `olay` akışı, kaybolabilir `anlık` akış, ara değer ve kendi yürüyüşünü önceden hesaplama |
| `scripts/ortak.gd` | Kurallar ve **denge sabitleri**: ölçek (`OLCEK`), düşme ve kaldırma, hedef seçimi, ortak ödül, sözler |
| `scripts/hud_ortak.gd`, `ortak_gorunum.gd` | Takım kartları, isimler, oklar, pencerelerin sırası; düşen arkadaşın 3B görüntüsü |
| `scripts/lobi.gd` | Oda ekranı |

- **Yeni içerik eklerken** çoğu zaman ağ için iş yoktur: listelerdeki sözlüklerin ve `d.ek`'in bütün anahtarları kendiliğinden gider. Yeni bir *liste* `AgEsit.LISTELER`'e, `Oyuncu` ya da `Dusman`'a eklenen ve ekranda görünen yeni bir *alan* `OYUNCU_ALAN` / `DUSMAN_ALAN`'a yazılır. Her karede değişen ama görünmeyen anahtar `GIZLE`'ye girer. Alt çizgiyle başlayan anahtar hiç gitmez.
- **Kim adına:** Ödül, kese, kayıt ya da pencere işi `Ortak.gec(z, o)` ... `Ortak.don(z)` arasında yapılır. Arada `z.ben()`, `z.altin` ve `Kayit.veri` o oyuncunundur (arkadaş için gölge kayıt); kazandıkları kendi bilgisayarına haber verilir. `Ortak.paylasan(z, o)` ödülü alacakları döndürür. Tek kişilikte hepsi etkisizdir.
- **Duyuru:** `hud.duyuru` herkese, `hud.duyuru_kime(o, ...)` tek oyuncuya. Pencereden gelen istek `z.ag.sor([...])` ile oda sahibine gider, `Ag._istek_isle` işler.
- `z.durdu` birlikte oyunda "pencerem açık" demektir, oyunu durdurmaz. Vuruş duraklaması (`donma`) da yoktur.
- Rekorlar tek kişiliğe aittir. Sırası gelmemiş bölüme konuk gelen kazancını alır, ilerlemesi yazılmaz (`Ortak.ilerler`).
- Kayda eklenen: `coop: {ad, ip}`.
- Uyumsuz değişiklikte `Ag.PROTOKOL` artırılır; sürüm numarası ve içerik listeleri zaten karşılaştırılır.
- **Test:** `--test modul=test_coop kisim=mantik` (kurallar) ve `kisim=bozuk` (bozuk paketler) tek süreçte, `kisim=ekran cikti=/klasor hangi=lobi|oyun` görüntü. Ayrı süreçlerle bot oyunu ve konum karşılaştırması: `test/coop.sh <godot> 3 "kahraman=toka bolge=egrelti bolum=2 tohum=11 seviye=12 guc=2" "kahraman=nefes seviye=11" "kahraman=cark seviye=10"`; `VEKIL="kayip=0.05 gecikme=40 dalga=15"` kötü ağ taklidi, `cik=30` ya da `oldur=30` oyundan düşme.
