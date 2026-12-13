extends RefCounted
## Dates she plans (Nero 9 Dec 00:13, "implement all", idea 8): once you are together (after your first night),
## now and then she plans the evening herself. Her room shows "<Name>'s plan" at the top of the places; she picks
## the place and has set something up. Four each, at most one every PLAN_GAP evenings; never in a place she avoids.
## Only Aria, Delia, Clem and Mara for now (Nero's directive). Every reply is warm (+1); nothing can go wrong.
##
## API: Plans.ready(save, id) -> bool;  Plans.invite(save, id) -> Dictionary {name, line}
##      Plans.take(save, id) -> Dictionary {place, steps} (marks it used)
## Save keys: plans_done {id: count}, plans_last {id: evening}.

const Stages := preload("res://scripts/features/stages.gd")
const D := preload("res://scripts/data.gd")

const ID := "plan"          # the place id the room board uses for her plan
const PLAN_GAP := 3

## Each: place, the line on her room board, then [narration, [mood, line], [mood, line], replies [[you, mood, her]...]]
const PLANS := {
	"aria": [
		{"place": "cliff", "invite": "A note on your door: 'Seven o'clock. Bring nothing. That's the whole plan.'",
		 "open": "At the top of the cliff path, a blanket, a thermos and two cups are set out on the bench, exactly square.",
		 "say": [["flustered", "I didn't plan it. Well. I planned not to plan it. That took a whole afternoon."],
			["neutral", "There's no programme. I keep reaching for it. Hold my hand so I stop reaching."]],
		 "reply": [["Where's the clipboard?", "bright", "At home. Alone. Thinking about what it did."],
			["You brought three cups.", "flustered", "In case one blew off the cliff. ...Fine. In case you wanted two."],
			["Sit closer, it's windy.", "neutral", "Is it? ...It is. Very windy. Dangerously."]]},
		{"place": "springs", "invite": "Aria has booked something. The booking slip says 'for two' and is underlined in red.",
		 "open": "The cedar bath in the hills. A sign on the gate, in Aria's handwriting: 'Booked. One hour. No interruptions. Thank you!'",
		 "say": [["bright", "I asked them to write 'no interruptions' in red. They let me write it myself. In red."],
			["flustered", "The tea tray floats. I tested it. Twice. ...I wanted tonight to go right."]],
		 "reply": [["It's going right.", "flustered", "Is it? Good. Then I'll stop checking the tray."],
			["Did you test the bath too?", "bright", "Only with one hand. The rest of me waited for you."],
			["Pour me a cup.", "neutral", "There. Your cup. Our hour. I'm counting none of it."]]},
		{"place": "lighthouse", "invite": "Aria has asked the lighthouse keeper a favour. She won't say which.",
		 "open": "The keeper lets you both up onto the gallery and leaves you alone with the lamp. Aria has made rules for it, of course.",
		 "say": [["neutral", "Every time the beam comes round, we each say one thing we like about today. I'll start."],
			["flustered", "You. ...That's not a thing about today. Yes it is. Your turn, quickly, it's coming round."]],
		 "reply": [["The way you said 'quickly'.", "flustered", "That's cheating. That's a thing about me. ...Do it again."],
			["The postcard from your sister.", "bright", "Mine too! She'd be insufferable if she knew. Next one, it's coming!"],
			["This.", "neutral", "That's very short. It counts. It counts for several turns."]]},
		{"place": "seaside", "invite": "Aria has written a programme for tonight. It has one item.",
		 "open": "The far pier at low tide. Aria hands you a little folded card. Inside it says: '1. You.' Nothing else.",
		 "say": [["flustered", "I wrote a lot more. I crossed it all out. That's the bit I kept."],
			["neutral", "I don't know what comes after item one. I thought we could find out. Slowly."]],
		 "reply": [["Can I keep the card?", "bright", "It's yours. It's the only copy. There'll never be another programme like it."],
			["Item two: sit down.", "bright", "Item two. Yes. Seconded. Carried. Sit."],
			["Slowly sounds right.", "flustered", "Good. Slowly. I'm very good at slowly now. I've been practising with you."]]},
	],
	"delia": [
		{"place": "pier", "invite": "Delia asks, very politely, if you'd let her choose tonight. She already has.",
		 "open": "The Night Pier. Three fishermen are tying their boats a particular way, with Delia telling them, very politely, where.",
		 "say": [["neutral", "Now listen. When they knock together. ...A major third. I asked nicely. It took an hour."],
			["flustered", "I wanted you to hear the pier the way I hear it. Is that strange? It's a little strange."]],
		 "reply": [["It's beautiful.", "neutral", "It is. Thank you for hearing it. Most people only hear boats."],
			["Which note am I?", "flustered", "The one I tune the others to. ...Please don't make me say it twice."],
			["Thank the fishermen for me.", "bright", "I already did. I gave them the good bread. They think I'm a witch now."]]},
		{"place": "springs", "invite": "Delia has her tuning fork out and a look about her. She'd like to take you somewhere.",
		 "open": "The singing spring in the hills. The bubbles hum, low and steady. Delia sits at the edge with her fork.",
		 "say": [["neutral", "It's a low G, nearly. It's been nearly a G for a hundred years. I find that very restful."],
			["flustered", "I don't need to fix it. I wanted to sit next to it. And you. That's the whole evening."]],
		 "reply": [["Leave it nearly a G.", "bright", "I will. Nearly is lovely. Nearly is most of life."],
			["Play it the right note.", "neutral", "There. ...Hear how it leans? It doesn't mind. Neither do I."],
			["Sit with me, then.", "flustered", "I am. I'm sitting very close. I'm told that's allowed."]]},
		{"place": "seaside", "invite": "Delia has found something at low tide and would very much like to show you.",
		 "open": "The tide pools, each a different depth. Delia taps the rim of each with her fork, one after another.",
		 "say": [["bright", "Each one rings a different note. Listen. That's the start of a hymn from home."],
			["neutral", "I've never played it for anyone. It's only five notes. It's taken me a week of tides."]],
		 "reply": [["Play it again.", "flustered", "Again? ...Yes. Slower this time. It's better slower."],
			["Teach me one note.", "neutral", "That one. The shallow pool. Tap it gently. ...There. We're a duet."],
			["A week? For me?", "flustered", "For you. And a little for me. Mostly you."]]},
		{"place": "cliff", "invite": "A small note under your door, neatly folded: 'Early, if you'll forgive me. Dress warmly.'",
		 "open": "The Cliff Path before dawn. Delia has a basket with warm rolls, butter, and a flask, and has found the best bench.",
		 "say": [["neutral", "I'm sorry it's so early. It's the best hour. The sea is still deciding what colour to be."],
			["bright", "I buttered your roll. Both halves. You know what that means by now."]],
		 "reply": [["Worth getting up for.", "bright", "I hoped you'd say that. I had a speech ready in case you didn't."],
			["What colour will it be?", "neutral", "Wait. ...There. That one. I can never name it. I just come to see it."],
			["Butter the next one too.", "flustered", "I already have. I buttered all of them. I was nervous."]]},
	],
	"clem": [
		{"place": "pier", "invite": "A chalkboard outside Clem's door: 'PRIVATE FUNCTION TONIGHT. GUEST LIST: ONE.'",
		 "open": "At the end of the Night Pier, a bar: two crates, a plank and a lantern. Clem is behind it, drying one glass.",
		 "say": [["bright", "Welcome to the most exclusive bar on the coast. One customer. Lifetime membership."],
			["neutral", "The house special is whatever you want. The house is me. I'm very accommodating tonight."]],
		 "reply": [["Put it on my tab.", "bright", "Your tab's been closed for weeks. You drink free. Write that down."],
			["What's the house special really?", "flustered", "Cider and company. The cider's optional."],
			["Come round this side.", "flustered", "Against all bar regulations. ...Shift over."]]},
		{"place": "seaside", "invite": "Clem has a key she shouldn't have and a grin you know. 'Trust me. Bring a coat.'",
		 "open": "The steps under the old lighthouse. Clem unlocks a little door at the bottom and lights a lamp inside.",
		 "say": [["bright", "Don't ask where I got the key. Professional secret. ...It was the keeper. I asked nicely."],
			["neutral", "Nobody comes here after dark. Nobody listens. I like a room nobody listens in. Now it's ours."]],
		 "reply": [["You asked nicely?", "flustered", "I can be nice! I'm nice to you all the time. It's exhausting."],
			["Ours. I like that.", "neutral", "Good. I'll get a second key cut. Don't tell the keeper."],
			["What happens in here?", "bright", "Nothing. That's the whole point. Sit. Do nothing with me."]]},
		{"place": "springs", "invite": "Clem has written a quiz. It's about you. 'Get it right and you win me. Get it wrong and you also win me.'",
		 "open": "The lantern bath in the hills. Clem has a slate on the rocks with five questions chalked up and a stub of chalk behind her ear.",
		 "say": [["bright", "Question one: what's my favourite thing at this resort. You have three seconds. Two. One."],
			["flustered", "...Correct. Don't look so pleased. They're all the same answer. I'm not subtle."]],
		 "reply": [["Read me question two anyway.", "bright", "Question two: same question. Question three: same. Write the answer five times."],
			["Do I get a prize?", "flustered", "You get the quizmaster. She comes with a slate."],
			["My turn to ask one.", "neutral", "Go on. ...Hm. That's a good question. I'll answer it slowly."]]},
		{"place": "cliff", "invite": "Clem has borrowed a telescope. 'No forecasts tonight. Just stars. Probably.'",
		 "open": "The bench at the top of the Cliff Path. Clem sets up a battered brass telescope and points it at nothing in particular.",
		 "say": [["neutral", "I used to read skies for work. What's coming, where to be. Tonight I'm just looking."],
			["bright", "Okay, one forecast. You'll have a nice time. High confidence. Look, that one's yours."]],
		 "reply": [["Which one's yours?", "flustered", "The small one next to yours. Don't make it a whole thing. It's a whole thing."],
			["Good forecast.", "bright", "I'm never wrong. Well. Once. About you. I thought you'd be trouble."],
			["Just look, then.", "neutral", "Yes. Just look. ...That's nice. Nobody's ever said that to me."]]},
	],
	"mara": [
		{"place": "market", "invite": "Mara bounces at your door. 'I've got a plan! It's a SURPRISE! It has a bell in it!'",
		 "open": "The Lantern Market. Mara marches you straight to the strongman bell, rolls up her sleeves, and rings it first try.",
		 "say": [["bright", "DING! For you! The man says I can pick a prize! I pick... the seal! The big one! For you!"],
			["flustered", "You have to name him. That's the rule. I made the rule just now. It's a good rule."]],
		 "reply": [["Small Gerald.", "bright", "SMALL GERALD! Perfect! Gerald will be so proud! He's going to be a big brother!"],
			["You name him.", "flustered", "Okay! ...'Ours.' His name is Ours. Is that silly? It's not silly."],
			["Ring it again.", "bright", "DING! Okay, now you hold the seal while I ring it ten more times!"]]},
		{"place": "springs", "invite": "Mara has a plan for tonight. 'It's the stillest plan I've ever had! You'll be SO impressed!'",
		 "open": "The waterfall pool in the hills. Mara wades in, lies back on the warm water, and floats.",
		 "say": [["neutral", "Floating! It's still AND fun! I found the loophole! Lie back. The water does the work."],
			["flustered", "...This is nice. You're nice. I'm being so still. Look how still I am. Don't look, it makes me wobble."]],
		 "reply": [["I'm not looking.", "bright", "You're looking! I can feel it! ...Keep looking. I'll stay still anyway."],
			["Float closer.", "flustered", "Okay. Closer. That's... very close. That's perfect. Don't move."],
			["You found a loophole.", "bright", "I did! I'm a genius! Write it on THE LIST: 'Floating counts.'"]]},
		{"place": "seaside", "invite": "Mara has found something in the rock pools and has to show you RIGHT NOW. Well, tonight.",
		 "open": "The rock pools at the tide line. Mara crouches over one, very carefully not splashing, and points.",
		 "say": [["bright", "A crab! He's been here three days! I visit him! I sit still so he comes out!"],
			["neutral", "Watch. If we're both very still... there. See? He trusts us. That took three days."]],
		 "reply": [["What's his name?", "bright", "Captain! Because he's in charge of this pool. Everyone knows."],
			["Three days of sitting still?", "flustered", "For him. And for you. I wanted to show you I can."],
			["He trusts you.", "neutral", "He does. ...You do too. That's the best thing anyone's ever trusted me with."]]},
		{"place": "cliff", "invite": "Mara has timed something to the minute. 'Don't be late! It's at sunset! The sun won't wait!'",
		 "open": "The bench at the top of the Cliff Path. Mara got there first, sprinting, and is sitting very upright, panting a little.",
		 "say": [["bright", "I timed it with my legs! We've got... a minute! Sit! Sit sit sit!"],
			["neutral", "...There. The sun's going in. Shh. I'm being quiet. I'm being quiet with you. Look."]],
		 "reply": [["You timed it perfectly.", "bright", "I DID! I'm the best timer! My legs are very accurate!"],
			["Shh.", "flustered", "...Okay. Shh. ...That was the nicest shh."],
			["Again tomorrow?", "neutral", "Every day. Every day we're here. I'll put it on THE LIST. Underlined."]]},
	],
	"charlotte": [
		{"place": "lighthouse", "invite": "Charlotte knocks once, hard. 'I've booked the lamp. Well. I asked the keeper nicely. Be there at dusk.'",
		 "open": "The Lighthouse Gallery. The keeper has left Charlotte the key and a flask of tea. The great lamp turns slowly over your heads.",
		 "say": [["neutral", "He let me light it. The real one. I didn't set anything on fire. Look at it. Going round. Steady."],
			["flustered", "I wanted you to see the one fire I've ever done right. That's all. That's the whole plan. Don't laugh."]],
		 "reply": [["It's beautiful.", "flustered", "It's a lamp. ...It's a beautiful lamp. I lit it. Say it again."],
			["You did it right.", "bright", "I did! First try! Well. Second. The first try was a cough."],
			["I'm not laughing.", "neutral", "No. You're not. You never do, about the fire. That's why it's you up here."]]},
		{"place": "springs", "invite": "Charlotte has a plan and won't explain it. 'Bring a towel. Trust me. Don't trust me. Bring a towel.'",
		 "open": "The waterfall pool in the hills, gone cold after the rain. Charlotte kneels at the edge and puts one hand flat on the water.",
		 "say": [["neutral", "Small flame. Under the water. Slowly. If I rush it, it boils, and we're soup."],
			["bright", "...Warm. It's warm! I warmed a whole pool and nobody's soup! Get in, before I get nervous and it boils."]],
		 "reply": [["Not soup.", "bright", "Not soup! Write that in my jar. No, the other jar. The good-things jar. I've started one."],
			["Get in with me.", "flustered", "I am getting in. I was always getting in. It's my pool. You're a guest. A very close guest."],
			["How long did that take?", "neutral", "A week of practice. On teacups. Nine cracked. Worth it."]]},
		{"place": "pier", "invite": "Charlotte has borrowed a lantern from the market without paper on it. 'Glass only. Safe. Come to the end of the pier.'",
		 "open": "The end of the Night Pier. Charlotte sets a glass lantern on the boards between you and lights it with a spark from her fingertip.",
		 "say": [["neutral", "Glass lantern. Wet pier. Big sea. The safest place in the world to have a small fire."],
			["flustered", "I wanted to sit by a fire with you without worrying. Just once. This is me not worrying. I'm very bad at it."]],
		 "reply": [["You're doing fine.", "neutral", "I'm doing fine. Say it once more and I'll start believing it."],
			["I'll worry for you.", "bright", "Deal. You worry, I glow. That's a good split."],
			["It's a lovely fire.", "flustered", "It's tiny. ...It's lovely. Stop making me agree with you."]]},
		{"place": "cliff", "invite": "Charlotte has written a note in very neat letters: 'Cliff bench. Sunset. Lesson two.'",
		 "open": "The bench at the top of the Cliff Path. Charlotte has a page from her lesson plan folded in her lap, and won't show you yet.",
		 "say": [["neutral", "Lesson two: you're allowed to be good at something without being good at everything."],
			["flustered", "I wrote it for the first-years. I read it out loud to check it. It was for me. Obviously. Don't look at me."]],
		 "reply": [["Lesson two is true.", "neutral", "I know it's true. I'm just new at believing it. Sit closer. That helps the believing."],
			["What's lesson three?", "bright", "Lesson three is a secret. You have to come back next week. Bring barley."],
			["I'm looking anyway.", "flustered", "...Fine. Look. I'm used to being looked at when I set things on fire. This is different. I'm not on fire."]]},
	],
}


static func ready(save: Dictionary, id: String) -> bool:
	if not PLANS.has(id) or Stages.stage(save, id) != "lovers":
		return false
	var done := int((save.get("plans_done", {}) as Dictionary).get(id, 0))
	if done >= (PLANS[id] as Array).size():
		return false
	var last = (save.get("plans_last", {}) as Dictionary).get(id, null)
	return last == null or int(save.get("evenings", 0)) - int(last) >= PLAN_GAP


static func _next(save: Dictionary, id: String) -> Dictionary:
	return PLANS[id][int((save.get("plans_done", {}) as Dictionary).get(id, 0))]


## The row on her room board: {name, line}; {} when she has no plan tonight.
static func invite(save: Dictionary, id: String) -> Dictionary:
	if not ready(save, id):
		return {}
	return {"name": "%s's plan" % D.CAST[id].name, "line": String(_next(save, id).invite)}


## Take tonight's plan: {place, steps}, and mark it used. {} when there is none.
static func take(save: Dictionary, id: String) -> Dictionary:
	if not ready(save, id):
		return {}
	var p := _next(save, id)
	var done: Dictionary = save.get("plans_done", {})
	done[id] = int(done.get(id, 0)) + 1
	save["plans_done"] = done
	var last: Dictionary = save.get("plans_last", {})
	last[id] = int(save.get("evenings", 0))
	save["plans_last"] = last
	var steps: Array = [["n", String(p.open)]]
	for l in p.say:
		steps.append(["s", l[0], l[1]])
	var ch: Array = []
	for r in p.reply:
		ch.append([r[0], 1, [["s", r[1], r[2]]]])
	steps.append(["c", ch])
	return {"place": String(p.place), "steps": steps}
