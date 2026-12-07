extends RefCounted

const DATES := [
	{"title": "A very small gesture", "steps": [
		["n", "The Dock, after hours. Wilhelm is standing beside a crate with his hands behind his back, which is how he stands when he's hiding something the size of a table."],
		["s", "flustered", "Before you say anything: no table. I checked. I checked twice. Martin checked once, to be sure."],
		["n", "He brings his hands round. Cupped in one enormous palm is a flower, the size of a coin, folded out of brass offcuts from Valve {name}."],
		["s", "neutral", "It's small. On purpose. I made it with the little pliers. I had to borrow Zephir's glasses for the petals."],
		["c", [
			["Pin it to your collar, right now", 2, [
				["n", "He watches you fasten it like he's watching a ship dock with no one at the helm."],
				["s", "flustered", "It's on you. It's on you and you're wearing it. I'm going to need to sit on this crate."]]],
			["It's tiny. I love it", 1, [
				["s", "bright", "Tiny! Yes! Tiny was the plan! Write it down. Somebody write down that the plan worked."]]],
			["Did you make one for the Pigeon too?", 0, [
				["s", "neutral", "I tried. It ate the first one. Then it looked at me like I'd done something wrong."]]]]],
		["s", "neutral", "Twenty years I said everything with big things. Carrying people across rivers. Furniture. I wanted to see if I could say something small and you'd still hear it."],
		["n", "The cargo lights hum. Somebody's barley has gone cold on the next crate. He hasn't stopped looking at the flower."],
		["s", "flustered", "I'd like to kiss you. I've been working up to saying that since the valve. I'm too tall to do it by surprise. I'd have to start leaning about a minute early."],
		["c", [
			["Step up onto the crate. 'Now you don't have to lean'", 2, [
				["n", "Eye to eye, for once. He kisses you like the brass flower might bruise. Then once more, less carefully, and laughs against your mouth."],
				["s", "flustered", "...That was better than the valve. Don't tell the valve."]]],
			["Pull him down by the collar", 1, [
				["n", "He folds down like a very obliging drawbridge. The kiss is soft and short and he makes a small surprised noise at the end of it."],
				["s", "flustered", "Oh. You're stronger than you look. I like that. I like that a lot. I'm saying 'a lot' a lot."]]],
			["Offer him a very formal handshake", 0, [
				["n", "He shakes your hand with enormous gentleness, like it's a treaty. He doesn't quite hide the disappointment."],
				["s", "neutral", "A good handshake. Firm. I'll... keep leaning, in general. For later."]]]]],
		["s", "neutral", "I'm keeping the pliers on my belt now. Next to the wrench. One for big jobs, one for you."],
		["s", "bright", "Same time next week? I'll make something even smaller. A screw. A very romantic screw. ...I'll workshop the wording."]]},
	{"title": "Eleven cups", "steps": [
		["n", "The Galley, late. One lamp on. On the table are eleven cups of chamomile, in a neat row, all going cold."],
		["s", "flustered", "Hello. Sorry. I was waiting for you and my hands needed a job. Laura came in and logged it as 'Wilhelm: very sad?' I'm not sad. I'm the other thing."],
		["c", [
			["Take the first cup and drink it, slowly", 2, [
				["s", "flustered", "You drank it. Of course you drank it. Ten left. I'll drink them later. In your honour."]]],
			["Which other thing?", 1, [
				["s", "neutral", "The nervous one. With the nice feeling at the bottom. I'm getting to it. Give me a cup's worth."]]],
			["That's a lot of tea, Wilhelm", 0, [
				["s", "neutral", "It's chamomile. Tea is a different thing. ...I know. It's a lot. That's sort of what I wanted to talk about."]]]]],
		["n", "He sits. The chair complains. He apologises to the chair, quietly, out of habit."],
		["s", "neutral", "I want more than Thursdays. I want to know what you look like at breakfast. I want to fix your door and not have a reason to."],
		["s", "flustered", "And I'm scared of being too much. I'm big. My gestures are big. My feelings are, it turns out, also big. I brought a table to a picnic. Imagine what I'd bring to a heart."],
		["n", "He laughs, but his hands have closed around the nearest cup, very carefully, the way he holds everything."],
		["c", [
			["Take his hands off the cup and hold them instead", 2, [
				["n", "His hands are warm from the chamomile. You can feel him decide not to let go."],
				["s", "flustered", "...Oh. That's the answer, isn't it. You're giving me the answer with your hands. That's my trick."]]],
			["I like your big feelings. Bring the table", 2, [
				["s", "bright", "Don't say that! I'll do it! I know a man in the Hall who has a wardrobe!"],
				["s", "flustered", "...Thank you. Really. Nobody's ever told me to bring the table."]]],
			["Maybe we keep it to Thursdays for now", 0, [
				["s", "neutral", "Thursdays are good. Thursdays are very good. I'll keep making them good. I just wanted you to know where I'm standing."]]]]],
		["s", "neutral", "Next time I won't make eleven. I'll make two. I'll knock on your door with them, and you can tell me what the two mean."],
		["s", "bright", "Now help me drink these. Captain Nero says we're not allowed to waste rations. I'm fairly sure he meant food. I'm choosing to include chamomile."]]},
]

const EPILOGUE := {"title": "Two hooks", "steps": [
	["n", "The Dock, a slow evening some weeks later. Wilhelm is fixing the galley door, which he has carried down here, because it was 'easier to work on lying down'."],
	["n", "On the wall by his workbench there is a new hook beside his own, at a height you can actually reach. Your coat is on it. So, somehow, is the Interstellar Pigeon."],
	["s", "bright", "There you are. I put up a second hook. It's a small gesture. I've got very good at small gestures. Don't look at the door."],
	["s", "flustered", "The Pigeon has claimed the hook. I tried to move it. It looked at me like I owed it money. I've decided we share the hook with the Pigeon now. That's family."],
	["c", [
		["Kiss him hello over the door", 2, [
			["n", "He has to lean across the whole galley door to reach you. He does not hesitate even slightly anymore."],
			["s", "flustered", "Hello. Yes. That's how I'd like to be greeted for the rest of my life. Write it down."]]],
		["Hand him the wrench like a nurse in surgery", 1, [
			["s", "bright", "Wrench. Thank you. Pliers. Thank you. Kiss. ...Worth a try. Thank you."]]],
		["Ask why the door is on the Dock", 0, [
			["s", "neutral", "Charlotte asked the same thing. She asked with a candle in her hand. I moved quickly."]]]]],
	["s", "neutral", "Matilda says we're 'disgusting'. She said it smiling, so I've decided it's a blessing. Aria wants to throw us a party. I said no tables. She said that's the joke."],
	["n", "He finishes the hinge, sets the wrench down without a sound, and lifts you onto the workbench so you're eye to eye. The Pigeon makes a disapproving coo."],
	["s", "flustered", "Sorry. I didn't ask. That was my enthusiasm, not my temper. Do you want down?"],
	["c", [
		["Stay right where you are and pull him closer", 2, [
			["s", "flustered", "Right. Closer. I can do closer. I was built for closer, I just never had the paperwork."]]],
		["Only if you carry me back to the galley after", 2, [
			["s", "bright", "Deal. I'll carry you and the door. Two trips. One trip if you hold the hinges."]]],
		["Down, please. The Pigeon's watching", 0, [
			["s", "neutral", "It's always watching. It's been watching since the first valve. I think it's rooting for us. Quietly. Smugly."]]]]],
	["s", "bright", "Come on. Kettle's on. I'm making two. I'm always making two now."]]}

const NOTES_NEW := [
	"The flower was the smallest thing I've ever made. You stood on a crate for me. That was the biggest. I'm still thinking about the crate. — W.",
	"I washed eleven cups and put nine away. Two stay out now. They're waiting for something. So am I. — W.",
	"Fixed the door. Carried it back. Carried you back. The Pigeon took your hook again. Come and evict it. Bring your face. — W.",
]

## Tone of every 1-2 heart choice on the route, dates and epilogue (label -> tender/bold/playful).
const TONES := {
	"The table's perfect. Leave it": "tender",
	"Can you carry me back like that too?": "bold",
	"Wrap your hands around his on the cup": "tender",
	"You're gentle with the cup": "tender",
	"'Are we still talking about the valve?'": "playful",
	"Lean back against him, just a little": "bold",
	"Turn it yourself, show off a bit": "playful",
	"You fixed my week, if that counts": "tender",
	"Then fix the galley door next": "playful",
	"Stand on his boots. Let him lead": "playful",
	"I'll lead, then": "bold",
	"Put his hand on your waist. 'This is fine'": "bold",
	"You've never been too much for me": "tender",
	"Pin it to your collar, right now": "tender",
	"It's tiny. I love it": "playful",
	"Step up onto the crate. 'Now you don't have to lean'": "bold",
	"Pull him down by the collar": "bold",
	"Take the first cup and drink it, slowly": "tender",
	"Which other thing?": "playful",
	"Take his hands off the cup and hold them instead": "tender",
	"I like your big feelings. Bring the table": "playful",
	"Kiss him hello over the door": "bold",
	"Hand him the wrench like a nurse in surgery": "playful",
	"Stay right where you are and pull him closer": "bold",
	"Only if you carry me back to the galley after": "playful",
}

## The last evening when the hearts aren't there: good friends, no kiss.
const FRIENDS := {"title": "Shore leave", "steps": [
	["n", "The last evening of shore leave. Wilhelm knocks on your door with two cups of chamomile, a folded blanket under one arm and, after a visible struggle, no table."],
	["s", "bright", "Shore leave! I slept nine hours. I didn't fix anything for a whole day. Zephir found me staring at a hinge and took my wrench away."],
	["s", "neutral", "I wanted to say thank you. For the valve. The dance. All the evenings. It's been a good week. A good run of weeks."],
	["n", "You sit on the step outside the cargo doors. The cups are warm. He holds his like it might hatch."],
	["s", "flustered", "I think... we're good friends. Very good friends. I mean the big version of the word, not the small one. I'm not good at small. You know that."],
	["c", [
		["The best friends. Table-sized friends", 1, [
			["s", "bright", "Table-sized! Yes. Exactly that size. With a tablecloth. Not on fire."]]],
		["I'd have liked a bit more, honestly", 1, [
			["s", "neutral", "I know. I wondered too. I think we'd make a good pair of friends who wondered. That's not nothing. That's quite a lot, actually."]]],
		["Friends. Good", 0, [
			["s", "neutral", "Good. Short and clear. You'd make a good mercenary. Don't, though. The hours are terrible."]]]]],
	["s", "neutral", "Something I noticed. You never once flinched when I picked something up. Crates. Valves. Tables. Twenty years, people flinched. You just handed me the next thing."],
	["s", "flustered", "That made me feel like a man who carries things, not a man who breaks them. I'm keeping that. I'll hang it up next to my coat."],
	["n", "He clinks his cup against yours, very gently, the way he does everything."],
	["s", "bright", "Same time next shore leave? Chamomile's on me. You bring the stories. I'll bring a small table. A friendly table."],
	["n", "Something lands on the blanket between you with a thump. The Interstellar Pigeon has arrived, and it is looking pointedly at your two cups."],
	["s", "flustered", "No. These are for friends. ...It's looking at me like I forgot its birthday. Fine. Three cups. Three friends. One of them bites."]]}

## Morning-after codas, played after the finale's "after" steps when you chose Stay.
const CODAS := {
	"tender": {"name": "Two Cups, Always", "steps": [
		["n", "He doesn't get up to make it. Not yet. He tucks the blanket over your shoulder instead, slowly, like he's folding a letter he means to keep."],
		["s", "neutral", "Can I tell you something? Every time you chose the gentle thing, I noticed. Every cup. Every hand. I kept count. I have a list. It's a long list now."],
		["n", "His thumb draws small circles on the back of your hand. He's got very good at small."],
		["y", "Then keep adding to it."],
		["s", "flustered", "I will. Every morning. Two cups. I'll knock, you'll open, and I won't need a reason. That's the promise. It's not a big gesture. It's a very long small one."],
		["s", "bright", "Next shore leave I want to take you somewhere with a river. I'll carry you across it whether it needs carrying or not."],
		["n", "You drift off again before the chamomile happens. When you wake the second time, two cups are steaming on the shelf, and he's perched on the very edge of the bed so as not to tip you, holding your hand like it's the only thing on the ship worth fixing."]]},
	"bold": {"name": "Kettle Never Boiled", "steps": [
		["n", "He starts to sit up. You catch his wrist. He stops at once, the way he always does, then looks down at your hand and goes slowly, magnificently red."],
		["s", "flustered", "Oh. The chamomile can wait. Chamomile is very patient. It's chamomile."],
		["y", "Your arm's awake now. Let's see about the rest of you."],
		["s", "flustered", "You can't just— you've been saying things like that for weeks. Crates. Collars. Boots. I'm not made of brass, {name}."],
		["n", "The kettle never gets switched on. Some time around mid-morning, Captain Nero's voice crackles over the intercom asking whether anyone has seen Wilhelm. You reach over and turn it off."],
		["s", "bright", "...Was that too much? It wasn't too much. I've decided. Next shore leave I'm booking two whole days. A room with a door that locks and a kettle we won't use."],
		["n", "When the two of you finally reach the galley, Laura looks up from her log, looks at you both, and writes something down very quickly."]]},
	"playful": {"name": "The Pigeon Knows", "steps": [
		["n", "He gets up to make the chamomile and walks straight into your door frame. Gently. He apologises to it."],
		["s", "bright", "Good morning, door frame. Good morning, {name}. Good morning, arm. The arm is coming back. It's furious. It's full of bees."],
		["y", "Is the arm seventy percent valve?"],
		["s", "flustered", "Don't. Don't bring the valve into this. Valve {name} is a respectable valve. It has a reputation."],
		["n", "He comes back with two cups and finds the Interstellar Pigeon sitting at the foot of the bed, staring at the pair of you with deep and total judgement."],
		["s", "neutral", "It knows. Look at it. It knows everything. ...I'll make it a tiny brass flower. Hush money."],
		["s", "bright", "Next shore leave: a picnic. A proper one. You stand on my boots, I dance, and the table comes. The table has earned it. The table started all this."]]},
}

## Ending names: goodnight kiss at the door, and the friends finale.
const NOT_YET := "Cups and All"
const FRIENDS_NAME := "Table-Sized Friends"

## Our Place: what he needs, the care evenings, and nights together.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "A night when nobody needs anything lifted and he sleeps past the kettle."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "Someone near enough that he doesn't have to lean a minute early."},
	{"key": "hands", "label": "Useful hands", "shared": false, "blurb": "A hinge, a valve, a crate: something on the ship his hands can make better."},
	{"key": "gentle", "label": "Gentleness", "shared": false, "blurb": "Proof that his big hands can hold something small and nothing breaks."},
]

const CARE := {
	"help": {"title": "The squeaky hinge list", "steps": [
		["n", "The Dock, evening. Wilhelm has a list chalked on a crate lid: the galley hinge, Laura's chair, a drawer on the Bridge that sticks, and, underlined twice, 'Zephir's glasses (tiny screw)'."],
		["s", "bright", "You came! Good. I have a list. It's a romantic list. Every item on it is something that squeaks."],
		["n", "He hands you the little pliers like they're a ring. Then he hands you a torch, because you'll need both."],
		["c", [
			["Hold the torch while he does the tiny screw", 1, [
				["n", "He bends over Zephir's glasses with the pliers, breathing very carefully. The screw goes in. He doesn't crush anything. He looks up at you like a man who has defused a bomb."],
				["s", "flustered", "Did you see that? Tiny. Perfect. Nothing bent. You were holding the light, so it counts as both of us."]]],
			["Do the tiny screw yourself while he holds the torch", 1, [
				["s", "neutral", "Go on. Slowly. Lefty loosey— no, you've got it. Look at you. Look at your hands."],
				["s", "flustered", "Sorry. I'm staring at your hands. Professionally. Mostly professionally."]]],
			["Kiss his knuckles before he starts. For luck", 1, [
				["s", "flustered", "That's— that's not how luck works. ...Do the other hand. In case it is."]]]]],
		["n", "Between you, the list gets shorter. Laura's chair stops complaining. The Bridge drawer slides like butter. The galley hinge gets oiled and, at his insistence, thanked."],
		["s", "neutral", "Twenty years, I fixed things alone. Nobody passes you the wrench when you're a mercenary. They just stand back."],
		["s", "bright", "You don't stand back. You stand right here. Elbow in my ribs. It's the best place on the ship for an elbow."],
		["n", "He wipes his hands, crosses the last item off the crate lid and, after a pause, chalks underneath it: 'kiss {name}'."],
		["s", "flustered", "It was on the list the whole time. I just wrote it in very small letters. Very small gesture."]]},
	"rest": {"title": "Sit, Wilhelm", "steps": [
		["n", "The Galley, late. Wilhelm is at the counter with three cups out and the kettle going, and he hasn't sat down since breakfast. You can tell by the way he's leaning on the counter like it's holding him up."],
		["s", "neutral", "Hello. Sit, sit. I'll make chamomile. Then I promised Charlotte I'd look at the oven. And the Pigeon's perch is wobbly. And—"],
		["c", [
			["Take the kettle off him and point at the chair", 1, [
				["s", "flustered", "That's my kettle. That's my job. You're... very firm about this. Alright. Alright, I'm sitting."],
				["n", "The chair complains. He doesn't apologise to it this time. He's too busy watching you make him tea, like it's a magic trick."]]],
			["Pull him down onto the bench beside you", 1, [
				["n", "He goes down like a felled tree, very carefully, so as not to land on you. Then he just stays there, shoulder against yours."],
				["s", "dozing", "Oh. Sitting. I'd forgotten about sitting. It's very good. Somebody should tell people."]]],
			["Tell him the oven can wait. You've already told Charlotte", 1, [
				["s", "neutral", "You told Charlotte? And she said yes? Without a candle? ...You're braver than me."]]]]],
		["n", "You put a cup in his hands. For once he doesn't have to hold it carefully. He just holds it."],
		["s", "dozing", "It's strange having it made for me. It tastes different. Better. Don't tell my kettle."],
		["n", "Halfway through the cup his eyes close. His head tips, slowly, until it's resting on top of yours, which is a long way down for him."],
		["s", "dozing", "Not asleep. Resting my eyes. On your head. It's a good head."],
		["n", "You slide the cup out of his hand, put the blanket from the bench over his knees, and leave him a note under the kettle: 'Oven tomorrow. Me tomorrow too.' The Pigeon settles on his shoulder to guard him."],
		["s", "dozing", "...{name}? Two cups tomorrow. You make one. I'll make the other. That's fair..."]]},
}

const ASK_NIGHT := [
	["n", "The kettle clicks off. Neither of you moves to pour it. Wilhelm is looking at the door to his cabin, then at you, then very hard at the kettle."],
	["s", "flustered", "I could make two cups. Or... I could make them in the morning. For both of us. In there. I mean— stay? If you'd like. I've practised saying it. It was better with the broom."],
	["c", [
		["Take his hand and walk him to the door yourself", 2, [
			["s", "flustered", "Right. Yes. You're leading. I'm being led. I'm a very large thing being led and I'm extremely happy about it."]]],
		["Tell him to carry you. It's only fair", 2, [
			["n", "He lifts you like you're the brass flower, and ducks under the door frame without being asked. He's learned."],
			["s", "bright", "Mind your head. Mind my heart. It's doing something loud."]]]]],
	["n", "He switches off the galley lamp with one careful finger, and the two cups stay on the counter, waiting for morning."],
]

const NIGHTS := [
	[
		["n", "Morning. Wilhelm is awake but hasn't moved, because your head is on his arm and he would rather lose the arm."],
		["s", "dozing", "Morning. Don't get up. The arm's gone. It's fine. It had a good life. It was a good arm."],
		["y", "I can move."],
		["s", "flustered", "No. Stay. I'll learn to make chamomile with one hand. I'm very adaptable. Twenty years in the field."],
	],
	[
		["n", "You wake to the smell of chamomile and a strange metallic tapping. Wilhelm is sitting on the floor by the bed, so as not to wake you, fixing the drawer of your bedside table with the little pliers."],
		["s", "neutral", "It stuck last night. When you were looking for— it stuck. I couldn't leave it. You know I couldn't leave it."],
		["s", "flustered", "It's fixed now. Silent. Nobody on this ship will ever hear that drawer again. ...Your cup's on the shelf. It's still hot. I timed it."],
	],
	[
		["n", "Morning. Somewhere in the night the blanket has migrated entirely to your side, and Wilhelm has slept the whole time half out of the bed rather than take it back."],
		["s", "bright", "Good morning! I'm cold on one side and very happy on the other. It's a good ratio."],
		["n", "There's a soft coo from the foot of the bed. The Interstellar Pigeon is there again. Nobody knows how it got in. The door was locked. He checked twice."],
		["s", "neutral", "I've stopped asking. It's family now. Family doesn't knock. ...Budge up a bit? Just my shoulder. I'll stay small. I'm good at small now."],
	],
]

const NOT_TONIGHT := {
	"rest": "He's swaying on his feet and still trying to offer you a cup. \"Tonight I'd fall asleep mid-sentence. Mid-good-sentence. Let me sleep first, and then I'll be all yours.\"",
	"closeness": "\"I'd like to. I really would. But we've hardly sat together this week, and I don't want to skip to the end. I want the middle bits. The leaning. Give me the middle bits first.\"",
	"hands": "He keeps glancing at the door, at the hinge, at his own hands. \"There's a valve groaning somewhere and I can hear it. I'd be listening to it all night. Let me fix something first. Then I'll fix my whole attention on you.\"",
	"gentle": "He flexes his hands and looks at them like they belong to someone else. \"Rough day. Crates and shouting. I don't trust my hands to be soft tonight. Tomorrow. I'll bring them back gentle.\"",
	"hearts": "He goes very red and very kind. \"I'd like to know you better first. All of you. Your breakfast face. Your bad days. I'm a slow builder, {name}. I build things to last.\"",
}
