# Yayın kontrol listesi

Buradaki adımların çoğu hesap, kimlik, banka ya da sözleşme ister; yalnızca yayıncı yapabilir. Ücret ve süreler Steamworks belgelerinden alındı (Aralık 2026'da bakıldı), başvurmadan önce yeniden doğrula: [Steam Direct](https://partner.steamgames.com/steamdirect), [inceleme süreci](https://partner.steamgames.com/doc/store/Review_Process).

## Yalnızca senin yapabileceklerin

- [ ] Steamworks iş ortağı hesabı aç, sözleşmeleri oku ve imzala. Şahıs mı şirket mi olduğuna baştan karar ver; banka hesabının adı yasal kimliğindeki adla aynı olmalı.
- [ ] Ürün başına 100 dolar ücreti öde (Steam Cüzdanı ile ödenmez, iade edilmez; oyun en az 1.000 dolar düzeltilmiş brüt gelire ulaşınca geri kazanılır).
- [ ] Banka, vergi ve kimlik bilgilerini doldur. Doğrulama 15-30 gün sürebilir. Türkiye'deki vergi yükümlülüğünü bir mali müşavire sor.
- [ ] İçerik anketini doldur (`icerik_anketi.md` yardımcı olur), Almanya derecelendirme kuralını oku.
- [ ] Oyunun adının boşta olduğunu kontrol et: Steam araması, marka sorgusu (Türk Patent, EUIPO, USPTO).
- [ ] Kod deposunun lisansına karar ver. Ticari yayın düşünüyorsan açık depoda ne kalacağını şimdi belirle.
- [ ] Destek e-postası ve istersen web sayfası belirle.
- [ ] Fiyat ve indirim kararını ver.

## Süreler

- Ücret ödendikten sonra yayına en az 21 gün.
- "Yakında" sayfası yayından önce en az iki hafta herkese açık kalmalı.
- Mağaza sayfası ve derleme ayrı ayrı incelenir, 1-5 gün; sayfayı istediğin tarihten en az 7 iş günü önce gönder.

## Derleme

- [ ] `project.godot` içindeki `config/version` ile `export_presets.cfg` içindeki dosya ve ürün sürümünü birlikte artır.
- [ ] Exe simgesi ve bilgileri için Godot 4.4.1 rcedit ister (Editor Settings > Export > Windows > rcedit). Kurulu değilse dışa aktarma uyarı verir, simge ve bilgi eklenmez.
- [ ] Release olarak dışa aktar. `test/`, `araclar/`, `yayin/` ve `ekran/` paketin dışında kalır.
- [ ] Ayarlar'da "Deneme: bütün adalar" satırının görünmediğini kontrol et (yalnızca `--gelistirici` bayrağıyla çıkar).
- [ ] Temiz bir Windows'ta, gerçek ekran kartı ve gerçek oyun koluyla baştan sona dene. Bu geliştirme sırasında yapılamadı.
- [ ] İmzasız exe'de SmartScreen uyarısı çıkabilir; Steam üzerinden kurulunca genelde görülmez.
- [ ] Depo (depot) oluştur, SteamPipe ile yükle, varsayılan dala al, Steam'den en az beş dakika oyna.
- [ ] Steam Cloud istersen kayıt yeri: `%APPDATA%\Godot\app_userdata\Kopuk Adalar\kayit.json` (yanında `.yedek`). Auto-Cloud ile kod yazmadan eşitlenebilir.
- [ ] Steam başarımları istersen Steamworks SDK bağlantısı gerekir; oyunda şu an yalnızca kendi başarımları var. Bağlanmadan mağazada "Steam Başarımları" işaretleme.

## Mağaza sayfası

- [ ] Metinler: `magaza_tr.md`, `magaza_en.md`
- [ ] Görseller: `gorsel/` (boylar [mağaza](https://partner.steamgames.com/doc/store/assets/standard) ve [kitaplık](https://partner.steamgames.com/doc/store/assets/libraryassets) belgelerinden)

| Dosya | Steam'deki yeri |
|---|---|
| `baslik_920x430.png` | Header Capsule, Library Header |
| `kucuk_462x174.png` | Small Capsule |
| `ana_1232x706.png` | Main Capsule |
| `dikey_748x896.png` | Vertical Capsule |
| `kitaplik_600x900.png` | Library Capsule |
| `kitaplik_genis_3840x1240.jpg` | Library Hero (yazısız) |
| `kitaplik_logo_saydam.png` | Library Logo |
| `baslik_460x215.png` | Steam'in eski başlık boyu; başka siteler ve basın için |
| `oyun_tr/`, `oyun_en/` | Ekran görüntüleri, 1920x1080, en az 5 gerekir |

- [ ] Kapsüllerde oyunun adından başka yazı olmamalı; ödül, puan, indirim yazılmaz ([kurallar](https://partner.steamgames.com/doc/store/assets/rules)).
- [ ] Tanıtım videosu çek (oyunda video kaydı yok; OBS ile 1080p60).
- [ ] Kol desteğini "Full" değil, önce "Partial" işaretle: gerçek kolla deneyip yazı girişi gereken yer kalmadığından emin olunca yükselt.
