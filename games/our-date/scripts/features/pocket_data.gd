extends RefCounted
## Messages between evenings: all the words. Logic and the slate screen: scripts/features/pocket.gd.
## Setting: the crew is on holiday at Halcyon Springs, a seaside resort with hot springs; the Contrary is tied up at
## the pier. The resort lends every guest a pocket slate; after each evening it lights up with the crew's Pier Post
## (everyone, banter about the day) and now and then a private message from one of the eight dates.
##
## Group lines are [who, text]: who is a crew id, "n" (a small note in the margin), or "@who" / "@b" / "@o" (the
## person the line is about, the one you sat beside at breakfast, the other one). Tokens: {you} (your name),
## {who}, {b}, {o}, {place}, {game}.
## Private threads: {key, when, open, replies, [pa], [recall], [need_q]}
##   when     "after" (from tonight's date), "missed" (someone you haven't seen for a few evenings, kindly), "any"
##   open     their opening slips
##   replies  [[what you send, [their answer slips], need, amount], ...]  need: closeness, rest, own, intimacy.
##            Amounts are small and never below zero: replying is a kindness, not a test.
##   pa       a slip tied to a guest-card answer: {"q": question key, "by": {answer id: text}}; left out when unanswered
##   recall   {"from": an earlier thread of theirs, "by": [one slip per reply you gave there]}: they remember
##   need_q   a guest-card text answer the thread can't do without ({fav_food}, {place_missed})
##   Threads also take Profile.fill tokens: {name}, {nickname}, {fav_food}, {place_missed}, {they}, {them}...
## Nothing explicit (flirty and warm only), nothing heavy, no real clock: messages are dated by evening, never by time.
## Nights are only ever hinted at, and only by the eight verified adults.

## The friendship-only crew on the Pier Post (the eight dates come from data.gd CAST). Colours as in breakfast_data.gd.
const FRIENDS := {
	"nero": {"name": "Nero", "color": "#e2a72e"},
	"laura": {"name": "Laura", "color": "#c95a54"},
	"zephir": {"name": "Zephir", "color": "#7f6bd0"},
	"lucene": {"name": "Lucene", "color": "#e98fa6"},
}
const ADULTS := ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]

const GROUP_NAME := "Pier Post"
const GROUP_SUB := "the whole crew"

# --- The Pier Post: the rotating pool (no repeats until every beat has played) ------------------------------------
## "if": "nights" plays only once someone has spent a night together this shore leave (adult speakers only).
const GROUP := [
	{"id": "roll_call", "lines": [
		["laura", "Roll call for the Pier Post. Reply 'here'."],
		["mara", "HERE"],
		["zephir", "Here. Also slightly there. Briefly."],
		["nero", "Captain's in the springs. Captain is soup."]]},
	{"id": "capitals", "lines": [
		["wilhelm", "HOW DO I MAKE THE LETTERS SMALL"],
		["clem", "You don't. You're a capitals man now. Embrace it."],
		["wilhelm", "OK. THANK YOU, CLEM."]]},
	{"id": "towel", "lines": [
		["matilda", "Whose blue towel is on the pier rail?"],
		["nero", "Mine. It's drying."],
		["matilda", "It's been drying for three days. It's moved twice. I think it lives there now."]]},
	{"id": "seal_rematch", "lines": [
		["mara", "Matilda, the seal's back. It's looking at you."],
		["matilda", "Tell it dawn. Perimeter of the bay. It can bring friends."],
		["lucene", "I'm coming to watch. With a notebook."]]},
	{"id": "chime_census", "lines": [
		["delia", "Chime census: forty shells hung on the dock, thirty-eight ringing, two missing."],
		["clem", "Barkeep's tax."],
		["delia", "That's one chime. Who has the other one?"],
		["wilhelm", "...A gull. It asked very nicely."]]},
	{"id": "gazebo", "lines": [
		["lucene", "Nobody read the resort paper today, please."],
		["charlotte", "Too late. The witch in chapter ten sets a gazebo on fire."],
		["lucene", "It's fiction!"],
		["charlotte", "It's a very accurate gazebo."]]},
	{"id": "hats", "lines": [
		["zephir", "The wind turns at sundown. Hold on to your hats."],
		["nero", "Spoiler."],
		["zephir", "Your hat is already in the sea, Nero. I'm early for once."]]},
	{"id": "bell_practice", "lines": [
		["martin", "Bell practice on the pier. Apologies to the gulls."],
		["aria", "The gulls have filed a complaint. I'm handling it. Off duty. Gently."],
		["martin", "Sure thing they'll settle for bread."]]},
	{"id": "chamomile_orders", "lines": [
		["wilhelm", "Chamomile orders for tonight. Raise a hand."],
		["mara", "hand raised!!"],
		["laura", "Two cups, please. One is for my ledger. It's had a day."],
		["wilhelm", "The ledger gets a saucer."]]},
	{"id": "eleven_chairs", "lines": [
		["wilhelm", "Fixed deckchair number eleven."],
		["matilda", "There are ten deckchairs."],
		["wilhelm", "There are eleven now. I had spare wood."]]},
	{"id": "hammer_nap", "lines": [
		["mara", "The hammer is napping in the boathouse. Nobody wake it."],
		["zephir", "It wakes later. Loudly."],
		["mara", "That's just me finding it again."]]},
	{"id": "tide_treaty", "lines": [
		["aria", "Drafted a treaty between the sandcastle and the tide."],
		["nero", "Who won?"],
		["aria", "The tide signed it and then ignored it completely. Very tide behaviour."]]},
	{"id": "band_card", "lines": [
		["clem", "Postcard from the band: 'Back rooms fine. Regulars miss your jokes. Not much.'"],
		["delia", "That's love, from a band."],
		["clem", "That's a full declaration, from that band. They signed it in four keys."]]},
	{"id": "hall_rule", "lines": [
		["delia", "Hall rule for the springs: never go in straight after a long round. You ring for an hour."],
		["nero", "I'd like to hear Delia ring."],
		["delia", "You'd have to do the round first."]]},
	{"id": "hand_toast", "lines": [
		["charlotte", "Made toast. With my hands. Didn't burn the kitchen."],
		["laura", "Logged, with a gold star."],
		["charlotte", "Don't make it a thing."],
		["charlotte", "Make it a small thing."]]},
	{"id": "pigeon_roof", "lines": [
		["laura", "The Interstellar Pigeon has been seen on the bathhouse roof."],
		["nero", "Leave it. It's on holiday."],
		["zephir", "It's been on holiday longer than we have. Much longer."]]},
	{"id": "crab_race", "lines": [
		["mara", "Crab race on the sand! I've got the one with the wobble. Underdog."],
		["martin", "Sure thing on the underdog. My one rule bends for crabs."],
		["mara", "IT WON"]]},
	{"id": "steamed_paper", "lines": [
		["lucene", "Does anyone have paper? Mine steamed again."],
		["laura", "I have forty postcards and a spare ledger."],
		["lucene", "I'll take the ledger. For research."],
		["laura", "Return it with a chapter."]]},
	{"id": "robe_belt", "lines": [
		["nero", "Robe inspection at the springs. Everyone's passed."],
		["matilda", "Your belt's on backwards."],
		["nero", "That's the style."]]},
	{"id": "other_pocket", "lines": [
		["martin", "Lost my little bell."],
		["clem", "Check your other pocket."],
		["martin", "...Found it. Sure thing it was there all along."]]},
	{"id": "day_off_lesson", "lines": [
		["aria", "Somebody tell me what people do on a day off."],
		["matilda", "Sit."],
		["aria", "And then?"],
		["matilda", "Keep sitting."],
		["aria", "That's advanced."]]},
	{"id": "sea_glass", "lines": [
		["wilhelm", "Found a piece of green sea glass. Smooth as a cup."],
		["lucene", "That's a whole story, that is."],
		["wilhelm", "It was a whole bottle, once. I'll find the rest of it."]]},
	{"id": "standings", "lines": [
		["clem", "Joke standings: Martin four, the resort host one (pity), Nero zero."],
		["nero", "I'm building suspense."],
		["clem", "You're building a zero."]]},
	{"id": "hello_nadir", "lines": [
		["mara", "Letter to Nadir goes out with the post boat. Anyone want to say hi?"],
		["wilhelm", "Hello, Nadir. Your sister is very strong and very kind."],
		["mara", "He's going to frame that. I'm going to frame that."]]},
	{"id": "shutters", "lines": [
		["matilda", "Checked the shutters on the bathhouse. Nobody asked."],
		["laura", "Thank you anyway."],
		["matilda", "That's what I came for."]]},
	{"id": "count_thirty", "lines": [
		["charlotte", "Held the little flame for a count of thirty."],
		["delia", "Thirty! Come and warm my forks. Cold brass goes sharp."],
		["charlotte", "Only if nobody watches."],
		["mara", "Nobody's watching!! We're cheering!!"]]},
	{"id": "elbow", "lines": [
		["zephir", "Somebody's going to knock the jam over at lunch."],
		["aria", "Who?"],
		["zephir", "I'm not saying. ...Move your elbow, Aria."]]},
	{"id": "warm_look", "lines": [
		["nero", "Moorings check: done."],
		["laura", "You checked them?"],
		["nero", "I looked at them warmly from the springs. They felt checked."]]},
	{"id": "green_pen", "lines": [
		["aria", "The serial in the resort paper had a hostess in it today."],
		["lucene", "Coincidence."],
		["aria", "She has a green pen."],
		["lucene", "Huge coincidence."]]},
	{"id": "shell_count", "lines": [
		["delia", "Shell count from the walk: twelve shells, one hermit crab (returned)."],
		["clem", "The crab gets a mark for patience."]]},
	{"id": "best_sunbed", "lines": [
		["nero", "Somebody put a towel on the best sunbed before dawn."],
		["matilda", "It's the Pigeon."],
		["nero", "...Respect."]]},
	{"id": "pool_ranking", "lines": [
		["laura", "Ranking the hot pools, for the log."],
		["nero", "One: hot. Two: hot. Three: the one I'm in."],
		["laura", "That isn't a ranking."],
		["nero", "It's a way of life."]]},
	{"id": "lighthouse", "lines": [
		["wilhelm", "A small boy asked me if I'm a lighthouse."],
		["mara", "What did you say?"],
		["wilhelm", "I said yes. I stood very still and blinked."]]},
	{"id": "odds_revised", "lines": [
		["martin", "Odds the sun comes out tomorrow: sure thing."],
		["zephir", "Cloudy till late morning."],
		["martin", "...Odds, revised. Gracefully."]]},
	{"id": "sun_hat", "lines": [
		["aria", "The resort lent me a sun hat. It has a ribbon. I feel like a different person."],
		["charlotte", "You look like a very nice cake."],
		["aria", "Thank you?? I think??"]]},
	{"id": "barley_crate", "lines": [
		["wilhelm", "Who left barley on a crate on the dock again?"],
		["nero", "It was ageing."],
		["wilhelm", "It's barley, Captain. Not wine."]]},
	{"id": "lost_found", "lines": [
		["laura", "Lost and found: one sandal, one bell (Martin's, found), one sense of urgency (Aria's)."],
		["aria", "I'll collect it later. No rush."],
		["laura", "Growth. Logged."]]},
	{"id": "forecast", "lines": [
		["clem", "A man on the pier just started the forecaster joke. My joke. The one I never finish."],
		["delia", "Did he finish it?"],
		["clem", "No. Nobody finishes it. That joke is a free agent."]]},
	{"id": "thinking_kettle", "lines": [
		["delia", "Up at dawn for the round. The springs steam differently at dawn. Like a kettle thinking."],
		["wilhelm", "I like a thinking kettle."],
		["delia", "You'd like dawn."],
		["wilhelm", "I'd like it later. Much later. With you bringing the tea."]]},
	{"id": "twelve_still", "lines": [
		["mara", "Sat still on the pier for twelve whole minutes!"],
		["laura", "New record. Logged."],
		["mara", "A crab sat with me. It was very supportive."]]},
	{"id": "no_stick", "lines": [
		["charlotte", "Somebody bet me I can't toast a marshmallow without a stick."],
		["martin", "Not me. I only bet on sure things."],
		["charlotte", "...That's the nicest insult anyone's ever given me."]]},
	{"id": "homesick_kettle", "lines": [
		["wilhelm", "The resort kettle whistles in a different key from ours."],
		["martin", "B flat."],
		["wilhelm", "It sounds like it misses the ship."]]},
	{"id": "woke_yesterday", "lines": [
		["zephir", "Fell asleep on the sand and woke up yesterday."],
		["lucene", "Is that true?"],
		["zephir", "No. But it would have been very relaxing."]]},
	{"id": "too_tall", "lines": [
		["matilda", "Reading a novel. Off duty."],
		["lucene", "Which one?"],
		["matilda", "Yours. Chapter seven's guard is too tall."],
		["lucene", "...I'll fix her height."]]},
	{"id": "blank_list", "lines": [
		["aria", "New list: things I didn't do today. It's going very well."],
		["laura", "Can I see it?"],
		["aria", "It's blank. That's the point. I'm so proud."]]},
	{"id": "gull_name", "lines": [
		["lucene", "I need a name for a gull who steals hats."],
		["clem", "Gerald."],
		["mara", "GERALD IS TAKEN."]]},
	{"id": "announcement", "lines": [
		["nero", "Captain's announcement: nothing."],
		["laura", "That isn't an announcement."],
		["nero", "That's the whole holiday plan. It's working beautifully."]]},
	{"id": "echo", "lines": [
		["martin", "The bathhouse has an echo. I may have sung."],
		["clem", "You did. A mark for volume."],
		["martin", "Sure thing I deserve two."]]},
	{"id": "good_boot", "lines": [
		["matilda", "Fishing off the pier. Caught a boot."],
		["wilhelm", "A good boot?"],
		["matilda", "Better than mine. I'm keeping it."]]},
	{"id": "cat_editor", "lines": [
		["lucene", "The resort cat sat on my chapter."],
		["charlotte", "Editorial note."],
		["lucene", "It purred at the ending, so I think it's good."]]},
	{"id": "pier_fork", "lines": [
		["delia", "There's a tuning fork in a gull's nest on the pier now. Long story."],
		["clem", "Short version?"],
		["delia", "Gull."]]},
	{"id": "quill_ear", "lines": [
		["laura", "Has anyone seen my spare quill?"],
		["aria", "Behind your ear."],
		["laura", "...This is exactly why I buy two."]]},
	{"id": "bear_hat", "lines": [
		["mara", "Gerald the Third has a sun hat now. Aria lent him the ribbon."],
		["aria", "He wears it better than I do."],
		["mara", "He knows."]]},
	{"id": "warm_shell", "lines": [
		["charlotte", "Warmed a shell for a kid with cold hands at the rock pools. Small. On purpose."],
		["delia", "That's the best thing anyone did today."],
		["charlotte", "Stop it. ...Keep going a bit."]]},
	{"id": "recommendation", "lines": [
		["zephir", "The sunset's going to be very good."],
		["nero", "Is that a forecast?"],
		["zephir", "It's a recommendation. End of the pier. Bring someone."]]},
	{"id": "lost_slippers", "lines": [
		["wilhelm", "The resort has no slippers in my size."],
		["clem", "Lost property, back rooms, second shelf. Odd socks, a cello bow, one enormous slipper."],
		["wilhelm", "Only one?"],
		["clem", "I'll find the other. I found harder things for a living."]]},
	{"id": "places_column", "lines": [
		["clem", "Places column: the bathhouse roof, the far beach, the tea stall with the blue door."],
		["mara", "Add the rock that looks like a goose."],
		["clem", "Added. With honours."]]},
	{"id": "blessed_boat", "lines": [
		["martin", "Blessed a fishing boat. They gave me a fish. I don't know what to do with a fish."],
		["delia", "Give it here. The resort kitchen owes me a favour. I tuned their dinner gong."],
		["martin", "Sure thing I get some back."]]},
	{"id": "treaty_flower", "lines": [
		["aria", "Pressed a flower from the springs path into my treaty folder."],
		["matilda", "That's a treaty violation."],
		["aria", "It's a treaty decoration."]]},
	{"id": "one_nero", "lines": [
		["laura", "Today in the log: seven swims, three naps, one Nero."],
		["nero", "One Nero is plenty."],
		["laura", "One Nero is a full page."]]},
	{"id": "goodnight_lucene", "lines": [
		["lucene", "Is everyone asleep?"],
		["zephir", "Not yet."],
		["lucene", "When?"],
		["zephir", "Soon. Goodnight, Lucene."]]},
	{"id": "pier_lamps", "lines": [
		["matilda", "Somebody lit every lamp on the pier at once."],
		["charlotte", "It was an accident."],
		["charlotte", "It was a nice accident, though."]]},
	{"id": "wrong_wave", "lines": [
		["wilhelm", "I SENT A WAVE TO THE WRONG SLATE"],
		["clem", "You waved at the resort kitchen."],
		["wilhelm", "They waved back. It's fine. We're friends now."]]},
	{"id": "gerald_wall", "lines": [
		["mara", "Sandcastle number two. Moat. Drawbridge. Gerald on guard."],
		["matilda", "Who's on the wall?"],
		["mara", "Also Gerald."]]},
	{"id": "settle_this", "lines": [
		["clem", "{you}, settle this: is a hot spring a bath or a soup?"],
		["nero", "Soup."],
		["delia", "A bath. Soup has vegetables."],
		["nero", "I am the vegetable."]]},
	{"id": "your_postcard", "lines": [
		["laura", "{you}, I've a postcard with your name on it. Not from me. I'm only the post."],
		["aria", "It's not from me either! ...It's a little bit from me."]]},
	{"id": "quiet_corridor", "if": "nights", "lines": [
		["matilda", "Corridor report: all quiet. Very quiet. Suspiciously quiet."],
		["martin", "Sure thing it stays that way. Everybody's taking the long way round."],
		["wilhelm", "I've oiled the hinges. Nobody needs to know why. Nobody asked."]]},
	{"id": "sign_maker", "if": "nights", "lines": [
		["clem", "The resort's run out of DO NOT DISTURB signs."],
		["delia", "I've hung a shell chime on mine. It means the same thing, but in E."],
		["charlotte", "I offered to burn the letters in. Small. On purpose. Nobody let me."]]},
]

# --- The Pier Post reacts to the day -------------------------------------------------------------------------------
## Tonight's evening. The person it's about never says the "where" line; nights only from the eight adults.
const WHERE := {
	"date": [
		["laura", "Log says {you} and {who} went to {place} tonight. The log is very pleased."],
		["nero", "Saw {you} and {who} heading for {place}. I said nothing. I'm saying it now."],
		["clem", "{who} came back from {place} humming. Mark on the board for whoever did that."],
		["mara", "{who} and {you} at {place}!! I didn't see anything. I saw a tiny bit."],
		["lucene", "{you} and {who}, {place}, this evening. Not writing it down. Writing it down a bit."],
	],
	"help": [
		["laura", "{you} spent the evening giving {who} a hand. Logged under 'good crew'."],
		["wilhelm", "Saw {you} helping {who} tonight. Good hands. Gentle work."],
		["martin", "{you} helping {who} out. Sure thing that gets remembered."],
		["aria", "{you} helped {who} with the day's jobs. Can I book you next? Off the record."],
	],
	"rest": [
		["delia", "{who} went to bed before the lamps. That's {you}'s doing. Off duty, warden. Finally."],
		["laura", "{who}: in bed early. Logged, with a gold star for {you}."],
		["zephir", "{who} will sleep well tonight. I'd know."],
		["nero", "{you} tucked {who} in early. Captain approves. Do me next."],
	],
	"night": [
		["matilda", "Walked past cabin row. Retreated in good order. Nothing to report."],
		["clem", "A certain door had its sign out again. No marks given. Marks implied."],
		["wilhelm", "I'm leaving two chamomiles outside a door in the morning. No questions."],
		["martin", "Sure thing nobody's at the dawn swim tomorrow. I'd bet the bell."],
		["delia", "Somebody's door chime rang very late. I'm not saying which. I'm saying it was perfectly in tune."],
	],
	"game": [
		["martin", "{you} and {who}: {game}. Sure thing that was close."],
		["mara", "Heard {you} and {who} playing {game}! Rematch! Teams!"],
		["clem", "{game}, {you} against {who}. Results to the board, please."],
		["laura", "Logged: one {game}, two players, nobody sulking."],
	],
	"declined": [
		["wilhelm", "Somebody made two cups of tea late tonight. Good choice. Tea's always a good choice."],
		["delia", "Two cups and a quiet evening. Lovely night for it."],
	],
}
## What the person it's about says back on the Pier Post (date, help, rest, game). Two each, rotated.
const CAUGHT := {
	"aria": ["It was strictly off duty! Strictly! ...It was lovely.", "Please don't log my face. I know what my face was doing."],
	"matilda": ["Nothing to report.", "Confirmed. Good evening. Moving on."],
	"wilhelm": ["IT WAS VERY NICE. sorry. it was very nice.", "Thank you, everyone. Gently. Please stop."],
	"martin": ["A sure thing, start to finish.", "I've no comment, and I'm smiling."],
	"clem": ["Two marks. Not telling for what.", "The board's private tonight. Board's closed."],
	"delia": ["I'm humming. I know I'm humming. I'm not explaining.", "It was nice. It was very nice. Pass the tea."],
	"charlotte": ["It was fine. Stop it. It was very fine.", "Nobody say anything nice. I'll set something on fire."],
	"mara": ["IT WAS SO GOOD. sorry. it was so good.", "I'm being calm about it! This is calm!"],
}
## After a night, from the person themselves (one each).
const NIGHT_CAUGHT := {
	"aria": "Good night, everyone. Very good night. Normally good. Normal amount of good.",
	"matilda": "Nothing to report. I mean it differently this time.",
	"wilhelm": "I'm having a lie-in. First one in twenty years.",
	"martin": "I'm skipping dawn prayers. I've already said thank you.",
	"clem": "Board's closed till lunch. Galley too. Barkeep's holiday.",
	"delia": "Skipped the dawn round. First time in years. The forks will hold their pitch.",
	"charlotte": "Nobody look at my door. The handle's a bit warm. That's all.",
	"mara": "I'm being SO quiet. This is me, quiet. Goodnight."
}

## A story or route ending tonight (grp: stay, door, friends, story). Not from the person it's about.
const ENDINGS := {
	"stay": [
		["laura", "Big night in the log. Very small entry. A heart, mostly."],
		["clem", "Board's closed for the night. Out of respect. And chalk."],
	],
	"door": [
		["martin", "A goodnight at the door. Sure thing that's a beginning, not an ending."],
		["aria", "A kiss at the door is a very good treaty. I'd know."],
	],
	"friends": [
		["nero", "{you} and {who}: friends for life. Best kind of crew there is."],
		["mara", "{you} and {who} are FRIENDS. Proper ones! Hug incoming!"],
	],
	"story": [
		["lucene", "Something finished tonight between {you} and {who}. I can tell. I won't write it. Much."],
		["matilda", "Something settled tonight. Good. Some things should."],
	],
}

## The morning's breakfast, followed up. FARCE: you picked a seat in the double-booking; @b sat beside you, @o didn't.
const FARCE := [
	[["@b", "Thanks for the seat at breakfast, {you}. Saving you one at dinner too."],
		["@o", "No hard feelings about breakfast, {you}. I got the jam. I won really."]],
	[["laura", "Breakfast seating, logged: {you} beside {b}. {o} took it beautifully."],
		["@o", "I did. I had two pastries about it. Very gracious pastries."]],
	[["nero", "Breakfast was the best show on this coast this morning."],
		["@b", "It wasn't a show. ...It was a bit of a show."]],
]
## A follow-up to this morning's breakfast beat (ids from breakfast_data.gd BEATS), when there is one.
const BREAKFAST := {
	"eggs": ["delia", "Spring eggs again tomorrow. Forty minutes. I've timed them on my fingers again."],
	"robe": ["laura", "Update: the slippers have been logged. I'm at peace with it."],
	"toaster": ["charlotte", "The toaster and I are still on speaking terms. Small victories."],
	"board": ["clem", "Still no mark for Nero. Day's not over. Yes it is."],
	"gull_log": ["mara", "The gull came back. We've made up. It's called Morning now."],
	"chamomile": ["wilhelm", "Breakfast chamomile was a success. Laura has it in writing."],
	"bread_bet": ["martin", "I've paid Delia her breakfast. She's added interest. In chimes."],
	"tax": ["nero", "Clem took half my barley again this afternoon. Barkeep's tax is getting out of hand."],
	"gerald": ["mara", "Gerald had a lovely day. No hits. Just a nap in the sun."],
	"pigeon": ["laura", "The Pigeon is still on the sunbed. Four croissants now."],
	"seal": ["matilda", "The seal won again. I let it. Again."],
	"buffet": ["aria", "The jam ceasefire held all day. Diplomacy works."],
	"deckchairs": ["wilhelm", "All the deckchairs still holding. I checked. Once. Twice."],
	"sunrise": ["lucene", "I used Wilhelm's sunrise in a chapter. Pink, then gold. He says it's mine now."],
	"postcards": ["laura", "Thirty-nine postcards left. Gerald's has been sent."],
	"home_post": ["delia", "The apprentices wrote again. The low E has stopped sulking. I don't trust it."],
	"treaty": ["aria", "The pastry treaty has been honoured. By me. I ate the pastry."],
	"little_flame": ["delia", "The teapot held Charlotte's little warmth all morning. It hummed in G till noon."],
}

## A calendar beat played tonight (keys from calendar_data.gd). Birthdays: Laura's line, then the birthday person's.
const CAL := {
	"birthday": ["laura", "Happy birthday, {who}! Logged in gold. The candles were Charlotte's best work yet."],
	"lantern": [["lucene", "The lanterns are still going up off the beach. I'm keeping one for a chapter."], ["nero", "Mine went sideways. Very Contrary of it."]],
	"storm": [["matilda", "Storm's passing. Shutters held. Everyone's accounted for."], ["wilhelm", "Chamomile for the whole bathhouse. Even the cat had some. Not chamomile. Milk."]],
	"springs": [["delia", "Hot-Springs Night! Everyone's pink. Some of us were pink before we went in."], ["clem", "Mark to the springs for best host of the leave."]],
}
const BIRTHDAY_THANKS := {
	"aria": "Thank you, everyone! I didn't organise any of it. That's the best present.",
	"matilda": "Thank you. I didn't check the exits once. Very good party.",
	"wilhelm": "THANK YOU. I'm still holding the cake. I'm being careful with it.",
	"martin": "Sure thing that was the best birthday I've had. Thank you all.",
	"clem": "Best birthday ever. Mark for everyone. Even Nero.",
	"delia": "Somebody tuned forty shells to play me happy birthday. I'm still pink about it.",
	"charlotte": "Thanks. Whatever. ...Thank you. Really.",
	"mara": "BEST BIRTHDAY. I hugged everyone twice. Sorry. Not sorry.",
}

# --- Private chats -------------------------------------------------------------------------------------------------
## What they say first, in an "after" or "any" thread on the evening they spent with you (act from main.gd).
const ACT := {
	"aria": {
		"date": "Home safe. I've written tonight down. Not on a list. In the margin, where the good things go.",
		"help": "The treaty notes are DONE. You did half. I'm putting your name in the footnotes. Very small. Very official.",
		"rest": "I'm in bed and it isn't even dark. This is your fault. I'm lying here being rested at the ceiling.",
		"night": "I've found one of your socks in my treaty folder. I'm filing it under ongoing negotiations.",
		"game": "I've been doing the steps in my room. You're a very good partner. In Step. And otherwise. Separate notes.",
	},
	"matilda": {
		"date": "Back in my room. Locks checked. Window checked. Smiled at the door for a bit. Not in the report.",
		"help": "Kit's oiled, orders are done. First time in years I've finished early. Bad influence. Do it again.",
		"rest": "In bed. Facing the door, but in bed. Your doing.",
		"night": "Morning report: slept through. Didn't check the door once. That's never happened.",
		"game": "You held still. I noticed. I notice everything. I noticed that more.",
	},
	"wilhelm": {
		"date": "I'm back. It was a very good evening. I'm still smiling at the kettle.",
		"help": "My hands are tired in the good way. Thank you for giving them something gentle to do.",
		"rest": "I'm under three blankets. Someone put them there. I didn't argue. I'm learning.",
		"night": "I made two cups this morning out of habit. One was yours. I drank it for you. It was very good.",
		"game": "Two Cups! You poured like a professional. I'll tell everyone. Gently.",
	},
	"martin": {
		"date": "Home. Sure thing I'll sleep like a stone. A happy stone.",
		"help": "The flock's happy and the chapel's swept, and I had help. Odds I say thank you enough: low. Thank you.",
		"rest": "In bed early. Rang the bell once, very softly, so it knew I was resting.",
		"night": "Rang the bell this morning and it sounded brighter. I've no idea why. I've every idea why.",
		"game": "You called every one. I've never been so happy to be read like a card.",
	},
	"clem": {
		"date": "Back at the counter. Chalked one mark for tonight. Then another. Then I stopped, the board's only so big.",
		"help": "Galley rush handled! You carried four plates at once. FOUR. You're hired. Bad hours. Great company.",
		"rest": "Chairs up, lights down, feet up. You made me. I'm furious. I'm so comfortable.",
		"night": "Chalked one mark on the inside of my door. Nobody else gets to see that column.",
		"game": "Last Orders! You poured right to the line. Nearly. I'm counting it. Your tab's open.",
	},
	"delia": {
		"date": "Home. Still humming tonight's last note. I checked it against the fork. Perfectly in tune. Of course it was.",
		"help": "The round's done and every fork's logged. You did half. I've written your name in the log, in the margin, very neatly.",
		"rest": "In bed before the forks. The forks are going to talk about me. Let them ring.",
		"night": "Woke at dawn out of habit. Lay back down out of a new habit. Nobody ever logged that one.",
		"game": "You kept the note ringing! Right to the end. I'm giving you a fork of your own. Don't drop it on the dock.",
	},
	"charlotte": {
		"date": "I'm back. It was fine. It was very fine. Don't read that twice.",
		"help": "Held the small flame for a whole minute, with you counting. Shut up. I mean thank you. Both.",
		"rest": "Went to bed early because you said so. Not because you said so. Because I was tired. Because you said so.",
		"night": "The candle on my sill lit itself this morning. Small. Warm. On purpose. Don't ask me how. You know how.",
		"game": "You held the flame steady. Your hands were very steady. That's all. That's the message.",
	},
	"mara": {
		"date": "HOME! Sorry. Home. I'm being calm. I'm lying on my bunk being calm. I'm vibrating a bit.",
		"help": "Sat still for ten minutes and wrote half a letter to Nadir, with you there!! He'll think someone swapped me.",
		"rest": "In bed! Early! I didn't fix anything on the way! Gerald is very proud.",
		"night": "I asked first and you said yes, and I keep thinking about that. In the best way.",
		"game": "You hit on the swing! You kept still in between! You're a natural! I'm so loud right now!",
	},
}

const THREADS := {
	"aria": [
		{"key": "aria_tell", "when": "after",
			"open": ["Quick question, not work.", "Is it normal to want to tell someone about your evening when they were there for all of it?"],
			"replies": [
				["Completely normal. Tell me anyway.", ["Then: it was lovely. Someone made me laugh right where I usually check the schedule.", "I didn't check it once."], "closeness", 3],
				["Only if they want to hear it again. I do.", ["Good. Second telling: still lovely. Slightly more dramatic. I've added a breeze."], "closeness", 3],
				["Normal for you. You'd write minutes for a sunset.", ["I WOULD. Item one: the sun goes down. Item two: someone next to me. Item three: see item two."], "closeness", 2]]},
		{"key": "aria_pillows", "when": "after",
			"open": ["The Hall would want me to ask a guest about their stay.", "I'm not asking for the Hall. I'm asking for me. Is everything all right? Have you enough pillows?"],
			"pa": {"q": "blanket", "by": {
				"pile": "Your card says you build a nest of every blanket. I've asked the desk for four more. Under a false name.",
				"steal": "Your card says you steal blankets. I've hidden a spare in your cupboard. Let's see how long it lasts.",
				"one": "One blanket, tucked in at the corners, says your card. I can do corners. I trained for corners.",
				"kick": "Your card says you kick the blankets off by midnight. I've asked for a lighter one, and a sheet that won't take it personally."}},
			"replies": [
				["Plenty of pillows. Plenty of you, too.", ["Plenty of me! Is that... good? I'm reading that as good. I've decided."], "closeness", 3],
				["One short of perfect. Bring yours.", ["...I'm going to sit down for a moment. Ask me again tomorrow, so I can say yes properly."], "closeness", 4],
				["Stop hosting and go to sleep, Aria.", ["Stopping. Stopped. Goodnight, guest. ...Goodnight, you."], "rest", 4]]},
		{"key": "aria_face", "when": "after",
			"open": ["Matilda says I've 'got a face on' since this evening.", "What face? I don't have a face. Do I have a face?"],
			"replies": [
				["You have the nicest face. Matilda's right.", ["Now I've got a different face. You can't keep doing this to me."], "closeness", 3],
				["It's your no-clipboard face. It suits you.", ["The no-clipboard face. I'll practise it in the mirror. Without a clipboard. Terrifying."], "own", 3],
				["I'll inspect it in person next time.", ["A formal inspection. I'll prepare. I won't prepare. I'll try very hard not to prepare."], "closeness", 3]]},
		{"key": "aria_shell", "when": "missed",
			"open": ["No need to answer, this isn't a summons.", "I saw a shell shaped like a tiny clipboard and thought of you. Then I thought, what a strange thing to think of someone with. Then I sent this anyway."],
			"replies": [
				["Keep it for me? I'll come and collect.", ["It's in my pocket. Reserved, under your name. Not a false one this time."], "closeness", 3],
				["Strange is lovely. Send more.", ["More! Shell report: one very round one, and one that looks like Nero asleep. Updates to follow."], "closeness", 2],
				["Sorry I've been scarce. I think of you.", ["You're not scarce, you're on holiday! So am I. Allegedly. I'll be at the shore whenever you've a free evening. No hurry at all."], "closeness", 3]]},
		{"key": "aria_kitchen", "when": "missed", "need_q": "fav_food",
			"open": ["Small report from the resort kitchen: they're making {fav_food} today.", "I may have asked them to. I may have asked them to save you some. It's under a cloth with your name on it, in green."],
			"replies": [
				["You're the kindest hostess on any coast.", ["Off duty! I'm off duty. ...Fine. The kindest. I'll accept it as a guest."], "closeness", 3],
				["Only if you share it with me.", ["Then I'm bringing two forks. And a napkin. And a second napkin, in case."], "closeness", 3],
				["Was this on a list?", ["...It was on a list. It was the only thing on the list. That's progress, Laura says."], "own", 2]]},
		{"key": "aria_hour", "when": "any",
			"recall": {"from": "aria_tell", "by": [
				"You said to tell you about my evenings anyway. So this is me, telling you about my afternoon.",
				"You said you'd happily hear things twice. So I'm telling you this twice, in case.",
				"You said I'd write minutes for a sunset. I've started. They're very long minutes."]},
			"open": ["I sat on the beach today and didn't do anything for a whole hour.", "It was awful for ten minutes, and then it was the best hour I've had all year."],
			"replies": [
				["I'm proud of you. Truly.", ["Proud of me for sitting. I'm going to well up a bit about that, quietly, on the sand."], "rest", 3],
				["Next time I'm sitting with you.", ["Booked. ...Not booked. Pencilled. Lightly. With a heart I'll rub out if anyone looks."], "closeness", 4],
				["Was the hour on the schedule?", ["It was not on the schedule. It sat where the schedule should be. Like a thief. A lovely thief."], "own", 2]]},
	],
	"matilda": [
		{"key": "matilda_report", "when": "after",
			"open": ["Report.", "Evening: good. Company: very good. Threats: none. Morale: unusually high."],
			"replies": [
				["Report received. Same from this end.", ["Good. Filed. In the drawer I don't show anyone."], "closeness", 3],
				["Unusually high? Should someone look at that?", ["Someone already did. All evening. Didn't help. Made it worse. Keep doing it."], "closeness", 4],
				["Is there a section for 'already miss you'?", ["There is now. I've just added it. It's the longest section."], "closeness", 4]]},
		{"key": "matilda_bench", "when": "after",
			"open": ["Question. Practical.", "Your side of the bench: left or right? I'm drawing up seating. For the pier. For later."],
			"pa": {"q": "touch", "by": {
				"hands": "Your card says you'd rather hold hands. So left. My right hand is my door hand.",
				"arm": "Your card says link arms. Noted. I'll keep an elbow free.",
				"bump": "Your card says you bump shoulders. I've good shoulders for it. Ask the seal.",
				"close": "Your card says walk close and pretend it's an accident. I'll arrange some accidents."}},
			"replies": [
				["Left. Next to you is the point.", ["Left it is. I'll face the gate. You face me. Balanced."], "closeness", 3],
				["Right, so you can face the gate.", ["You thought of that. Nobody thinks of that. ...Thank you."], "own", 3],
				["Wherever you're not checking the gate.", ["Then I'll stop checking the gate. Briefly. Count it as a gift."], "closeness", 3]]},
		{"key": "matilda_pebble", "when": "after",
			"open": ["Found something in my kit I didn't pack.", "A pebble. Flat. Grey. Somebody slipped it in. I think it was you."],
			"replies": [
				["Guilty. Keep it for luck.", ["It's in the inside pocket. Where the old badge went. Better fit."], "closeness", 3],
				["Not me. A very bold seal, maybe.", ["Then the seal and I need a word. A grateful word."], "closeness", 2],
				["Maybe it just wanted to come with you.", ["Pebbles don't want things. ...This one might. I'm keeping it."], "closeness", 3]]},
		{"key": "matilda_lap", "when": "missed",
			"open": ["Not a check-in. I walked the perimeter of the bay and you weren't on it.", "That's fine. Noting it. That's all."],
			"replies": [
				["Save me a step on the next lap.", ["Saving one. Dawn, tomorrow. I'll walk slower. Don't tell anyone I can."], "closeness", 3],
				["Busy holiday. I think of you on it.", ["No apology needed. It's a holiday; you're meant to be everywhere. ...Glad I'm in the thinking, though."], "closeness", 3],
				["Did you race the seal again?", ["Raced. It won. I let it. I'm going soft. Blame the company I keep."], "closeness", 2]]},
		{"key": "matilda_letter", "when": "missed", "need_q": "place_missed",
			"open": ["Asked Laura what people do when they miss home. She said write a letter.", "I don't write letters. But you said you miss {place_missed}. Write one, and I'll walk it to the post boat. Armed escort."],
			"replies": [
				["I'd like that. Walk with me?", ["Escort confirmed. I'll wear the good boots. The ones I fished off the pier."], "closeness", 3],
				["You're a soft one, Matilda.", ["Classified. Destroy this message."], "closeness", 3],
				["Maybe I'll write to you instead.", ["...I'd read it. Twice. Then I'd keep it where the lockpicks go."], "closeness", 4]]},
		{"key": "matilda_orders", "when": "any",
			"recall": {"from": "matilda_report", "by": [
				"You said same from your end. I've checked. It holds.",
				"You asked if someone should look at the morale. I've had it looked at. Diagnosis: you.",
				"You asked for a section called 'already miss you'. It's grown. It's a chapter now."]},
			"open": ["Off duty, and I've worked out what it means.", "No orders but my own. Mine today: swim, sleep, find you."],
			"replies": [
				["Two out of three done. Come and find me.", ["On my way. Don't move. That's not an order. It's a hope."], "closeness", 4],
				["Good orders. Follow them.", ["Following them. The third one's the hard one. You keep moving about."], "own", 3],
				["Add 'rest' and I'll sign it.", ["Added. Signed. Your signature's bigger than mine."], "rest", 3]]},
	],
	"wilhelm": [
		{"key": "wilhelm_capitals", "when": "after",
			"open": ["HELLO. Sorry. The slate does capitals when I press too hard.", "hello. That's better. I wanted to say thank you for tonight."],
			"replies": [
				["You don't need to thank me. I loved it.", ["Then I'll say it quietly instead. thank you. ...That one was very small, so it doesn't count."], "closeness", 3],
				["Your capitals are lovely too.", ["THANK YOU. Oh no. Thank you."], "closeness", 2],
				["Thank you right back, Wilhelm.", ["Now we're both thanking. We'll be here all night. I don't mind."], "closeness", 3]]},
		{"key": "wilhelm_kettle", "when": "after",
			"open": ["I've made a kettle plan for the rest of the holiday.", "You're on it. You're on it a lot."],
			"pa": {"q": "care", "by": {
				"cup": "Your card says a hot cup, unasked, helps most. So the plan is mostly you.",
				"sit": "Your card says someone sitting quietly helps most. I'm very good at quiet. I'll bring a cup anyway.",
				"laugh": "Your card says being made to laugh helps most. I'll ask Clem for jokes. I'll tell them wrong. That's half of it.",
				"fix": "Your card says someone quietly sorting the problem helps most. Tell me the problem. I'll sort it. Quietly."}},
			"replies": [
				["Chamomile at night, please.", ["Chamomile at night. Written in capitals. The kettle saw."], "closeness", 3],
				["Only if I'm on the plan for you too.", ["...I didn't think of that. Nobody's made me a cup in years. Yes. Please."], "own", 3],
				["You'll run out of chamomile.", ["I bought the resort's whole tin. They looked worried. I said it was for a friend. A very good friend."], "closeness", 2]]},
		{"key": "wilhelm_gull", "when": "after",
			"open": ["A gull sat on my shoulder on the pier, and I didn't move for an hour in case I hurt it.", "I thought of you. You'd have laughed. Then you'd have helped."],
			"replies": [
				["I'd have drawn you. Then helped.", ["I'd have held still for it. It was a very handsome gull."], "closeness", 2],
				["Gentle giant, gull perch. Perfect.", ["Gull perch. That goes on my list. Under 'useful'."], "own", 3],
				["Next time I'll sit on your other shoulder.", ["...That's a lot of shoulder sitting. I'd allow it. I'd hold very still."], "closeness", 4]]},
		{"key": "wilhelm_fixed", "when": "missed",
			"open": ["I've fixed all eleven deckchairs and the boathouse door.", "Now I've run out of things to fix, so I'm writing to you. No reason. Just hello."],
			"replies": [
				["Hello back. Save me the chair next to yours.", ["The best one. I've tested it. Twice. It holds."], "closeness", 3],
				["Wilhelm, go and sit in one.", ["...I'm sitting. It's very comfortable. I fixed it well. Thank you for making me."], "rest", 4],
				["I've missed your hellos.", ["Then here are more. hello. HELLO. hello."], "closeness", 3]]},
		{"key": "wilhelm_red", "when": "missed",
			"open": ["Mara asked me who I'd write to on this slate.", "I said: {nickname}. Then I went red. Then she hugged me. It was very strong."],
			"replies": [
				["Write to me any time. I'll write back.", ["Every time? Even about gulls? ...Every time. All right."], "closeness", 3],
				["You went red? I'd have liked to see that.", ["You'll see it again. It happens near you a lot."], "closeness", 3],
				["Mara's hugs are a whole event.", ["I bent. She didn't. I'm very proud of her."], "closeness", 2]]},
		{"key": "wilhelm_fork", "when": "any",
			"recall": {"from": "wilhelm_capitals", "by": [
				"You said I don't need to thank you. I've been trying not to. It's very hard.",
				"You said my capitals were lovely. I've been leaving them in. ON PURPOSE.",
				"We thanked each other last time until the lamp went out. I'd like to do that again."]},
			"open": ["Delia showed me how to strike a tuning fork without making it shout.", "Gently, she said, like you're tucking it in. I thought: I know someone who'd be good at that."],
			"replies": [
				["You're the gentlest person I know.", ["I'm big. I'm trying. Hearing that helps more than you'd think."], "own", 3],
				["Tuck me in next time?", ["...Yes. Three blankets. Corners tucked. And a cup."], "closeness", 4],
				["Save me a chamomile from the pot.", ["Saved two. One's slightly stewed. That one's mine."], "closeness", 2]]},
	],
	"martin": [
		{"key": "martin_count", "when": "after",
			"open": ["Confession. Not the formal kind.", "I bet myself you'd smile at least five times tonight. I lost count at nine. Best loss I've had."],
			"replies": [
				["Count again next time. Carefully.", ["I'll bring a pencil. And a spare, for the higher numbers."], "closeness", 3],
				["Nine? You weren't watching the view, then.", ["The view was fine. I had a better seat."], "closeness", 4],
				["What were the odds I'd smile back?", ["A sure thing. The only kind I take."], "closeness", 3]]},
		{"key": "martin_cards", "when": "after",
			"open": ["The resort has a card room.", "I've stood outside it twice and not gone in. Then I thought: I'd go in with you."],
			"pa": {"q": "games", "by": {
				"win": "Your card says you play to win. Good. I'll lose to you slowly, so it lasts.",
				"rules": "Your card says you read the rules out. I'd listen to the whole book.",
				"lose": "Your card says you lose cheerfully. My favourite kind of player. Everyone wins at your table.",
				"cheat": "Your card says you cheat openly and badly. I'll pretend not to see. I'll see everything."}},
			"replies": [
				["Let's go in together. Stakes: seashells.", ["Stakes: seashells. Delia can be the bank. She's stricter than any house."], "own", 3],
				["We don't need cards. Let's walk instead.", ["A walk it is. No odds on a walk. Just company."], "closeness", 3],
				["Teach me one trick. Just one.", ["One trick. Then I'll teach you to spot it, so nobody ever fools you with it. A gift."], "closeness", 3]]},
		{"key": "martin_bell", "when": "after",
			"open": ["Little bell question.", "If I rang it every time I thought of you today, would that be annoying? Asking because the gulls have started to complain."],
			"replies": [
				["Ring it. The gulls can cope.", ["Ringing. There. And there. The gulls have left."], "closeness", 3],
				["How many rings so far?", ["I stopped counting. It's the first number I've ever stopped counting."], "closeness", 4],
				["Ring it once for me at sunrise.", ["Once, at sunrise, for you. That's a promise. A promise outranks a bet."], "own", 2]]},
		{"key": "martin_croissant", "when": "missed",
			"open": ["No sermon, I promise.", "I just saw a gull carry off a whole croissant and thought: they'd like this. So. There was a gull. It succeeded."],
			"replies": [
				["Good for the gull. Good for you for telling me.", ["We're a good audience, the gull and I. We'll wait for you on the pier."], "closeness", 2],
				["I miss our evenings. Soon?", ["Soon is my favourite odds. Whenever you like. No pressure. A door left open."], "closeness", 3],
				["Did you bet on the gull?", ["Of course not. ...Fifty-fifty. I won a crumb."], "closeness", 2]]},
		{"key": "martin_dawn", "when": "missed",
			"open": ["Sure thing nobody asked, but I'm up early anyway, for prayers.", "The beach at dawn is very quiet. There's room for two."],
			"pa": {"q": "sun", "by": {
				"rise": "Your card says sunrise, with the beach to yourself. I'll take the far end. You won't hear me. Much.",
				"set": "Your card says sunset, with everyone. Then I'll save you the evening as well. Both ends of the day.",
				"moons": "Your card says moonrise, both moons. Then I'll stay up. Priests may stay up. It's allowed.",
				"either": "Your card says whichever you're awake for. Then I'll be at both. Good odds."}},
			"replies": [
				["I'll come. Wake me if I'm late.", ["I'll ring the bell softly under your window. Once. A courtesy ring."], "closeness", 3],
				["Keep the space for me, for when I can.", ["Kept. For as long as it takes. That's not a bet either."], "closeness", 3],
				["Pray for good weather for us?", ["Already have. The odds are excellent. I have connections."], "own", 3]]},
		{"key": "martin_luck", "when": "any",
			"recall": {"from": "martin_count", "by": [
				"You told me to count more carefully. I did. Eleven. I wasn't even trying.",
				"You said I wasn't watching the view. Correct. I've given up on the view entirely.",
				"You asked the odds you'd smile back. Updated: a sure thing, every time."]},
			"open": ["I've been thinking about luck.", "I don't believe in it. I believe in turning up. You keep turning up. I've noticed."],
			"replies": [
				["I'll keep turning up.", ["Then I'll keep the seat warm. That's all the luck I need."], "closeness", 4],
				["You turn up too, Martin.", ["...I'm told I do. It's nice to hear it from someone who'd know."], "own", 3],
				["Lucky me, then.", ["Lucky us. I'll allow the word once. Only once."], "closeness", 3]]},
	],
	"clem": [
		{"key": "clem_board", "when": "after",
			"open": ["Board update for tonight.", "Worst joke: mine. Best laugh: yours. Mark awarded: to me, for causing it."],
			"replies": [
				["Objection. I want a mark too.", ["Mark awarded. Under protest. Mine, not yours."], "closeness", 3],
				["Your worst joke was my favourite.", ["That's the worst thing anyone's ever said to me. Two marks."], "closeness", 4],
				["What was the joke again?", ["I'm not telling it twice. I'll tell it three times. Tomorrow. Brace."], "own", 3]]},
		{"key": "clem_face", "when": "after",
			"open": ["Research question for the board.", "When I tell a joke and you laugh before the end, is that because it's good, or because I'm doing the face?"],
			"pa": {"q": "joke_role", "by": {
				"teller": "Your card says you tell the jokes. So you know all about the face. Don't use it on me.",
				"audience": "Your card says you laugh hardest. Dangerous. I'll get lazy.",
				"ruins": "Your card says you ruin punchlines, lovingly. So this whole question's a trap. I'm in it anyway.",
				"early": "Your card says you laugh before the end of your own jokes. That's the face. That's the face I'm doing."}},
			"replies": [
				["The face. Every time.", ["I knew it. Retiring the jokes. Just the face from now on."], "closeness", 3],
				["The joke, mostly. Partly the face.", ["Partly the face! I'll take partly. Mark."], "own", 3],
				["Neither. I just like your laugh.", ["...You can't say that to a barkeep. There's no column for it."], "closeness", 4]]},
		{"key": "clem_laura", "when": "after",
			"open": ["Laura asked me who 'the one with the good laugh' is.", "I didn't say anything about you. I said very little about you. I said a page."],
			"replies": [
				["Tell her hello from the one with the good laugh.", ["She frowned. That's Laura for 'hello back'. She's logged it."], "closeness", 3],
				["Only a page?", ["Front and back. And the margins. And a little drawing."], "closeness", 4],
				["Can I read the page?", ["Absolutely not. ...Maybe. If you buy a round. I'll pay for the round."], "closeness", 2]]},
		{"key": "clem_stool", "when": "missed",
			"open": ["Haven't seen you at the counter in a bit.", "No bother, it's a holiday, the counter's not going anywhere. Neither's your stool. I've put a cloth on it so nobody sits."],
			"replies": [
				["Keep the cloth on. I'll be back soon.", ["Cloth stays. Anyone who tries gets a look. I have a very good look."], "closeness", 3],
				["Did you miss me?", ["Miss you? I'm on holiday. ...A bit. Write it on the board and I'll deny it."], "closeness", 3],
				["Go and see somewhere new. Then tell me.", ["Bossy. Fine. The far beach. I'll chalk it under 'places'. Full report to follow."], "own", 4]]},
		{"key": "clem_sound", "when": "missed", "need_q": "place_missed",
			"open": ["Odd question. What does {place_missed} sound like? In the evenings?", "I'm adding it to my places column. I've never been. I want to get it right."],
			"replies": [
				["Quiet, mostly. Like your galley after close.", ["Then I've been there. Sort of. Every night for three years, two flights down. Huh."], "closeness", 3],
				["Come and hear it one day.", ["Careful. I'll pack a bag. I'll bring the board."], "own", 3],
				["Like someone laughing in the next room.", ["That's a good place. Chalked. Underlined."], "closeness", 3]]},
		{"key": "clem_places", "when": "any",
			"recall": {"from": "clem_board", "by": [
				"You objected for a mark last time. Granted. You're on two now. Don't let it go to your head.",
				"You said my worst joke was your favourite. I've been telling worse ones on purpose.",
				"You asked me to tell the joke again. I did. Three times. Nero left."]},
			"open": ["I've been to six new places this holiday.", "I chalked them all. Then I noticed something: you're in four of them."],
			"replies": [
				["Let's make it five.", ["Pick somewhere. I'll bring the chalk."], "own", 4],
				["Which two am I not in? I'm jealous.", ["The bathhouse roof and the harbour post office. Both worse without you. Noted."], "closeness", 3],
				["I'll be in all the next ones too.", ["...Don't. I'll get used to it. ...Do."], "closeness", 4]]},
	],
	"delia": [
		{"key": "delia_round", "when": "after",
			"open": ["I'm writing up tomorrow's fork readings and I keep laughing at them.", "Not at the forks. At something you said. The A thinks it's about the A."],
			"replies": [
				["Tell the A it's lovely too.", ["It knows. It's ringing. Everyone's happy."], "closeness", 3],
				["What did I say? I want to say it again.", ["You don't remember? Good. Then I'm keeping it. It's mine."], "closeness", 3],
				["Go to sleep, warden. It's late.", ["One more fork. ...Two. Fine. Going."], "rest", 4]]},
		{"key": "delia_sound", "when": "after",
			"open": ["Warden's rule: always know which sound your person likes best.", "I'm not saying you're my person. I'm saying I'd like to follow the rule."],
			"pa": {"q": "sound", "by": {
				"rain": "Your card says rain on a roof. The hall roof rings in a downpour, mostly in D. I'll take you on a wet day.",
				"waves": "Your card says waves at night. They're in A, a bit flat going out. I've decided to stop correcting them.",
				"kettle": "Your card says a kettle getting going. That rising whistle is a perfect slide up the scale. You get the first cup.",
				"humming": "Your card says somebody humming in the next room. That's me, through the wall, every morning. I was going to apologise. I won't."}},
			"replies": [
				["Follow the rule. I'll follow you.", ["...I've just dropped a fork. It rang for ages. Worth it."], "closeness", 4],
				["Which sound is yours?", ["The second after a note stops, when the room's still holding it. I might share."], "closeness", 3],
				["Good rule. Who made it?", ["I did. Just now. Wardens are allowed one new rule a holiday."], "own", 3]]},
		{"key": "delia_bell", "when": "after",
			"open": ["The resort asked if I'd look at the bathhouse bell tomorrow. It's flat.", "I said I'm on holiday. Then I said yes. Then I thought: what would you say?"],
			"replies": [
				["Go. Tune it. Then take the afternoon off.", ["Morning tuning, afternoon nap. You're a very good manager."], "own", 3],
				["Come and float with me instead.", ["Floating. On purpose. In the sea. ...Yes. I'll leave the forks behind. Most of them."], "rest", 3],
				["I'm coming too. I'll hold the ladder.", ["You'll be terrible at the ladder. You'll keep looking at the view. Perfect."], "closeness", 3]]},
		{"key": "delia_sill", "when": "missed",
			"open": ["I left a shell chime on your windowsill.", "No message. Just a chime. Well, now a message. The chime's the main thing."],
			"replies": [
				["It rings perfectly. Thank you.", ["It's tuned to the ship's bell, so wherever you hear it, that's home. Sorry. That was a lot for a shell."], "closeness", 3],
				["A gull knocked it off. Sorry!", ["Then the gull has good taste. I'll hang another one. Higher up."], "closeness", 2],
				["I've been away too long. Save me a spot on the round?", ["The round's early. You'll hate it. I'll save the warm end of the dock, where the sun lands first."], "closeness", 3]]},
		{"key": "delia_try", "when": "missed", "need_q": "fav_food",
			"open": ["I asked the resort kitchen for {fav_food} today. From your guest card.", "I may have hovered. They may have made it twice. It's yours, whichever came out better."],
			"replies": [
				["I'll eat it either way. Gladly.", ["It's under a cloth on the terrace. Warden's orders: eat it warm."], "closeness", 3],
				["Name it after us.", ["...I can't write that in the hall log. People would know. I'll call it the Tuesday E. You'll know."], "closeness", 4],
				["You didn't have to. That's lovely.", ["I know I didn't. That's what makes it a present and not a duty."], "own", 2]]},
		{"key": "delia_page", "when": "any",
			"recall": {"from": "delia_round", "by": [
				"The A says thank you for the compliment. It's been ringing smugly ever since.",
				"I still won't tell you what you said. It's filed with the good readings.",
				"You told me to go to sleep last time. I did. Woke at dawn anyway. Some things are just in me."]},
			"open": ["I'm copying the hall's fork log into a fresh book. Every reading since the hall was built.", "There's a blank page at the back. I don't know what goes there yet. Something new."],
			"replies": [
				["Something we make together?", ["...Yes. That. I'll keep the page warm."], "closeness", 4],
				["A tune of your own. Not a reading. Yours.", ["Mine. I've never written one of those. I'm going to think about it all night. In a good way."], "own", 3],
				["The worst note you ever struck.", ["The worst note. I've a list of candidates. It's long, and mostly flat."], "closeness", 2]]},
	],
	"charlotte": [
		{"key": "charlotte_terrible", "when": "after",
			"open": ["So.", "Tonight wasn't terrible."],
			"replies": [
				["High praise, from you.", ["It is. It's the highest. I'm going to bed. Don't reply. Reply."], "closeness", 3],
				["It was wonderful. You're allowed to say it.", ["...Wonderful. There. It's said. I'm putting a slip in the jar for it."], "closeness", 4],
				["Next time, 'quite good'?", ["Don't push it. ...Maybe 'quite good'."], "closeness", 2]]},
		{"key": "charlotte_soft", "when": "after",
			"open": ["Delia says I'm 'soft on someone'. Loudly. In front of the forks.", "I set nothing on fire. I want credit for that."],
			"pa": {"q": "tease", "by": {
				"love": "Your card says you like being teased. Fine. You'll get it. Professionally.",
				"gentle": "Your card says tease gently. I'm trying. I'm being so gentle. Look how gentle this is.",
				"first": "Your card says you tease first. So don't. Not this time. I'm fragile. Ish.",
				"blush": "Your card says you go pink when you're teased. Good. Now we're even."}},
			"replies": [
				["Full credit. And are you?", ["Am I what. ...Maybe. A small amount. On purpose."], "closeness", 4],
				["Proud of you. Truly.", ["Ugh. Fine. Proud of me too. Little bit."], "own", 3],
				["Delia's right, you know.", ["Delia's always right about pitch and people. It's unbearable."], "closeness", 3]]},
		{"key": "charlotte_jar", "when": "after",
			"open": ["New slip for my mistakes jar.", "'Let someone see the flame go wobbly and didn't run off.' Is that a mistake? It doesn't feel like one."],
			"replies": [
				["That's not a mistake. That's brave.", ["Brave. Nobody's ever called the wobbly bit brave. That slip's going somewhere else."], "own", 3],
				["Start a second jar. For good tries.", ["A good-tries jar. It'll fill faster. ...Is that allowed? That's allowed."], "own", 3],
				["I liked the wobbly flame best.", ["You would. It likes you too. It wobbles when you're there. That's a flame thing. Probably."], "closeness", 4]]},
		{"key": "charlotte_quiet", "when": "missed",
			"open": ["Not saying I noticed you weren't around.", "Just saying the spell room's very quiet and the flame's very steady and that's boring."],
			"replies": [
				["Want me to come and wobble it?", ["Obviously yes. Obviously no. Come at sundown."], "closeness", 3],
				["I've missed you too, Charlotte.", ["I didn't say miss. ...I didn't NOT say it."], "closeness", 3],
				["Steady is good! You did it!", ["I did, didn't I. Huh. You'd have cheered. Cheer now."], "own", 3]]},
		{"key": "charlotte_letters", "when": "missed",
			"open": ["Practising your name in flame letters. Small ones. On the wet sand.", "{nickname}. The last letter wobbled. I'm keeping it anyway."],
			"replies": [
				["Keep it crooked forever.", ["Crooked forever. That's a terrible thing to promise. Done."], "closeness", 4],
				["Did anyone see?", ["Mara. She cheered. Loudly. Half the beach came to look. It's fine. I'm fine."], "closeness", 2],
				["Write yours next to it?", ["...I did. Earlier. It's slightly bigger. Don't count the size."], "closeness", 3]]},
		{"key": "charlotte_trying", "when": "any",
			"recall": {"from": "charlotte_terrible", "by": [
				"You called 'not terrible' high praise. You were right. Don't get used to being right.",
				"You made me say wonderful. I've been saying it to things. A cup. A gull. It's spreading.",
				"You asked for 'quite good'. I'm upgrading you. 'Rather good.' Don't push it."]},
			"open": ["My teacher used to say I only ever tried things I couldn't do yet.", "I think I'm trying something now. Not saying what. You're in it."],
			"replies": [
				["Whatever it is, I'm in.", ["Good. Because I've already started. No take-backs."], "closeness", 4],
				["Is it a very big flame?", ["It's a very small flame. That's the hard part."], "own", 3],
				["I'll be right here when you're ready.", ["...You always are. It's annoying. Don't stop."], "closeness", 3]]},
	],
	"mara": [
		{"key": "mara_calm", "when": "after",
			"open": ["Okay, I'm writing this calmly.", "TONIGHT WAS SO GOOD. Okay, that wasn't calm. Tonight was so good."],
			"replies": [
				["IT WAS. (Calmly.)", ["YOU DID CAPITALS TOO. We're the same. Gerald says hi."], "closeness", 3],
				["It really was. Thank you, Mara.", ["Thank YOU. ...Thank you. That's the quiet one. I practised."], "closeness", 3],
				["Breathe. Then tell me the best bit.", ["Breathing. ...The best bit was when nobody was loud. Not even me. Weird. Good."], "own", 3]]},
		{"key": "mara_castle", "when": "after",
			"open": ["Building a sandcastle tomorrow.", "Not a fighty one. A nice one. With a flag. Do you want to help, or do you want to be the flag?"],
			"pa": {"q": "beach", "by": {
				"shells": "Your card says you collect shells! You're on windows!",
				"skip": "Your card says you skip stones! You're on the moat! Skip one right across it!",
				"castle": "YOUR CARD SAYS SANDCASTLES WITH MOATS. You're in charge. I'm the muscle.",
				"nap": "Your card says you nap with a hat over your face. You can be the castle's sleeping guard. Very important job."}},
			"replies": [
				["I'll help. You can be the flag.", ["I'm a great flag. I'll stand so still. Mostly still."], "own", 3],
				["Flag. Obviously.", ["FLAG GET. I'll make you a very good hat."], "closeness", 2],
				["Can Gerald guard the moat?", ["He was hoping you'd ask. He's been practising looking fierce. He looks sleepy."], "closeness", 3]]},
		{"key": "mara_nadir", "when": "after",
			"open": ["Writing to Nadir. Can I tell him about you?", "Only nice things. Only true things. So, same thing."],
			"replies": [
				["Tell him everything nice.", ["Okay! That's a long letter. I'll need more paper. Laura has forty postcards."], "own", 4],
				["Tell him I said hello.", ["He's going to write back to you. He writes very small. Bring a lamp."], "own", 3],
				["Only if you tell him you're wonderful too.", ["...I'll put it in the PS. Small. He'll find it."], "closeness", 3]]},
		{"key": "mara_gerald", "when": "missed",
			"open": ["Hi!! No reason!!", "Gerald misses you. That's the reason. Gerald."],
			"replies": [
				["Tell Gerald I miss him too. And you.", ["GERALD AND ME. Both. Okay. I'm fine. I'm doing a little jump."], "closeness", 3],
				["Only Gerald?", ["...Not only Gerald. You know that. Gerald's just braver about it."], "closeness", 3],
				["Sit still for five minutes and think of me.", ["Sitting. Thinking. This is the easiest still I've ever done."], "own", 4]]},
		{"key": "mara_hands", "when": "missed",
			"open": ["I saw the funniest thing at the beach today and you weren't there and I nearly burst.", "So I'm telling you now. With my hands. Imagine the hands."],
			"pa": {"q": "animal", "by": {
				"gull": "It was a gull! With a whole sandwich! Your card says that's the funniest thing and IT IS!",
				"crab": "It was a crab walking sideways like it had somewhere to be! Your card said crabs! You were right!",
				"dog": "It was a dog in a little raincoat! On a sunny day! Your card knew!",
				"cat": "It was the resort cat ignoring a whole tour group! Your card said! I respect that cat!"}},
			"replies": [
				["I'm imagining the hands. Very big hands.", ["THE BIGGEST. I knocked over a deckchair. Wilhelm fixed it."], "closeness", 2],
				["Show me tomorrow? I'll come.", ["YES. Same spot. I'll bring snacks. I'll bring Gerald."], "closeness", 3],
				["You're the funniest thing on that beach, Mara.", ["...I'm going to go and sit very still now. Thank you."], "closeness", 4]]},
		{"key": "mara_pier", "when": "any",
			"recall": {"from": "mara_calm", "by": [
				"You did capitals with me last time. Best message I ever got. It's in my glove.",
				"You said thank you the quiet way. I've been practising the quiet way on everyone. Nero's confused.",
				"You told me to breathe first. I've been doing it before I swing. I hit better. Gentler too."]},
			"open": ["Sat at the end of the pier for twenty whole minutes today.", "Didn't hit anything. Didn't fix anything. Just looked. I think I'm learning to sit still. I think you're helping."],
			"replies": [
				["Twenty! I'm so proud of you.", ["PROUD. Okay. I'm going to sit still for twenty more, about that."], "own", 4],
				["Save me the spot next to you.", ["It's saved. I put Gerald on it. He's guarding it. Fiercely. Sleepily."], "closeness", 3],
				["Was it nice? The looking?", ["It was really nice. The sea doesn't want anything from me. It was nice to just look back."], "own", 3]]},
	],
}
