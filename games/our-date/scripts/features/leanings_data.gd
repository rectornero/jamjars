extends RefCounted
## Your guest card steers the evenings (next work after Q4, 21 Dec): the words. Logic: scripts/features/leanings.gd.
##
## PLACES: [card key, answer id, [place ids it points to], why]. "why" reads after "You said " in her voice
##   ("You said you'd be the one rowing."). Place ids: the ship's five (data.gd PLACE_ORDER), her own seaside spot and
##   hot spring (shore.gd IDS), the four resort places (resort.gd ORDER).
## FINDS: {card key: {answer id: [gift items]}}: things you're a little likelier to find on the way back (gifts.gd).
## SAY / HELLO: her line the first time you take her to your sort of place, and (board mode B) her suggestion.
## FLIRT: how she flirts with you, from your answers to "tease", "compliment" and "touch".
##   tease has "early" (before your first kiss) and "close" (after); touch only after the first kiss and starts with
##   a narration line. Each line plays once per shore leave.
## GIVE: what she gives you back once you've given her a couple of things, from your "gift" answer.
##   {fav_food} and the other guest-card tokens are filled by Profile.fill.
## Rules for the words: her own voice, plain and specific, nothing explicit, nothing heavy, no "your card says"
## (the pink-pen "she remembered" mark already tells you where it came from).

const PLACES := [
	["first_thing", "water", ["shore", "seaside"], "the first thing you did here was go straight down to the water"],
	["first_thing", "explore", ["cliff", "lighthouse"], "you walked every path to see where it went"],
	["water", "dive", ["shore", "seaside"], "you dive straight in"],
	["water", "toe", ["shore"], "you go in toe first, after a long negotiation"],
	["water", "float", ["seaside", "springs"], "you'd float on your back and think about nothing"],
	["water", "towel", ["shore"], "you'd stay on the towel and guard the bags"],
	["springs", "hottest", ["springs"], "you'd take the hottest pool and turn into soup"],
	["springs", "warm", ["springs"], "you'd sit in the warm pool for hours"],
	["springs", "cool", ["springs"], "you'd take the cool pool, because you're not a dumpling"],
	["springs", "feet", ["springs"], "you'd sit on the edge with your feet in"],
	["beach", "shells", ["seaside", "shore"], "you collect shells"],
	["beach", "skip", ["seaside"], "you skip stones"],
	["beach", "castle", ["shore"], "you build sandcastles with moats"],
	["beach", "nap", ["shore"], "you nap on the sand with your hat over your face"],
	["sun", "rise", ["shore"], "you like the beach to yourself at sunrise"],
	["sun", "set", ["pier"], "you like a sunset with everyone"],
	["sun", "moons", ["cliff", "lighthouse"], "you wait up for both moons"],
	["boat", "row", ["dock", "pier"], "you'd be the one rowing"],
	["boat", "steer", ["dock", "pier"], "you'd steer and give directions"],
	["boat", "trail", ["pier", "dock"], "you'd trail a hand in the water"],
	["boat", "snacks", ["galley"], "you'd bring the snacks"],
	["rain", "springs", ["springs"], "you'd sit in the hot pool in the rain"],
	["rain", "window", ["bridge"], "you'd take a window seat in the rain"],
	["rain", "puddles", ["shore"], "puddles are free"],
	["stars", "wish", ["bridge", "cliff"], "you wish on the first star"],
	["stars", "name", ["bridge", "lighthouse"], "you name the stars, wrongly, with confidence"],
	["stars", "count", ["bridge", "cliff"], "you count the stars"],
	["stars", "sleep", ["shore"], "you fall asleep under the stars"],
	["last_night", "dance", ["market"], "the last night of a holiday is for dancing"],
	["last_night", "pier", ["pier", "seaside"], "the last night of a holiday is for the end of the pier"],
	["last_night", "talk", ["galley"], "the last night of a holiday is for staying up talking"],
	["wish", "dance", ["market"], "you'd like to dance once without counting"],
	["wish", "creature", ["pier", "seaside"], "you're hoping something wonderful comes up out of the sea"],
	["wish", "bakery", ["market", "galley"], "you're hunting for the best bakery in town"],
	["wish", "nothing", ["springs"], "you wanted one day nobody needs you for anything"],
	["kitchen", "cook", ["galley"], "you take over other people's kitchens"],
	["kitchen", "taste", ["galley"], "you taste things, for quality"],
	["kitchen", "critic", ["galley"], "you sit on the counter and give notes"],
	["sound", "waves", ["shore", "seaside"], "your favourite sound is waves at night"],
	["sound", "kettle", ["galley"], "your favourite sound is a kettle getting going"],
	["sound", "humming", ["hall"], "your favourite sound is somebody humming in the next room"],
	["animal", "gull", ["pier"], "the funniest thing at the seaside is a gull stealing a sandwich"],
	["animal", "crab", ["seaside"], "you love a crab walking sideways with purpose"],
	["taste", "sweet", ["market"], "you eat pudding first"],
	["taste", "spicy", ["market"], "you like food spicy enough to make you sweat"],
]

const FINDS := {
	"keepsake": {"pebble": ["heart_pebble", "sea_glass", "warm_stone"], "ticket": ["postcard", "festival_lantern"], "flower": ["beach_rose"]},
	"beach": {"shells": ["lucky_shell", "moon_snail"], "skip": ["heart_pebble", "sea_glass"], "castle": ["star_sand"], "nap": ["straw_hat"]},
	"springs": {"hottest": ["warm_stone", "onsen_egg"], "warm": ["spring_salts", "springs_map"], "cool": ["yuzu"], "feet": ["paper_fan"]},
	"taste": {"sweet": ["salt_toffee"], "salty": ["salt_toffee"], "spicy": ["yuzu"]},
	"small_joy": {"sip": ["coffee_milk"], "post": ["postcard", "bottle_message"]},
	"animal": {"crab": ["ceramic_crab"]},
	"sound": {"humming": ["glass_chime"], "waves": ["bottle_message"]},
	"postcard": {"friend": ["postcard"], "self": ["postcard"]},
}

## The first time she's out with you at your sort of place this leave. [mood, text]; {why} is the clause above.
const SAY := {
	"aria": ["flustered", "You said {why}. I thought of you the moment I saw this place. I wrote it down, so it's official."],
	"delia": ["neutral", "You said {why}. I remembered. I hope that's all right. It seemed like a thing worth keeping."],
	"clem": ["bright", "You said {why}. I file things like that. This place was in the file under your name."],
	"mara": ["bright", "You said {why}! So I thought: this is a you place. I'm very good at spotting a you place."],
	"charlotte": ["neutral", "You said {why}. I kept that. This seemed like your sort of place. ...Was I right?"],
}

## Board mode B: what she says on her evening page instead of hello. {place} is the place's name.
const HELLO := {
	"aria": "I have a suggestion, if you'd like one. {place}. You said {why}.",
	"delia": "May I suggest {place}? You said {why}.",
	"clem": "Free tip: {place}. You said {why}.",
	"mara": "{place}! You said {why}. That's a you place!",
	"charlotte": "{place}, maybe. You said {why}.",
}

const FLIRT := {
	"aria": {
		"tease": {
			"love": {"early": ["bright", "Your collar's been inside out since breakfast. I didn't say anything. I wanted to see how long you'd last. ...Four hours. Very impressive."],
				"close": ["bright", "You hummed all the way here. Off key. My favourite song. I'm not going to forgive you. I'm going to make you do it again."]},
			"gentle": {"early": ["neutral", "You've got sand on your nose. Just a little. No, leave it. It suits you."],
				"close": ["flustered", "You fell asleep on my shoulder yesterday for eleven minutes. I counted. I didn't move once. I'm very proud of it."]},
			"first": {"early": ["bright", "Go on. You've got a look. Say it, and I'll pretend I didn't see it coming."],
				"close": ["bright", "You've teased me three times tonight. I keep a tally. At ten I'm allowed one back. Be careful."]},
			"blush": {"early": ["flustered", "You've gone pink. ...I haven't said anything yet. I was only going to say you look nice."],
				"close": ["flustered", "You look nice tonight. There. Now you've gone pink, and I've gone pink, and we're both just standing here. Very efficient."]}},
		"compliment": {
			"kind": ["neutral", "You thanked the bath-house girl by name. Nobody remembers her name. You're the kind of guest I'd write a whole page about. ...Not that I have. One page."],
			"clever": ["bright", "You fixed my booking sheet in one look. One! It took me an afternoon to break it. That was very clever, and I'm a little jealous."],
			"funny": ["flustered", "You made me laugh at breakfast. With my mouth full. In front of the guests. You're very funny and I need you to stop."],
			"brave": ["bright", "You told the chef his soup needed salt. To his face! That was so brave. I would have left an anonymous note."]},
		"touch": {
			"hands": ["On the way back, Aria's hand finds yours, checks with a look, then stays.", "flustered", "It's only so we walk at the same speed. ...We could walk slower."],
			"arm": ["Aria links her arm through yours, neat as a ribbon.", "bright", "Now we look like a postcard. Walk elegantly. ...More elegantly."],
			"bump": ["Aria bumps your shoulder on the stairs. Then again on the flat bit, for no reason.", "flustered", "That one was an accident. ...That one wasn't."],
			"close": ["Aria walks so close her sleeve keeps brushing yours. Each time she looks very interested in the scenery.", "flustered", "The path is narrow. ...It's quite a wide path. Never mind."]},
	},
	"delia": {
		"tease": {
			"love": {"early": ["bright", "You walk like a march. Left, right, very determined. Shall I play you a little drum? I'd be very quiet about it."],
				"close": ["bright", "You sing in the shower. Flat, on the high bits. The whole corridor knows the song now. I've written you a harmony. It's flatter."]},
			"gentle": {"early": ["neutral", "You read the menu as if it might be a test. It isn't. ...Though if it were, I think you'd pass."],
				"close": ["neutral", "You hum when you're happy. Only two notes. I've been trying to guess the rest of the song."]},
			"first": {"early": ["bright", "You've got a teasing face on. I can hear it coming, like a cymbal. Go ahead. I'm braced."],
				"close": ["neutral", "Tease away. I've decided I don't mind it from you. From the band, yes. Not from you."]},
			"blush": {"early": ["flustered", "Oh, you've gone pink. Was it the 'good evening'? I'll say it more quietly next time."],
				"close": ["flustered", "You're pink again. I only said I liked your hands. I'll stop. ...I do like them."]}},
		"compliment": {
			"kind": ["neutral", "You gave Mara the last plum without even pausing. A kind thing done quickly. Those are the best ones."],
			"clever": ["neutral", "You worked out the harbour bells' tune on your second night. It took me a week. That was clever. I'm still a little cross."],
			"funny": ["bright", "You made Laura laugh. Out loud, in public. I didn't know she could. You're very funny."],
			"brave": ["bright", "You sang at the bonfire. On your own, first, before anyone. That was brave. I wanted to clap before the end."]},
		"touch": {
			"hands": ["Delia takes your hand on the boardwalk and keeps time on your knuckles with her thumb.", "flustered", "Sorry. It's a waltz. My thumb gets ideas."],
			"arm": ["Delia slips her arm through yours, the way people do at old dances.", "neutral", "There. If I trip on a board, we both go. That's only fair."],
			"bump": ["Every few steps Delia's shoulder bumps yours, as gently as a held note.", "neutral", "I'm not doing it on purpose. I'm doing it in rhythm."],
			"close": ["Delia walks close enough that you can hear her humming under her breath.", "flustered", "Oh. You heard that. Well. Now you know the tune."]},
	},
	"clem": {
		"tease": {
			"love": {"early": ["bright", "You're a terrible liar, by the way. Your left ear goes red. I'd have charged double for that, once."],
				"close": ["bright", "Did you know you talk in your sleep? No? Good. I've got material for a month. Some of it's about me."]},
			"gentle": {"early": ["neutral", "You tip your head when you're listening. Like a little bird. I'm keeping that one to myself. Free of charge."],
				"close": ["bright", "You've got barley foam on your lip. ...No, the other side. ...No. Come here."]},
			"first": {"early": ["bright", "Go on, you've got something. I can see it loading. I'll even give you a free hit."],
				"close": ["bright", "You started it. I want that on the record. Whatever happens next, the record shows you started it."]},
			"blush": {"early": ["bright", "Look at you, all pink, and I haven't even got going. This is going to be a very easy evening for me."],
				"close": ["neutral", "Pink and quiet. That's my favourite version of you. Don't tell the others I have favourites."]}},
		"compliment": {
			"kind": ["neutral", "You're nice to waiters. I used to watch for that, professionally. It's the one test that never lies. You passed."],
			"clever": ["bright", "You read that card trick before he'd finished the shuffle. That was clever. I'd have hired you. I'd have been nervous about you, too."],
			"funny": ["bright", "You're funny. Proper funny, not polite funny. I've got a laugh I keep for good jokes and you keep getting it out of me."],
			"brave": ["bright", "You went up that ladder for the kid's kite. Thirty feet, no rope. Brave. Also slightly mad. I like both."]},
		"touch": {
			"hands": ["Clem laces her fingers through yours like it's nothing, eyes on the harbour.", "bright", "What? It's cold. I'm being practical. I'm a very practical woman."],
			"arm": ["Clem hooks her arm through yours and steers you round a puddle you hadn't seen.", "bright", "I used to have a whole network. Now I've got you. Better range."],
			"bump": ["Clem knocks your shoulder with hers, hard enough to make you laugh.", "bright", "That's hello, in bar. You'll pick it up."],
			"close": ["Clem drifts a little closer with every step, until there's no gap left at all.", "bright", "Look at that. How did that happen. Must be the wind."]},
	},
	"mara": {
		"tease": {
			"love": {"early": ["bright", "You run like a duck. A fast duck! A good duck! I saw you on the beach, that's all I'm saying. Duck."],
				"close": ["bright", "You snore. Little snores, like a kettle thinking about it. I timed them. I'm going to make it a ringtone."]},
			"gentle": {"early": ["bright", "You've got sand on your face. Hold still. ...There. Now it's sand AND my thumbprint. Better."],
				"close": ["neutral", "You fell asleep in the middle of my rope-swing story. That's fine! I finished it anyway. You missed a really good bit."]},
			"first": {"early": ["bright", "Come on then! Do your worst! Rule two: tease Mara as much as you like. She bounces."],
				"close": ["flustered", "You teased me in front of Clem today. In FRONT of Clem. ...I've decided it was romantic."]},
			"blush": {"early": ["bright", "Ha! You've gone pink! I only said hello! HELLO! ...Pinker. This is amazing."],
				"close": ["bright", "You go pink when I hold your hand. So I'm holding it. That's science. I'm doing science."]}},
		"compliment": {
			"kind": ["bright", "You waited for the old man on the boardwalk stairs. You didn't even look like you were waiting. That's the best kind of kind!"],
			"clever": ["bright", "You beat me at the shell game! Three times! That's not luck, that's clever! Do it again so I can watch your hands."],
			"funny": ["bright", "You're SO funny. I laughed so hard at the market I had to sit on a crate. The crate's owner didn't think it was funny. I did!"],
			"brave": ["bright", "You jumped off the high rock! First try! I've seen grown wrestlers freeze up there. You're brave. Braver than me, and I'm very brave."]},
		"touch": {
			"hands": ["Mara grabs your hand and swings it high, like a kid on a school trip.", "bright", "Hand-holding! My favourite sport! I'm undefeated."],
			"arm": ["Mara links arms with you and immediately tries to march in step.", "bright", "Left! Left! ...You're on the wrong left. Doesn't matter. Keep going!"],
			"bump": ["Mara bumps your shoulder and nearly sends you into a hedge.", "flustered", "SORRY! Sorry. That was a small one. I was aiming for small."],
			"close": ["Mara ends up right against your side and acts surprised about it.", "bright", "Whoa! How did I get here? Must be the slope. There's no slope. I'm staying."]},
	},
	"charlotte": {
		"tease": {
			"love": {"early": ["neutral", "You stand too close to the furnace. Every time. One day your eyebrows will go, and I'll get to say I told you. I'm looking forward to it."],
				"close": ["bright", "You burned the toast this morning. I could smell it from my room. I was so proud. Finally, someone else."]},
			"gentle": {"early": ["neutral", "Your hair's doing something on the left. ...No, leave it. I like it doing that."],
				"close": ["neutral", "You fell asleep reading my book. Page four. I marked it for you. With a match. Unlit."]},
			"first": {"early": ["neutral", "You've got that look again. Go on. I'll wait. I've waited for kindling in the rain."],
				"close": ["neutral", "You can tease me. I've decided. Only you, and only a little. Anyone else gets singed."]},
			"blush": {"early": ["neutral", "You've gone red. Warmer than the lamp. ...I'm not looking. I'm looking a little."],
				"close": ["flustered", "You go pink when I say your name. ...{name}. There. See."]}},
		"compliment": {
			"kind": ["neutral", "You moved the moth off the lamp before it got too close. Very carefully. ...That was kind. I noticed."],
			"clever": ["neutral", "You lit the stove with one match. In the wind. That was clever. I'd give you a badge, if witches gave badges."],
			"funny": ["flustered", "You said one thing at dinner and I laughed into my soup. Out loud. You're funny. Don't let it go to your head. A little is fine."],
			"brave": ["neutral", "You went into the dark sauna first, to check. For me. That was brave. Small, but brave. Small counts."]},
		"touch": {
			"hands": ["Charlotte's hand slips into yours. Hers is always a little warmer than it should be.", "neutral", "Keep it. It's a good hand. Yours, I mean."],
			"arm": ["Charlotte tucks her arm into yours, her hat brim knocking your shoulder.", "neutral", "This way the wind has to take both of us. It won't manage."],
			"bump": ["Charlotte's shoulder touches yours, stays a second, and moves away.", "neutral", "That was me saying something. You can work out what."],
			"close": ["Charlotte walks close enough that her warmth reaches you through two sleeves.", "flustered", "An accident. Completely. ...I'm not moving, though."]},
	},
}

## Once a leave, after you've given her a couple of things (and after your first kiss): [narration, mood, her line].
const GIVE := {
	"aria": {
		"made": ["Aria presses a small cloth pouch into your hands, hand-sewn, your initial stitched on the front a little crooked.", "flustered", "I redid the letter four times. That's the best one. The other three are in my bin, being ashamed of themselves."],
		"food": ["Aria sets a covered dish in front of you and lifts the lid like a waiter: {fav_food}.", "flustered", "I asked the kitchen how. Then I asked again. Then I stood over them. They were very patient with me."],
		"note": ["Aria tucks an envelope into your pocket when she thinks you aren't looking. On the front, in green ink: 'Open later. Or now. Now is fine.'", "flustered", "It's a list of things I like about you. It isn't finished. It might never be finished."],
		"story": ["Aria gives you a small brass key on a ribbon. It doesn't look like it opens anything.", "neutral", "It's from the first Hall I ever ran. The linen cupboard. I locked myself in on my first day. Now you know my worst story, and you have the key."]},
	"delia": {
		"made": ["Delia gives you a fork, bent and hammered into a little ring for keys.", "bright", "I made it myself. It was my best fork. It's your fork now. Don't tell the other forks."],
		"food": ["Delia unwraps a napkin: {fav_food}, carried all the way from the inn.", "neutral", "I walked it here at a steady tempo so nothing would spill. Andante. It's the safest speed for food."],
		"note": ["Delia hands you a folded sheet of music paper. On the staves, instead of notes, there are a few lines in careful handwriting.", "flustered", "I tried to write it as a song. It wouldn't fit. Words are less tidy than notes. Read it after I've gone."],
		"story": ["Delia gives you a small tuning fork, the steel worn soft at the handle.", "neutral", "My teacher gave me this the day I first sang in tune. It should go to someone who likes a thing with a story. That's you."]},
	"clem": {
		"made": ["Clem slides a cork across the bar, whittled into a lopsided gull.", "bright", "Whittled it on the night shift. It's a gull. If anyone asks, it's a gull."],
		"food": ["Clem puts a plate down in front of you with a flourish: {fav_food}.", "bright", "Off the menu. I called in a favour for it. I've hardly any favours left, and that was a good use of one."],
		"note": ["Clem slides a beer mat over to you. On the back, in tiny neat writing, is a note.", "bright", "Old habit. All my best messages went on beer mats. This is the first one that isn't a secret. Well. It's a secret from everyone but you."],
		"story": ["Clem flips you a battered silver coin. One side is worn completely smooth.", "neutral", "First secret I ever sold, I got paid in this. Swore I'd only part with it for someone worth more than the secret. So. There you go."]},
	"mara": {
		"made": ["Mara hands you a bracelet of knotted rope, very thick, very tight, very Mara.", "bright", "Ring rope! I braided it myself! It'd hold a ship. Probably. Wear it on your strong arm."],
		"food": ["Mara drops a paper bag in your lap. Inside: {fav_food}, and a lot of it.", "bright", "I got two! One for you and one for you! I ate mine on the way. That was a third one."],
		"note": ["Mara gives you a note folded about forty times into a very small, very hard square.", "flustered", "Open it later! Don't read it out loud! It's got feelings in it! Lots! I used both sides!"],
		"story": ["Mara gives you a dented medal on a faded ribbon. 'Second place' is just about readable.", "bright", "My first medal! I lost the final because I stopped to help the other girl up. Coach was so cross. I wasn't. Now it's yours!"]},
	"charlotte": {
		"made": ["Charlotte gives you a candle she poured herself. It leans a little, and there's a pressed petal in its side.", "neutral", "It leans. I made it lean on purpose. ...No. But I'd like you to think so. Light it on a bad day, not a good one."],
		"food": ["Charlotte holds out a little parcel, kept inside her coat the whole way so nobody would see: {fav_food}.", "neutral", "It's for you. I've been holding it for an hour. My hands are very sure about it now."],
		"note": ["Charlotte gives you a page torn neatly from her grimoire. One edge is scorched. The writing on it is new.", "neutral", "It isn't a spell. ...It's a little bit a spell. Keep it somewhere dry."],
		"story": ["Charlotte gives you a burnt-out match, a very large one, tied with a ribbon.", "neutral", "The first big fire I ever made on purpose. Nobody got hurt and everyone was impressed. It's the proudest I've ever been of a match."]},
}
