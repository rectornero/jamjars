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
	[
		["n", "Before dawn. Matilda is lying on her side facing you, one hand flat on your chest like she's checking you're real, which is exactly what she's doing."],
		["s", "dozing", "I didn't sleep with my back to the door. First time in eleven years. I slept with my back to nothing. My back was to you."],
		["s", "flustered", "Last night, when I went quiet. That wasn't bad quiet. That was me not knowing what to do with somebody being careful with me. ...Be careful with me again sometime. Not too soon. Tonight's soon enough."],
	],
	[
		["n", "Her duty boots are by the door, unlaced. She hasn't gone to put them on. She's tracing the line of your collarbone with one finger like a route on a map."],
		["s", "bright", "Mapping. Known safe ground. This bit's mine now. And this bit. I'm annexing."],
		["y", "Is there a treaty?"],
		["s", "flustered", "Terms are: you stay, I stay, and nobody mentions I said your name like that last night. ...Fine. You can mention it. Quietly. Only to me."],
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

## The "very special" talk before each night together (1st, 2nd, 3rd; later ones cycle).
const ASKS := [
	[
		["n", "Her cabin, late. Matilda has checked the lock three times. She's still holding the key, and she hasn't let go of it once."],
		["s", "flustered", "Full disclosure. I've planned this conversation for two days. I have contingencies. None of them start with my hands shaking."],
		["y", "We don't have to do anything. I can just stay."],
		["s", "neutral", "That's the problem. I want it. Not the room, not a safe spot. You. Seven years, I never wanted anything I couldn't carry out the door in one pack."],
		["c", [
			["Hold out your hand, palm up, and wait", 0, [
				["n", "She looks at it for a long moment. Then she puts the key in it, and her hand after."],
				["s", "flustered", "That's both items surrendered. Don't drop either. I'll know."]]],
			["Admit you're nervous too", 0, [
				["s", "bright", "You are? ...Good. Thank you. Then we're a unit. Units get nervous together. It's in the manual. I'm writing it in the manual."]]],
			["'Tell me what you need'", 0, [
				["s", "neutral", "Slow. The lamp on. And you saying my name now and then, so I know where I am. That's the whole list. I wrote it twice."]]]]],
		["s", "flustered", "Right. Decision made. You're staying tonight. I'm not checking the exits. I'm checking you. Slowly. For accuracy."],
		["n", "She turns the key and, for the first time since you've known her, puts it down on the table instead of in her pocket."],
	],
	[
		["n", "Late. The lamp's turned low. Matilda is lying on her bunk with her boots still on, staring at the ceiling like it owes her an answer."],
		["s", "neutral", "I'm going to tell you something nobody knows. Not Laura, not the Empire, not the pigeon. If it gets out, I'll know it was you."],
		["y", "My lips are sealed."],
		["s", "flustered", "Night watch. Seven years. Every night, when the perimeter went quiet, I sang. To the fence. Old harbour songs my gran used to hum."],
		["s", "bright", "Hundreds of nights and nobody ever caught me. Best-kept secret in the Imperial Army. Very proud. Very off-key."],
		["c", [
			["Ask her to sing one now", 0, [
				["n", "She takes a breath like it's a lock she isn't sure of. Then she sings two lines into the space between you, low and a little rough, and not off-key at all."],
				["s", "flustered", "That's all you get. That was a state secret. Don't clap. ...You can clap a bit."]]],
			["Promise to keep it secret forever", 0, [
				["s", "bright", "Forever's a long watch. ...Good. Then one night I'll sing you to sleep, and you'll have to pretend you didn't hear. Classified lullaby."]]],
			["Ask what her gran sang about", 0, [
				["s", "neutral", "Boats coming home. Every single one. Seven years of singing about coming home, and I never noticed. I've noticed now."]]]]],
		["s", "dozing", "Stay tonight? If I fall asleep first I might hum. It's involuntary. You'll have to be the fence."],
		["n", "You unlace her boots. She lets you, and moves over to make room, and by the time the lamp's out she's humming something about a boat coming home."],
	],
	[
		["n", "Your cabin. Matilda comes in without knocking, which is new, and sets a flat grey stone on your table. The one from the beach. The one she didn't skip."],
		["s", "neutral", "I've been thinking about procedure. Every post I ever had, there was a challenge and a password. Right word, you're let in. Wrong word, you're not."],
		["s", "flustered", "I want one for us. Just us. Nobody else on this ship gets to know it. Not even Nero. Especially not Nero."],
		["y", "What's the challenge?"],
		["s", "bright", "I say 'Status?' And you say... that's the bit I couldn't decide. You pick. It's your door too."],
		["c", [
			["'Home. All secure'", 0, [
				["s", "flustered", "Home. ...That's going to make my knees go every single time. Fine. Accepted. Logged."]]],
			["'Facing the sea'", 0, [
				["s", "bright", "Not the door. The sea. You've been listening. That's the most dangerous thing about you."]]],
			["'Biscuit'", 0, [
				["s", "bright", "Biscuit! Nobody would ever guess it. Tactically flawless. You're brilliant and I'm keeping you."]]]]],
		["s", "neutral", "And the promise. Every night we're both aboard, I knock twice, I ask, you answer. Even if I'm cross. Even if I'm tired. Especially then. That's my word. I don't give it out much."],
		["n", "She steps back out, knocks twice on your open door, very softly, and asks. You answer. She takes her boots off at the threshold, and stays."],
	],
]

## The "very special" talk before nights 4 to 10 (with ASKS, ten in all). The arc ends in "the question".
const ASKS_MORE := [
	[
		["n", "Her cabin. Matilda sets out two mugs with the handles pointing the same way. She does it every night now and has never once noticed."],
		["s", "bright", "Status report. You steal the blanket at two. You hum when you brush your teeth. And you say 'right then' before you do anything at all."],
		["y", "I do not say 'right then'."],
		["c", [
			["'Right then.' Say it on purpose", 0, [
				["s", "bright", "Ha! Logged. That's eleven today. I keep a tally on the wall, next to the nine skips. It's catching up."]]],
			["List her habits back at her", 0, [
				["n", "Under-the-bunk check, twice. Boots lined up toe to toe. Tea drunk facing the door, and then, lately, facing you."],
				["s", "flustered", "That last one's not a habit. That's a development. ...You've been taking notes. Stop it. Don't stop it."]]]]],
		["s", "dozing", "Right then. Stay. ...Oh no. It's catching. You've infected me. Get under the blanket, it's cold, and it's yours till two."],
	],
	[
		["n", "The Galley, after hours. Matilda has called Laura to 'a short formal meeting' and sits very straight, facing the door, holding your hand under the table like contraband."],
		["s", "neutral", "Laura. This is {name}. You've met. This is different. This is an official introduction. As my... I had a word. I've lost the word."],
		["n", "Laura looks at your joined hands, raises one eyebrow, and quietly pays back every coin she owes. All of it. Then she leaves without a word."],
		["c", [
			["Supply the word: 'Partner'", 0, [
				["s", "flustered", "Partner. Yes. That one. I had it. I was getting to it. ...Say it again later. When it's just us."]]],
			["Ask what the money means", 0, [
				["s", "bright", "It means 'I approve, and I'll cry about it later, alone.' That's Laura for a hug. She's never paid me back before. Ever."]]]]],
		["s", "dozing", "That's my whole world met. Laura, the pigeon, and now you, on file. Walk me back. And stay. Introductions are exhausting."],
	],
	[
		["n", "The Dock, late. You've brought Matilda to the crate by the loading doors where you sit when your head gets too loud. You've never brought anyone here."],
		["s", "neutral", "So this is yours. Open doors, the planet right there, one crate. ...You picked a seat with a view of the way out. You never told me you did that."],
		["y", "I think I learned it from you."],
		["c", [
			["Open the crate and show her what's inside", 0, [
				["n", "A chipped mug, a paperback with no cover, and every note she's ever slipped under your door, flattened, in order."],
				["s", "flustered", "You kept them. In order. That's my filing system. You stole my filing system. ...Move over. I'm sitting with you."]]],
			["Tell her what you think about out here", 0, [
				["s", "bright", "Me? Mostly me? ...That's the correct answer. I'm going to sit on this crate sometimes. With permission. Probably."]]]]],
		["s", "dozing", "Thank you for showing me your quiet spot. Now come and be quiet in mine. All night. That's an order. A soft one."],
	],
	[
		["n", "Your cabin. Matilda's pack is by the door, fully packed for the first time in weeks, and she's sitting next to it like it's a dog that might bolt."],
		["s", "neutral", "I didn't pack it to go. I woke up from a nap and my hands just did it. Old drill. Packed means I can always leave."],
		["s", "flustered", "Here's the fear. Not that I'll run. That I'll forget how. That I'll get comfortable. Seven years I never unpacked anywhere. Comfortable. Funny-sounding word."],
		["c", [
			["Unpack it with her, one thing at a time", 0, [
				["n", "Rope, picks, socks, field manual. She finds each one a home somewhere in your cabin, and says nothing until the bag lies flat."],
				["s", "flustered", "That's my whole kit, spread across your room. Least tactical thing I've ever done. ...It feels good. Don't tell the rope."]]],
			["'Unpack. I'm not going anywhere either'", 0, [
				["s", "bright", "Either. So you're staying too. Mutual. That's a treaty, and I've never broken a treaty in my life. Come here."]]]]],
		["s", "dozing", "Fear logged. Filed. Much smaller now. Stay tonight. The pack can stay by the door. You stay by me."],
	],
	[
		["n", "Halcyon Shore, both moons up. Matilda has drawn a map in the wet sand with a stick and keeps glaring at the tide like it's an enemy patrol."],
		["s", "bright", "Briefing. Next shore leave, and the one after, and the one after that. I've planned about forty years. In pencil. Roughly."],
		["s", "neutral", "Here's the beach. Here's a small house, one door, facing the sea. A shed for my kit. And you. I drew you bigger than the house. Scale's off. On purpose."],
		["c", [
			["Add a pigeon on the roof", 0, [
				["s", "bright", "No. Absolutely not. ...Fine. It'll find us anyway. It can have a perch. Rent-free. Typical."]]],
			["Draw a second door. 'For guests. Not for leaving'", 0, [
				["s", "flustered", "A door that isn't an exit. That's a new concept. You'll have to explain it to me slowly. Possibly all night."]]]]],
		["s", "dozing", "The tide's got the house. Doesn't matter. I've memorised it. Take me back aboard and stay. I'll draw it again on your back with one finger until you're asleep."],
	],
	[
		["n", "Two knocks on your door, regulation spacing. Matilda comes in with something behind her back and stares at your forehead so she doesn't have to meet your eyes."],
		["s", "flustered", "I made you something. It's not good. Don't say it's good. If you say it's good I'll have to leave."],
		["n", "It's a lockpick, filed down from one of her own, with a tiny pigeon scratched into the handle. Half her kit, it turns out, is now very slightly yours."],
		["c", [
			["Ask her to teach you, right now", 0, [
				["n", "She stands behind you and guides your wrist against her locker, very patient, very close, breathing a little faster than lock work calls for."],
				["s", "flustered", "Gently. Listen for it. ...Click. Oh. You're a natural. That's terrible news for my locker and wonderful news for me."]]],
			["Give her something back: your scarf, for keeps", 0, [
				["s", "bright", "It smells like you. That's the whole point, isn't it. Sneaky. I'm wearing it to bed. Don't argue."]]]]],
		["s", "dozing", "Gift delivered. Mission complete. I'm off duty now, and I'm staying. Lift the blanket. Please. ...See? I can ask now."],
	],
	[
		["n", "The Bridge, the quiet watch. Matilda is sitting on the floor with her back to the console, facing the window, not the door. She's been waiting for you."],
		["s", "neutral", "Nine nights. I counted. Tonight makes ten. I count everything. Here's what I can't count: what we are. I've looked. The manual hasn't got a word for it."],
		["y", "What do you want it to be?"],
		["s", "flustered", "Not a posting. Not a mission. Something with no end date. ...That was me asking. That's what it sounds like when I ask for something. It's awful. Answer quickly."],
		["c", [
			["'Yours. No end date'", 0, [
				["s", "flustered", "No end date. ...Right. Confirmed. Logged. I need to sit down, and I'm already sitting down."]]],
			["Sit beside her, facing the window, and take her hand", 0, [
				["n", "She looks at your hand, then the stars, then you, and laughs, a small helpless sound."],
				["s", "bright", "That's an answer. That's the best answer. You didn't even use words. Show-off."]]]]],
		["s", "dozing", "Then come to bed, {name}. Ours. Tonight, and the night after, and the one after that. I've stopped counting. On purpose."],
	],
]

## Endings after the 10th night, by the need the player cared for most. "own" covers orders and kit.
const FOCUS_ENDINGS := {
	"rest": {"name": "Slow Mornings", "steps": [
		["n", "A month later, Halcyon Shore. It's ten in the morning and Matilda is still in bed, which has never happened before in recorded history."],
		["s", "dozing", "I slept nine hours. Nine. Like the skips. I didn't wake up once to check the door. I don't know who I am any more. I love it."],
		["n", "Her boots stand by the door, unlaced. Her pack lives in a cupboard. Her pen lives in your pocket now, and she has stopped asking for it back."],
		["s", "neutral", "You did this. Every time I said 'five minutes', you made it fifty. Every time I wrote a list on my hand, you took the pen. Sneaky. Thorough. Very effective."],
		["y", "Breakfast in bed?"],
		["s", "bright", "Breakfast in bed, then a nap, then the beach, then a nap on the beach. I've written a new roster. It's mostly naps. Wilhelm signed it twice."],
		["n", "She pulls the blanket over both your heads and settles against your chest, slow and heavy and completely unguarded."],
		["s", "dozing", "No watch tonight. No watch, maybe ever. Just slow mornings, and you, and the sea doing all the work. Wake me at lunch. Or don't."],
	]},
	"closeness": {"name": "Shoulder to Shoulder", "steps": [
		["n", "A month later. There's a new sign in the Galley, in Matilda's block capitals, taped to the chair next to yours: 'TAKEN. PERMANENTLY.'"],
		["s", "bright", "Mara tried to sit in it. I didn't say anything. I just looked at her. She apologised to the chair."],
		["n", "You go everywhere together now. The Bridge at night, the Dock at dusk, the beach every shore leave, her shoulder always against yours."],
		["s", "neutral", "Seven years I sat with my back to a wall. Now I sit with my back to you. Turns out you're the better wall. Warmer. Says nice things."],
		["y", "Where to tonight?"],
		["s", "flustered", "Anywhere. That's the joke. I don't need the exits now. I've got the one person I'd follow through any of them. ...That was soppy. Strike it. No. Keep it."],
		["n", "The Interstellar Pigeon lands on the table between you, looks at your joined hands, and leaves to find somewhere less romantic."],
		["s", "bright", "Shoulder to shoulder, {name}. Every date, every shore leave, every quiet watch. That's the whole plan. It's short. It's the best one I've ever made."],
	]},
	"intimacy": {"name": "Locked From Inside", "steps": [
		["n", "A month later. Matilda's cabin has been officially decommissioned. Her name is on your door now, under yours, scratched in neatly with a lockpick."],
		["s", "flustered", "Laura asked why I moved in. I said 'tactical consolidation'. She laughed for a full minute and told me I was blushing. I wasn't. It's a warm ship."],
		["n", "Mornings start late in your cabin. The lamp stays on low, the door stays locked from the inside, and nobody aboard is brave enough to knock before ten."],
		["s", "dozing", "I used to sleep in my boots. Now it's your shirt, or your arms, or just the blanket. I've stopped keeping a kit list for bed. You're the whole list."],
		["s", "neutral", "Seven years, the closest anyone got was a bunkmate snoring three feet away. Now I know the exact spot on your neck that makes you laugh. I check it nightly. For accuracy."],
		["y", "Any complaints?"],
		["s", "bright", "One. You're very distracting. I haven't finished a kit check before noon in weeks. The rope has filed a formal grievance."],
		["n", "She reaches past you, turns the lock one more click for luck, and pulls you back under the blanket."],
		["s", "flustered", "Door's locked. Lamp's low. Nobody's coming and nobody's leaving. Best posting I ever had. Come here, {name}. I'm not finished memorising you."],
		["s", "neutral", "I keep my guard up all day. Then the door shuts and I put it down at your feet, piece by piece, and you never once pick it up to look at it. You just pull me in. That's the whole secret. You just pull me in."],
	]},
	"own": {"name": "Two Signatures", "steps": [
		["n", "A month later. A new sign hangs on a door on deck two: 'STORES AND SECURITY. MATILDA AND {name}. KNOCK TWICE.'"],
		["s", "bright", "Nero made me quartermaster. I said yes on one condition: two signatures on everything. Mine and yours. Nero agreed before I'd finished the sentence."],
		["n", "The duty roster on the wall has two columns now. Hers is in neat capitals. Yours has doodles. Every evening she ticks both, and leaves the last box for you."],
		["s", "neutral", "I used to think ready meant alone. Pack by the door, everything I owned in one bag. Now half my kit's in your drawer, and I've never been more ready for anything."],
		["y", "What's on tomorrow's roster?"],
		["s", "flustered", "Inventory, with you. Lock repairs, with you. Lunch, with you, that one's mandatory. And your six-pin tumbler lesson, because you're getting good and I'm unbearably proud."],
		["n", "At the end of the shift you walk the stores together, ticking off the last shelves, her hip bumping yours at every corner."],
		["s", "bright", "Orders done. Kit in order. Partner in place. Every box ticked, {name}. Now we go home and I don't check a single thing. Except you. Twice."],
	]},
}

## Our Place: intimacy rises through trust. Bonus per evening activity, added in evening().
const INTIMACY_WAY := {"help": 8, "date": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending, and no coda.
const PLAIN_ENDING := {"name": "Nothing to Report", "steps": [
	["n", "A year later. Matilda writes the same line in the log every night: NOTHING TO REPORT. Block capitals. Underlined."],
	["s", "neutral", "Rest, adequate. Closeness, adequate. Kit, in order. You, present. Status: fine. The Empire never had fine. I'm keeping it."],
	["n", "On shore leave you skip stones. She gets seven, sometimes eight. Never nine again. Neither of you minds."],
	["s", "bright", "Same again next year, {name}. Same beach, same stones. That's an order. A small one."],
]}

## Played after the story ending, for the need you gave least. She handled it her own contrary way, and it worked.
const CONTRARY_CODAS := {
	"rest": {"name": "Sleep Watch", "steps": [
		["n", "Nobody ever made Matilda stand down. So she gave herself the order. In writing. Signed, countersigned, pinned to the wall with the knife."],
		["s", "neutral", "New watch on the roster. 'Sleep watch, 2200 to 0600. Posted: Matilda.' It's a duty. I don't skip duties. Problem solved."],
		["s", "bright", "First night I slept at attention. Second night I slept facing the door. Third night I slept through Mara singing. That's a decorated performance."],
		["n", "She logs every shift: hours slept, disturbances, and a tiny star for the good ones. By midwinter the stars have taken over the page."],
		["s", "flustered", "Laura says it's the best attendance record on the ship. I said I'm a professional. ...Don't wake me before my watch ends. That's insubordination."],
	]},
	"closeness": {"name": "Buddy System", "steps": [
		["n", "You were never one for sitting shoulder to shoulder. Matilda treated it as a tactical problem."],
		["s", "neutral", "New ship policy. Buddy system, all decks. Nobody walks the corridors alone after dark. I drafted it. Nero signed it without reading. I assign the pairs."],
		["s", "bright", "Mara's with Wilhelm. Laura's with Zephir. The Pigeon's with the Pigeon. You're with me. Every watch. It's policy. I wrote it so that I can't change it."],
		["n", "Your shoulder is against hers on every walk from the Galley to the Bridge. After a month the crew stops noticing. After two, so do you."],
		["s", "flustered", "Corridor's clear. Policy says we stand down together. ...Policy also says hold hands on the stairs. Section four. Look it up."],
	]},
	"own": {"name": "Unlaced", "steps": [
		["n", "Nobody ever checked Matilda's pack with her, or oiled her picks, or read the inventory out loud. So one morning she tried something new."],
		["n", "She walks into the Galley with her boots unlaced. On purpose. Both of them. The laces trail behind her like a dare."],
		["s", "bright", "Look at that. Not ready. Not ready at all. I could trip. Anything could happen. Mara's dropped her toast."],
		["s", "neutral", "Seven years I couldn't sleep with one buckle loose. Turns out nobody attacks you over a shoelace. I've tested it. Extensively."],
		["n", "The roster on her wall stays half-ticked most weeks now. The rope's system has a gap in it. She walks past it whistling."],
		["s", "flustered", "I'll lace them when we're actually going somewhere. ...You can do the left one, if you like. That's not an order. It's an invitation. I'm new at those."],
	]},
	"intimacy": {"name": "Authorised Entry", "steps": [
		["n", "You were always the one who said goodnight at her door. Matilda reviewed the situation and identified the obstacle: your lock."],
		["n", "One night there's a knock, then a click, and the door swings open from the outside in four seconds flat. She's leaning in the doorway with a pick between her teeth and a pillow under her arm."],
		["s", "flustered", "I did knock. Knocking first is good manners. Picking it after is good reconnaissance. Say the word and I'll lock it again from out here."],
		["y", "Come in. Lock it from in here."],
		["s", "bright", "Your lock's a disgrace, by the way. Five pins. I've seen better on a biscuit tin. I'll fix it in the morning. From this side."],
		["n", "She does not fix it in the morning. Whatever happened in between is classified, and she never once files the report."],
	]},
}
