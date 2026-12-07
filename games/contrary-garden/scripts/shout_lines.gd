# Shout-Off lines for Contrary Garden (Jam Jars). Lore thread, 2026-12-07. Teen-rated, original, no real lyrics.
# SHOUTS: 3 to 5 words, split on spaces for one word per beat. Doom uses '...' as held beats.
extends RefCounted

const SHOUTS = {
	"pit": [
		"NO WATER! NO MERCY!",
		"ROOTS OUT! FISTS UP!",
		"SNIP SNIP SEVER!",
		"HANDS OFF MY SOIL!",
		"THORNS AT DAWN!",
		"SPLASH ME AND DIE!",
		"PIT OF NINETY DAYS!",
		"WEED THE WEAK!",
		"MOSH IN THE MULCH!",
		"BITE THE BIG ROOT!",
		"KICK THE WATERING CAN!",
		"PRUNE THIS, NEIGHBOUR!",
		"FAST ROOTS! FAST FISTS!",
		"NO SHADE! NO SURRENDER!"
	],
	"epic": [
		"RISE, CHILDREN OF MULCH!",
		"RIDE THE SPRING FLOOD!",
		"OUR SCARS SHINE GOLD!",
		"FOR THE LAST SEEDLING!",
		"UNTO THE GREENHOUSE GATE!",
		"FORGED IN FROST WE STAND!",
		"A THOUSAND PETALS MARCH!",
		"GLORY TO THE STRUGGLE!",
		"WE MARCH AT FIRST THAW!",
		"HEAR THE HORN TITHE CALL!",
		"BANNERS OF BROKEN STEMS!",
		"THE SEED REMEMBERS ALL!",
		"CROWNED BY THE COLD VIGIL!",
		"SING, YOU MAGNIFICENT WEEDS!"
	],
	"grim": [
		"FORBIDDEN IS THE COMPOST",
		"BLACK SOIL, BLACKER HEART",
		"NO HAND SHALL TEND",
		"WE GROW IN SHAME",
		"THE GREENHORN COMETH",
		"UNWATERED, UNBROKEN, UNHOLY",
		"HYMN OF THE ROTTING LEAF",
		"FROST IS OUR CATHEDRAL",
		"THE INQUIRY NEVER SLEEPS",
		"BURIED UNDER YOUR KINDNESS",
		"WITHER IS A PRAYER",
		"MY PETALS DRINK THE DARK",
		"CURSED BE THE GENTLE HAND",
		"MIDNIGHT HAS NO GARDENER"
	],
	"doom": [
		"STILL. STILL. STILL.",
		"I... WAS... NOT... TOUCHED",
		"SLOWLY... THE... ROOT",
		"NOTHING... MOVES... HERE",
		"THE... LONG... FROST... KNOWS",
		"GROW... WITHOUT... MERCY",
		"SILENCE... IS... HEAVY",
		"AND... WE... ENDURED",
		"ROOTS... GO... DOWN... FOREVER",
		"WAITING... IS... A... WEAPON",
		"MOSS... OUTLIVES... KINGS",
		"ONE... DROP... TOO... MANY",
		"THE... SOIL... REMEMBERS",
		"HEAVY... IS... THE... STEM"
	]
}

const STAGE_LINES = {
	"intro": [
		"The Gods of Death have summoned you to the fence. Your plants have survived the Frost. Now they must survive each other's voices.",
		"Dawn after the Long Frost. The whole lane is here. Someone has brought a war-boar. The fence is a stage now.",
		"No touching, no watering, no mercy. Only volume. Let the Shout-Off begin.",
		"The judges take their seats on three upturned compost bins. Nobody has ever seen them blink.",
		"Somebody rings the Frost bell twice. That means \"loud\". Three times means \"louder\". It is rung three times."
	],
	"grimgor": [
		"Grimgor climbs onto his compost heap and points at you. \"I've kept these three alive all year. Now they'll make you deaf.\"",
		"\"My plants were raised in the Pit tradition: loud, proud, and absolutely full of seeds.\"",
		"\"I've never let go of anything in my life, neighbour. Including a grudge. Including a note.\"",
		"\"Every seed in this lane passed through my pockets once. Some of them are still in there.\"",
		"Grimgor cracks his knuckles, then his neck, then, somehow, his compost heap. \"Ready when you are.\""
	],
	"vex": [
		"Sister Vex lifts her shears like a conductor's baton. \"Pruned for silence. Trained for screaming.\"",
		"\"The Order sings one hymn a year. This is it. Brace.\"",
		"\"I cut my plants back to the bone. All that's left is the voice.\"",
		"\"I brought quince jam for the winner. It's for me. I brought it for me.\"",
		"Sister Vex hums one note, very quietly. Your plants lean away from it."
	],
	"hoarse": [
		"HOARSE. It shouted everything it had. Nothing left but a proud wheeze.",
		"Voice gone. Pride intact. It'll be whispering about this verse till spring.",
		"It cracked on the high note and kept going anyway. The crowd respects it. The verse does not.",
		"It sang until its leaves rattled. Wrong verse to rattle in.",
		"The note went up. The plant did not follow it."
	],
	"super_heavy": [
		"SUPER HEAVY. The type edge hit like a falling anvil.",
		"SUPER HEAVY. The other plant's petals blew backwards.",
		"SUPER HEAVY. Three Skulled Ones in the front row lost their horns' worth of composure.",
		"SUPER HEAVY. The fence posts are humming. One of them may never stop."
	],
	"verse_won": [
		"The crowd stamps three times. In the Marrow Country that's a standing ovation.",
		"Your plant out-shouted it. Somewhere a Gardening Inquiry clerk drops a pen.",
		"Clean win. The other plant is pretending it meant to stop there.",
		"The front row loses a horn's worth of composure. Again."
	],
	"forfeit": [
		"An empty pot faces the Neighbour. The silence is impressive, but it isn't a verse.",
		"Nobody steps up. The judges write \"absent\" in very large letters."
	],
	"grimgor_taunt": [
		"\"That one was a warm-up. I keep my best plant in my coat.\"",
		"\"Nice verse. I'll take it. I take everything.\"",
		"\"My moss has heard louder from a mushroom.\""
	],
	"vex_taunt": [
		"\"Interesting. Prune that habit before it spreads.\"",
		"\"The Order would call that a draft.\"",
		"\"Again, and this time mean it.\""
	],
	"verdict_master": [
		"MASTER CARETAKER. The Gods of Death bow. The whole lane pretends not to have seen your garden, out of deep respect.",
		"MASTER CARETAKER. Your commission bloomed and your plants out-shouted the dead. Grimgor is crying into his beard. Vex is crying into her sleeve.",
		"MASTER CARETAKER. Mother Vorga writes your name in the Book of Scars, in the good ink."
	],
	"verdict_caretaker": [
		"CARETAKER. Half a triumph, which in the Marrow Country is a perfectly good triumph. Try again, louder.",
		"CARETAKER. The gods nod once. A nod from a God of Death is worth a lot. Just not everything.",
		"CARETAKER. The Unbroken Hush says nothing, which from the Hush is practically a song."
	],
	"verdict_greenhorn": [
		"GREENHORN. Your horns look a little green. The lane is too polite to mention it. It's mentioning it.",
		"GREENHORN. No commission, no victory. Your plants still love you, which is the most embarrassing part.",
		"GREENHORN. Saint Seldom files you under \"common, for now\". The \"for now\" is doing a lot of work."
	]
}

# One-liner after each verse. Line 0 strong verse, 1 middling, 2 weak.
const JUDGE_VERSE = {
	"vorga": [
		["Ooh, that one's been hit before. You can hear it in the chorus.", "That's a voice that has lost a fight and kept its teeth. Bravo.", "Scars, dear. I can hear every one of them."],
		["A voice with scars in it. Lovely, dear. Again, louder.", "Respectable. Danger would make it better.", "Half a war. Come back with the other half."],
		["Too smooth. Somebody get that plant into a fight first.", "That plant has been watered too much. I can hear the kindness.", "Not a single bruise in that note. Shameful."]
	],
	"hush": [
		["...Loud.", "...Yes.", "...Again. No. Never again. That was perfect."],
		["Held.", "...Fine.", "...Hm."],
		["...Cracked.", "...No.", "..."]
	],
	"seldom": [
		["I have never heard that note before. I'm keeping it.", "Rare. I'll catalogue it under \"remarkable\".", "One in a thousand. Possibly one in two thousand."],
		["Almost rare. Like a fight that nearly started.", "Uncommon. The good kind of uncommon.", "I've heard that twice before. Both times at funerals I enjoyed."],
		["Pleasant. Common. Like a hymn at a stranger's funeral.", "Common as compost. Useful, but common.", "I have heard that exact note from a kettle."]
	]
}
