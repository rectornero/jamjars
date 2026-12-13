extends SceneTree
## One Keepsake Capsule (one game plan): barley saved in the old crew game moves into Postcards once, one for one,
## the afternoon pays Postcards, and the Little Contract stays hidden in the afternoon.
const State := preload("res://scripts/place/state.gd")
const SaveIO := preload("res://scripts/save_io.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
var pr
var host: G
var dating := {"name": "Robin", "evenings": 4}
var t := 0
var ok := true

func _initialize() -> void:
	var old := State.new()
	old.player_name = "Robin"
	old.gacha_state = {"resources": {"barley": 25}}
	SaveIO.write_json(State.SAVE_PATH, old.to_dict())
	host = G.new(1)
	host.add_resource("postcards", 3)
	pr = load("res://scripts/place/place_root.gd").new()
	pr.host_save = dating
	pr.host_gacha = host
	pr.day = 5
	pr.shot_mode = true
	root.add_child(pr)

func _process(_d: float) -> bool:
	t += 1
	if t == 3:
		if host.balance("postcards") != 28 or pr.gacha.balance("barley") != 0 or int(dating.get("barley_moved", -1)) != 25:
			ok = false; print("FAIL barley not moved: postcards ", host.balance("postcards"), " barley ", pr.gacha.balance("barley"))
		pr._move_barley()   # a second time moves nothing
		if host.balance("postcards") != 28:
			ok = false; print("FAIL barley moved twice")
		if _finds_text(pr, "Little Contract"):
			ok = false; print("FAIL Little Contract still shows in the afternoon")
		pr.st.sit("nero")
		pr._end_afternoon()
		if host.balance("postcards") <= 28 or pr.gacha.balance("barley") != 0:
			ok = false; print("FAIL the afternoon did not pay Postcards: ", host.balance("postcards"))
		SaveIO.wipe(State.SAVE_PATH)
		print("capsule_test: ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false

func _finds_text(n: Node, s: String) -> bool:
	if (n is Label or n is Button) and str(n.text).contains(s):
		return true
	if "word" in n and str(n.get("word")).contains(s):   # pen buttons draw their word
		return true
	for c in n.get_children():
		if _finds_text(c, s):
			return true
	return false
