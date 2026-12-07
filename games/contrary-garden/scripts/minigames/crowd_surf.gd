extends "res://scripts/minigames/mini_base.gd"
## Crowd Surf (minigames-spec.md v3, game 5): the plant, pot and all, surfs a crowd of Skulled
## Ones. One button bounces it to the next raised hands; avoid the gaps. 20 seconds.
## Type sets the weight: Doom heavy with short low hops, Pit light with long fast hops,
## Epic glides while you hold, Grim can jump again in the air.
## Points: 1 for reaching each new crowd of hands, +1 for a last-moment jump off its edge
## (within the timing window before the hands run out; scars widen it by 15 ms each).
## Wild: one gap per run is caught by a bouncer instead of costing a life.

const SURF_X := 300.0          # where the plant sits on screen
const HANDS_Y := 520.0         # top of the raised hands
const FALL_Y := 660.0
const EDGE_WIN := 0.12          # seconds before the hands run out that count as last-moment
const STYLE := {
	"doom": {"speed": 230.0, "jump": 600.0, "grav": 2000.0, "gap": [70.0, 120.0], "run": [170.0, 300.0]},
	"pit": {"speed": 400.0, "jump": 640.0, "grav": 1500.0, "gap": [160.0, 290.0], "run": [220.0, 420.0]},
	"epic": {"speed": 300.0, "jump": 560.0, "grav": 1600.0, "gap": [130.0, 300.0], "run": [200.0, 380.0]},
	"grim": {"speed": 320.0, "jump": 540.0, "grav": 1800.0, "gap": [130.0, 330.0], "run": [190.0, 360.0]},
}

var crowds: Array = []         # [x0, x1] in world pixels
var dist := 0.0                # world pixels scrolled
var y := HANDS_Y
var vy := 0.0
var grounded := true
var on := 0                    # index of the crowd under (or last under) the plant
var landed_on := {}            # crowd index -> true once it paid
var pts := 0
var falls := 0
var air_jumps := 0
var gliding := false
var land_t := -10.0            # play time of the last touchdown
var bouncer_left := 0
var bouncer_anim := 0.0
var respawn := 0.0
var max_pts := 0
var surfed := 0
var timed := 0

func game_id() -> String:
	return "crowd_surf"

func title() -> String:
	return "CROWD SURF"

func how_to() -> String:
	return {"doom": "heavy: short, low hops", "pit": "light: long, fast hops", "epic": "hold in the air to glide", "grim": "press again in the air to jump twice"}[ty] + ". Jump at the last moment off the hands for a bonus."

func _start() -> void:
	duration = 20.0
	dist = 0.0
	y = HANDS_Y
	vy = 0.0
	grounded = true
	on = 0
	landed_on = {0: true}
	pts = 0
	surfed = 0
	timed = 0
	falls = 0
	air_jumps = 0
	land_t = -10.0
	bouncer_left = 1 if wild else 0
	respawn = 0.0
	_build_course()

## The crowd is laid out from the plant (no dice): crowds and gaps sized to its hop.
func _build_course() -> void:
	var s: Dictionary = STYLE[ty]
	var rng := RandomNumberGenerator.new()
	rng.seed = K.plant_seed(plant, 5)
	crowds = [[-400.0, SURF_X + 340.0]]
	var x: float = crowds[0][1]
	var end: float = SURF_X + s.speed * duration + 1400.0
	while x < end:
		var gap := rng.randf_range(s.gap[0], s.gap[1])
		var run := rng.randf_range(s.run[0], s.run[1])
		crowds.append([x + gap, x + gap + run])
		x += gap + run
	# 2 points for every crowd that starts within the 20 seconds of travel
	var reach: float = SURF_X + s.speed * duration
	var n := 0
	for i in range(1, crowds.size()):
		if crowds[i][0] < reach:
			n += 1
	max_pts = 2 * n

func world_x() -> float:
	return dist + SURF_X

func crowd_at(wx: float) -> int:
	for i in crowds.size():
		if wx >= crowds[i][0] - 10.0 and wx <= crowds[i][1] + 10.0:
			return i
	return -1

func timing_window() -> float:
	return EDGE_WIN + win_bonus

## How many seconds of hands are left under the plant (negative past the edge).
func to_edge() -> float:
	var c := crowd_at(world_x())
	if c < 0:
		return -1.0
	return (crowds[c][1] - world_x()) / STYLE[ty].speed

func _on_press(down: bool) -> void:
	if not down or respawn > 0.0:
		return
	if grounded:
		_jump(to_edge() <= timing_window())
	elif ty == "grim" and air_jumps == 0:
		air_jumps = 1
		vy = -STYLE[ty].jump * 0.85
		_burst(Vector2(SURF_X, y), 8, Color("#9ec9ff"))
		_sfx("hit_grim")

func _jump(on_beat: bool) -> void:
	grounded = false
	air_jumps = 0
	vy = -STYLE[ty].jump * (1.06 if on_beat else 1.0)
	_sfx("hit_" + ty)
	if on_beat:
		timed += 1
		pts += 1
		score = pts
		pop("LAST SECOND!", Vector2(SURF_X, y - 110), EMBER)
		hit_fx(Vector2(SURF_X, y), true)

func _step(dt: float) -> void:
	var s: Dictionary = STYLE[ty]
	bouncer_anim = maxf(0.0, bouncer_anim - dt)
	if respawn > 0.0:
		respawn -= dt
		dist += s.speed * dt
		return
	dist += s.speed * dt
	var wx := world_x()
	if grounded:
		y = HANDS_Y
		if crowd_at(wx) < 0:
			grounded = false
			vy = 0.0
	else:
		var g: float = s.grav
		gliding = ty == "epic" and held and vy > 0.0
		if gliding:
			g *= 0.22
		vy += g * dt
		if gliding:
			vy = minf(vy, 130.0)
		y += vy * dt
		if vy > 0.0 and y >= HANDS_Y and y - vy * dt <= HANDS_Y + 4.0:
			var c := crowd_at(wx)
			if c >= 0:
				_land(c)
		if y > FALL_Y:
			_fall()

func _land(c: int) -> void:
	grounded = true
	y = HANDS_Y
	vy = 0.0
	land_t = t
	on = c
	fx.puff(Vector2(SURF_X, HANDS_Y + 8), 3)
	if not landed_on.has(c):
		landed_on[c] = true
		surfed += 1
		pts += 1
		score = pts
		hit_fx(Vector2(SURF_X, HANDS_Y), false)

func _fall() -> void:
	falls += 1
	if bouncer_left > 0:
		bouncer_left -= 1
		bouncer_anim = 1.2
		y = FALL_Y
		vy = -STYLE[ty].jump * 1.25
		pop("THE BOUNCER CAUGHT YOU", Vector2(SURF_X + 40, 440), MINT)
		_sfx("growl")
		return
	pop("DROPPED", Vector2(SURF_X, 560), LILAC)
	lose_life(Vector2(SURF_X, FALL_Y))
	if state != "play":
		return
	# back up onto the next crowd of hands, no points for it
	var wx := world_x()
	for i in crowds.size():
		if crowds[i][1] > wx + 20.0:
			dist = maxf(dist, crowds[i][0] + 30.0 - SURF_X)
			landed_on[i] = true
			on = i
			break
	y = HANDS_Y
	vy = 0.0
	grounded = true
	land_t = -10.0
	respawn = 0.5

func _ratio() -> float:
	return float(pts) / float(maxi(1, max_pts))

func _score_text() -> String:
	return "Points %d" % pts

func _end_line() -> String:
	return "%d crowds surfed, %d timed bounces, %d %s" % [surfed, timed, falls, "drop" if falls == 1 else "drops"]

# ------------------------------------------------------------------ drawing

func _draw_game() -> void:
	dusk(Color("#3a2347"), Color("#0f0814"))
	# the stage far behind, lights sweeping
	draw_rect(Rect2(0, 150, 1280, 40), Color("#160b1d"))
	for k in 4:
		var x: float = 160.0 + k * 320.0 + (0.0 if _reduced() else sin(t * 0.9 + k) * 80.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 16, 150), Vector2(x + 16, 150), Vector2(x + 150, 640), Vector2(x - 150, 640)]), Color(LILAC, 0.06))
	text(Vector2(640, 182), "THE PIT AT GRIMGOR'S BARN", m.metal, 22, Color(EMBER, 0.45), true)
	# the crowd: heads everywhere, hands up where it carries you
	var sp: float = STYLE[ty].speed
	var x0 := dist - 60.0
	var step := 46.0
	var first := floorf(x0 / step) * step
	var i := 0
	while first + i * step < dist + 1340.0:
		var wx := first + i * step
		var sx := wx - dist
		var row := int(wx / step)
		var bob := 0.0 if _reduced() else sin(t * sp / 60.0 + row * 0.9) * 4.0
		var c := crowd_at(wx)
		var hy := 590.0 + (row % 2) * 14.0 + bob
		var col := Color("#160b1d")
		if c >= 0:
			# arms up to the hands line
			draw_line(Vector2(sx - 10, hy), Vector2(sx - 16, HANDS_Y + 10 + bob * 0.5), col, 7.0)
			draw_line(Vector2(sx + 10, hy), Vector2(sx + 16, HANDS_Y + 10 + bob * 0.5), col, 7.0)
			draw_circle(Vector2(sx - 16, HANDS_Y + 8 + bob * 0.5), 7, Color("#2a1830"))
			draw_circle(Vector2(sx + 16, HANDS_Y + 8 + bob * 0.5), 7, Color("#2a1830"))
		draw_circle(Vector2(sx, hy), 16, col)
		draw_colored_polygon(PackedVector2Array([Vector2(sx - 10, hy - 8), Vector2(sx - 24, hy - 26), Vector2(sx - 6, hy - 14)]), col)
		draw_colored_polygon(PackedVector2Array([Vector2(sx + 10, hy - 8), Vector2(sx + 24, hy - 26), Vector2(sx + 6, hy - 14)]), col)
		draw_circle(Vector2(sx - 5, hy), 2.2, Color(EMBER, 0.7))
		draw_circle(Vector2(sx + 5, hy), 2.2, Color(EMBER, 0.7))
		draw_rect(Rect2(sx - 20, hy + 12, 40, 120), col)
		i += 1
	# the bouncer
	if bouncer_anim > 0.0 or (wild and bouncer_left > 0):
		var bx := SURF_X + 40.0
		var by := 640.0 - bouncer_anim * 40.0
		var bc := Color("#0b0610")
		draw_rect(Rect2(bx - 34, by - 10, 68, 100), bc)
		draw_circle(Vector2(bx, by - 26), 26, bc)
		text(Vector2(bx, by + 40), "STAFF", m.rocker, 14, MINT, true)
		if bouncer_anim <= 0.0:
			text(Vector2(bx, by - 64), "1 catch", m.rocker, 14, MINT, true)
	# the surfer, pot and all
	var tilt := 0.0 if _reduced() else clampf(vy / 2400.0, -0.25, 0.25)
	var blink := respawn > 0.0 and int(respawn * 12.0) % 2 == 0
	if not blink:
		draw_set_transform(Vector2(SURF_X, y), tilt)
		draw_pot(Vector2(0, -22), 52)
		draw_set_transform(Vector2.ZERO)
		draw_plant(Vector2(SURF_X, y - 24), 1.5, "fury" if not grounded else "idle", false, tilt)
		if gliding:
			draw_arc(Vector2(SURF_X, y - 110), 60, PI * 1.15, PI * 1.85, 14, Color(D.SPECIES[plant.species].petal, 0.8), 6.0)
	# last-moment cue: the edge of the hands glows ember while the window is open
	if grounded and state == "play":
		var e := to_edge()
		if e >= 0.0 and e <= timing_window() * 2.5:
			var ex: float = crowds[crowd_at(world_x())][1] - dist
			var on_time := e <= timing_window()
			draw_arc(Vector2(ex, HANDS_Y + 8), 26, 0, TAU, 20, Color(EMBER if on_time else BONE, 0.9), 4.0 if on_time else 2.0)
