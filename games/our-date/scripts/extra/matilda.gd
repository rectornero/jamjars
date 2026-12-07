extends RefCounted

const DATES := [
	{"title": "Ballistics", "steps": [
		["n", "Halcyon Shore, low tide. You've brought a bag of flat stones. Matilda inspects one like it might be a listening device."],
		["s", "neutral", "You want to throw rocks at the sea. For no reason. And it's not a signal, and nobody's coming."],
		["y", "It's called skipping. It's for fun."],
		["s", "neutral", "Fun. Right. Give me the parameters. Wind, weight, angle of entry."],
		["c", [
			["Stand behind her and guide her wrist", 2, [
				["n", "She goes very still. Not sentry still. Something else."],
				["s", "flustered", "This is a hands-on briefing. Noted. Carry on. Slowly."]]],
			["Show off a seven-skip throw first", 1, [
				["s", "bright", "Seven. Show-off. I'm going to beat that and then I'm going to be insufferable."]]],
			["Just throw it however you like", 0, [
				["n", "She throws it like a grenade. It does not skip. It does not come back."],
				["s", "neutral", "...That one was a casualty."]]]]],
		["n", "Twenty minutes later she has a tally scratched into the sand and has stopped pretending it's research."],
		["s", "bright", "Nine! Nine, {name}! Mark it down. That's a record. That's a ship record. Tell Laura."],
		["s", "flustered", "I haven't done anything useless in seven years. The Empire fined you for useless. I'm going to do it again tomorrow."],
		["c", [
			["Kiss her while she's still grinning", 2, [
				["n", "She tastes like salt air. For once she doesn't plan her way out of anything."],
				["s", "flustered", "...That was not in the briefing. Run it again. For accuracy."]]],
			["Tell her she's beautiful when she wins", 1, [
				["s", "flustered", "Then I'm going to win a lot. Strategically. Hand me another rock."]]],
			["Say Captain Nero holds the ship record", 0, [
				["s", "neutral", "Then Nero's record is getting a fine. Empire rules. Mine now."]]]]],
		["s", "bright", "Pocket that last stone. Don't skip it. I want one thing on this ship that stays put."]]},
	{"title": "Somewhere to stay", "steps": [
		["n", "The Bridge, the quiet watch. Matilda has a star chart open across the console and isn't looking at it."],
		["s", "neutral", "I used to read these to plan routes out. Three exits per system. Fastest way to anywhere that wasn't here."],
		["s", "dozing", "Tonight I've just been reading the names. Apparently there's a moon called Biscuit. Somebody had a good day."],
		["c", [
			["Sit down on the floor next to her", 2, [
				["n", "She shifts over so your shoulders touch, then pretends she just needed more room for the chart."],
				["s", "flustered", "Floor's tactically sound. Low profile. Good view of you."]]],
			["Ask which moon she'd pick", 1, [
				["s", "bright", "Biscuit. Obviously. I'd defend it to the last crumb."]]],
			["Remind her she's meant to be on watch", 0, [
				["s", "neutral", "I am on watch. The stars aren't going anywhere. I've checked."]]]]],
		["n", "The Interstellar Pigeon struts across the console, sits on the chart, and looks at you both as if it invented astronomy."],
		["s", "neutral", "That bird has slept in the same spot on this Bridge every night since I came aboard. I used to think it was stupid."],
		["s", "flustered", "Now I think it's the smartest thing on the ship. It found a place and it just... stayed. I'd like to try that. Here. With you around."],
		["c", [
			["Take her hand. 'Then stay'", 2, [
				["s", "flustered", "You make it sound easy. ...Is it easy? Don't answer. I'm going to find out."]]],
			["The pigeon would kill for your seat", 1, [
				["s", "bright", "Let it try. I've outlasted worse than a smug pigeon. Barely."]]],
			["You can always leave if it's too much", 0, [
				["s", "neutral", "I know. I've always known. That's not what I'm asking for tonight."]]]]],
		["s", "neutral", "I'm going to go and look at my pack. Not to check it. I've got something I need to decide about it."],
		["s", "bright", "Keep your door unlocked tomorrow. Or don't. I can open it either way. But it's nicer if you do."]]},
]

const EPILOGUE := {"title": "Inventory", "steps": [
	["n", "A lazy morning in the Galley. Matilda is in one of your shirts, sitting with her back to the door, and doesn't seem to have noticed."],
	["s", "dozing", "I did an inventory of your cabin. Two mugs. One coat, mine. One pick, also mine, technically. And you. You're the main item."],
	["s", "bright", "Mara asked if we're 'a thing' now. I said, 'Confirmed, recorded, filed in triplicate.' She went very quiet."],
	["n", "She slides something across the table: a brand-new key on its own tiny ring."],
	["s", "flustered", "It's for my locker. Nobody's had a key to anything of mine before. Don't lose it. Don't make a speech either."],
	["c", [
		["Put it on a string around your neck, very solemnly", 2, [
			["s", "flustered", "You're mocking me. You're mocking me and I like it. Keep it there."]]],
		["Kiss her knuckles. 'Received with thanks'", 2, [
			["s", "flustered", "That's not proper procedure. Do it to the other hand. For symmetry."]]],
		["Ask what's in the locker", 0, [
			["s", "neutral", "Spare socks and a very old biscuit. It's about the gesture, {name}."]]]]],
	["s", "neutral", "Zephir says couples should have a song. I've picked one. It's the Empire marching anthem, but we hum it slowly. Ironically."],
	["c", [
		["Hum it slowly, badly, at her", 2, [
			["n", "She laughs so hard she has to hold the table. Wilhelm pokes his head in, sees you both, and backs out smiling."],
			["s", "bright", "Worst performance I've ever heard. Again tonight."]]],
		["Suggest literally any other song", 1, [
			["s", "bright", "Fine. You pick. But if it has a key change, I'm defecting."]]],
		["Say it's a bit grim for a love song", 0, [
			["s", "neutral", "That's what makes it funny. You'll get it. I'll explain it over breakfast. Every breakfast."]]]]],
	["s", "dozing", "Five more minutes here. Then you can steal the last toast. I'll allow one theft a day. Fair's fair."],
]}

const NOTES_NEW := [
	"Nine skips. Official. I've written it in my field manual under 'Achievements, Useless.' First entry. Second entry: the kiss. That one's not useless. — M.",
	"I took the pack out of the cupboard tonight. I didn't check it. I just sat with it and thought about your door. Leave it unlocked. — M.",
	"Inventory, updated: two mugs, one coat, one key you're not allowed to lose, one person I'm not going anywhere without. Sign here. — M.",
]

## Tone of every 1-2 heart choice (label -> tender / bold / playful), used to pick the coda.
const TONES := {
	"I'll watch the door tonight. You watch me": "tender",
	"Which exit is mine?": "playful",
	"Say it again, softer": "bold",
	"At ease, soldier": "bold",
	"'I'm holding still. You're the one shaking'": "bold",
	"Focus very hard on the lock": "playful",
	"If you ever go, take me with you": "tender",
	"Maybe unpack one thing?": "tender",
	"Then let's see what comes after": "bold",
	"I'd have followed you anyway": "tender",
	"Open your arm for her": "tender",
	"Which field manual?": "playful",
	"Stand behind her and guide her wrist": "bold",
	"Show off a seven-skip throw first": "playful",
	"Kiss her while she's still grinning": "bold",
	"Tell her she's beautiful when she wins": "bold",
	"Sit down on the floor next to her": "tender",
	"Ask which moon she'd pick": "tender",
	"Take her hand. 'Then stay'": "tender",
	"The pigeon would kill for your seat": "playful",
	"Put it on a string around your neck, very solemnly": "playful",
	"Kiss her knuckles. 'Received with thanks'": "bold",
	"Hum it slowly, badly, at her": "playful",
	"Suggest literally any other song": "playful",
}

## The last evening when there aren't enough hearts: good friends, no kiss.
const FRIENDS := {"title": "Back to back", "steps": [
	["n", "Your cabin door, late. Two knocks, regulation spacing. Matilda is outside with her pack on her shoulder."],
	["s", "neutral", "Shore leave's over tomorrow. I came to say thanks. Properly. I wrote it down so I wouldn't salute."],
	["n", "She unfolds a scrap of paper, reads it, and puts it away again."],
	["s", "flustered", "It says 'thank you for the week.' It took four drafts. The first three had a section on exits."],
	["y", "It was a good week."],
	["s", "neutral", "It was. And I've worked out what it was. Not the candlelight thing. The other thing. The one where I'd trust you with my back. That's rarer. Ask the Empire."],
	["c", [
		["Agree. 'Best seat on the ship is next to you anyway'", 1, [
			["s", "bright", "Ha. Flatterer. Friends get the good seat. Facing the door. I'll even share it."]]],
		["Admit you'd hoped for a bit more", 1, [
			["s", "neutral", "I know. I could tell. You were decent about it the whole time. That's half of why I trust you."]]],
		["Offer a handshake, very formally", 0, [
			["s", "bright", "A handshake. Empire standard. ...Firm grip. Good eye contact. You pass."]]]]],
	["s", "neutral", "Here's the kind bit. I'm only saying it once. Seven years, nobody asked me what I wanted to do with an evening. You asked every night. Even when I said 'nothing.' Especially then."],
	["s", "bright", "So you're on my list. Short list. People I'd go back into a burning ship for. You're number two."],
	["y", "Who's number one?"],
	["s", "neutral", "Laura. She owes me money."],
	["n", "Behind her, the Interstellar Pigeon waddles down the corridor, stops, looks at the two of you, and sighs like a disappointed aunt."],
	["s", "bright", "Don't. Nobody asked you. ...Same beach next shore leave, {name}? Skipping rematch. Bring stones. Leave the bird."],
]}
const FRIENDS_NAME := "Back to Back"

## Ending name when the finale ends at her cabin door with a goodnight kiss.
const NOT_YET := "Tactical Withdrawal"

## Morning-after codas, played after the finale's "after" steps, by the player's dominant tone.
const CODAS := {
	"tender": {"name": "Facing the Sea", "steps": [
		["n", "Breakfast ends up back in bed. Matilda eats toast cross-legged under your blanket, her knee against yours, crumbs everywhere, no plan."],
		["s", "dozing", "I've been awake an hour. I didn't count anything. I just listened to you breathe. Don't tell anyone. It's classified."],
		["s", "neutral", "Next shore leave I want the same beach. Same stones. Your coat over both of us. You can pick where we sit. Within reason."],
		["y", "Within reason?"],
		["s", "flustered", "Facing the sea. Not the door. ...Next to you. That's the reason."],
		["n", "She takes your hand and turns it over, like she's memorising a map, then laces her fingers through yours and keeps them there."],
		["s", "dozing", "I'm staying. Not tactically. Just staying. Wake me when the pigeon starts complaining."],
	]},
	"bold": {"name": "No Exit Strategy", "steps": [
		["n", "Breakfast goes cold. Neither of you is in any hurry to explain why."],
		["s", "flustered", "For the record, none of that was in any field manual. I'd have read that one. Several times. With notes."],
		["s", "bright", "You're a menace, {name}. A warm, sneaky, extremely persuasive menace. I'm reporting you. To me. Later. Again."],
		["n", "She steals your shirt off the floor, puts it on, and makes it very clear you are not getting it back."],
		["s", "neutral", "Next shore leave we take the room at the end of the pier. Thick walls. One door. For once I'll be locking it from the inside."],
		["y", "And the exits?"],
		["s", "flustered", "What exits. Come here. Rations keep for a decade."],
	]},
	"playful": {"name": "New Ship Record", "steps": [
		["n", "Breakfast is two burnt slices and a ration bar cut into a heart. It's a bad heart. It's mostly a rhombus."],
		["s", "bright", "Don't critique the heart. I had a knife and no references. It's a field heart."],
		["s", "dozing", "I'm writing last night in the manual. 'Achievements, Useless' is full, so I've opened a new section. 'Achievements, Extremely Useful.' One entry. Long entry."],
		["n", "The Interstellar Pigeon has got in through the vent and is sitting on your boots, watching you both with total moral disapproval."],
		["s", "flustered", "Don't look at it. If you look at it, it wins. ...It's looking at my shirt. It's your shirt. It knows."],
		["y", "Should we say something?"],
		["s", "bright", "Next shore leave we take it skipping and teach it to lose. Then we come back here and hide from it. Mark it down, {name}. New ship record."],
		["n", "She laughs into your shoulder until the pigeon leaves in protest. Then she doesn't move for a very long time, and neither do you."],
	]},
}

## Needs shown on her care screen. "shared" needs are tended together; the rest are her own life.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "Actual sleep. Not sentry sleep with one eye on the door."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "Your shoulder against hers. She'll call it shared warmth."},
	{"key": "orders", "label": "Orders done", "shared": false, "blurb": "Her duty roster, ticked off. Old habits want every box filled."},
	{"key": "kit", "label": "Kit in order", "shared": false, "blurb": "Pack checked, picks oiled, boots by the door. Ready means calm."},
]

## Evening care scenes. "help" raises her own needs; "rest" sends her to sit down and you leave early.
const CARE := {
	"help": {"title": "Kit inspection", "steps": [
		["n", "Matilda's cabin. Her pack is laid out on the bunk in perfect rows, and her duty roster is pinned to the wall with a knife."],
		["s", "neutral", "Cargo inventory for Wilhelm, a hatch seal on deck two, and my kit check. In that order. Don't touch the rope, it has a system."],
		["y", "Give me a job, then."],
		["s", "bright", "Ha. Volunteer. Fine. You read the inventory out loud. I tick. If you skip a line, I'll know."],
		["n", "You read. She ticks. Somewhere around 'dried apricots, eleven tins', her shoulders come down from around her ears."],
		["c", [
			["Oil her picks while she does the hatch seal", 1, [
				["n", "When she comes back, they're laid out shining in a neat row, smallest to largest."],
				["s", "flustered", "You sorted them by size. That's... exactly how I do it. Stop being exactly how I do it. It's distracting."]]],
			["Tie off the rope the way she showed you", 1, [
				["s", "bright", "Field coil. Clean. Who taught you that? ...Oh. Me. I'm a very good teacher."]]],
			["Read the inventory in a dramatic voice", 0, [
				["s", "bright", "'Socks. Four pairs.' Don't say it like it's a tragedy. ...Say it again. That was good."]]]]],
		["n", "Every line on the roster gets its tick. She pulls the knife out of the wall and puts it away like a full stop."],
		["s", "neutral", "Done. All of it. Before nine. That's never happened."],
		["s", "flustered", "Turns out orders go faster with a second pair of hands. Your hands. Don't let it go to your head. Let it go a bit."],
	]},
	"rest": {"title": "Stand down", "steps": [
		["n", "You find Matilda in the Galley at the end of a long shift, still in her boots, writing a list of tomorrow's jobs on the back of her hand."],
		["s", "neutral", "I've got the deck two seal, a lock for Laura, and my kit. I'll sleep when it's—"],
		["n", "You put a mug of tea in front of her. Then you take the pen."],
		["s", "flustered", "That's my pen. That's theft. ...That's very warm tea."],
		["c", [
			["Take the deck two seal off her list. 'Mine now'", 1, [
				["s", "neutral", "You don't know how to do a hatch seal. ...You'll ask Wilhelm. Fine. That's allowed. Barely."]]],
			["Sit her down and unlace her boots", 1, [
				["n", "She watches you do it, very still, like nobody has ever been on that side of her boots before."],
				["s", "flustered", "Nobody's done that since basic. And that was a sergeant. And he was much, much worse at it."]]],
			["Tell her she's off duty. Captain's orders", 0, [
				["s", "bright", "Nero didn't say that. ...Nero would say that. Fine. Standing down. Under protest."]]]]],
		["s", "dozing", "Five minutes. I'll just sit. Back to the wall, eyes open. Mostly open."],
		["n", "By the second sip her eyes are not open. You put a blanket over her shoulders and the pen in her pocket."],
		["s", "dozing", "...You're leaving early. Good. Go. Leave the door how it is. I like hearing you in the corridor."],
	]},
}

## The lead-in when you decide to spend the night together. Repeatable.
const ASK_NIGHT := [
	["n", "Her cabin door. She's got her hand on the lock, and she isn't opening it, and she isn't leaving either."],
	["s", "flustered", "Tactical question. If I asked you to stay, would you want the side by the door, or the side by me? Trick question. It's the same side."],
	["y", "Then I'll take it."],
	["n", "She opens the door without looking at the lock, which for Matilda is practically a love letter."],
	["s", "bright", "Boots off at the threshold. Kit rules. ...Everything else, we'll improvise. I'm getting better at that."],
]

## Morning-after vignettes for repeated nights, picked in turn.
const NIGHTS := [
	[
		["n", "Morning. Matilda is awake first, as always, but she hasn't got up. She's lying very still with her nose against your shoulder."],
		["s", "dozing", "I did a perimeter check at four. Door, vent, you. All secure. Then I came back. That's the important part. I came back."],
		["s", "flustered", "Don't smile like that. I can feel you smiling. It's in your ribs."],
	],
	[
		["n", "You wake to the soft clink of metal. Matilda is cross-legged at the end of the bunk in your shirt, oiling her picks on a towel."],
		["s", "bright", "Morning. Don't move. You're in a very good position. I'm memorising it. For tactical reasons."],
		["y", "What tactics?"],
		["s", "flustered", "The 'get back in there' kind. Two more picks. Keep my side warm."],
	],
	[
		["n", "Her pack is by the door where it always is. Overnight, one of your socks has ended up inside it. Neither of you mentions it."],
		["s", "dozing", "The pigeon was in the vent at dawn. It saw everything. It looked so disappointed in us."],
		["s", "bright", "I've added you to the kit list, by the way. Line one. Above the rope. The rope is furious."],
		["n", "She pulls the blanket over both your heads, which she says is an advanced form of cover, and laughs into the dark."],
	],
]

## Why a night together isn't right tonight, by the need that's too low (or "hearts": too early).
const NOT_TONIGHT := {
	"rest": "Matilda yawns mid-sentence and glares at the yawn. \"I'd be asleep on my feet. You deserve me awake. All of me.\"",
	"closeness": "\"I've hardly seen you all week. I want to sit with you first. Talk. Lean. Then the rest. In order.\"",
	"orders": "\"My roster's half empty and it's shouting at me. I'd lie there ticking boxes in my head. Tomorrow. Promise.\"",
	"kit": "\"My kit's in pieces on the floor. I can't relax with my picks unoiled. I know. I know. Help me tomorrow?\"",
	"hearts": "She stops at her door and squeezes your hand. \"Not yet. I'm still learning where all your exits are. I want to know them first.\"",
}
