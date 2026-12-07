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
