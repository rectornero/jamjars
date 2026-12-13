extends SceneTree
## The resort grows (scripts/features/resort.gd): places open by evening, loved place +1, avoided place tells why once.
##   godot --headless --path . -s tests/resort_test.gd
const R := preload("res://scripts/features/resort.gd")
var fails := 0
func _ok(c: bool, w: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", w)
func _initialize() -> void:
	_ok(R.open_places({"evenings": 0}).is_empty(), "nothing open on evening 1")
	_ok(R.open_places({"evenings": 2}) == ["market"], "market on evening 3")
	_ok(R.open_places({"evenings": 20}).size() == 4, "all four by evening 21")
	_ok(R.is_new({"evenings": 4}, "pier"), "pier new on evening 5")
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		var s := {}
		_ok(R.extra_steps(s, id, R.LOVES[id]) == [["heart", 1]], id + " loves +1")
		var w := R.extra_steps(s, id, R.AVOIDS[id])
		_ok(w.size() >= 4, id + " why the first time")
		var w2 := R.extra_steps(s, id, R.AVOIDS[id])
		_ok(w2.size() == 1 and String(w2[0][0]) == "s", id + " fine after")
		for pid in R.ORDER:
			_ok(R.line(id, pid).length() > 10, "%s line at %s" % [id, pid])
			_ok(ResourceLoader.exists(String(R.PLACES[pid].bg)), pid + " background")
		_ok(R.LOVES[id] != R.AVOIDS[id], id + " loves and avoids differ")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

var main
var f := 0
func _process(_d: float) -> bool:
	f += 1
	if f < 3:
		return false
	# the room board fits every place on screen
	main.save["evenings"] = 20
	main.save["hub_list"] = false
	main.save["hub_scene"] = {"aria": "together"}
	main._pick_place("aria")
	var go := 0
	for o in main.warm.hub_page.options:
		if o.kind == "go":
			go += 1
			_ok(o.position.y >= 60 and o.position.y + o.size.y <= 640, "board row on screen: " + o.key)
	_ok(go == 5 + 2 + 4, "eleven places on the board, got %d" % go)
	print("resort_test: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	return true
