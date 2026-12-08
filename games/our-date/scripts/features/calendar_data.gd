extends RefCounted
## The resort calendar: words and dates. The shore leave is a stay at the resort on Halcyon Shore (sea, boardwalk,
## hot springs). Beats fall on in-game evenings 1..LEAVE_NIGHTS (scripts/last_night.gd), never on the real clock.
## Step shapes are data.gd's: ["n", text], ["s", mood, text], ["y", text], ["c", [[label, hearts, [steps]], ...]].
## In crew and birthday scenes everyone but your date speaks inside narration, so the scene fits any evening.
## {who} = whose birthday it is; {name} = you (main.gd fills it).

## Eleven beats over thirty evenings: three crew nights and one birthday for each of the eight dates.
const BEATS := [
	{"key": "bday_aria", "kind": "birthday", "who": "aria", "day": 3},
	{"key": "bday_matilda", "kind": "birthday", "who": "matilda", "day": 6},
	{"key": "bday_wilhelm", "kind": "birthday", "who": "wilhelm", "day": 8},
	{"key": "lantern", "kind": "crew", "day": 10},
	{"key": "bday_martin", "kind": "birthday", "who": "martin", "day": 12},
	{"key": "bday_clem", "kind": "birthday", "who": "clem", "day": 14},
	{"key": "storm", "kind": "crew", "day": 17},
	{"key": "bday_delia", "kind": "birthday", "who": "delia", "day": 19},
	{"key": "bday_charlotte", "kind": "birthday", "who": "charlotte", "day": 22},
	{"key": "springs", "kind": "crew", "day": 25},
	{"key": "bday_mara", "kind": "birthday", "who": "mara", "day": 27},
]

const CREW_TITLES := {
	"lantern": "The Lantern Festival",
	"storm": "Storm Night",
	"springs": "Hot-Springs Night",
}

## One line under each beat on the calendar page.
const BLURBS := {
	"lantern": "Paper lanterns on the water. One wish each.",
	"storm": "Ferry's off. Everyone in the lounge with the blankets.",
	"springs": "The springs, closed to everyone but the crew.",
	"birthday": "Cake on the terrace. Act surprised.",
}

## Time unchained: past evening thirty the calendar comes round again (nothing is lost, nothing is missed).
const REPEAT_CREW := "The resort, delighted to have you all still here, does the whole thing again. Nobody complains."
const REPEAT_BIRTHDAY := "The crew has voted that half-birthdays count, and get a whole cake. The vote was unanimous. The Pigeon abstained."

const CREW_SCENES := {
	"lantern": [
		["n", "The resort's Lantern Festival. Paper lanterns all the way down the boardwalk, and a thousand more on the sand, waiting to be sent out over the water."],
		["n", "Captain Nero sets the shore rules: one lantern each, one wish each, and nobody sets fire to the pier. He looks at Charlotte for the last one. Charlotte looks at the sea."],
		["n", "Wilhelm carries everyone's lanterns down to the waterline in one trip. Delia has tuned a little bell to each lantern, so they ring as they float. Clem is taking bets on whose lantern goes furthest. Martin is not allowed to bet, by popular vote."],
		["n", "Mara launches hers with a shove that nearly reaches the next island. Aria writes her wish very small so nobody can read it. Matilda sends hers off from the end of the pier, where she can see everyone."],
		["n", "Out on the water the lanterns drift together, as if they'd arranged to meet. The Interstellar Pigeon watches them go from the last post of the pier. It's the closest it gets to sentiment."],
	],
	"storm": [
		["n", "A storm rolls in off the sea at teatime and doesn't leave. The ferry's off, the boardwalk's shut, and the whole crew is stuck in the resort's big lounge with one fire, two decks of cards and every blanket in the building."],
		["n", "The lights flicker. Laura announces that she is not scared, then sits very close to Wilhelm, who was about to suggest it anyway."],
		["n", "Clem has found the lounge piano and plays the only song she knows, four times, with a different sad ending each time. Delia toasts bread over the fire on a toasting fork, and keeps flicking it to hear what note it makes. Charlotte offers to help the fire along. Several people say 'no, thank you' at once, kindly."],
		["n", "Martin deals. Mara wins every hand by not understanding the rules, very confidently. Matilda has the armchair that faces every door, and for once she's asleep in it."],
		["n", "Aria writes down everyone's tea order without being asked, catches herself, and hands the list to Nero. Nero makes the tea. It's terrible. Everyone drinks it."],
		["n", "Thunder walks across the roof. The rain can stay as long as it likes."],
	],
	"springs": [
		["n", "Hot-springs night. The resort has closed the springs to everyone but the crew of the Contrary. The staff call it 'a booking'. The crew call it a miracle."],
		["n", "Steam over the rocks, lamps along the path, warm water to the shoulders and the sea hushing just past the wall. Everyone is in robes or swimwear and pretending that's completely normal."],
		["n", "Wilhelm lowers himself in so slowly the water barely notices. Delia claims the hottest pool and announces that it hums in F. Mara cannonballs, is asked not to cannonball, and asks very politely if she can do one more."],
		["n", "Aria floats with her eyes shut, and nobody asks her for anything for a whole hour. Martin bets her she can't manage two. She manages two. He pays up in grapes."],
		["n", "Charlotte lights the lamps on the rocks with a flame the size of a fingertip. It stays small and steady, and everyone very carefully doesn't make a fuss, which is the biggest fuss of all."],
		["n", "Clem chalks a scoreboard on a dry rock: BEST SOAK. Everybody gets a mark. The Pigeon, on the towel rail, gets two."],
	],
}

const BIRTHDAY_SCENES := {
	"aria": [
		["n", "It's Aria's birthday. She didn't tell anyone. Everyone knows, because three years ago she wrote it in the crew calendar 'for completeness' and forgot."],
		["n", "She's found after breakfast, tidying the resort's brochure rack. The crew leads her, gently, by both elbows, to a terrace table with a cake on it and a sign: HOSTESS OFF DUTY."],
		["n", "Matilda has confiscated her treaty notes. Wilhelm stands between her and the brochure rack like a very kind wall. Clem makes everyone sing, then makes them sing it again, in tune this time."],
		["n", "Aria says 'thank you' eleven times and 'sorry' only once. Nero writes it in the log as a personal best."],
	],
	"matilda": [
		["n", "Matilda's birthday. She'd hoped nobody would find out. Seven years in uniform teaches you how to keep a date off the books."],
		["n", "There's no surprise party. Aria made sure of that: surprises mean people jumping out from behind doors, and Matilda has opinions about doors."],
		["n", "Instead, a card under her door the night before: TERRACE, SEVEN O'CLOCK. EVERYONE WILL ALREADY BE THERE. NOBODY WILL BE BEHIND YOU. EXITS MARKED ON THE BACK."],
		["n", "She comes. Everyone's already there, in plain sight, with a cake. Delia has iced the exits on it too, and tuned the party horns to one chord. Matilda laughs so hard she has to sit down, back to the wall, facing the cake."],
	],
	"wilhelm": [
		["n", "Wilhelm's birthday. He spends the morning making chamomile for everyone, because it's his birthday and that's what he'd like to do with it."],
		["n", "The crew lets him, then ambushes him with presents: a mug the size of a bucket, a teapot that won't break if he holds it properly, and, from Mara, a sandbag with a bow on it, 'for when you want to hold something without worrying'."],
		["n", "He holds the teapot like a baby bird. He holds the sandbag like a sandbag. Nobody has ever seen him this happy."],
		["n", "When they sing, he doesn't know what to do with his hands. Delia puts a slice of cake in them. Problem solved."],
	],
	"martin": [
		["n", "Martin's birthday. He bets the crew they can't throw him a surprise party. It's the first bet of his life he's hoping to lose."],
		["n", "He loses. They hold it in the resort's card room, and every table is set for a game he can't possibly win: snap with Mara, dominoes with Wilhelm, and Clem's 'Guess the Punchline', where the answer is always 'the forecaster saw it coming'."],
		["n", "He loses all of them, badly and gloriously. He pays his debts in grapes and says a blessing over the cake that's mostly about how good it is to be wrong now and then."],
	],
	"clem": [
		["n", "Clem's birthday. She's put it on the chalkboard herself, in big letters, with an arrow: PRESENTS HERE."],
		["n", "The crew's present is an evening she doesn't spend behind a counter. Delia runs the bar. Delia does not know how to run a bar, but every glass she sets down rings in tune. Clem sits on the customers' side for the first time in her life and heckles."],
		["n", "Then everyone tells her one joke each, and she scores them on the board. Wilhelm's is so bad it gets a new column all to itself: BRAVE."],
		["n", "The band's card comes on the evening ferry, signed by everyone two flights down: 'Happy birthday. Don't let them tidy the board.' Clem pins it up and doesn't let anyone tidy the board. Laura reads it over her shoulder, frowning, delighted."],
	],
	"delia": [
		["n", "Delia's birthday. She's up at five anyway, and she finds the dock already full, with the whole crew on it, each holding something that can make a noise."],
		["n", "They've tried to play for her. There's a kettle, a saucepan, Wilhelm's very low hum, Charlotte on a wine glass, and something of Mara's that's either a drum or a crate she has decided is a drum."],
		["n", "Delia listens to all of it for a long moment. Then she picks up a spoon like a baton and says, 'Right. Again. Properly. All of you.' It's the best rehearsal the resort has ever heard."],
		["n", "By noon the crew can play her one song, the one the fountain in the Gardens plays, a little flat in places. She doesn't fix a single note. She says it's the best she's ever heard. She's being polite. She also means it."],
	],
	"charlotte": [
		["n", "Charlotte's birthday. There are candles on the cake. Everybody looks at the candles. Everybody looks at Charlotte."],
		["n", "'I'll do it,' she says. 'Small. On purpose.' Nero quietly moves the curtains back. Laura quietly moves Nero back."],
		["n", "She lights all twenty-five with one steady little flame, candle by candle, while the whole terrace holds its breath. Nothing else catches. Not even a napkin."],
		["n", "The cheer brings the resort manager out to look. Charlotte blows the candles out, and a lantern two tables away goes out with them. She says it was the wind. It wasn't the wind. Nobody minds."],
	],
	"mara": [
		["n", "Mara's birthday. She announces it from the end of the pier at dawn, so the whole resort knows. Then she asks, at a normal volume, whether that was too much. Everyone says it was a lot. That's different. She knows that now."],
		["n", "Nadir's letter comes on the morning ferry. Two lines, both underlined twice: 'Happy birthday. I'm proud of you.' She reads it fourteen times."],
		["n", "The crew throws her a party on the sand with a sandbag piñata. It lasts one swing. Then everyone sits on the beach with her and keeps still, because she asked. Twenty-one minutes, in the end. Nobody wanted to be the first to get up."],
	],
}

## What your date says or does on a beat evening. Keys: lantern, storm, springs (crew nights),
## own (their own birthday) and other (someone else's birthday; {who} is the birthday person).
## Every option is warm and worth one heart: a beat is a gift, never a test.
const WITH := {
	"aria": {
		"lantern": [
			["s", "bright", "I wrote my wish so small I can't read it myself. It's fine. The lantern knows."],
			["c", [
				["Write yours on the same lantern", 1, [["s", "flustered", "Two wishes, one lantern. That's very efficient. ...That's very romantic. I said efficient first so I could say the other one."]]],
				["'Did you wish for a day off?'", 1, [["s", "bright", "I wished for a day off with you in it. Don't tell the Constellation. They'll want it in writing."]]]]],
		],
		"storm": [
			["s", "neutral", "Everyone has tea. Everyone has a blanket. Nobody needs anything. ...I don't know what to do with my hands."],
			["c", [
				["Hold one of them", 1, [["s", "flustered", "Oh. That's what they're for. Nobody told me."]]],
				["Put a blanket round her too", 1, [["s", "bright", "Me? I'm on the list? ...I'm on the list. Thank you. That's the eleventh thank-you tonight, and it's the best one."]]]]],
		],
		"springs": [
			["s", "dozing", "An hour and nobody's needed me. I think I've dissolved. I'm part of the spring now. Tell the treaty office."],
			["c", [
				["Float next to her", 1, [["s", "dozing", "Two of us dissolved. That's a delegation."]]],
				["Keep watch so nobody asks her anything", 1, [["s", "bright", "You're guarding my day off. That's the most romantic thing anyone's ever guarded."]]]]],
		],
		"own": [
			["s", "flustered", "You knew. Of course you knew. Everyone knew. I wrote it down three years ago and forgot. That's so like me I can't even be cross."],
			["c", [
				["Give her a notebook with every page blank", 1, [["s", "bright", "Nothing in it to do. Nothing to finish. ...It's the most restful present I've ever had. I'm going to fill it with you."]]],
				["'Today you're not allowed to say sorry'", 1, [["s", "neutral", "Sor... Thank you. Thank you. I'm going to say thank you instead. That's allowed?"]]]]],
		],
		"other": [
			["s", "bright", "It's {who}'s birthday, so I've written everyone's cake preferences in a list. I can't help it. Help me eat the list."],
		],
	},
	"matilda": {
		"lantern": [
			["s", "neutral", "From the end of the pier you can see the whole festival. And all the exits. And you. That's everything I need on one map."],
			["c", [
				["Launch a lantern together", 1, [["s", "flustered", "Two hands on one lantern. Fine. Steady. Don't let go first. ...Don't let go at all, actually."]]],
				["'What did you wish for?'", 1, [["s", "neutral", "Classified. ...It's the same as yours. I can tell from your face. You'd be no good at interrogations."]]]]],
		],
		"storm": [
			["s", "dozing", "I fell asleep. In a room with four doors. With my back to one of them. That's never happened."],
			["c", [
				["'I was watching the doors for you'", 1, [["s", "flustered", "...Were you. Every one? Good. Then I'm going back to sleep. Right here. On you."]]],
				["Tuck the blanket round her", 1, [["s", "neutral", "That's regulation tight. Who taught you? ...Nobody. You just know how I like things. That's worse. That's better."]]]]],
		],
		"springs": [
			["s", "neutral", "Back to the rock, sea behind the wall, crew in front of me. Best seat on the planet. I know I keep saying that. It keeps being true."],
			["c", [
				["Sit on the warm step beside her", 1, [["s", "flustered", "Shoulder to shoulder. That's a defensive formation. It's also just nice. Stay in formation."]]],
				["Splash her, very gently", 1, [["s", "bright", "That's an act of aggression. I'm going to retaliate. At length. Later."]]]]],
		],
		"own": [
			["s", "flustered", "Exits on the cake. That was you, wasn't it? Or Delia. Or you told Delia. Don't answer. I want to think it was you."],
			["c", [
				["Give her a whistle on a ribbon", 1, [["s", "neutral", "If I blow it, you come. ...I'll never blow it. I'll just like knowing it works."]]],
				["'Happy birthday, Matilda. Nobody's behind you.'", 1, [["s", "flustered", "Except you. You can be behind me. That's the present. Don't make it weird. You made it weird. Good."]]]]],
		],
		"other": [
			["s", "neutral", "{who}'s birthday. I've checked the cake for wires. It's just cake. Have a slice. I'll have the one next to yours."],
		],
	},
	"wilhelm": {
		"lantern": [
			["s", "neutral", "I carried all the lanterns. I was so careful none of them got crushed that I forgot to keep one for myself."],
			["c", [
				["Share yours with him", 1, [["s", "flustered", "Both of us on one? It's very small. My hands are very big. ...Hold it with me. Then it can't go wrong."]]],
				["'You carried everyone's wishes. That counts'", 1, [["s", "bright", "Does it? Then I've had thirty wishes tonight. I only needed one. It's sitting next to me."]]]]],
		],
		"storm": [
			["s", "neutral", "Laura's asleep on my left arm, so I can't move it. I can move the right one. ...Would you like it? It's warm. It doesn't do much else."],
			["c", [
				["Tuck yourself under it", 1, [["s", "flustered", "Ah. Good. That's... both arms busy. Best storm I've ever been in."]]],
				["Pour him chamomile for once", 1, [["s", "bright", "You made me tea. Nobody makes me tea. It's terrible. I'm going to drink every drop."]]]]],
		],
		"springs": [
			["s", "flustered", "I got in very slowly so I wouldn't make a wave. I made a wave anyway. Mara says it was a good wave."],
			["c", [
				["'It was a very good wave'", 1, [["s", "bright", "Then I'll make another. A small one. Just for you. ...There. That one had feelings in it."]]],
				["Lean on his shoulder", 1, [["s", "dozing", "Mm. Don't move. I'm being a rock. Rocks are good at this."]]]]],
		],
		"own": [
			["s", "flustered", "Every birthday I can remember, I made the tea. I made the tea this morning too. Was that wrong?"],
			["c", [
				["Give him a cup that's exactly his size", 1, [["s", "bright", "It doesn't look like a toy in my hand. Nobody's ever... That's a cup for me. Just me. I'll drink out of it every morning."]]],
				["'Let someone look after you today'", 1, [["s", "neutral", "...All right. One day. I'll sit here and you'll look after me, and I won't fix anything. Don't let me fix anything."]]]]],
		],
		"other": [
			["s", "neutral", "I made {who} a cake. Then I made a second cake, in case the first one was too much cake. Was the second one too much?"],
		],
	},
	"martin": {
		"lantern": [
			["s", "neutral", "They wouldn't let me bet on whose lantern goes furthest. So I've bet with myself that I'll enjoy this. Early odds look excellent."],
			["c", [
				["Bet him a kiss that yours wins", 1, [["s", "flustered", "That's a terrible bet. I win either way. ...I'm taking it. Never let it be said I passed up a sure thing."]]],
				["'Bless the lanterns, Father'", 1, [["s", "bright", "Go gently, little lights. Don't land on anything flammable. Amen. ...Charlotte, that last bit was for you."]]]]],
		],
		"storm": [
			["s", "neutral", "Mara's beaten me nine hands running, and she still thinks we're playing snap. I've never been so happy to lose."],
			["c", [
				["Deal him a hand you know he'll win", 1, [["s", "flustered", "You stacked the deck. For me. That's the kindest crime I've ever seen. I absolve you."]]],
				["Sit out the game with him by the fire", 1, [["s", "neutral", "A storm, a fire, no stakes at all. I used to think that'd bore me. Turns out it just needed you in it."]]]]],
		],
		"springs": [
			["s", "bright", "I owe Aria a bowl of grapes. Worth every one. Don't tell her I'd have paid double to see her float like that."],
			["c", [
				["Feed him a grape", 1, [["s", "flustered", "That's... decadent. In a hot spring. I'm a priest. Do it again, I didn't get a good look at my sins."]]],
				["'What are the odds we stay all night?'", 1, [["s", "neutral", "Ninety to one we stay. I'll write it in the book. It's the only bet I've ever placed where I didn't want to cash out."]]]]],
		],
		"own": [
			["s", "flustered", "I lost every game at my own party. Every one. I've never had a better birthday. What does that say about me?"],
			["c", [
				["Give him a loaded die that always rolls six", 1, [["s", "bright", "A sure thing. In a box. With a ribbon. I'll never roll it. I'll just keep it, and know."]]],
				["'That you're good at losing to people you love'", 1, [["s", "neutral", "...That's a sermon. You've just given me a sermon. I'll be using that one."]]]]],
		],
		"other": [
			["s", "neutral", "{who}'s birthday. I gave odds on the cake surviving the crew. Nobody took the bet. Smart crew."],
		],
	},
	"clem": {
		"lantern": [
			["s", "bright", "I've got a book on whose lantern goes furthest! Wilhelm's favourite, Mara's a long shot, the Pigeon's not entered but somehow leading."],
			["c", [
				["'Put me down for ours. Together.'", 1, [["s", "flustered", "Ours. Together. That's... I've got to start a new column for that. It's getting its own board."]]],
				["Tell her a lantern joke", 1, [["s", "bright", "That's terrible! That's the worst lantern joke I've ever heard! Half a mark! Light reading!"]]]]],
		],
		"storm": [
			["s", "bright", "Four songs, four sad endings. Fifth one's yours. Choose: tragedy, tragedy, or the forecaster."],
			["c", [
				["Sit on the piano stool with her", 1, [["s", "flustered", "Duet. Right. You do the low bit. There's only a low bit. Lean in so you can reach. ...Yeah, like that."]]],
				["'Happy ending. Just this once.'", 1, [["s", "neutral", "Happy ending. Fine. ...Huh. I've never played one. It's quite nice. Don't tell anyone."]]]]],
		],
		"springs": [
			["s", "bright", "BEST SOAK board's up! Wilhelm's in the lead for stillness, Mara for splash, and you're getting a mark for showing up. Showing up is half of it."],
			["c", [
				["Chalk her a mark", 1, [["s", "flustered", "You gave me a mark. On my own board. Nobody does that. That's against the rules. I'm keeping it."]]],
				["Float beside her and say nothing", 1, [["s", "neutral", "No jokes. Just steam. ...That's the quietest I've been in years. You're a bad influence. Keep it up."]]]]],
		],
		"own": [
			["s", "bright", "PRESENTS HERE, I wrote. With an arrow. No code. Just an arrow. Did you see the arrow? You saw the arrow."],
			["c", [
				["Give her a stick of new chalk, still in its wrapper", 1, [["s", "flustered", "Brand new chalk. First mark goes to you. Then I'll put it somewhere safe. Then I'll take it back out to look at it."]]],
				["Tell her the forecaster joke, all the way to the end", 1, [["s", "bright", "You finished it! Nobody finishes it! You did the pause and everything! That's three marks and a hug, and I'm not discussing it."]]]]],
		],
		"other": [
			["s", "bright", "It's {who}'s birthday, so the house rule is: everyone gets a mark just for clapping. Clap. There. You're on the board."],
		],
	},
	"delia": {
		"lantern": [
			["s", "bright", "I've tuned a bell to every lantern. They'll ring all the way out. One of them's in the same key as you. You'll know which. Don't make that face."],
			["c", [
				["Let your lantern go together with hers", 1, [["s", "flustered", "Together. Both bells. ...That's a chord. You've made a chord with me. On the water. In front of everyone."]]],
				["Help her carry the bells down", 1, [["s", "neutral", "Two hands, keep them still, or they'll start without us. ...Look at you. Warden's carry. I'll make something of you yet."]]]]],
		],
		"storm": [
			["s", "dozing", "Toast over a fire. The rain's in E flat. The fire's crackling in no key at all. It's lovely. I'm not fixing any of it."],
			["c", [
				["Hold the toasting fork while she rests her eyes", 1, [["s", "dozing", "Turn it at gold, not brown. Gold. ...I trust you. I'm going to close my eyes. Don't let it go brown."]]],
				["Tell her it sounds like the Gardens at night", 1, [["s", "neutral", "It does, doesn't it. Rain on the beds and the fountain under it. That's home. ...You're in it now, a bit."]]]]],
		],
		"springs": [
			["s", "bright", "This pool hums in F. The one next door's in G. If we all moved one pool to the left, the whole spring would be a chord. ...I'm not organising it. I'm off duty."],
			["c", [
				["'Then just hum along'", 1, [["s", "flustered", "Hum along. In front of everyone. ...Stop smiling like that. I'll go pink, and everyone will think it's the water."]]],
				["Bring her a cold cup of water", 1, [["s", "bright", "You thought of that. You thought of me getting too warm. That's warden's sense. That's half the job."]]]]],
		],
		"own": [
			["s", "flustered", "Everyone, on the dock, at five in the morning, playing saucepans. For me. I nearly cried into the kettle. You can't cry into a kettle, it goes flat."],
			["c", [
				["Give her a new coat with pockets for every fork", 1, [["s", "bright", "Nine pockets! One for each fork! The apprentices are going to be so jealous. ...I'm wearing it now."]]],
				["Give her a chime tuned to her own hum", 1, [["s", "flustered", "That's my note. The one I hum when I'm thinking. You noticed. You listened... yes. You know what it means."]]]]],
		],
		"other": [
			["s", "neutral", "Everyone's singing to {who} a quarter-tone flat. I want to fix it so badly. Distract me. Hold my hands. That works."],
		],
	},
	"charlotte": {
		"lantern": [
			["s", "flustered", "Nero looked at me when he said 'nobody sets fire to the pier'. I'm not going to set fire to the pier. Probably. Stand on the sand, just in case."],
			["c", [
				["Ask her to light your lantern", 1, [["s", "neutral", "...You trust me with it? Fine. Small. On purpose. ...There. It didn't even singe. Put that in the jar."]]],
				["'The pier will be fine. I'm not so sure about me.'", 1, [["s", "flustered", "Don't say things like that, I'll get warm, and then the pier really won't be fine."]]]]],
		],
		"storm": [
			["s", "neutral", "Everyone said 'no, thank you' about the fire. Kindly. I'm only a little bit hurt. Medium. Small."],
			["c", [
				["Warm your hands on hers instead", 1, [["s", "flustered", "That's a better use of it, isn't it. Not the fireplace. Just you. ...That's small on purpose. That's the right size."]]],
				["'The fire's jealous. It's not as warm as you.'", 1, [["s", "bright", "That's the worst line I've ever heard. Say it again. I want to remember how bad it was."]]]]],
		],
		"springs": [
			["s", "bright", "I lit every lamp on the rocks and nothing exploded! Nothing! Don't clap. Clap a little."],
			["c", [
				["Clap a little", 1, [["s", "flustered", "That's exactly the right amount of clapping. How did you know? ...Clap a bit more."]]],
				["Ask her to make one more, just for you", 1, [["n", "A flame the size of a fingertip, cupped in her hands, held out to you. It's warm and still and absolutely tiny."], ["s", "neutral", "That's the smallest one I've ever made. It's my favourite."]]]]],
		],
		"own": [
			["s", "flustered", "Twenty-five candles and not one napkin. The lantern doesn't count. The lantern was the wind."],
			["c", [
				["Give her a big match, her size", 1, [["s", "bright", "A match that's my size! I'm never going to light it. I'm going to keep it in the good jar."]]],
				["'It was the wind.'", 1, [["s", "neutral", "...Thank you. You're the only one who said it with a straight face. That's love, that is. Or a very good liar."]]]]],
		],
		"other": [
			["s", "neutral", "{who}'s birthday, and I've been asked not to light the candles. Very nicely. By everyone. I'm going to hold your hand instead, so mine stay busy."],
		],
	},
	"mara": {
		"lantern": [
			["s", "bright", "My second lantern festival this year! Gerald the Third has never seen sea lanterns. I've propped him up so he can see. Don't block Gerald."],
			["c", [
				["Hold the lantern while she writes her wish", 1, [["s", "flustered", "You're holding it very still. That's my trick. I'm writing very slowly so you'll keep holding it."]]],
				["'Can I ask you something first?'", 1, [["s", "bright", "You asked first! That's my thing! Yes. Whatever it is. Yes. ...What was it?"]]]]],
		],
		"storm": [
			["s", "bright", "I've won nine hands of snap. Martin says it isn't snap. It feels like snap. I'm going to keep winning it."],
			["c", [
				["Sit still with her by the fire", 1, [["s", "neutral", "Twenty minutes. Storm outside, still inside. ...That's twenty-one. I always get an extra one with you."]]],
				["Let her teach you her rules", 1, [["s", "bright", "Rule one: snap. Rule two: snap louder. Rule three: if Martin looks sad, let him have one."]]]]],
		],
		"springs": [
			["s", "flustered", "I'm allowed one more cannonball. I asked. I asked very nicely. Do you want to do it with me? Say yes. You can say no. Say yes."],
			["c", [
				["Cannonball together", 1, [["n", "The splash reaches the lamps. Several people cheer. Matilda, soaked, says nothing, which is louder."], ["s", "bright", "BEST SPLASH. Clem's putting it on the board. That's ours forever."]]],
				["Hold her hand and step in, slowly", 1, [["s", "neutral", "Slowly. Oh. That's nice too. That's a different kind of big."]]]]],
		],
		"own": [
			["s", "flustered", "I read Nadir's letter fourteen times. Fifteen. Don't tell him. He underlined 'proud' twice. He never underlines twice unless he means it."],
			["c", [
				["Give her a tiny sandbag on a keyring", 1, [["s", "bright", "Gerald the Fourth! He's pocket-sized! He's coming everywhere! Even more everywhere than Gerald the Third!"]]],
				["'Can I hug you? Asking first.'", 1, [["s", "flustered", "You asked first. On my birthday. ...Yes. A big one. Not too big. Just big enough."]]]]],
		],
		"other": [
			["s", "bright", "It's {who}'s birthday! I've already sung. Twice. Loudly. Was it too much? ...It was a lot. A lot is fine."],
		],
	},
}
