extends SceneTree
## The photo booth (booth.gd), rainy evenings (weather.gd) and the first-kiss place (kiss_place.gd), and that a date
## at the market on a rainy evening carries all of them through main.
const B := preload("res://scripts/features/booth.gd")
const W := preload("res://scripts/features/weather.gd")
const K := preload("res://scripts/features/kiss_place.gd")
const Album := preload("res://scripts/features/album.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
var fails := 0
var checks := 0
var main
var f := 0
var _rev := 0
func _ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", m)
func _shape(st: Array, who: String) -> void:
	for s in st:
		match String(s[0]):
			"n": _ok(String(s[1]) != "", "%s: narration" % who)
			"s": _ok(s[1] in MOODS and String(s[2]) != "", "%s: mood %s" % [who, s[1]])
			"c":
				_ok((s[1] as Array).size() == 3, "%s: three replies" % who)
				for c in s[1]:
					_ok(int(c[1]) == 1, "%s: every reply +1" % who)
					_shape(c[2], who)
			_: _ok(false, "%s: step %s" % [who, s[0]])
func _initialize() -> void:
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		var s := {"evenings": 5}
		_ok(B.steps(s, id, "pier").is_empty(), "%s: no booth away from the market" % id)
		for k in 3:
			var st := B.steps(s, id, "market")
			_ok(not st.is_empty(), "%s: strip %d" % [id, k + 1])
			_shape(st, id)
		_ok(B.steps(s, id, "market").is_empty(), "%s: three strips at most" % id)
		_ok(Album.has(s, id, "booth_1") and Album.has(s, id, "booth_3"), "%s: strips in the album" % id)
	# rain: about one in five, never two in a row, never the first two
	var s2 := {"seed": 7}
	var rainy := 0
	for ev in range(1, 61):
		var r := W.rain_on(s2, ev)
		if r:
			rainy += 1
			_ok(ev > 2 and not W.rain_on(s2, ev - 1), "rain on %d: never early, never twice running" % ev)
	_ok(rainy >= 5 and rainy <= 20, "rain now and then (%d of 60)" % rainy)
	var rev := 3
	while not W.rain_on(s2, rev):
		rev += 1
	s2.evenings = rev - 1
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		var st := W.steps(s2, id, "market")
		_ok(st.size() == 2 and String(st[0][1]) == W.PLACE_LINES.market, "%s: the market in the rain" % id)
	_ok(W.steps(s2, "aria", "galley")[0][1] == W.INDOOR, "indoors: rain on the windows")
	# kiss place
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		var s3 := {"evenings": 4, "nights": {}}
		K.note(s3, id, "pier")
		K.note(s3, id, "cliff")
		_ok(s3.kiss_place[id] == "pier", "%s: the first place is kept" % id)
		s3.evenings = 6
		_ok(K.steps(s3, id, "pier").is_empty(), "%s: not straight away" % id)
		s3.evenings = 10
		_ok(K.steps(s3, id, "cliff").is_empty(), "%s: only there" % id)
		var a := K.steps(s3, id, "pier")
		_ok(not a.is_empty(), "%s: the first callback" % id)
		_shape(a, id)
		s3.evenings = 20
		_ok(K.steps(s3, id, "pier").is_empty(), "%s: the second waits until you're together" % id)
		s3.nights[id] = 1
		var b := K.steps(s3, id, "pier")
		_ok(not b.is_empty(), "%s: the second callback" % id)
		s3.evenings = 40
		_ok(K.steps(s3, id, "pier").is_empty(), "%s: twice at most" % id)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_rev = rev
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main.save.seed = 7
		main.save.evenings = _rev - 1
		main.save["booth"] = {}
		main._start_date("mara", "market")
		var txt := str(main._queue)
		_ok(txt.contains("awnings") and txt.contains("photo booth"), "rain and the booth reach the date")
		_ok(main.root.find_child("Rain", true, false) != null, "rain on the date screen")
		print("extras_test: %d checks, %d failed" % [checks, fails])
		print("PASS" if fails == 0 else "FAIL")
		quit(1 if fails > 0 else 0)
	return false
