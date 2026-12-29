class_name Rekor
## Bu bilgisayardaki rekorlar. Kayit.veri.rekor[ada]:
##   liste: sonsuz modda her kahramanın en iyi inişi {kahraman, kat, sure, seri, oldurulen}
##   sure:  bölüm ya da kat başına en kısa süre {"4": 92.5}, zor modda anahtar "z1" biçimindedir
##   seri, hasar: o adadaki en uzun seri ve bir bölümde verilen en çok hasar

static func ada(b: String) -> Dictionary:
	if not Kayit.veri.rekor.has(b):
		Kayit.veri.rekor[b] = {"liste": [], "sure": {}, "seri": 0, "hasar": 0}
	return Kayit.veri.rekor[b]

## Sonsuz modda bitirilen en derin kat. Eski kayıtlarda "derinlik" alanında durur.
static func kat(b: String) -> int:
	return maxi(0, int(Kayit.veri.derinlik.get(b, 0)) - int(Veri.BOLGELER[b].bolum_sayisi))

static func daha_iyi(p: Dictionary, q: Dictionary) -> bool:
	return int(p.kat) > int(q.kat) or (int(p.kat) == int(q.kat) and float(p.sure) < float(q.sure))

static func sure_yaz(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]

## Bölüm sonunda çağrılır; rekorları işler ve önceki rekorla karşılaştırma satırlarını döndürür:
## {ad, simdi, once, yeni}. once "" ise ilk kez kaydedilmiştir. Derinlik henüz güncellenmemiş olmalı.
static func isle(z, kazandi: bool, hasar: int) -> Array:
	var r := ada(z.bolge)
	var satir := []
	var son := int(Veri.BOLGELER[z.bolge].bolum_sayisi)
	var sonsuz: bool = z.bolum > son and not z.zor_mod
	if kazandi:
		if sonsuz:
			var k: int = z.bolum - son
			var once := kat(z.bolge)
			satir.append({"ad": "Derinlik", "simdi": "%d. kat" % k, "once": "%d. kat" % once if once > 0 else "", "yeni": k > once})
			var y := {"kahraman": z.ben().id, "kat": k, "sure": snappedf(z.sure, 0.1), "seri": z.en_seri, "oldurulen": z.oldurulen}
			var eski: Array = r.liste.filter(func(q): return q.kahraman == y.kahraman)
			if eski.is_empty() or daha_iyi(y, eski[0]):
				r.liste = r.liste.filter(func(q): return q.kahraman != y.kahraman)
				r.liste.append(y)
				r.liste.sort_custom(daha_iyi)
		var an := ("z%d" if z.zor_mod else "%d") % z.bolum
		var onc := float(r.sure.get(an, 0.0))
		satir.append({"ad": "Süre", "simdi": sure_yaz(z.sure), "once": sure_yaz(onc) if onc > 0.0 else "", "yeni": onc == 0.0 or z.sure < onc})
		if onc == 0.0 or z.sure < onc:
			r.sure[an] = snappedf(z.sure, 0.1)
	for q in [["En uzun seri", "seri", z.en_seri], ["Verilen hasar", "hasar", hasar]]:
		var o := int(r[q[1]])
		satir.append({"ad": q[0], "simdi": str(q[2]), "once": str(o) if o > 0 else "", "yeni": int(q[2]) > o})
		r[q[1]] = maxi(o, int(q[2]))
	return satir
