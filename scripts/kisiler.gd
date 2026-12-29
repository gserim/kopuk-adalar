class_name Kisiler
## Hikâyede görünen, oynanmayan kişilerin modelleri. Figur.yap tanımadığı adı buraya sorar.

const KIM := {
	"zarife": {"ad": "Zarife", "unvan": "Son postacı", "renk": Color("8fc0ff")},
	"kuskun": {"ad": "Küskün", "unvan": "Somurtkan bulut", "renk": Color("b9c0dc")},
	"kuskun_kucuk": {"ad": "Küskün", "unvan": "Hafiflemiş bulut", "renk": Color("dfe9ff")},
}

static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

static func kur(f: Figur, ad: String) -> void:
	match ad:
		"zarife": _zarife(f)
		"kuskun": _kuskun(f, 1.0, Color("8790b4"), Color("6b7398"))
		"kuskun_kucuk": _kuskun(f, 0.62, Color("eef3ff"), Color("cbd6f0"))
		_: f.parca("govde", V(0, 0.4, 0), Kalip.new().kure(V(0, 0, 0), 0.3, Color("8d94c9")))

static func _zarife(f: Figur) -> void:
	var ten := Color("e6b48c"); var sac := Color("d9dbe6"); var ma := Color("35559c"); var ku := Color("d1503f"); var al := Color("f0c24f")
	var g := Kalip.new().etek(V(0, -0.04, 0), 0.3, 0.42, ma).halka(V(0, -0.2, 0), 0.275, al, Vector3.ZERO, 0.6)
	g.halka(V(0, 0.17, 0), 0.15, ku, Vector3.ZERO, 1.9).kutu(V(0.05, 0.08, 0.17), V(0.07, 0.17, 0.04), ku, V(-14, 0, -10))
	for y in [0.02, -0.09]: g.kure(V(-0.03, y, 0.235 - y * 0.35), 0.024, al)
	# omuzdan çapraz inen posta çantası
	for i in 9:
		var u := i / 8.0
		g.kure(V(lerpf(-0.17, 0.27, u), lerpf(0.17, -0.12, u), 0.13 + 0.12 * sin(u * PI)), V(0.035, 0.035, 0.02), Color("8a5a3c"))
	g.kutu(V(0.3, -0.16, 0.08), V(0.1, 0.2, 0.26), Color("a56a3f"), V(0, 0, 8)).kutu(V(0.355, -0.12, 0.08), V(0.03, 0.12, 0.27), Color("8a5230"), V(0, 0, 8)).kutu(V(0.31, -0.02, 0.1), V(0.02, 0.12, 0.17), Color("fffaf0"), V(0, 0, -6))
	var b := f._yuz(Kalip.new(), ten)
	b.kure(V(0, 0.05, -0.06), V(0.325, 0.27, 0.285), sac).kure(V(0.0, 0.1, -0.33), 0.135, sac)
	b.kure(V(-0.13, 0.15, 0.17), V(0.15, 0.08, 0.1), sac, V(0, 0, 24)).kure(V(0.13, 0.15, 0.17), V(0.15, 0.08, 0.1), sac, V(0, 0, -24))
	for x in [-0.115, 0.115]: b.halka(V(x, -0.02, 0.285), 0.082, al, V(90, 0, 0), 0.7)
	b.kutu(V(0, -0.01, 0.295), V(0.06, 0.014, 0.014), al)
	for x in [-0.07, 0.07]: b.kure(V(x * 1.6, -0.14, 0.235), V(0.03, 0.008, 0.01), ten.darkened(0.2))
	# yana yatık postacı kepi
	var k := Kalip.new().boru(V(0, 0.0, 0), 0.23, 0.1, ma).kure(V(0, 0.06, 0), V(0.26, 0.09, 0.25), ma).halka(V(0, -0.03, 0), 0.23, al, Vector3.ZERO, 0.6)
	k.kure(V(0, -0.05, 0.2), V(0.17, 0.022, 0.12), Color("22305e"), V(14, 0, 0)).kutu(V(0, 0.04, 0.245), V(0.13, 0.085, 0.02), Color("fffaf0")).kutu(V(-0.03, 0.05, 0.257), V(0.075, 0.014, 0.012), ku, V(0, 0, -28)).kutu(V(0.03, 0.05, 0.257), V(0.075, 0.014, 0.012), ku, V(0, 0, 28))
	Kostum._koy(b, k, V(0.03, 0.3, -0.02), V(-6, 0, -9))
	f._iskelet(g, b, ma, ten, Color("4a3328"), 0.06)

## Yağmur bulutu: söylenmeyen lafları yedikçe büyür.
static func _kuskun(f: Figur, b: float, ac: Color, ko: Color) -> void:
	var g := Kalip.new()
	for q in [[0, 0, 0, 0.36], [0.28, -0.04, 0.02, 0.27], [-0.29, -0.03, 0.0, 0.26], [0.13, 0.22, -0.04, 0.26], [-0.15, 0.2, -0.02, 0.24], [0.46, -0.1, -0.03, 0.17], [-0.46, -0.09, -0.03, 0.16], [0, 0.05, -0.2, 0.32]]:
		g.kure(V(q[0], q[1], q[2]) * b, q[3] * b, ac if q[1] > -0.02 or q[0] == 0 else ac.lerp(ko, 0.35))
	for i in 5: g.kure(V((i - 2) * 0.17, -0.2 + 0.03 * absf(i - 2.0), 0.02) * b, V(0.14, 0.1, 0.16) * b, ko)
	var iyi := b < 0.9
	for x in [-1.0, 1.0]:
		g.kure(V(0.13 * x, 0.02, 0.335) * b, V(0.045, 0.06 if iyi else 0.045, 0.025) * b, Figur.GOZ).kure(V(0.13 * x + 0.015, 0.045, 0.358) * b, 0.015 * b, Color.WHITE)
		g.kutu(V(0.13 * x, 0.125 if iyi else 0.085, 0.33) * b, V(0.12, 0.024, 0.03) * b, ko.darkened(0.35), V(0, 0, (-16 if iyi else 17) * x))
		g.kure(V(0.22 * x, -0.06, 0.29) * b, V(0.05, 0.03, 0.02) * b, Color("ff9ab0"))
		# ağız: küsken aşağı, barışınca yukarı kıvrık
		g.kutu(V(0.032 * x, -0.09, 0.352) * b, V(0.082, 0.02, 0.02) * b, Figur.GOZ, V(0, 0, (24 if iyi else -24) * x))
	if iyi:
		for i in 6: g.kure(V(cos(PI * i / 5.0) * 0.34, 0.42 + sin(PI * i / 5.0) * 0.16, -0.05) * b, 0.045 * b, [Color("ff7a6b"), Color("ffb04a"), Color("ffe36b"), Color("8fe08a"), Color("7fc4ff"), Color("b98af0")][i])
	f.parca("govde", V(0, 0.68, 0), g)
	var d := Kalip.new()
	for i in 4: d.kure(V(-0.24 + i * 0.16, -0.06 - 0.07 * (i % 2), 0.03) * b, V(0.026, 0.05, 0.026) * b, Color("7fc4ff"))
	if not iyi: d.kristal(V(0.36, -0.1, 0.05) * b, 0.05 * b, 0.22 * b, Color("ffe36b"), V(180, 0, 14))
	f.parca("damla", V(0, 0.68 - 0.32 * b, 0), d)
