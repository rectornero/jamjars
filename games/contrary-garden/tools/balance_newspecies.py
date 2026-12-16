#!/usr/bin/env python3
"""Provisional banner species for weeks 2-5 (balance thread, 13 Dec). Writes tests/balance/<out>.gd from a base.
usage: balance_newspecies.py base.gd out [decks=1] [stat overrides like flytrap.hp=6 ...]"""
import sys, pathlib, re
ROOT = pathlib.Path(__file__).resolve().parent.parent
src = (ROOT / sys.argv[1]).read_text()
out = sys.argv[2]
decks = "decks=0" not in sys.argv
NEW = {
 "flytrap":   dict(type="epic", hp=5, atk=2, spd=3, cost=2, ab="snap", reach="melee", ult="Masked Feast", swap="rose",
                  help="Bites a second time when its target is below half health.", ult_help="Bites its target for triple damage."),
 "snowdrop":  dict(type="grim", hp=3, atk=1, spd=2, cost=1, ab="chill", reach="ranged", ult="Frostbite", swap="nightshade",
                  help="Its hits slow the target by 1 tick.", ult_help="Every enemy waits 3 ticks."),
 "cactus":    dict(type="pit", hp=9, atk=1, spd=4, cost=2, ab="taunt", reach="melee", ult="Needle Wall", swap="thistle",
                  help="Enemies in its column and the two beside it must hit it first; whoever hits it takes 1 back.", ult_help="Shields every plant touching it for 4."),
 "sunflower": dict(type="doom", hp=5, atk=1, spd=3, cost=2, ab="sun", reach="lob", ult="Solar Flare", swap="fern",
                  help="Each time it attacks, the most hurt ally heals 1.", ult_help="Heals every ally 3."),
}
for a in sys.argv[3:]:
    if "." in a and "=" in a:
        k, v = a.split("=", 1); sp, f = k.split(".")
        NEW[sp][f] = int(v) if v.lstrip("-").isdigit() else v
def rep(s, old, new, n=1):
    assert s.count(old) == n, (old[:70], s.count(old)); return s.replace(old, new)
rows = "".join('\t"%s": {"hp": %d, "atk": %d, "spd": %d, "cost": %d, "ab": "%s", "ult": "%s",\n\t\t"help": "%s", "ult_help": "%s"},\n'
               % (sp, d["hp"], d["atk"], d["spd"], d["cost"], d["ab"], d["ult"], d["help"], d["ult_help"]) for sp, d in NEW.items())
src = rep(src, '\t"amp_lily": {', rows + '\t"amp_lily": {')
types = ", ".join('"%s": "%s"' % (sp, d["type"]) for sp, d in NEW.items())
src = rep(src, "static func type_of(c: Dictionary) -> String:\n\treturn str(D.SPECIES[c.sp].type)",
          "const NEW_TYPE := {%s}\nstatic func type_of(c: Dictionary) -> String:\n\treturn str(D.SPECIES[c.sp].type) if D.SPECIES.has(c.sp) else str(NEW_TYPE[c.sp])" % types)
src = src.replace("str(D.SPECIES[sp].common)", "(str(D.SPECIES[sp].common) if D.SPECIES.has(sp) else sp)")
src = src.replace("str(D.SPECIES[c.sp].common)", "(str(D.SPECIES[c.sp].common) if D.SPECIES.has(c.sp) else c.sp)")
src = rep(src, '"nightshade": "ranged", "dandelion": "ranged", "daisy": "lob"}',
          '"nightshade": "ranged", "dandelion": "ranged", "daisy": "lob", ' + ", ".join('"%s": "%s"' % (sp, d["reach"]) for sp, d in NEW.items()) + "}")
src = rep(src, "\tvar abs_: Array = [u.ab]\n", "\tvar abs_: Array = [u.ab]\n\tif c.sp == \"cactus\":\n\t\tabs_.append(\"thorns\")\n")
# on-hit effects
src = rep(src, "\t\t\tif \"digest\" in u.abs and u.hp < u.max_hp:\n",
  "\t\t\tif \"snap\" in u.abs and tg.hp > 0 and tg.hp * 2 <= tg.max_hp:\n\t\t\t\t_hit(us, u, tg, dmg, t, \"snap\")\n"
  "\t\t\tif \"chill\" in u.abs and tg.hp > 0:\n\t\t\t\ttg.cd += 1\n"
  "\t\t\tif \"sun\" in u.abs:\n\t\t\t\tvar low: Dictionary = {}\n\t\t\t\tfor o in us:\n\t\t\t\t\tif o.side == u.side and o.hp > 0 and not is_flower(o.sp) and o.hp < o.max_hp and (low.is_empty() or o.max_hp - o.hp > low.max_hp - low.hp):\n\t\t\t\t\t\tlow = o\n\t\t\t\tif not low.is_empty():\n\t\t\t\t\tlow.hp += 1\n"
  "\t\t\tif \"digest\" in u.abs and u.hp < u.max_hp:\n")
# ults
src = rep(src, "\tmatch UNIT[me.sp].ab:\n\t\t\"martyr\":\n", "\tmatch UNIT[me.sp].ab:\n\t\t\"snap\":\n\t\t\tvar tg0 := _target(us, me)\n\t\t\tif not tg0.is_empty():\n\t\t\t\t_hit(us, me, tg0, me.atk * 3, t, \"ult_hit\")\n"
  "\t\t\"chill\":\n\t\t\tfor f in foes:\n\t\t\t\tf.cd += 3\n"
  "\t\t\"sun\":\n\t\t\tfor o in us:\n\t\t\t\tif o.side == me.side and o.hp > 0:\n\t\t\t\t\to.hp = mini(o.hp + 3, o.max_hp)\n"
  "\t\t\"martyr\":\n")
if decks:
    src = rep(src, '"overgrow", "overgrow", "overgrow", "overgrow", "baptise", "baptise", "ripen", "ripen"]',
                   '"overgrow", "overgrow", "overgrow", "sow_sunflower", "sow_sunflower", "baptise", "ripen", "ripen"]')
    src = rep(src, '"sow_riot_poppy", "sow_rose", "sow_daisy", "fuse", "mosh", "mosh", "reaper", "overgrow"]',
                   '"sow_riot_poppy", "sow_rose", "sow_cactus", "fuse", "mosh", "mosh", "sow_cactus", "overgrow"]')
    src = rep(src, '"seed_burst", "seed_burst", "seed_burst", "anthem", "anthem", "baptise", "baptise", "overgrow"]',
                   '"seed_burst", "seed_burst", "seed_burst", "anthem", "sow_flytrap", "sow_flytrap", "baptise", "overgrow"]')
    src = rep(src, '"frost", "reaper", "uproot", "uproot", "black_hail", "sow_nightshade", "sow_moss"]',
                   '"frost", "reaper", "uproot", "sow_snowdrop", "black_hail", "sow_snowdrop", "sow_moss"]')
(ROOT / "tests/balance" / (out + ".gd")).write_text(src)
print(out)
