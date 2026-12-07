extends SceneTree
const House := preload("res://scripts/house.gd")
const Bot := preload("res://scripts/bot.gd")
func _init() -> void:
	var h = House.new()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("day="):
			for i in int(a.substr(4)):
				h.week.day += 1
			h.start_day()
	var n := 0
	while not h.s.over and n < 80:
		n += 1
		var c: Array = Bot.choose(h)
		var before: int = h.s.log.size()
		if not h.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO):
			h.act("loaf")
		print("t%02d %s cat%s ines%s %s %s | %s" % [h.s.turn, c[0], h.s.cat, h.s.ines, h.s.mode, h.stop_id(), " / ".join(h.s.log.slice(before))])
	quit()
