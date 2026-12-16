extends SceneTree
## Friend codes round-trip and reject junk; a friend match plays to the end with their band and Headliner.
const S := preload("res://scripts/battle/battle_screen.gd")
var main
var f := 0
var fails := 0
func ok(c: bool, w: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", w)
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		var b = main.battle_root
		main.save["battle_arch"] = "grim"
		main.save["gardener"] = {"outfit": 3, "skull": 2, "hat": 4, "tool": 1}
		main.save["quiet"] = {"cells": [{"t": "soil", "p": {"species": "moss", "form": "F"}}]}
		main.save["headliner_i"] = 1
		var code: String = b.my_code()
		var d: Dictionary = S.read_code(code)
		ok(d.arch == "grim", "band survives the code")
		ok(d.g.hat == 4 and d.g.outfit == 3, "gardener survives the code")
		ok(d.hl.sp == "moss" and d.hl.big, "headliner survives the code")
		ok(S.read_code("hello").is_empty(), "junk is refused")
		ok(S.read_code(code.substr(0, code.length() - 1) + "0").is_empty() or code.ends_with("0"), "a bad checksum is refused")
		ok(S.read_code("  " + code + "\n") == d, "spaces and newlines are fine")
		b.friend = d
		b.start("pit")
		ok(b.R.arch_of(1) == "grim", "the bot plays the friend's band")
		ok(b.R.side[1].hand.has("hl_moss"), "the friend's Headliner is in the bot's hand")
		for i in 40:
			if b.R.phase == "over":
				break
			b.R.bot_plan(0)
			b.R.end_planting()
		ok(b.R.phase == "over", "a friend match ends")
		print("battle_friend_test: %d failures" % fails)
		quit()
	return false
