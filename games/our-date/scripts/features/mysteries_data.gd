extends RefCounted
## Mysteries: one small mystery per date, at the resort on Halcyon Shore (hot springs, bathhouse, promenade, pier).
## Logic: scripts/features/mysteries.gd. Hook lines for scripts/main.gd: hooks/mysteries.md.
##
## Each mystery:
##   title     the mystery's name on the Clues page
##   question  one line, what's odd
##   solved    the name it gets in the endings gallery (key "mystery") once the reveal has played
##   clues     3-4 clues, found IN ORDER. A clue surfaces as extra steps at the start of an evening with them when
##             the evening's kind is "ctx" (date, help, rest or night) and you've shared at least "from" nights.
##             "note" is the line kept on the Clues page.
##   reveal    8-14 steps, at the next evening with them after the last clue (any kind)
##   beat      2-3 steps added after their story ending (night 10) once solved
## Steps use the shapes in scripts/data.gd. Choices give 1 heart each way: nothing here punishes.
## Canon (read only, rectornero/starchasers): Aria's list of faces and the Hall banners; Matilda's seven years in the
## Empire's colours and the ready pack; Wilhelm's "big hands should learn small work" and his mother; Martin's father's
## gambling house and sure things; Clem's board, Mum's goose joke and Mum's rule about the stair (a light hint, no more);
## Delia's Rosa, the tin in Rosa's order, end crusts, LESS / MORE cards; Charlotte's feelings that leak as heat and the
## academy jar; Mara's Gerald the Third, Nadir's underlines, twenty minutes still and the pie ribbon.

const MYSTERIES := {
	"aria": {
		"title": "Who Booked the Hostess?",
		"question": "Somebody booked Aria a whole day off at the springs, in her name. Aria has never booked a day off in her life.",
		"solved": "Welcome Back, Hostess",
		"clues": [
			{"ctx": "date", "from": 0, "note": "A day at the springs, booked in Aria's name. Not by Aria.", "steps": [
				["n", "At the front desk, the clerk lights up at the sight of Aria. 'Welcome back! Your day at the springs is all arranged. Robe, towel, the quiet pool, no visitors.'"],
				["s", "flustered", "Back? I've never been. And I didn't arrange anything. I arrange things for other people. That's the whole arrangement."],
				["s", "neutral", "Somebody booked me a day off. In my name. That's either a prank or a very polite kidnapping."]]},
			{"ctx": "help", "from": 1, "note": "The booking slip is written in neat ledger columns, ruled in pencil first.", "steps": [
				["n", "Aria's treaty notes are spread over the resort's writing desk. Tucked between two clauses is the booking slip, which she has been pretending not to keep."],
				["s", "neutral", "Look at the handwriting. Every letter the same height. Columns ruled in pencil first. Nobody writes like that unless they keep ledgers for a living."],
				["y", "Or unless they're showing off."],
				["s", "bright", "Ledger people are always showing off. Quietly. In columns."]]},
			{"ctx": "night", "from": 2, "note": "A door sign, HOSTESS OFF DUTY, stitched very small in the Hall's gold banner thread.", "steps": [
				["n", "On Aria's door someone has hung a sign: HOSTESS OFF DUTY. The letters are stitched, tiny and even, in the gold thread of the Hall's banners."],
				["s", "flustered", "That's banner thread. Our banner thread. Who unpicks a banner for a door sign? ...And who stitches that small with hands that big? Don't answer. I'm detecting."]]},
			{"ctx": "rest", "from": 3, "note": "The receipt, paid in Postcards, signed on the back by eight different hands.", "steps": [
				["n", "You tuck Aria in early. Under her pillow is an envelope she missed: the receipt for the springs, paid in Postcards. A lot of Postcards. The back is signed in eight different hands."],
				["s", "dozing", "Eight... that's not a prank. Pranks don't collect signatures. I'll solve it tomorrow. With my eyes open."]]},
		],
		"reveal": [
			["n", "Before anything else tonight, Aria marches you to the front desk with the slip, the sign and the receipt laid out like evidence in a trade dispute."],
			["s", "neutral", "Ledger columns: Laura. Tiny stitching: Wilhelm. Postcards counted to the last one, with a note that says 'odds she says yes, one in three': Martin."],
			["s", "bright", "And flour on the receipt. And chalk. And a small scorch mark. And four sugars' worth of sticky fingerprints."],
			["y", "So that's... everyone."],
			["n", "The clerk slides a card across the desk. On it, in eight hands: 'You say welcome to everyone who comes in. This is everyone, saying it back.'"],
			["s", "flustered", "Oh. Oh, that's unfair. I can't host my way out of this. There's nobody to greet. It's addressed to me."],
			["c", [
				["'Then let them welcome you, just this once'", 1, [
					["s", "neutral", "Just this once. I'll take it. ...Don't look at my face. It's doing something very unprofessional."]]],
				["'Want me to read it to you again? Slowly?'", 1, [
					["s", "bright", "Yes. Slowly. In the voice you use for trade clauses. ...No, the other voice. The nice one."]]]]],
			["n", "The next morning she goes to the quiet pool and stays four whole hours. The only thing she straightens is her towel. Once."],
			["s", "bright", "I'm adding them to my list. A new column: 'People who said welcome first.' You're at the top. You helped them, didn't you?"],
			["y", "I held the Postcards."],
			["s", "bright", "Then you're on it twice."],
		],
		"beat": [
			["s", "bright", "The card's still in my pocket. 'This is everyone, saying it back.' I read it when a day gets long. It doesn't get as long."],
			["n", "In a column only Aria keeps, the springs are written down as: went, stayed, came back softer."],
		],
	},
	"matilda": {
		"title": "The Letter in the Lining",
		"question": "A grey Empire envelope, sealed and never sent. Matilda says it's nothing. She checks it's still there every day.",
		"solved": "Leave Approved",
		"clues": [
			{"ctx": "date", "from": 0, "note": "A sealed grey envelope with the Empire's crest. Matilda calls it a coaster.", "steps": [
				["n", "At the seafront café Matilda sits facing the door, as ever, and slides a stiff grey envelope under her cup when she sees you look. The Empire's crest is in the corner."],
				["s", "neutral", "Coaster. It's a coaster. The Empire made very good stationery. Waterproof. Hard to burn. Ask me how I know."],
				["y", "How do you know?"],
				["s", "flustered", "...Ask me something else."]]},
			{"ctx": "help", "from": 1, "note": "Sewn into the ready pack's lining. Five drafts, never sent.", "steps": [
				["n", "You help Matilda check her ready pack on the balcony, item by item: food, rope, picks, a coat. When she lifts the lining, the grey envelope is sewn neatly inside."],
				["s", "neutral", "It goes where the pack goes. Seven years in the colours, five drafts, one envelope, never sent. Don't count the drafts. I already did."]]},
			{"ctx": "night", "from": 2, "note": "A quartermaster once told her the sea was 'too far for you, Private'.", "steps": [
				["n", "Matilda is reading the resort's little guidebook with grim attention. She has circled one line: 'Here, the sea can be seen from every window.'"],
				["s", "dozing", "Every window. Imagine. When I was a recruit I asked the quartermaster how far the sea was from the barracks. She said 'too far for you, Private'. I wrote it down. I write everything down."]]},
			{"ctx": "rest", "from": 4, "note": "Twenty-two steps to the resort's postbox, which still takes Empire post.", "steps": [
				["n", "You walk Matilda back early. On the way she counts the steps to the resort's postbox under her breath. Twenty-two. She has clearly counted them before. Often."],
				["s", "neutral", "That box takes Empire post. They still deliver. I checked. I check things. It doesn't mean I'm sending anything."]]},
		],
		"reveal": [
			["n", "Before the evening starts, Matilda puts the grey envelope on the table between you, squares it to the edge, and slits it open with a butter knife as if she's defusing it."],
			["s", "neutral", "Third year. Barracks. Form 12-B. You read it. I'm not reading it out loud. I'll laugh, and that's a court martial."],
			["n", "'Request for one day of leave. Purpose: to see the sea. Duration: one day. Reason the Empire should care: none. Signed, Private M.'"],
			["y", "That's it? That's the big secret?"],
			["s", "flustered", "The Empire fined you for useless. I thought if I asked for something that small, out loud, they'd know exactly where to aim."],
			["s", "neutral", "So I never sent it. Then I walked out with the whole uniform still on. Seven years, and I never asked for one day."],
			["c", [
				["Write APPROVED across it in your most official hand", 1, [
					["s", "bright", "Approved. By whom? ...By the record of the Contrary. Fine. That's the only office I'd answer to anyway."]]],
				["'Request granted. Duration: as long as you like'", 1, [
					["s", "flustered", "That's not a valid duration. That's very bad paperwork. ...Keep it. I'm keeping it."]]]]],
			["n", "She walks the twenty-two steps to the postbox, and keeps walking, past it, all the way to the sea wall. She sits down. Back to the door. Facing the sea."],
			["s", "neutral", "It's closer than they said. Don't make the face. ...Fine. Make the face."],
		],
		"beat": [
			["s", "neutral", "Form 12-B is approved and filed. The ready pack lives in the cupboard now. The form lives in my pocket."],
			["n", "The sea can be seen from every window. She checks it's still there. It always is."],
		],
	},
	"wilhelm": {
		"title": "The Thank-You Notes",
		"question": "Every broken thing Wilhelm quietly mends at the resort gets a tiny thank-you note by morning. He has told nobody he mends anything.",
		"solved": "The Stitchers' Big Chair",
		"clues": [
			{"ctx": "date", "from": 0, "note": "A note on the deckchair he mended: 'Small work, well done.' Tied on with blue wool.", "steps": [
				["n", "On the beach Wilhelm stops beside a deckchair whose torn canvas has been stitched shut with neat, enormous care. He looks at it the way people look at their own handwriting."],
				["s", "flustered", "I didn't. I mean. I did. It was torn. It was just sitting there. ...There's a note on it. Somebody left a note."],
				["n", "Pinned to the canvas: 'Thank you, whoever you are. Small work, well done.' It is tied on with a twist of blue wool."]]},
			{"ctx": "night", "from": 1, "note": "On the wind chime he restrung at dawn: 'It sings again.' Somebody else was up at dawn.", "steps": [
				["s", "neutral", "Another one. On the wind chime by the springs. I restrung it at dawn so it would stop clunking. By breakfast, a note: 'It sings again. Thank you.' Blue wool."],
				["s", "flustered", "Somebody watches me fix things at dawn. Twenty years a mercenary. I should have noticed. I was concentrating on the knots."]]},
			{"ctx": "help", "from": 2, "note": "The mending basket: blue wool down to a nub, and a list headed 'Stitchers. All welcome. Bring biscuits.'", "steps": [
				["n", "The resort's mending basket by the laundry has a knitting needle missing and a ball of blue wool worn down to a nub. Under it is a list: 'Stitchers. Every week. All welcome. Bring biscuits.'"],
				["s", "bright", "A sewing circle. I'm not suspecting a sewing circle. Sewing circles are the nicest people in any town. ...That's exactly who I'd suspect."]]},
			{"ctx": "rest", "from": 3, "note": "A blue tea cosy on his doorstep that fits his teapot exactly.", "steps": [
				["n", "You make Wilhelm chamomile and send him to bed early. On his doorstep sits a tea cosy, knitted in blue, exactly the size of his enormous teapot."],
				["s", "dozing", "It fits. They measured my teapot. When did they measure my teapot? ...It's very warm. I'm going to stop investigating for one night."]]},
		],
		"reveal": [
			["n", "Before the evening, Wilhelm follows the blue wool, with you, a tin of biscuits, and the face of a man walking into an ambush he'd quite like."],
			["n", "In the sunroom by the springs, six elderly ladies sit in a circle, needles going. One empty chair, far larger than the others, has been dragged in from the lobby."],
			["s", "flustered", "Good afternoon. I think I'm the one you've been thanking. I'm very sorry. I'll stop if it's a bother."],
			["n", "The oldest lady doesn't look up from her knitting. 'Sit down, dear. You've been doing the deckchairs wrong. Double stitch at the corners.'"],
			["s", "bright", "...Double stitch. At the corners. Mother used to say that. Nobody's said that since Mother."],
			["c", [
				["Hand round the biscuits", 1, [
					["n", "The biscuits go round the circle twice. Wilhelm gets the last one, tries to give it back, and is outvoted six to one."]]],
				["Nudge him into the big chair", 1, [
					["s", "flustered", "It's the right size. They found me the right size of chair. I'm going to cry on the wool. Is that allowed?"],
					["n", "'Everyone does, dear.'"]]]]],
			["n", "They put him to work holding a skein between his hands while two of them wind it. He holds very, very still. You've never seen him look so useful and so gentle at once."],
			["s", "neutral", "Big hands, small work. They said they noticed me because I always fixed things and then apologised to them."],
			["y", "You do apologise to them."],
			["s", "bright", "I'll stop. ...No. I'll keep doing it. They said it's their favourite part."],
		],
		"beat": [
			["s", "bright", "The Stitchers wrote. They've kept the big chair. They asked if you're still feeding me biscuits. I said yes. In capitals."],
			["n", "His teapot wears the blue cosy at every breakfast. Nobody comments. Everyone notices."],
		],
	},
	"martin": {
		"title": "Heads, Every Time",
		"question": "Every evening one coin lands in the springs' wishing pool, and every coin lands heads. Martin, who doesn't believe in luck, can't sleep.",
		"solved": "Heads, Every Time",
		"clues": [
			{"ctx": "date", "from": 0, "note": "Forty-one coins in the wishing pool, all heads. Martin did the odds twice.", "steps": [
				["n", "By the wishing pool at the springs, Martin kneels on the warm tiles with his sleeves rolled, counting coins through the water."],
				["s", "neutral", "Forty-one coins. All heads. Do you know the odds of forty-one heads? About one in two trillion. I did it twice. I'd do it a third time, but my soul can't take it."],
				["y", "Maybe it's lucky water."],
				["s", "flustered", "Don't. Don't say lucky in front of me. I'm a priest. I'll have to forgive you."]]},
			{"ctx": "rest", "from": 1, "note": "One coin a night, at dusk, thrown underarm by someone who has thrown a great many coins.", "steps": [
				["n", "You talk Martin into an early night, on condition that you sit by the pool with him first. At dusk one coin drops in from the walkway above. Heads."],
				["s", "dozing", "One a night. At dusk. Thrown underarm. Somebody who's thrown a lot of coins and doesn't need to show off. I know that wrist. I grew up around that wrist."]]},
			{"ctx": "night", "from": 2, "note": "A two-headed coin, like the jar behind the bar in his father's house. For wishing, never betting.", "steps": [
				["s", "bright", "I fished one out. Don't tell the resort. Look. Heads. And on the other side... heads. A two-headed coin. A cheat's coin."],
				["s", "neutral", "My father's house kept a jar of these behind the bar. Never to bet with. To wish with. He said a wish is the only bet you're allowed to rig."]]},
			{"ctx": "help", "from": 3, "note": "The old barkeeper shuffles one-handed, the way only one house ever taught it.", "steps": [
				["n", "Martin's evening of listening finds him at the resort bar, where the old barkeeper shuffles a deck one-handed while polishing a glass with the other."],
				["s", "flustered", "That shuffle. That's a house shuffle. Only one house taught it that way. I've seen two people do it, and one of them was me."]]},
		],
		"reveal": [
			["n", "At dusk Martin waits on the walkway above the pool, with you and a cup of cocoa he forgets to drink. The old barkeeper arrives, coin in hand, and stops."],
			["s", "neutral", "Evening. That's a two-headed coin. And that's my father's shuffle you've been doing at the bar."],
			["n", "The barkeeper squints, then laughs, a big cracked laugh that bounces off the springs. 'Little Martin. You counted the cards at eight and told everyone to go home.'"],
			["s", "flustered", "I did. I was terrible for business."],
			["n", "'Best thing in that house,' says the barkeeper. 'Your father kept wishing coins for the regulars. One wish each, a sure thing. I took the jar when I retired. One a night. Somebody ought to.'"],
			["s", "neutral", "What do you wish for?"],
			["n", "'Good weather for the guests.' He points at the sky. It is, as it has been all week, perfect."],
			["c", [
				["'Can Martin throw one tonight?'", 1, [
					["s", "bright", "Me? I don't... oh. Underarm. Like this. ...Heads. Obviously heads. That's the point. That's the whole beautiful point."]]],
				["'Can we throw one together?'", 1, [
					["s", "flustered", "Together. One coin, two wishes. The odds are... no. I'm not doing the odds. For once in my life I'm not doing the odds."]]]]],
			["s", "bright", "I've solved it and I feel cheated. Wonderful. Best I've felt in years."],
		],
		"beat": [
			["s", "neutral", "The barkeeper sent a coin with both our names on it. Heads on both sides. I keep it in my pocket next to the bell."],
			["s", "bright", "I don't believe in luck. I believe in sure things. That coin's a sure thing. So are you."],
		],
	},
	"clem": {
		"title": "The Door Behind the Ice Chest",
		"question": "Behind the ice chest in the old bathhouse bar there's a small door that goes down. Clem keeps looking at it. Clem never looks at doors.",
		"solved": "A Door That Stops",
		"clues": [
			{"ctx": "date", "from": 0, "note": "A low green door behind the ice chest, and a draught going down. Mum's rule: not after dark.", "steps": [
				["n", "The old bathhouse bar, after hours. Clem has borrowed it, naturally. Behind the ice chest is a low door painted the same green as the wall, as if it hoped nobody would mention it."],
				["s", "neutral", "There's a door. Behind the ice. And it goes down, I can tell from the draught. Every inn I know has a door that goes down."],
				["s", "bright", "Don't worry, I'm not opening it. Mum's rule: no cellars after dark. Mum had a lot of rules. That one she underlined."]]},
			{"ctx": "rest", "from": 1, "note": "Old chalk tally marks on the door: somebody kept a board here before Clem.", "steps": [
				["n", "You walk Clem back from the bar early. Passing the ice chest, she stops. On the green door, faint and old, are chalk marks. Tally marks. A whole column."],
				["s", "flustered", "Chalk. Somebody kept a board on a door. That's either a very lonely barkeep or a very good one. I can't tell which in this light."]]},
			{"ctx": "night", "from": 3, "note": "The door is warm as a teapot and smells of boiled eggs: the springs run behind it.", "steps": [
				["s", "neutral", "The door's warm. I touched it today. In daylight, I'm not daft. Warm like a teapot. And it smells of eggs. Not rotten. Boiled. Seaside eggs."],
				["y", "That's the springs. Sulphur."],
				["s", "bright", "So my spooky cellar is a kettle. That's the least haunted thing I've ever heard. I'm almost disappointed. Almost."]]},
			{"ctx": "help", "from": 4, "note": "A key under the counter, tagged SIX in faded chalk.", "steps": [
				["n", "In the middle of the rush at the bathhouse bar, Clem finds a key on a nail under the counter. Its tag says SIX in faded chalk."],
				["s", "bright", "Six. Table six. Every bar in the world has a table six with a problem. Ours leaks. This one's got a key."]]},
		],
		"reveal": [
			["n", "Before the evening starts, Clem drags you to the bathhouse bar in broad daylight, holding the key up like a trophy."],
			["s", "neutral", "Daylight. Mum's rule. I'm not breaking it. I'm keeping it very loudly."],
			["n", "The key turns. Nine stone steps go down into warm air and stop at a little room, where spring water runs along a channel in the floor and fogs the lamp."],
			["n", "On the wall hangs a chalkboard. At the top, in old capitals: JOKES THAT WORKED. One long column of marks, and at the bottom a single joke, written out in full."],
			["s", "flustered", "It's the goose joke. It's Mum's goose joke. Different words, same goose. Somebody down here told it, and it got... forty-one marks."],
			["s", "bright", "There's a cellar in the world where the goose joke works. I've found the one room that laughs."],
			["c", [
				["Pick up the chalk and give the board one more mark", 1, [
					["s", "flustered", "Forty-two. Oh, you menace. Forty-two. Mum would've charged you innkeeper's tax for that."]]],
				["Tell her a new joke, right there in the warm", 1, [
					["n", "It is a terrible joke. The steam takes it, and the old board seems to wait."],
					["s", "bright", "...One mark. One. Because I'm generous and it's warm down here."]]]]],
			["s", "neutral", "Mum's stair at home goes further than this one. I don't go down it. That's fine. This one stops. I like a door that stops."],
			["n", "She locks up, hangs the key back on its nail, and chalks on the outside of the door, under the old marks: DAYTIME ONLY. GOOD ROOM."],
		],
		"beat": [
			["s", "bright", "I wrote to Hedda about the cellar with the board. She wrote back: 'Good. Daytime only.' Underlined. She's met Mum's rules."],
			["n", "Somewhere under a bathhouse bar on Halcyon Shore, the goose joke stands at forty-two."],
		],
	},
	"delia": {
		"title": "The Card Between Rye and Twist",
		"question": "Rosa's recipe tin goes everywhere with Delia, in Rosa's order. One card has always been missing. Delia has never known which.",
		"solved": "On Loan to the Sea",
		"clues": [
			{"ctx": "help", "from": 0, "note": "A gap in Rosa's tin between RYE and TWIST. Rosa said 'that one's on loan'.", "steps": [
				["n", "The resort kitchen before dawn. Delia has set out Rosa's recipe tin on the counter, in Rosa's order, and is frowning at a gap between RYE and TWIST."],
				["s", "neutral", "There's always been a gap here. Since I was twelve. Rosa said 'that one's on loan'. I thought she meant to Dot. Dot says she's never borrowed anything except my good whisk."]]},
			{"ctx": "date", "from": 1, "note": "The resort's salt rolls taste like Rosa's, with the end crust left thick.", "steps": [
				["n", "On the promenade you buy two salt-topped rolls from the resort bakery's window. Delia takes one bite and stops walking."],
				["s", "flustered", "That's a Rosa roll. With salt on. The crumb, the lean, the end crust left thick for people you like. Who taught a seaside bakery to do that?"]]},
			{"ctx": "night", "from": 2, "note": "Rosa came to the seaside once 'for her knees', and called her oven 'the sea' ever after.", "steps": [
				["s", "neutral", "I remembered something today. Rosa went to the seaside once, before my time. 'For her knees,' she said. She came back with very good knees and a new name for the oven. She called it 'the sea'."],
				["s", "bright", "When it ran hot she'd say 'the sea's in a mood'. I thought it was nonsense. Rosa liked nonsense, if it had flour on."]]},
			{"ctx": "rest", "from": 3, "note": "Rosa in the old guest book: 'Left a card with the cook, took one of hers. A fair swap.'", "steps": [
				["n", "You talk Delia into an early night. In the lobby she leafs through the resort's old guest book, and stops at a page gone soft with years."],
				["s", "flustered", "That's her hand. 'Rosa, Dimwick. Knees much better. Left a card with the cook, took one of hers. A fair swap.' ...A swap. It was never lost. It was traded."]]},
		],
		"reveal": [
			["n", "Before anything else this evening, Delia knocks on the resort kitchen door with the tin under her arm and a face like a loaf that might not rise."],
			["n", "The cook is a tiny woman with a sailor's forearms. Pinned above her oven, brown at the edges, is a card in Rosa's hand: SALT ROLLS. Under it, another hand: LESS SALT. Under that, Rosa's again: MORE."],
			["s", "bright", "She argued with you! On your own card! On your own wall! That's so her."],
			["n", "'Every summer for years,' says the cook. 'She'd write MORE and post it back. I kept her card, she kept mine. Where's mine got to, then?'"],
			["s", "neutral", "...It's in the tin. Under S. She filed your card under S for Sea. I never read it. I thought S was for scones."],
			["c", [
				["'Bake them both, hers and the cook's, side by side'", 1, [
					["s", "bright", "A bake-off. On holiday. With an expert. That's the best bad idea anyone's had. Warm water, not hot. Don't wake the yeast angry."]]],
				["'Write your own line on her card'", 1, [
					["n", "Under Rosa's MORE, Delia writes, very small: 'Both. Lopsided. Loved.' The cook reads it and nods, as if it settles a long case."]]]]],
			["n", "The two of them bake until the kitchen windows steam. Rosa's rolls come out salty; the cook's come out sensible. Delia gives you an end crust from each."],
			["s", "neutral", "She wasn't lost to me here. She was on loan. She'd like that. She always wanted a second opinion on the salt."],
		],
		"beat": [
			["s", "bright", "The cook's card lives under S now. S for Sea. I clipped a note to it: 'Rosa's friend. Ask her about the salt.' So whoever has the tin next knows to argue."],
			["n", "On Delia's counter there is always a salt roll, end crust thick, for people she likes."],
		],
	},
	"charlotte": {
		"title": "Pool Three Runs Warm",
		"question": "The resort swears pool three has a new hot vent. It only ever seems to run warm when Charlotte is in it.",
		"solved": "Warm When She's Happy",
		"clues": [
			{"ctx": "date", "from": 0, "note": "Pool three is 'very warm today'. The resort blames a new vent. Charlotte agrees too fast.", "steps": [
				["n", "At the springs, the attendant has chalked a notice by pool three: CAUTION, VERY WARM TODAY, NEW VENT? Charlotte, in it up to her chin, glares at the notice."],
				["s", "flustered", "It's a vent. Obviously. Springs have vents. Nothing to do with anyone. Stop looking at me like that, you're making it warmer. I mean, it's warm."]]},
			{"ctx": "night", "from": 1, "note": "Normal with a book. Four degrees up when she thought about you.", "steps": [
				["s", "neutral", "Pool three's thermometer is my nemesis. I sat in it with a book and it read normal. I sat in it thinking about you and it went up four degrees."],
				["s", "flustered", "That's a coincidence. A scientific one. Don't write it down."]]},
			{"ctx": "help", "from": 2, "note": "Her small flame works first time by the cold plunge. The heat is coming from her.", "steps": [
				["n", "Charlotte practises her small flame by the cold plunge pool, on purpose, so whatever goes wrong lands in cold water first. The flame comes up small and steady on the first try."],
				["s", "bright", "It's small! On purpose! By the cold one! ...Which means the springs aren't making me hot-headed. It's the other way round. I'm making the springs hot-headed."]]},
			{"ctx": "rest", "from": 4, "note": "The attendant's log: every warm day says 'Guest in orange. Laughing.'", "steps": [
				["n", "You walk her back early. The attendant's logbook lies open by the springs. Every warm day in it has the same note in the margin: 'Guest in orange. Laughing.'"],
				["s", "flustered", "'Laughing.' They wrote down when I was laughing. They've been keeping a jar on me. A whole page of 'Charlotte, misc.'"]]},
		],
		"reveal": [
			["n", "Before the evening, Charlotte marches to the attendant's hut with the logbook, the thermometer and her beret on very straight, ready to confess."],
			["s", "neutral", "It's me. The vent is me. My feelings leak as heat. They always have. Your pool three has been running on... on someone having a nice time."],
			["n", "The attendant, an unbothered man with a moustache like a broom, consults the log. 'Warmest day this season: sixty-one minutes, pool three. Guests loved it.'"],
			["s", "flustered", "That was when you told me the toaster story. I laughed until I hiccupped. The whole pool hiccupped."],
			["n", "'So,' says the attendant. 'Can you do that again? The older guests like it for their shoulders.'"],
			["s", "bright", "...They want me back. Not small. Not on purpose. Just me, in a pool, having a nice time with you, at a useful temperature."],
			["c", [
				["'You be the vent. I'll handle the toaster stories'", 1, [
					["s", "flustered", "That's a terrible job offer. I accept. Bring the long version."]]],
				["Get into pool three with her, right now", 1, [
					["n", "Pool three climbs a cheerful two degrees. Somewhere an older guest sighs with deep, shoulder-level gratitude."]]]]],
			["n", "The attendant chalks a new sign: POOL THREE, WARM WHEN CHARLOTTE'S HAPPY. Charlotte stands in front of it so nobody can read it, which makes the pool warmer."],
		],
		"beat": [
			["s", "neutral", "The attendant sends a card at the change of season. 'Pool three misses you both.' I keep it in the new jar. It's labelled 'Charlotte, nice things'."],
			["n", "Wherever she sits with you, the room runs a few degrees warmer. Nobody has ever complained."],
		],
	},
	"mara": {
		"title": "Who Keeps Moving Gerald?",
		"question": "Mara brought Gerald the Third, her festival bear, on holiday. Every day he turns up somewhere new around the resort. She didn't move him.",
		"solved": "Sit Where the Bear Sits",
		"clues": [
			{"ctx": "date", "from": 0, "note": "Gerald the Third, found in the lifeguard's chair with a whistle.", "steps": [
				["n", "On the beach, the lifeguard's tall chair has a new lifeguard: a stuffed bear in a sun hat, with a whistle round his neck. Mara stops dead."],
				["s", "flustered", "That's Gerald. Gerald the Third. He was on my pillow this morning! Who put him up there? Who gave him a whistle? He can't swim! He's FULL OF BEANS."]]},
			{"ctx": "help", "from": 1, "note": "Nadir's last letter: 'Say hello to the bear.' Underlined twice. She never told him.", "steps": [
				["n", "You help Mara with her letter to Nadir on the hotel terrace. She reads his last one out loud first, lips moving, and frowns at the end."],
				["s", "neutral", "'P.S. Say hello to the bear.' He underlined 'bear'. Twice. I never told him I brought the bear. ...How does he know about the bear?"]]},
			{"ctx": "night", "from": 2, "note": "A note pinned to Gerald on the rock-pool bench: 'Sit here. Twenty minutes.' Nadir's underlines.", "steps": [
				["s", "neutral", "Gerald was on the bench by the rock pools today. With a note pinned on: 'Sit here. Twenty minutes.' Two straight lines under 'twenty'."],
				["s", "bright", "That's not a prank. That's a Nadir. Nobody else underlines like they're building a fence."]]},
			{"ctx": "rest", "from": 3, "note": "The towel attendant has a list of tomorrow's bear spots, and a letter from Nadir.", "steps": [
				["n", "You walk her back early. At the towel desk the attendant is writing tomorrow's list in a tidy hand: 'Bear: sun deck. Bear: hammock. Bear: end of the pier.' He sees you and freezes."],
				["s", "flustered", "You! You're the bear mover! ...And that's a letter from my brother on your desk. With my name on it."]]},
		],
		"reveal": [
			["n", "Before the evening starts, the towel attendant, cornered and very polite, hands over the letter. Mara reads it standing up, then sits down without noticing she has."],
			["s", "neutral", "'Mara. We stopped here last month. Good place. You won't sit still in it unless something makes you. I paid the towel man in pie. He'll put the bear somewhere quiet each day. Sit where the bear sits.'"],
			["s", "flustered", "He made me a map. Out of a bear. My brother made me a resting map out of my own bear."],
			["n", "The attendant's list ends with one more spot: 'End of the pier. Last one. Bring the one she writes about.'"],
			["y", "'The one she writes about'?"],
			["s", "flustered", "...I may have mentioned you. In every letter. With underlines. He's not the only one who underlines."],
			["n", "Gerald is waiting at the end of the pier, sun hat on, facing the sea. The bench has room for exactly two people and one bear."],
			["c", [
				["Sit with her. Twenty minutes", 1, [
					["s", "neutral", "Twenty minutes. ...Twenty-one, with you. I'm telling him twenty-one. He'll underline it."]]],
				["Hold her hand so she can't get up and hit anything", 1, [
					["s", "bright", "Ha! Cheating. That's fine. I'll allow it. Gerald saw nothing."]]]]],
			["n", "She sits the whole time. The sea does the hitting, for once. Afterwards she writes Nadir a postcard on her knee: 'FOUND THE BEAR. SAT. (PROPERLY.)' Underlined twice."],
		],
		"beat": [
			["s", "bright", "Nadir wrote back. Three lines this time. 'Good. Properly. Bring them home sometime.' Three underlines. From him that's practically a hug."],
			["n", "Gerald the Third keeps his sun hat on all year, on her pillow."],
		],
	},
}
