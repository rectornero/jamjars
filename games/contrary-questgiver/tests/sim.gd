extends SceneTree
## Sim harness: plays many counter days headless and prints what the jar tunes.
## Run: godot --headless --path games/contrary-questgiver -s tests/sim.gd -- days=300
const P := preload("res://scripts/puzzle.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var days := 300
	for a in OS.get_cmdline_user_args():
		if a.begins_with("days="): days = int(a.substr(5))
	var t0 := Time.get_ticks_msec()
	var unique := 0
	var naive_right := 0.0
	var naive_notes := 0
	var best_notes := 0
	var pairs := 0
	for i in days:
		var n := 3 + i % 3
		var d := P.free_day(n, 90000 + i * 13)
		if P.solutions(d.advs, d.reqs).size() == 1: unique += 1
		pairs += n
		# naive bot: takes each request in order, first free adventurer that looks right (no chats, '?' = unknown, assumed fine)
		var used := {}
		var rights := 0
		for rid in d.reqs:
			var r := P.req(rid)
			var pick := ""
			for aid in d.advs:
				if used.has(aid): continue
				var a := P.adv(aid)
				var hid: Array = d.hidden.get(aid, [])
				var ok := true
				for k in r.needs:
					if not a.talents.has(k) and not hid.has(k): ok = false
				if r.place != "" and r.place == a.fear and not hid.has("fear"): ok = false
				if r.get("avoid", "") != "" and a.talents.has(r.avoid) and not hid.has(r.avoid): ok = false
				if ok: pick = aid; break
			if pick == "":
				for aid in d.advs:
					if not used.has(aid): pick = aid; break
			used[pick] = true
			if P.fits(P.adv(pick), r): rights += 1
		naive_right += float(rights) / n
		naive_notes += P.notes_for(rights, n)
		best_notes += P.notes_for(n, n)
	var ms := Time.get_ticks_msec() - t0
	print("days %d in %d ms; unique solution %d/%d" % [days, ms, unique, days])
	print("naive bot (no chats, first fit): %.0f%% matches right, %.1f notes a day" % [naive_right * 100.0 / days, float(naive_notes) / days])
	print("perfect play: %.1f notes a day" % (float(best_notes) / days))
	print("Lost & Found: pull 5 notes; Legend Take = 30 pulls = 150 notes = %.0f perfect days, %.0f naive days" % [150.0 / (float(best_notes) / days), 150.0 / (float(naive_notes) / days)])
	quit(0 if unique == days else 1)
