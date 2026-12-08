extends RefCounted
## The diary's words (Nero, 7 Dec 22:15 "Sneak first, then they share it"; 22:41-22:42 they write in it at the end of
## each day, and again after the night if there is one). One entry is written per day with them, from what you did
## together; an extra one after a night. A need left frayed (15 or less) or overflowing (90 or more) colours the entry.
## Women first, as Nero asked. Their voices follow scripts/extra/<id>.gd. Nothing explicit, ever: nights are written
## the morning after, shy and warm. {name} is the player.
## Owner: the warm UI thread.

const DIARY := {
	"aria": {
		"hide": "under the guest book", "sign": "A.",
		"where": "at the little desk under her sea-view window",
		"entries": {
			"help": "{name} sat with me through the treaty notes tonight. Clause forty finally said what it wanted. I said thank you four times. I meant it five.",
			"rest": "I was made to sit. Actually sit. Someone brought ME the tea. I didn't know what to do with my hands, so I held the cup. It was nice. Don't make it a habit. Make it a habit.",
			"date": "We went out tonight. Nobody asked me for anything the whole time. I kept waiting to be needed. Instead I was just there, with {name}. Welcome, me.",
			"game": "In Step. I stood on {name}'s foot twice and apologised like a diplomat. We kept dancing anyway. The Hall was empty and it felt full.",
			"night": "I'm writing this before anyone's up. My handwriting has gone all round. I don't have a policy for this. I don't want one.",
			"fray": "Tired. The front desk had me all day and I let it. On holiday. I keep telling myself tomorrow. I wish someone would say it for me.",
			"overflow": "Everything is done. Everything. I have nothing left to file and I'm almost frightened. {name} laughed at me. I laughed too.",
			"coping": "I put a sign on the desk: BACK IN TEN MINUTES. I came back in forty. Nobody died. I'm learning.",
		},
		"handover": [["n", "Aria comes in holding a small notebook against her chest, the way she holds the guest book on busy days."],
			["s", "flustered", "This is mine. My diary. I've noticed you noticing it. I'd rather you read it than wonder."],
			["s", "bright", "There. Welcome. ...I said it to you. It counts."]],
		"caught": [["s", "neutral", "Oh. That's... mine."],
			["s", "neutral", "I write the things I can't say at the counter in there. I'd have told you, if you'd asked."],
			["s", "flustered", "Put it back. Please. We'll talk about it later. I'm not angry. I'm just... I need a moment."]],
	},
	"matilda": {
		"hide": "in the lifeguard hut, under the kit roll", "sign": "M.",
		"where": "on the edge of her bed, back to the wall",
		"entries": {
			"help": "Kit inspection with {name}. Everything accounted for. Some things counted twice, for no reason. Field manual: inefficient. Personal note: good.",
			"rest": "Stood down. Slept eight hours with the door unlocked. Woke up anyway at 0500, out of spite. Slept again. That's new.",
			"date": "Went out with {name}. Sat facing the room, not the door. Noticed after an hour. Didn't move.",
			"game": "Hold Still. {name} could not. I could. Barely. Logged as a draw.",
			"night": "Inventory, updated. Two mugs. One coat. One person I'm not going anywhere without. I'm not writing more than that. I'm smiling. Don't.",
			"fray": "Didn't check the roster today. Didn't want to. Old me would call that a breach. New me is just tired.",
			"overflow": "Roster perfect. Kit perfect. I don't know what to do with my hands. {name} gave me a stone to hold. It helped.",
			"coping": "Left my boots unlaced all evening on purpose. The ship didn't fall apart. Field manual: revised.",
		},
		"handover": [["n", "Matilda sets a battered field manual on the table between you, squares it to the edge, then pushes it an inch toward you."],
			["s", "neutral", "That's not regulation. That's mine. Achievements, useless. Everything else too."],
			["s", "flustered", "You can read it. Don't comment on the spelling. Don't comment at all. ...Comment a little."]],
		"caught": [["s", "neutral", "Put that down."],
			["s", "neutral", "Seven years, everything I owned got inspected. I thought this was the one thing that didn't."],
			["s", "neutral", "I'm not going to shout. Just... give me some time. Ask next time. I'd probably say yes."]],
	},
	"clem": {
		"hide": "at the back of the till, under the float", "sign": "C.",
		"where": "on the back-room bench, chalk dust on her sleeves",
		"entries": {
			"help": "Glass rush with {name} on the rack. Broke one, saved nine. Gave them half a mark for the one. Rounded up.",
			"rest": "Chairs up by nine. Didn't listen for the stairs. Caught myself twice and stopped. That's progress, apparently.",
			"date": "Out with {name}. They told a joke so bad I gave it a mark out of pity. Then another one out of something else. Don't tell them about the second one.",
			"game": "Last Orders. They found the coded order on the second try. Too good at it. Reminds me of someone. HERS: 4. YOURS: 4.",
			"night": "Didn't open anything till noon. Not a bar, not a curtain, not one ear. Three years I slept facing the door. Last night I didn't.",
			"fray": "Ran the bar alone and joked through all of it. Nobody noticed I wasn't laughing. In the old job I'd have noticed. Hm.",
			"overflow": "Two columns full, HERS and YOURS. Started a third. It just says: us. Nothing hidden down the side.",
			"coping": "Wrote CLOSED, GONE FISHING. Didn't go fishing. Sat on the floor eating chips with the sun pin in my hand. Then put it in a drawer.",
		},
		"handover": [["n", "Clem slaps a little book on the counter like she's serving it, and slides it across."],
			["s", "bright", "On the house. My diary. You've been eyeing it like the last pie."],
			["s", "flustered", "Read it. The first letters don't spell anything, I checked. Laugh at the good bits. Not the other bits. You'll know which."]],
		"caught": [["s", "neutral", "That's not the menu, love."],
			["s", "neutral", "Three years everybody read my board and nobody read me. That book is the one thing I ever wrote that wasn't for somebody."],
			["s", "flustered", "Back in the till. I'm not barring you. I just need an evening. Maybe three."]],
	},
	"delia": {
		"hide": "in the velvet fork case, under the ninth fork", "sign": "D.",
		"where": "at the window of her room, notebook on her knees",
		"entries": {
			"help": "Tuning round on the dock with {name}. They gripped the fork. They always grip the fork. The note died. Fourth time, it rang. I wrote down the time.",
			"rest": "In bed by nine. Didn't listen for anything. Listened for {name}'s door, a bit. That doesn't count. That isn't work.",
			"date": "Out with {name}. The sea was in D. They didn't know what that meant. I explained for ten minutes and they listened to all of it.",
			"game": "Let It Ring. {name} held the note for eleven seconds. Eleven. The apprentices take a month to get to eleven. I'm not telling them.",
			"night": "Woke at five. Didn't get up. The chimes drifted and I let them. I have never let anything drift. Writing this at seven, which is a scandal.",
			"fray": "Checked the chimes three times today. Then a fourth. I don't know what I'm listening for. Probably nothing. Probably everything a little.",
			"overflow": "Everything's in tune. Every pot, every chime, even the kettle. I sat on the dock and cried a bit, in D.",
			"coping": "Left the low fork tired on purpose. Let it be tired. It's Tuesday somewhere. {name} sat with me and said nothing. Perfect.",
		},
		"handover": [["n", "Delia hands you a notebook with a pressed leaf in it, holding it in both hands like a fork she doesn't want to drop."],
			["s", "neutral", "It's tuning notes. And... other notes. Mostly other notes."],
			["s", "flustered", "You can read it. Slowly, like listening. If something's flat, don't tell me. I already know."]],
		"caught": [["s", "neutral", "Oh. You found it."],
			["s", "neutral", "My father and I argued in the margins of the hall log for years. This one he never wrote in. It was the one place nobody answered back."],
			["s", "flustered", "Put it back in the case. Please. I'm not cross. I'm just a bit sharp. Give me a few days."]],
	},
	"charlotte": {
		"hide": "inside the empty mana jar", "sign": "Ch.",
		"where": "in the reading nook, a tiny flame for a lamp",
		"entries": {
			"help": "Page twelve again with {name} reading aloud. Third read, a spark. It stayed. They clapped. I set the bookmark on fire. Worth it.",
			"rest": "Out of mana. Lay on the cushions and did nothing on purpose. {name} brought barley. I didn't heat it with my hands. Restraint.",
			"date": "Went out with {name}. Held hands. My hand was warm. Normal warm. Not spell warm. I checked twice.",
			"game": "Small On Purpose. The candle stayed lit for a whole minute. A whole one. I wrote it in the mistakes jar by habit, then took it out.",
			"night": "Bucket: refilled. Curtains: fine. Me: not fine, in the best way. I am not writing anything else. The page is getting warm.",
			"fray": "Didn't practise. Couldn't. Everything I touched today was the wrong temperature.",
			"overflow": "Small flame, all evening, steady as a sleeping bird. I didn't even look at it. I looked at {name}.",
			"coping": "Lit one candle and let it burn out by itself. Didn't fix it. Didn't save it. Just watched. Strange. Good.",
		},
		"handover": [["n", "Charlotte holds out a notebook with scorched corners, arm fully straight, face turned away."],
			["s", "flustered", "Take it before I change my mind. Or set it on fire. Both are likely."],
			["s", "neutral", "It's my diary. You may read it. Comments in writing only. On a separate, non-flammable sheet."]],
		"caught": [["s", "flustered", "That's... that's private. That's literally the most private object I own."],
			["s", "neutral", "When I'm upset things get hot. I'm trying very hard not to be hot right now."],
			["s", "neutral", "Put it back. I'll be fine. Just not tonight. Ask me, next time. I might surprise you."]],
	},
	"mara": {
		"hide": "under Gerald's stand", "sign": "Mara",
		"where": "on her bench by the changing huts, tongue between her teeth",
		"entries": {
			"help": "Open mat with {name}. They fall like a sack of potatoes. A nice sack. A sack I like. Will train them.",
			"rest": "Wraps off. Sat on the bench with {name} for twenty-one minutes. One better than before. Writing to Nadir.",
			"date": "Went out with {name}. Asked if I could hold their hand. They said yes. I asked first. That's the rule. It's a good rule.",
			"game": "Gerald's Rhythm. Gerald won. Gerald always wins. {name} cheered for me anyway, loudly, which is the correct volume.",
			"night": "Didn't go to the beach gym this morning. Gerald will understand. Gerald is a sandbag. I'm going to put {name} higher on THE LIST.",
			"fray": "Hit the bag for an hour and didn't feel better. Sat down. Didn't feel better. Will try being still next to someone tomorrow.",
			"overflow": "Everything is good. Too good? No. A lot good. Nadir would underline this.",
			"coping": "Skipped training. On purpose. Sat on the bench and watched the stars go past the porthole. Added 'stars' to THE LIST.",
		},
		"handover": [["n", "Mara holds out a notebook with both hands, then pulls it back, then holds it out again."],
			["s", "bright", "Can I give you my diary? I'm asking first. I always ask first."],
			["s", "flustered", "It's mostly THE LIST and letters to Nadir I didn't send. You can read it all. Out loud is fine. Out loud is better."]],
		"caught": [["s", "neutral", "Hey. That's mine."],
			["s", "neutral", "I always ask first. You didn't. That's... that one stings a bit."],
			["s", "neutral", "Put it back. I'm going to go hit Gerald for a while. Not angry. Just need to move. Then we'll sit."]],
	},
}

## Distractions while you sneak a read, by place kind (each once per read, each a little weaker than the last).
const DISTRACT := {
	"aria": ["Ring the service bell downstairs", "Knock a cup in the next room", "Call up the stairs: is there more barley?"],
	"matilda": ["Rattle the armoury padlock", "Drop a boot in the corridor", "Ask through the door about the roster"],
	"clem": ["Ring the last-orders bell", "Knock a chair off a table", "Clatter down the two steps, loudly"],
	"delia": ["Strike a fork on the dock rail", "Knock the kettle so it sings", "Ask through the door: is the low E flat again?"],
	"charlotte": ["Strike the giant match", "Knock a book off the sill", "Ask through the door about page twelve"],
	"mara": ["Thump Gerald", "Drop the skipping rope", "Shout: is the toaster on THE LIST?"],
}

const SHARE_CLOSENESS := 80       # they hand you the diary at closeness 80 ...
const SHARE_HEARTS := 8           # ... with 8 hearts (Claude's numbers, OK'd by Nero 23:02 UTC)
const CAUGHT_CLOSENESS := 10      # closeness lost if they see you reading it
const LOCK_EVENINGS := 3          # and that diary is locked for three evenings


static func has(id: String) -> bool:
	return DIARY.has(id)


static func of(id: String) -> Dictionary:
	return DIARY.get(id, {})
