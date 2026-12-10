extends SceneTree
## Shout-Off screens on a portrait phone:
## xvfb-run -a godot --path . --resolution 720x1280 -s tests/stage_shot_pt.gd -- --portrait
var main
var step := 0
var stg
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 6:
		main.save["week_done"] = true
		main._start(false)
	if step == 10:
		var g = main.g
		for i in 3:
			var c = g._new_plant(["rose", "thistle", "nightshade"][i])
			c.form = "BF"
			c.water = 3
			c["calm"] = 7
			g.cells[i] = c
		main._start_shout()
		stg = main.get_child(main.get_child_count() - 1)
	if step == 16:
		_save("/tmp/cg_st_lineup.png")
		stg._begin()
	if step == 20:
		_save("/tmp/cg_st_intro.png")
		stg._enter("call")
	if step > 20 and step < 60:
		stg.t0_us = Time.get_ticks_usec() - 1500000
	if step == 26:
		_save("/tmp/cg_st_call.png")
		stg._enter("response")
	if step == 34:
		stg._press(true)
	if step == 36:
		stg._press(false)
	if step == 40:
		_save("/tmp/cg_st_response.png")
		stg._enter("result")
	if step == 48:
		_save("/tmp/cg_st_result.png")
		stg.sh.g.won = true
		stg.sh.verses = [{"win": true, "margin": 2}, {"win": true, "margin": 2}]
		stg._enter("verdict")
	if step == 110:
		_save("/tmp/cg_st_verdict.png")
		quit()
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
