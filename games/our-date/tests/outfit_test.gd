extends SceneTree
## Outfits resolve with fallbacks; pajamas only for verified adult dates.
const O := preload("res://scripts/outfits.gd")
func _init() -> void:
	var fails := 0
	var base := O.path("aria", "bright", "")
	if base != "res://assets/figures/aria_bright.png": fails += 1; print("FAIL base ", base)
	if O.path("aria", "bright", "nope") != base: fails += 1; print("FAIL missing outfit fallback")
	# Charlotte has been a verified adult date since v1.3; a friendship-only crew member never gets pajamas.
	if O.pajama("laura", false, 0) != "": fails += 1; print("FAIL non-date pajama")
	if O.pajama("charlotte", false, 0) == "": fails += 1; print("FAIL charlotte pajama missing")
	var l := O.list("aria")
	print("aria outfits: ", l)
	if O.has("aria", "test-dress"):
		if not "test-dress" in l: fails += 1; print("FAIL list")
		if O.path("aria", "dozing", "test-dress") != "res://assets/figures/outfits/aria/aria_test-dress_neutral.png": fails += 1; print("FAIL mood fallback")
		if O.pajama("aria", false, 3) != "pajamas-neat": fails += 1; print("FAIL pajama ", O.pajama("aria", false, 3))
		if "pajamas-neat" in l: fails += 1; print("FAIL pajamas listed")
	print("outfit_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
