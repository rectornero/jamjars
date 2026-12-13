extends RefCounted
## Rainy evenings (Nero 9 Dec 10:48, idea 3 of 6): now and then it rains. The picker says so, the places change
## (the market squeezes under its awnings, the pier has the fishermen's hut, the cliff bench has its little roof),
## she says something about it, and the date screen has rain and its sound, very quiet.
## Rain never stops a date and changes no numbers. About one evening in five, never two in a row, never the first
## two evenings; fixed by the save's seed, so it is the same if you look again. Nothing runs on the real clock.
## API: Weather.rain(save) -> bool (the evening about to be picked / being played: save.evenings + 1)
##      Weather.steps(save, id, place) -> Array (the place and her line, on a rainy evening)
##      Weather.make_fx() -> Control (rain streaks over the date screen)

const D := preload("res://scripts/data.gd")

const PLACE_LINES := {
	"market": "Rain drums on the awnings. The stallholders pull the lanterns in under the canvas, and the whole market squeezes into one warm, dripping lane.",
	"pier": "Rain on the Night Pier. You shelter in the fishermen's hut at the very end, the door left open on the sea.",
	"lighthouse": "Rain lashes the gallery glass. Inside the lamp room it's warm and loud and very private.",
	"cliff": "Rain on the cliff path. The bench at the top has a little wooden roof, just big enough for two.",
	"shore": "Rain on Halcyon Shore. You end up under the lifeguard hut's overhang, sand on your feet.",
	"dock": "Rain on the dock. A tarp, two crates, and the sound of it on everything.",
	"seaside": "Warm rain on the sea. Nobody else is out. The whole shore is yours and very wet.",
	"springs": "Rain on the hot spring: cold on your shoulders, warm everywhere else, steam everywhere.",
}
const INDOOR := "Rain against the windows all evening, steady and soft."
const HER := {
	"aria": ["Rain! Nobody can blame us for staying in one place. It's weather. It's official.", "I brought an umbrella. I always bring an umbrella. ...I'm going to pretend I didn't, so we have to share."],
	"delia": ["Listen to it. Rain plays everything it touches. The awning's a little sharp. I'll forgive it.", "I like rain. It means nobody's in a hurry, not even me."],
	"clem": ["Rain's good for business. Everyone comes in. Tonight I'm closed. It's just you.", "Perfect weather. Nobody follows anyone in the rain. Old rule."],
	"mara": ["RAIN! Can we run in it? We're running in it. ...Okay, we're wet now. Worth it!", "Gerald hates rain. I love it. We're very different. Come here, you're dripping."],
	"charlotte": ["Rain. Everything's wet. Nothing can catch. I can relax. ...I'm relaxing. Look at me relaxing.", "I could dry us both off in a second. I won't. I'd singe your collar. Share the awning instead."],
}


static func rain_on(save: Dictionary, ev: int) -> bool:
	if ev <= 2:
		return false
	var h := hash("%d:%d:rain" % [int(save.get("seed", 1)), ev])
	if absi(h) % 5 != 0:
		return false
	return not rain_on(save, ev - 1)


static func rain(save: Dictionary) -> bool:
	return rain_on(save, int(save.get("evenings", 0)) + 1)


static func steps(save: Dictionary, id: String, place: String) -> Array:
	if not rain(save):
		return []
	var out: Array = [["n", String(PLACE_LINES.get(place, INDOOR))]]
	if HER.has(id):
		var n := int(save.get("rain_seen", 0))
		save["rain_seen"] = n + 1
		out.append(["s", "bright", HER[id][n % 2]])
	return out


static func make_fx() -> Control:
	var fx := RainFx.new()
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.name = "Rain"
	return fx


class RainFx extends Control:
	var _drops: Array = []
	var _rng := RandomNumberGenerator.new()

	func _ready() -> void:
		_rng.seed = 7
		for i in 140:
			_drops.append(Vector3(_rng.randf_range(0, 1300), _rng.randf_range(-720, 720), _rng.randf_range(0.6, 1.0)))

	func _process(delta: float) -> void:
		for i in _drops.size():
			var d: Vector3 = _drops[i]
			d.y += 820.0 * d.z * delta
			d.x -= 120.0 * d.z * delta
			if d.y > 740:
				d = Vector3(_rng.randf_range(0, 1400), _rng.randf_range(-80, -10), d.z)
			_drops[i] = d
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.25, 0.32, 0.45, 0.12))
		for d in _drops:
			var a := Vector2(d.x, d.y)
			draw_line(a, a + Vector2(-5, 26) * d.z, Color(0.85, 0.9, 1.0, 0.22 * d.z), 1.4)
