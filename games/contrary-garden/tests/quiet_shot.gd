extends SceneTree
## Quiet Plot screens: plot with bands and a flower band, song, ceremony CG, Band Book, achievements, dev.
var main
var q
var f := 0
var tag := "land"
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "pt"
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/qs_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
	if f == 8:
		_save("help")
		q.panel = ""
		var R = q.R
		R.extend(99)
		R.extend(99)
		for p in [[Vector2i(1, 0), "thistle"], [Vector2i(2, 0), "thistle"], [Vector2i(1, 1), "fern"], [Vector2i(1, 2), "fern"], [Vector2i(3, 1), "rose"], [Vector2i(4, 1), "daisy"], [Vector2i(3, 3), "amp_lily"], [Vector2i(4, 3), "amp_lily"], [Vector2i(5, 3), "riot_poppy"], [Vector2i(0, 4), "ballad_iris"], [Vector2i(5, 5), "nightshade"]]:
			R.sow(p[0], p[1])
		R.toggle_pond(Vector2i(2, 4))
		R.tick(14 * 60.0, false)
		R.events.clear()
		R.found_bands.clear()
		R.tick(60.0, true)
		q.sel = Vector2i(3, 1)
	if f == 14:
		_save("plot")
		q.next_song = 0.0
		q._take_events()
	if f == 20:
		q.cer = {}
		q.cer_q.clear()
		q.next_song = 0.0
	if f == 34:
		_save("song")
		q._act("panel", "book")
	if f == 40:
		_save("ceremony_slide")
	if f == 42:
		q.panel = ""
		q.cer = {"key": "line3:amp_lily+amp_lily+riot_poppy", "cells": [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)], "t": 3.6, "done": false}
	if f == 48:
		_save("cg")
		q.cer = {}
		q.panel = "book"
	if f == 54:
		_save("book")
		q.panel = "achievements"
	if f == 60:
		_save("ach")
		q.panel = "dev"
	if f == 66:
		_save("dev")
		q._act("dev_skip", 86400)
	if f == 72:
		_save("away")
		q.panel = "requests"
	if f == 78:
		_save("requests")
		q.panel = ""
		q.sel = Vector2i(3, 1)
		q.ring = Vector2i(3, 1)
		q.ring_t = 1.0
	if f == 84:
		_save("ring_plant")
		q.sel = Vector2i(2, 2)
		q.ring = Vector2i(2, 2)
	if f == 90:
		_save("ring_soil")
		q.panel = "seeds"
	if f == 96:
		_save("seeds")
		q.panel = ""
		q.ring = Vector2i(-1, -1)
		q._zoom_at(q._cell_center(Vector2i(3, 3)), 2.2)
	if f == 102:
		_save("zoom")
		q._act("fit", null)
		q.sel = Vector2i(3, 1)
		q._perform("solo")
	if f == 140:
		_save("perform")
		q._stop_perform()
		for w in q.R.waiting():
			while q.R.catch_up(w):
				pass
		q.evo_q.clear()
		for fb in q.R.flower_bands():
			q.R.found_bands[fb.key] = true
		q.sel = Vector2i(3, 3)
		q._perform("fband")
	if f == 180:
		_save("perform_band")
		q._stop_perform()
		q.panel = "more"
	if f == 186:
		_save("more")
		q.market_q = Vector2i(1, 0)
		q.panel = "market"
	if f == 192:
		_save("market")
		q.panel = ""
		q.sel = Vector2i(1, 0)
		q.ring = Vector2i(1, 0)
	if f == 198:
		_save("ring_sell")
		q.ring = Vector2i(-1, -1)
		q.cer = {}
		q.cer_q.clear()
		q.R.stats["sold"] = 1
		for i in 12:
			q._spawn_critter()
	if f == 210:
		_save("critters")
		q._critter_tap(0)
		q.letter = q.L.DISPATCHES[0]
		q.panel = "letter"
	if f == 216:
		_save("letter")
		q.panel = "help"
	if f == 222:
		_save("help2")
		quit()
	return false
