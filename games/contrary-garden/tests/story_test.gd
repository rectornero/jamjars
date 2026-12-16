extends SceneTree
## Greenhorn Trials checks: every scene parses and is referenced, every stage's rival/arch/cards exist, stars and
## rewards follow the rules (best kept, each paid once, lanes open in order), choices and flags work.
const S := preload("res://scripts/story/story_script.gd")
const Prog := preload("res://scripts/story/story_progress.gd")
const B := preload("res://scripts/battle/battle_rules.gd")
const D := preload("res://scripts/data.gd")
const Skins := preload("res://scripts/story/story_skins.gd")
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func _init() -> void:
	var scenes := S.load_all()
	var camp := Prog.load_campaign()
	ok(scenes.size() >= 30, "scenes load (%d)" % scenes.size())
	ok(camp.stages.size() == 19, "19 stages")
	# every stage's scenes exist; every scene is used by a stage
	var used := {}
	for st in camp.stages:
		for k in ["scene", "after", "between"]:
			if st.has(k):
				ok(scenes.has(st[k]), "%s.%s -> %s exists" % [st.id, k, st[k]])
				used[st[k]] = true
		if st.kind in ["duel"]:
			ok(B.RIVALS.has(st.rival), st.id + " rival known")
		if st.has("arch"):
			ok(B.ARCHETYPES.has(st.arch), st.id + " arch known")
		for k in ["rival_deck", "hand"]:
			for c in st.get(k, []):
				ok(not B.card(c).is_empty(), "%s %s card %s exists" % [st.id, k, c])
		for r in st.get("gauntlet", []):
			ok(B.RIVALS.has(r), "gauntlet rival " + r)
		ok((st.stars as Array).size() <= 3, st.id + " at most 3 stars")
		for key in st.get("rewards", {}):
			var rw: Dictionary = st.rewards[key]
			if rw.has("plant"):
				ok(D.SPECIES.has(rw.plant) and not rw.plant in D.STARTER_SPECIES and not rw.plant in D.BANNER_SPECIES, st.id + " plant reward is a new, non-banner species")
			if rw.has("skin"):
				ok(not Skins.item(rw.skin).is_empty(), st.id + " skin exists")
			for sp in rw.get("seeds", {}):
				ok(D.SPECIES.has(sp), st.id + " seed species " + sp)
	# optional puzzles (Nero 15 Dec 00:04): beside a real stage, scene exists, cards exist, fixed board on the grid
	var stage_ids := {}
	for st in camp.stages:
		stage_ids[st.id] = true
	var pzs: Array = camp.get("puzzles", [])
	ok(pzs.size() == 10, "10 puzzles (%d)" % pzs.size())
	for pz in pzs:
		ok(pz.kind == "puzzle" and stage_ids.has(pz.follows), pz.id + " follows a real stage")
		ok(scenes.has(pz.scene), pz.id + " scene exists")
		used[pz.scene] = true
		ok(B.RIVALS.has(pz.rival), pz.id + " rival known")
		ok(str(pz.get("hint", "")) != "", pz.id + " has a hint")
		ok((pz.stars as Array).size() == 3, pz.id + " has 3 stars")
		var q: Dictionary = pz.puzzle
		ok((q.water as Array).size() == int(q.rounds) and (q.hand as Array).size() >= 1, pz.id + " water and hand per round")
		if q.has("leader"):
			ok(B.LEADERS.has(q.leader), pz.id + " leader known")
		for h in q.hand:
			for c in h:
				ok(not B.card(c).is_empty(), "%s card %s exists" % [pz.id, c])
		for side in ["you", "foe"]:
			for u in q[side]:
				ok(B.UNIT.has(u.sp) and int(u.st) >= 0 and int(u.st) <= 5 and int(u.at[0]) < B.COLS and int(u.at[1]) < B.ROWS, "%s %s unit %s on the grid" % [pz.id, side, u.sp])
		for sp in pz.get("rewards", {}).get("2", {}).get("seeds", {}):
			ok(D.SPECIES.has(sp), pz.id + " seed species " + sp)
	for k in scenes:
		ok(used.has(k), "scene %s is used" % k)
	# one skin per base fighting plant
	var skin_sp := {}
	for it in Skins.ITEMS:
		skin_sp[it.species] = true
	for sp in ["daisy", "fern", "thistle", "rose", "moss", "nightshade"]:
		ok(skin_sp.has(sp), "outfit for " + sp)
	# speakers are all cast (voices + plates)
	var inv := S.inventory(scenes)
	for w in inv.who:
		ok(w in ["You", "Grimgor", "Vex", "Kettlebrand", "Mildew", "Vorga", "Hush", "Gran"], "known speaker " + w)
	# parser shape
	var t := S.parse("@ a\n== K | T\nX (smug): hi: there\n-- nar\n[choice]\n> one {flag:f1}\nX: in one\n> two {name:Bob}\n[if flag:f1]\nX: yes\n[else]\nX: no\n[endif]\n[/choice]\n[slam BIG]\n")
	var st0: Array = t.a.steps
	ok(t.a.title == "T" and st0[1].who == "X" and st0[1].mood == "smug" and st0[1].text == "hi: there", "line parse")
	ok(st0[2].op == "nar" and st0[3].op == "choice" and st0[3].options.size() == 2, "choice parse")
	ok(st0[3].options[1].steps[0].op == "if" and st0[3].options[1].steps[0]["else"].size() == 1, "if/else inside a choice")
	ok(st0[3].options[1].tags == ["name:Bob"] and st0[4].cmd == "slam", "tags and commands")
	# progress
	var P := Prog.new(camp, {})
	ok(P.is_open("prologue") and not P.is_open("e1"), "only the prologue is open at first")
	var r := P.record("prologue", {})
	ok(r.cleared_now and P.is_open("e1"), "prologue clears and opens e1")
	r = P.record("e1", {"winner": 1, "score": [1, 3], "lost": 9})
	ok(not r.cleared_now and P.star_count("e1") == 0 and r.pay.is_empty(), "a loss pays nothing and clears nothing")
	r = P.record("e1", Prog.duel_facts({"winner": 0, "score": [3, 2], "lost": 5}))
	ok(r.cleared_now and r.new_stars == [0], "a win clears with star 1")
	ok(r.pay.size() == 2, "clear + star 1 pay")
	r = P.record("e1", Prog.duel_facts({"winner": 0, "score": [3, 0], "lost": 1}))
	ok(r.new_stars == [1, 2] and r.pay.size() == 2 and not r.cleared_now, "replay adds stars 2 and 3, paid once")
	r = P.record("e1", Prog.duel_facts({"winner": 0, "score": [3, 0], "lost": 0}))
	ok(r.new_stars.is_empty() and r.pay.is_empty() and P.star_count("e1") == 3, "nothing paid twice; best kept")
	r = P.record("e1", Prog.duel_facts({"winner": 1, "score": [0, 3], "lost": 0}))
	ok(P.star_count("e1") == 3, "a later loss never removes stars")
	ok(not Prog.check("lost<=3", {"winner": 1, "lost": 0}), "'lose few plants' needs a win")
	ok(Prog.check("garden_plants>=3", {"garden_plants": 3, "winner": 0}), "garden fact")
	ok(Prog.check("overgod", {"overgod": 0}) and not Prog.check("overgod", {"overgod": 1}), "overgod is yours only")
	ok(P.max_stars() == 17 * 3, "51 stars in all (%d)" % P.max_stars())
	ok(P.puzzle_max() == 30, "30 puzzle stars apart (%d)" % P.puzzle_max())
	ok(not P.is_open("pz_scar_tissue") and P.is_open("pz_first_shoots"), "a puzzle opens when the stage beside it is cleared")
	ok(P.current() != "pz_first_shoots" and P.index_of("pz_first_shoots") == -1, "puzzles never block the lane")
	r = P.record("pz_first_shoots", {"winner": 0, "lost": 0, "water_left": 2})
	ok(r.cleared_now and P.puzzle_stars() == 3 and P.total_stars() == 3, "puzzle stars count apart from story stars")
	print("story_test: %d scenes, %d stages, %s" % [scenes.size(), camp.stages.size(), "ALL PASS" if fails == 0 else "%d FAILED" % fails])
	quit(1 if fails > 0 else 0)
