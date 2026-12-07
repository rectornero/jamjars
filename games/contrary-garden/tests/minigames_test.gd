extends SceneTree
## Shed minigames 4 to 6 (Thorn Toss, Crowd Surf, Glass Scream) and the shared mini_kit.
## Rules only, no main: bots play each game with every plant type and stage.
## godot --headless --path games/contrary-garden -s tests/minigames_test.gd
const K := preload("res://scripts/minigames/mini_kit.gd")
const TossT := preload("res://scripts/minigames/thorn_toss.gd")
const SurfT := preload("res://scripts/minigames/crowd_surf.gd")
const ScreamT := preload("res://scripts/minigames/glass_scream.gd")
const DT := 1.0 / 60.0
var fails := 0
## one species per type
const BY_TYPE := {"epic": "daisy", "doom": "fern", "pit": "thistle", "grim": "moss"}

func ok(cond: bool, what: String) -> void:
	print(("ok   " if cond else "FAIL ") + what)
	if not cond:
		fails += 1

func plant(sp: String, form := "B", scars := 0) -> Dictionary:
	return {"type": "plant", "species": sp, "graft": "", "form": form, "scars": scars, "still": 0, "water": 2, "wilt": 0, "fury": 0}

func _init() -> void:
	_kit()
	_scream()
	_toss()
	_surf()
	print("\n%s: %d failures" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)

# ------------------------------------------------------------------ kit

func _kit() -> void:
	ok(K.lives(plant("daisy", "S")) == 1, "seedling has 1 life")
	ok(K.lives(plant("daisy", "B")) == 2, "adult has 2 lives")
	ok(K.lives(plant("daisy", "BF")) == 3, "final form has 3 lives")
	ok(K.lives(plant("daisy", "W")) == 3 and K.is_wild(plant("daisy", "W")), "wild has 3 lives and its twist")
	ok(is_equal_approx(K.scar_bonus(plant("rose", "B", 3)), 0.03), "scars widen timing by 15 ms each, max 2")
	ok(K.pay(2) == 6 and K.pay(1) == 4 and K.pay(0) == 2 and K.pay(-1) == 1, "pay table 6/4/2/1")
	ok(K.grade_from_ratio(0.9) == 2 and K.grade_from_ratio(0.6) == 1 and K.grade_from_ratio(0.3) == 0 and K.grade_from_ratio(0.1) == -1, "grades use the Shout-Off thresholds")
	ok(K.result("x", 2, 5, true).mulch == 0, "quitting pays nothing")
	ok(K.type_of(plant("nightshade")) == "grim", "type comes from the species")

# ------------------------------------------------------------------ glass scream

## Holds until the pitch reaches the zone centre (offset by miss), then lets go.
func scream_bot(g, miss := 0.0) -> void:
	g.play_now()
	var guard := 0
	while g.state == "play" and guard < 6000:
		guard += 1
		if not g.screaming:
			g._on_press(true)
		g.step(DT)
		if g.screaming and g.pitch + g.speed() * DT >= g.zone_centre() + miss:
			g._on_press(false)
	while g.state != "end" and guard < 9000:
		guard += 1
		g.step(DT)

func _scream() -> void:
	for ty in BY_TYPE:
		var g = ScreamT.new()
		g.begin(plant(BY_TYPE[ty], "B"))
		scream_bot(g)
		ok(g.res.grade == 2 and g.res.mulch == 6, "Glass Scream %s: a clean scream on every jar is PERFECT (%d pts)" % [ty, g.pts])
		ok(g.t < 30.0, "Glass Scream %s: five jars take %.1f s" % [ty, g.t])
		g.free()
	# releasing far too early cracks the voice; a seedling has one life
	var s = ScreamT.new()
	s.begin(plant("daisy", "S"))
	s.play_now()
	s._on_press(true)
	for i in 12:
		s.step(DT)
	s._on_press(false)
	ok(s.state == "end" and s.res.grade == -1, "Glass Scream: a seedling's one bad release ends it CRACKED")
	s.free()
	# holding past the top cracks too
	s = ScreamT.new()
	s.begin(plant("fern", "B"))
	s.play_now()
	s._on_press(true)
	for i in 400:
		s.step(DT)
	ok(s.lives == 1 and s.choked, "Glass Scream: screaming past the top costs a life")
	s.free()
	# wild: each shatter breaks the next jar too
	s = ScreamT.new()
	s.begin(plant("daisy", "W"))
	scream_bot(s)
	ok(s.broken.count(0) == 0 and s.res.grade == 2, "Glass Scream wild: the next jar shatters too (%d pts)" % s.pts)
	s.free()
	# scars widen the zone
	var a = ScreamT.new()
	a.begin(plant("thistle", "B", 0))
	var b = ScreamT.new()
	b.begin(plant("thistle", "B", 2))
	ok(b.half_zone() > a.half_zone(), "Glass Scream: scars widen the sweet zone")
	a.free()
	b.free()

# ------------------------------------------------------------------ thorn toss

## Aims at the lowest standing can (or the shelf for Doom) by searching the throw's path.
func toss_aim(g) -> Vector2:
	var target := Rect2()
	var found := false
	for c in g.cans:
		if not c.down:
			target = g.can_rect(c).grow(-2)
			if g.ty == "doom":
				target = g.shelf_rect(c.shelf)
			found = true
			break
	if not found:
		return Vector2(900, 300)
	var best := Vector2(900, 300)
	var bd := 1e9
	for k in 240:
		var ang := deg_to_rad(-70.0 + k * 0.35)
		var a: Vector2 = g.LAUNCH + Vector2.from_angle(ang) * 400.0
		var pts: PackedVector2Array = g.path(a, 200, 0.008)
		var risky := false
		for p in pts:
			if g.WAVES[g.wave].teapot and g.teapot_ok and p.distance_to(g.TEAPOT) < 44.0:
				risky = true
		if risky:
			continue
		for p in pts:
			var d := p.distance_to(target.get_center())
			if d < bd:
				bd = d
				best = a
			if p.x > target.end.x + 40:
				break
	return best

func toss_bot(g) -> void:
	g.play_now()
	var guard := 0
	while g.state == "play" and guard < 3000:
		guard += 1
		if g.cool <= 0.0 and (g.shots.is_empty() or g.ty in ["pit", "epic"]):
			g.aim = toss_aim(g)
			g.mouse = g.aim
			g.fire()
		g.step(DT)

func _toss() -> void:
	seed(7)
	for ty in BY_TYPE:
		var g = TossT.new()
		g.begin(plant(BY_TYPE[ty], "B"))
		toss_bot(g)
		print("     Thorn Toss %s: %d cans, ammo left %d, %.1f s, %s" % [ty, g.knocked, g.ammo, g.t, g.res.grade_name])
		ok(g.res.grade >= 1, "Thorn Toss %s: an aiming bot reaches LOUD or better" % ty)
		if ty in ["grim", "doom"]:   # spray and bounces can stray into it: a real risk
			ok(g.teapot_ok, "Thorn Toss %s: the bot spares the teapot" % ty)
		g.free()
	# hitting the teapot costs a life
	var t = TossT.new()
	t.begin(plant("moss", "S"))
	t.play_now()
	t._set_wave(1)
	t.aim = t.TEAPOT
	t.fire()
	for i in 120:
		t.step(DT)
	ok(not t.teapot_ok and t.state == "end", "Thorn Toss: the teapot ends a seedling's round")
	t.free()
	# scars make cans bigger targets
	var a = TossT.new()
	a.begin(plant("rose", "B", 2))
	ok(a.can_rect(a.cans[0]).size.x > a.CAN.x, "Thorn Toss: scars widen the cans")
	a.free()
	# doom knocks a whole shelf with one boulder
	var d = TossT.new()
	d.begin(plant("fern", "B"))
	d.play_now()
	d.aim = toss_aim(d)
	d.fire()
	for i in 120:
		d.step(DT)
	ok(d.knocked == 8, "Thorn Toss doom: one boulder knocks the whole shelf (%d)" % d.knocked)
	d.free()

# ------------------------------------------------------------------ crowd surf

func hop_len(g) -> float:  # unused helper kept for tuning
	var s: Dictionary = g.STYLE[g.ty]
	return 2.0 * s.jump / s.grav * s.speed

## Jumps in the middle of the last-moment window; Grim jumps again when it would drop short.
func surf_bot(g) -> void:
	g.play_now()
	var guard := 0
	while g.state == "play" and guard < 3000:
		guard += 1
		var c: int = g.crowd_at(g.world_x())
		var want := false
		var hold: bool = g.ty == "epic"
		if g.grounded and c >= 0:
			want = g.to_edge() <= g.timing_window() * 0.5
		elif not g.grounded and g.ty == "grim" and g.air_jumps == 0 and g.vy > 0 and g.y > g.HANDS_Y - 60 and c < 0:
			want = true
		if want:
			g._on_press(true)
		g.held = hold and not g.grounded and c < 0
		g.step(DT)
		if want:
			g._on_press(false)

func _surf() -> void:
	for ty in BY_TYPE:
		for form in ["B", "AF"]:
			var g = SurfT.new()
			g.begin(plant(BY_TYPE[ty], form))
			surf_bot(g)
			print("     Crowd Surf %s %s: %d / %d pts, %d surfed, %d timed, %d falls, %s" % [ty, form, g.pts, g.max_pts, g.surfed, g.timed, g.falls, g.res.grade_name])
			ok(g.falls == 0, "Crowd Surf %s %s: every gap can be cleared" % [ty, form])
			ok(g.res.grade >= 1, "Crowd Surf %s %s: a last-moment bot gets LOUD or better" % [ty, form])
			g.free()
	# a seedling that never jumps falls into the first gap and ends
	var s = SurfT.new()
	s.begin(plant("daisy", "S"))
	s.play_now()
	for i in 600:
		s.step(DT)
	ok(s.state == "end" and s.falls == 1, "Crowd Surf: a seedling that never jumps drops once and ends")
	s.free()
	# wild: the bouncer catches the first drop
	s = SurfT.new()
	s.begin(plant("daisy", "W"))
	s.play_now()
	for i in 200:
		s.step(DT)
	ok(s.falls >= 1 and s.lives == 3 or s.falls >= 2 and s.lives == 2, "Crowd Surf wild: the bouncer catches one drop (falls %d, lives %d)" % [s.falls, s.lives])
	s.free()
