extends Node
## Ses efektleri, ortam sesi ve müzik. Bütün sesler araclar/ses_uret.py ile sıfırdan üretildi.

const EFEKT := ["savur", "vur", "vur_agir", "ok", "altin", "sandik", "aci", "kapi", "kukreme", "patla", "ates", "seviye", "buz", "tik", "ney", "fisek", "kur", "civi", "sifa", "kalkan", "kilic", "yildiz", "hav", "elmas", "adim_kar1", "adim_kar2", "adim_kar3", "adim_buz1", "adim_buz2", "adim_buz3", "buz_kir", "buz_cin", "v_buzcuk", "v_kiragi", "v_sarkit", "yuvarlan", "dev_adim", "kalp_atis", "uzerine", "oda_temiz", "zafer", "yenilgi", "nimet", "gorev", "seri_ses", "kilit_ac", "adim_ot1", "adim_ot2", "adim_ot3", "adim_kum1", "adim_kum2", "adim_kum3", "adim_tas1", "adim_tas2", "adim_tas3", "adim_su1", "adim_su2", "adim_su3", "v_cirpan", "v_tukuren", "v_taskafa", "v_kazgan", "v_akrep", "v_cakil", "v_cakilcik", "v_muhafiz", "v_nisanci", "v_topcu", "kukre_dino", "kukre_solucan", "boru", "tas_kir", "metal_kir", "olum_dino", "tukur", "gulle", "can", "su_fiski", "cicek_ac", "basarim", "yazi", "kritik", "agir_vurus", "zirh_kir", "evre", "buz_yar", "cig", "kok", "nefes", "girdap", "kapan", "buhar", "v_kandil", "v_koruk", "koruk_ufle", "v_ekici", "v_asirgan", "v_serap", "v_patlangac", "v_sancaktar", "v_kancaci", "kanca", "v_buzdede", "v_dikenana", "v_topac", "v_kazan", "v_fokur", "kasa", "lanet", "muhur", "yikil", "koz_vur"]
var _calan: Array[AudioStreamPlayer] = []
var _muzik: Array[AudioStreamPlayer] = []
var _aktif := 0
var _ruzgar: AudioStreamPlayer
var _ates: AudioStreamPlayer
var _ates_hedef := 0.0
var _ruzgar_hedef := 0.0
var _depo := {}
var _son := {}
var _su_an := ""

func _ready() -> void:
	var cikis: String = Kayit.veri.ayar.get("cikis", "Default")
	if cikis != "Default" and AudioServer.get_output_device_list().has(cikis):
		AudioServer.output_device = cikis
	for ad in ["Muzik", "Efekt", "Ortam"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var y := AudioEffectReverb.new()
	y.room_size = 0.55
	y.damping = 0.6
	y.wet = 0.13
	y.dry = 0.95
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Efekt"), y)
	AudioServer.add_bus_effect(0, AudioEffectLimiter.new())
	for i in 24:
		_calan.append(_yap("Efekt"))
	for i in 2:
		_muzik.append(_yap("Muzik"))
	_ruzgar = _yap("Ortam")
	_ates = _yap("Ortam")
	_ruzgar.stream = _dongu("ruzgar")
	_ates.stream = _dongu("ates_dongu")
	for ad in EFEKT + Gelisim.SESLER:
		_depo[ad] = load("res://sesler/%s.wav" % ad)
	uygula()

## Adaya göre arka plandaki ortam sesini değiştirir.
func ruzgar_sec(ad: String) -> void:
	if _ruzgar.get_meta("ad", "ruzgar") == ad:
		return
	_ruzgar.set_meta("ad", ad)
	_ruzgar.stop()
	_ruzgar.stream = _dongu(ad)

func _yap(yol: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = yol
	add_child(p)
	return p

func _dongu(ad: String) -> AudioStreamWAV:
	var s: AudioStreamWAV = load("res://sesler/%s.wav" % ad)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	return s

func uygula() -> void:
	var a: Dictionary = Kayit.veri.ayar
	AudioServer.set_bus_mute(0, not Kayit.veri.ses)
	for q in [["Muzik", a.muzik, -5.0], ["Efekt", a.efekt, 0.0], ["Ortam", a.efekt, -2.0]]:
		var i := AudioServer.get_bus_index(q[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, float(q[1]))) + q[2])

## Aynı ses çok sık çalınırsa atlanır; kalabalık dövüşte ses çorbası olmaz.
func cal(ad: String, db := 0.0, oynama := 0.08) -> void:
	if Ag.simde:
		Ag.ses(ad, db, oynama)
	var t := Time.get_ticks_msec()
	if t - int(_son.get(ad, -999)) < 28:
		return
	_son[ad] = t
	for p in _calan:
		if not p.playing:
			p.stream = _depo[ad]
			p.volume_db = db - 4.0
			p.pitch_scale = randf_range(1.0 - oynama, 1.0 + oynama)
			p.play()
			return

func muzik(ad: String) -> void:
	if Ag.simde:
		Ag.muzik(ad)
	if ad == _su_an:
		return
	_su_an = ad
	_aktif = 1 - _aktif
	var y := _muzik[_aktif]
	var e := _muzik[1 - _aktif]
	y.stream = _dongu(ad)
	y.volume_db = -40.0
	y.play()
	var tw := create_tween().set_parallel()
	tw.tween_property(y, "volume_db", -6.0, 1.2)
	tw.tween_property(e, "volume_db", -50.0, 1.4)
	tw.chain().tween_callback(func():
		if e != _muzik[_aktif]:
			e.stop())

## 0..1 arası ortam şiddeti
func ortam(ruzgar: float, ates: float) -> void:
	_ruzgar_hedef = ruzgar
	_ates_hedef = ates

func _process(dt: float) -> void:
	for q in [[_ruzgar, _ruzgar_hedef, 0.8], [_ates, _ates_hedef, 1.0]]:
		var p: AudioStreamPlayer = q[0]
		if q[1] > 0.01 and not p.playing:
			p.volume_db = -50.0
			p.play()
		if p.playing:
			p.volume_db = lerpf(p.volume_db, linear_to_db(maxf(0.002, q[1] * q[2])), 1.0 - exp(-3.0 * dt))
			if q[1] <= 0.01 and p.volume_db < -45.0:
				p.stop()
