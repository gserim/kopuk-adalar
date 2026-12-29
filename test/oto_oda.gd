class_name OtoOda
## Botun özel odalardaki davranışı: tüccar, lanet, tuzak, savunma, gizli duvar ve yol ayrımı.

## Açık tüccar ya da lanet penceresini kapatır; her karede çağrılır.
static func pencere(bot, z) -> bool:
	var p: Dictionary = z.hud.oda_pencere
	if p.is_empty():
		return false
	var n: int = bot._cek.get("pencere", 0) + 1
	bot._cek["pencere"] = n
	if bot.a.cikti != "" and n < 24:  # pencere açılsın, görüntüsü alınsın
		if n == 20:
			bot._foto("pencere_" + p.tur)
		return true
	bot._cek["pencere"] = 0
	if p.tur == "tuccar":
		var alinan: int = p.veri.mallar.filter(func(q): return q.alindi).size()
		for i in p.veri.mallar.size():
			var q: Dictionary = p.veri.mallar[i]
			if alinan < 2 and not q.alindi and z.altin >= int(q.fiyat) and q.tur != "elmas":
				say(bot, "alinan")
				HudOda.al(z.hud, p.veri, i)
				return true
		z.hud._kapat()
	elif z.ben().can > z.ben().maxcan * 0.4:
		say(bot, "lanet_" + p.veri.lanet)
		HudOda.kabul(z.hud, p.veri)
	else:
		z.hud._kapat()
	return true

static func say(bot, ad: String) -> void:
	var s: Dictionary = bot.get_meta("oda", {})
	s[ad] = int(s.get(ad, 0)) + 1
	bot.set_meta("oda", s)

## Yol ayrımında tohuma göre bir yanı seçer; öbürüne yönelmez.
static func istemez(z, r) -> bool:
	return not HudOda.gorunur(z, r) or (r.es >= 0 and not z.u.odalar[r.es].temiz and (r.id < r.es) == (int(z.u.rng.seed) % 2 == 0))

## Oda boşken gidilecek yer; yoksa Vector2.INF.
static func bosken(z, o, g: Dictionary) -> Vector2:
	for t in z.tuccarlar:
		if not t.gezildi and z.u.odalar[t.oda].temiz and not HudOda.gocen(z, z.u.odalar[t.oda]):
			g.etkiles = o.poz.distance_to(t.poz) < 95.0
			return t.poz + Vector2(0, 74)
	for s in z.lanetliler:
		if s.durum == 0 and not s.bakildi and z.u.odalar[s.oda].temiz and not HudOda.gocen(z, z.u.odalar[s.oda]):
			g.etkiles = o.poz.distance_to(s.poz) < 85.0
			return s.poz + Vector2(0, 70)
	for q in z.gizliler:
		if not q.acik and z.u.odalar[z.u.odalar[q.oda].bag[0]].temiz:
			var on: Vector2 = q.poz - q.yon * 70.0
			if o.poz.distance_to(on) < 40.0:
				g.nisan = q.poz - o.poz
				g.saldir = true
			return on
	return Vector2.INF

## Dövüş ve tuzak sırasında: gidilecek yer (yoksa INF). Tehlikeden kaçışı kacin() yapar.
static func odada(z, o) -> Vector2:
	if z.oda == null or z.oda.tur != "tuzak":
		return Vector2.INF
	var en := Vector2.INF
	for h in z.tuzak_d.get("muhurler", []):
		if not h.yandi and (en == Vector2.INF or h.poz.distance_to(o.poz) < en.distance_to(o.poz)):
			en = h.poz
	return en

## Savunmada hedefi korunan nesneye yakın olanlardan seçer.
static func uzaklik(z, d, o) -> float:
	var u: float = d.poz.distance_to(o.poz)
	if not z.koz.is_empty() and z.koz.durum == 0:
		u += d.poz.distance_to(z.koz.poz) * 0.8
	return u

## Yerdeki uyarılardan çıkar. true dönerse yön belirlendi, hedefe yürünmez.
static func kacin(z, o, g: Dictionary) -> bool:
	if not z.koz.is_empty() and z.koz.durum == 0 and z.koz.poz.distance_to(o.poz) < 44.0:  # nesnenin çevresinden dolan
		g.yon = (o.poz - z.koz.poz).normalized().rotated(1.1)
		return true
	for e in z.tehlikeler:
		var on: float = e.uyari - e.t
		if on < 0.75 and Odalar.tehlikede(e, o.poz, 20.0):
			var yan: Vector2 = e.yon.orthogonal()
			var f: float = (o.poz - e.poz).dot(yan)
			g.yon = yan * (1.0 if f >= 0.0 else -1.0)
			if not z._sigar(o.poz + g.yon * 40.0, 15.0):
				g.yon = -g.yon
			if on < 0.12 and randf() < 0.3:
				g.kac = true
			return true
	for e in z.etkiler:
		if (e.tur == "fitil" or (e.tur == "tohum" and e.sure - e.t < 0.35)) and e.poz.distance_to(o.poz) < e.r + 16.0:
			g.yon = (o.poz - e.poz).normalized() if o.poz.distance_to(e.poz) > 1.0 else Vector2.RIGHT
			return true
	for d in z.dusmanlar:
		if d.tur == "kazan" and d.durum == "buhar":  # kollarla birlikte döner
			var f: Vector2 = o.poz - d.poz
			var a: float = fposmod(f.angle() - float(d.ek.aci), PI / 2.0) - PI / 4.0
			if absf(a) > 0.25 or f.length() < 90.0:
				g.yon = Vector2(-f.y, f.x).normalized() * -signf(a) + f.normalized() * (0.5 if f.length() < 130.0 else 0.0)
				return true
		elif d.tur == "patlangac" and d.durum == "hazir" and d.poz.distance_to(o.poz) < 150.0:
			g.yon = (o.poz - d.poz).normalized()
			return true
		elif d.tur in ["topac", "dikenana", "kazan"] and d.durum in ["vakum", "ez"] and d.poz.distance_to(o.poz) < 190.0:
			g.yon = (o.poz - d.poz).normalized()
			return true
	return false

static func iz(z) -> void:
	var o = z.ben()
	if z.oda == null: print("IZ-durum gizli=", z.gizliler.map(func(q): return [z.hucre(q.poz), q.yon, q.can, q.acik]), " tuccar=", z.tuccarlar.map(func(q): return [z.hucre(q.poz), q.gezildi]), " tabela=", z.tabelalar.map(func(q): return [z.hucre(q.kapi), q.tur, q.durum]), " yon=", o.girdi.yon)
	print("IZ %.0f oda=%s dalga=%s can=%.0f/%.0f kare=%s kalan=%s dusman=%s" % [z.sure, z.oda.tur if z.oda else "-", z.oda.dalga if z.oda else "-", o.can, o.maxcan, z.hucre(o.poz), str(z.u.odalar.filter(func(r): return not r.temiz).map(func(r): return r.tur)), str(z.dusmanlar.map(func(d): return "%s:%s:%d" % [d.tur, d.durum, d.can]))])
