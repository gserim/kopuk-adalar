class_name Ag
extends Node
## Birlikte oyun: aynı yerel ağdaki 2-4 bilgisayarı ENet ile bağlar. Oda sahibi zindanı yürütür, arkadaşlar yalnızca
## girdilerini yollar ve gelen durumu çizer. İnternet hizmeti ve hesap yoktur; yalnızca yerel adreslerle konuşur.
##
## Tek kişilik oyunda bu düğüm hiç kurulmaz (Ag.ben == null), zindanda z.ag da null kalır.
## ag_kod.gd: ikili kodlama, ag_profil.gd: gelen kahraman bilgisinin sınırları, ag_esit.gd: durum eşitleme,
## ortak.gd: birlikte oynama kuralları, lobi.gd: oda ekranı, hud_ortak.gd: pencerelerin ağ üzerinden çalışması.

signal lobi_degisti
signal hata(metin: String)  # bağlantı bitti; metin oyuncuya gösterilir
signal basla(bilgi: Dictionary)
signal lobiye  # zindandan odaya dönülecek

enum {SUNUCU, ISTEMCI}
enum {M_SELAM = 1, M_PROFIL, M_SAHNE, M_GIRDI, M_BAS, M_ISTEK, M_HOSCA, M_KABUL, M_RED, M_LOBI, M_BASLA, M_OLAY, M_KISI, M_ANLIK, M_LOBIYE}

const PROTOKOL := 1
const PORT := 28460
const KESIF := [28471, 28472, 28473]  # aynı bilgisayarda birkaç oyun açıksa her biri birini dinler
const IMZA := "KOPUK"
const EN_COK := 4
const SELAM_SURE := 5.0  # bu sürede kendini tanıtmayan bağlantı kapatılır
const BAGLAN_SURE := 7.0
const YUKLE_SURE := 25.0  # zindanı bu sürede açamayan beklenmez
const ISTEMCI_PAKET := 4096  # arkadaştan gelen en büyük paket
const HIZ_SINIR := 200.0  # arkadaş başına saniyede paket
const BOZUK_SINIR := 12

static var ben: Ag = null
static var simde := false  # oda sahibinde zindan adımı sürüyor: sesler ve kayıt olayları arkadaşlara da gider

var kip := SUNUCU
var es: ENetMultiplayerPeer
var esit: AgEsit
var oda := {"kisiler": [], "secim": {"bolge": "ayaz", "bolum": 1, "zor": false}, "oyunda": false}
var kisiler: Array = []  # yalnızca oda sahibinde: bağlantı bilgileri, ilki kendisi
var sira := 0  # bu bilgisayarın oyuncu sırası
var z = null  # açık zindan
var odalar := {}  # keşfedilen odalar: adres -> bilgi
var olcum := {"gelen": 0, "giden": 0, "paket": 0, "bozuk": 0, "sure": 0.0}
var son_duyum := 0.0  # istemcide: oda sahibinden son paketten beri geçen süre
var _bagli := false  # istemci kabul edildi
var _bekle := 0.0
var _dinle: PacketPeerUDP
var _yayin: PacketPeerUDP
var _yayin_t := 0.0
var _istekler: Array = []
var _bitecek: Array = []
var _bitiyor := false
var _sunuluyor := false
var _yukle_t := 0.0
var _basladi := false
var _kapandi := false
var _lobi_kirli := false
var _lobi_t := 0.0
var _koptu_mu := false  # karşı taraf zaten gitti, veda yollanmaz
var _haberler: Array = []  # poll sırasında gelen bağlanma ve ayrılma haberleri

# ---------- kurma ve kapatma ----------
static func surum() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "?"))

## İçerik değişince (yeni canavar, ses...) eski sürümle karışmasın diye sürüm numarasına ek olarak bakılır.
static func icerik() -> int:
	return hash([PROTOKOL, Veri.DUSMANLAR.keys(), Veri.KAHRAMANLAR.keys(), Veri.NIMETLER.keys(), Ses._depo.keys(), Kostum.LISTE.keys(), Gelisim.EFSANELER.keys(), Zor.KOSULLAR.keys()]) & 0x7fffffff

static func al() -> Ag:
	if ben == null:
		ben = Ag.new()
		ben.name = "Ag"
		ben.process_physics_priority = -100
		ben.process_mode = Node.PROCESS_MODE_ALWAYS
		(Engine.get_main_loop() as SceneTree).root.add_child(ben)
	return ben

## Bağlantıyı kapatıp düğümü kaldırır. Bağlantı yoksa bir şey yapmaz.
static func kapat() -> void:
	if ben == null:
		return
	var a := ben
	ben = null
	simde = false
	a._kapan()
	if a.z != null and is_instance_valid(a.z):  # ekran değişene kadar kapanan düğüme bakmasın
		a.z.process_mode = Node.PROCESS_MODE_DISABLED
	a.queue_free()

func _kapan() -> void:
	if _kapandi:
		return
	_kapandi = true
	Ortak.sifirla(z)
	if es:
		if es.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and not _koptu_mu:
			if kip == SUNUCU:
				for k in kisiler.slice(1):
					_yolla(k.id, PackedByteArray([M_HOSCA]))
			elif _bagli:
				_yolla(1, PackedByteArray([M_HOSCA]))
			es.host.flush()
		es.close()
		es = null
	for u in [_dinle, _yayin]:
		if u:
			u.close()
	_dinle = null
	_yayin = null

func _exit_tree() -> void:
	_kapan()
	if ben == self:
		ben = null
		simde = false

func _port() -> int:
	return int(get_meta("port", PORT))

## Oda kurar. Hata metni döner, sorun yoksa "".
func kur() -> String:
	kip = SUNUCU
	es = ENetMultiplayerPeer.new()
	es.set_bind_ip("0.0.0.0")
	if es.create_server(_port(), EN_COK + 1) != OK:  # fazlası, "oda dolu" diyebilmek için
		es = null
		return "Oda kurulamadı. %d numaralı kapıyı başka bir program (ya da açık kalmış bir Kopuk Adalar) kullanıyor olabilir." % _port()
	_dinleyiciler()
	var p := AgProfil.temizle(AgProfil.benim())
	kisiler = [_kisi(1)]
	kisiler[0].profil = p
	kisiler[0].uyum = true
	kisiler[0].hazir = true
	_yayin = PacketPeerUDP.new()
	_yayin.set_broadcast_enabled(true)
	_lobi_yay()
	return ""

func katil(adres: String) -> String:
	kip = ISTEMCI
	var ip := adres.strip_edges()
	var port := PORT
	if ip.count(":") == 1:
		port = int(ip.get_slice(":", 1))
		ip = ip.get_slice(":", 0)
	if not ip.is_valid_ip_address() or port < 1 or port > 65535:
		return "Adres anlaşılamadı. Oda sahibinin ekranındaki adresi yaz, örneğin 192.168.1.20"
	if not yerel_mi(ip):
		return "Bu adres yerel ağda değil. Birlikte oyun yalnızca aynı ağdaki bilgisayarlarla çalışır (192.168..., 10..., 172.16...)."
	es = ENetMultiplayerPeer.new()
	if es.create_client(ip, port) != OK:
		es = null
		return "Bağlantı başlatılamadı."
	_dinleyiciler()
	_bekle = BAGLAN_SURE
	return ""

func _dinleyiciler() -> void:
	es.peer_connected.connect(_geldi)
	es.peer_disconnected.connect(_gitti)

func _kisi(id: int) -> Dictionary:
	return {"id": id, "profil": {}, "hazir": false, "uyum": false, "jeton": HIZ_SINIR, "bozuk": 0, "sure": 0.0, "duyum": 0.0, "sira": -1, "sahne": false, "kuyruk": [], "son": -1, "g": {}, "onay": 0, "basili": {}, "giden": []}

static func yerel_mi(ip: String) -> bool:
	var a := ip.to_lower().trim_prefix("::ffff:")
	if a.contains(":"):
		return a == "::1" or a == "0:0:0:0:0:0:0:1" or a.begins_with("fe80:") or a.begins_with("fc") or a.begins_with("fd")
	var p := a.split(".")
	if p.size() != 4:
		return false
	var x := int(p[0])
	var y := int(p[1])
	return x == 10 or x == 127 or (x == 192 and y == 168) or (x == 172 and y >= 16 and y <= 31) or (x == 169 and y == 254)

static func adreslerim() -> Array:
	return Array(IP.get_local_addresses()).filter(func(q): return not q.contains(":") and q != "127.0.0.1" and yerel_mi(q))

# ---------- oda arama ----------
func ara() -> bool:
	_dinle = PacketPeerUDP.new()
	for p in KESIF:
		if _dinle.bind(p, "0.0.0.0", 4096) == OK:
			return true
	_dinle = null
	return false

func aramayi_birak() -> void:
	if _dinle:
		_dinle.close()
		_dinle = null

func _ilan() -> void:
	var s: Dictionary = oda.secim
	var b := (IMZA.to_ascii_buffer() as PackedByteArray) + AgKod.paketle(PROTOKOL, {"s": surum(), "i": icerik(), "a": kisiler[0].profil.ad, "n": kisiler.size(), "p": _port(), "b": s.bolge, "c": s.bolum, "z": s.zor, "o": oda.oyunda})
	var hedefler := ["255.255.255.255", "127.0.0.1"]
	for a in adreslerim():
		hedefler.append(a.get_slice(".", 0) + "." + a.get_slice(".", 1) + "." + a.get_slice(".", 2) + ".255")
	for h in hedefler:
		for p in KESIF:
			if _yayin.set_dest_address(h, p) == OK:
				_yayin.put_packet(b)

func _ilan_oku() -> void:
	var simdi := Time.get_ticks_msec()
	for i in 32:
		if _dinle.get_available_packet_count() <= 0:
			break
		var b := _dinle.get_packet()
		var ip := _dinle.get_packet_ip()
		if b.size() > 400 or b.size() < 8 or not yerel_mi(ip) or b.slice(0, 5).get_string_from_ascii() != IMZA:
			continue
		var o := AgKod.Oku.new(b.slice(5))
		var pro := o.u8()
		var v: Variant = AgKod.ac(o)
		if not v is Dictionary or not (v.get("p") is int and v.p > 0 and v.p < 65536):
			continue
		var ad := "%s:%d" % [ip, v.p]
		if odalar.size() > 24 and not odalar.has(ad):
			continue
		var bolge: String = v.b if v.get("b") is String and Veri.BOLGELER.has(v.b) else "ayaz"
		if ip != "127.0.0.1" and adreslerim().has(ip):
			odalar.erase("127.0.0.1:%d" % v.p)
		elif ip == "127.0.0.1" and odalar.keys().any(func(q): return q.ends_with(":%d" % v.p) and adreslerim().has(q.get_slice(":", 0))):
			continue
		var once := odalar.has(ad)
		odalar[ad] = {"ad": AgProfil.ad_temizle(v.get("a")), "sayi": clampi(int(v.n), 1, EN_COK) if v.get("n") is int else 1, "bolge": bolge, "bolum": clampi(int(v.c), 1, 999) if v.get("c") is int else 1, "zor": v.get("z") == true,
			"oyunda": v.get("o") == true, "uyum": pro == PROTOKOL and v.get("s") == surum() and v.get("i") == icerik(), "surum": str(v.get("s")).left(12), "an": simdi}
		if not once:
			lobi_degisti.emit()
	for ad in odalar.keys():
		if simdi - int(odalar[ad].an) > 4000:
			odalar.erase(ad)
			lobi_degisti.emit()

# ---------- paketler ----------
func _yolla(id: int, b: PackedByteArray, guvenli := true) -> void:
	if es == null or es.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	es.set_target_peer(id)
	es.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if guvenli else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	es.put_packet(b)
	olcum.giden += b.size()
	olcum.paket += 1

func _physics_process(dt: float) -> void:
	olcum.sure += dt
	if _dinle:
		_ilan_oku()
	if es == null:
		return
	if _yayin:
		_yayin_t -= dt
		if _yayin_t <= 0.0:
			_yayin_t = 1.0
			_ilan()
	es.poll()
	while es and not _haberler.is_empty() and _haberler[0][0]:
		_geldi_isle(_haberler.pop_front()[1])
	while es and es.get_available_packet_count() > 0:
		var kim := es.get_packet_peer()
		var b := es.get_packet()
		olcum.gelen += b.size()
		if kip == SUNUCU:
			_sunucu_al(kim, b)
		elif kim == 1:
			_istemci_al(b)
	while es and not _haberler.is_empty():
		var q: Array = _haberler.pop_front()
		if q[0]:
			_geldi_isle(q[1])
		else:
			_gitti_isle(q[1])
	if es == null:
		return
	if kip == SUNUCU:
		_lobi_t -= dt
		if _lobi_kirli and _lobi_t <= 0.0:
			_lobi_t = 0.1
			_lobi_kirli = false
			_lobi_yay()
		for k in kisiler.slice(1):
			k.sure += dt
			k.duyum += dt
			k.jeton = minf(HIZ_SINIR, k.jeton + HIZ_SINIR * dt)
			if not k.uyum and k.sure > SELAM_SURE:
				_at(k.id)
	else:
		son_duyum += dt
		if es.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
			_koptu("" if not _bagli else "Oda sahibiyle bağlantı koptu.")
		elif not _bagli:
			_bekle -= dt
			if _bekle <= 0.0:
				_koptu("")

func _koptu(metin: String) -> void:
	if _kapandi:
		return
	if metin == "":
		metin = "Oda bulunamadı. Adresi ve iki bilgisayarın aynı ağda olduğunu denetle. Windows'ta oda sahibi, güvenlik duvarı sorduğunda Kopuk Adalar'a özel ağlarda izin vermeli."
	_kapan()
	hata.emit(metin)
	if z and is_instance_valid(z) and not z.bitti:  # o ana kadar kazanılanlar kalır
		z.ozet.koptu = metin
		_bitiyor = true
		z.bitir(false)

func _at(id: int) -> void:
	if es and es.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and es.get_peer(id):
		es.get_peer(id).peer_disconnect_later()
	_ayir(id)

## Bu ikisi es.poll() içinden gelir; orada bağlantı kapatmak motoru çökertir, o yüzden iş poll bitince yapılır.
func _geldi(id: int) -> void:
	_haberler.append([true, id])

func _gitti(id: int) -> void:
	_haberler.append([false, id])

func _geldi_isle(id: int) -> void:
	if es.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	if kip == ISTEMCI:
		if id == 1:
			_sure_ayarla(1)
			_yolla(1, AgKod.paketle(M_SELAM, {"p": PROTOKOL, "s": surum(), "i": icerik(), "k": AgProfil.benim()}))
		return
	var ip: String = es.get_peer(id).get_remote_address()
	if not yerel_mi(ip):
		es.disconnect_peer(id)
		return
	_sure_ayarla(id)
	kisiler.append(_kisi(id))

func _sure_ayarla(id: int) -> void:
	es.get_peer(id).set_timeout(32, 6000, 12000)

func _gitti_isle(id: int) -> void:
	if kip == ISTEMCI:
		if id == 1:
			_koptu_mu = true
			_koptu("Oda sahibi ayrıldı." if _bagli else "")
		return
	_ayir(id)

func kisi(id: int) -> Dictionary:
	for k in kisiler:
		if k.id == id:
			return k
	return {}

func _ayir(id: int) -> void:
	var k := kisi(id)
	if k.is_empty() or id == 1:
		return
	kisiler.erase(k)
	if z and k.sira >= 0:
		Ortak.ayrildi(z, k.sira)
	if k.uyum:
		_lobi_yay()

func _bozuk(k: Dictionary) -> void:
	olcum.bozuk += 1
	k.bozuk += 1
	if k.bozuk > BOZUK_SINIR:
		_at(k.id)

# ---------- oda sahibi: gelen paketler ----------
func _sunucu_al(id: int, b: PackedByteArray) -> void:
	var k := kisi(id)
	if k.is_empty() or b.is_empty():
		return
	k.jeton -= 1.0
	if k.jeton < 0.0:
		if k.jeton < -HIZ_SINIR * 3.0:  # uyarıya rağmen yağdırıyor
			_at(id)
		return
	if b.size() > ISTEMCI_PAKET:
		_bozuk(k)
		return
	var tur := b[0]
	var o := AgKod.Oku.new(b)
	o.u8()
	if not k.uyum:
		if tur == M_SELAM:
			_selam(k, AgKod.ac(o))
		elif tur != M_HOSCA:
			_bozuk(k)
		return
	k.duyum = 0.0
	match tur:
		M_GIRDI: _girdi_al(k, o)
		M_BAS: _bas_al(k, o)
		M_HOSCA: _at(id)
		M_PROFIL:
			var v: Variant = AgKod.ac(o)
			var p: Dictionary = AgProfil.temizle(v.get("k")) if v is Dictionary else {}
			if p.is_empty():
				_bozuk(k)
			else:  # oyundayken de gelebilir: bölüm bitince odaya önce o dönmüştür
				k.profil = p
				k.hazir = v.get("h") == true
				_lobi_kirli = true  # sık değişse de herkese saniyede en çok on kez gider
		M_SAHNE:
			var v: Variant = AgKod.ac(o)
			if not v is int:
				_bozuk(k)
			elif z and v != AgEsit.zindan_ozeti(z):
				_yolla(id, AgKod.paketle(M_RED, {"n": "surum", "s": surum()}))
				_at(id)
			else:
				k.sahne = true
		M_ISTEK:
			var v: Variant = AgKod.ac(o)
			if not v is Array or v.is_empty() or not v[0] is String or v.size() > 4:
				_bozuk(k)
			elif _istekler.size() < 40:
				_istekler.append([k, v])
		_: _bozuk(k)

func _selam(k: Dictionary, v: Variant) -> void:
	var neden := ""
	if not v is Dictionary:
		_bozuk(k)
		return
	if v.get("p") != PROTOKOL or v.get("s") != surum() or v.get("i") != icerik():
		neden = "surum"
	elif oda.oyunda:
		neden = "oyunda"
	elif kisiler.filter(func(q): return q.uyum).size() >= EN_COK:
		neden = "dolu"
	k.profil = AgProfil.temizle(v.get("k"))
	if neden == "" and k.profil.is_empty():
		neden = "surum"
	if neden != "":
		_yolla(k.id, AgKod.paketle(M_RED, {"n": neden, "s": surum()}))
		_at(k.id)
		return
	k.uyum = true
	_yolla(k.id, AgKod.paketle(M_KABUL, true))
	_lobi_yay()
	Ses.cal("gorev", 0, 0.0)

func _lobi_yay() -> void:
	var l := []
	for k in kisiler:
		if k.uyum:
			l.append({"ad": k.profil.ad, "kahraman": k.profil.kahraman, "seviye": k.profil.seviye, "kostum": k.profil.kostum, "silah": k.profil.silah, "hazir": k.hazir, "no": k.id})
	oda.kisiler = l
	for k in kisiler.slice(1):
		if k.uyum:
			_yolla(k.id, AgKod.paketle(M_LOBI, {"kisiler": l, "secim": oda.secim, "oyunda": oda.oyunda, "ben": k.id}))
	lobi_degisti.emit()

## Odadaki kendi kahramanını ve hazır durumunu bildirir.
func profil_yolla(hazir: bool) -> void:
	if kip == SUNUCU:
		if not kisiler.is_empty():
			kisiler[0].profil = AgProfil.temizle(AgProfil.benim())
			_lobi_yay()
	else:
		_yolla(1, AgKod.paketle(M_PROFIL, {"k": AgProfil.benim(), "h": hazir}))

func sec(bolge: String, bolum: int, zor: bool) -> void:
	oda.secim = {"bolge": bolge, "bolum": bolum, "zor": zor}
	_lobi_yay()

## Oda sahibi oyunu başlatır: herkese aynı tohum ve oyuncu listesi gider.
func baslat() -> void:
	var l := kisiler.filter(func(k): return k.uyum)
	oda.oyunda = true
	_istekler.clear()
	var tohum := int(get_meta("tohum", randi() & 0x3fffffff))
	for i in l.size():
		l[i].merge({"sira": i, "hazir": i == 0, "sahne": i == 0, "kuyruk": [], "son": -1, "g": {}, "onay": 0, "basili": {}, "giden": []}, true)
	var bilgi := {"bolge": oda.secim.bolge, "bolum": oda.secim.bolum, "zor": oda.secim.zor, "tohum": tohum, "oyuncular": l.map(func(k): return k.profil)}
	for i in range(1, l.size()):
		_yolla(l[i].id, AgKod.paketle(M_BASLA, bilgi.merged({"sira": i})))
	sira = 0
	_oyun_kur()
	basla.emit(bilgi)

## Gelen bilgiyle zindanı kurar; ana.gd ekrana koyunca hazirla() çağırır.
func zindan(bilgi: Dictionary) -> Node:
	var y = load("res://scripts/zindan.gd").new()
	y.ag = self
	y.zor_mod = bilgi.zor == true
	set_meta("profiller", bilgi.oyuncular)
	y.kur(bilgi.bolge, bilgi.bolum, bilgi.tohum)
	return y

func hazirla(y) -> void:
	z = y
	if kip == ISTEMCI and esit:
		esit.istemci_hazir(y)

func _oyun_kur() -> void:
	esit = AgEsit.new()
	esit.ag = self
	_bitecek = []
	_bitiyor = false
	_basladi = false
	_yukle_t = 0.0
	son_duyum = 0.0

## Bölüm sonunda oda sahibi herkesi odaya döndürür.
func lobiye_don() -> void:
	if kip == SUNUCU:
		oda.oyunda = false
		for k in kisiler:
			k.sira = -1
		kisiler[0].profil = AgProfil.temizle(AgProfil.benim())
		for k in kisiler.slice(1):
			if k.uyum:
				_yolla(k.id, PackedByteArray([M_LOBIYE]))
		_lobi_yay()
	z = null
	esit = null

# ---------- istemci: gelen paketler ----------
func _istemci_al(b: PackedByteArray) -> void:
	if b.is_empty():
		return
	son_duyum = 0.0
	var o := AgKod.Oku.new(b)
	match o.u8():
		M_KABUL: _bagli = true
		M_RED:
			var v: Variant = AgKod.ac(o)
			var n: String = str(v.get("n")) if v is Dictionary else ""
			_koptu({"dolu": "Oda dolu: en çok %d kişi oynayabilir." % EN_COK, "oyunda": "Oda şu an oyunda. Bölüm bitince yeniden dene.",
				"surum": "Sürümler farklı: sende %s, oda sahibinde %s. İki bilgisayarda da aynı sürümü çalıştırın." % [surum(), str(v.get("s")).left(12) if v is Dictionary else "?"]}.get(n, "Oda sahibi bağlantıyı kabul etmedi."))
		M_LOBI:
			var v: Variant = AgKod.ac(o)
			if v is Dictionary and v.get("kisiler") is Array and v.get("secim") is Dictionary and Veri.BOLGELER.has(v.secim.get("bolge")):
				var temiz: Array = v.kisiler.filter(func(q): return q is Dictionary and q.get("kahraman") is String and Veri.KAHRAMANLAR.has(q.kahraman) and q.get("silah") is Dictionary)
				for q in temiz:
					q.ad = AgProfil.ad_temizle(q.get("ad"))
				oda = {"kisiler": temiz, "secim": v.secim, "oyunda": v.get("oyunda") == true, "ben": v.get("ben")}
				lobi_degisti.emit()
		M_BASLA:
			var v: Variant = AgKod.ac(o)
			if v is Dictionary and v.get("oyuncular") is Array and v.get("sira") is int and Veri.BOLGELER.has(v.get("bolge")) and v.get("bolum") is int and v.get("tohum") is int:
				v.oyuncular = v.oyuncular.map(func(p): return AgProfil.temizle(p))
				if v.oyuncular.size() <= EN_COK and v.sira > 0 and v.sira < v.oyuncular.size() and not v.oyuncular.has({}):
					sira = v.sira
					_oyun_kur()
					basla.emit(v)
					return
			_koptu("Oda sahibinden anlaşılmayan bilgi geldi.")
		M_OLAY, M_KISI, M_ANLIK:
			if esit:
				esit.al(b, o)
		M_LOBIYE:
			if z and is_instance_valid(z) and not z.bitti:  # sonuç gelmeden dönmüş: o ana kadarki kazanç yazılsın
				z.ozet.koptu = "Oda sahibi oyunu bitirdi."
				_bitiyor = true
				z.bitir(false)
		M_HOSCA: _koptu("Oda sahibi ayrıldı.")

func istek(l: Array) -> void:
	_yolla(1, AgKod.paketle(M_ISTEK, l))

# ---------- girdi ----------
const TUSLAR := ["saldir", "beceri", "ozel", "kac", "tut"]  # basılı tutulanlar, girdi paketinde bit olarak
const BASILAN := ["beceri", "ozel", "kac", "etkiles", "iksir1", "iksir2"]  # tek basışlar güvenli kanaldan da gider; paket kaybolsa bile basış kaybolmaz

func girdi_yolla(son: Array) -> void:  # [[no, girdi], ...] en yeniden eskiye
	var y := AgKod.Yaz.new()
	y.u8(M_GIRDI)
	y.u16(son[0][0])
	y.u8(son.size())
	for q in son:
		_girdi_yaz(y, q[1])
	_yolla(1, y.bitir(), false)

func _girdi_yaz(y: AgKod.Yaz, g: Dictionary) -> void:
	y.s.put_8(clampi(roundi(g.yon.x * 100.0), -100, 100))
	y.s.put_8(clampi(roundi(g.yon.y * 100.0), -100, 100))
	y.s.put_16(clampi(roundi(g.nisan.x * 4.0), -32000, 32000))
	y.s.put_16(clampi(roundi(g.nisan.y * 4.0), -32000, 32000))
	var b := 0
	for i in TUSLAR.size():
		b |= int(bool(g.get(TUSLAR[i], false))) << i
	y.u8(b)

func _girdi_oku(o: AgKod.Oku) -> Dictionary:
	var yon := Vector2(o.s.get_8() if o._yeter(1) else 0, o.s.get_8() if o._yeter(1) else 0) / 100.0
	var nisan := Vector2(o.i16(), o.i16()) / 4.0
	var b := o.u8()
	var g := {"yon": yon.limit_length(1.0), "nisan": nisan.limit_length(3000.0), "etkiles": false, "iksir": 0}
	for i in TUSLAR.size():
		g[TUSLAR[i]] = (b >> i) & 1 == 1
	return g

func _girdi_al(k: Dictionary, o: AgKod.Oku) -> void:
	var no := o.u16()
	var n := o.u8()
	if n < 1 or n > 4:
		_bozuk(k)
		return
	var l := []
	for i in n:
		l.append(_girdi_oku(o))
	if o.hata:
		_bozuk(k)
		return
	for i in range(n - 1, -1, -1):  # eskiden yeniye; görülmüş olanlar atlanır
		var q := (no - i) & 65535
		if k.son < 0 or _yeni_mi(q, k.son):
			k.son = q
			k.kuyruk.append([q, l[i]])
	while k.kuyruk.size() > 5:  # gecikme birikmesin
		k.kuyruk.pop_front()

static func _yeni_mi(a: int, b: int) -> bool:
	return a != b and ((a - b) & 65535) < 32768

func bas_yolla(maske: int, g: Dictionary) -> void:
	var y := AgKod.Yaz.new()
	y.u8(M_BAS)
	y.u8(maske)
	_girdi_yaz(y, g)
	_yolla(1, y.bitir())

func _bas_al(k: Dictionary, o: AgKod.Oku) -> void:
	var m := o.u8()
	var g := _girdi_oku(o)
	if o.hata or m == 0 or m >= 1 << BASILAN.size():
		_bozuk(k)
		return
	for i in BASILAN.size():
		if (m >> i) & 1:
			k.basili[BASILAN[i]] = {"t": 0.25, "g": g}

## Oda sahibinde: arkadaşın sıradaki girdisini oyuncusuna koyar.
func girdi_uygula(o, dt: float) -> void:
	var k := _sirali(z.oyuncular.find(o))
	var g: Dictionary = o.girdi
	if k.is_empty() or k.duyum > 0.7:  # gitti ya da bağlantısı takıldı: olduğu yerde dursun
		_bosalt(g)
		return
	if not k.kuyruk.is_empty():
		var q: Array = k.kuyruk.pop_front()
		if k.kuyruk.size() > 3:
			q = k.kuyruk.pop_front()
		k.onay = q[0]
		k.g = q[1]
	if k.g.is_empty():
		_bosalt(g)
		return
	g.merge(k.g, true)
	g.etkiles = false
	g.iksir = 0
	for ad in k.basili.keys():
		var q: Dictionary = k.basili[ad]
		q.t -= dt
		match ad:
			"etkiles":
				g.etkiles = true
				q.t = 0.0
			"iksir1", "iksir2":
				g.iksir = 1 if ad == "iksir1" else 2
				q.t = 0.0
			"kac":
				if o.kac_cd > 0.0 or o.kac_t > 0.0:
					q.t = 0.0
				else:
					g.kac = true
					g.yon = q.g.yon
			"beceri", "ozel":
				if (o.beceri_cd > 0.3) if ad == "beceri" else (o.ozel < 95.0):
					q.t = 0.0
				else:
					g[ad] = true
					g.nisan = q.g.nisan
		if q.t <= 0.0:
			k.basili.erase(ad)
	if not o.secimler.is_empty() and g.yon == Vector2.ZERO:
		g.saldir = false

func _bosalt(g: Dictionary) -> void:
	g.merge({"yon": Vector2.ZERO, "saldir": false, "beceri": false, "ozel": false, "kac": false, "etkiles": false, "iksir": 0, "tut": false}, true)

func _sirali(i: int) -> Dictionary:
	for k in kisiler:
		if k.sira == i:
			return k
	return {}

# ---------- zindan adımı ----------
## Zindanın her fizik adımının başında. true dönerse zindan kendi adımını atmaz.
func adim(zz, dt: float) -> bool:
	Ortak.sifirla(zz)
	if kip == ISTEMCI or _kapandi:
		if esit and not _kapandi:
			esit.istemci_adim(zz, dt)
		else:
			AgEsit.gorsel_adim(zz, dt)
		return true
	if not _basladi:
		_yukle_t += dt
		for k in kisiler.filter(func(q): return q.sira > 0 and not q.sahne):
			if _yukle_t < YUKLE_SURE:  # ilk paket herkes hazırken çıkmalı: sıralı akışın başını kaçıran sonrasını çözemez
				return true
			_at(k.id)
		_basladi = true
	simde = true
	zz.donma = 0.0  # vuruş duraklaması tek kişilik oyuna ait; burada herkesi takardı
	var l := _istekler
	_istekler = []
	for q in l:
		_istek_isle(zz, q[0], q[1])
	return false

func bekleniyor() -> bool:
	return not _basladi if kip == SUNUCU else (esit != null and not esit.basladi)

func adim_son(zz, dt: float) -> void:
	Ortak.adim(zz, dt)
	Ortak.sifirla(zz)
	simde = false
	if not _bitecek.is_empty() and not zz.bitti:
		_bitiyor = true
		zz.bitir(_bitecek[0])
		esit.olay(["bitti", _bitecek[0], zz.ozet.get("koptu", "")])
		for i in range(1, zz.oyuncular.size()):
			kisiye(zz.oyuncular[i], ["ist", zz.oyuncular[i].ist])
		esit.hemen()
	esit.sunucu_adim(zz, dt)

## z.bitir'in başında. true dönerse bitiş şimdi olmaz: oda sahibi adımın sonunda herkesle birlikte bitirir.
func bitir(zz, kazandi: bool) -> bool:
	if _bitiyor or _kapandi:
		return false
	if kip == ISTEMCI:  # kendi isteğiyle ayrılıyor
		_bitiyor = true
		_kapan()
		return false
	if kazandi and not Ortak.cikis_hazir(zz):
		return true
	if not simde and not kazandi:  # oda sahibi moladan çıktı: arkadaşların kazandığı yanmasın
		zz.ozet.koptu = "Oda sahibi oyunu bitirdi."
	_bitecek = [kazandi]
	return true

# ---------- bir oyuncuya özel haber ----------
func kisiye(o, l: Array) -> void:
	var k := _sirali(z.oyuncular.find(o))
	if not k.is_empty() and k.id != 1:
		k.giden.append(l)

func _istek_isle(zz, k: Dictionary, v: Array) -> void:
	if k.sira < 0 or k.sira >= zz.oyuncular.size() or zz.bitti:
		return
	var o = zz.oyuncular[k.sira]
	var a: Variant = v[1] if v.size() > 1 else null
	Ortak.gec(zz, o)
	match v[0]:
		"nimet":
			if a is String and not o.secimler.is_empty() and o.secimler[0].has(a):
				o.secimler.pop_front()
				o.secim_t = Ortak.SECIM_SURE
				zz.nimet_al(a)
		"al":
			if a is int and v.size() > 2 and v[2] is int and o.tezgah.has(a) and v[2] >= 0 and v[2] < o.tezgah[a].mallar.size() and o.can > 0.0:
				var t: Dictionary = o.tezgah[a]
				if Odalar.satin_al(zz, o, t, v[2]) and t.mallar[v[2]].tur != "silah":
					zz.hud.tuccar_ac(t)
		"lanet":
			var s: Variant = esit.bul("lanetliler", a) if a is int else null
			if s != null and o.can > 0.0 and s.poz.distance_to(o.poz) < 220.0 and zz.oda == null:
				Odalar.lanet_kabul(zz, o, s)
		"kusan":
			for s in Kayit.veri.canta:
				if a is int and int(s.id) == a and s.tip == Veri.KAHRAMANLAR[o.id].silah_tipi:
					o.silah = s
		"soz":
			if a is int and v.size() > 2 and v[2] is Vector2:
				Ortak.soyle(zz, o, a, v[2])
		_: _bozuk(k)
	Ortak.don(zz)

## Pencerelerden gelen istekler (güç seçimi, alışveriş, lanet, kuşanma) buradan geçer. true dönerse iş burada yapılmaz:
## oda sahibi hepsini zindan adımının başında, isteyen oyuncunun adına işler. Adımın içindeyse false döner.
func sor(l: Array) -> bool:
	if simde:
		return false
	if kip == ISTEMCI:
		istek(l)
	elif not kisiler.is_empty():
		_istekler.append([kisiler[0], l])
	return true

## z._nimet_sun içinden: oda temizlenince herkes kendi üç gücünden seçer.
func nimet_sun(zz) -> bool:
	if _sunuluyor:
		return false
	if kip == ISTEMCI:
		return true
	_sunuluyor = true
	for o in zz.oyuncular:
		if not o.ayrildi:
			Ortak.gec(zz, o)
			zz._nimet_sun()
			Ortak.don(zz)
	_sunuluyor = false
	return true

# ---------- ses ve kayıt olayları ----------
static func ses(ad: String, db: float, oynama: float) -> void:
	if ben and ben.esit and not ad.begins_with("adim_"):  # ayak sesini her bilgisayar kendi çıkarır
		ben.esit.ses(ad, db, oynama)

static func muzik(ad: String) -> void:
	if ben and ben.esit:
		ben.esit.olay(["muzik", ad])

## Kayit.olay içinden. true dönerse olay bu bilgisayarın kaydına işlenmez.
static func kayit_olayi(ad: String, n: int, en_cok: bool) -> bool:
	if ben == null or ben.z == null:
		return false
	if Ortak.kim != null:
		if Ortak.kim == Ortak.asil(ben.z):
			return false
		ben.kisiye(Ortak.kim, ["kayit", ad, n, en_cok])
		return true
	ben.esit.kayit_olayi(ad, n, en_cok)
	return false
