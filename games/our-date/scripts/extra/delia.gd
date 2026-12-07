extends RefCounted
## Delia (24), keeps the Half-Batch Bakery on the Square in Dimwick, Rosa's before her. Aboard the Contrary for shore leave
## while Dot minds the shop ("second pair of hands", unbearable about it). She has taken over the galley oven before dawn.
## Canon: rectornero/starchasers story/talk/dw_delia.txt, dw_heart_delia_*, dw_batch_1/2, dw_unfade_delia_*, halcyon_delia,
## dw_lantern_delia, dw_dome_delia, story/mail/dw_mail_delia_*. Canon age 24 (Nero confirmed; "twelve years at that table" from twelve).
## Running jokes kept from canon: "over, under, breathe", "lopsided, loved", the end crust is for people you like, half loaves left and
## quarter loaves right, Rosa's "broken" scales, the LESS SUGAR / MORE recipe card and the Annual Oven, warm water not hot (hot wakes
## the yeast up angry), the oven that runs four degrees cold, Zephir calculating the oven and being wrong, bakers go to bed at seven,
## the wheat pin, Hedda saying nothing loudly, the backwards D on the dough scraper, "I'm a loaf! I'm rising!".
## Rosa is a warm memory here, never a wound: Delia is already back at Rosa's table when she comes aboard.

const DATES := [
	{"title": "No second rise", "steps": [
		["n", "Halcyon Shore, a whole afternoon. Delia has never been to a beach. She has a straw hat she holds on with one hand, and she is buttering a bun from her pocket with a shell."],
		["s", "bright", "Hedda put a bun in every pocket. Every pocket. I've found six. I keep finding them."],
		["s", "neutral", "Everything here tastes of salt. Even the air. Rosa always said salt crusts are for amateurs. I'm going to try one anyway."],
		["c", [
			["Offer to teach her to float", 2, [
				["s", "neutral", "Float. On purpose. In the sea. Which moves."],
				["n", "Waist-deep, she grips your arms like a rolling pin, then lets go one finger at a time, lies back, and the sea holds her up."],
				["s", "bright", "It's like proving! I'm a loaf! I'm rising!"]]],
			["Lie down on the towel beside her and say nothing", 1, [
				["n", "You lie side by side, her hat over her face, and let the sea do all the work."],
				["s", "neutral", "This is the longest I've gone without thinking about bread since I was twelve. ...I've just thought about bread. Never mind."]]],
			["Ask if she'd rather go back to the ship and bake", 0, [
				["s", "neutral", "Yes. No. ...No. Ask me again in an hour. Don't ask me again in an hour."]]]]],
		["n", "Late afternoon. She is asleep on her front on the towel, completely and gloriously asleep. She has never slept in the afternoon in her life."],
		["s", "dozing", "...Is it four? It's four. The second rise."],
		["y", "There's no second rise. You're on holiday."],
		["s", "dozing", "No second rise. ...Say it again. It's the nicest thing anyone's ever said to me."],
		["c", [
			["Say it again, slowly", 2, [
				["y", "No. Second. Rise."],
				["s", "flustered", "...Oh, you're good at this. You're much better at this than at plaiting."],
				["n", "She pulls you down onto the towel by your sleeve and goes straight back to sleep, holding on."]]],
			["Tip her hat back over her face and let her sleep", 1, [
				["s", "dozing", "Mm. Thank you. Wake me for the sunset. Don't wake me for the sunset."]]],
			["Tell her she's burning", 0, [
				["s", "neutral", "I'm a burnt end. Rosa would have saved me for someone she liked. ...Fine. Shade."]]]]],
		["s", "bright", "I'm pink. I'm completely pink. Next week I want another evening where nothing at all needs turning out of a tin."]]},
	{"title": "The Annual Oven", "steps": [
		["n", "A wet evening in harbour. Delia is at the galley table with Rosa's recipe tin open and a notebook, copying the cards out in her own hand and arguing with every line."],
		["s", "neutral", "I'm writing them all down. Every recipe. And the arguments. The arguments are the best part. Look."],
		["n", "She holds up the card for lamp buns. Two hands have written on it: a big loopy one, and a small careful one that has crossed things out and put LESS SUGAR in the margin. The big hand has crossed that out and written MORE."],
		["s", "bright", "I was twelve. I thought I knew better. We had that fight every Lantern Night after. We called it the Annual Oven. You're going to have to pick a side."],
		["c", [
			["Take Rosa's side: MORE", 2, [
				["s", "flustered", "Traitor! Twelve years, and the first person I show it to votes for the card!"],
				["s", "bright", "...She'd have loved you. She'd have given you a whole tray and made you eat it in front of me."]]],
			["Take Delia's side: LESS", 1, [
				["s", "bright", "Thank you. Finally. I've been outvoted by a recipe card since I was twelve."]]],
			["Say you don't mind either way", 0, [
				["s", "neutral", "Everybody minds about sugar. They just haven't been asked properly. Pick a side."]]]]],
		["s", "neutral", "After the fight, we'd make up by baking something ridiculous. That was the rule. One year it was a loaf shaped like the mill. It came out shaped like a cushion."],
		["c", [
			["Bake a loaf shaped like the Contrary", 2, [
				["n", "You build the Contrary out of dough: hull, engines, a little bridge window pressed in with a thumb. In the oven it slumps, gently, into the shape of a sleeping cat."],
				["s", "bright", "It's perfect. It's the Contrary having a lie-down. We're keeping it. We're never eating it."]]],
			["Bake the Interstellar Pigeon", 1, [
				["s", "bright", "It looks furious. That's accurate. That's a very accurate bread pigeon."]]],
			["Eat a pinch of the raw dough", 0, [
				["s", "neutral", "That's a crime in four villages. ...Give me a pinch."]]]]],
		["n", "She writes something new at the bottom of the lamp bun card, small and careful, and covers it with her hand when you lean over."],
		["s", "flustered", "Next week. The galley, after everyone's gone to bed. I've got a whole batch to do, and I don't want to do it by myself."]]},
]

const EPILOGUE := {"title": "Again tomorrow", "steps": [
	["n", "Weeks later. Delia's bunk has a shelf of recipe tins in Rosa's order, a wheat pin on a saucer, and Rosa's apron on the hook beside your jacket. It's a little long on her. She's stopped taking it up."],
	["s", "dozing", "It's four. I'm not getting up. I've decided. The dough can rise on its own. The dough is a grown-up."],
	["y", "You said that yesterday."],
	["s", "dozing", "Don't be clever at four. ...All right. I'm getting up. Then I'm coming back. That's the new rule. Up at four, back by five."],
	["c", [
		["Hold on to her for one more minute", 2, [
			["n", "One minute becomes four. She counts them out loud against your shoulder and gets the numbers wrong on purpose."],
			["s", "flustered", "Four minutes. The dough won't notice. The dough will absolutely notice. Don't let go."]]],
		["Get up with her and put the kettle on", 1, [
			["s", "bright", "You made the tea wrong. You always make it wrong. It's my favourite cup of the day."]]],
		["Ask what she's baking today", 0, [
			["s", "neutral", "Morning rolls. With a star pressed in one of them. You'll know which."]]]]],
	["s", "neutral", "Dot wrote. She says the shop's fine, she sold forty on Saturday, and the scales have been 'broken' for six children and one very small dog."],
	["s", "bright", "Hedda says to bring you home for an end crust. Hedda says nothing else. Loudly. Over three pages."],
	["n", "At four the galley oven goes on. At five, as promised, Delia comes back to bed with flour on her nose and two rolls in a napkin, and one of them has a star."]]}

const NOTES_NEW := [
	"Still finding sand in the flour bin. Still pink. Still hearing 'no second rise'. Say it again some time. — D.",
	"The lamp bun card has a new line at the bottom. You're not allowed to read it yet. It's about sugar. It isn't about sugar. — D.",
	"Up at four. Back by five. The roll with the star is under the cloth. Don't let Mara see it. — D.",
]

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Roll up your sleeves and offer to knead": "bold",
	"Ask why she's up at four on her holiday": "tender",
	"Ask what Rosa's mistakes tasted like": "tender",
	"Ask who's minding the bakery": "playful",
	"Ask her to do one alone, so you can watch her hands": "bold",
	"Ask why Rosa said 'breathe'": "tender",
	"Tell her it's ugly, but it's yours, and you want it baked": "playful",
	"Ask if it'll be all right": "tender",
	"Point, carefully, at one small warm star": "tender",
	"Admit you've no idea": "playful",
	"Take it, and tell her you know what it means": "bold",
	"Break it in half and give her the bigger half": "tender",
	"Offer to teach her to float": "bold",
	"Lie down on the towel beside her and say nothing": "tender",
	"Say it again, slowly": "tender",
	"Tip her hat back over her face and let her sleep": "playful",
	"Take Rosa's side: MORE": "playful",
	"Take Delia's side: LESS": "tender",
	"Bake a loaf shaped like the Contrary": "playful",
	"Bake the Interstellar Pigeon": "playful",
	"Hold on to her for one more minute": "bold",
	"Get up with her and put the kettle on": "tender",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "The fortieth bun", "steps": [
	["n", "The last night of shore leave. Halcyon Shore, two moons, and Delia sitting on a crate with a basket of lamp buns, giving them out to anyone who passes, the way Rosa used to on Lantern Night."],
	["s", "bright", "Hedda! ...No, that's not Hedda. That's Martin. One for you anyway, Martin. Don't bless it, just eat it."],
	["n", "She runs out before the end of the jetty, and laughs about it."],
	["s", "bright", "Rosa always ran out too. She said it meant she'd baked the right amount."],
	["s", "neutral", "I wondered, you know. If this was going to be something else. I kept checking it, like an oven. Out loud. It kept coming out the same. Warm, and good, and a friend at four in the morning."],
	["c", [
		["Tell her you wondered too, and this feels right", 1, [
			["s", "neutral", "It does, doesn't it. Not half of something. A whole thing. Just a different loaf."]]],
		["Promise to come to Dimwick for the end crusts", 1, [
			["s", "bright", "Deal. I'll save them in a bag. It's a big bag. Don't look in the bag."]]],
		["Ask for one more lesson", 0, [
			["s", "flustered", "You've had nine. You're still terrible. ...Come back and be terrible at my table. That's the lesson."]]]]],
	["s", "neutral", "Here. Hold out your hand."],
	["n", "She presses something into your palm: a little wooden dough scraper, worn thin as a leaf, with a D carved in one corner. Under it, fainter, is a first try where the D faces the wrong way."],
	["s", "bright", "Rosa carved it for my first day and got the D backwards. Promise me something. Ask for the recipe while they're still here to argue about it. Every recipe. Every person."],
	["n", "You promise. She gives the very last half-bun to the Interstellar Pigeon, who accepts it as tribute and leaves without a word."],
	["s", "bright", "Over, under, breathe, {name}. And come back for the end crust."],
]}
const FRIENDS_NAME := "The Backwards D"

## Kissed her goodnight by the oven instead of staying.
const NOT_YET := "Floury Goodnight"

## The morning after, flavoured by how you played her all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "The End Crust", "steps": [
		["n", "Four o'clock comes and goes. Delia doesn't get up. She lies on her side, wide awake, listening to the galley oven not being on."],
		["s", "neutral", "Twelve years I've been the first one up. Every morning. I wanted to know what this was like. Just once."],
		["y", "And?"],
		["s", "flustered", "It's warm. It's very quiet. There's somebody here. ...I don't know what to do with my hands."],
		["n", "She solves that by putting one of them in yours, and leaving it there."],
		["s", "neutral", "When we get up, the end crust's yours. Of everything. Every loaf, from now on. That's not a joke. Rosa never joked about the end crust."]]},
	"bold": {"name": "Overproofed", "steps": [
		["n", "At four she reaches for her apron. You pull her back down by the ties."],
		["s", "flustered", "Oh. Right. The dough. ...The dough can wait. The dough will overproof. I don't care. I have never in my life not cared about dough."],
		["s", "bright", "Look at me not caring. Rosa would be scandalised. Rosa would be delighted. Both."],
		["n", "When you finally get to the galley, the dough has risen right over the edge of the bowl, across the counter, and is making a serious attempt on the kettle."],
		["s", "bright", "It escaped! It's never escaped before! I'm putting it in the window. There isn't a window. I'm putting it in the porthole."],
		["n", "Mara comes in for breakfast, looks at the counter, looks at the two of you, and says, very kindly, that nobody is going to ask."]]},
	"playful": {"name": "Four Degrees of Cat", "steps": [
		["n", "You wake at six to the smell of baking and a galley full of very strange shapes. Delia has made breakfast. Delia has made the crew."],
		["s", "bright", "That's Wilhelm. That's Clem, with a little chalk mark in sesame seeds. That's the Captain, he's on duty, so he's small."],
		["y", "Why do they all look like cats?"],
		["s", "flustered", "I don't know! Everything I bake on this ship comes out as a cat! It's the oven! It runs four degrees of cat!"],
		["n", "You eat Wilhelm. She eats you, or a bun that is meant to be you, which also looks like a cat, and she says it's the best likeness yet."],
		["s", "bright", "New rule. Every morning after, something ridiculous. Rosa's rule, my oven. ...Our oven. Pass the butter, cat."]]},
}

## Needs shown on her card. The first two are shared by everyone; the last two are hers.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "One morning she isn't the first one up. In twelve years there hasn't been one."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "You across the table from her, then your hands under hers in the dough."},
	{"key": "batch", "label": "The batch", "shared": false, "blurb": "A whole batch, not half: forty of something warm, and people to give them to."},
	{"key": "table", "label": "Rosa's table", "shared": false, "blurb": "A floured table with people all round it. Rosa never baked alone, and Delia shouldn't have to."},
]

## Evening care scenes. "help" raises the batch and Rosa's table; "rest" sends her to bed and you home early.
const CARE := {
	"help": {"title": "The first batch", "steps": [
		["n", "The galley before dawn. Delia has promised the whole crew breakfast, and the whole crew has turned up to help, which is worse."],
		["s", "bright", "Laura, you're measuring. Zephir, you're on the oven. Charlotte, you're... Charlotte's asleep on the flour sack. Fine. Charlotte's a shelf."],
		["n", "Zephir calculates the oven heat and is wrong. Laura measures everything twice and writes it down. Charlotte, asleep, is used to rest the trays on and doesn't notice."],
		["c", [
			["Take the other end of the table and knead with her", 1, [
				["s", "neutral", "Heel of the hand. ...Look at you. That's nearly right. That's very nearly right."],
				["n", "Across the long table, the two of you fall into the same rhythm without trying, and Delia stops calling out instructions and starts humming."]]],
			["Keep the trays moving so she never has to leave the table", 1, [
				["s", "bright", "You're good at this. Quiet good. Rosa always said a bakery is two pairs of hands, and one of them carries the trays."]]],
			["Steal a warm roll off the first tray", 0, [
				["s", "flustered", "Thief! ...That's the end one. The end ones are for people you like. Keep it. Don't tell Mara."]]]]],
		["n", "By six there are forty of them, golden, a full batch, and every seat at the long table is taken. Delia stands at the head of it in Rosa's apron and doesn't sit down until everyone has one."],
		["s", "neutral", "This is what a table's for. Not one person in a back room at four in the morning. A whole lot of people arguing about butter."],
		["s", "flustered", "...Thank you for filling it. Sit down. Not there, that's Mara's elbow. There."]]},
	"rest": {"title": "Go to bed, baker", "steps": [
		["n", "Early evening. Delia is standing at the galley counter with a rolling pin in her hands, fast asleep. On her feet. Like a very determined horse."],
		["s", "dozing", "I'm awake. I'm listening. I'm doing tomorrow's dough. ...Is it tomorrow?"],
		["y", "It's seven. Bakers go to bed at seven. You told me."],
		["c", [
			["Take the rolling pin out of her hands", 1, [
				["s", "flustered", "That's my... fine. You can have it. Don't roll anything. You'll roll it angry."]]],
			["Tell her you'll set the dough to prove", 1, [
				["s", "bright", "You'd prove my dough? Cloth over the bowl. Warm, not hot. Tuck it in like it's a person. ...Thank you."]]],
			["Let her lean on you for a minute", 0, [
				["n", "She tips sideways onto your shoulder, rolling pin and all, and is asleep before she's finished tipping."],
				["s", "dozing", "Two minutes. Then the dough. Then bed. ...Then bed."]]]]],
		["s", "neutral", "Rosa used to send me up at seven. She'd say 'go', out loud, like I was an oven. I'd forgotten anybody could say it to me."],
		["n", "You walk her to her bunk. At the door she turns round and says it back to you, very seriously, as if you were the one asleep on your feet."],
		["s", "flustered", "Go. ...You gave up a whole evening so a baker could sleep. That's going in the recipe tin. Under 'keep'."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "Her bunk door. Through the gap you can see one lamp, which she has clearly moved three times, and a shelf of recipe tins in a very particular order."],
	["s", "flustered", "I tidied. I put the tins in alphabetical order. Then I put them back in Rosa's order, because alphabetical felt like lying."],
	["y", "You don't have to tidy for me."],
	["s", "flustered", "I know. I needed something to do with my hands. ...Come in. Mind the creaky bit. That bit creaks too. It's a ship. Everything creaks."],
	["n", "She holds the door open, and then remembers she's allowed to let go of it."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "You hear the galley oven door at four. At five Delia comes back, in your cardigan, with two warm rolls in a napkin, and climbs back under the blanket."],
		["s", "bright", "Second rise. Forty minutes. I'm spending them here."],
		["s", "flustered", "...There's flour on your pillow. I don't know how. I washed. I always wash. Flour finds a way."],
	],
	[
		["n", "There is a perfect floury handprint on the back of your shirt, right between the shoulder blades. Delia is looking at it with enormous professional pride."],
		["s", "bright", "That's a good print. Even pressure. Rosa would have framed it."],
		["s", "flustered", "Don't wear that one to breakfast. Wear that one to breakfast. No. Yes. I can't decide. Kiss me while I decide."],
	],
	[
		["n", "Grey early light through the porthole. Delia fell asleep last night halfway through a sentence about rye, and has woken up to finish it."],
		["s", "dozing", "...and that's why you never rush a rye. Where was I?"],
		["y", "About eight hours ago."],
		["s", "dozing", "Oh. Good. I didn't miss anything, then. ...Did I? Did I miss anything? Don't tell me. Tell me later."],
	],
	[
		["n", "Delia is sitting up, patting the shelf, the pillow, the blanket, her own head. The wheat pin is missing."],
		["s", "flustered", "I put it on the shelf. I always put it on the shelf. I put it there like it might mind. Where is it?"],
		["n", "It's in your hair. Nobody remembers how. She takes it back very slowly, and doesn't move her hand away afterwards."],
		["s", "bright", "Keep it there a minute longer. It suits you. Everything of mine suits you. That's very unfair."],
	],
	[
		["n", "You wake because Delia has sat bolt upright. It is light. Properly light. The clock says half past six."],
		["s", "flustered", "I slept past four. I've never slept past four. Twelve years! The dough! The shop! The..."],
		["s", "neutral", "...Dot has the shop. Clem has the galley. Nobody needs me till... nobody needs me."],
		["s", "bright", "Nobody needs me! Come here. Don't tell Dot. She'll put it on a sign."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "She yawns into her mug and apologises to it. 'I'd fall asleep at seven, mid-sentence, about rye. Let me have one early night first.'",
	"closeness": "'I'd like to ask you in. I'd like a whole evening of you across the table first, though. Hands in the dough. I've missed your terrible hands.'",
	"batch": "'I've only made half a batch all week. Old habit. I'd lie awake thinking about the other half. Help me bake a whole one first?'",
	"table": "'I've been at the little side counter all week, on my own. Rosa never baked alone. Fill the table with me first, then ask me again.'",
	"hearts": "'I like you. A lot. We're only on the first rise, though. Give it a bit longer. Good things don't hurry, and the bread can tell.'",
}

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "Her bunk, under the galley. A narrow bed, a shelf of recipe tins, and Delia sitting on the very edge of it with her hands in her lap, because there is nothing left in the room to tidy."],
		["s", "neutral", "I'm not good at this part. The asking. I can ask Hedda for a cup of sugar and the mill for credit. This is different."],
		["s", "flustered", "This is asking for something I can't give back if I've got it wrong."],
		["c", [
			["Tell her she doesn't have to ask. You're staying", 0, [
				["s", "neutral", "...Oh. Oh, good. I had a whole speech. It had a bit about yeast."],
				["s", "bright", "I'll save it for the morning. You'll love the bit about yeast."]]],
			["Ask what she wants, in her own words", 0, [
				["s", "neutral", "I want you to stay tonight. Here. Not for a cup of chamomile. For us."],
				["s", "flustered", "I want to wake up and not be the first one up, for once. I want to know what that's like. With you."]]]]],
		["n", "She takes the wheat pin out of her hair and sets it on the shelf by the tins, very carefully, as if it might mind."],
		["s", "flustered", "Stay, {name}. Over, under... I always forget that bit when it matters. Breathe. Stay."],
	],
	[
		["n", "The galley at four in the morning, oven ticking as it warms. Delia is sitting on the long table, which Rosa would never have allowed, with a mug in both hands."],
		["s", "neutral", "Can I tell you about Rosa? Not the sad bit. There isn't really a sad bit. There's just a bit where she's not here, and all the rest."],
		["s", "bright", "She was loud. She had flour in her eyebrows from five in the morning to bedtime. She sang the lamp song wrong on purpose to make me correct her. She gave away everything except the people."],
		["c", [
			["Ask how Rosa met her wife", 0, [
				["s", "bright", "Over a loaf! Of course over a loaf. She waited eleven years to tell her. Eleven years of the best bread in the Reach and not one word."],
				["s", "neutral", "She always said it was eleven years too long. She said it to me so often I thought it was a recipe."]]],
			["Ask what Rosa would have made of you", 0, [
				["s", "flustered", "She'd have saved you the end crust and pretended she was cross about it. She'd have told you I was twelve once and ate her mistakes. She'd have liked you a lot."]]]]],
		["s", "neutral", "So I'm not waiting eleven years. I'm not even waiting till the second rise. Stay, {name}? I'd like her in the room tonight. She'd approve. Loudly."],
		["n", "She hops down off the table, turns the oven to low, and takes your hand on the way out, still warm from the mug."],
	],
	[
		["n", "Her bunk. On the shelf by the tins, under a cloth, a single morning roll, already shaped, waiting for the oven."],
		["s", "neutral", "I want to start something. A small thing. Every morning after you stay, the first roll gets a star pressed in the middle. Just one."],
		["y", "What's it for?"],
		["s", "flustered", "So you know who made it. Even in the dark. And so I know it was a morning after. I'll never count them. Bakers count everything. I won't count these."],
		["c", [
			["Press tonight's star yourself", 0, [
				["n", "You press a thumb into the middle of the roll. It comes out a little lopsided. She looks at it as if it's the best bread she has ever seen."],
				["s", "flustered", "Lopsided. Loved. ...Oh, that one's going to be mine. You can have tomorrow's."]]],
			["Promise something back", 0, [
				["y", "I'll eat the end crust. Every loaf. Every time. Even the burnt ones."],
				["s", "flustered", "...That's a vow, you know. In a bakery, if you say it over the end crust, it counts. In a bunk it counts double."]]]]],
		["s", "dozing", "Then it's settled. Stay, {name}. Tonight, and all the mornings I'm not counting."],
		["n", "She tucks the cloth back over the roll the way she'd tuck in a person, and turns the lamp down."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "Her bunk, late. Somewhere along the way you stopped knocking. She puts the kettle on when she hears your step; you hang your jacket on the hook next to Rosa's apron."],
		["s", "bright", "I've started a recipe card. Of you. Listen. 'One {name}. Knocks twice, then stopped knocking. Takes tea wrong. Steals the blanket, then says I'm cold.'"],
		["s", "flustered", "'Warm, not hot. Hot wakes them up angry.' ...That last line was Rosa's. It fits you, though."],
		["c", [
			["Ask to write one of her", 0, [
				["y", "'One Delia. Up at four. Hums at the oven. Says sorry to her mug.'"],
				["s", "flustered", "I do not say sorry to my mug. ...I said sorry to my mug this morning. I'll stop. I won't stop."]]],
			["Ask where she keeps the card", 0, [
				["s", "bright", "In Rosa's tin. Between the lamp buns and the rye. That's the best place in the tin. Nobody gets that place."]]]]],
		["s", "neutral", "I've watched people's hands across a counter my whole life. Nobody ever watched mine back. You did, the first week. I didn't know I'd been waiting."],
		["n", "You stay. The kettle clicks off on its own. Nobody gets up for it; nobody needs to."],
	],
	[
		["n", "The galley before breakfast. On the long table someone has left a note on top of the bread bin: 'FOR THE TWO OF YOU. WE CAN SMELL THE CINNAMON FROM THE ENGINE ROOM. — M.'"],
		["s", "bright", "Mara. Of course Mara. And Clem's put a little mark on her board with both our initials under it. And Wilhelm asked me which roll was yours, so he wouldn't take it by mistake."],
		["y", "What did you tell him?"],
		["c", [
			["Write both your names on the bread bin, in flour", 0, [
				["s", "flustered", "In flour. Where everyone can see. That's how Rosa did it, you know. She put it in the window."],
				["s", "bright", "...Leave it. Let them see. Let Hedda hear about it in a letter and say nothing, loudly."]]],
			["Leave Mara a roll with a star on it", 0, [
				["s", "bright", "She'll know exactly what it means. She'll tell the whole ship. With hand gestures. ...Good."]]]]],
		["s", "neutral", "I've belonged to a whole town's breakfast since I was twelve. I never minded. I've just never been one person's before. Out loud. In front of Mara."],
		["n", "She takes your hand on the way out of the galley and doesn't let go of it in the corridor, where anyone could see. Everyone does. You stay."],
	],
	[
		["n", "Her bunk, very late. Delia is lying on her back looking at the ceiling, and she hasn't mentioned bread for ten whole minutes. That's how you know."],
		["s", "neutral", "Can I tell you a small, silly thing? Promise you won't laugh. You can smile. Smiling's allowed."],
		["y", "I promise. Tell me."],
		["s", "flustered", "Sometimes I think people only like me for the bread. That if I stopped baking, the shop would just be a girl standing behind a counter, and everybody would politely go somewhere else."],
		["c", [
			["'I came at four for a glass of water. I stayed for you'", 0, [
				["s", "neutral", "...You did, didn't you. You didn't even get your water. I gave you a roll instead and you forgot all about it."]]],
			["'Then stop baking for a day and see who still sits with you'", 0, [
				["s", "bright", "You would. You'd sit there all day at an empty table, wouldn't you. ...That's a very good plan. That's a terrible plan. I'd last till noon."]]]]],
		["n", "The silly worry goes out of her like steam off a loaf. You stay, and for once she falls asleep before the lamp is out."],
	],
	[
		["n", "The Bridge, in the forty minutes of a second rise. Delia has a parcel in her lap, wrapped in a cloth, then in paper, then in another cloth, tied with a string she has clearly measured."],
		["s", "neutral", "You asked me once what I'd make for you to take with you. I said ship's biscuit. The hard kind. Lasts a year. Nobody loves it, everybody's glad of it."],
		["s", "bright", "Then I thought: no. Something with a star pressed in the middle. So you'd know who made it, even in the dark. The first nine looked like a hand. A very sad hand."],
		["c", [
			["Ask why she's thinking about the ship leaving", 0, [
				["s", "neutral", "Because I'm a baker. Everything I make leaves the shop. That's the point of making it. It doesn't mean it wasn't mine."],
				["s", "flustered", "And I'm not scared of you going places. I'm scared of being the kind of person who doesn't let you. ...I'm not. I'm just checking. Out loud. Rosa said you check your oven out loud. It hears you."]]],
			["Open it now and share it", 0, [
				["s", "bright", "It's for later! It's for the journey! ...It's still warm. Fine. Half. The house style."]]]]],
		["n", "She leans against your shoulder, the way dough settles. You stay, and the bread keeps, and so does she."],
	],
	[
		["n", "Her bunk. On your pillow sits a small card in a big loopy hand and a small careful one: Rosa's lamp bun recipe. LESS SUGAR. Crossed out. MORE."],
		["s", "flustered", "Before you say anything: I know it by heart. I've known it by heart since I was twelve. I just needed someone to keep it who'd argue with it properly."],
		["s", "neutral", "It's not a present. It's a loan. Indefinitely. That's a baker's word. It means 'forever, but I'll pretend I might want it back'."],
		["c", [
			["Put it in your breast pocket, right now", 0, [
				["s", "flustered", "Next to your heart. That's... that's very soppy. Rosa would have loved it. I'm not crying. It's the oven. There's no oven in here. It's the idea of an oven."]]],
			["Give her the thing you brought for her", 0, [
				["n", "You give her a small brass kitchen timer. On the back, in your worst handwriting, you've scratched one word: BREATHE."],
				["s", "flustered", "...Oh. Oh, that's not fair. I'm going to use it every morning and think of you every single time. That's the point, isn't it. That's very unfair. Thank you."]]]]],
		["n", "She sets the timer on the shelf next to the tins, where Rosa's things live, and turns the lamp down. You stay."],
	],
	[
		["n", "The galley after supper. A letter has come up in the post bag in neat round handwriting, and Delia is reading it out loud, doing the voice."],
		["s", "bright", "'Dear Delia. The shop is fine. I sold forty on Saturday. I plaited one by myself and it was lopsided and loved. Hedda says to bring your person home for an end crust.'"],
		["s", "flustered", "'Hedda also says nothing else. She said it for a long time. Love, Dot. P.S. I am still the second pair of hands. I have had a badge made.'"],
		["y", "She called me your person."],
		["c", [
			["'Tell them yes. I'll come and get up at four'", 0, [
				["s", "bright", "You'll be useless at four. Everyone's useless at four. I'll put you in charge of the kettle. Hedda will watch you make the tea wrong and say nothing, loudly."]]],
			["Ask what you should know before meeting Hedda", 0, [
				["s", "neutral", "Buy a loaf. Pay full price, she'll be watching. Don't compliment the scales. And hold my hand at the counter. She'll pretend not to look. She'll look."]]]]],
		["s", "neutral", "I've never brought anyone home to the bakery. Not round the back. Not to the table. Not once."],
		["n", "She tucks the letter into her apron pocket, next to the dough scraper. That night you stay, and she reads it once more under the lamp before she sleeps."],
	],
	[
		["n", "Her bunk, one lamp. The shelf of tins, the wheat pin on its saucer, the brass timer that says BREATHE. Delia isn't tidying, or talking about bread. She's just looking at you."],
		["s", "neutral", "I told you once I hadn't asked for the recipe yet. Of you. Of what this is. I've been putting it off, like a plait I didn't want to get wrong."],
		["s", "flustered", "So I'm asking. Properly. Out loud, so it hears me. What are we, {name}?"],
		["y", "What do you want us to be?"],
		["s", "neutral", "Not half of something. A whole batch. Somebody across the table every morning, wherever the table is. I don't have a word for that. I'd like us to find one together."],
		["c", [
			["'Over, under, breathe. Again tomorrow'", 0, [
				["s", "flustered", "...You're using Rosa's recipe against me. That's cheating. Keep it. Keep all of it."]]],
			["'Home. Wherever the oven is'", 0, [
				["s", "neutral", "Home. I've baked for a whole town's mornings and never thought somebody would carry one round for me. Turns out it fits on a ship. As long as you're on it."]]]]],
		["n", "She presses one small star into tomorrow's roll, tucks the cloth over it, and doesn't count it. You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "No Second Rise", "steps": [
		["n", "A year on. The galley oven goes on at six now, not four, and Dot has the shop on Mondays for good. She has had a second badge made."],
		["s", "dozing", "Morning. I didn't get up. I heard four o'clock go past and I said 'go' to it, out loud, like it was an oven. It went."],
		["n", "Mara runs the early kettle. Wilhelm brings the cups. Hedda, by letter, has declared it 'about time' and underlined it twice, and said nothing else, loudly."],
		["y", "You used to be up before the bread."],
		["s", "neutral", "I used to think if I stopped, nobody would get breakfast. You showed me the dough can wait an hour. The town can wait an hour. Tea first. Kiss second. Then, maybe, the oven."],
		["n", "You share slow mornings now: two mugs, one blanket, and a roll with a star in it that you split down the middle, lopsided."],
		["s", "dozing", "Five more minutes. No second rise. ...Say it again. It's still the nicest thing anyone's ever said to me."]]},
	"closeness": {"name": "The End Crust, Always", "steps": [
		["n", "A year on. Wherever Delia is baking, the Half-Batch, the Contrary's galley, an inn kitchen on Halcyon she has argued her way into, there's a place across the table from her that is always yours."],
		["s", "bright", "That's your side. Anyone else stands there, I give them a look. Rosa's look. It clears a table in two seconds."],
		["y", "Which morning was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The first one. Four o'clock. You came for water and I gave you a roll and you forgot what you came for."],
		["n", "She plaits with your hands under hers now, still, a year on, though yours have got rather good. She pretends they haven't, so she can keep doing it."],
		["s", "neutral", "All those years I thought being happy would be a big thing. Like Lantern Night. It isn't. It's somebody across the table. Every morning. Not saying anything."],
		["s", "bright", "The end crust's yours, {name}. Of every loaf. Forever. Rosa never joked about the end crust, and neither do I."]]},
	"intimacy": {"name": "A Star Every Morning", "steps": [
		["n", "A year on. Every morning after a night together, the first roll out of the oven has a small star pressed in the middle. Nobody has ever counted them. The crew have stopped asking whose they are."],
		["s", "flustered", "Wilhelm asked why one roll always has a star. I said 'quality control'. He nodded very slowly and walked away. He knows. He's always known."],
		["n", "Nights are her favourite part of the day now: the lamp she leaves lit, the wheat pin on its saucer, the timer that says BREATHE, and nobody getting up for anything until four."],
		["y", "You've never counted the stars."],
		["s", "neutral", "Never once. Bakers count everything. Flour, eggs, minutes, coppers. Not these. I couldn't tell you how many. Only that I'd make every one again."],
		["s", "dozing", "Mornings are my second favourite. Four o'clock, the oven, then back by five, and you, warm, and flour on the pillow again somehow."],
		["n", "She still forgets to breathe when you kiss her. She has stopped pretending it's anything to do with the bread."],
		["s", "flustered", "Over, under, breathe, {name}. Every recipe I write now ends the same way. It just says 'stay'."]]},
	"own": {"name": "Two Ovens, One Table", "steps": [
		["n", "A year on. When the Contrary is in port at Dimwick, Delia keeps the Half-Batch with Dot. When it's out, she keeps the galley oven, which the crew now call the Quarter-Batch, out of love. Both make forty. Both tables are always full."],
		["s", "bright", "Full batches, every day! Whole loaves aren't a rumour any more. They're a fact. I've had a sign made. Dot's jealous of the sign."],
		["y", "And Rosa's recipes?"],
		["s", "flustered", "All written down. Every card. And every argument, in the margins, both hands. Charlotte's learned the plait. Mara's learned the plait and broken a rolling pin. Laura's copied the whole tin, twice."],
		["n", "You keep the recipe card for lamp buns in your breast pocket, LESS SUGAR, MORE. Every Lantern Night the two of you have the Annual Oven about it, and then bake something ridiculous."],
		["s", "neutral", "I thought I'd spend my life at one table in a back room. Turns out I can keep two, and people at both of them, as long as somebody's carrying the trays."],
		["s", "bright", "Partners, {name}. At the oven, on the ship, and at Rosa's table, side by side. That's not a recipe. That's just how it is."]]},
}

## Story needs: the care activity that also raises intimacy for her, and by how much. Delia, over food and early mornings.
const INTIMACY_WAY := {"help": 8, "date": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending. No coda follows it.
const PLAIN_ENDING := {"name": "Tuesday Bread", "steps": [
	["n", "A year on. The oven goes on at five, a compromise nobody wanted and everybody likes. The batches come out at about three-quarters. Rosa's table is mostly full. Delia gets mostly enough sleep."],
	["s", "neutral", "It was a good year. Not a Lantern Night year. A Tuesday-bread year. Good crumb, nothing to write on a card."],
	["y", "What would Rosa have said?"],
	["s", "bright", "'Fine. Eat it.' That's what she said about Tuesday bread. It was nearly the highest praise she had. ...Pass the end crust."],
	["n", "You pass the end crust. It is a perfectly good end crust."]]}

## After the story ending: the need you gave least, which she handled her own contrary way. Never guilt, always a payoff.
const CONTRARY_CODAS := {
	"rest": {"name": "Proving", "steps": [
		["n", "One more thing. Nobody ever sent Delia to bed at seven, so she worked out her own arrangement with the dough."],
		["s", "neutral", "Dough has to rest, or it's tough. Everybody knows that. And you can't leave dough resting on its own. That's just rude."],
		["n", "So every afternoon, when the loaves go under the cloth for their second rise, Delia goes under a blanket on the flour sacks beside them, for exactly as long as they take."],
		["s", "dozing", "Shh. We're proving. Both of us. Come back in forty minutes."],
		["n", "It turns out the bread rises better when nobody lifts the cloth every five minutes to check on it. So does Delia. Dot has written PROVING, DO NOT DISTURB on a card and propped it against her boots."],
		["s", "bright", "Best bread I've made in years. Rosa used to doze by the oven too. I thought she was keeping an eye on the bread. She was keeping an eye on herself."]]},
	"closeness": {"name": "Special Delivery", "steps": [
		["n", "One more thing. You never did spend many mornings across the table from her. So Delia started bringing the table to you, one end crust at a time."],
		["n", "Day one: an end crust in a cloth, outside your door. Day two: on your pillow. Day three: in your coat pocket, still warm, which raises questions."],
		["y", "Delia. How did you get into my coat?"],
		["s", "flustered", "Bakers are up at four. Everyone else is asleep at four. It isn't a skill. It's just timing."],
		["n", "By the second week the crust comes with butter. By the third it comes with Delia, sitting on the end of your bunk with two mugs, saying she was just passing."],
		["s", "bright", "The end crust's for people you like. I like you. You're very hard to give bread to, so I kept getting closer. ...Budge up."]]},
	"own": {"name": "Half a Batch, On Purpose", "steps": [
		["n", "One more thing. You never once helped her bake a whole batch. So Delia stopped trying. She bakes twenty, on purpose, and has put a sign on the galley door: HALF-BATCH. SHARE, OR ELSE."],
		["s", "bright", "Twenty rolls. Forty people. I'm a baker, not a mathematician. Zephir is a mathematician. Zephir's been wrong about it twice."],
		["n", "Nobody can take a whole roll and walk off with it. You have to find someone to split it with, and sit down, and argue about who got the bigger half. By six the long table is full every morning, and louder than it has ever been."],
		["y", "So half a batch filled the table."],
		["s", "neutral", "Maybe that's why Rosa called it the Half-Batch. I never asked her. I've decided it was."],
		["s", "flustered", "Lopsided, loved. You get half of mine. The bigger half. Don't tell Mara."]]},
	"intimacy": {"name": "Overnight Rise", "steps": [
		["n", "One more thing. You never quite stayed the night as often as either of you meant to. Delia, who plans everything twelve hours ahead, decided to plan this too."],
		["n", "One evening there's a single roll on your plate at supper, unbaked, with a small star already pressed into the middle."],
		["s", "neutral", "That's tomorrow's breakfast. It needs to prove overnight. In my bunk. Where it's warm."],
		["y", "The roll does?"],
		["s", "flustered", "The roll. Yes. Obviously the roll. ...And you. Bakers plan ahead, {name}. Dough tonight, bread in the morning. That's the whole trade."],
		["n", "Mara chokes on her tea. Wilhelm pats her on the back and studies the ceiling with great interest."],
		["n", "The next morning the first roll out of the oven has a star in it. Delia sings the lamp song while it bakes, and doesn't get a single word wrong."]]},
}
