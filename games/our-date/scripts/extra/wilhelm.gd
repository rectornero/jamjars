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
