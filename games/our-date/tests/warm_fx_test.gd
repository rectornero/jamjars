extends SceneTree
## Warm FX smoke test: warm light at 0.7 over a background, a note half-written, every sfx generated.
var f := 0
var card
var light
var sfx
var errs := 0

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var bg := TextureRect.new()
	bg.texture = load("res://assets/bg/galley.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	light = load("res://scripts/warm/warm_light.gd").new()
	light.size = Vector2(1280, 720)
	root.add_child(light)
	light.setup(false)
	light.set_warmth(0.7)
	sfx = load("res://scripts/warm/warm_sfx.gd").new()
	root.add_child(sfx)
	sfx.setup(0.0)
	for n in ["thump", "chime", "rustle", "pop", "hum", "seal"]:
		var st: AudioStreamWAV = sfx._cache.get(n)
		if st == null or st.data.size() < 200:
			errs += 1
		print("sfx %s: %d bytes" % [n, 0 if st == null else st.data.size()])
	card = load("res://scripts/warm/note_card.gd").new()
	card.size = Vector2(1280, 720)
	root.add_child(card)
	card.sound.connect(func(n): print("sound: ", n); sfx.play(n))
	card.show_note("For Aria", "I kept the lamp lit on the quarterdeck, the way you said you liked it. If you come up after the watch, there's tea, and a blanket, and nobody else. No pressure. Just... I'd like that.", Color("#e46b8a"), false, func(): print("closed"))

func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		for n in ["thump", "chime", "rustle", "pop", "hum", "seal"]:
			sfx.play(n, 1.0)
	if f == 50:
		card.open_now(0.5)
	if f == 58:
		var img := root.get_texture().get_image()
		img.save_png("/tmp/warm_fx.png")
		print("saved /tmp/warm_fx.png warmth=%.2f" % light.get_warmth())
		card.visible = false
	if f == 40:
		root.get_texture().get_image().save_png("/tmp/warm_fx_seal.png")
	if f == 62:
		root.get_texture().get_image().save_png("/tmp/warm_fx_light.png")
		print("warm_fx_test: %s" % ("PASS" if errs == 0 else "FAIL"))
		return true
	return false
