extends RefCounted
## Notes under your door: all the words, and each person's handwriting. Logic and drawing: scripts/features/notes.gd.
##
## TRIGGERS, in the order they are tried each morning (the first person and trigger that fits writes the note):
##   birthday  their birthday (calendar module) is tomorrow; you've met (1+ heart)
##   night     last evening was a night with them
##   gift      last evening you gave them something they loved
##   game      last evening was a game together
##   first     last evening was with them (any kind): the first one of these is a thank-you
##   clue      a clue of their mystery has turned up (mysteries module)
##   fond      12+ hearts with them
##   missed    you've had 3+ hearts with them and haven't seen them for 5+ evenings
## Each note comes once, ever, and stays on the Notes page of the Ship's Log.
##
## STYLES: how each person writes. kind picks the paper drawn in code; font is one of the game's three fonts
## (hand = Caveat, body = Nunito, title = Cinzel); upper writes in capitals; list numbers the lines; tilt in degrees.

const TRIGGERS := ["birthday", "night", "gift", "game", "first", "clue", "fond", "missed"]

const STYLES := {
	"aria": {"kind": "stationery", "paper": "#fbf6ec", "ink": "#2f7d4f", "accent": "#c9a0dc", "font": "body", "size": 22, "tilt": -1.0, "sig": "— A.",
		"desc": "Hall stationery with a lilac letterhead, ruled lines, green ink, every letter the same height."},
	"matilda": {"kind": "grid", "paper": "#eef1ea", "ink": "#464c4f", "accent": "#7fb49a", "font": "hand", "size": 27, "tilt": 1.5, "sig": "— M.", "list": true,
		"desc": "A page torn out of a field manual: squared paper, pencil, a numbered list, a corner folded down."},
	"wilhelm": {"kind": "tag", "paper": "#d4b083", "ink": "#5a3019", "accent": "#d98a5f", "font": "hand", "size": 30, "tilt": -2.0, "sig": "— W.",
		"desc": "A brown parcel tag on a loop of string, big careful letters, a pressed chamomile flower."},
	"martin": {"kind": "card", "paper": "#fffdf7", "ink": "#4f3a86", "accent": "#b8323a", "font": "body", "size": 21, "tilt": 2.0, "sig": "— M.",
		"desc": "Written on the back of the three of hearts, in a neat slanting hand, purple ink."},
	"clem": {"kind": "chalk", "paper": "#2f3b36", "ink": "#f2efe6", "accent": "#8a5a34", "font": "title", "size": 21, "tilt": -1.5, "sig": "— C.", "upper": true,
		"desc": "A little slate in a wooden frame, chalk block capitals, tally marks along the bottom."},
	"delia": {"kind": "greaseproof", "paper": "#f3e7cf", "ink": "#7a4b22", "accent": "#b5803e", "font": "hand", "size": 28, "tilt": 1.0, "sig": "— D.",
		"desc": "A square of baking paper, a little see-through, with a floury thumbprint and a smudge."},
	"charlotte": {"kind": "singed", "paper": "#fcf0d8", "ink": "#c4441a", "accent": "#ec5d1c", "font": "hand", "size": 28, "tilt": 2.5, "sig": "— Ch.",
		"desc": "One of her jar slips, long and narrow, one corner scorched brown."},
	"mara": {"kind": "notebook", "paper": "#ffffff", "ink": "#3f6e33", "accent": "#6f9a5c", "font": "body", "size": 25, "tilt": -2.5, "sig": "— Mara",
		"desc": "Ripped out of a ring notebook, thick green marker, the last line underlined twice, Gerald drawn in the corner."},
}

const NOTES := {
	"aria": {
		"birthday": ["Tomorrow is a day.", "Nothing special. Please don't organise anything.", "...If you did organise something, I'd want to know what time."],
		"night": ["I didn't make a list this morning.", "I lay there and smiled at the ceiling instead.", "The ceiling has been informed."],
		"gift": ["Your present is on my desk, where the inbox used to be.", "The inbox is on the floor, thinking about what it's done."],
		"game": ["Re: last night's game.", "Score: I've forgotten it.", "Laughing: I haven't."],
		"first": ["Thank you for this evening.", "I've filed it under 'Good'.", "It's the only thing in that folder. So far."],
		"clue": ["About the day at the springs booked in my name: I'm detecting.", "If you know anything, don't tell me.", "If you know everything, tell me slowly."],
		"fond": ["I've started a new column on my list.", "It's called 'You'.", "It's longer than 'Work'. I don't know what to do about that."],
		"missed": ["The Hall has been very well run this week.", "It's awful.", "Come and ask me out and let it fall apart a bit."],
	},
	"matilda": {
		"birthday": ["Tomorrow is a date in the calendar.", "It is not an occasion.", "If there's cake, I'll attend. For security reasons."],
		"night": ["Slept past dawn. First time in seven years.", "Cause: you.", "Complaints: none."],
		"gift": ["Gift received.", "Stored in the inside pocket, left side.", "That's where the important things go."],
		"game": ["Lost. Fair and square.", "Requesting a rematch.", "Will lose that too. Looking forward to it."],
		"first": ["Evening: completed.", "Exits checked: all of them.", "Exits used: none.", "Repeat? Affirmative."],
		"clue": ["The letter in my coat lining: still there.", "Somebody sewed it in. Neat stitches.", "Investigating. Keep it quiet."],
		"fond": ["Sat facing the window at breakfast. Not the door.", "Nothing happened.", "You were in the window. That's why."],
		"missed": ["Haven't seen you in a while.", "That has been noted.", "Fix it. That's an order. A polite one."],
	},
	"wilhelm": {
		"birthday": ["It's my birthday tomorrow.", "I don't need anything.", "If you come for tea, that's everything."],
		"night": ["You were still asleep. I didn't wake you.", "The tea's on the side. Two cups.", "One of them is mine. Come and find me."],
		"gift": ["I'm keeping it in the pocket over my heart.", "It's the safest place I have."],
		"game": ["I lost. I'm glad.", "I was busy watching you win."],
		"first": ["Thank you for the evening.", "I'll make the tea next time. And the time after."],
		"clue": ["Someone keeps leaving me thank-you notes.", "In tiny letters.", "I don't know who. Don't tell me if you do."],
		"fond": ["My hands don't shake when you're near.", "I thought you should know."],
		"missed": ["I've made two cups every evening.", "I drink both.", "I'd rather drink one."],
	},
	"martin": {
		"birthday": ["It's my birthday tomorrow.", "Odds I'll pretend not to know: certain.", "Odds I'll be pleased if you know: also certain."],
		"night": ["Morning. Breakfast is on me, as agreed.", "I'm not sure when we agreed it.", "Doesn't matter. Sure thing."],
		"gift": ["I'm a priest. I should say it's the thought that counts.", "It's the present too. Thank you."],
		"game": ["You won. I checked the deck for marks.", "None. You're simply good.", "I'll be praying about it."],
		"first": ["The odds of you saying yes last night: three to one against.", "I'll never bet against you again."],
		"clue": ["Forty-one coins in the wishing pool. All heads.", "I've stopped sleeping.", "Come and lose sleep with me. It's nicer in company."],
		"fond": ["I counted the times I thought about you yesterday.", "I lost count at forty.", "I've never lost count of anything."],
		"missed": ["Odds you've been avoiding me: low.", "Odds I've noticed you've been gone: total.", "Galley, eight o'clock bell?"],
	},
	"clem": {
		"birthday": ["It's my birthday tomorrow.", "Telling you so you don't hear it from Hedda.", "She'll sing. Bring earplugs."],
		"night": ["Morning.", "Kettle's on.", "There's a mark by your name. For staying."],
		"gift": ["It's on the shelf, next to the 1st tip.", "That's the top shelf.", "There is no higher shelf."],
		"game": ["Score: you one, me nil.", "I've chalked it.", "I've rubbed it out twice. It keeps being true."],
		"first": ["One mark. For you.", "Not for the joke.", "The joke was terrible."],
		"clue": ["The door behind the ice chest is still there.", "It's a normal door.", "I'm fine. Come and look at it with me. Lunchtime."],
		"fond": ["The board has a new column.", "It just says your name.", "It's winning."],
		"missed": ["Your tab's still open.", "I haven't closed it.", "I'm not going to."],
	},
	"delia": {
		"birthday": ["It's my birthday tomorrow.", "I bake my own cake. I always have.", "This year it's for two. Don't tell anyone that's why."],
		"night": ["Up at four, as always.", "Didn't want to go.", "The roll's warm. So's the pillow. Keep them both."],
		"gift": ["I've put it on the sill by the oven.", "It's the warmest spot on the ship.", "That seemed right."],
		"game": ["We dropped the plait twice.", "I'm baking it anyway.", "Crooked bread tastes the same. Better, even."],
		"first": ["Thank you for last night.", "There's a roll under the cloth.", "It's got a star on top. That's how you know it's yours."],
		"clue": ["Found another card between the rye and the twist.", "Not my writing. Not Rosa's.", "Come and help me look for the next one."],
		"fond": ["Tried a new recipe this morning.", "It's called 'thinking about you'.", "It burned. Trying again tomorrow."],
		"missed": ["I've been baking half-batches.", "Then I remembered you weren't coming.", "Then I baked the other half anyway. In case."],
	},
	"charlotte": {
		"birthday": ["It's my birthday tomorrow.", "No candles, please.", "...One candle. I'll light it. Small."],
		"night": ["You're still asleep. I've gone to practise.", "The room's a bit warm.", "That's me. Sorry. Not sorry."],
		"gift": ["It's in the jar with the slips.", "The good jar.", "There's only one jar. It's the good one now."],
		"game": ["The flame stayed small.", "Because you were there.", "I'm not saying that's science. I'm saying that's what happened."],
		"first": ["Thank you for not running.", "Most people run.", "Nothing caught fire. You must be good for me."],
		"clue": ["Pool three was warm again.", "I was in it.", "Thinking about nothing. Nothing in particular. Nothing that's you."],
		"fond": ["New slip in the jar.", "It's about you.", "It's very, very nice. That's all you're getting."],
		"missed": ["Haven't seen you.", "The spell room's been very quiet.", "Too quiet. Come and make me nervous."],
	},
	"mara": {
		"birthday": ["MY BIRTHDAY IS TOMORROW.", "I want a cake shaped like a punching bag.", "Or anything. Or you. You'll do."],
		"night": ["Gone to train.", "Gerald is keeping your side warm.", "He's terrible at it. Come back and show him."],
		"gift": ["Didn't hit anything this morning.", "Just sat with what you gave me.", "Ten whole minutes. TEN."],
		"game": ["You kept the rhythm. I didn't.", "REMATCH.", "Then another one. Then breakfast."],
		"first": ["LAST NIGHT WAS GOOD.", "Gerald agrees.", "Gerald never agrees."],
		"clue": ["Gerald's been moved AGAIN.", "He was on the dock. He can't walk.", "Somebody's carrying him around. I'll find out who."],
		"fond": ["Wrote to Nadir.", "Two lines this time.", "One of them was about you. He'll know."],
		"missed": ["WHERE ARE YOU.", "The bag's tired of me.", "Come and stop me. Nicely."],
	},
}
