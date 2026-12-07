extends Node2D
## One sortie: a side-scrolling shooter stage over the Great Space Ocean. Everything is drawn in _draw.
## Rules live here; main.gd builds the screens around it and pays out the result.

signal finished(result: Dictionary)

const D := preload("res://scripts/data.gd")
const C := preload("res://scripts/cards.gd")
const Art := preload("res://scripts/ship_art.gd")
const W := 1280.0
const H := 720.0
const TOP := 56.0   # HUD band
const GOLD_C := Color("#e7b45a")

var ship_id := "contrary"
var pilot_id := "nero"
var gear: Array = []
var stage_idx := 0
var gentle := false
var reduce_motion := false
var font: Font
var title_font: Font
var bot := false          # the test bot flies (tests/bot.gd)
var sfx := {}             # name -> AudioStream (main fills it)
var play_sfx: Callable    # main's player

var stage: Dictionary
var ship: Dictionary
var wpn: Dictionary
var t := 0.0
var done := false
var paused := false
var boss_on := false
var boss_dead_t := -1.0
var rng := RandomNumberGenerator.new()

# Player
var pos := Vector2(200, 380)
var hull := 4
var max_hull := 4
var invuln := 0.0
var shield := 0
var gold_shield := 0
var charge := 0.0
var fire_cd := 0.0
var ramp := 0.0
var audit_t := 0.0
var charge_t := 0.0     # Mara's dash
var wall_t := 0.0       # Wilhelm
var no_hit_t := 0.0
var wrench_used := false
var history: Array = [] # Zephir
var hist_cd := 0.0
var orbit_a := 0.0
var biscuit_t := 0.0

# World
var bullets: Array = []
var foes: Array = []
var pickups: Array = []
var parts: Array = []
var stars: Array = []
var sheets: Array = []
var zones: Array = []
var floaters: Array = []
var rings: Array = []      # shockwaves (juice)
var booms: Array = []      # delayed boss-death bursts
var napstars: Array = []   # sleeping stars to wake
var nap_due: Array = []
var wing_due := true
var trail_t := 0.0
var endless := false
var next_boss_t := 0.0
var bosses_down := 0
const ENDLESS_BOSSES := ["leviathan", "puffer", "forge_vault", "flagship", "leech", "meter"]
# Power-up cards
var pw := {}               # card id -> stacks
var picks := 0
var next_pick := 8
var picking := false
var offer: Array = []
var pick_sel := 0
var volley := 0
var glow_t := 0.0
var wrench_uses := 0
var card_rects: Array = []
var rerolls := 1
var reroll_rect := Rect2()
var banter_txt := ""
var banter_t := 0.0
var banter_said := {}
var burner_t := 0.0
var wind_used := false
var battery_t := 0.0


func _banter(kind: String) -> void:
	if banter_said.has(kind) or not D.PILOT_BANTER.has(pilot_id):
		return
	banter_said[kind] = true
	banter_txt = String(D.PILOT_BANTER[pilot_id][kind])
	banter_t = 3.5


func _pw(id: String) -> int:
	return int(pw.get(id, 0))


func _nspd() -> float:
	return (0.85 if gear.has("nap_cushion") else 1.0) * (0.9 if _pw("feather_pillow") > 0 else 1.0)
var spawn_cd := 1.2
var sparks := 0
var sparks_lost := 0
var kills := 0
var hits_taken := 0
var tex := {}
var shake := 0.0
var flash := 0.0
var banner_t := 3.0
var banner_txt := ""
var cutin_t := 0.0
var hurt_flash := 0.0


func setup(p: Dictionary) -> void:
	ship_id = p.get("ship", "contrary")
	pilot_id = p.get("pilot", "nero")
	gear = p.get("gear", [])
	stage_idx = p.get("stage", 0)
	gentle = p.get("gentle", false)
	reduce_motion = p.get("reduce_motion", false)
	font = p.get("font")
	title_font = p.get("title_font", font)
	bot = p.get("bot", false)
	sfx = p.get("sfx", {})
	play_sfx = p.get("play", Callable())
	rng.seed = int(p.get("seed", Time.get_ticks_usec()))


func _ready() -> void:
	stage = D.STAGES[stage_idx]
	endless = stage.get("endless", false)
	rerolls = 2 if pilot_id == "laura" else 1   # Laura always has a plan B
	next_boss_t = float(stage.len)
	ship = D.SHIPS[ship_id]
	wpn = ship.weapon
	max_hull = int(ship.hull) + (1 if gear.has("heart_lantern") else 0) + (2 if gentle else 0)
	hull = max_hull
	gold_shield = 1 if gear.has("gold_contract") else 0
	for n in ["moth", "jelly", "drip", "eel", "armadillo", "puffer", "forge_vault", "leech", "megi_commander", "meter", "sleeping_star", "slime", "seal", "hermit", "goat", "nest", "thief", "mawgistus", "megi_dog", "skate", "angler", "bell_beetle", "swarmling", "leviathan"]:
		var path := "res://assets/enemies/%s.png" % n
		if ResourceLoader.exists(path):
			tex[n] = load(path)
	tex["contrary"] = load("res://assets/ships/contrary.png")
	tex["bg0"] = load("res://assets/bg/%s_0.jpg" % stage.bg)
	tex["bg1"] = load("res://assets/bg/%s_1.png" % stage.bg)
	tex["pilot"] = load("res://assets/pilots/%s.jpg" % pilot_id)
	for i in 90:
		stars.append({"p": Vector2(rng.randf() * W, TOP + rng.randf() * (H - TOP)), "z": rng.randf_range(0.2, 1.0)})
	for i in 5:
		sheets.append({"x": rng.randf() * W, "w": rng.randf_range(30, 90), "a": rng.randf_range(0.04, 0.1), "s": rng.randf_range(10, 30)})
	if gear.has("spare_biscuit"):
		charge = 50.0
	nap_due = [0.45]
	if gear.has("pocket_star"):
		nap_due.append(0.8)
	banner_txt = "%s\n%s" % [stage.name, stage.intro]
	if stage_idx == 0:
		banner_txt += "\nMove: arrows, WASD or stick. Guns fire on their own. Special: Space when the bar is full."
		banner_t = 5.0
	_sfx("warp")


func _sfx(n: String) -> void:
	if play_sfx.is_valid():
		play_sfx.call(n)


# ---------------------------------------------------------------- input and loop

func _unhandled_input(e: InputEvent) -> void:
	if done:
		return
	if picking:
		_pick_input(e)
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton or e is InputEventMouseMotion:
		return
	if e.is_action_pressed("ui_cancel") or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_P) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START):
		paused = not paused
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if paused:
		if (e is InputEventKey and e.pressed and e.keycode == KEY_R) or (e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_Y, JOY_BUTTON_BACK]):
			_end(false, true)
		return
	if _is_special(e):
		_special()
		get_viewport().set_input_as_handled()


func _is_special(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and not e.echo:
		return e.keycode in [KEY_SPACE, KEY_K, KEY_X, KEY_SHIFT]
	if e is InputEventJoypadButton and e.pressed:
		return e.button_index in [JOY_BUTTON_A, JOY_BUTTON_RIGHT_SHOULDER]
	if e is InputEventMouseButton and e.pressed:
		return e.button_index == MOUSE_BUTTON_RIGHT
	return false


func _process(dt: float) -> void:
	if done or paused:
		return
	if picking:
		queue_redraw()
		return
	dt = minf(dt, 1.0 / 30.0)
	t += dt
	banner_t -= dt
	shake = maxf(0.0, shake - dt * 30.0)
	flash = maxf(0.0, flash - dt * 3.0)
	hurt_flash = maxf(0.0, hurt_flash - dt * 2.0)
	_move_player(dt)
	trail_t -= dt
	if trail_t <= 0.0:
		trail_t = 0.04
		var gl: Color = D.FACTIONS[ship.faction].glow
		var back := -85.0 if ship_id == "contrary" else -38.0
		_part(pos + Vector2(back, rng.randf_range(-4, 4)), Vector2(rng.randf_range(-260, -180), rng.randf_range(-15, 15)), Color(gl, 0.8), 0.32, 3.0)
	_fire(dt)
	_spawn(dt)
	_update_foes(dt)
	_update_bullets(dt)
	_update_pickups(dt)
	_update_parts(dt)
	_update_zones(dt)
	_update_naps(dt)
	_timers(dt)
	_card_timers(dt)
	banter_t = maxf(0.0, banter_t - dt)
	burner_t = maxf(0.0, burner_t - dt)
	if _pw("battery") > 0 and shield == 0:
		battery_t += dt
		if battery_t >= 20.0:
			battery_t = 0.0
			shield = 1
			_float(pos + Vector2(0, -40), "Shield Battery!", Color("#f1d6ff"))
	if t > 5.5:
		_banter("start")
	if not picking and kills >= next_pick and boss_dead_t < 0.0 and hull > 0:
		_offer_cards()
	if boss_dead_t >= 0.0 and t - boss_dead_t > 2.2:
		_end(true)
	queue_redraw()


func _move_player(dt: float) -> void:
	var v := Vector2.ZERO
	if bot:
		v = _bot_dir()
	else:
		v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if Input.is_key_pressed(KEY_A): v.x -= 1
		if Input.is_key_pressed(KEY_D): v.x += 1
		if Input.is_key_pressed(KEY_W): v.y -= 1
		if Input.is_key_pressed(KEY_S): v.y += 1
		v = v.limit_length(1.0)
	var spd := 430.0 * float(ship.speed) * (1.0 + 0.12 * _pw("thrusters")) * (1.2 if _pw("slipstream") > 0 else 1.0)
	if charge_t > 0.0:
		v = Vector2(1, v.y * 0.3)
		spd *= 2.4
	pos += v * spd * dt
	pos.x = clampf(pos.x, 90.0 if ship_id == "contrary" else 60.0, W - 60)
	pos.y = clampf(pos.y, TOP + 30, H - 30)
	hist_cd -= dt
	if hist_cd <= 0.0:
		hist_cd = 0.1
		history.append({"p": pos, "h": hull})
		if history.size() > 31:
			history.pop_front()


func _bot_dir() -> Vector2:
	# Dodge the nearest threat, otherwise line up with the nearest foe.
	var away := Vector2.ZERO
	for b in bullets:
		if b.enemy and b.p.distance_to(pos) < 110:
			away += (pos - b.p).normalized() * (110 - b.p.distance_to(pos))
	for f in foes:
		if not f.ally and f.p.distance_to(pos) < 120:
			away += (pos - f.p).normalized() * 80
	if away.length() > 1:
		return away.normalized()
	var target := Vector2(220, 380)
	var best := 1e9
	for f in foes:
		if not f.ally and f.p.x > pos.x and f.p.x < W:
			var d: float = absf(f.p.y - pos.y) + (f.p.x - pos.x) * 0.2
			if d < best:
				best = d
				target = Vector2(220, f.p.y)
	var dv := target - pos
	return dv.normalized() if dv.length() > 8 else Vector2.ZERO


func _timers(dt: float) -> void:
	invuln = maxf(0.0, invuln - dt)
	audit_t = maxf(0.0, audit_t - dt)
	charge_t = maxf(0.0, charge_t - dt)
	wall_t = maxf(0.0, wall_t - dt)
	biscuit_t = maxf(0.0, biscuit_t - dt)
	cutin_t = maxf(0.0, cutin_t - dt)
	orbit_a += dt * 3.0
	no_hit_t += dt
	if gear.has("big_wrench") and wrench_uses < (2 if _pw("bigger_wrench") > 0 else 1) and no_hit_t > 12.0 and hull < max_hull:
		wrench_uses += 1
		no_hit_t = 0.0
		hull += 1
		wrench_used = true
		_float(pos + Vector2(0, -40), "+1 hull (Mara's wrench)", Color("#a6ff7a"))
	if boss_on:
		for f in foes:
			if f.boss and BOSS_PATTERN(f) == "drain":
				charge = maxf(0.0, charge - dt * 1.5)  # the light-drinker sips your special
	if bot and charge >= 100.0:
		_special()


func BOSS_PATTERN(f: Dictionary) -> String:
	return D.BOSSES[f.kind].pattern


# ---------------------------------------------------------------- player weapons

func _rate_mult() -> float:
	return (1.15 if gear.has("spare_match") else 1.0) * (1.0 + 0.15 * _pw("hot_barrels")) * (1.1 if _pw("matchbook") > 0 else 1.0) * (1.25 if _pw("overdrive") > 0 else 1.0) * (1.5 if burner_t > 0.0 else 1.0)


func _fire(dt: float) -> void:
	fire_cd -= dt
	var rate: float = wpn.rate * _rate_mult()
	if wpn.kind == "rampup":
		ramp = minf(1.0, ramp + dt / (3.0 if _pw("warm") > 0 else 6.0))
		rate = lerpf(wpn.rate, wpn.max_rate, ramp) * _rate_mult()
	if fire_cd > 0.0:
		return
	fire_cd = maxf(fire_cd, -0.05) + 1.0 / rate
	var dmg: float = wpn.dmg * (1.0 + 0.2 * _pw("heavy_rounds")) * (1.15 if _pw("full_house") > 0 else 1.0)
	var spd: float = wpn.spd
	var pierce := (1 if gear.has("form_7b") else 0) + _pw("tips") + _pw("form_7c") + _pw("full_house")
	volley += 1
	var nose := pos + Vector2(46, 0)
	match wpn.kind:
		"straight", "rampup":
			var n: int = int(wpn.n) + _pw("tracer") + _pw("tracer_r")
			for i in n:
				var oy := (i - (n - 1) / 2.0) * 16.0
				_shot(nose + Vector2(0, oy), Vector2(spd, 0), dmg, pierce)
		"spread":
			var n2: int = int(wpn.n) + 2 * _pw("fan")
			for i in n2:
				var a: float = (i - (n2 - 1) / 2.0) * float(wpn.arc) / maxf(1.0, (n2 - 1) / 2.0) * 0.5
				_shot(nose, Vector2(spd, 0).rotated(a), dmg, pierce)
		"pierce":
			if _pw("twin_lance") > 0:
				_shot(nose + Vector2(0, -12), Vector2(spd, 0), dmg, 99, Color("#f4ead8"), 5.0)
				_shot(nose + Vector2(0, 12), Vector2(spd, 0), dmg, 99, Color("#f4ead8"), 5.0)
			else:
				_shot(nose, Vector2(spd, 0), dmg, 99, Color("#f4ead8"), 5.0)
		"wave":
			var nw: int = int(wpn.n) + _pw("harmony")
			for i in nw:
				var b := _shot(nose, Vector2(spd, 0), dmg, pierce, Color("#ffb38a"))
				b["wave"] = {"y": nose.y, "amp": float(wpn.amp) * pow(1.4, _pw("harmony")), "ph": TAU * i / float(nw)}
		"homing":
			var nh: int = int(wpn.n) + _pw("noses")
			for i in nh:
				var a2 := (i - (nh - 1) / 2.0) * 0.5
				var b2 := _shot(nose, Vector2(spd, 0).rotated(a2), dmg, pierce, Color("#ffe3a3"), 6.0)
				b2["home"] = true
		"bomb":
			var b3 := _shot(nose, Vector2(spd, -60), dmg * 0.5, 0, Color("#b58a5a"), 9.0)
			b3["frag"] = int(wpn.frag) + 3 * _pw("parcels")
			b3["fuse"] = 0.45
		"jackpot":
			var roll := rng.randi_range(1, 100)
			if _pw("jackpot_night") > 0 and roll > 80:
				roll = 100
			var mult := 0.0
			var acc := 0
			for row in D.JACKPOT_TABLE:
				acc += int(row[1])
				if roll <= acc:
					mult = float(row[0])
					break
			if mult == 0.0 and _pw("dice") > 0:
				mult = 1.0
			var col := Color("#888888") if mult == 0.0 else (Color("#ff7ad9") if mult >= 5.0 else Color("#a6ff7a"))
			var b4 := _shot(nose, Vector2(spd, 0), dmg * mult, pierce, col, 4.0 + mult * 2.0)
			if mult >= 5.0:
				_float(nose + Vector2(10, -20), "x5!", col)
		"escorts":
			_shot(nose, Vector2(spd, 0), dmg, pierce)
			for i in 2:
				var ep := pos + Vector2(cos(orbit_a + PI * i), sin(orbit_a + PI * i)) * 56.0
				var eb := _shot(ep + Vector2(16, 0), Vector2(spd, 0), dmg, pierce, Color("#ffd36b"))
				if _pw("escort_eyes") > 0:
					eb["home"] = true
	# Card guns.
	for i in _pw("side_gun"):
		var sg := _shot(pos + Vector2(24, -26 if i == 0 else 26), Vector2(900, 0), wpn.dmg * 0.5 * (1.0 + 0.2 * _pw("heavy_rounds")), pierce, Color("#a6ff7a"), 3.0)
		if _pw("broadside") > 0: sg["home"] = true
	if _pw("rear_gun") > 0:
		var rg := _shot(pos + Vector2(-40, 0), Vector2(-800, 0), wpn.dmg * 0.6, pierce, Color("#a6ff7a"), 3.5)
		if _pw("broadside") > 0: rg["home"] = true
	# Muzzle flash.
	if not reduce_motion and volley % 2 == 0:
		_part(nose + Vector2(6, rng.randf_range(-6, 6)), Vector2(rng.randf_range(120, 260), rng.randf_range(-40, 40)), Color("#fff2c8"), 0.12, 4.0)
	if _pw("triplicate") > 0 and volley % 3 == 0:
		var hs := _shot(nose, Vector2(spd * 0.7, -60), 1.5 * _pw("triplicate"), 0, Color("#8fd3ff"), 6.0)
		hs["home"] = true
	if rng.randf() < 0.25:
		_sfx("shot")


func _shot(p: Vector2, v: Vector2, dmg: float, pierce := 0, col := Color("#c9f0ff"), r := 4.0) -> Dictionary:
	var b := {"p": p, "v": v, "dmg": dmg, "enemy": false, "pierce": pierce, "col": col, "r": r * (1.0 + 0.4 * _pw("big_bullets")), "life": 2.5, "hit": []}
	bullets.append(b)
	return b


# ---------------------------------------------------------------- specials

func _special() -> void:
	if charge < 100.0:
		return
	charge = 0.0
	var pl: Dictionary = D.PILOTS[pilot_id]
	_float(pos + Vector2(0, -50), pl.special, Color("#ffe3a3"))
	cutin_t = 0.0 if reduce_motion else 1.3
	_sfx("special")
	flash = 0.5 if not reduce_motion else 0.0
	if _pw("afterburner") > 0:
		burner_t = 4.0
	if _pw("starlit") > 0:
		for b in bullets:
			if b.enemy: b.life = 0.0
	match pilot_id:
		"nero":
			var best = null
			var bd := 1e9
			for f in foes:
				if not f.boss and not f.ally:
					var d: float = f.p.distance_to(pos)
					if d < bd:
						bd = d; best = f
			if best != null:
				best.ally = true
				best.ally_t = 10.0
				best.shoot_t = 0.3
				_float(best.p, "Friend!", Color("#a6ff7a"))
			if _pw("more_friends") > 0:
				var best2 = null
				var bd2 := 1e9
				for f in foes:
					if not f.boss and not f.ally:
						var d2: float = f.p.distance_to(pos)
						if d2 < bd2:
							bd2 = d2; best2 = f
				if best2 != null:
					best2.ally = true; best2.ally_t = 10.0; best2.shoot_t = 0.5; best2["slot"] = Vector2(70, 70)
					_float(best2.p, "Friend!", Color("#a6ff7a"))
		"laura":
			audit_t = 6.0 + 3.0 * _pw("compound")
		"charlotte":
			var fr := 280.0 * (1.0 + 0.4 * _pw("bigger_fire"))
			for f in foes:
				if f.p.distance_to(pos) < fr:
					_damage(f, 28.0 if not f.boss else 18.0)
			for b in bullets:
				if b.enemy and b.p.distance_to(pos) < fr + 20.0:
					b.life = 0.0
			for i in 40:
				_part(pos, Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(120, 420), Color("#ff9a3c"), 0.6, 6.0)
			shake = 10.0
		"zephir":
			if history.size() > 0:
				var h0: Dictionary = history[0]
				pos = h0.p
				hull = maxi(hull, int(h0.h))
			if _pw("spare_seconds") > 0:
				hull = mini(max_hull, hull + 1)
			for b in bullets:
				if b.enemy: b.life = 0.0
			invuln = 1.0
		"aria":
			hull = mini(max_hull, hull + 1)
			shield = 2 if _pw("second_cup") > 0 else 1
		"mara":
			charge_t = 2.2 if _pw("longer_charge") > 0 else 1.1
			invuln = maxf(invuln, charge_t + 0.1)
		"matilda":
			for b in bullets:
				if b.enemy:
					b.enemy = false
					b.v = Vector2(absf(b.v.x) + 300.0, b.v.y * 0.3)
					b.dmg = 2.0 * (1.0 + _pw("deep_pockets"))
					b.col = Color("#a6ff7a")
					b.hit = []
					b.pierce = 0
		"lucene":
			var nn := 12 + 6 * _pw("encore")
			for i in nn:
				var b := _shot(pos, Vector2.from_angle(i * TAU / float(nn)) * 420.0, 2.5, 0, Color("#ffe3a3"), 7.0)
				b["home"] = true
				b.life = 4.0
		"wilhelm":
			wall_t = 5.0 + 2.0 * _pw("thicker_wall")
			invuln = maxf(invuln, wall_t)
		"martin":
			hull = mini(max_hull, hull + 2 + _pw("second_biscuit"))
			biscuit_t = 2.0
	charge = 0.0   # a special's own hits never refill its meter


# ---------------------------------------------------------------- spawning

func _spawn(dt: float) -> void:
	if boss_on:
		return
	if t >= next_boss_t:
		_spawn_boss()
		return
	spawn_cd -= dt
	if spawn_cd > 0.0:
		return
	var heat := clampf(t / float(stage.len), 0.0, 1.0) if not endless else clampf(t / 300.0, 0.0, 1.0)
	spawn_cd = lerpf(2.4, 1.3, heat) * (1.25 if gentle else 1.0)
	var kinds: Array = stage.foes
	var kind: String = kinds[rng.randi() % kinds.size()]
	var y0 := rng.randf_range(TOP + 60, H - 60)
	match kind:
		"moth", "eel":
			var n := 4 + int(heat * 3)
			for i in n:
				_foe(kind, Vector2(W + 40 + i * 60, y0), {"ph": i * 0.6})
		"drip":
			for i in 3 + int(heat * 2):
				_foe(kind, Vector2(W + 30 + i * 40, rng.randf_range(TOP + 40, H - 40)))
		"jelly", "puffer_s":
			for i in 2:
				_foe(kind, Vector2(W + 40 + i * 90, clampf(y0 + (i * 2 - 1) * 90, TOP + 50, H - 50)))
		"armadillo", "slime", "goat", "nest", "angler", "bell_beetle":
			_foe(kind, Vector2(W + 50, y0))
		"seal", "skate":
			for i in 2:
				_foe(kind, Vector2(W + 50 + i * 120, clampf(y0 + (i * 2 - 1) * 80, TOP + 50, H - 50)))
		"hermit":
			_foe(kind, Vector2(W + 50, H - 60))
		"swarmling":
			for i in 6 + int(heat * 3):
				_foe(kind, Vector2(W + 30 + i * 34, y0), {"ph": i * 0.45})
		"megi_dog":
			for i in 3:
				_foe(kind, Vector2(W + 40 + i * 70, y0), {"ph": i * 0.7})
		"mawgistus":
			for i in 2:
				_foe(kind, Vector2(W + 40 + i * 140, rng.randf_range(TOP + 60, H - 60)))
		"thief":
			_foe(kind, Vector2(W + 30, y0), {"stolen": 0})
		"f_wall":
			# A wall of swarmlings with one gap to fly through.
			var gap_i := rng.randi_range(1, 6)
			for i in 8:
				if i == gap_i or i == gap_i + 1: continue
				_foe("swarmling", Vector2(W + 30, TOP + 40 + i * (H - TOP - 80) / 7.0), {"ph": 0.0, "y0": TOP + 40 + i * (H - TOP - 80) / 7.0})
		"f_vee":
			# Megistus dogs in a V.
			for i in 5:
				_foe("megi_dog", Vector2(W + 40 + absf(i - 2) * 60, clampf(y0 + (i - 2) * 50, TOP + 40, H - 40)), {"ph": 0.0})
		"f_ring":
			# Skates circling in.
			for i in 6:
				var a := i * TAU / 6.0
				_foe("skate", Vector2(W + 140 + cos(a) * 90, clampf(y0 + sin(a) * 90, TOP + 40, H - 40)))
		"drone":
			for i in 2:
				_foe(kind, Vector2(W + 30 + i * 50, clampf(y0 + i * 60, TOP + 40, H - 40)), {"stolen": 0})
		"raider":
			for i in (2 if heat < 0.5 else 3):
				_foe(kind, Vector2(W + 40 + i * 40, clampf(y0 + (i - 1) * 70, TOP + 50, H - 50)), {"stop_x": rng.randf_range(820, 1080)})
	if stage.get("gold_zones", false) and rng.randf() < 0.35 and zones.size() < 2:
		zones.append({"x": W + 40, "y": rng.randf_range(TOP + 40, H - 200), "w": rng.randf_range(160, 260), "h": rng.randf_range(90, 150), "tick": 0.0})


func _foe(kind: String, p: Vector2, extra := {}) -> Dictionary:
	var d: Dictionary = D.FOES[kind]
	var hp: float = d.hp * (0.8 if gentle else 1.0) * (1.0 + mini(stage_idx, 3) * 0.15) * (1.0 + t / 400.0 if endless else 1.0) * (1.0 + 0.1 * picks)
	var f := {"kind": kind, "p": p, "y0": p.y, "hp": hp, "max": hp, "t": 0.0, "r": d.r, "boss": false, "ally": false, "ally_t": 0.0,
		"shoot_t": rng.randf_range(0.6, 1.6), "sparks": d.sparks, "hitflash": 0.0}
	f.merge(extra, true)
	foes.append(f)
	return f


func _spawn_boss() -> void:
	boss_on = true
	var bk: String = stage.boss if not endless else ENDLESS_BOSSES[bosses_down % ENDLESS_BOSSES.size()]
	var b: Dictionary = D.BOSSES[bk]
	var hp: float = b.hp * (0.75 if gentle else 1.0) * (1.0 + 0.2 * int(bosses_down / ENDLESS_BOSSES.size()) if endless else 1.0) * (1.0 + 0.08 * picks)
	var f := {"kind": bk, "name": _boss_name(bk), "p": Vector2(W + 220, H * 0.55), "y0": H * 0.55, "hp": hp, "max": hp, "t": 0.0, "r": 90.0, "boss": true,
		"ally": false, "ally_t": 0.0, "shoot_t": 2.0, "sparks": 30, "hitflash": 0.0, "summon_t": 6.0}
	foes.append(f)
	banner_txt = _boss_name(bk)
	banner_t = 2.5
	shake = maxf(shake, 6.0)
	flash = 0.0 if reduce_motion else 0.5
	banter_said.erase("boss")
	_banter("boss")
	if _pw("deflector") > 0:
		shield = maxi(shield, _pw("deflector"))
	if _pw("fine_print") > 0 and gear.has("gold_contract"):
		gold_shield = maxi(gold_shield, 1)
	if _pw("biscuit_tin") > 0:
		charge = minf(100.0, charge + 50.0)
	_sfx("boss")
	if bk == "flagship":
		_sfx("megimander")
		_float(Vector2(W - 380, TOP + 70), "\"Next time, Captain, I'll bring a longer list.\"", Color("#ffd36b"), 4.0)


# ---------------------------------------------------------------- foes

func _update_foes(dt: float) -> void:
	var nspd := _nspd()
	for f in foes:
		f.t += dt
		f.hitflash = maxf(0.0, f.hitflash - dt * 6.0)
		if f.ally:
			f.ally_t -= dt
			var off: Vector2 = f.get("slot", Vector2(70, -70))
			if pos.y + off.y > H - 40 or pos.y + off.y < TOP + 40:
				off.y = -off.y
			var slot: Vector2 = pos + off
			f.p = f.p.lerp(slot, minf(1.0, dt * 4.0))
			f.shoot_t -= dt
			if f.shoot_t <= 0.0:
				f.shoot_t = 0.35
				_shot(f.p + Vector2(20, 0), Vector2(900, 0), 1.0, 0, Color("#a6ff7a"))
			if f.ally_t <= 0.0:
				f.hp = 0.0
				f["gone"] = true
				_float(f.p, "Bye! (waves)", Color("#a6ff7a"))
			continue
		if f.boss:
			_boss_step(f, dt, nspd)
			continue
		var d: Dictionary = D.FOES[f.kind]
		var spd: float = d.spd * (1.0 + mini(stage_idx, 3) * 0.08)
		match d.move:
			"sine":
				f.p.x -= spd * dt
				f.p.y = f.y0 + sin(f.t * 3.0 + f.get("ph", 0.0)) * 70.0
			"drift":
				f.p.x -= spd * dt
				f.p.y = f.y0 + sin(f.t * 1.2) * 30.0
			"dive":
				f.p.x -= spd * dt
				f.p.y = move_toward(f.p.y, pos.y, 90.0 * dt)
			"floor":
				f.p.x -= spd * dt
				f.p.y = H - 60.0 + sin(f.t * 4.0) * 4.0
			"glide":
				f.p.x -= spd * dt
				f.p.y = f.y0 + sin(f.t * 1.3) * 120.0
				f.p.y = clampf(f.p.y, TOP + 30, H - 30)
			"charge":
				if not f.has("dash"):
					f.p.x -= spd * dt
					f.p.y = move_toward(f.p.y, pos.y, 60.0 * dt)
					if f.p.x < 980.0 and f.t > 1.5:
						f["dash"] = 0.6
						_float(f.p + Vector2(0, -50), "!", Color("#ff9a9a"), 0.6)
				elif f.dash > 0.0:
					f.dash -= dt
				else:
					f.p.x -= 560.0 * dt
			"seek":
				# Fly to the nearest loose Teraspark and take it for Megistus.
				var tgt = null
				var bd := 520.0
				for k in pickups:
					if k.get("got", false): continue
					var dd: float = k.p.distance_to(f.p)
					if dd < bd:
						bd = dd; tgt = k
				if tgt != null:
					f.p = f.p.move_toward(tgt.p, spd * 1.2 * dt)
					if bd < 18.0:
						tgt["got"] = true
						f.stolen = int(f.get("stolen", 0)) + 1
				else:
					f.p.x -= spd * 0.7 * dt
					f.p.y = f.y0 + sin(f.t * 2.0) * 40.0
					if f.t > 9.0:
						f.p.x -= spd * dt
			"stop":
				if f.p.x > f.get("stop_x", 900.0):
					f.p.x -= spd * dt
				else:
					f.p.y = f.y0 + sin(f.t * 1.5) * 50.0
					if f.t > 4.5:
						f.p.x -= spd * 1.4 * dt
		if d.shoot > 0.0 and f.p.x < W - 20:
			f.shoot_t -= dt
			if f.shoot_t <= 0.0:
				f.shoot_t = d.shoot * rng.randf_range(0.8, 1.3) * (1.3 if gentle else 1.0)
				if d.get("ring", false):
					_ring(f.p, 8, 170.0 * nspd)
				elif d.has("spawn"):
					for i in 2:
						_foe(String(d.spawn), f.p + Vector2(-20, (i * 2 - 1) * 30))
				elif d.get("up", false):
					_fan(f.p + Vector2(0, -30), 3, 0.5, 220.0 * nspd, -PI / 2.0)
				elif d.get("lob", false):
					var lb: Vector2 = (pos - f.p).normalized() * 150.0 * nspd
					_enemy_bullet(f.p, lb, Color("#ff9ad0"))
					bullets[-1].r = 12.0
				else:
					_aimed(f.p, 230.0 * nspd, 1)
		# Ram.
		if f.p.distance_to(pos) < f.r + 14.0:
			if charge_t > 0.0 or wall_t > 0.0:
				_damage(f, 15.0)
				f.p.x += 60
			elif _pw("comet_tail") > 0:
				_damage(f, 10.0)
				f.p.x += 50
				rings.append({"p": f.p, "t": 0.0, "max": 60.0, "life": 0.3, "col": Color("#ffb38a")})
			else:
				_hurt()
				_damage(f, 3.0)
	for f in foes.duplicate():
		if f.p.x < -160 and int(f.get("stolen", 0)) > 0 and f.hp > 0.0:
			sparks_lost += int(f.stolen)
			f.stolen = 0
		if f.get("gone", false) or (f.hp <= 0.0) or f.p.x < -160:
			foes.erase(f)


func _boss_step(f: Dictionary, dt: float, nspd: float) -> void:
	var b: Dictionary = D.BOSSES[f.kind]
	if f.p.x > 1040.0:
		f.p.x -= 160.0 * dt
		return
	f.p.y = H * 0.55 + sin(f.t * 0.7) * 170.0
	f.shoot_t -= dt
	var rage: float = 1.0 - f.hp / f.max
	var slow := (1.3 if gentle else 1.0)
	if f.shoot_t <= 0.0:
		match b.pattern:
			"rings":
				_ring(f.p, 12 + int(rage * 8), 170.0 * nspd, f.t)
				f.shoot_t = lerpf(1.7, 1.0, rage) * slow
			"fans":
				_fan(f.p, 5 + int(rage * 4), 0.9, 240.0 * nspd)
				if rage > 0.5:
					_ring(f.p, 10, 150.0 * nspd, f.t)
				f.shoot_t = lerpf(1.3, 0.8, rage) * slow
			"contract":
				_fan(f.p + Vector2(-60, 0), 3, 0.3, 280.0 * nspd)
				f.shoot_t = lerpf(1.3, 0.8, rage) * slow
			"drain":
				for i in 3:
					var a: float = f.t * 2.2 + i * TAU / 3.0
					_enemy_bullet(f.p, Vector2.from_angle(a) * 200.0 * nspd, Color("#c48bff"))
				f.shoot_t = lerpf(0.28, 0.16, rage) * slow
			"serpent":
				# A sweeping wave of spit, then a lunge at your height.
				var sweep: float = sin(f.t * 1.4) * 0.7
				_fan(f.p + Vector2(-140, 20), 4 + int(rage * 3), 0.35, 230.0 * nspd, PI + sweep)
				f.shoot_t = lerpf(0.9, 0.6, rage) * slow
			"tally":
				# Counts up: 1, 2, 3 aimed shots, then a ring with a gap, then again.
				var c: int = int(f.get("count", 0)) % 4
				f["count"] = c + 1
				if c < 3:
					_aimed(f.p + Vector2(-80, 20), 240.0 * nspd, c + 1)
					f.shoot_t = lerpf(0.7, 0.45, rage) * slow
				else:
					_ring(f.p, 14 + int(rage * 6), 150.0 * nspd, f.t)
					f.shoot_t = lerpf(1.4, 1.0, rage) * slow
					if rage > 0.6:
						_foe("drip", f.p + Vector2(-40, 60))
	if b.pattern == "contract":
		f.summon_t -= dt
		if f.summon_t <= 0.0:
			f.summon_t = 8.0
			for i in 1:
				_foe("raider", f.p + Vector2(40, (i * 2 - 1) * 120), {"stop_x": rng.randf_range(760, 900)})
			zones.append({"x": W + 40, "y": rng.randf_range(TOP + 40, H - 200), "w": 220.0, "h": 120.0, "tick": 0.0})


func _aimed(p: Vector2, spd: float, n := 1) -> void:
	var dir := (pos - p).normalized()
	for i in n:
		_enemy_bullet(p, dir.rotated((i - (n - 1) / 2.0) * 0.18) * spd)


func _fan(p: Vector2, n: int, arc: float, spd: float, ang := INF) -> void:
	var dir := (pos - p).normalized() if ang == INF else Vector2.from_angle(ang)
	for i in n:
		var a := (i - (n - 1) / 2.0) * arc / maxf(1.0, n - 1)
		_enemy_bullet(p, dir.rotated(a) * spd)


func _ring(p: Vector2, n: int, spd: float, off := 0.0) -> void:
	for i in n:
		_enemy_bullet(p, Vector2.from_angle(off + i * TAU / n) * spd)


func _enemy_bullet(p: Vector2, v: Vector2, col := Color("#ffcf5a")) -> void:
	bullets.append({"p": p, "v": v, "dmg": 1.0, "enemy": true, "pierce": 0, "col": col, "r": 7.0, "life": 7.0, "hit": []})


func _damage(f: Dictionary, amt: float) -> void:
	if f.ally or f.hp <= 0.0:
		return
	if audit_t > 0.0:
		amt *= 2.0
	if not f.boss and D.FOES.has(f.kind):
		amt *= float(D.FOES[f.kind].get("armour", 1.0))
	f.hp -= amt
	f.hitflash = 1.0
	charge = minf(100.0, charge + amt * (0.9 if not gear.has("colour_tabs") else 1.17) * (0.5 if f.boss else 1.0) * (1.0 + 0.25 * _pw("spark_plugs")) * (1.2 if _pw("highlighter") > 0 else 1.0))
	if f.hp <= 0.0:
		kills += 1
		var n: int = f.sparks + 2 * int(f.get("stolen", 0))
		if _pw("lucky") > 0 and rng.randf() < 0.25 * _pw("lucky"):
			n += 1
		if f.boss:
			n += 15 * _pw("bounty")
		if _pw("scatter") > 0:
			for i in 3 * _pw("scatter"):
				_shot(f.p, Vector2.from_angle(rng.randf() * TAU) * 600.0, 1.0, 0, Color("#fff2a8"), 3.0)
		if not f.boss and D.FOES.has(f.kind) and D.FOES[f.kind].get("split", false):
			for i in 2:
				_foe("slimelet", f.p + Vector2(0, (i * 2 - 1) * 26), {"ph": i * PI})
		if int(f.get("stolen", 0)) > 0:
			_float(f.p + Vector2(0, -30), "Refund! +%d" % (2 * int(f.stolen)), Color("#ffd36b"))
		for i in n:
			pickups.append({"p": f.p + Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)), "v": Vector2(rng.randf_range(-60, 60), rng.randf_range(-90, 90)), "t": 0.0})
		for i in (14 if not f.boss else 80):
			_part(f.p, Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 340), Color("#ffd36b") if i % 2 == 0 else Color("#c9a6ff"), 0.7, 4.0)
		_sfx("pop" if not f.boss else "boss_down")
		rings.append({"p": f.p, "t": 0.0, "max": 70.0 if not f.boss else 320.0, "life": 0.35 if not f.boss else 0.9, "col": Color("#ffd36b")})
		if not f.boss:
			shake = maxf(shake, 2.5)
		else:
			for i in 6:
				booms.append({"at": t + 0.15 * (i + 1), "p": f.p + Vector2(rng.randf_range(-110, 110), rng.randf_range(-80, 80))})
		if f.boss:
			if endless:
				bosses_down += 1
				boss_on = false
				next_boss_t = t + 60.0
				banner_txt = "STAR CAUGHT\n%s is down. %d so far. Keep flying." % [String(f.get("name", "")), bosses_down]
			else:
				boss_dead_t = t
				banner_txt = "STAR CAUGHT\n%s is down. Terasparks are flying to you." % String(stage.boss_name)
			banner_t = 2.2
			shake = 14.0
			for b in bullets:
				if b.enemy: b.life = 0.0


func _hurt() -> void:
	if invuln > 0.0 or done:
		return
	if shield > 0:
		shield -= 1
		invuln = 0.8
		_float(pos + Vector2(0, -40), "Shield!", Color("#f1d6ff"))
		return
	if gold_shield > 0:
		gold_shield -= 1
		invuln = 0.8
		_float(pos + Vector2(0, -40), "Gold shield (Megistus will invoice)", Color("#ffd36b"))
		return
	hull -= 1
	hits_taken += 1
	hurt_flash = 0.0 if reduce_motion else 0.5
	no_hit_t = 0.0
	ramp = 0.0
	invuln = 1.4 + (0.5 if _pw("slipstream") > 0 else 0.0) + (0.6 if _pw("cool_head") > 0 else 0.0)
	battery_t = 0.0
	if hull <= 0 and _pw("second_wind") > 0 and not wind_used:
		wind_used = true
		hull = 1
		_float(pos + Vector2(0, -60), "Second Wind!", Color("#a6ff7a"), 1.8)
	if hull == 1:
		_banter("low")
	shake = 8.0
	if _pw("good_bones") > 0:
		for b in bullets:
			if b.enemy and b.p.distance_to(pos) < 220.0:
				b.life = 0.0
		rings.append({"p": pos, "t": 0.0, "max": 220.0, "life": 0.5, "col": Color("#c9a6ff")})
	_sfx("hurt")
	if hull <= 0:
		_end(false)


# ---------------------------------------------------------------- bullets, pickups, zones, particles

func _update_bullets(dt: float) -> void:
	var nspd := _nspd()
	for b in bullets:
		b.life -= dt
		if b.has("fuse"):
			b.fuse -= dt
			if b.fuse <= 0.0:
				b.life = 0.0
				for i in int(b.frag):
					_shot(b.p, Vector2.from_angle(-0.4 + i * 0.8 / maxf(1, int(b.frag) - 1)) * 750.0, 1.0, 0, Color("#f4ead8"))
				continue
		if b.has("home") and not b.enemy:
			var tgt = _nearest_foe(b.p)
			if tgt != null:
				var want: Vector2 = (tgt.p - b.p).normalized() * b.v.length()
				b.v = b.v.lerp(want, minf(1.0, dt * 4.0))
		if b.has("wave"):
			b.p.x += b.v.x * dt
			var w: Dictionary = b.wave
			b.p.y = w.y + sin((b.p.x - pos.x) * 0.02 + w.ph) * w.amp * minf(1.0, (2.5 - b.life) * 3.0)
		else:
			b.p += b.v * dt * (nspd if b.enemy else 1.0)
		if b.p.x < -40 or b.p.x > W + 60 or b.p.y < TOP - 40 or b.p.y > H + 40:
			b.life = 0.0
		if b.life <= 0.0:
			continue
		if b.enemy:
			if b.p.distance_to(pos) < b.r + 7.0:
				b.life = 0.0
				if wall_t > 0.0 or charge_t > 0.0:
					continue
				_hurt()
			elif ship_id == "triumvirate":
				for i in 2:
					var ep := pos + Vector2(cos(orbit_a + PI * i), sin(orbit_a + PI * i)) * 56.0
					if b.p.distance_to(ep) < b.r + 12.0:
						b.life = 0.0
		else:
			for f in foes:
				if f.ally or f.hp <= 0.0 or b.hit.has(f):
					continue
				if b.p.distance_to(f.p) < f.r + b.r:
					_damage(f, b.dmg)
					if b.has("frag"):
						b.fuse = 0.0
						b.life = 0.0
						for fi in int(b.frag):
							_shot(b.p, Vector2.from_angle(-0.4 + fi * 0.8 / maxf(1, int(b.frag) - 1)) * 750.0, 1.0, 0, Color("#f4ead8"))
						break
					b.hit.append(f)
					_part(b.p, Vector2(rng.randf_range(-80, 40), rng.randf_range(-80, 80)), b.col, 0.25, 3.0)
					if f.boss and not reduce_motion and rng.randf() < 0.5:
						_part(b.p, Vector2(rng.randf_range(-220, 40), rng.randf_range(-160, 160)), Color("#ffd36b"), 0.35, 5.0)
					if b.pierce <= 0:
						b.life = 0.0
						break
					b.pierce -= 1
	bullets = bullets.filter(func(x): return x.life > 0.0)


func _nearest_foe(p: Vector2):
	var best = null
	var bd := 1e9
	for f in foes:
		if f.ally or f.hp <= 0.0 or f.p.x > W:
			continue
		var d: float = f.p.distance_to(p)
		if d < bd:
			bd = d; best = f
	return best


func _update_pickups(dt: float) -> void:
	var reach := 150.0 * (2.0 if gear.has("vault_keys") else 1.0) * (1.0 + 0.6 * _pw("magnet")) * (1.8 if _pw("skeleton_key") > 0 else 1.0)
	for k in pickups:
		k.t += dt
		var d: float = k.p.distance_to(pos)
		if d < reach or boss_dead_t >= 0.0:
			k.v = k.v.lerp((pos - k.p).normalized() * 700.0, minf(1.0, dt * 6.0))
		elif k.t > 1.2:
			# Loose Terasparks drift your way after a moment (drones can still beat you to them).
			k.v = k.v.lerp((pos - k.p).normalized() * 230.0, minf(1.0, dt * 2.0))
		else:
			k.v = k.v.lerp(Vector2(-90, 0), dt)
		k.p += k.v * dt
		if d < 26.0:
			k["got"] = true
			sparks += 1
			if _pw("gold_rush") > 0:
				charge = minf(100.0, charge + 1.5)
			if rng.randf() < 0.5: _sfx("spark")
	pickups = pickups.filter(func(x): return not x.get("got", false) and x.p.x > -30)


func _update_zones(dt: float) -> void:
	for z in zones:
		z.x -= 70.0 * dt
		var inside: bool = Rect2(z.x, z.y, z.w, z.h).has_point(pos)
		if inside:
			z.tick -= dt
			if z.tick <= 0.0:
				z.tick = 0.5
				if sparks > 0:
					sparks -= 1
					sparks_lost += 1
					_float(pos + Vector2(0, -30), "-1 (Megistus property)", Color("#ffd36b"), 0.8)
	zones = zones.filter(func(z): return z.x + z.w > -10)


func _update_parts(dt: float) -> void:
	for p in parts:
		p.life -= dt
		p.p += p.v * dt
		p.v *= 0.94
	parts = parts.filter(func(x): return x.life > 0.0)
	for r in rings:
		r.t += dt
	rings = rings.filter(func(x): return x.t < x.life)
	for b in booms:
		if t >= b.at and not b.get("done", false):
			b["done"] = true
			shake = maxf(shake, 8.0)
			_sfx("pop")
			rings.append({"p": b.p, "t": 0.0, "max": 120.0, "life": 0.45, "col": Color("#c9a6ff")})
			for i in 18:
				_part(b.p, Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(80, 300), Color("#ffd36b") if i % 3 else Color("#ffffff"), 0.6, 4.0)
	booms = booms.filter(func(x): return not x.get("done", false))
	for fl in floaters:
		fl.life -= dt
		fl.p.y -= 30.0 * dt
	floaters = floaters.filter(func(x): return x.life > 0.0)


func _offer_cards() -> void:
	offer = C.offer(pw, String(wpn.kind), String(ship.faction), pilot_id, gear, rng)
	if offer.is_empty():
		next_pick = kills + 999
		return
	if bot:
		_take(offer[0])
		return
	picking = true
	pick_sel = 0
	pick_opened_ms = Time.get_ticks_msec()
	_sfx("rare")
	_banter("card")


func _take(id: String) -> void:
	pw[id] = _pw(id) + 1
	picks += 1
	next_pick = kills + 12 + 6 * picks
	picking = false
	offer = []
	match id:
		"patch", "spare_wick":
			max_hull += 1
			hull = mini(max_hull, hull + 1)
		"deflector":
			shield += 1
		"iron_lung":
			max_hull += 2; hull = mini(max_hull, hull + 2); shield += 1
		"gold_plating", "bulwark":
			gold_shield += 1
		"knock_off":
			var others := pw.keys().filter(func(k): return k != "knock_off" and _pw(k) < int(C.CARDS[k].max))
			if not others.is_empty():
				var cp: String = others[rng.randi() % others.size()]
				_float(pos + Vector2(0, -70), "Knock-off of %s!" % C.CARDS[cp].name, Color("#ff7ad9"), 2.0)
				pw[cp] = _pw(cp) + 1
				if cp in ["patch", "spare_wick"]:
					max_hull += 1; hull = mini(max_hull, hull + 1)
				elif cp == "deflector":
					shield += 1
				elif cp == "gold_plating":
					gold_shield += 1
	_float(pos + Vector2(0, -50), C.CARDS[id].name + "!", Color("#ffe3a3"), 1.6)
	_sfx("epic")
	rings.append({"p": pos, "t": 0.0, "max": 160.0, "life": 0.5, "col": Color("#ffe3a3")})
	invuln = maxf(invuln, 1.0)
	queue_redraw()


func _reroll() -> void:
	if rerolls <= 0:
		return
	rerolls -= 1
	var old := offer.duplicate()
	var fresh: Array = C.offer(pw, String(wpn.kind), String(ship.faction), pilot_id, gear, rng)
	# Prefer cards that weren't just shown.
	fresh.sort_custom(func(a, b): return int(old.has(a)) < int(old.has(b)))
	offer = fresh
	pick_sel = 0
	_sfx("common")
	queue_redraw()


var pick_opened_ms := 0


func _input(e: InputEvent) -> void:
	# Mouse goes through _input: the menu's Control root eats clicks before _unhandled_input.
	if done or not (e is InputEventMouseButton or e is InputEventMouseMotion):
		return
	if picking:
		_pick_input(e)
		get_viewport().set_input_as_handled()
	elif not paused and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		_special()
		get_viewport().set_input_as_handled()


func _pick_input(e: InputEvent) -> void:
	if Time.get_ticks_msec() - pick_opened_ms < 450:
		return   # a held fire/special key shouldn't grab a card the instant the star falls
	if (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_R) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y):
		_reroll(); return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and reroll_rect.has_point(e.position):
		_reroll(); return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_1, KEY_KP_1]: pick_sel = 0; _take(offer[0]); return
		if e.keycode in [KEY_2, KEY_KP_2] and offer.size() > 1: pick_sel = 1; _take(offer[1]); return
		if e.keycode in [KEY_3, KEY_KP_3] and offer.size() > 2: pick_sel = 2; _take(offer[2]); return
	if e.is_action_pressed("ui_left") or (e is InputEventKey and e.pressed and e.keycode == KEY_A):
		pick_sel = (pick_sel + offer.size() - 1) % offer.size(); queue_redraw(); return
	if e.is_action_pressed("ui_right") or (e is InputEventKey and e.pressed and e.keycode == KEY_D):
		pick_sel = (pick_sel + 1) % offer.size(); queue_redraw(); return
	if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A):
		_take(offer[pick_sel]); return
	if e is InputEventMouseMotion:
		for i in card_rects.size():
			if card_rects[i].has_point(e.position) and pick_sel != i:
				pick_sel = i; queue_redraw()
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in card_rects.size():
			if card_rects[i].has_point(e.position):
				_take(offer[i]); return


func _card_timers(dt: float) -> void:
	if _pw("lantern_glow") > 0:
		glow_t -= dt
		if glow_t <= 0.0:
			glow_t = 0.25
			for f in foes:
				if not f.ally and f.hp > 0.0 and f.p.distance_to(pos) < 130.0:
					_damage(f, 0.5 * _pw("lantern_glow") * (0.5 if f.boss else 1.0))


func _boss_name(bk: String) -> String:
	if bk == "leviathan":
		return "The Harbour Leviathan"
	for st in D.STAGES:
		if st.boss == bk and not st.get("endless", false):
			return String(st.boss_name)
	return bk


func _update_naps(dt: float) -> void:
	# Wingmate: a friendly ship from the local yard, once a stage at a quarter of the way.
	if wing_due and not boss_on and t >= float(stage.len) * 0.25:
		wing_due = false
		var wm: Dictionary = D.WINGMATES[mini(stage_idx, D.WINGMATES.size() - 1)]
		foes.append({"kind": "wing", "ship": wm.ship, "p": Vector2(-60, pos.y + 90), "y0": 0.0, "hp": 1.0, "max": 1.0, "t": 0.0, "r": 20.0,
			"boss": false, "ally": true, "ally_t": 14.0, "shoot_t": 0.5, "sparks": 0, "hitflash": 0.0, "slot": Vector2(-20, 115)})
		_float(Vector2(260, TOP + 60), String(wm.line), Color("#bfe8ff"), 3.5)
	# Sleeping stars: friendly, never shot. Fly into one and it wakes up and helps.
	if not nap_due.is_empty() and not boss_on and t >= float(stage.len) * float(nap_due[0]):
		nap_due.pop_front()
		napstars.append({"p": Vector2(W + 60, rng.randf_range(TOP + 90, H - 90)), "t": 0.0})
	for n in napstars:
		n.t += dt
		n.p.x -= 70.0 * dt
		if n.p.distance_to(pos) < 60.0:
			n["woke"] = true
			charge = 100.0 if _pw("star_map") > 0 else minf(100.0, charge + 50.0)
			for i in 6:
				pickups.append({"p": n.p + Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)), "v": Vector2(rng.randf_range(-80, 80), rng.randf_range(-120, 120)), "t": 0.0})
			rings.append({"p": n.p, "t": 0.0, "max": 140.0, "life": 0.6, "col": Color("#fff2a8")})
			_float(n.p + Vector2(-90, -50), "A sleeping star wakes, yawns, and helps. Special +50", Color("#fff2a8"), 2.2)
			_sfx("spark")
	napstars = napstars.filter(func(x): return not x.get("woke", false) and x.p.x > -80)


func _part(p: Vector2, v: Vector2, col: Color, life: float, size: float) -> void:
	if reduce_motion and parts.size() > 80:
		return
	parts.append({"p": p, "v": v, "col": col, "life": life, "max": life, "s": size})


func _float(p: Vector2, txt: String, col: Color, life := 1.4) -> void:
	floaters.append({"p": p, "t": txt, "col": col, "life": life})


func _end(cleared: bool, retreated := false) -> void:
	if done:
		return
	done = true
	var kept := sparks
	if gear.has("gold_contract") and kept > 0:
		var cut := int(ceil(kept * 0.25))
		kept -= cut
		sparks_lost += cut
	finished.emit({"cards": pw.keys().map(func(k): return "%s%s" % [C.CARDS[k].name, (" x%d" % _pw(k)) if _pw(k) > 1 else ""]), "endless": endless, "bosses": bosses_down, "cleared": cleared, "retreated": retreated, "sparks": kept, "lost": sparks_lost, "kills": kills, "hits": hits_taken,
		"time": t, "stage": stage_idx, "ship": ship_id, "pilot": pilot_id})


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var off := Vector2.ZERO
	if shake > 0.0 and not reduce_motion:
		off = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))
	draw_set_transform(off)
	# Backdrop: two Cometchasers Sonnet layers in parallax, under a veil so shots stay readable.
	for layer in [["bg0", 12.0, 1.0], ["bg1", 40.0, 0.5]]:
		if layer[0] == "bg1" and stage.get("no_bg1", false):
			continue
		var bt: Texture2D = tex[layer[0]]
		var bh: float = (H - TOP) * float(layer[2])
		var bw := bt.get_width() * bh / bt.get_height()
		var x := -fposmod(t * float(layer[1]), bw)
		while x < W:
			draw_texture_rect(bt, Rect2(x, H - bh, bw + 1, bh), false, Color(0.75, 0.75, 0.85) if layer[0] == "bg1" else Color.WHITE)
			x += bw
	draw_rect(Rect2(0, TOP, W, H - TOP), stage.veil)
	# The Great Space Ocean falls from above in slow bright sheets.
	for s in sheets:
		var x: float = fposmod(s.x - t * s.s, W + 200) - 100
		draw_rect(Rect2(x, TOP, s.w, H - TOP), Color(0.8, 0.9, 1.0, s.a))
	for s in stars:
		var x2: float = fposmod(s.p.x - t * 160.0 * s.z, W)
		draw_circle(Vector2(x2, s.p.y), 1.0 + s.z * 1.4, Color(1, 1, 1, 0.3 + s.z * 0.6))
	# Gold zones.
	for z in zones:
		draw_rect(Rect2(z.x, z.y, z.w, z.h), Color(1.0, 0.8, 0.25, 0.22))
		draw_rect(Rect2(z.x, z.y, z.w, z.h), Color(1.0, 0.8, 0.25, 0.8), false, 2.0)
		draw_string(font, Vector2(z.x + 8, z.y + 20), "MEGISTUS PROPERTY", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd36b"))
	# Pickups: Terasparks.
	for k in pickups:
		var r := 5.0 + sin(k.t * 10.0) * 1.5
		draw_circle(k.p, r + 4, Color(0.6, 0.9, 1.0, 0.25))
		Art._star(self, k.p, r + 2, Color("#bfe8ff"))
	# Foes.
	for f in foes:
		_draw_foe(f)
	# Sleeping stars.
	for n in napstars:
		var bob := Vector2(0, sin(n.t * 1.6) * 6.0)
		draw_circle(n.p + bob, 52.0 + sin(n.t * 3.0) * 4.0, Color(1.0, 0.95, 0.6, 0.16))
		if tex.has("sleeping_star"):
			var st: Texture2D = tex.sleeping_star
			draw_texture_rect(st, Rect2(n.p + bob - st.get_size() * 0.5, st.get_size()), false)
		draw_string(font, n.p + bob + Vector2(-46, 66), "fly close to wake", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fff2a8"))
	# Shockwaves.
	for r in rings:
		var k: float = r.t / r.life
		var rc: Color = r.col
		rc.a = 1.0 - k
		draw_arc(r.p, lerpf(8.0, r.max, k), 0, TAU, 40, rc, 3.0 * (1.0 - k) + 1.0)
	# Player.
	if not (invuln > 0.0 and int(t * 20) % 2 == 0 and wall_t <= 0.0):
		if ship_id == "contrary":
			var tx: Texture2D = tex.contrary
			var sz := tx.get_size() * 0.7
			draw_texture_rect(tx, Rect2(pos - sz / 2.0, sz), false)
		else:
			Art.draw(self, ship_id, pos, 1.0, t)
	if ship_id == "triumvirate":
		for i in 2:
			var ep := pos + Vector2(cos(orbit_a + PI * i), sin(orbit_a + PI * i)) * 56.0
			Art.draw(self, "triumvirate", ep, 0.35, t)
	if shield > 0 or gold_shield > 0:
		draw_arc(pos, 52, 0, TAU, 32, Color("#f1d6ff") if shield > 0 else Color("#ffd36b"), 3.0)
	if wall_t > 0.0:
		draw_arc(pos, 60 + sin(t * 20) * 4, 0, TAU, 32, Color(1, 0.6, 0.4, 0.8), 5.0)
	if charge_t > 0.0:
		draw_circle(pos + Vector2(50, 0), 26, Color(1, 0.8, 0.4, 0.35))
	draw_circle(pos, 5, Color(1, 1, 1, 0.9))
	# Bullets.
	for b in bullets:
		if b.enemy:
			draw_circle(b.p, b.r + 3, Color(b.col, 0.35))
			draw_circle(b.p, b.r, b.col)
			draw_circle(b.p, b.r * 0.45, Color.WHITE)
		else:
			draw_line(b.p - b.v.normalized() * (b.r * 4.0), b.p, Color(b.col, 0.4), b.r * 2.2)
			draw_line(b.p - b.v.normalized() * (b.r * 3.0), b.p, b.col, b.r)
	for p in parts:
		draw_circle(p.p, p.s * (p.life / p.max), Color(p.col, p.life / p.max))
	for fl in floaters:
		draw_string(font, fl.p + Vector2(-80, 0), fl.t, HORIZONTAL_ALIGNMENT_CENTER, 160 if fl.t.length() < 20 else 520, 16, Color(fl.col, minf(1.0, fl.life * 2)))
	if flash > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(1, 0.95, 0.85, flash * 0.35))
	if hurt_flash > 0.0:
		draw_rect(Rect2(0, TOP, W, H - TOP), Color(1, 0.2, 0.25, hurt_flash * 0.35))
	draw_set_transform(Vector2.ZERO)
	_draw_hud()


func _draw_foe(f: Dictionary) -> void:
	var col := Color(1, 1, 1)
	if f.hitflash > 0.0:
		col = Color(1, 1, 1).lerp(Color(3, 3, 3), f.hitflash * 0.5)
	if f.ally:
		col = Color(0.7, 1.0, 0.7)
	if f.kind == "drone":
		var gold := Color("#e3b341").lerp(Color(1, 1, 1), f.hitflash * 0.6)
		var pts := PackedVector2Array([f.p + Vector2(0, -16), f.p + Vector2(14, 0), f.p + Vector2(0, 16), f.p + Vector2(-14, 0)])
		draw_colored_polygon(pts, Color("#15121a"))
		pts.append(pts[0])
		draw_polyline(pts, gold, 2.5)
		draw_circle(f.p, 4.0 + sin(f.t * 8.0), Color("#ffd36b"))
		if int(f.get("stolen", 0)) > 0:
			draw_string(font, f.p + Vector2(-10, -22), "+%d" % int(f.stolen), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd36b"))
		return
	if f.kind == "wing":
		Art.draw(self, String(f.ship), f.p, 0.8, f.t)
		return
	if f.kind == "raider":
		Art.draw(self, "raider", f.p, 0.6, f.t, not f.ally)
		return
	if f.kind == "flagship":
		Art.flagship(self, f.p, f.t, f.hitflash)
		if tex.has("megi_commander"):
			var mt: Texture2D = tex.megi_commander
			draw_texture_rect(mt, Rect2(f.p + Vector2(-50, -200), mt.get_size() * 0.8), false, col)
		_boss_bar(f)
		return
	var key: String = D.FOES[f.kind].tex if not f.boss else D.BOSSES[f.kind].tex
	if not tex.has(key):
		draw_circle(f.p, f.r, Color("#c9a6ff"))
		return
	var tx: Texture2D = tex[key]
	var k := 1.0
	if f.boss:
		k = D.BOSSES[f.kind].scale
	elif f.kind == "puffer_s":
		k = 0.7
	elif D.FOES.has(f.kind):
		k = float(D.FOES[f.kind].get("k", 1.0))
	var sz := tx.get_size() * k
	draw_texture_rect(tx, Rect2(f.p - sz / 2.0, sz), false, col)
	if f.boss:
		_boss_bar(f)


func _draw_cards() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.01, 0.06, 0.72))
	draw_string(title_font, Vector2(0, 118), "A SHOOTING STAR FALLS", HORIZONTAL_ALIGNMENT_CENTER, W, 42, Color("#ffe3a3"))
	draw_string(font, Vector2(0, 152), "Catch one card. It stays with you until this sortie ends.", HORIZONTAL_ALIGNMENT_CENTER, W, 18, Color("#f4ead8"))
	var pn := {}
	for k in D.PILOTS: pn[k] = String(D.PILOTS[k].name).split(",")[0]
	var gn := {}
	for k in D.GEAR: gn[k] = D.GEAR[k].name
	var fn := {}
	for k in D.FACTIONS: fn[k] = D.FACTIONS[k].name
	card_rects = []
	var cw := 300.0
	var ch := 360.0
	var gap := 40.0
	var x0 := (W - (cw * offer.size() + gap * (offer.size() - 1))) / 2.0
	for i in offer.size():
		var id: String = offer[i]
		var c: Dictionary = C.CARDS[id]
		var tag: String = c.tag
		var accent := Color("#c9a6ff")
		if tag.begins_with("wpn:"): accent = Color("#8fd3ff")
		elif tag.begins_with("fac:"): accent = D.FACTIONS[tag.substr(4)].glow
		elif tag.begins_with("pilot:"): accent = Color("#ffd36b")
		elif tag.begins_with("gear:"): accent = Color("#a6ff7a")
		elif tag == "combo": accent = Color("#ff7ad9")
		var sel := i == pick_sel
		var r := Rect2(x0 + i * (cw + gap), 190 - (14 if sel else 0), cw, ch)
		card_rects.append(r)
		draw_rect(r, Color("#160f2a"))
		draw_rect(r.grow(-6), Color(accent, 0.08))
		draw_rect(r, accent if sel else Color(accent, 0.55), false, 4.0 if sel else 2.0)
		# Emblem: a star, or the pilot's face for pilot cards.
		var em := r.position + Vector2(cw / 2.0, 96)
		if tag.begins_with("pilot:") and tex.has("pilot"):
			draw_texture_rect(tex.pilot, Rect2(em - Vector2(56, 56), Vector2(112, 112)), false)
			draw_rect(Rect2(em - Vector2(56, 56), Vector2(112, 112)), accent, false, 2.0)
		else:
			draw_circle(em, 54, Color(accent, 0.18))
			Art._star(self, em, 34 + (sin(t * 3.0 + i) * 2.0 if not reduce_motion else 0.0), accent)
		draw_string(font, r.position + Vector2(0, 186), String(C.why(id, pn, gn, fn)).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, cw, 13, accent)
		draw_string(title_font, r.position + Vector2(0, 222), String(c.name), HORIZONTAL_ALIGNMENT_CENTER, cw, 28, Color("#f4ead8"))
		draw_multiline_string(font, r.position + Vector2(20, 262), String(c.text), HORIZONTAL_ALIGNMENT_CENTER, cw - 40, 17, -1, Color("#f4ead8"))
		var lvl := _pw(id)
		if lvl > 0:
			draw_string(font, r.position + Vector2(0, ch - 46), "You have %d. This makes %d of %d." % [lvl, lvl + 1, int(c.max)], HORIZONTAL_ALIGNMENT_CENTER, cw, 13, Color("#bfe8ff"))
		draw_string(font, r.position + Vector2(0, ch - 18), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_CENTER, cw, 18, Color(accent, 0.9))
	draw_string(font, Vector2(0, 600), "1, 2, 3 · arrows and Enter · click · pad A", HORIZONTAL_ALIGNMENT_CENTER, W, 15, Color(1, 1, 1, 0.6))
	reroll_rect = Rect2(W / 2.0 - 150, 618, 300, 36)
	var can := rerolls > 0
	draw_rect(reroll_rect, Color("#2a1f4a") if can else Color(0.1, 0.1, 0.12))
	draw_rect(reroll_rect, Color("#e7b45a") if can else Color(1, 1, 1, 0.2), false, 2.0)
	var rt := ("Draw three new cards (R)  ·  %d left" % rerolls) if can else "No redraws left this sortie"
	draw_string(font, reroll_rect.position + Vector2(0, 24), rt, HORIZONTAL_ALIGNMENT_CENTER, reroll_rect.size.x, 15, Color("#f4ead8") if can else Color(1, 1, 1, 0.4))


func _boss_bar(f: Dictionary) -> void:
	var w := 520.0
	var x := (W - w) / 2.0
	draw_rect(Rect2(x, H - 34, w, 14), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(x, H - 34, w * maxf(0.0, f.hp / f.max), 14), Color("#ff7a7a"))
	draw_string(font, Vector2(x, H - 40), String(f.get("name", stage.boss_name)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)


func _draw_hud() -> void:
	draw_rect(Rect2(0, 0, W, TOP), Color("#120c22"))
	draw_line(Vector2(0, TOP), Vector2(W, TOP), Color("#e7b45a"), 2.0)
	# Pilot portrait and special meter.
	var pt: Texture2D = tex.pilot
	draw_texture_rect(pt, Rect2(8, 4, 48, 48), false)
	draw_rect(Rect2(8, 4, 48, 48), Color("#e7b45a"), false, 2.0)
	var pl: Dictionary = D.PILOTS[pilot_id]
	draw_string(font, Vector2(64, 22), "%s · %s" % [pl.name, pl.special], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f4ead8"))
	draw_rect(Rect2(64, 30, 200, 12), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(64, 30, 2.0 * charge, 12), Color("#ffe3a3") if charge >= 100.0 else Color("#c9a6ff"))
	if charge >= 100.0:
		draw_string(font, Vector2(270, 41), "READY (Space)", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffe3a3"))
	# Hull pips.
	draw_string(font, Vector2(400, 22), "Hull", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f4ead8"))
	for i in max_hull:
		var c := Color("#ff7a7a") if i < hull else Color(1, 1, 1, 0.15)
		draw_rect(Rect2(400 + i * 22, 28, 16, 16), c)
	# Card meter: kills toward the next falling star.
	var prev_pick := 0 if picks == 0 else next_pick - (12 + 6 * picks)
	var kp := clampf(float(kills - prev_pick) / maxf(1.0, float(next_pick - prev_pick)), 0.0, 1.0)
	draw_rect(Rect2(400, 47, 190, 4), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(400, 47, 190 * kp, 4), Color("#ffe3a3"))
	draw_string(font, Vector2(450, 22), "Cards %d" % picks, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffe3a3"))
	# Sparks.
	Art._star(self, Vector2(620, 28), 10, Color("#bfe8ff"))
	draw_string(font, Vector2(636, 35), "%d Terasparks" % sparks, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#bfe8ff"))
	# Stage progress.
	var prog := clampf(t / float(stage.len), 0.0, 1.0)
	if endless:
		prog = 1.0 - clampf((next_boss_t - t) / 60.0, 0.0, 1.0) if not boss_on else 1.0
	draw_string(font, Vector2(840, 22), String(stage.name) + ("  ·  %d bosses down  ·  %.0f s" % [bosses_down, t] if endless else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f4ead8"))
	draw_rect(Rect2(840, 30, 260, 10), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(840, 30, 260 * prog, 10), Color("#e7b45a"))
	if audit_t > 0.0:
		draw_string(font, Vector2(1110, 22), "AUDIT x2", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe3a3"))
	if biscuit_t > 0.0:
		draw_string(font, Vector2(1110, 42), "(crunch)", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f4ead8"))
	draw_string(font, Vector2(1180, 22), "Esc pause", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.5))
	if banner_t > 0.0:
		var a := clampf(banner_t, 0.0, 1.0)
		var lines := banner_txt.split("\n")
		draw_string(title_font, Vector2(0, 300), lines[0], HORIZONTAL_ALIGNMENT_CENTER, W, 44, Color(1, 0.93, 0.8, a))
		for li in range(1, lines.size()):
			draw_string(font, Vector2(0, 312 + li * 30), lines[li], HORIZONTAL_ALIGNMENT_CENTER, W, 18, Color(1, 1, 1, a))
	if cutin_t > 0.0:
		# Pilot cut-in: a band across the screen with the pilot's picture and line.
		var a := minf(1.0, cutin_t * 3.0)
		var slide := (1.3 - cutin_t) * 900.0 if cutin_t > 1.1 else 0.0
		var y0 := 80.0
		draw_rect(Rect2(0, y0, W, 150), Color(0.07, 0.05, 0.13, 0.82 * a))
		draw_line(Vector2(0, y0), Vector2(W, y0), Color(GOLD_C, a), 2.0)
		draw_line(Vector2(0, y0 + 150), Vector2(W, y0 + 150), Color(GOLD_C, a), 2.0)
		draw_texture_rect(tex.pilot, Rect2(60 - slide, y0 - 20, 170, 170), false, Color(1, 1, 1, a))
		var pl2: Dictionary = D.PILOTS[pilot_id]
		draw_string(title_font, Vector2(260 - slide * 0.5, y0 + 62), String(pl2.special).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 0.93, 0.8, a))
		draw_string(font, Vector2(262 - slide * 0.5, y0 + 100), "%s: \"%s\"" % [pl2.name, pl2.line], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, a))
	if banter_t > 0.0 and not banter_txt.is_empty():
		var ba := minf(1.0, banter_t * 2.0)
		var br := Rect2(360, TOP + 8, 560, 76)
		draw_rect(br, Color(0.06, 0.04, 0.12, 0.7 * ba))
		draw_rect(br, Color(0.91, 0.71, 0.35, 0.8 * ba), false, 2.0)
		if tex.has("pilot"):
			draw_texture_rect(tex.pilot, Rect2(br.position + Vector2(6, 6), Vector2(64, 64)), false, Color(1, 1, 1, ba))
		draw_string(font, br.position + Vector2(82, 24), String(D.PILOTS[pilot_id].name).split(",")[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.91, 0.71, 0.35, ba))
		draw_multiline_string(font, br.position + Vector2(82, 46), banter_txt, HORIZONTAL_ALIGNMENT_LEFT, 466, 16, 2, Color(1, 1, 1, ba))
	if paused:
		draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.6))
		draw_string(title_font, Vector2(0, 320), "Paused", HORIZONTAL_ALIGNMENT_CENTER, W, 48, Color.WHITE)
		draw_string(font, Vector2(0, 370), "Esc, B or Start to fly on · R or pad Y to head home (you keep the Terasparks you carry)", HORIZONTAL_ALIGNMENT_CENTER, W, 18, Color.WHITE)
		if not pw.is_empty():
			var names := pw.keys().map(func(k): return "%s%s" % [C.CARDS[k].name, (" x%d" % _pw(k)) if _pw(k) > 1 else ""])
			draw_multiline_string(font, Vector2(140, 420), "Cards this sortie: " + ", ".join(names), HORIZONTAL_ALIGNMENT_CENTER, W - 280, 16, -1, Color("#ffe3a3"))
	if picking:
		_draw_cards()
