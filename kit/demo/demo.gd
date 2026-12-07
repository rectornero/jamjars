extends Control
## Kit demo: the banner screen with placeholder banners, 200 Mulch and the Lumens stub.
## Run: godot --path kit   (F to grant 50 Mulch, G toggles Open the greenhouse, M toggles reduced motion)

const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const Demo := preload("res://demo/demo_banners.gd")

var gacha
var settings


func _ready() -> void:
	settings = S.new()
	settings.path = "user://demo_settings.cfg"
	gacha = G.new(7)
	gacha.wallet = W.open("kit-demo", OS.get_user_data_dir().path_join("demo-lumens.json"))
	for b in Demo.banners():
		gacha.add_banner(b)
	gacha.add_resource("mulch", 200)
	var theme = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://demo/theme", {
		"banner": "merch_banner_grimgor",
		"fonts": {"title": load("res://demo/fonts/MetalMania-Regular.ttf"), "accent": load("res://demo/fonts/NewRocker-Regular.ttf")},
		"colors": {"rarity": {"common": Color("#bfe3c8"), "rare": Color("#c9a6dc"), "epic": Color("#7b3fe4"), "legend": Color("#ff9a3c")}},
		"lines": {"rummage": ["Mine. Mine. ...Fine.", "Don't touch the good ones. Those are all the good ones."], "legend": "I didn't hoard it. It hoarded me."},
	})
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	panel.setup(gacha, settings, {}, {"mulch": "Mulch", "lumens": "Lumens"}, theme)
	add_child(panel)
	panel.closed.connect(func(): get_tree().quit())


func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed():
		return
	match (e as InputEventKey).keycode:
		KEY_F: gacha.add_resource("mulch", 50)
		KEY_G: gacha.unlock_all(not gacha.greenhouse)
		KEY_M: settings.set_value("reduce_motion", not settings.get_value("reduce_motion"))
