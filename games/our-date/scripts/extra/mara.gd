extends RefCounted
## Mara (26), the Contrary's bruiser. Hits things until they're sorry; is learning to sit still.
## Canon: rectornero/starchasers story/bond/mara_romance_1..8, mara_friend_1..4, story/talk/mara.txt, sn_st_mara.txt.
## Age 26 confirmed by Nero (7 Dec, 18:49 UTC). Brother Nadir (he) travels with the hero's party and writes two straight lines.
## Running jokes kept from canon: Gerald the sandbag (and Gerald the Third, the festival bear), twenty minutes still
## (twenty-one with you), Nadir's underlines, "too much" vs "a lot", walking up to everyone, look at their hands first,
## she asks before she kisses, four sugars, the pie-eating ribbon, the galley toaster on her list, Gerald's Gym.
## Her room in the UI: the training deck after lights-out. Dates mode only; in crew evenings she is a friend.

const DATES := [
	{"title": "Lantern Night", "steps": [
		["n", "Dimwick lights its lanterns for the season. Mara has already won a goldfish, a stuffed bear the size of a small crewman, and the strongman bell three times. The bell man has asked her, politely, to stop."],
		["n", "She's in a dress in her colours, sleeves tied back 'for safety', which means for punching."],
		["s", "bright", "I won you a bear! He's enormous! He's called Gerald the Third! Hold him! He's yours now, that's how bears work!"],
		["y", "What happened to Gerald the Second?"],
		["s", "flustered", "Sandcastle. Halcyon. The tide. We don't talk about it."],
		["s", "flustered", "I'm being very loud. It's because I'm in a dress, at a festival, with you, and if I stop being loud I'll have to think about that."],
		["c", [
			["Find somewhere quiet, away from the drums", 2, [
				["n", "The far end of the canal bridge, past the last stall. She sits on the rail with the bear in her lap and goes still, the way she's been practising."],
				["s", "neutral", "...Oh. The lanterns sound different from here. Like they're breathing."]]],
			["'Win me one more thing. Then sit'", 1, [
				["n", "Ring toss. She is terrible at it. The stallholder gives her a tin ring out of pity, and she puts it on your finger without thinking, and then thinks, and goes scarlet."],
				["s", "flustered", "It's a festival ring. It's tin. Don't read anything into it. Read a little bit into it."]]],
			["Ask the bell man how many times she really rang it", 0, [
				["s", "bright", "Five. He says three. He's protecting the bell. I respect that. Somebody has to."]]]]],
		["n", "She writes a wish on a paper boat, tongue between her teeth, and sends it down the canal with a shove that very nearly sinks it."],
		["s", "neutral", "I wished for Nadir to see me like this. Not loud-happy. This kind. The kind with a bear."],
		["n", "Then she turns round on the rail and looks at you, very seriously, the way she looks at a knot before she unties it."],
		["s", "flustered", "Can I ask you something? I always just do things. This one I want to ask first, so you get the chance to say no. Nobody ever gets a chance to say no to me. I'm too fast. ...Can I kiss you?"],
		["c", [
			["'Yes'", 2, [
				["n", "She does. It isn't loud at all. It's the quietest thing she's ever done; her hands shake a little and she laughs into it, and it's perfect."],
				["s", "bright", "I asked! I asked first! Somebody tell Nadir I asked first!"]]],
			["'You didn't have to ask. I'm glad you did'", 2, [
				["n", "She waits. You lean in. She meets you halfway, slowly, like a punch pulled at the last moment into something gentle."],
				["s", "flustered", "...Okay. Okay. I'm going to ask every time. That's my thing now. You've given me a thing."]]],
			["Turn Gerald the Third round first", 1, [
				["n", "You turn the bear to face the canal. She watches you do it with enormous respect, and then asks again. The answer is the same."],
				["s", "bright", "He's very young. He doesn't need to see that. ...I need to see that again, though. Later. Can I ask later?"]]]]],
		["s", "bright", "Loud at the stalls. Still on the bridge. With you, both are good. Same time next week? Bring the bear. He's coming everywhere now."]]},
	{"title": "Gerald's Gym", "steps": [
		["n", "Halcyon Shore, all afternoon. Mara has been in the sea since the shuttle doors opened, has made friends with two fishermen, a dog and a very large crab, and is now lying on her front on a towel with her chin on her fists."],
		["s", "bright", "The crab can do a handstand. He did it before you got here. He won't do it now. He's shy with new people."],
		["s", "neutral", "Can I tell you a plan? A real one. With numbers. Laura helped with the numbers. Laura cried a little at the numbers, but supportively."],
		["s", "neutral", "When the ship's done with me: a gym. A small one. There's a warehouse in Dimwick with a leaky roof that I've already been to look at twice. Bags, mats, a kettle. For people who get told they're too much."],
		["s", "bright", "They hit things till they feel better, and then they sit still under the bag with someone for twenty minutes. That's the whole programme. I'm calling it Gerald's Gym. Nadir will hate it."],
		["c", [
			["'I'll be the someone. Professional sitter'", 2, [
				["s", "bright", "Professional sitter! You'd be the best! You'd fall asleep on the bench and the regulars would draw on your face!"],
				["y", "That's the job."],
				["s", "flustered", "...You said that like you meant it. Like you'd be there. In Dimwick. With the roof."]]],
			["Ask to see the numbers", 1, [
				["n", "She digs a folded napkin out of her bag. One side is a floor plan. The other is a column of sums with a small heart drawn next to the rent."],
				["s", "flustered", "The heart's because the rent is very high and I needed to feel something nice about it."]]],
			["'What if it doesn't work?'", 0, [
				["s", "neutral", "Then I'll have a warehouse full of sandbags and a lot of new friends. I've had worse Tuesdays."]]]]],
		["n", "The sun goes down behind the rocks. She rolls onto her back and doesn't say anything for a long time, which is new, and you don't either, which isn't."],
		["s", "neutral", "Twenty minutes. I counted. That's the first time I've done twenty without trying."],
		["c", [
			["'Go for twenty-one'", 2, [
				["s", "bright", "With you? I'd go for an hour. Okay, forty minutes. Okay, twenty-one. Let's not get carried away."]]],
			["Take her hand and say nothing", 1, [
				["n", "She holds it in both of hers, carefully, like something that matters, and counts the next minute in her head. You can see her lips moving."]]],
			["'You were fidgeting for most of it'", 0, [
				["s", "flustered", "I was not! My foot was. My foot isn't me. My foot has never sat still in its life."]]]]],
		["s", "flustered", "Next week I'd like to ask you something. A big thing. I'm going to practise on Gerald all week, so if you hear me asking a sandbag something serious, mind your own business."]]},
]

const EPILOGUE := {"title": "Home after", "steps": [
	["n", "Weeks later. Mara's cabin has become your cabin. More medals than ever, the pie-eating ribbon pinned up as proudly as the rest, Gerald the Third on the shelf, and one new thing over the bunk: two pairs of hand-wraps, hers and yours, on the same hook."],
	["s", "dozing", "Morning. I've decided something. No push-ups before coffee. It's a new rule. I'm a new woman."],
	["y", "You did forty before I woke up yesterday."],
	["s", "dozing", "Yesterday's woman was a fool. Come back here."],
	["n", "She rolls over, props her chin on her fist on your chest, and looks at you the way she looks at a knot she's about to untie."],
	["s", "bright", "House rules. One: loud out there, quiet in here. Two: if I come home with a bruise, you get to say 'I told you so' once, and then you make tea. Three: you get the side by the wall. Forever. That's not a joke. I don't do jokes before coffee."],
	["c", [
		["Rule four: a kiss before the coffee", 2, [
			["s", "flustered", "Can I? ...See? I'm very good at rule four. Passed. Unanimously. Gerald the Third abstained."]]],
		["'Rule four: Gerald the Third sleeps on the shelf'", 1, [
			["s", "bright", "He's a very small bear and you're a very big coward. ...Fine. The shelf. He can watch the door. That's his job now."]]],
		["'I'll need that in writing'", 0, [
			["s", "neutral", "I'll put it in the letter to Nadir. Then it's official. Everything's official once Nadir's underlined it."]]]]],
	["s", "neutral", "Nadir wrote back, by the way. Two lines, perfectly straight."],
	["s", "flustered", "'Glad. Bring them to dinner.' ...He underlined 'glad'. Nadir has never once underlined a nice word in his life."],
	["n", "At eight the training deck opens itself. At half past, Mara opens it properly, still in her socks, and Gerald gets a good morning and nothing else."]]}

const NOTES_NEW := [
	"Gerald the Third is on my pillow. He's keeping your side warm. He's doing a terrible job. Come and do it properly. — Mara",
	"Found the napkin with the sums. Somebody drew a second heart next to the rent. It was you. I'm framing the napkin. — Mara",
	"Gone to train. Coffee's on the shelf, four sugars, you'll hate it. Nadir says hello. One line. That means he means it. — Mara",
]

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Sit down under the bag with her": "tender",
	"Ask what comes back when she stops": "tender",
	"Say hello to Gerald, properly": "playful",
	"Ask who else has a name": "playful",
	"'You don't need his scale. You're on this ship's'": "tender",
	"Ask what he's like": "tender",
	"Ask what's on the page under her arm": "bold",
	"Offer a line for the letter: 'She trains properly. I've watched'": "playful",
	"'Keep walking up to people. I'll walk with you'": "bold",
	"'Walk up to people. Look at their hands first'": "tender",
	"'You're a lot. That's not the same as too much'": "tender",
	"'Then I'll hold the can. You hold the oranges'": "playful",
	"Find somewhere quiet, away from the drums": "tender",
	"'Win me one more thing. Then sit'": "playful",
	"'Yes'": "bold",
	"'You didn't have to ask. I'm glad you did'": "tender",
	"Turn Gerald the Third round first": "playful",
	"'I'll be the someone. Professional sitter'": "bold",
	"Ask to see the numbers": "tender",
	"'Go for twenty-one'": "playful",
	"Take her hand and say nothing": "tender",
	"Rule four: a kiss before the coffee": "bold",
	"'Rule four: Gerald the Third sleeps on the shelf'": "playful",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "Sparring partners", "steps": [
	["n", "The last night of shore leave. Halcyon Shore, two moons, and Mara sitting on an upturned crate with two pairs of gloves in her lap and Gerald the Third wedged under one arm."],
	["s", "bright", "I brought gloves! Last night of leave, last round. I'll go easy. I won't go easy."],
	["n", "You spar on the sand: badly on your side, beautifully on hers. She teaches you to fall again. You fall perfectly. She gives it ten out of ten."],
	["s", "neutral", "I wondered, you know. If this was going to turn into something else. I sat still with it for twenty whole minutes. It kept coming out the same. Best friend. The kind who isn't a sandbag."],
	["c", [
		["'Best friend who isn't a sandbag. That's a high honour'", 1, [
			["s", "bright", "The highest! There's only two of you! You and Charlotte! She doesn't know about the category. Don't tell her. She'll get competitive. Quietly."]]],
		["'I wondered too. I think this is right'", 1, [
			["s", "neutral", "Me too. It doesn't feel like losing a round. It feels like finding a sparring partner. Those are rarer. Ask Gerald."]]],
		["Ask for a rematch on the other thing", 0, [
			["s", "flustered", "No rematches on feelings! That's the rule! ...I just made it up. It's still the rule."]]]]],
	["s", "neutral", "Here. Hold out your hands."],
	["n", "She wraps your hands, slowly and properly, the way Nadir taught her, and writes your name on the inside of the wrap in pen so you'll always know whose they are."],
	["s", "bright", "Now you're on the wall. Properly. Write to me every port. I'll write back four pages. Three about the ship. One about how you eat."],
	["n", "You stay on the crate till the second moon goes down. She counts the minutes out loud. She gets to twenty-one and keeps going."],
	["s", "bright", "Same time next leave. Bring your hands. I'll bring the gloves."],
]}
const FRIENDS_NAME := "Best Friend Who Isn't a Sandbag"

## Kissed her goodnight at the hatch instead of staying.
const NOT_YET := "She Asked First"

## The morning after, flavoured by how you played her all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "Twenty-Two Minutes", "steps": [
		["n", "She doesn't get up. She puts both mugs on the shelf, gets back under the blanket and lies very still, her head on your shoulder and one hand flat on your chest, as if she's checking you're there."],
		["s", "neutral", "Shh. I'm practising. Twenty minutes. With you it's easy. That's suspicious. That's very suspicious."],
		["n", "Down the corridor someone is hitting something, steadily. It isn't her. For once it isn't her."],
		["s", "neutral", "I used to think the quiet was where everything I hadn't said was waiting for me. It's not. It's just quiet. With you in it, it's... roomy."],
		["y", "Twenty minutes."],
		["s", "dozing", "Twenty-two. I counted. Don't move. I'm going for twenty-three."]]},
	"bold": {"name": "Gerald Saw Nothing", "steps": [
		["n", "You take both mugs off her, put them on the shelf, and pull her back down by the front of her pajama top."],
		["s", "flustered", "Oh! Right. Coffee's... postponed. Indefinitely. Good. Coffee was a stupid idea."],
		["s", "bright", "You know that's the first time anyone's ever been faster than me? I'm going to have to train harder."],
		["n", "At some point the training schedule gets knocked off its pin and lands face down. Nobody picks it up for quite a while."],
		["s", "dozing", "Gerald's still got the towel over his head. Leave it. He's had a big night. He saw nothing. He's a professional."],
		["n", "Mara turns up to breakfast very late, humming, and eats four bowls of porridge sitting down. The crew decides not to ask."]]},
	"playful": {"name": "Gerald the Fourth", "steps": [
		["n", "A sharp tap at the porthole. The Interstellar Pigeon is sitting on the outside ledge, looking in, deeply unimpressed."],
		["s", "bright", "Who's that? Is that the Pigeon? He's very round. He's exactly the right shape. ...That's Gerald the Fourth."],
		["y", "That's the ship's mascot."],
		["s", "bright", "Not any more. He's on the list. Between Sir the toaster and you. You'll have to budge up."],
		["n", "You spend the morning naming everything in the cabin. The lamp is Doris. The kettle is Small Doris. Your left boot, after a vote, is the Foreman."],
		["s", "flustered", "Next leave we name the whole ship. Every bolt. You do port side, I do starboard. Loser carries Gerald to Dimwick."],
		["n", "The Pigeon taps once more and leaves. Mara waves it off like a dear old friend. It does not wave back. It never does."]]},
}

## Needs shown on her card. The first two are shared by everyone; the last two are hers.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "A morning that doesn't start with forty push-ups and a weight dropped on her foot."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "You on the mat beside her when the bag stops swinging."},
	{"key": "still", "label": "Still minutes", "shared": false, "blurb": "Twenty minutes with nothing to hit. Twenty-one, with you there."},
	{"key": "letters", "label": "Letters to Nadir", "shared": false, "blurb": "News worth four pages to her brother, and his two straight lines back."},
]

## Evening care scenes. "help" raises still minutes and letters; "rest" sends her to bed and you home early.
const CARE := {
	"help": {"title": "Open mat", "steps": [
		["n", "The training deck, evening. Mara is teaching Charlotte and Aria how to fall without hurting themselves, which mostly involves Mara falling over a great deal, very happily."],
		["s", "bright", "Grab a mat! You're next! Chin down, arms out, slap the floor. The floor's your friend. The floor's always there for you."],
		["n", "You fall. Badly. Charlotte falls perfectly and then pretends she meant to have a lie-down."],
		["c", [
			["Fall again, worse, so Charlotte laughs", 1, [
				["s", "bright", "Ha! Look at her! She's laughing out loud! Charlotte hasn't laughed out loud since the engine ward! That's going in the letter."]]],
			["Hold the bag while she shows the stance", 1, [
				["s", "neutral", "Feet here. Weight there. Now you're a wall. ...You're good at being a wall. Quiet good. I notice."]]],
			["Sit on the bench and watch", 0, [
				["n", "She catches you watching, loses her footing on purpose, and falls the long way round so you'll laugh. You do."],
				["s", "flustered", "That was a technical fall. Very advanced. Stop smiling. Don't stop smiling."]]]]],
		["n", "When the others have gone, she sits at the end of the bench with a pen and four blank pages."],
		["s", "neutral", "Help me write to Nadir? I never know what to put. Everything I'm proud of sounds like showing off. Everything else sounds like I'm not eating."],
		["n", "You write it together: the open mat, Charlotte laughing, the stance. She reads the finished page out loud twice, then sits with it, very still, for a long time."],
		["s", "bright", "...That was twenty minutes. I wasn't even trying. You're cheating somehow. Keep cheating."]]},
	"rest": {"title": "Wraps off", "steps": [
		["n", "The training deck, very late. Mara is unwinding her hand-wraps so slowly that she's been on the same wrist for five minutes, and her eyes keep closing halfway round."],
		["s", "neutral", "I'm fine. I'm doing a cool-down. This is what cool-downs look like. They're very slow. That's the point of them."],
		["y", "You've been on that wrist since I came in."],
		["c", [
			["Unwind the wraps for her", 1, [
				["n", "You take her hand and unwind the wrap, turn by turn. She watches you do it as though nobody has ever done it before."],
				["s", "flustered", "Nadir used to do that. Before fights and after. ...You're slower than him. Slower's nice."]]],
			["'Bed. I'll put Gerald to sleep'", 1, [
				["s", "bright", "You'll put Gerald to... okay. Okay, yes. He likes the towel over his head. And a pat. Not a punch. A pat."]]],
			["Sit with her till she's done", 0, [
				["n", "She tips sideways onto your shoulder with half a wrap still on, and for a whole minute she doesn't say anything at all."],
				["s", "dozing", "Don't tell anyone I ran out of loud. I'll get more in the morning."]]]]],
		["s", "dozing", "You're very bossy when you're kind. Nadir's like that. Aria's like that. I seem to collect you."],
		["n", "You walk her to her cabin. At the hatch she tries to look like someone who'd do one more round of push-ups. She does not manage it."],
		["s", "flustered", "Going home early? For me? ...That's going on the wall. Top of the wall. Above the pie ribbon."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "Her cabin hatch. She has one hand on the frame and the other balled up in her sleeve, and she isn't opening the hatch or saying anything, which, for Mara, is a lot."],
	["s", "flustered", "I was going to say something loud here. A joke. Anything. It's gone. It's never gone."],
	["y", "You don't need it."],
	["s", "flustered", "No loud. Just me. ...That's terrifying. I'm asking anyway. Stay? I always ask. It's my thing."],
	["n", "She opens the hatch, remembers she meant to be cool about it, and then forgets again."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "Morning. Mara is sitting cross-legged at the end of the bunk with two mugs, and she has already put four sugars in yours."],
		["s", "bright", "You looked like a four-sugar person. You looked tired. Four sugars fixes tired. That's science. That's my science."],
		["s", "flustered", "...Also, you talk in your sleep. You said 'twenty-one'. I think you were counting with me."],
	],
	[
		["n", "You wake to the sound of very quiet push-ups. Mara is on the floor, counting under her breath, trying so hard not to make noise that she has invented a whole new kind of noise."],
		["s", "neutral", "Thirty-eight. Thirty-nine. Don't look. I'm being quiet."],
		["y", "You're grunting."],
		["s", "flustered", "Quietly! I'm grunting quietly! Forty. Done. Come here. I'm sweaty. I don't care."],
	],
	[
		["n", "Grey early light. Mara is lying on her back, wide awake and perfectly still, looking at the ceiling."],
		["s", "neutral", "I'm practising. Nineteen minutes. You moved at twelve, but I'm allowing it."],
		["s", "bright", "It's easy with you here. The quiet doesn't feel like waiting for something. It just feels like morning."],
	],
	[
		["n", "Her hair ribbon is tied round your wrist. Neither of you remembers how. She looks at it, extremely pleased with herself."],
		["s", "bright", "That's a wrap. A very small wrap. Means you're mine for the day. Anyone tries to spar with you, they'll have me to answer to."],
		["s", "flustered", "That came out wrong. That came out exactly right. Can I kiss you before I say anything else?"],
	],
	[
		["n", "You wake because Mara is writing, very small, on a scrap of paper resting on your chest. You are being used as a desk."],
		["s", "neutral", "Don't move. Letter to Nadir. P.S."],
		["y", "What does the P.S. say?"],
		["s", "flustered", "'I'm happy. The boring kind.' Then 'don't underline that'. He's going to underline it. ...Go back to sleep, desk."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "She yawns in the middle of a sentence and doesn't notice. 'I'd fall asleep on you. Mid-kiss. Lovingly. Let me get one proper night's sleep first. One. I hear they're nice.'",
	"closeness": "'I want to ask you in. I'd like a whole evening of you first, though. On the mat. Talking. Not talking. I've missed you sitting next to me.'",
	"still": "She can't stop bouncing on her toes. 'Everything's loud in my head this week. I want to be still for you, properly. Sit with me under Gerald first? Twenty minutes. Then I'll ask.'",
	"letters": "She keeps checking the post bag. 'Nothing from Nadir in weeks, and I haven't written either. Help me write him something good first? Then I'm all here. Not half on a page.'",
	"hearts": "'I like you. A lot. You're on the list, near the top. I'd like to know you a bit more before I ask. I always ask. I want to get the asking right.'",
}

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "Her cabin, for the first time. It's small and full of things she's won: a dented trophy, three medals, and a ribbon from a pie-eating contest pinned up exactly as proudly as the rest."],
		["s", "flustered", "I tidied. You can tell, because you can see the floor. That's never happened. The floor's as surprised as you are."],
		["s", "neutral", "I'm going to take my wraps off now. I do it every night after training. It takes a minute, and I'm going to be nervous for the whole minute, and that's fine."],
		["c", [
			["Ask about the pie ribbon", 0, [
				["s", "bright", "Eleven pies. Dimwick summer fair. I was nineteen and I'd skipped lunch. The man who came second still sends me a card at New Year."],
				["n", "She's laughing, and the minute's gone, and so are the wraps, and she didn't notice either."]]],
			["Wait while she unwraps them, and don't say anything", 0, [
				["n", "She unwinds them slowly, turn by turn, lays them on the shelf, and laughs at herself under her breath the whole time."],
				["s", "neutral", "I keep wanting to say something funny. I don't think I need to. Do I need to?"],
				["y", "No."]]]]],
		["s", "flustered", "Okay. No funny. Just... stay, {name}. Stay with me tonight. I asked. You heard me ask."],
		["n", "She turns the lamp down, and then, very quietly, turns Gerald the Third to face the wall."],
	],
	[
		["n", "Her cabin, late. Mara is sitting on the bunk with her hands open on her knees, palms up, looking at them as if they belong to somebody she's still getting to know."],
		["s", "neutral", "You told me once to look at people's hands first. So. Here. These are mine. You might as well know what you're getting."],
		["s", "neutral", "That scar's from the dock crane. That one's a fence in Dimwick when I was fourteen; the fence won. The knuckles are Gerald's fault. All of them."],
		["c", [
			["Trace the scar from the crane", 0, [
				["s", "flustered", "Nobody's ever... that's the crane one. I fixed that crane. One hit, right place. It still works. So do I."]]],
			["Hold your own hands out next to hers", 0, [
				["n", "Your hands have fewer stories in them. She inspects them with great seriousness, turning them over and back again."],
				["s", "bright", "Soft. Very soft. You've never punched a fence. ...I like that one of us hasn't."]]]]],
		["s", "neutral", "Hands tell you everything. Mine say I hit things. I'd like them to say other things too. I think they're starting to."],
		["s", "flustered", "Stay, {name}? I'm asking with both hands."],
		["n", "She folds her fingers round yours, carefully, like something that matters, and doesn't let go."],
	],
	[
		["n", "Her cabin. A comb and a hair ribbon are laid out on the blanket, neatly, like kit before a fight."],
		["s", "neutral", "Nadir used to braid my hair before fights. Tight, so nobody could grab it. He'd say 'still' about a hundred times, and I never was."],
		["s", "flustered", "Nobody's done it since I came aboard. Aria did, a few times. Aria's lovely. It's not the same. ...Would you? Not for a fight. Just because."],
		["c", [
			["Braid it, slowly", 0, [
				["n", "You braid it slowly, the way she tells you, and she sits completely still for every minute of it. You don't say 'still' once. You don't need to."],
				["s", "bright", "That's a good braid. That's a REALLY good braid. It's a bit wonky. It's wonky in a brave way."]]],
			["Ask her to teach you, step by step", 0, [
				["s", "bright", "Ha! Okay. Three strands. Over, over, over. You're on the left one. No, your other left. ...You're terrible. Keep going."],
				["n", "It takes four goes. By the fourth she's laughing too much to sit still, and you've both stopped caring about the braid."]]]]],
		["s", "neutral", "I'll write and tell him someone braided my hair. He'll write back two lines. One will be 'Good.' The other one will be your name."],
		["s", "flustered", "Stay, {name}. Tonight. I'm going to keep asking. Every time. Even when you're bored of being asked."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "Her cabin, late. Somewhere along the way you stopped knocking. She puts the kettle on when she hears your step, four sugars already in your mug, which you've stopped arguing about."],
		["s", "bright", "I made a list. Of you. Top five. You sleep through everything. You say 'hm' like it's a whole sentence. You skip stones terribly. You never tell me to be quieter."],
		["y", "That's four."],
		["c", [
			["'What's number five?'", 0, [
				["s", "flustered", "The way you look at me when I'm being a lot. Like it isn't too much. ...There. Not a secret any more."]]],
			["Make a list of her, out loud", 0, [
				["y", "You name everything. You ask before you kiss me. You eat porridge standing up. You count out loud when you think nobody's listening."],
				["s", "flustered", "I don't count out loud! ...How long have you been listening?"]]]]],
		["s", "neutral", "I've spent my whole life making lists of who to look after. Nobody ever made one of me. I didn't know I'd been waiting for one."],
		["n", "The kettle clicks off by itself. Neither of you gets up for it. You stay."],
	],
	[
		["n", "The galley after hours. Charlotte has left two mugs on the counter with a note in very small, very neat handwriting: 'For you both. Please be quieter about it. Mostly her.'"],
		["s", "bright", "She knows! Charlotte knows! I didn't tell her! ...I told her a bit. I told her a lot. I told her on the training deck, loudly, while she was trying to read."],
		["s", "neutral", "She listened to all of it. Then she said 'good' and went back to her book. That's Charlotte for 'I'm so happy I might cry'."],
		["c", [
			["'Then let's thank her properly. Breakfast, all three of us'", 0, [
				["s", "bright", "Yes! I'll make porridge! She'll say it's too much porridge! It will be too much porridge!"]]],
			["Write 'thank you' under her note, from both of you", 0, [
				["s", "flustered", "Both of us. One note. Two names. That's very official. That's practically in the post to Nadir already."]]]]],
		["s", "neutral", "I've been everybody's, on this ship. Everybody's bruiser. Everybody's hug. I never minded. I've just never been one person's, out loud, in front of my best friend."],
		["n", "She holds your hand all the way down the corridor, where anyone could see. Wilhelm, coming the other way, looks very carefully at the ceiling. You stay."],
	],
	[
		["n", "Her cabin, very late. Mara is lying on her back with one knee up, rubbing it absently, and she hasn't said anything loud in ten whole minutes. That's how you know."],
		["s", "neutral", "Can I tell you a small, boring, grown-up thing? Promise not to be nice about it straight away."],
		["y", "I promise. Tell me."],
		["s", "flustered", "My knee clicks. It's twenty-six and it clicks like it's fifty. One day I won't be the fastest on this ship. Somebody will come aboard who hits harder. And then what am I? The loud one who used to be handy?"],
		["c", [
			["'Then you'll be the one who teaches them to fall'", 0, [
				["s", "bright", "...Gerald's Gym. Teaching. I'd be good at teaching. I'm patient. Don't laugh. I'm patient with everyone except me."]]],
			["'You were never just the fast one. You're the one who walks up to people'", 0, [
				["s", "neutral", "...Say it again. Quieter. ...Yeah. That's going on the wall. Top of the wall, above the medals."]]]]],
		["n", "The worry goes out of her like a bag that's finally stopped swinging. You stay, and for once she falls asleep first, the knee forgotten, one hand still round yours."],
	],
	[
		["n", "The training deck, on a slow afternoon. Mara has chalked a floor plan across the mats: bags here, a kettle there, a bench under a window marked SITTING."],
		["s", "bright", "Look! The warehouse in Dimwick. I wrote to the landlady. She says the roof only leaks 'in proper rain', which in Dimwick is Tuesdays. I can live with Tuesdays."],
		["s", "neutral", "I've done the bags, the mats, the kettle. There's one thing I haven't drawn. Where you go. I didn't want to draw you in without asking."],
		["c", [
			["Take the chalk and draw yourself on the bench marked SITTING", 0, [
				["s", "flustered", "Professional sitter. You remembered. ...You drew yourself with a cup of tea. Of course you did. It's perfect."]]],
			["'Put me by the door. I'll keep the book and do the sums'", 0, [
				["s", "bright", "The sums! Someone who does the sums! Laura will weep with relief. She's been doing my sums by letter. She sends them back with sad faces on."]]]]],
		["s", "neutral", "I used to think after the ship it'd just be me and a warehouse. A gym for people who are too much. Turns out I'd like someone there who thinks I'm the right amount."],
		["n", "She chalks a small heart on the bench, then a second one beside it, and you walk back to her cabin together with chalk on both your hands. You stay."],
	],
	[
		["n", "Her cabin. On your pillow is something wrapped in a hand-wrap and tied with her hair ribbon."],
		["s", "flustered", "Before you open it: it's not much. Fighters mostly own wraps and opinions."],
		["n", "Inside is a square of patched canvas, the last good piece of her very first pair of gloves, stitched round the edge in uneven green thread."],
		["s", "neutral", "Every patch on those gloves was something I fixed. This one's for you. I haven't sewn it onto anything yet. You choose where."],
		["c", [
			["Ask her to sew it inside your jacket, over your heart", 0, [
				["s", "flustered", "Over the... okay. Okay. Tonight. I'll do it badly. It'll be the best bad sewing on the ship."]]],
			["Give her the thing you brought for her", 0, [
				["n", "You give her new hand-wraps, green, with MARA stitched at the wrist in your worst handwriting. She holds them like a medal."],
				["s", "flustered", "Nobody's ever bought me wraps. People buy me drinks. Once a goat; long story. ...I'll wear these out in a week. That's the biggest compliment I've got."]]]]],
		["n", "She ties the ribbon back in her hair, sets the old patch and the new wraps side by side on the shelf among the medals, and turns the lamp down. You stay."],
	],
	[
		["n", "The galley, before supper. A letter has come up in the post bag, a silver sun pressed into the wax, and Mara is holding it at arm's length as if it might take a swing at her."],
		["s", "neutral", "It's from Nadir. It's about you. I told him everything. Four pages. Five. I added a page."],
		["n", "She opens it. She reads it. She reads it again. Then she turns it round so you can see: two lines, perfectly straight."],
		["s", "flustered", "'I'm glad. Bring them to dinner when our roads cross, and I will braid your hair while they watch.' ...He underlined 'glad'. Nadir doesn't underline nice words. Ever."],
		["c", [
			["'Tell him yes. I'll learn to braid properly first'", 0, [
				["s", "bright", "He'll inspect it! He'll say 'adequate'! From Nadir, 'adequate' is a parade!"]]],
			["Ask what you should know before meeting him", 0, [
				["s", "neutral", "Don't be loud; that's my job. Sit still; he likes people who sit still. Don't let him see you skip stones. ...And hold my hand. He'll pretend not to look. He'll look."]]]]],
		["s", "neutral", "He's the person I've spent my whole life explaining myself to. And he's asked to meet you. I've never brought anyone to Nadir. Not once."],
		["n", "She tucks the letter into her wrist wrap on the heart side, the way she always does. That night you stay, and she reads it once more under the lamp before she falls asleep."],
	],
	[
		["n", "Her cabin, one lamp. Gerald the Third on the shelf, both pairs of wraps on the hook, and Mara sitting very, very still on the edge of the bunk. She's been still for a while. She isn't counting."],
		["s", "neutral", "I've been sitting still for twenty minutes, and not to practise. To work out how to ask you. So I'm asking, because I always ask: what are we, {name}?"],
		["y", "What do you want us to be?"],
		["s", "flustered", "Loud out there and still in here. Your mat next to mine. Somebody I come home to after, every time. I don't know the word for that. I'd like to find it with you."],
		["c", [
			["'Home after. That's the word'", 0, [
				["s", "neutral", "Home after. ...That's two words. I counted. They're the right two."]]],
			["'Loud for everyone. Still for me'", 0, [
				["s", "flustered", "You stole my line. You stole it and said it better. Keep it. Keep all of it."]]]]],
		["n", "She takes your hand in both of hers, like something that matters, and doesn't let go. You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Push-Ups Are Cancelled", "steps": [
		["n", "A year on. The training deck opens at nine now, not six, and Gerald has never looked better rested."],
		["s", "dozing", "Morning. I didn't do push-ups. Not one. I just lay here like a normal person. Is this what everyone's been doing all along? Lying here? Being warm?"],
		["n", "Wilhelm runs the early mat. Charlotte runs nothing, on principle. Nadir, by letter, has called it 'sensible' and underlined it once."],
		["y", "You used to be up before the ship."],
		["s", "neutral", "I used to think if I stopped moving, everything would catch up with me. It didn't. It's just quiet. Coffee first. Kiss second. Then, maybe, Gerald."],
		["n", "Slow mornings now: two mugs, four sugars in one and none in the other, and one story each before anyone gets up. Hers are louder. Yours are longer."],
		["s", "dozing", "Five more minutes. I'm not counting. ...Four more. I'm counting a bit. Shh."]]},
	"closeness": {"name": "Walk With Me", "steps": [
		["n", "A year on. Wherever Mara walks up to people, on the dock, at the stalls, in a new port where nobody's heard of the Contrary, you're a step behind her, and a step ahead when it matters."],
		["s", "bright", "Bodyguards! We take turns. I go first. You go first when I've got porridge."],
		["y", "Which evening was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The oranges. The elbow. You and the cold can. I've never felt less too much in my life."],
		["n", "She holds your hand on the dock now, in front of everybody, and talks with the other one. The crew have stopped noticing. Nadir, the first time he saw it, nodded once, which Mara says is the same as a parade."],
		["s", "neutral", "I've spent my whole life walking up to everyone. Now somebody walks up to me. Every day. On purpose."],
		["s", "bright", "Same mat tomorrow, {name}? And the day after, and all the ones after that. Walk with me. That's an order. I'm not in charge. It's still an order."]]},
	"intimacy": {"name": "Still for You", "steps": [
		["n", "A year on. The cabin is fuller: more medals, a second ribbon, Gerald the Third and, inexplicably, Gerald the Fifth. One thing hasn't changed. She still asks."],
		["s", "flustered", "Charlotte asked why I'm so calm lately. I said 'breathing exercises'. She looked at me for a very long time and went back to her book. She knows. She's always known."],
		["n", "Nights are her favourite part of the day now: the wraps on the hook, the lamp low, the hatch shut on the training deck, and nobody counting anything until morning."],
		["y", "You still ask. Every time."],
		["s", "neutral", "Every time. So you always get the chance to say no. You never do. I still ask. That's the best part. That part's mine."],
		["s", "dozing", "Mornings are my second favourite. You, warm, the training schedule knocked off its pin again, and my cold feet on your legs."],
		["s", "flustered", "Loud for everyone. Still for you. Home with you. That's three. I counted. It's still three, {name}. It's always going to be three."]]},
	"own": {"name": "Gerald's Gym", "steps": [
		["n", "A year on, in Dimwick, a warehouse with a roof that only leaks on Tuesdays has a hand-painted sign over the door: GERALD'S GYM. Underneath, smaller: ALL TOO-MUCHES WELCOME."],
		["s", "bright", "Twelve members! Twelve! One of them's the foreman from the oranges. He sat on the bench yesterday for twenty minutes and then thanked Gerald. Personally."],
		["y", "And Nadir?"],
		["s", "flustered", "He came. He inspected everything. He said 'adequate' about the bags and 'good' about the bench. Then he sat on it with you for twenty minutes and didn't say a word. I nearly fell over."],
		["n", "You keep the sign-up book and the sums. She keeps the bags, the kettle, and everyone who's been told they're a lot. Gerald hangs in the middle of it all, swinging gently, and the Contrary drops by whenever it's in port."],
		["s", "neutral", "I thought I'd spend my life hitting things until they were sorry. Turns out I'd rather teach people to sit still afterwards. With someone. With you, mostly."],
		["s", "bright", "Partners, {name}. On the mat, in the book, on the sign. That's not loud. That's just true."]]},
}

## Story needs: the care activity that also raises intimacy for her, and by how much. Mara, in stillness.
const INTIMACY_WAY := {"rest": 8, "game": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending. No coda follows it.
const PLAIN_ENDING := {"name": "About Twenty", "steps": [
	["n", "A year on. Mara does about twenty push-ups, sits still for about twenty minutes, writes Nadir about two pages, and sleeps about as long as a person should. Gerald swings at a moderate pace."],
	["s", "bright", "It was a good year! Nothing exploded. I didn't hit anything that wasn't already sorry."],
	["s", "neutral", "I told Nadir it was a good year. He wrote back one line. 'Good.' He didn't underline it. Nothing needed underlining."],
	["n", "You sit on the mat together for twenty minutes. Then twenty-one. Nobody counts the extra one."]]}

## After the story ending: the need you gave least, which she handled her own contrary way. Never guilt, always a payoff.
const CONTRARY_CODAS := {
	"rest": {"name": "Gerald's Recovery Day", "steps": [
		["n", "One more thing. Nobody ever made Mara go to bed. So she decided Gerald needed one."],
		["s", "neutral", "He's overtrained. Look at him. He's losing stuffing. Recovery day, every third day. Doctor's orders. I'm the doctor."],
		["n", "On Gerald's recovery days the training deck is closed. Gerald hangs with a towel over his head. Mara lies on the mat directly underneath him, supervising, with her eyes shut."],
		["y", "You're asleep."],
		["s", "dozing", "I'm monitoring. You monitor with your eyes shut, so you can hear him breathe. ...Gerald. Do not get up."],
		["n", "Gerald's form improves enormously. So does Mara's. Wilhelm, who has been asking her to take a day off for two years, now brings Gerald a cup of chamomile on recovery days and leaves it by Mara's hand."],
		["s", "bright", "Best-rested sandbag in the fleet. I wrote to Nadir about it. He wrote back 'Good for Gerald.' He underlined Gerald."]]},
	"closeness": {"name": "Two Hundred and Thirteen", "steps": [
		["n", "One more thing. You never did spend many evenings on the mat beside her. Mara has never waited for anyone to walk up to her in her life, and she wasn't going to start."],
		["n", "So every day, wherever you are, she walks up, plants her feet, and asks, loud enough for the whole room: 'Can I sit next to you?'"],
		["y", "You don't have to ask every time."],
		["s", "bright", "I know! I like asking! Asking's the best bit! You always say yes. Do you know how good that is, a yes every day? It's better than a medal."],
		["n", "It becomes a ship thing. The galley goes quiet when she walks in, waiting for it. Charlotte keeps count on slips. Martin takes bets on the day you'll say no, and has lost every one."],
		["s", "flustered", "Two hundred and twelve yeses. ...Can I sit next to you? Thanks. Two hundred and thirteen."]]},
	"own": {"name": "Letters in a Plank", "steps": [
		["n", "One more thing. You never did help her sit still, or fill four pages to Nadir. So Mara solved both at once, the only way she knows."],
		["n", "She writes her letters in a plank now: elbows on the mat, pen in hand, page on the floor under her nose. Nobody can fidget in a plank. She stays perfectly still for twenty minutes at a time, shaking slightly, writing."],
		["s", "bright", "It's efficient! The letter gets written, the still minutes get done, and my core is incredible. Feel my core. Don't feel my core, I'll fall over."],
		["n", "The letters come out short, because it is very hard to write a long one in a plank. Two lines. Straight ones. Exactly like his."],
		["y", "What did Nadir say?"],
		["s", "flustered", "He wrote back FOUR PAGES. Four! He's never written four pages to anyone! Three of them were asking if I was all right. The fourth was about you. He underlined you."]]},
	"intimacy": {"name": "Sitting-Still Contest", "steps": [
		["n", "One more thing. The two of you never had many nights together. Mara has never been good at waiting, so she made it a contest."],
		["s", "bright", "Sitting-still contest. My cabin. Tonight. First one to move loses. Loser makes the coffee for a week. I've never lost a contest, except the one with the fence."],
		["n", "Her cabin, the lamp low, Gerald the Third turned to face the wall. You sit side by side on the bunk, very still, for eleven whole minutes."],
		["s", "flustered", "...Can I kiss you? That's not moving. Asking isn't moving. I checked the rules. I wrote the rules."],
		["n", "Neither of you can say, afterwards, who moved first. You both make the coffee for a week. Neither of you minds."],
		["s", "dozing", "Rematch tonight. Same rules. I'm going to lose again. I've been practising."]]},
}
