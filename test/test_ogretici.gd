extends RefCounted
## Öğreticiyi botla dener: --test modul=test_ogretici [cikti=/klasor]. Bütün ipuçları yapılınca kapanmalı.

func calis(t) -> void:
	Ogretici.zorla = true
	var z = load("res://scripts/zindan.gd").new()
	z.kur("ayaz", 1, int(t.a.tohum))
	z.bot = t
	t.add_child(z)
	var goster: bool = t.a.cikti != "" and DisplayServer.get_name() != "headless"
	if goster:  # yalnızca --fixed-fps ile; GPU parçacığı eklenirse kaldır
		RenderingServer.render_loop_enabled = false
	var o = z.oyuncular[0]
	o.maxcan = 9999.0
	var gorulen: Array = []
	var kare := 0
	while not z.bitti and kare < 60 * 300 and not Kayit.veri.ogretici.has("bitti"):
		await t.get_tree().physics_frame
		kare += 1
		o.can = o.maxcan
		if z.durdu:
			z.hud._sec(0) if not z.hud.secenekler.is_empty() else z.hud._kapat()
		var c = z.hud.get_node_or_null("Ogretici")
		if c and c._simdi != "" and c._t > 0.3 and not gorulen.has(c._simdi):
			gorulen.append(c._simdi)
			print("OGRETICI %5.1f sn: %s" % [z.sure, " | ".join(c._icerik().slice(0, 2))])
			if goster:
				await t.get_tree().process_frame
				RenderingServer.force_draw(false)
				t.get_viewport().get_texture().get_image().save_png("%s/ogretici_%s.png" % [t.a.cikti, c._simdi])
	print("SONUC test_ogretici gorulen=", gorulen, " yapilan=", Kayit.veri.ogretici, " tekrar_gosterilir=", Ogretici.gerekli(z))
	z.queue_free()
