extends RefCounted
## Aria: two extra evenings between "Two moons" and the finale, plus an epilogue after it.

const DATES := [
	{"title": "Somebody cooks for the hostess", "steps": [
		["n", "The Galley, after the dinner rush. Aria is wearing an apron that says KISS THE COOK. She has turned it inside out."],
		["s", "bright", "Welcome! Sit. No, don't help. Tonight I'm being served. By me. It's a pilot programme."],
		["s", "flustered", "I've poured four thousand cups of barley and never once cooked a real dinner. Wilhelm wrote me instructions. In very big letters."],
		["n", "Something on the stove makes a noise that pans are not meant to make."],
		["c", [
			["Read Wilhelm's instructions out loud, in his voice", 2, [
				["y", "\"Step four. Do not panic. Step five. If panicking, see step four.\""],
				["s", "bright", "Stop! That's exactly him! He even underlined 'gently' three times!"],
				["s", "flustered", "...You're very good at voices. I'm going to need you to never do mine."]]],
			["Turn the heat down. Quietly. Say nothing", 1, [
				["s", "neutral", "I saw that. I'm choosing not to have seen that. Thank you for the thing I didn't see."]]],
			["Is it supposed to smoke like that?", 0, [
				["s", "flustered", "It's... adding flavour. Smoky flavour. On purpose. Please don't open the window, the Pigeon will come in."]]]]],
		["n", "The Pigeon comes in anyway. It lands on the counter, inspects the pan, and leaves with a single noodle, looking deeply disappointed in both of you."],
		["s", "bright", "The ship's mascot just reviewed my cooking. One noodle out of five."],
		["s", "neutral", "It's nice, though. Being the one who's nervous whether the guest likes it. I always wondered what it feels like from this side of the counter."],
		["c", [
			["Tell her it's the best thing you've eaten on the Contrary", 2, [
				["s", "flustered", "You're lying. You've had Charlotte's stew. ...You're lying so nicely, though. Keep going."]]],
			["Steal a bite off her fork instead", 2, [
				["s", "flustered", "That was MY bite! ...Is it better off my fork? It's better off my fork, isn't it. Don't answer."]]],
			["Ask if there's dessert", 0, [
				["s", "neutral", "There was. The Pigeon's sitting on it."]]]]],
		["n", "Washing up, she flicks soap at you. You flick it back. She turns around to protest and you are suddenly very close."],
		["s", "flustered", "{name}. I'm going to turn the apron the right way round now. Just so you know what it says."],
		["n", "She does. You read it. You follow the instructions. Her hands are still wet and she doesn't care at all."],
		["s", "flustered", "...Okay. Okay. That one wasn't practised in any mirror. That was the real one."]]},
	{"title": "The word no", "steps": [
		["n", "The Dock, late. Aria sits on a crate with her shoes off and a datapad face down beside her, like it might bite."],
		["s", "neutral", "Martin asked me to cover the Hall tomorrow. My day off. I wrote 'of course' and then I deleted it. Then I wrote it again."],
		["s", "flustered", "Then I wrote 'no'. Just 'no'. Two letters. It's still sitting there, unsent. It looks so rude."],
		["c", [
			["Sit with her. Send it together, on three", 2, [
				["n", "One. Two. She presses it on two."],
				["s", "bright", "I sent it on two! I've never done anything early in my life! I feel like a pirate!"]]],
			["Add 'thank you' so it feels softer", 1, [
				["s", "neutral", "'No, thank you.' ...Oh, that's better. That sounds like a person with plans. I'm a person with plans."]]],
			["Just cover it. It's one day", 0, [
				["s", "neutral", "That's what I always say. Then it's always one day."]]]]],
		["n", "The datapad pings. Martin: 'Fair. Enjoy it. I'll bet on Laura covering.' Aria stares at it for a long time."],
		["s", "dozing", "That's it? Nothing fell down? The Constellation is still there?"],
		["s", "neutral", "Can I say something now, while I'm being brave? I don't want the bravery to wear off."],
		["s", "flustered", "I like our dates. I like them so much I make lists about them. But I don't want just dates anymore. I want the days in between, too. The boring ones."],
		["c", [
			["Tell her you've been wanting the boring days for weeks", 2, [
				["s", "flustered", "Weeks! You could have said! I've been drafting this speech since the noodles!"],
				["s", "bright", "...Wait. That means it worked. The speech worked. I only did the first paragraph."]]],
			["Pull her in and rest your chin on her head", 1, [
				["n", "She fits there like she was measured for it."],
				["s", "dozing", "Mm. I'll take that as a yes. A very warm yes with a chin on it."]]],
			["What counts as a boring day?", 0, [
				["s", "neutral", "Oh. You know. Laundry. Treaty notes. Nobody kissing me. ...I'd like to fix that last one."]]]]],
		["s", "neutral", "There's a little room behind the Hall. I've been tidying it. For no reason. Definitely no reason."],
		["s", "bright", "Next time, I'm hanging a sign on the door. I'm going to need your help spelling 'private'. My hands will be shaking."]]},
]

const EPILOGUE := {"title": "Do not disturb (mostly)", "steps": [
	["n", "Morning, in the little room behind the Hall. The rug is in the wrong place. Two mismatched cups steam on the shelf."],
	["n", "You open your eyes. Aria is already awake, propped on one elbow, watching you with the small smile."],
	["s", "bright", "Welcome! ...No. No, I didn't. That didn't happen. You were asleep, it doesn't count."],
	["s", "dozing", "I've been up for an hour. I didn't get up. I just lay here not doing anything. I'm very bad at it. I'm getting better."],
	["c", [
		["Pull the blanket over both your heads. 'Hall's closed'", 2, [
			["s", "flustered", "You can't just close the Hall from in here! ...You just did. Oh. That's so unfair. Do it again."]]],
		["Ask if she made the barley at dawn", 1, [
			["s", "neutral", "Six fifteen. Habit. I made yours exactly how you like it, and I put it where you can't reach it. So you have to stay."]]],
		["Remind her it's a workday", 0, [
			["s", "neutral", "I know. Matilda's opening. I asked. With the word. Two letters. I'm a professional now."]]]]],
	["n", "Something taps on the little window. The Interstellar Pigeon is outside, puffed up and judgemental, as if it has been personally inconvenienced by love."],
	["s", "bright", "Don't let it in. It'll want a welcome. It always wants a welcome. It's never once welcomed me back."],
	["s", "neutral", "Zephir asked me yesterday if we're 'a thing'. I said yes so fast I knocked a banner down. Then I left it there. On the floor. For six whole minutes."],
	["c", [
		["Kiss her good morning, properly", 2, [
			["s", "flustered", "That's... that's definitely going on the list. The list is very long now. It's mostly you."]]],
		["Six minutes? Who are you?", 2, [
			["s", "bright", "I know! I don't recognise me either! I like her. She sleeps in. She lets you have the good pillow."]]],
		["Get up and straighten the rug for her", 0, [
			["s", "neutral", "Leave it. That's where it lives now. Come back. You're letting the warm out."]]]]],
	["s", "dozing", "Five more minutes. Then barley. Then you can tell me how you are, and I'll wait for the real answer."]]}

const NOTES_NEW := [
	"I turned the apron back inside out and hung it on my door. Wilhelm saw it. He smiled at me all through breakfast. I didn't burn the toast. Much. — A.",
	"I sent a no and the ship is still flying. I sent a yes to you and the ship is flying even better. Bring the spelling of 'private'. — A.",
	"You left your cup on my shelf. I'm not washing it. It lives there now, next to mine. They still don't match. That's the point. — A.",
]
