extends RefCounted
## Barks for the Skulled One gardeners on the battle screen (build thread shows them as speech bubbles beside the
## busts). Same voices as the story: Grimgor loud and soft-hearted, Sister Vex strict and scandalised, Kettlebrand
## in as few words as possible, Mother Mildew sweet about rot. Events: start, round_won (the rival won the round),
## round_lost, ult (the rival's plant fires its ultimate), your_ult, match_won (the rival won), match_lost, overgod.
## line(rival, event) picks one; the voice key for story_voices.gd is the rival id.

const LINES := {
	"grimgor": {
		"start": ["DRILL! Hands off your plants once you press FIGHT. That's the hard bit.", "My thistles have killed a horse. Small horse. Still.", "Stockpiling munitions, are we? Me too."],
		"round_won": ["HA! Pollen in your eye? That's not crying. That's POLLEN.", "One for the beard!", "That's how my mother hits me with the ladle. Lovingly."],
		"round_lost": ["I'M NOT CRYING. ALSO I'M CRYING.", "Oof. That's a scar I'll show people.", "Good hit! Do it again! No, don't!"],
		"ult": ["BURR CHARGE! FOR THE BEARD!", "LOOK AT IT. IT'S GOING TO HURT SO MANY THINGS."],
		"your_ult": ["Oh, that's BEAUTIFUL. Ow.", "Who taught you THAT? Me? I'm brilliant."],
		"match_won": ["Come back tomorrow. I'll go easy. I won't go easy.", "Twenty-six years of losing taught me how to win, sprout."],
		"match_lost": ["Best loser in the Marrow Country, me. You've made an old man proud.", "Don't tell my mother. She'll beat me so hard."],
		"overgod": ["THE SKY! THE SKY'S GOT A PLANT IN IT!"],
	},
	"vex": {
		"start": ["We do not say pruning. We say the culling.", "The Order sings. You will listen.", "Do not look at the quince."],
		"round_won": ["Culled. Lovingly.", "Flat. Your altos were flat.", "Confess it. You enjoyed that."],
		"round_lost": ["...That was a very good high note.", "I will be in confession about this.", "Hm. Envy is a sin. I am sinning."],
		"ult": ["DAWN BURST! Sing, my little choir!", "Hymn of teeth. Hymn of TEETH."],
		"your_ult": ["The high note is MINE.", "Who gave you permission to be beautiful?"],
		"match_won": ["Pray. Prune. Come back stronger.", "The Order thanks you for your suffering."],
		"match_lost": ["Losing is honourable. I always thought we said that to the losers.", "Go. Before I cull you out of envy."],
		"overgod": ["Mother of mercy. Mother of MERCY."],
	},
	"kettlebrand": {
		"start": ["...", "Be slow.", "Merge."],
		"round_won": ["Hm.", "...Good.", "Slow iron."],
		"round_lost": ["...", "Hm.", "Again."],
		"ult": ["...NOW.", "Forty years."],
		"your_ult": ["...Yes.", "Hm!"],
		"match_won": ["Not spring yet.", "...Come back."],
		"match_lost": ["...Good.", "You let yours be seen."],
		"overgod": ["...God."],
	},
	"mildew": {
		"start": ["Come in out of the dry, dear.", "Everything returns to service eventually.", "Bring a coat, dear. Or don't. The damp likes you."],
		"round_won": ["Oh, you rotted beautifully.", "Everything is co... everything returns to service, dear.", "There, there. Back to the soil."],
		"round_lost": ["Oh! You've preserved me.", "Well, well, well.", "Not frightened at all, are you?"],
		"ult": ["NIGHTFALL, dear.", "Let the lantern have a little look."],
		"your_ult": ["Oh, how lovely. How wet.", "That one made a wish."],
		"match_won": ["Don't blow your wish away, dear.", "Come back when you're damp enough."],
		"match_lost": ["Lovely. Lovely, lovely rot.", "That one's going in the lantern."],
		"overgod": ["Oh, the sky's ripened, dear."],
	},
}

static func line(rival: String, event: String) -> String:
	var r: Dictionary = LINES.get(rival, {})
	var a: Array = r.get(event, [])
	return "" if a.is_empty() else str(a[randi() % a.size()])
