extends SceneTree
## Shout-Off fx moments to PNG: xvfb-run -a godot --path . -s tests/stage_shot.gd
var main
var step := 0
var stg
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 10:
		main._start(false)
	if step == 14:
		var g = main.g
		for i in 3:
			var c = g._new_plant(["rose", "thistle", "nightshade"][i])
			c.form = "BF"
			c.water = 3
			c["calm"] = 7
			g.cells[i] = c
		main._start_shout()
		stg = main.get_child(main.get_child_count() - 1)
	if step == 20:
		stg._begin()
		stg._enter("response")
	if step > 20 and step < 40:
		stg.t0_us = Time.get_ticks_usec() - 1500000
	if step == 30:
		stg._press(true)
	if step == 33:
		stg._press(false)
	if step == 38:
		_save("/tmp/cg_fx_wave.png")
		stg.sh.g.won = true
		stg.sh.verses = [{"win": true, "margin": 2}, {"win": true, "margin": 2}]
		stg._enter("verdict")
	if step == 110:
		_save("/tmp/cg_fx_master.png")
		stg.sh.g.won = false
		stg.sh.verses = [{"win": false, "margin": -2}, {"win": false, "margin": -2}]
		stg.juice.n = 0
		stg.verdict_lit = false
	if step == 200:
		_save("/tmp/cg_fx_greenhorn.png")
		quit()
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
