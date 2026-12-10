extends RefCounted
## Breakfast with the whole crew: all the words. Logic and drawing live in breakfast.gd.
## Setting (Nero): the crew is on holiday at a seaside resort with hot springs; the Contrary is tied up at the pier.
## Lines are [who, text]. who is a crew id or "n" (narration). {you} = the player's name, {who} = the person the
## gossip is about, {a} / {b} = the two people in the double-booking farce, {n} = a number.
## Nothing explicit: nights together are only ever hinted at, the way the door-night passers-by do it.

## Friendship-only crew at the table (the eight dates come from data.gd CAST). Colours as in scripts/place/data.gd.
const FRIENDS := {
	"nero": {"name": "Nero", "color": "#e2a72e"},
	"laura": {"name": "Laura", "color": "#c95a54"},
	"zephir": {"name": "Zephir", "color": "#7f6bd0"},
	"lucene": {"name": "Lucene", "color": "#e98fa6"},
}
const FRIEND_ORDER := ["nero", "laura", "zephir", "lucene"]
## Seating around the table, nearest you first (whoever sits beside you today is moved to the front).
const SEATING := ["nero", "aria", "laura", "matilda", "wilhelm", "zephir", "martin", "clem", "lucene", "delia", "charlotte", "mara"]
## Head crops of the 458x998 date figures: [x, y, size] in pixels. Friends use assets/place/faces/<id>.png whole.
const CROP := {
	"aria": [135, 40, 190], "matilda": [110, 30, 190], "wilhelm": [140, 10, 190], "martin": [130, 40, 190],
	"clem": [135, 55, 190], "delia": [145, 15, 175], "charlotte": [150, 60, 190], "mara": [205, 70, 165],   # her current figure stands right of centre: the face, not the hair (1.0 review)
}

const FIRST_OPENER := "First morning at the resort. The Contrary is tied up at the pier, the hot springs are steaming, and the whole crew has found one long table."
const OPENERS := [
	"Breakfast on the terrace. Steam off the springs, gulls off the sea, and barley on every table.",
	"The long table on the terrace, set for thirteen. Down at the pier the Contrary bobs, looking smug.",
	"Morning at the resort. Everybody smells faintly of hot spring and toast.",
	"The breakfast bell rings twice: once from the resort, once from Martin, who couldn't help it.",
	"Sea light on the tablecloth. Somebody has started the eggs without waiting. It was Mara.",
	"A slow morning. The springs steam, the pier creaks, the barley is strong.",
	"Breakfast. The whole crew at one table, and a breeze that keeps trying to steal the napkins.",
	"The terrace again. Delia was up at five; you can tell, because the breakfast bell has been quietly retuned.",
	"Gulls on the rail, steam on the water, and the Ship's Log open beside the jam.",
	"The crew wanders in one by one: in robes, in full kit, and in Nero's case in a towel worn as a cape.",
]

## The rotating pool: every breakfast takes one the crew hasn't done yet (no repeats until all have played).
const BEATS := [
	{"id": "eggs", "lines": [
		["n", "A basket of eggs arrives, boiled in the hot spring itself."],
		["delia", "Forty minutes in the spring. I timed it on my fingers. Eat it warm; it's been in the bath longer than you have."],
		["mara", "I've had four. Gerald would be so proud. Gerald's my sandbag. He's on holiday too."]]},
	{"id": "robe", "lines": [
		["nero", "The robe came with the room. Captain's orders: the robe is uniform now."],
		["laura", "Logged. 'Captain out of uniform, in a robe, day three.' Please don't make me log the slippers."],
		["nero", "Log the slippers."]]},
	{"id": "toaster", "lines": [
		["charlotte", "The resort has a toaster. I've made it a promise. It's made me a face."],
		["wilhelm", "I'll do the toast. You do the... warm looking-at-it."],
		["charlotte", "That's a real job. I accept."]]},
	{"id": "rewind_jam", "lines": [
		["zephir", "I've had this breakfast twice already."],
		["lucene", "Was it good?"],
		["zephir", "The second one. The first time, Mara sat on the jam."],
		["mara", "I would never. ...Where's the jam?"]]},
	{"id": "board", "lines": [
		["n", "Clem has already found a chalkboard by the buffet and claimed it."],
		["clem", "Best joke at breakfast gets a mark. Nero's on zero. Nero's been on zero since we docked."],
		["nero", "I'm saving myself."],
		["clem", "For what? Lunch?"]]},
	{"id": "welcome", "lines": [
		["aria", "Welcome to brea— I'm not working. I'm not working. I just like the word."],
		["matilda", "Say it once more and I'm confiscating the clipboard."],
		["aria", "You'll never find it. ...It's under my plate."]]},
	{"id": "gate", "lines": [
		["n", "Matilda has taken the chair facing the door again. The terrace has no door."],
		["matilda", "It has a gate. Gates count."],
		["wilhelm", "I oiled it this morning. It won't even squeak at you."]]},
	{"id": "bread_bet", "lines": [
		["martin", "Sure thing: the gulls get the bread before we do."],
		["delia", "They won't. I've hung a chime over the basket. It's in a key gulls can't stand."],
		["martin", "...And that's why I only bet on sure things. I owe you a breakfast."],
		["delia", "You owe me one tomorrow as well. Hall rules."]]},
	{"id": "gull_log", "lines": [
		["laura", "Ship's Log, breakfast: all hands present, one gull incident."],
		["mara", "It took my toast! I didn't hit it. I said a word to it."],
		["laura", "I'm logging the word as 'firm'."]]},
	{"id": "chapter_nine", "lines": [
		["lucene", "I'm not writing! I'm reviewing the menu. Very closely. In ink."],
		["zephir", "Chapter nine. The breakfast scene. She gives me better lines."],
		["lucene", "You haven't read it!"],
		["zephir", "Not yet."]]},
	{"id": "chamomile", "lines": [
		["wilhelm", "Chamomile at breakfast is allowed on holiday. I checked with Laura."],
		["laura", "He did. In writing. I've never been so happy."]]},
	{"id": "five_items", "lines": [
		["nero", "Plan for today: springs, lunch, springs, nap, springs."],
		["laura", "That's five items, Nero. That's a schedule."],
		["nero", "Take it back."]]},
	{"id": "home_post", "lines": [
		["clem", "Postcard from the band. 'Bar's fine. Drank the good stuff first. Stop worrying.' I never said I was worrying."],
		["delia", "The apprentices wrote too. 'Hall's fine. Low E sulked.' It's Tuesday somewhere."],
		["clem", "Your low E is always sulking somewhere."]]},
	{"id": "nadir", "lines": [
		["mara", "Writing to my brother. 'Dear Nadir. The sea is big. I sat still for nine minutes. Love, me.'"],
		["lucene", "Can I borrow 'the sea is big'? It's very good."],
		["mara", "Ten minutes if you count the bit where I fell asleep."]]},
	{"id": "warm_cups", "lines": [
		["n", "Charlotte goes round the table warming everyone's barley between her hands."],
		["charlotte", "Small. On purpose. Hold your cup still."],
		["n", "Every cup comes back perfectly warm. Charlotte looks like she might burst."],
		["charlotte", "Nobody say anything nice. I'll ruin it."]]},
	{"id": "treaty", "lines": [
		["aria", "I brought no treaty notes. Not one."],
		["matilda", "There's one in your sleeve."],
		["aria", "...It's a very small treaty. It's between me and this pastry."]]},
	{"id": "grace", "lines": [
		["martin", "Shall I say grace? Short version."],
		["n", "He rings his little bell, once."],
		["martin", "Thank you for the eggs. Amen. Pass the eggs."],
		["nero", "Best sermon you've ever done."]]},
	{"id": "gull_deal", "lines": [
		["n", "A gull lands on the table and looks directly at Wilhelm's plate."],
		["wilhelm", "...You can have the crust. Gently. Gently, friend."],
		["matilda", "He's negotiating with a bird."],
		["aria", "He's winning."]]},
	{"id": "forecast", "lines": [
		["zephir", "It rains at two. Briefly."],
		["nero", "Is that a forecast or a spoiler?"],
		["zephir", "Yes."]]},
	{"id": "tax", "lines": [
		["n", "Clem picks up Nero's barley and drinks exactly half of it."],
		["nero", "That was mine."],
		["clem", "Barkeep's tax. I'm on holiday, so it's only half."]]},
	{"id": "menu", "lines": [
		["laura", "Captain, the harbour master wants a signature."],
		["nero", "The captain's out. The captain is a menu now."],
		["laura", "The menu is upside down, Nero."]]},
	{"id": "gerald", "lines": [
		["mara", "Gerald came to the beach. I didn't hit him once yesterday. Just hugs."],
		["wilhelm", "Healthy. Very healthy."],
		["mara", "He's a sandbag, Wilhelm. He loved it."]]},
	{"id": "twenty_minutes", "lines": [
		["delia", "Everybody going in the springs after breakfast waits twenty minutes. Hall rules."],
		["clem", "The hall's rule was for the forks."],
		["delia", "The hall's rules are for everything. That's what makes them rules."]]},
	{"id": "serial", "lines": [
		["lucene", "There's a serial in the resort paper. About a ship. It's... very good, I hear."],
		["charlotte", "It's you."],
		["lucene", "It's a pen name! It could be anyone! It's me."]]},
	{"id": "seal", "lines": [
		["matilda", "Morning swim. Perimeter of the bay. Nothing to report."],
		["mara", "She raced a seal."],
		["matilda", "I let the seal win. It's their bay."]]},
	{"id": "buffet", "lines": [
		["aria", "I've arranged the buffet. Savoury on the left, sweet on the right, eggs in the middle as a neutral zone."],
		["martin", "Sure thing the jam starts a war by lunch."],
		["aria", "The jam has signed."]]},
	{"id": "bench", "lines": [
		["n", "Wilhelm's chair creaks a warning."],
		["wilhelm", "I'll stand. I'm fine standing. Mercenaries eat standing up."],
		["delia", "Sit on the bench, it's oak. Sit. Warm eggs wait for nobody."]]},
	{"id": "sand", "lines": [
		["charlotte", "I tested the sand again. Still doesn't burn."],
		["zephir", "It never will. I checked further ahead."],
		["charlotte", "...Thanks. That's the nicest thing you've ever said to me."]]},
	{"id": "egg_count", "lines": [
		["martin", "Breakfast game: higher or lower than ten eggs in the basket?"],
		["clem", "Higher."],
		["n", "There are twelve. Clem chalks herself a mark. Martin pays in toast."]]},
	{"id": "snoring_pier", "lines": [
		["lucene", "Somebody was snoring on the pier at dawn."],
		["nero", "The pier was snoring. I was resting near it."],
		["laura", "Logged: 'The pier, snoring.'"]]},
	{"id": "postcards", "lines": [
		["laura", "Postcards! I bought forty. One for everyone, and spares in case."],
		["mara", "Can I have a spare? For Nadir. And one for Gerald."],
		["laura", "Gerald gets a spare. Of course Gerald gets a spare."]]},
	{"id": "kit", "lines": [
		["n", "Half the table came to breakfast in resort robes. Matilda came in full kit."],
		["matilda", "Robes don't have a pocket for lockpicks."],
		["aria", "They have one pocket! I'll show you! It's for snacks!"]]},
	{"id": "four_seconds", "lines": [
		["n", "Zephir slides a cup of barley across to Laura without looking up."],
		["laura", "...How did you know I wanted one?"],
		["zephir", "You will in four seconds."],
		["laura", "...Oh. I do."]]},
	{"id": "chimes", "lines": [
		["delia", "Shell chimes on every chair. One note each. Yours is the one that's humming."],
		["charlotte", "Mine's sharp. I didn't do anything. I want that on record."],
		["laura", "On record."]]},
	{"id": "water_joke", "lines": [
		["clem", "The resort host told me a joke this morning. I gave him a mark out of pity."],
		["mara", "What was it?"],
		["clem", "'Why's the spring so relaxed? It's always in hot water.' I hate that I laughed."]]},
	{"id": "slowly", "lines": [
		["mara", "Watch me eat slowly. Watch. ...I'm doing it."],
		["wilhelm", "Very good. Very still."],
		["mara", "It's agony. It's lovely."]]},
	{"id": "steam_page", "lines": [
		["lucene", "I wrote a scene in the springs yesterday. Then the page steamed. Now it's a very blurry scene."],
		["nero", "Sounds relaxing. Leave it blurry."]]},
	{"id": "bell_gull", "lines": [
		["aria", "Martin, your bell rang at five this morning."],
		["martin", "A gull. Sure thing it was a gull. A very devout gull."]]},
	{"id": "deckchairs", "lines": [
		["wilhelm", "One of the resort's deckchairs broke. I fixed it. Then I fixed the other nine, just in case."],
		["matilda", "He's terrifying the staff. In a nice way."]]},
	{"id": "moorings", "lines": [
		["laura", "The Contrary's fine at the pier. I checked the moorings twice."],
		["matilda", "Three times. I checked once after you."],
		["nero", "I checked them zero times. That's called trust."]]},
	{"id": "little_flame", "lines": [
		["delia", "Charlotte, can you warm the teapot? Only a little."],
		["charlotte", "A little. I can do a little. ...I did a little!"],
		["delia", "You did a perfect little. Listen. It's humming. That's the nicest thing a teapot can do."]]},
	{"id": "nine_to_five", "lines": [
		["aria", "Today I'm doing nothing. I've scheduled it from nine to five."],
		["zephir", "You'll check your schedule at two minutes past nine."],
		["aria", "I will not. ...What time is it?"]]},
	{"id": "pastry_case", "lines": [
		["mara", "Arm-wrestle you for the last pastry, Matilda."],
		["matilda", "No. I'll pick the lock on the pastry case."],
		["delia", "It isn't locked. Please don't pick the pastry case. Its hinge squeaks in F. I've only just made peace with it."]]},
	{"id": "brave_cook", "lines": [
		["lucene", "Quick, I need a name for a brave spy."],
		["clem", "Delia."],
		["delia", "Clem."],
		["lucene", "...I'll write you both in."]]},
	{"id": "pigeon", "lines": [
		["n", "The Interstellar Pigeon has come ashore and taken the best sunbed."],
		["nero", "Leave it. It's earned it."],
		["laura", "It's eaten three croissants."],
		["nero", "Earned it."]]},
	{"id": "leech", "lines": [
		["lucene", "Somebody should send the Leech a postcard."],
		["mara", "I'll read it one! It purrs at postcards. It purrs at everything."],
		["zephir", "It purred at me once. I've never recovered."]]},
	{"id": "sunrise", "lines": [
		["wilhelm", "I was up for the sunrise. Pink, then gold. I'd describe it better, but I'm better with kettles."],
		["lucene", "That was beautiful. Can I have it?"],
		["wilhelm", "It's yours. I'll catch another one tomorrow."]]},
]

## First breakfast of a shore leave.
const FIRST := [
	["aria", "Welcome! Welcome to breakfast. Welcome to the resort. I've been practising since six."],
	["nero", "{you}, sit anywhere. Not that chair, that one's mine. Captain's orders: the holiday starts now."],
]

## Gossip about last evening, by kind. The speaker is never the person it's about.
const LAST := {
	"date": [
		["nero", "So. {you} and {who}, last night. I'm not asking. I'm just saying it out loud so everyone hears."],
		["laura", "Ship's Log, last evening: {you} and {who}. I've written it neatly. In my nicest ink."],
		["lucene", "{you}! You and {who}, last night! I'm not writing that down. ...I've written it down."],
		["zephir", "{you} and {who}, last night. I didn't rewind it. I didn't need to. Everyone told me."],
		["clem", "{who} came back last night humming. That's a mark for you, {you}, and I didn't even hear the joke."],
		["mara", "{you}! You went out with {who}! Was it nice? It was nice. I can tell. I'm so happy. Loudly."],
		["martin", "Sure thing: {who} saves you a seat tonight as well. I'd bet the toast on it."],
		["delia", "{who} took two cups this morning and put one by your plate, {you}. I heard. I hear everything from the dock."],
		["wilhelm", "I made {who} an extra chamomile this morning. Somebody looked like they needed help getting back down to earth."],
		["aria", "Welcome back, {you}! And welcome back, {who}, who has been smiling at the jam for ten minutes."],
		["matilda", "{who} came in smiling at nothing. I notice these things. Old habit."],
		["charlotte", "{who} hasn't stopped smiling since breakfast started. It's very annoying. I'm very glad."],
	],
	"game": [
		["laura", "I hear there were games last night, {you} and {who}. Who won? It's for the log."],
		["nero", "A game with {who} last night? Rematch at breakfast. I'll referee. Lying down."],
		["mara", "You and {who} played a game! Without me! Rematch! Teams! I'm on both teams!"],
		["clem", "I hear {who} played a game with you last night, {you}. Did anybody keep score? Nobody keeps score like I keep score."],
		["zephir", "{who} won last night. Or you did. Depends which time I watched."],
		["martin", "A game with {who}? Sure thing you both cheated a little. That's how you know it was fun."],
	],
	"help": [
		["laura", "{you} spent last evening helping {who}. I've put a little star by it in the log. I don't give stars."],
		["wilhelm", "You helped {who} last night. Good hands. I noticed. I notice hands."],
		["aria", "{you}, you helped {who} with their whole day yesterday? Could you help with mine? I'm joking. ...I've brought a list."],
		["nero", "{you} helped {who} last night. On holiday. Laura's going to adopt you and I can't stop her."],
		["delia", "{who} was miles ahead this morning. That was you, {you}. Thank you. The hall would've hired you."],
		["matilda", "You helped {who} with their work last night. On shore leave. Strange. Respect."],
	],
	"rest": [
		["nero", "{you} made {who} rest last night. Finally, a crewmate who knows what a holiday is for."],
		["lucene", "{who} looks so rested! That was you, wasn't it, {you}? You tucked them in. That's going in a chapter."],
		["zephir", "{who} slept nine hours. I know. I watched the clock do it."],
		["wilhelm", "{who} looks well this morning. Rested. You did that, {you}. Good."],
		["laura", "{who} was in bed by nine last night. Logged as an achievement. Well done, {you}."],
		["mara", "{who} actually slept! I saw the good yawn. The slow one. Nice work, {you}!"],
	],
	"declined": [
		["wilhelm", "I hear you and {who} ended up with tea last night. Good tea is never second best."],
		["delia", "Tea and talking with {who} last night? My favourite kind of evening. Mine just have more humming."],
		["laura", "Last night: {you}, {who}, one pot of tea. A lovely entry. I underlined it."],
		["martin", "A quiet night with tea and {who}? The surest thing there is."],
	],
	"night": [
		["nero", "Not much sleeping got done near cabin row last night. Not complaining. Reporting. Morning, {you}. Morning, {who}."],
		["laura", "Ship's Log, last night: 'Nothing to report.' I've underlined it twice. {who}, would you pass the jam?"],
		["zephir", "I'm not saying anything about last night. I'm saying it very loudly with my face."],
		["lucene", "Morning, {you}! Morning, {who}! I'm not writing anything. I'm writing a weather report. It was very warm."],
		["clem", "There's a mark on my board for {who} this morning, and nobody's told a joke yet. Funny, that."],
		["mara", "{who} is SO happy this morning! So happy! And I'm being quiet about it! This is me being quiet!"],
		["martin", "Sure thing: {you} and {who} skip the morning swim. I'd bet my bell on it."],
		["matilda", "I walked past cabin row last night. Retreated in good order. Nothing to report."],
		["wilhelm", "I left two chamomiles outside a door this morning. They were gone by seven. No questions."],
		["delia", "Two cups went missing before breakfast. I'm not saying whose cabin. I'm saying I heard them clink."],
		["aria", "Good morning, {who}! Good morning, {you}! I'm only saying good morning. Normally. Very normally."],
		["charlotte", "The sign on that door last night was very clear. Very well made. I didn't set it on fire. I'm proud of me."],
	],
}

## Someone has an opportunity ready: the crew notices before anyone says anything.
const READY := [
	["lucene", "{who} has been humming since breakfast started. That's a plot point. I know a plot point when I see one."],
	["nero", "{who} keeps looking over here, {you}. Captain's orders: look back."],
	["clem", "{who} keeps smiling into their barley at you, {you}. I give that look a mark every time."],
	["zephir", "{who} will ask you something tonight, {you}. Or you'll ask. I've seen both. Both go fine."],
	["laura", "{who} has had a very good few days. Rested, happy, looked after. The log has noticed."],
	["mara", "{who} is in SUCH a good mood! And keeps looking at you! I'm saying nothing! I said something."],
	["martin", "Sure thing: {who} saves you a seat this evening. That's not odds. That's a fact."],
	["delia", "{who} hung a chime by your chair, {you}. It's tuned to you. That isn't décor. That's a hint."],
	["aria", "{who} looks wonderful this morning. I'm just welcoming the good mood. Officially."],
	["wilhelm", "{who} seems well. Rested, warm, happy. When somebody looks like that, you could ask them something."],
	["matilda", "{who} hasn't checked the gate once this morning. Only you. Make of that what you like."],
	["charlotte", "{who} keeps glancing at you, {you}. I know that look. Not that I've ever had it. I've had it."],
]

## Endings reached since the last breakfast, by kind (friends, door, stay = the finale Stay, story = the tenth night).
const ENDINGS := {
	"friends": [
		["laura", "I hear {you} and {who} are firm friends now. Best kind of entry. I've given it its own page."],
		["nero", "{who} and {you}: friends. Good. The ship needs more of those than it needs anything else."],
		["mara", "Friends! You and {who}! Best friends! Can I be best friends too? I'm being best friends."],
	],
	"door": [
		["lucene", "A goodnight kiss at the door, {you} and {who}. The best kind of chapter ending. It means there's another chapter."],
		["martin", "A kiss at the door, I hear. Sure thing: that door opens again someday."],
		["clem", "Goodnight at the door with {who}? Slow and sweet. One mark. I'm saving the second."],
	],
	"stay": [
		["zephir", "{you} and {who}. I saw this one coming a long way back. It ends well. That's all you get."],
		["laura", "{who} and {you}. I've moved you onto the same line of the log. It looks right there."],
		["nero", "{you} and {who}. Captain's orders: be happy. That's an order. I'll check."],
	],
	"story": [
		["lucene", "Everyone knows about {you} and {who} by now. Ten chapters. I'm calling it a novel."],
		["aria", "To {you} and {who}! Welcome... to everything. I mean it this time. Welcome."],
		["wilhelm", "{who} and {you}. Ten nights and a great deal of tea. I'm proud of you both. Quietly."],
	],
}

## Nothing new to gossip about: kind teasing from the crew.
const TEASE := [
	["nero", "{you}, you're the only one who came to breakfast on time. Laura's thrilled. I'm disappointed."],
	["laura", "{you}, would you sign the log? Everybody signs at breakfast. It's a new rule. I made it this morning."],
	["zephir", "{you}. You're about to drop your toast. ...There."],
	["lucene", "{you}, I need a name for a mysterious new crewmate. No reason. Can I borrow yours?"],
	["clem", "{you}, joke for the board, quick. Anything. Nero's on zero, you can't do worse."],
	["mara", "{you}! Sit next to me! Or next to Gerald! I brought Gerald. He's very quiet."],
	["martin", "{you}, sure thing you'll have a lovely day. I'm never wrong. Sometimes I'm early."],
	["wilhelm", "{you}. Tea or barley? ...I've poured both. I'll have the spare."],
]
## Several nights together on this shore leave already ({n} = how many).
const RUNNING := [
	["laura", "Shore leave total so far: {n} nights logged 'Nothing to report'. The log has never held so much nothing."],
	["nero", "{you}, you're the most popular person on this ship. I'm thinking of making you captain so I can nap."],
	["martin", "Sure thing: the corridor past the cabins is the quietest it's ever been. Everyone takes the long way round now."],
]

## Replies from the person the gossip is about.
const CAUGHT := {
	"aria": ["Welcome to— no. I'm not welcoming this. I'm eating.", "It was a lovely evening, it wasn't on the schedule, and that's the best part.", "Please don't make me blush before nine. I have plans.", "I'll allow it. I'm off duty. Off-duty me allows things."],
	"matilda": ["I'll be at the other end of the table. Facing the gate.", "Yes. And? Eat your breakfast.", "That's classified. Pass the salt.", "Fine. It was good. Don't make it a whole thing."],
	"wilhelm": ["It was a good evening. I'm a simple man.", "...More tea, anyone? Everyone? Please.", "I'd blush, but I'm too old for it. I'm blushing.", "Be kind, Nero. It was a good evening, and I'd like to keep it that way."],
	"martin": ["Sure thing it was a good evening. I only bet on sure things.", "No comment, and bless you all.", "I'd tell you, but the odds of you behaving are low.", "A gentleman doesn't tell. A priest tells even less."],
	"clem": ["One mark for the gossip. Two for the delivery.", "Tab's open, and it's none of your business. With love.", "I'll tell you a joke instead. No? Fine. It was a good evening.", "The board says: mind your own eggs."],
	"delia": ["Eat your breakfast, all of you. It's warm and you're nosy.", "I'm not answering until everyone's had a roll.", "It was a good evening. There. Now butter something.", "The hall taught me not to gossip in front of the forks. The forks gossip. You can hear them."],
	"charlotte": ["I'm not going red. That's the flame. I'm practising.", "Everybody stop. I'm warming the barley and you're making it boil.", "It was nice. Small. On purpose. Moving on.", "Lucene, if that goes in a chapter, I want a better hat."],
	"mara": ["It was so nice! Okay. Okay. I'm calm. It was SO nice.", "I'm not telling. I'm telling Nadir. In a letter. With drawings.", "Nobody punch anybody. I'm in a good mood.", "Gerald says no comment. I agree with Gerald."],
}
## The morning after a night together.
const MORNING := {
	"aria": ["Good morning to everyone. That's all I'm saying. It's a very good morning.", "Nobody look at my hair. My hair is off duty.", "I'm not blushing. It's the steam off the springs. It gets everywhere."],
	"matilda": ["Noted. Moving on. Pass the eggs.", "Nothing to report. Eat your breakfast.", "I slept facing the door. Mostly."],
	"wilhelm": ["...I'll make more tea.", "I slept very well, thank you for asking. Nobody asked. I'll make tea.", "Big man, small chair, red face. Pass the honey, please."],
	"martin": ["Sure thing. That's all I'll say. Sure thing.", "I said a very short prayer this morning. It was mostly 'thank you'.", "Odds of me answering that: zero. Pass the toast."],
	"clem": ["No comment. Tab's open. Eat your eggs.", "Nothing to report. Professionally. Eat your eggs.", "That mark's mine, actually. I'm keeping it."],
	"delia": ["I was up at five anyway. I'm always up at five. ...I was up at five.", "Eat your roll. It's warm. Everything's warm. Stop looking at me.", "The hall would say 'let it ring'. Then it would say 'tune the kettle'. So."],
	"charlotte": ["Nobody look at me or I'll set the toast on fire. On purpose.", "I'm fine. I'm warm. It's the normal amount of warm.", "Small. On purpose. That's all you're getting."],
	"mara": ["Hi! Hi. Hello. I'm calm. I'm so calm. Who wants eggs?", "I sat very still last night. For a bit. ...Don't laugh!", "I'm writing to Nadir about the weather. Only the weather!"],
}
## When an opportunity is ready for them.
const READY_REPLY := {
	"aria": ["I'm just in a good mood! Is that allowed? I checked: it's allowed.", "I might have a question for you this evening. It isn't on a form."],
	"matilda": ["My evening's clear. Strategically.", "I've stopped checking the gate. That's all I'll say."],
	"wilhelm": ["I'll put the kettle on early tonight. In case. Only in case.", "...I'll leave the lamp on. If you like."],
	"martin": ["I don't bet on maybes. Tonight isn't a maybe.", "Sure thing. If you'll have me."],
	"clem": ["Stool's free this evening. Right side of the counter.", "Tab's open tonight. If you want it."],
	"delia": ["I'm not tuning anything tonight. Not even the kettle. Just so you know.", "Come by the dock later. The chimes are in a good mood."],
	"charlotte": ["I'm in a good mood. Don't jinx it. ...Come by later?", "My flame's very steady today. I'm telling you that for no reason."],
	"mara": ["I can sit still tonight. I've been practising. For you. Shut up, Nero.", "Hi. Hello. Evening? This evening? You and me? Okay. Good."],
}

## ---- The double-booking farce: two dates both want the seat beside you. You pick; nobody loses anything. ----
const FARCE_SETUPS := [
	"{a} and {b} pull out the chair beside yours at exactly the same moment. There is one chair.",
	"{a} and {b} arrive at your elbow with a plate of breakfast each. Both plates are, somehow, the good plate.",
	"The seat beside yours is free. {a} and {b} both notice. Both start walking. Both start walking faster.",
	"{a} and {b} each hand you a cup of barley. You now have two cups and one pair of hands.",
	"{a} and {b} have both saved you a seat, at opposite ends of the table, and both are waving.",
]
const CLAIM := {
	"aria": ["I saved this seat! Officially! There's a little card with your name on it. I made it at six.", "Welcome to your seat! I mean, my seat. Our seat. Sit?"],
	"matilda": ["I secured this position at dawn. Sit. Back to the wall; you'll love it.", "This chair has a clear view of the gate. I'm offering it to you. That's huge."],
	"wilhelm": ["I brought the honey. And a cushion. And, ah, a second cushion. Was that too much?", "Sit here. I've warmed the bench. Not on purpose. I'm just warm."],
	"martin": ["I'd bet on this seat. Sure thing. Best view of the sea, and of me.", "I've blessed this chair. Twice. It's very holy now."],
	"clem": ["The right side of the counter. Well, of the table. Sit.", "I've chalked your name on this seat. It doesn't come off. Sit."],
	"delia": ["I've hung your chime on this chair. You know what that means.", "Sit here. I've buttered your roll. Both halves. That's serious."],
	"charlotte": ["I warmed this seat. With a small flame. On purpose. Sit before it cools.", "Sit here. I'm not asking. Well. I'm asking. Sit?"],
	"mara": ["Sit by me! I fixed this chair! It was fine, but I fixed it anyway!", "I saved you the seat! I sat on it so nobody would take it. It's warm. Sorry."],
}
## One of the friends watching (never one of the two).
const CROWD := [
	["nero", "Nobody move. This is the best thing that's happened all holiday."],
	["laura", "I'm logging this as it happens. Take your time, {you}."],
	["zephir", "I've seen how this ends. I'm not telling. Eat your egg."],
	["lucene", "Don't mind me. I'm writing. I mean eating. Writing."],
]
const CHOSEN := {
	"aria": ["You picked me! I mean. Welcome. Welcome to my side of the table.", "Oh! Good. Good. I'm going to be very normal about this."],
	"matilda": ["Good choice. Tactically sound.", "...Thanks. Sit closer. The gate's that way."],
	"wilhelm": ["Oh. Oh, good. Mind the second cushion.", "I'll pour your tea. I'm very happy. I'm pouring very carefully."],
	"martin": ["Sure thing. I knew it. I didn't, but I hoped.", "Bless you. And your excellent taste."],
	"clem": ["One mark for you. Best decision at this table all week.", "Sit. Tab's open. Breakfast's on me."],
	"delia": ["Good. Eat while it's warm. Stop smiling, eat.", "Here. I saved you the best roll. I only save it for one person."],
	"charlotte": ["Oh. Good. Fine. I'm perfectly calm. Your barley's warm.", "You picked me. Nobody say anything or I'll toast the jam."],
	"mara": ["YES! I mean. Yes. Good. I'm calm. Sit sit sit.", "Hi! You're here! I'm going to sit so still for you!"],
}
## The one you didn't sit beside: gracious, funny, and fine.
const GRACIOUS := {
	"aria": ["That's fine! I'll welcome the empty chair. Welcome, chair. ...I'll get you at lunch.", "Lovely choice! I'll sit here and be a wonderful hostess to the jam."],
	"matilda": ["Fine. Tactical withdrawal. I'll take the seat facing the gate, which was always the plan.", "Noted. I'll get you at dinner. I'm a patient woman."],
	"wilhelm": ["That's all right. More cushion for me. ...I'll have both cushions.", "Good, good. Enjoy your breakfast. I'll be over there, being large and happy for you."],
	"martin": ["Ah. Well. I never bet on breakfast. Sure thing I win lunch.", "Bless you both. I'll sit with Nero. Nero needs the blessing more."],
	"clem": ["No mark for that. ...Fine. Half a mark. I'm a fair woman.", "Tab's still open. See you at the counter tonight, traitor. I've known worse traitors. With love."],
	"delia": ["That's all right. I'll ring your chime myself. It's very pretty. You'll be sorry.", "Fine. More butter for me. The hall always says: never fight over a fork, tune another."],
	"charlotte": ["That's fine. Completely fine. I'll warm Nero's tea instead. Very small. Very on purpose.", "Hmph. Good. I didn't want company. ...Save me the honey."],
	"mara": ["That's okay! Gerald saved me a seat. Gerald always saves me a seat.", "Aww. Okay! I'll sit with Nero. I'll be so loud he has to wake up."],
}
