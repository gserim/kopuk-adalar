class_name OrtakGorunum
## Birlikte oyunun 3B görüntüsü: yere düşen arkadaş, közü ve kaldırma halkası, oyuncu renkli halkalar. g: gorunum.gd

## Düşmüş ya da ayrılmış oyuncuyu çizer; çizdiyse true döner. Kalkınca duruşunu geri verir.
static func oyuncu(g, o, f: Figur) -> bool:
	if o.can > 0.0 and not o.ayrildi:
		if f.has_meta("dustu"):
			f.remove_meta("dustu")
			f.rotation.x = 0.0
			f.rotation.z = 0.0
		if f.has_meta("koz"):
			f.get_meta("koz").visible = false
		return false
	f.visible = not o.ayrildi
	if o.ayrildi:
		return true
	if not f.has_meta("koz"):
		var k := Node3D.new()
		k.add_child(g._yassi("halka", Color("ff8a3b")))
		k.add_child(g._yassi("disk", Color(1.0, 0.55, 0.2, 0.22)))
		k.add_child(g._yassi("halka", Color("8df0a0")))
		g.add_child(k)
		f.set_meta("koz", k)
		f.tree_exited.connect(k.queue_free)
	if not f.has_meta("dustu"):
		f.set_meta("dustu", true)
		f.kahraman_anim({"faz": 0.0, "yuru": 0.0, "saldiri": -1.0, "kombo": 0, "siper": false})
		f.parla(false)
		for ad in ["sip", "guc"]:
			if f.has_meta(ad): f.get_meta(ad).visible = false
	f.position = g.yer(o.poz, 0.22)
	f.rotation = Vector3(-PI / 2 + 0.04 * sin(g.z.t * 2.0), g._yon(o.bak), 0.0)  # sırtüstü, hafif soluyor
	var k: Node3D = f.get_meta("koz")
	k.visible = true
	k.position = g.yer(o.poz, 0.05)
	var q := clampf(o.dus_t / Ortak.koz_suresi(o), 0.0, 1.0)
	var r: float = 0.35 + 0.55 * q
	k.get_child(0).scale = Vector3(r, 0.4, r)
	k.get_child(0).material_override.albedo_color = Color("ff8a3b") if q > 0.0 else Color("6a6f92")
	k.get_child(1).scale = Vector3(r, 1, r) * (1.0 + 0.06 * sin(g.z.t * 6.0))
	k.get_child(1).visible = q > 0.0
	k.get_child(2).visible = o.kaldir > 0.0
	k.get_child(2).scale = Vector3(1.15 * o.kaldir + 0.01, 0.6, 1.15 * o.kaldir + 0.01)
	return true

## Kalabalıkta kim kimdir belli olsun: her oyuncunun ayağında kendi renginde ince halka.
static func guncelle(g) -> void:
	for o in g.z.oyuncular:
		if o._n == null or not is_instance_valid(o._n):
			continue
		var f: Figur = o._n
		if not f.has_meta("renk"):
			var h: MeshInstance3D = g._yassi("halka", Color(Veri.KAHRAMANLAR[o.id].renk, 0.7))
			h.scale = Vector3(0.36, 0.18, 0.36)
			g.add_child(h)
			f.set_meta("renk", h)
			f.tree_exited.connect(h.queue_free)
		var h: MeshInstance3D = f.get_meta("renk")
		h.visible = f.visible and o.can > 0.0
		h.position = g.yer(o.poz, 0.03)
