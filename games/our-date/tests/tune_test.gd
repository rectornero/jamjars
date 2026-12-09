extends SceneTree
## Her little tune (tune.gd): four tunes, levels by closeness and nights, a seamless loop per level that grows
## (more layers = more energy), and her room plays it.
const T := preload("res://scripts/features/tune.gd")
const N := preload("res://scripts/needs.gd")
var fails := 0
var checks := 0
var main
var f := 0
func _ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", m)
func _energy(st: AudioStreamWAV) -> float:
	var d := st.data
	var e := 0.0
	for i in range(0, d.size(), 64):
		e += absf(d.decode_s16(i))
	return e
func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	for id in ["aria", "delia", "clem", "mara"]:
		_ok((T.TUNES[id].mel as Array).size() == 32 and (T.TUNES[id].ch as Array).size() == 4, "%s: 8 bars, 4 chords" % id)
		var st0 := T.stream(id, 0)
		var st3 := T.stream(id, 3)
		_ok(st0 != null and st0.loop_mode == AudioStreamWAV.LOOP_FORWARD and st0.loop_end == st0.data.size() / 2, "%s: a seamless loop" % id)
		_ok(st3.data != st0.data, "%s: level 3 adds to it" % id)
		_ok(T.stream(id, 0) == st0, "%s: cached" % id)
	print("built 8 loops in %d ms" % (Time.get_ticks_msec() - t0))
	var s := {"nights": {}, "needs": {}}
	_ok(T.level(s, "aria") == 0, "level 0 at the start")
	N.nudge(s, "aria", "closeness", 15)
	_ok(T.level(s, "aria") >= 1, "closer, fuller (%d)" % T.level(s, "aria"))
	s.nights["aria"] = 1
	_ok(T.level(s, "aria") == 3, "after a night: the bell")
	_ok(T.stream("charlotte", 0) == null, "paused dates: none yet")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main._pick_place("mara")
	if f == 60:
		var tp = main.root.find_child("Tune", true, false)
		_ok(tp != null and tp.playing, "her room plays her tune")
		_ok(not main.music.playing, "the music steps aside")
		main._pick_date()
	if f == 64:
		_ok(main.music.playing, "the music comes back outside her room")
		print("tune_test: %d checks, %d failed" % [checks, fails])
		print("PASS" if fails == 0 else "FAIL")
		quit(1 if fails > 0 else 0)
	return false
