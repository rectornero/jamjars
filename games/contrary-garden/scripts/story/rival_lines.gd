extends RefCounted
## Barks for the Skulled One gardeners on the battle screen (build thread shows them as speech bubbles beside the
## busts). Same voices as the story: Grimgor loud and soft-hearted, Sister Vex strict and scandalised, Kettlebrand
## in as few words as possible, Mother Mildew sweet about rot. Events: start, round_won (the rival won the round),
## round_lost, ult (the rival's plant fires its ultimate), your_ult, match_won (the rival won), match_lost, overgod.
## Lane clash (design/story-lane-clash.md): turn (each setup turn), rival_combo_ready (rival holds its band combo),
## combo (rival lands it), your_combo, fight (FIGHT pressed), lane_won (rival won a lane), lane_lost.
## line(rival, event) picks one; the voice key for story_voices.gd is the rival id.

const LINES := {
	"grimgor": {
		"start": ["DRILL! Hands off your plants once you press FIGHT. That's the hard bit.", "My thistles have killed a horse. Small horse. Still.", "Stockpiling munitions, are we? Me too."],
		"turn": ["Middle lane. I'm stacking the middle. I'm ALWAYS stacking the middle.", "Scar it! Scars are just medals you grow!", "More water, more thistles, more PROBLEMS for you."],
		"rival_combo_ready": ["My hand's GLOWING. Mosh, Fuse, Circle Pit. I'm not supposed to tell you. I'm so EXCITED.", "Uh oh. Uh oh for YOU."],
		"combo": ["CIRCLE PIT! Every scar hits TWICE!", "MOSH! FUSE! PIT! That's the whole family, sprout!"],
		"your_combo": ["You did a COMBO on me? In front of my BEARD?", "That's a pit! That's a real pit! I'm so proud I could cry. I'm crying."],
		"fight": ["FIGHT! Hands off! Watch it go!", "No more planting, only HITTING."],
		"lane_won": ["THAT LANE'S MINE!", "One for the beard!"],
		"lane_lost": ["Lovely lane. Lost it. Lovely.", "Oof! Good lane!"],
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
		"turn": ["An empty lane is a lane that has stopped singing.", "Count your lanes. I already have. Five. Mine.", "Every square a voice. Fill them."],
		"rival_combo_ready": ["The hymn is ready. You should not have left a lane empty.", "Seed. Iris. Chorus. You know how this ends."],
		"combo": ["GRAND CHORUS! Every voice, every lane!", "Sing, my little choir! All of you! LOUDER!"],
		"your_combo": ["That is OUR hymn. Who taught you- oh. I did.", "...You harmonised. With ME. Unforgivable. Again."],
		"fight": ["The culling begins.", "Silence. Then the high note."],
		"lane_won": ["Culled. Lovingly.", "That lane was flat."],
		"lane_lost": ["...That was a very good high note.", "Hm. One voice down."],
		"round_won": ["Culled. Lovingly.", "Flat. Your altos were flat.", "Admit it. You enjoyed that."],
		"round_lost": ["...That was a very good high note.", "I will be doing extra drills about this.", "Hm. Envy is bad form. I am in bad form."],
		"ult": ["DAWN BURST! Sing, my little choir!", "Hymn of teeth. Hymn of TEETH."],
		"your_ult": ["The high note is MINE.", "Who gave you permission to be beautiful?"],
		"match_won": ["Drill. Prune. Come back stronger.", "The Order thanks you for your suffering."],
		"match_lost": ["Losing is honourable. I always thought we said that to the losers.", "Go. Before I cull you out of envy."],
		"overgod": ["Forty shears. Forty shears and not ONE of them ready for THAT."],
	},
	"kettlebrand": {
		"start": ["...", "Be slow.", "Merge."],
		"turn": ["Water.", "Wait.", "Grow.", "Altar."],
		"rival_combo_ready": ["...Crowning.", "Soon."],
		"combo": ["...God.", "Forty years. Now."],
		"your_combo": ["...Hm!", "Good ladder."],
		"fight": ["Now.", "..."],
		"lane_won": ["Hm.", "Slow iron."],
		"lane_lost": ["...", "Again."],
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
		"turn": ["Your garden looks lovely, dear. Right up until the fight.", "A little weed for your square, dear. Don't thank me.", "Just a touch of damp. Everyone needs a touch of damp."],
		"rival_combo_ready": ["Oh, the lantern's warm, dear. Brace yourself. Or don't.", "Nightshade, spores, and a little bloom. Cosy."],
		"combo": ["ROT BLOOM, dear. Half of everything. Halves are cosy.", "Everyone shares, dear. Half each."],
		"your_combo": ["Oh! You've learned to grow, dear. How rude.", "That one made a wish, and it came true. Terrible."],
		"fight": ["Now we see what's under the moss, dear.", "Off you go, my little rots."],
		"lane_won": ["Back to the soil, dear.", "There, there."],
		"lane_lost": ["Oh! You've preserved me.", "Well, well, well."],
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
