# Kopuk Adalar

Bulutların üstündeki dört adada geçen, 3 boyutlu ve minik karakterli bir zindan oyunu. Windows için Godot 4.4.1 ile geliştiriliyor. Sürüm: 0.10.0 (geliştirme aşamasında).

![Giriş](ekran/giris.jpg)

## Oyunda neler var

- **On kahraman.** Her birinin kendi silahı, becerisi ve özel gücü var. İkisi baştan açık, diğerleri altınla açılıyor.
- **Dört ada.** Ayaz, Eğrelti, Kızıltoprak ve Demirkale. Her adanın kendi canavarları, boss'u, tehlikesi, müziği ve sonsuz modu var.
- **Her girişte yeni zindan.** Odalar rastgele kuruluyor, savaş odalarından sonra üç güçten biri seçiliyor.
- **Dört evcil hayvan.** Elmasla alınıyor, kahramanın yanında savaşıyor.
- **Birlikte oyun.** Aynı ağdaki 2-4 bilgisayar tek zindanda; düşen arkadaşını kaldır, herkes kendi ödülünü alsın. İnternet ve hesap gerekmez.
- **Yürünen kamp.** Demirci, iksirci, hayvan bakıcısı, çerçi ve ateş başındaki ekibin; adaları bitirdikçe şenlenir.
- **Kalıcı gelişim.** Her kahramana özel yetenek ağacı, +10'a kadar dövülen silahlar, 20 efsane etkisi, iksirler, büyüyen hayvanlar.
- **Silahlar, kutular, görevler ve vuruş serisi.** Hepsi oyun içi altın ve elmasla; gerçek para yok.

| | |
|---|---|
| ![Harita](ekran/harita.jpg) | ![Eğrelti](ekran/egrelti.jpg) |
| ![Kızıltoprak](ekran/kiziltoprak.jpg) | ![Demirkale](ekran/demirkale.jpg) |

## Tuşlar

| Klavye ve fare | Oyun kolu | İş |
|---|---|---|
| WASD veya ok tuşları | Sol çubuk | Yürü |
| Fare | Sağ çubuk (bırakınca yakındaki düşman) | Nişan al |
| Sol tık | Sol düğme, R2 | Saldır |
| Sağ tık | Sağ düğme, L2 | Beceri |
| Q | Üst düğme | Özel güç |
| Boşluk | Alt düğme, L1 | Kaçın |
| E | R1, yön yukarı | Sandık aç, bölümü bitir, kampta konuş |
| 1, 2 | Yön sol, yön sağ | Kemerdeki iksiri iç |
| 1, 2, 3 | Gezin, alt düğme | Oda sonrası güç seç |
| E basılı, V | R1 basılı, yön aşağı | Birlikte oyunda: düşen arkadaşını kaldır, kısa söz söyle |
| Esc | Başlat | Mola |
| F11 | | Tam ekran |

Tuşlar Ayarlar > Tuşlar sayfasından değiştirilir. Oyun Türkçe ve İngilizcedir; dil ilk açılışta işletim sisteminden alınır.

## Çalıştırmak

1. [Godot 4.4.1](https://godotengine.org/download/archive/4.4.1-stable/) (standart sürüm, .NET değil) indir.
2. Godot'ta "Import" ile bu klasördeki `project.godot` dosyasını aç. İlk açılışta sesleri içe aktarması kısa sürer.
3. F5 ile çalıştır.

Windows için `.exe` çıkarmak: Editor > Manage Export Templates ile 4.4.1 şablonlarını kur, sonra Project > Export > Windows > Export Project. Ayarlar `export_presets.cfg` içinde hazır.

## İçerik

Modeller, çizimler, arayüz simgeleri, sesler ve müzik bu proje için kodla üretildi. Hazır resim, model, ses veya eklenti kullanılmıyor.

Lisans metinleri oyunda Ayarlar > Yapanlar içindedir. Steam sayfası taslakları `yayin/` klasöründe.

Kod yapısı ve geliştirme notları için [DEVAM.md](DEVAM.md) dosyasına bak.
