extends RefCounted
## Per-jar look for the gacha panel. A jar keeps its art in one folder with these file names
## (the Contrary Garden look thread's names), then calls:
##   var theme = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {...})
## Every key is optional: a missing file falls back to the plain code-drawn look.
##
## Files (PNG at 2x unless opts.art_scale says otherwise):
##   <banner>.png                 banner scene (opts.banner, default "merch_banner"), with a blank sign plank
##   pennant_card_<rarity>.png    owned card; pennant_card_<rarity>_unknown.png; pennant_card_back.png
##   sigil_<rarity>.png           rarity mark (colour AND shape)
##   panel_thorn_dark.png / panel_thorn_paper.png   9-slice panels
##   button_<state>.png / button_primary_<state>.png  states: normal, hover, pressed, disabled
##
## opts: banner, sign (Rect2 in 0..1 of the banner where the title goes), art_scale (default 0.5),
##   panel_margin (40 at 1x), button_margin (Vector2(20, 18) at 1x), fonts {title, body, accent},
##   colors {ink, bone, velvet, blood, spectre, gold, rarity {common, rare, epic, legend}},
##   lines {rummage: [..], legend: ".."}, sounds {common, rare, epic, legend, toss}

const RARITY_IDS := ["common", "rare", "epic", "legend"]
const STATES := ["normal", "hover", "pressed", "disabled"]


static func from_folder(dir: String, opts: Dictionary = {}) -> Dictionary:
	var sc: float = opts.get("art_scale", 0.5)
	var t := {"cards": {}, "cards_unknown": {}, "sigils": {}, "button": {}, "button_primary": {}}
	t["banner"] = _tex(dir, opts.get("banner", "merch_banner"), 1.0)
	t["sign"] = opts.get("sign", Rect2(0.396, 0.15, 0.292, 0.11))
	t["card_back"] = _tex(dir, "pennant_card_back", 1.0)
	for r in RARITY_IDS:
		t.cards[r] = _tex(dir, "pennant_card_" + r, 1.0)
		t.cards_unknown[r] = _tex(dir, "pennant_card_%s_unknown" % r, 1.0)
		t.sigils[r] = _tex(dir, "sigil_" + r, 1.0)
	var pm: int = opts.get("panel_margin", 40)
	t["panel_dark"] = _box(_tex(dir, "panel_thorn_dark", sc), pm, pm)
	t["panel_paper"] = _box(_tex(dir, "panel_thorn_paper", sc), pm, pm)
	var bm: Vector2 = opts.get("button_margin", Vector2(20, 18))
	for s in STATES:
		t.button[s] = _box(_tex(dir, "button_" + s, sc), int(bm.x), int(bm.y), false)
		var p = _tex(dir, "button_primary_" + s, sc)
		t.button_primary[s] = _box(p, int(bm.x), int(bm.y), false) if p != null else t.button[s]
	t["fonts"] = opts.get("fonts", {})
	t["colors"] = opts.get("colors", {})
	t["lines"] = opts.get("lines", {})
	t["sounds"] = opts.get("sounds", {})
	return t


static func _tex(dir: String, name: String, scale: float):
	var path := dir.path_join(name + ".png")
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path)
	if is_equal_approx(scale, 1.0):
		return tex
	var img := tex.get_image()
	if img == null:
		return tex
	img.decompress()
	img.resize(maxi(1, int(img.get_width() * scale)), maxi(1, int(img.get_height() * scale)), Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)


static func _box(tex, mx: int, my: int, tile := true):
	if tex == null:
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = mx; sb.texture_margin_right = mx
	sb.texture_margin_top = my; sb.texture_margin_bottom = my
	sb.content_margin_left = mx * 0.7; sb.content_margin_right = mx * 0.7
	sb.content_margin_top = my * 0.5; sb.content_margin_bottom = my * 0.5
	if tile:
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb
