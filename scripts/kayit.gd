extends Node
## Kalıcı ilerleme: altın, kahraman seviyeleri, çantadaki silahlar, açılan bölümler.

const YOL := "user://kayit.json"
var yol := YOL  # denemeler başka dosya kullanır
var kurtarildi := ""  # açılışta kayıt bozuk çıktıysa ne yapıldığı: "yedek" ya da "sifir"
var veri := {}
var yazma := true  # otomatik testte gerçek kaydın üzerine yazılmasın diye kapatılır

func _ready() -> void:
	yukle()

func yukle() -> void:
	veri = _bos()
	var v = _oku()
	if v != null:
		if v is Dictionary:
			veri.merge(v, true)
			veri.kahramanlar.merge(_bos().kahramanlar)
			veri.ayar.merge(_bos().ayar)
			if int(v.get("ses_surum", 0)) < 1:  # eski sürümde kapatılan sesin geri açma düğmesi kalmamıştı
				veri.ses = true
			Gelisim.kayit_onar(veri)
			if not veri.derinlik is Dictionary:
				veri.derinlik = {"ayaz": int(veri.derinlik)}
			if not v.has("acik"):  # önceki sürümde oynanmış kahramanlar açık kalsın
				for id in veri.kahramanlar:
					var q: Dictionary = veri.kahramanlar[id]
					if not veri.acik.has(id) and (int(q.seviye) > 1 or int(q.xp) > 0 or int(q.silah) > 0 or id == veri.secili):
						veri.acik.append(id)
			if not Veri.KAHRAMANLAR.has(veri.secili):
				veri.secili = "toka"
			if not v.has("hikaye"):
				Hikaye.eski_kayit()
	veri.ses_surum = 1
	if not gelistirici():  # deneme düğmesi yalnızca geliştirme içindir; ilerlemeye dokunmadan normal kilitlere döner
		veri.hepsi_acik = false
	if not veri.ayar.has("kalite"):  # eski "yüksek grafik" ayarı
		veri.ayar.kalite = 2 if veri.ayar.yuksek else 0
	veri.ayar.merge(AYAR.duplicate(true))
	gorev_tamamla_listesi()

## Sonradan eklenen ayarlar ve varsayılanları. dil "" işletim sisteminin dilidir, kare 0 sınırsızdır.
const AYAR := {"dil": "", "yazi_boyu": 0, "uyari_rengi": false, "saldiri_kilidi": false, "olcek": 1.0, "kare": 0, "vsync": true, "tam_ekran": false, "tuslar": {}, "cubuk_ters": false}

static var normal_say := false  # test: geliştirici bayrağı yokmuş gibi davran
static func gelistirici() -> bool:
	if normal_say:
		return false
	var a := OS.get_cmdline_user_args() + OS.get_cmdline_args()
	return a.has("--test") or a.has("--gelistirici")

# ---------- dosya ----------
## Kayıt önce geçici dosyaya yazılır, sonra adı değiştirilir; yazarken elektrik kesilse bile eski kayıt durur.
## Bir önceki kayıt .yedek olarak saklanır ve asıl dosya bozuksa ondan dönülür.
var _saglam := false  # diskteki asıl dosya okunabilir durumda mı (bozuk dosya yedeğin üstüne taşınmasın)

static func _coz(yer: String):
	if not FileAccess.file_exists(yer):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(yer)) != OK or not j.data is Dictionary:
		return null
	var v: Dictionary = j.data
	var sayi := [TYPE_FLOAT, TYPE_INT]
	if not v.get("kahramanlar") is Dictionary or not v.get("canta", []) is Array or not v.get("ayar", {}) is Dictionary or not typeof(v.get("altin", 0)) in sayi:
		return null
	return v

func _oku():
	kurtarildi = ""
	var v = _coz(yol)
	_saglam = v != null
	if v != null or (not FileAccess.file_exists(yol) and not FileAccess.file_exists(yol + ".yedek")):
		return v
	v = _coz(yol + ".yedek")
	kurtarildi = "yedek" if v != null else "sifir"
	if FileAccess.file_exists(yol):  # bozuk dosya elle bakılabilsin diye saklanır
		DirAccess.copy_absolute(yol, yol + ".bozuk")
	return v

func _bos() -> Dictionary:
	var k := {}
	for id in Veri.KAHRAMANLAR:
		k[id] = {"seviye": 1, "xp": 0, "silah": 0}
	return {"altin": 0, "secili": "toka", "kahramanlar": k, "canta": [], "elmas": 15, "hayvanlar": [], "hayvan": "", "ilk_boss": {}, "sayac": 0, "acilan": {"ayaz": 1}, "ses": true, "ses_surum": 0,
		"acik": ["toka", "yelda"], "gorevler": [], "derinlik": {}, "hepsi_acik": false,
		"ogretici": [], "kostumler": [], "kostum": {}, "hikaye": [], "hikaye_yeni": [], "canavar": {}, "basarim": {"sayac": {}, "bitti": [], "alinan": []}, "zor_acilan": {}, "rekor": {}, "coop": {"ad": "", "ip": ""},
		"ayar": {"muzik": 0.8, "efekt": 0.9, "sarsinti": true, "yuksek": true}.merged(AYAR.duplicate(true))}.merged(Gelisim.bos_kayit())

func kaydet() -> void:
	if not yazma:
		return
	var gecici := yol + ".gecici"
	var yazi := JSON.stringify(veri)
	var f := FileAccess.open(gecici, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(yazi)
	f.flush()
	var olmadi := f.get_error() != OK
	f.close()
	if olmadi or FileAccess.get_file_as_string(gecici).length() != yazi.length():  # disk dolu olabilir: eskisi kalsın
		DirAccess.remove_absolute(gecici)
		return
	if _saglam and FileAccess.file_exists(yol):
		DirAccess.rename_absolute(yol, yol + ".yedek")
	if DirAccess.rename_absolute(gecici, yol) == OK:
		_saglam = true

func kahraman(id: String) -> Dictionary:
	return veri.kahramanlar[id]

func silah_ekle(s: Dictionary) -> void:
	veri.sayac = int(veri.sayac) + 1
	s.id = veri.sayac
	veri.canta.append(s)
	kaydet()

func silahi(id: String) -> Dictionary:
	var sid := int(kahraman(id).silah)
	for s in veri.canta:
		if int(s.id) == sid:
			return s
	return Veri.baslangic_silahi(Veri.KAHRAMANLAR[id].silah_tipi)

func kusan(id: String, sid: int) -> void:
	kahraman(id).silah = sid
	kaydet()

func sat(sid: int) -> void:
	for i in veri.canta.size():
		if int(veri.canta[i].id) == sid:
			veri.altin = int(veri.altin) + Gelisim.satis_fiyati(veri.canta[i])
			veri.canta.remove_at(i)
			break
	kaydet()

## Tecrübe ekler, kaç seviye atlandığını döndürür.
func xp_ekle(id: String, miktar: int) -> int:
	var k := kahraman(id)
	k.xp = int(k.xp) + miktar
	var atlanan := 0
	while int(k.xp) >= Veri.gereken_xp(int(k.seviye)):
		k.xp = int(k.xp) - Veri.gereken_xp(int(k.seviye))
		k.seviye = int(k.seviye) + 1
		atlanan += 1
	return atlanan

# ---------- görevler ----------
signal gorev_bitti(yazi: String)

func gorev_tamamla_listesi() -> void:
	while veri.gorevler.size() < 3:
		var aday: Array = Veri.GOREVLER.keys().filter(func(q): return not veri.gorevler.any(func(g): return g.olay == q) and (q != "uzak" or bolge_acik("egrelti")))
		var olay: String = aday[randi() % aday.size()]
		var d: Dictionary = Veri.GOREVLER[olay]
		var i := randi() % (d.hedef as Array).size()
		veri.gorevler.append({"olay": olay, "hedef": d.hedef[i], "sayi": 0, "altin": d.altin[i], "elmas": d.elmas})

func gorev_yazisi(g: Dictionary) -> String:
	return Veri.GOREVLER[g.olay].yazi % int(g.hedef)

## en_cok: sayı biriktirmek yerine en yüksek değeri tutar (seri gibi).
func olay(ad: String, n := 1, en_cok := false) -> void:
	if Ag.simde and Ag.kayit_olayi(ad, n, en_cok):  # birlikte oyunda arkadaşın kendi kaydına gider
		return
	Basarim.olay(ad, n, en_cok)
	for g in veri.gorevler:
		if g.olay == ad and int(g.sayi) < int(g.hedef):
			g.sayi = mini(int(g.hedef), maxi(int(g.sayi), n) if en_cok else int(g.sayi) + n)
			if int(g.sayi) >= int(g.hedef):
				gorev_bitti.emit(gorev_yazisi(g))

func gorev_al(i: int) -> void:
	var g: Dictionary = veri.gorevler[i]
	if int(g.sayi) < int(g.hedef):
		return
	veri.altin = int(veri.altin) + int(g.altin)
	veri.elmas = int(veri.elmas) + int(g.elmas)
	veri.gorevler.remove_at(i)
	gorev_tamamla_listesi()
	kaydet()

## Ada, bir önceki adanın son bölümü bitince açılır.
func bolge_acik(id: String) -> bool:
	var on: String = Veri.BOLGELER[id].onceki
	return on == "" or veri.hepsi_acik or int(veri.acilan.get(on, 1)) > int(Veri.BOLGELER[on].bolum_sayisi) or veri.ilk_boss.has("%s_%d" % [on, int(Veri.BOLGELER[on].bolum_sayisi)])

## Kutulardan çıkan silahların gücü, ulaşılan en zor bölüme göre artar.
func en_zor() -> int:
	var n := 1
	for id in Veri.BOLGELER:
		if bolge_acik(id) and (veri.acilan.has(id) or id == "ayaz"):
			n = maxi(n, int(Veri.BOLGELER[id].taban) + mini(3, int(veri.acilan.get(id, 1))))
	return n

func kahraman_ac(id: String) -> bool:
	var f: int = Veri.KAHRAMANLAR[id].fiyat
	if veri.acik.has(id) or int(veri.altin) < f:
		return false
	veri.altin = int(veri.altin) - f
	veri.acik.append(id)
	veri.secili = id
	kaydet()
	return true
