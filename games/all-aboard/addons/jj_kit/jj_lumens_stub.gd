extends RefCounted
## Lumens wallet STUB. No backend, no account, no network. Placeholder until the Artache bank exists.
##
## What the stub copies from the decided Lumens rules:
## - One wallet shared by every jar on this computer (one file in the user's data folder, outside any one game).
## - Lumens only flow OUT of the wallet into a game (convert_into_game). There is no API for a game to add Lumens.
## - Never bought or sold; there is no store hook here and there never will be.
## - A new wallet starts close to full (START of CAP).
## What it leaves to the real bank: the automatic allowance that refills to the cap, community payouts,
## the conversion rate per game, refunds when a game shuts down. dev_refill() exists only for testing.

const CAP := 50
const START := 40
const STUB_NOTE := "Lumens are a placeholder here: a local stub with no bank behind it."

var balance := START
var cap := CAP
var history: Array = []  # [{t, amount, game, why}]
var path := ""
var game_id := "jar"


static func default_path() -> String:
	# The web build keeps only user:// (IndexedDB); anything else is lost on reload and Lumens would refill.
	if OS.has_feature("web"):
		return "user://lumens-stub.json"
	return OS.get_data_dir().path_join("Artache").path_join("lumens-stub.json")


## Opens (or creates) the shared stub wallet. Pass a path in tests.
static func open(for_game: String, at_path: String = "") -> RefCounted:
	var w = load("res://addons/jj_kit/jj_lumens_stub.gd").new()
	w.game_id = for_game
	w.path = at_path if at_path != "" else default_path()
	w._load()
	return w


func convert_into_game(amount: int, why: String = "") -> bool:
	if amount <= 0 or amount > balance:
		return false
	balance -= amount
	history.append({"t": int(Time.get_unix_time_from_system()), "amount": amount, "game": game_id, "why": why})
	if history.size() > 200:
		history = history.slice(history.size() - 200)
	_save()
	return true


## Testing only. The real allowance is the bank's job, never a game's.
func dev_refill() -> void:
	balance = cap
	_save()


func _load() -> void:
	if path == "" or not FileAccess.file_exists(path):
		_save()
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	if d is Dictionary:
		balance = clampi(int(d.get("balance", START)), 0, CAP)
		history = d.get("log", [])


func _save() -> void:
	if path == "":
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"stub": true, "note": STUB_NOTE, "balance": balance, "cap": cap, "log": history}, "\t"))
