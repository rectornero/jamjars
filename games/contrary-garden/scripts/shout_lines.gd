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
		"WEED THE WEAK!"
	],
	"epic": [
		"RISE, CHILDREN OF MULCH!",
		"RIDE THE SPRING FLOOD!",
		"OUR SCARS SHINE GOLD!",
		"FOR THE LAST SEEDLING!",
		"UNTO THE GREENHOUSE GATE!",
		"FORGED IN FROST WE STAND!",
		"A THOUSAND PETALS MARCH!",
		"GLORY TO THE STRUGGLE!"
	],
	"grim": [
		"FORBIDDEN IS THE COMPOST",
		"BLACK SOIL, BLACKER HEART",
		"NO HAND SHALL TEND",
		"WE GROW IN SHAME",
		"THE GREENHORN COMETH",
		"UNWATERED, UNBROKEN, UNHOLY",
		"HYMN OF THE ROTTING LEAF",
		"FROST IS OUR CATHEDRAL"
	],
	"doom": [
		"STILL. STILL. STILL.",
		"I... WAS... NOT... TOUCHED",
		"SLOWLY... THE... ROOT",
		"NOTHING... MOVES... HERE",
		"THE... LONG... FROST... KNOWS",
		"GROW... WITHOUT... MERCY",
		"SILENCE... IS... HEAVY",
		"AND... WE... ENDURED"
	]
}

const STAGE_LINES = {
	"intro": [
		"The Gods of Death have summoned you to the fence. Your plants have survived the Frost. Now they must survive each other's voices.",
		"Dawn after the Long Frost. The whole lane is here. Someone has brought a war-boar. The fence is a stage now.",
		"No touching, no watering, no mercy. Only volume. Let the Shout-Off begin."
	],
	"grimgor": [
		"Grimgor climbs onto his compost heap and points at you. \"I've kept these three alive all year. Now they'll make you deaf.\"",
		"\"My plants were raised in the Pit tradition: loud, proud, and absolutely full of seeds.\"",
		"\"I've never let go of anything in my life, neighbour. Including a grudge. Including a note.\""
	],
	"vex": [
		"Sister Vex lifts her shears like a conductor's baton. \"Pruned for silence. Trained for screaming.\"",
		"\"The Order sings one hymn a year. This is it. Brace.\"",
		"\"I cut my plants back to the bone. All that's left is the voice.\""
	],
	"hoarse": [
		"HOARSE. It shouted everything it had. Nothing left but a proud wheeze.",
		"Voice gone. Pride intact. It'll be whispering about this verse till spring.",
		"It cracked on the high note and kept going anyway. The crowd respects it. The verse does not."
	],
	"super_heavy": [
		"SUPER HEAVY. The type edge hit like a falling anvil.",
		"SUPER HEAVY. The other plant's petals blew backwards.",
		"SUPER HEAVY. Three Skulled Ones in the front row lost their horns' worth of composure."
	],
	"verdict_master": [
		"MASTER CARETAKER. The Gods of Death bow. The whole lane pretends not to have seen your garden, out of deep respect.",
		"MASTER CARETAKER. Your commission bloomed and your plants out-shouted the dead. Grimgor is crying into his beard. Vex is crying into her sleeve."
	],
	"verdict_caretaker": [
		"CARETAKER. Half a triumph, which in the Marrow Country is a perfectly good triumph. Try again, louder.",
		"CARETAKER. The gods nod once. A nod from a God of Death is worth a lot. Just not everything."
	],
	"verdict_greenhorn": [
		"GREENHORN. Your horns look a little green. The lane is too polite to mention it. It's mentioning it.",
		"GREENHORN. No commission, no victory. Your plants still love you, which is the most embarrassing part."
	]
}

# One-liner after each verse. Line 0 strong verse, 1 middling, 2 weak.
const JUDGE_VERSE = {
	"vorga": [
		"Ooh, that one's been hit before. You can hear it in the chorus.",
		"A voice with scars in it. Lovely, dear. Again, louder.",
		"Too smooth. Somebody get that plant into a fight first."
	],
	"hush": [
		"...Loud.",
		"Held.",
		"...Cracked."
	],
	"seldom": [
		"I have never heard that note before. I'm keeping it.",
		"Almost rare. Like a fight that nearly started.",
		"Pleasant. Common. Like a hymn at a stranger's funeral."
	]
}
