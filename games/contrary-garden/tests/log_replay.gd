extends SceneTree
const B := preload("res://scripts/battle/battle_rules.gd")
# usage: godot --headless -s tests/log_replay.gd -- seed rival arch level movesfile
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var b = B.new()
	b.level = int(a[3])
	b.player_arch = a[2]
	b.setup(int(a[0]), a[1], B.archetype_deck(a[2], B.SWAP.keys()))
	var lines := FileAccess.get_file_as_string(a[4]).split("\n")
	var r := 0
	for ln in lines:
		if b.phase == "over":
			break
		ln = ln.strip_edges()
		if ln == "" :
			continue
		if ln == "END":
			b.end_planting()
			var nm := {}
			for u in b.start_units:
				nm[u.uid] = "%s %s s%d @%d,%d" % [["you","rival"][u.side], u.sp, u.stage, u.pos.x, u.pos.y]
			var dmg := {}
			var hits := {}
			for e in b.log:
				if e.kind in ["hit", "pierce", "ult_hit", "snap", "thorns"] and e.has("from"):
					var k: String = nm.get(e.from, "?")
					dmg[k] = dmg.get(k, 0) + int(e.amt)
					hits[k] = hits.get(k, 0) + 1
				if e.kind == "die":
					b.rec.append("    t%d dies: %s" % [e.t, nm.get(e.to, "?")])
			for k in dmg:
				b.rec.append("    dmg %s: %d in %d hits" % [k, dmg[k], hits[k]])
			continue
		var f := ln.split(" ")
		var i: int = b.side[0].hand.find(f[0])
		var res := ""
		if i >= 0:
			res = b.play(0, i, Vector2i(int(f[1]), int(f[2])))
		if res == "":
			b.rec.append("  !! refused " + ln)
	print(b.match_log("replay"))
	quit()
