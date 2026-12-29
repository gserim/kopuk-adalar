# Geliştirme planı (0.6 - 1.0)

0.5.1 ölçümü (bot, tek kayıtla baştan sona): 12 bölüm 30-38 dakika; boss'lar 9-25 saniyede ölüyor; ilk 11 bölüm ilk denemede geçiliyor, Demirkale 3 aniden duvar oluyor; toplam 15-18 bin altın ve ~300 elmas kazanılıyor (bütün hayvanlar 97 elmas).

1. **Dövüş ve boss'lar:** üç evreli boss'lar, düzgün zorluk eğrisi, vuruş hissi, öğretici.
2. **Oda çeşitliliği:** tüccar, lanetli sandık, tuzaklı geçit, dalga savunması, gizli oda, ara boss, yol seçimi, ada başına iki yeni canavar.
3. **Co-op:** aynı ağda 2-4 kişi, düşeni kaldırma.
4. **Kamp ve gelişim:** yürünen kamp, demirci, iksir, hayvan seviyesi, yetenek ağacı, efsanevi silah etkileri.
5. **Uzun ömür:** hikâye, başarımlar, kostümler, zor mod, sonsuz mod rekorları.
6. **Yayın hazırlığı:** oyun kolu, İngilizce, performans, deneme düğmesinin kaldırılması, Steam metinleri.

## Ortak kurallar (her aşama uyar)

- **Özgünlük:** Hiçbir oyunun karakteri, adı, haritası, sesi veya görseli kopyalanmaz. Hazır varlık eklenmez; model, simge ve ses kodla üretilir. Gerçek para, günlük giriş baskısı veya kaçırma korkusu yaratan mekanik yok.
- **Yeni iş yeni dosyada:** Asıl kod kendi dosyalarında durur, ortak dosyalara (`zindan.gd`, `gorunum.gd`, `hud.gd`, `veri.gd`, `kayit.gd`, `harita.gd`, `figur.gd`, `test/oto_test.gd`) yalnızca küçük bağlantılar eklenir. Ortak dosyalar yeniden biçimlendirilmez, fonksiyonlar taşınmaz.
- **Oynanış ve görüntü ayrı:** Kurallar `z` (zindan) tarafında, 3B `gorunum` tarafında. Oynanış kodu sahne düğümüne dokunmaz.
- **Co-op'a uygun durum:** Zindan durumu `z` üzerindeki listelerde düz değerlerle (sayı, yazı, bool, Vector2, Color, dizi, sözlük) tutulur; görüntü düğümü yalnızca `_n` anahtarında durur. Lambda, düğüm veya sinyal saklanmaz. Oyuncuya özel şey `Oyuncu` alanında durur ve `z.oyuncular` üzerinde döngüyle işlenir; `z.ben()` yalnızca kamera, HUD ve pencere içindir.
- **Rastgelelik** zindanda `z.rng` ile yapılır.
- **Kayıt:** `kayit.gd` içindeki `_bos()` sözlüğüne yeni anahtar eklenir; eski kayıtlar bozulmadan açılmalı.
- **Yazılar Türkçe.** Ekrana çizilen her yazı `Cizim.yazi` veya `Arayuz.etiket/dugme` üzerinden geçer (çeviri buradan bağlanacak).
- **Performans:** Zayıf ekran kartı da hedef. Tekrarlayan nesne MultiMesh ile, ışık az ve `distance_fade` ile.
- **Kendi testi:** `test/<modul>.gd` içinde `func calis(t)`; `--test modul=<modul>` ile çalışır.
