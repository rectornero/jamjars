#!/bin/bash
# var.sh NAME N 'old=>new' ...  (env vars passed through)
cd /home/user/jamjars/games/contrary-garden
name=$1; n=$2; shift 2
if [ $# -gt 0 ]; then python3 tools/balance_tune.py scripts/battle/battle_rules.gd lg_$name "$@" >/dev/null || { echo "PATCH FAIL $name"; exit 1; }
 sed "s#res://scripts/battle/battle_rules.gd#res://tests/balance/lg_$name.gd#" tests/long_sim.gd > tests/balance/ls_$name.gd; s=tests/balance/ls_$name.gd
else s=tests/long_sim.gd; fi
out=$(LONG_N=$n XDG_DATA_HOME=/tmp/x_$name timeout 900 godot --headless --path . -s $s 2>&1 | grep "avg\|God in")
echo "== $name $(env | grep -E '^(CHOIR|PAIR|LONE|SKULL|CHOIR_ATK)=' | tr '\n' ' ')"; echo "$out" | sed 's/  vs /|/g' | cut -c1-200
