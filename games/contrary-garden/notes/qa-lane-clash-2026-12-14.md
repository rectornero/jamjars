# Lane clash QA, 14 Dec 2026 (0.18.0, fd5e809)

## Band matrix, bot vs bot on Normal, 120 per pair (player plans first each turn, rival second)
```

doom:  vs kettlebrand(doom) 46/53/0 og11  vs grimgor(pit) 70/29/0 og13  vs vex(epic) 40/60/0 og9  vs mildew(grim) 50/50/0 og6  | avg win 51%
pit:  vs kettlebrand(doom) 35/64/0 og11  vs grimgor(pit) 54/45/0 og0  vs vex(epic) 30/68/0 og0  vs mildew(grim) 24/75/0 og0  | avg win 36%
epic:  vs kettlebrand(doom) 66/33/0 og4  vs grimgor(pit) 81/18/0 og0  vs vex(epic) 39/60/0 og0  vs mildew(grim) 55/45/0 og0  | avg win 60%
grim:  vs kettlebrand(doom) 47/52/0 og9  vs grimgor(pit) 61/38/0 og0  vs vex(epic) 32/67/0 og0  vs mildew(grim) 35/62/2 og0  | avg win 44%
exit 0
```

## Random player vs bot, 600 matches (tests/qa_fuzz.gd)
```
RESULT [177 wins, 419 losses, 4 draws]
ISSUE x86 Deep Graft used off the Altar (grey-box: Altar only)
ISSUE x53 draw 2 wrong (HAND_MAX 7)
ISSUE x4 Crowning Night off-Altar/non-Colossus climbs instead
ISSUE x2 Crowning Night buried with no own plant
ISSUE x1 Ripen on a non-doom Final stops at Titan 1/2
```

## Card costs and spell effects (tests/qa_costs.gd)
```
COST DIFFS: wall_of_death 2 (grey-box 1), harmony 2 (grey-box 1)
EFFECT anthem on Thistle: 3/4 -> 3/4 (port: ult charge half full; grey-box +2 attack)
EFFECT frost on rival Thistle: 2/4 -> 2/4 (port: first swing 4 ticks later; grey-box -2 attack)
EFFECT baptise +4 hp, mosh +2 atk, overgrow +1 stage: match
```

## Re-run on 0.18.2 (352a341)
```
RESULT random player vs bot: [197, 399, 4] ; forecast winner match 600/600
ISSUE x9 Crowning Night buried/banked | e.g. seed 8 doom t3 crowning_night @0,2 tile= pre=-/st- -> bury

doom:  vs kettlebrand(doom) 46/53/0 og11  vs grimgor(pit) 58/41/0 og13  vs vex(epic) 45/55/0 og9  vs mildew(grim) 51/48/0 og6  | avg win 50%
pit:  vs kettlebrand(doom) 41/58/0 og11  vs grimgor(pit) 49/50/0 og0  vs vex(epic) 36/63/0 og0  vs mildew(grim) 28/71/0 og0  | avg win 38%
epic:  vs kettlebrand(doom) 65/35/0 og4  vs grimgor(pit) 72/27/0 og0  vs vex(epic) 41/57/0 og0  vs mildew(grim) 54/45/0 og0  | avg win 58%
grim:  vs kettlebrand(doom) 49/50/0 og9  vs grimgor(pit) 62/36/0 og0  vs vex(epic) 35/64/0 og0  vs mildew(grim) 35/62/2 og0  | avg win 45%
COST DIFFS: none. Anthem and Frost unchanged (no attack change). Base stats unchanged (fern 2/7, pitcher 2/10, sunflower 2/9, cactus 1/8, rose 2/5, flytrap 2/4, nightshade 5/3).
```
