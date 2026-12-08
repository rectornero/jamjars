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
	[
		["n", "Morning, or nearly. The porthole is still grey. Wilhelm is awake and has been for a while, lying very still, tracing slow circles on your back with one fingertip, the way he'd test a seam for a hairline crack."],
		["s", "dozing", "Don't wake up yet. I'm memorising. There's a freckle here I never knew about. Twenty years I've looked at maps, and nobody ever told me about this one."],
		["y", "Was last night all right?"],
		["s", "flustered", "All right? {name}. I've been trying to find a word for it since two. My hands were shaking. Did you notice? Big hands like these and they were shaking. ...You held them still. Nobody's ever held them still."],
		["n", "He pulls the blanket up over both your shoulders and doesn't let go of the edge."],
	],
	[
		["n", "You wake to the hum of the night engines and his heartbeat under your ear, slow and enormous, like a drum somebody plays to calm horses."],
		["s", "neutral", "You fell asleep mid-sentence. You were telling me something important. About a boat? I think there was a goat on the boat. I didn't want to wake you to find out."],
		["s", "flustered", "I'm glad you stay. I'm glad you're the kind of person who stays. I lay here last night after, and I thought, this is it, this is what the armour was for. So that one day I could take it off here."],
		["n", "He kisses the top of your head, carefully, like he's signing something."],
	],
]

const NOT_TONIGHT := {
	"rest": "He's swaying on his feet and still trying to offer you a cup. \"Tonight I'd fall asleep mid-sentence. Mid-good-sentence. Let me sleep first, and then I'll be all yours.\"",
	"closeness": "\"I'd like to. I really would. But we've hardly sat together this week, and I don't want to skip to the end. I want the middle bits. The leaning. Give me the middle bits first.\"",
	"hands": "He keeps glancing at the door, at the hinge, at his own hands. \"There's a valve groaning somewhere and I can hear it. I'd be listening to it all night. Let me fix something first. Then I'll fix my whole attention on you.\"",
	"gentle": "He flexes his hands and looks at them like they belong to someone else. \"Rough day. Crates and shouting. I don't trust my hands to be soft tonight. Tomorrow. I'll bring them back gentle.\"",
	"hearts": "He goes very red and very kind. \"I'd like to know you better first. All of you. Your breakfast face. Your bad days. I'm a slow builder, {name}. I build things to last.\"",
}

const ASKS := [
	[
		["n", "The galley lamp is the only light. Wilhelm has made two cups and hasn't touched his. He keeps turning the handle so it points at you."],
		["s", "flustered", "Can I tell you something first? Before anything. I've been carrying it round all day like a crate with no label."],
		["s", "neutral", "Twenty years I slept with my boots on. Back to the wall, one eye open. I never once wanted to take my boots off for anyone. I want to. With you. That's the whole confession. It terrifies me."],
		["c", [
			["What are you afraid of?", 0, [
				["s", "flustered", "That I'll hold you too hard in my sleep. That I snore like a siege engine. That you'll see me with nothing to fix and find out I'm just... big. And soft. And yours."]]],
			["Take his hand. 'Me too'", 0, [
				["n", "His hand closes around yours like he's checking you're real."],
				["s", "flustered", "You too? You're nervous too? Oh, thank goodness. Then we're nervous together. That's half as much each."]]],
			["Kneel and start unlacing his boots", 0, [
				["n", "He goes very still, then laughs, a low helpless sound, and lets you."],
				["s", "flustered", "The left one sticks. It's always stuck. Nobody's ever... right. Yes. Thank you."]]]]],
		["s", "neutral", "There. I said it out loud and the ship's still in one piece. ...Stay with me tonight? Not for anything big. For the boots. For waking up and you're still there."],
		["y", "I'm staying."],
		["n", "He turns the lamp down with great care, as if it might startle, and at last leaves his boots by the door. Both of them."],
	],
	[
		["n", "The Dock, late. Wilhelm sits on an upturned crate, turning something over in his hands: a small, threadbare felt dragon with one button eye."],
		["s", "flustered", "Don't laugh. ...You can laugh a little. I've never shown this to anyone. Not Martin. Not the Pigeon. The Pigeon would eat it."],
		["s", "neutral", "My first contract, I was nineteen. Guarding a travelling puppet show across the hill country, all summer. Their dragon quit in the second week. So I did the dragon. Every night. Two shows on market days."],
		["s", "bright", "I was very good. The old woman who ran it paid me in chamomile lessons. She said big hands should learn small jobs. I never told a soul. Mercenaries don't do voices."],
		["c", [
			["Do the dragon voice. Please", 0, [
				["n", "He clears his throat, lifts the felt dragon, and produces a rumble so deep and theatrical that the crates seem to listen."],
				["s", "flustered", "'WHO DARES WAKE ME FROM MY NAP.' ...That was the first line. It was a very sleepy dragon. I related to it."]]],
			["So that's where the chamomile comes from", 0, [
				["s", "neutral", "Every cup. I make it how she did, lid on so the good part stays in. I think of her every time I make yours."]]],
			["Your secret's safe with me", 0, [
				["s", "bright", "I know. That's why it's you. Keep it somewhere nice. A drawer. A drawer I fixed."]]]]],
		["s", "flustered", "I wanted someone to have it. I wanted it to be you. ...Will you stay tonight? I'd like to fall asleep knowing somebody knows."],
		["n", "You say yes. He tucks the dragon into his breast pocket, button eye peeking out, and takes your hand. The cargo lights dim to their night setting as you walk back together."],
	],
	[
		["n", "Wilhelm's cabin door is open a crack. Inside, he's setting two cups on the shelf by the bed, moving them a finger's width, then moving them back."],
		["s", "neutral", "In the field we left before dawn. No goodbyes. You woke up and someone's bedroll was just gone. I hated it for twenty years and never said so."],
		["s", "flustered", "So here's a promise. I will never be gone when you wake without a cup there to say where I went. Hot. Every time. And I'd like a thing that's only ours. Every night, before we sleep."],
		["c", [
			["One small good thing each, before the lamp goes out", 0, [
				["s", "bright", "Yes! One small good thing. I'll go first. ...You came. That's tonight's. That's going to be hard to beat."]]],
			["Two taps on the door frame. One for each of us", 0, [
				["n", "He reaches up and taps the frame twice, very softly, like knocking on something asleep."],
				["s", "flustered", "Two taps. One for you, one for me. The Pigeon can make its own arrangements."]]],
			["Hold my hand until one of us falls asleep", 0, [
				["s", "flustered", "That'll be me. It's always going to be me. I'll hold on in my sleep. Gently. I've been practising gently."]]]]],
		["s", "neutral", "There. A promise and a thing. Nobody else gets them. Not the ship's log. Laura would log it, so we won't tell Laura."],
		["s", "flustered", "Stay, {name}? Tonight, and the nights after, if you like. Your cup's already out."],
		["y", "Tonight, and the nights after."],
		["n", "He closes the door behind you both, so gently the latch doesn't even click."],
	],
]

## Night-together talks for opportunities 4-10 (after ASKS 1-3). #10 is the question.
const ASKS_MORE := [
	[
		["n", "Wilhelm's cabin. On the inside of the door, in chalk, there's a column of tiny tally marks, and beside it, in very small letters: 'small good things'. It's nearly reached the hinge."],
		["s", "bright", "I've been keeping count. Don't read the bottom ones. ...Fine. 'Laughed at the valve joke again.' 'Stole the blanket, apologised to it.' You're catching my habits. I'm very proud."],
		["s", "flustered", "And I've caught yours. I hum when the kettle boils now. Zephir asked if the kettle had a fault. It was me. He still isn't sure it counts as music."],
		["c", [
			["Add tonight's mark yourself", 0, [
				["n", "He hands you the chalk like it's a medal. Your mark comes out crooked. He looks at it as if it's the finest line anyone has ever drawn."],
				["s", "flustered", "Crooked. Perfect. That's my favourite one now. Don't tell the others."]]],
			["Hum the kettle song at him", 0, [
				["s", "bright", "That's not how it goes! It goes— no, that is how it goes. Oh no. We have a song. We have a kettle song."]]]]],
		["y", "Tonight's small good thing: I'm staying."],
		["n", "He taps the door frame twice, one for each of you, and the lamp goes out on a door full of small good things."],
	],
	[
		["n", "The Bridge, after hours. Wilhelm has borrowed the comm screen. On it, a tiny old woman in a shawl squints at you over a teapot the size of a bucket."],
		["s", "flustered", "{name}, this is Bettina. Puppet show. Chamomile. She heard about the second cup and said if I didn't introduce you, she'd come and see for herself. She would. She has a boat."],
		["c", [
			["'He talks about you all the time'", 0, [
				["n", "Bettina sniffs, looks you over, and announces that you'll do. Then she tells you he cried at the dragon's death scene every night for a whole summer, and hangs up."],
				["s", "flustered", "It was a very moving death scene! The dragon forgave the knight! I wrote that bit!"]]],
			["Ask her for embarrassing stories", 0, [
				["n", "Bettina cackles. She has three ready. The best involves a goose, a moat and a nineteen-year-old Wilhelm in a felt dragon suit."],
				["s", "flustered", "The goose started it. I want that on record. ...She likes you. She only tells the goose one to people she likes."]]]]],
		["y", "Your turn next. You have to meet my people."],
		["s", "bright", "Yes. Please. All of them. Tell me their names tonight and I'll know them by morning. I'll bring chamomile when I meet them. And a small, very respectful table."],
		["n", "You walk back to his cabin together, naming them one by one, and he's still murmuring them under his breath when he falls asleep beside you, learning them by heart."],
	],
	[
		["n", "The Dock, late. Wilhelm stands by the cargo doors, very still, listening to the ship. Every so often his hand drifts to the wrench on his belt, and stops."],
		["s", "neutral", "Twenty years, something always went wrong. An alarm. An ambush. A bridge giving way. I got very good at waiting for it. Nothing's gone wrong in weeks, and I'm still waiting."],
		["s", "flustered", "That's the fear. Silly, isn't it? I'm scared because I'm happy. I don't know where to put happy. It doesn't go on a hook."],
		["c", [
			["Put his hand over your heart. 'Put it here'", 0, [
				["n", "His palm covers nearly all of you there. He holds very still, the way he holds the brass flower, as if it might bruise."],
				["s", "flustered", "There. Yes. That's a good place. It's warm and it's ticking. Like a very small, very good engine."]]],
			["'If something goes wrong, we'll fix it together'", 0, [
				["s", "bright", "Together. You pass the wrench, I hold the torch. Or the other way round. ...That's less scary. That's much less scary."]]]]],
		["y", "Stay with me tonight. If you wake at three waiting for an alarm, you'll find me instead."],
		["n", "He leaves the wrench on the crate, for once, and walks you back with both hands free. One of them is holding yours."],
	],
	[
		["n", "Wilhelm's cabin. The bed is covered in graph paper, and every sheet is the same little house, drawn over and over in carpenter's pencil with enormous care."],
		["s", "flustered", "Don't look yet! ...Alright, look. It's a plan. For after the voyage. A place. Our place, if you'd like one. It's only pencil. Pencil rubs out."],
		["s", "bright", "Door frames tall enough that I don't apologise to them. A shelf low enough for you to reach the cups. A workbench. A perch for the Pigeon, far from the bed. Two hooks. I measured your coat."],
		["c", [
			["Draw a window by the bed yourself", 0, [
				["n", "You take his pencil and draw a wobbly window. He studies it like an engineer, then adds a tiny moon outside it."],
				["s", "flustered", "A window. Of course. So we can watch the weather and not go out in it. You're better at houses than me."]]],
			["'Where does the table go?'", 0, [
				["s", "bright", "Ha! I knew you'd ask. There. Right in the middle. Every room leads to the table. The table started all this. It gets the best spot."]]]]],
		["y", "Don't rub out a single line. Now clear the bed. I'm staying."],
		["n", "He moves the plans to the shelf one careful sheet at a time, grinning the whole while, and the little house keeps watch over you both all night."],
	],
	[
		["n", "The Galley. Two cups, as always. Between them sits a lumpy parcel wrapped in clean cargo cloth and tied, unmistakably, with fuse wire."],
		["s", "flustered", "For you. Open it before I lose my nerve. I broke four needles. I've only ever given people big things. This is the first thing I've ever made just to be kept."],
		["n", "Inside is a small felt dragon, sewn with huge, careful stitches, its two button eyes not quite matching. A twin for the one in his pocket."],
		["c", [
			["Introduce it to his dragon", 0, [
				["n", "His own dragon is out of his breast pocket at once. The two of them touch noses on the galley table."],
				["s", "bright", "Look. They get on. I was worried. Mine's been on its own since the puppet show. It's very shy. It gets that from me."]]],
			["Ask what its first line is", 0, [
				["s", "flustered", "Its first line. Ahem. 'WHO DARES WAKE ME. Oh. It's you. Come in, I made tea.' ...It's a softer dragon than mine. It knows who it's for."]]]]],
		["y", "Stay tonight. They shouldn't have to sleep apart. Neither should we."],
		["n", "He sets the two dragons on the shelf by his bed and turns the lamp down. The last thing you see is two felt noses, touching, keeping watch."],
	],
	[
		["n", "The Galley, late. Wilhelm has his back to you, warming the pot and humming the kettle song."],
		["s", "neutral", "Lid on, so the good part stays in. Pass the honey? Thank you. I love you. Two spoons, not three, three's showing off—"],
		["s", "flustered", "...Oh. That came out. In the middle of honey. I had a plan! Shore leave, a river, a bridge. And I've said it next to a spoon."],
		["c", [
			["'Say it again. Without the honey'", 0, [
				["s", "flustered", "I love you. ...I love you. Oh, it gets easier, like a stuck bolt. I love you, {name}. That's three. Three's showing off. I don't care."]]],
			["'I love you too. Two spoons, not three'", 0, [
				["n", "He sets the honey down very carefully, then covers his face with both hands and laughs until his shoulders shake."],
				["s", "flustered", "You said it back. Next to a spoon. That's our story now. That's what we tell Bettina."]]]]],
		["y", "Stay tonight. Say it a few more times in the dark. For practice."],
		["n", "The chamomile is forgotten, going cold on the counter with exactly two spoons of honey in each."],
	],
	[
		["n", "The galley lamp. Two cups. The kettle clicks off and, for once, Wilhelm doesn't reach for it. He's turning the little pliers over in his hands, and they're not for anything."],
		["s", "neutral", "Ten nights. I counted. I count everything with you. Bettina asked me what you are to me, and I opened my mouth and nothing came out. I've always had a word for things."],
		["s", "flustered", "So I'm asking. What are we, {name}, after all this? 'Sweetheart' is too small. 'Partner' sounds like we rob caravans. Anything bigger and I'll need a bigger table."],
		["c", [
			["'Home. We're each other's home'", 0, [
				["s", "flustered", "Home. I've never had one without wheels or a tent flap. ...Yes. That's the word. I'm keeping it. I'm putting it on a hook."]]],
			["'Yours. And you're mine'", 0, [
				["n", "He sets the pliers down without a sound and cups your face in both hands, carefully, like the most important small job he's ever had."],
				["s", "flustered", "Yours. Mine. Two words that fit together like a hinge. I always knew there was a reason I liked hinges."]]]]],
		["y", "Whatever the word is, it means I'm staying."],
		["n", "He switches off the lamp with one careful finger and takes your hand. The two cups stay on the counter, side by side, the way they'll be every morning from now on."],
	],
]

## Endings after the 10th night, chosen by the need the player cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Nothing Left to Fix", "steps": [
		["n", "Some months on. A morning, probably; nobody has checked. The kettle clicked off a while ago, and Wilhelm, for once in his life, hasn't got up."],
		["s", "dozing", "Mm. Kettle. ...The kettle can wait. You taught me that. Everything can wait. Valve {name} is a grown valve. It can look after itself."],
		["n", "He sleeps properly now. Boots off, back to nobody's wall, one arm flung over you like a warm fallen beam. Most mornings he sleeps right past the kettle, and he's stopped apologising for it."],
		["s", "neutral", "Twenty years I thought resting was what happened when you broke. You showed me it's what you do so you don't. I'd never have learned it from anyone who didn't make me sit."],
		["y", "Sit, Wilhelm."],
		["s", "bright", "Sitting! Look at me. Sitting on purpose, for no reason. Laura logged it: 'Wilhelm: resting.' No question mark. I'm having it framed."],
		["n", "Slow mornings become a habit, then a rule, then simply how things are. Two cups go cold on the shelf more often than not, and nobody minds. The chalk tally of small good things has run out of door and started on the wall."],
		["s", "dozing", "Five more minutes. ...Ten. Let's say an hour. Stay right there. This is my favourite job. It's the only one I've ever had where I don't have to do anything at all."],
	]},
	"closeness": {"name": "Every Day a Thursday", "steps": [
		["n", "It started with Thursdays. Then Thursdays and Sundays. Then Wilhelm hung a calendar in the galley and wrote 'Thursday' on every single day of it."],
		["s", "bright", "I said I wanted more than Thursdays. I've solved it. Engineering. Captain Nero says that's not how calendars work. Captain Nero has never had a Thursday like ours."],
		["n", "Picnics on Halcyon Shore, with the table, every time, because it's tradition now. Night shifts on the Bridge with two cups and the stars doing all the work. Dancing on the Dock, your feet on his boots, the cargo lights humming along."],
		["s", "neutral", "I don't have to start leaning a minute early anymore. I'm just always leaning. My posture's ruined. I've never been happier."],
		["n", "On shore leave he finds the river he promised. He carries you across it whether it needs carrying or not, then back again because you asked, then a third time for the Pigeon, which insisted."],
		["y", "Same time tomorrow?"],
		["s", "flustered", "Same time tomorrow. And the day after. I've booked every Thursday until we're both old and creaky. I'll oil your knees. You'll oil mine. Very romantic oil."],
		["n", "Aria throws you that party after all. There is a table. Nobody sets it on fire. Wilhelm doesn't let go of your hand all night, and by now nobody on the ship expects him to."],
	]},
	"intimacy": {"name": "Boots by the Door", "steps": [
		["n", "Two pairs of boots stand by the cabin door every night now. Twenty years he slept in his. These days he can never remember where he kicked them off, and he laughs about it."],
		["s", "flustered", "I built us a bed. A long one. My feet used to hang off the end like a gangplank. Now there's room for all of me and all of you and, somehow, the Pigeon."],
		["n", "The nights are yours. Two taps on the door frame, one small good thing each, the lamp out, and whatever comes after is nobody's business but your own. Laura has stopped logging it. She says she ran out of question marks."],
		["s", "neutral", "I was so afraid of holding too hard. Now I know exactly how hard. You taught my hands. They're the best thing I own, and they're yours."],
		["y", "Come here."],
		["s", "flustered", "I'm already here. You say 'come here' and I'm across the room before the words land. It's very undignified. I don't care at all."],
		["n", "Mornings come late and slow, under one blanket that has, over the months, become entirely yours. He doesn't mind being cold on one side. He says it's a good ratio."],
		["s", "bright", "Good morning. The arm's gone again. It's fine. It's had a wonderful life. It's spent most of it as your pillow."],
		["s", "neutral", "Some nights I just lie awake listening to you breathe, and I think: I was built for carrying things. And then you hold me, and for once I'm the one being carried. ...Don't tell the crew. Tell me again instead."],
	]},
	"own": {"name": "Two Pairs of Hands", "steps": [
		["n", "There's a sign over the Dock workbench now, painted in big careful letters: 'SMALL REPAIRS. Gentle hands. No job too tiny.' Underneath, smaller, in your handwriting: 'Tables by arrangement.'"],
		["s", "bright", "We're open! We were always open, but now there's a sign, so it's official. Martin blessed it. He said we were a sure thing. He's never wrong about those."],
		["n", "The whole ship brings you things: Zephir's glasses, Laura's chair, Charlotte's candlesticks, a music box from the Hall that hasn't played in years. You hold the torch and he holds the pliers. Some days it's the other way round."],
		["s", "neutral", "You didn't just pass me the wrench. You found me work that's mine. Small work, where my hands make things better and nothing breaks. Twenty years I was hired muscle. Now I'm a craftsman. With a partner."],
		["y", "Partner. Not the caravan-robbing kind."],
		["s", "flustered", "The good kind. The kind with matching aprons. I've ordered matching aprons. Don't look at me like that. They have pockets for pliers."],
		["n", "The music box plays again one Thursday evening. It's the song you danced to on his boots. He didn't know it was in there. He sits down on a crate, very suddenly, and has to be handed a cup of chamomile."],
		["s", "flustered", "Two pairs of hands. My big ones and yours. That's the whole business. That's the whole rest of my life, if you'll keep holding the torch."],
	]},
}

## Our Place: intimacy rises his own way (a guess, not yet reviewed). Bonus per evening activity, added in evening().
const INTIMACY_WAY := {"rest": 8, "help": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending, and no coda.
const PLAIN_ENDING := {"name": "Nothing Squeaks", "steps": [
	["n", "A year on. Nothing on the ship squeaks. Wilhelm checks every evening, and is very slightly disappointed every time."],
	["s", "neutral", "Hinges, quiet. Kettle, fine. Me, rested, mostly. You, here. There's nothing to fix. I keep looking. It's a very nice problem."],
	["n", "Two cups every morning, one of them yours. Thursdays are Thursdays. The Pigeon's perch has stopped wobbling, and the Pigeon seems to resent it."],
	["s", "bright", "A good year. Not a big one. I'd like another exactly this size, please."],
]}

## Played after the story ending, for the need you gave least. He handled it his own contrary way, and it worked.
const CONTRARY_CODAS := {
	"rest": {"name": "Asleep on the Job", "steps": [
		["n", "Nobody ever made Wilhelm sit down. So Wilhelm, being Wilhelm, never quite did. He found another way."],
		["n", "He learned to nap standing up. Leaning on a bulkhead. Leaning on a mast. Once, very gently, leaning on Martin, who held still for twenty minutes and called it a vigil."],
		["s", "flustered", "It's an old mercenary trick. Sleep wherever you stop. I've just stopped stopping in sensible places."],
		["n", "The crew adapts. Cushions appear, wedged at shoulder height on every pillar of the Dock. Nobody admits to putting them there. One has a W sewn on it, in very small stitches."],
		["s", "dozing", "Best sleep of my life. Upright. Like a lighthouse. ...If I tip over, catch me slowly. I'm a lot of lighthouse."],
	]},
	"closeness": {"name": "One and a Bit", "steps": [
		["n", "You were never much for leaning. Wilhelm took that very seriously, and very quietly, and went to the workshop."],
		["n", "Benches start appearing around the ship. On the Bridge, on the Dock, by the Galley window. Lovely benches. Oak. Smooth as butter. Every one of them slightly too small for two."],
		["s", "neutral", "That's just how the wood came. I measured very carefully. I measured you very carefully. It's a coincidence."],
		["y", "This bench is exactly one of you and a third of me."],
		["s", "flustered", "Is it? Goodness. Then you'll have to sit very close. Or on my knee. The bench doesn't mind. I asked it."],
		["n", "By the end of the year there are eleven of them. Laura sits on one alone, frowns, and files a complaint about the design. Wilhelm thanks her for the feedback and changes nothing."],
	]},
	"own": {"name": "The Brass Garden", "steps": [
		["n", "Nobody brought him squeaky hinges or tiny screws. So Wilhelm went looking for small work on his own, and found the smallest there is."],
		["n", "Brass flowers. One a night, with the little pliers, at the galley table. Coin-sized. Not one petal bent."],
		["s", "bright", "I've made a hundred and twelve. Zephir has a buttonhole. Charlotte has a hair pin. The Pigeon has a medal. It didn't earn it. It insisted."],
		["s", "neutral", "Twenty years, my hands were for breaking doors. Now they're for this. I didn't need a job. I needed a hobby three millimetres wide."],
		["n", "By spring there's a brass garden along the galley windowsill, catching the light at every meal. Nobody on the Contrary remembers a breakfast without it."],
		["s", "flustered", "The next one's yours. ...They've all been yours, really. I've just been lending them out."],
	]},
	"intimacy": {"name": "A Very Small Question", "steps": [
		["n", "You were always the one who went home after the chamomile. Wilhelm never pushed. He isn't built for pushing. He's built for waiting, and for very small gestures."],
		["n", "So one evening there's a pair of enormous boots outside your cabin door. Side by side. Unlaced. Nobody in them."],
		["n", "In the left boot, a note in big careful letters: 'If you bring them in, that's yes. If you don't, that's fine too. I'll fetch them. Cold feet, warm heart. W.'"],
		["n", "You bring them in. A minute later there's a soft double tap on the frame, and a very large man in his socks, trying not to look delighted."],
		["s", "bright", "You brought them in. You brought my boots in. ...Mind your head. No, mine. I'll mind mine. Close the door, {name}."],
		["n", "The rest of the night belongs to the two of you. In the morning there are two cups on the shelf, and from then on his boots live by your door."],
	]},
}
