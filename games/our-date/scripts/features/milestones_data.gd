extends RefCounted
## Milestones: three small moments per date, written in each voice, set at the resort on Halcyon Shore.
##   kiss:  the first kiss that counts ("the official one"). Routes may already hold a kiss, so every scene
##          says, in its own way, that whatever came before was a rehearsal. Brief and tender, nothing more.
##   tiff:  a first small disagreement and its make-up, in the same scene. Gentle, resolved, never a breakup.
##   anniv: ten evenings since your first evening out together.
## Step shapes are data.gd's. The scenes are played at the end of an evening, so each opens with "Later".
## Every option is warm and worth one heart: nothing here is a test.

const KEYS := ["kiss", "tiff", "anniv"]
const KIND_NAMES := {"kiss": "First kiss", "tiff": "First tiff, made up", "anniv": "Ten evenings"}
## Album keys and card titles (scripts/features/album.gd shows the title on the card; %s = their name).
const ALBUM_KEYS := {"kiss": "first_kiss", "tiff": "first_tiff", "anniv": "anniversary"}
const ALBUM_TITLES := {"kiss": "First kiss with %s", "tiff": "A first tiff with %s, made up", "anniv": "Ten evenings with %s"}

const SCENES := {
	"aria": {
		"kiss": {"title": "Off the Record", "steps": [
			["n", "Later, the boardwalk lamps are going out one by one, and Aria has stopped walking."],
			["s", "neutral", "Can I say something without it going in a report? I write everything down. Treaty notes, tea orders, who sat where."],
			["s", "flustered", "I haven't written you down once. I think it's because I don't want you to be a note. I want you to be a thing that happened."],
			["c", [
				["Kiss her, off the record", 1, [["n", "You lean in. She meets you halfway, and for once in her life she doesn't say thank you afterwards. She just stays there, forehead to yours."]]],
				["'Then let's make something happen'", 1, [["n", "She laughs, and kisses you first, quick and certain, like she's signing something important."]]]]],
			["s", "flustered", "That's the first one that counts. Anything before was a draft. I'm not writing it down."],
			["s", "bright", "...I'm going to write it down. Just the date. Just a little star next to it."],
		]},
		"tiff": {"title": "The Covered Shift", "steps": [
			["n", "Later, back at the resort, Aria finds out you asked Nero to cover her morning at the Hall so she could sleep in."],
			["s", "neutral", "You asked Nero. About my shift. Without asking me."],
			["s", "flustered", "I know it was kind. I know. It's just that the one thing I'm good at is never needing anyone to do that. And you went round me."],
			["y", "I should have asked you first. I'm sorry."],
			["s", "neutral", "...And I should have said I was tired. You only went round me because I wouldn't. That's half mine."],
			["c", [
				["'Next time I ask, and you tell me the truth'", 1, [["s", "bright", "Deal. I'll draft it. ...I'm joking. A handshake. ...A kiss, then. A kiss is binding."]]],
				["'Can I still bring you breakfast in bed?'", 1, [["s", "flustered", "That's allowed. That's very allowed. Ask anyway. I like being asked."]]]]],
			["s", "dozing", "I slept until nine, you know. Nine! The Hall didn't fall down. Don't tell anyone. ...Thank you."],
		]},
		"anniv": {"title": "One Bullet Point", "steps": [
			["n", "Ten evenings since your first one together. Aria, of course, has noticed."],
			["s", "bright", "I made you a card. It isn't a report. It has no bullet points. ...It has one bullet point."],
			["n", "The card says TEN EVENINGS, and underneath, the single bullet point: • More."],
			["s", "flustered", "I drafted more bullet points. They all said the same thing, so I took them out. Efficiency."],
			["c", [
				["'Seconded'", 1, [["s", "bright", "Motion carried. Unanimous. I'll inform the Constellation. ...I won't inform the Constellation."]]],
				["Add a second bullet point", 1, [["n", "You write '• All of them.' She reads it three times and holds the card to her chest like a signed treaty."]]]]],
			["s", "neutral", "Ten evenings, and I haven't once wanted to go and check on the Hall. You're very bad for my work. Stay bad for it."],
		]},
	},
	"matilda": {
		"kiss": {"title": "Cleared", "steps": [
			["n", "Later, the end of the pier. Matilda has her back to the rail: the whole resort in front of her, nothing behind her but the sea."],
			["s", "neutral", "I've done a sweep. Nobody's watching. The Pigeon's on the other pier. We're clear."],
			["y", "Clear for what?"],
			["s", "flustered", "Don't make me say it. I've been planning the approach for three evenings. There were diagrams."],
			["c", [
				["'Show me the diagrams'", 1, [["s", "flustered", "...There's only one. It's two dots. They get closer."], ["n", "They do."]]],
				["Close the distance yourself", 1, [["n", "She doesn't flinch. She leans in to meet you as if she's been waiting at that exact spot for years."]]]]],
			["n", "It's brief and careful, and it's the first time in a long time she's closed her eyes somewhere she can't see the exits."],
			["s", "neutral", "That one's the first. Officially. Anything before it was reconnaissance."],
		]},
		"tiff": {"title": "The Chair", "steps": [
			["n", "Later, at the terrace café, you get there first and sit in the chair facing the door. Without thinking."],
			["s", "neutral", "That's my chair."],
			["y", "It's just a chair."],
			["s", "flustered", "It's not just a chair. It's the chair. I know it's stupid. Seven years out and I still can't sit with a door behind me. ...Don't look at me like that."],
			["n", "She takes the other chair, stiff as a fence post, and watches the door in the window's reflection instead. It's a long two minutes."],
			["y", "I wasn't thinking. Swap with me."],
			["s", "neutral", "No. Stay. ...I want to try. You watch the door for me. Tell me if anything happens."],
			["c", [
				["Report on the door, very seriously", 1, [["y", "A waiter. Another waiter. A small dog. The dog looks shifty."], ["s", "bright", "Keep an eye on the dog. ...This is ridiculous. I'm actually relaxing. Don't stop."]]],
				["Move your chair round beside hers", 1, [["n", "Side by side, both facing the door. She bumps your shoulder with hers, which in Matilda means sorry, thank you and you're an idiot, all at once."]]]]],
			["s", "neutral", "Next time, the chair's yours. Some of the time. I'll get there."],
		]},
		"anniv": {"title": "Incident Report", "steps": [
			["n", "Ten evenings since your first. Matilda has written a report."],
			["n", "It's one page, handwritten and signed, and it's been folded very small and carried in her breast pocket all day."],
			["s", "neutral", "Ten evenings. Incidents: none. Exits checked: all of them, every time. Times I forgot to check because I was looking at you: four. I'm logging those as incidents."],
			["s", "flustered", "They're the only incidents I want more of."],
			["c", [
				["'Request permission for a fifth incident'", 1, [["s", "flustered", "...Granted. Now. Before I think about it."]]],
				["Salute her", 1, [["s", "bright", "Don't salute me. I deserted. ...Do it again. It's different when it's you."]]]]],
			["s", "neutral", "Ten. I've stayed in places for less. I've stayed in uniforms for less. Let's keep going and see which number scares me."],
		]},
	},
	"wilhelm": {
		"kiss": {"title": "Very Gently", "steps": [
			["n", "Later, on the beach. Wilhelm has spread the blanket out, smoothed it twice, and is sitting on the very edge of it as if it belongs to someone else."],
			["s", "flustered", "I've been thinking about kissing you for days. I keep not doing it. I'm afraid I'll do it too hard. That's silly. Is it silly?"],
			["y", "It's not silly."],
			["s", "neutral", "These hands have done a lot of things. I want them to do this one gently. Would you show me how gently?"],
			["c", [
				["Take his face in your hands and kiss him softly", 1, [["n", "He goes completely still, the way a big dog does when it's handed something precious, and kisses you back as if you were spun sugar."]]],
				["'You already know how. You make tea.'", 1, [["s", "flustered", "...Like making tea. Warm, not hot. Slowly. ...Ah."], ["n", "It's exactly like that."]]]]],
			["s", "bright", "That's the first one. The proper one. I'm not counting any before it. I was too nervous to do them properly."],
			["s", "flustered", "Could we do the second one now? So I know the first wasn't luck?"],
		]},
		"tiff": {"title": "Too Much to Carry", "steps": [
			["n", "Later, halfway down the cliff path to the cove, Wilhelm takes the basket off you. Then the blanket. Then your shoes, which you were wearing."],
			["y", "Wilhelm. I can carry a basket."],
			["s", "flustered", "I know you can. I just like carrying things for you. It's what I'm good at."],
			["y", "I'd like to carry something for you sometimes. You never let me."],
			["n", "He stops in the middle of the path and looks at the basket, the blanket, your shoes, and the small folding table, which he has also brought."],
			["s", "neutral", "...You're right. I don't let anyone. Twenty years of being the one who carries. I forgot people can just offer."],
			["c", [
				["Carry the smallest cup, proudly", 1, [["s", "bright", "That's the most important cup. That's my cup. Don't drop it. ...You won't. I know you won't."]]],
				["Take the blanket, and his hand", 1, [["n", "It takes him a moment to let go of the blanket. Then he swings your joined hands, just a little, all the way down."]]]]],
			["s", "neutral", "Next time you carry the basket and I'll carry the table. ...I'm still bringing the table."],
		]},
		"anniv": {"title": "The Third Cup", "steps": [
			["n", "Ten evenings since your first. Wilhelm has set out three cups on the terrace table."],
			["s", "neutral", "One for you, one for me, and one for the ten evenings. I know an evening can't drink tea. I wanted it to have a cup anyway."],
			["s", "flustered", "Is that too much? It's too much. I'll put it away."],
			["c", [
				["'Pour it. It's earned it.'", 1, [["n", "He pours three cups of chamomile, very carefully, and you both clink against the third."]]],
				["Drink from the third cup yourself", 1, [["s", "bright", "You drank the anniversary! ...No, that's better. Now it's part of you."]]]]],
			["n", "The third cup stays on the table all evening, steaming gently, keeping the two of you company."],
			["s", "neutral", "Ten evenings. I counted them on my fingers. I'll need the other hand soon. I'd like to need it."],
		]},
	},
	"martin": {
		"kiss": {"title": "No More Counting", "steps": [
			["n", "Later, the resort's card room is empty except for the two of you, a deck nobody is playing with, and Martin pretending to shuffle it."],
			["s", "neutral", "I've been working out the odds of kissing you tonight. I'm a professional. I'm very good at odds."],
			["y", "And?"],
			["s", "flustered", "They came out so high I didn't trust them. So I'm going to do what I tell everyone in the confessional. Stop counting. Just ask."],
			["s", "neutral", "May I?"],
			["c", [
				["'Yes'", 1, [["n", "He sets the deck down like a man folding the best hand he's ever held, and kisses you slowly, like someone who has finally stopped hedging."]]],
				["Kiss him before he's finished asking", 1, [["s", "flustered", "...You didn't let me finish. That's cheating. I've never been so glad to be cheated."]]]]],
			["s", "bright", "That's the first. Officially. I don't count anything I didn't see coming, and I've seen this one coming for weeks."],
		]},
		"tiff": {"title": "Out Loud", "steps": [
			["n", "Later, Clem tells you that Martin placed a bet on you at the card table, in front of half the crew: that you'd stay till the end of the leave."],
			["y", "You bet on us? Out loud? With Clem?"],
			["s", "flustered", "...Not on us. On you. You're the only sure thing I've got, and I put it on the table like a fool, because I was proud of it."],
			["s", "neutral", "I can hear how it sounds. Like you were the stakes. You're not the stakes. You never were."],
			["y", "I know. I just wish you'd told me before you told the table."],
			["s", "neutral", "You're right. Twenty years keeping everyone else's secrets, and the one good thing I've got, I announce across a card room. I'm sorry."],
			["c", [
				["'What did you win?'", 1, [["s", "flustered", "Two tickets to the springs. I was going to surprise you. ...Surprise. Come with me?"]]],
				["'Next time, bet on us together. And tell me first.'", 1, [["s", "bright", "Partners. Split the winnings. That's a better bet anyway. Shake on it? ...Or the other thing. The other thing works too."]]]]],
			["s", "neutral", "I'll still bet on you. I just won't do it out loud. I'll keep it in here, with the other sure things."],
		]},
		"anniv": {"title": "Ten of Hearts", "steps": [
			["n", "Ten evenings since your first. Martin deals ten cards face down in a row on the terrace table."],
			["s", "neutral", "One for every evening. I've stacked them. Don't look. ...All right, look."],
			["n", "Ten hearts, every one of them. The last is the ten of hearts, with a little star drawn on it in pen."],
			["s", "flustered", "I cheated. Badly. On purpose. It's the only time I'll ever cheat with you."],
			["c", [
				["'Deal me another ten'", 1, [["s", "bright", "Another ten. And another. I'll need a bigger deck. I'll need a casino."]]],
				["Turn one back over, for later", 1, [["s", "neutral", "Saving one for a rainy day. ...Clever. You learn fast."]]]]],
			["s", "neutral", "Ten for ten. A perfect hand. I've never held one before. I'd quite like to keep holding it."],
		]},
	},
	"clem": {
		"kiss": {"title": "A New Column", "steps": [
			["n", "Later, the resort bar after closing. Clem has borrowed the menu board and is wiping it clean, very slowly."],
			["s", "bright", "I need a fresh board for this. New column. Very important. It can't share with the jokes."],
			["y", "What's the column for?"],
			["s", "flustered", "...Kisses. First ones. Official ones. Anything before tonight was a rehearsal, and I don't score rehearsals."],
			["s", "neutral", "So I'm going to kiss you, and then I'm going to put a mark up. If that's all right. Is it all right? Say it's all right."],
			["c", [
				["'It's all right'", 1, [["n", "She kisses you across the bar with the chalk still in her hand, laughing a little because she can't help it, and then not laughing at all."]]],
				["Lean over the bar first", 1, [["n", "You meet her halfway across the counter. Her chalk drops. Neither of you picks it up for a while."]]]]],
			["n", "Afterwards she draws one careful line in the new column. Then a tiny heart next to it, which she pretends she didn't."],
			["s", "bright", "One mark. Don't let anyone tidy the board."],
		]},
		"tiff": {"title": "Not for the Board", "steps": [
			["n", "Later, you spot it on the bar's chalkboard: a joke about you. A good one, honestly. Everyone's read it. It's already got two marks."],
			["y", "Clem. Is that about me?"],
			["s", "bright", "It's a good one! It's got three marks! Four, now. Wilhelm just walked past."],
			["y", "I'd have liked to be asked first."],
			["n", "Her face falls. Not much. Just enough to see."],
			["s", "neutral", "...Right. Yeah. I put everything on the board. It's how I keep people. For three years everything I heard went in a column somewhere. I forget some things aren't for the board."],
			["s", "flustered", "You're not a bit. You're the one thing I don't want to be funny about, and I went and made you funny. Sorry."],
			["c", [
				["'Leave it up. But I get to write one about you.'", 1, [["n", "You do. It's dreadful. She gives it three marks anyway and laughs so hard she has to sit on the floor behind the bar."]]],
				["Wipe it off together", 1, [["n", "She hands you the cloth and you wipe it off side by side. In the clean space she writes, small: SORRY. Then: 1 MARK TO YOU."]]]]],
			["s", "bright", "New house rule: anything about you goes past you first. That's a promise. That's chalked."],
		]},
		"anniv": {"title": "Regular", "steps": [
			["n", "Ten evenings since your first. Clem hasn't mentioned it all evening, which is how you know she's planning something."],
			["s", "bright", "Right. Look at the board. No, the corner. The bottom corner."],
			["n", "Down in the corner: ten neat chalk marks, one for every evening, with a line struck across them like a gate. Above them, one word: REGULAR."],
			["s", "flustered", "It's the highest thing anyone can be, two flights down. I don't give it out. I've given it out twice. The cellist, and Laura."],
			["c", [
				["'I'll wear it with pride'", 1, [["s", "bright", "You'll have to. It's not a badge, it's a way of life. You come in, you sit, I pour. Forever."]]],
				["Add an eleventh mark", 1, [["s", "flustered", "That's tomorrow's! You can't put up tomorrow's mark today! ...Leave it. Leave it there. I'll make it true."]]]]],
			["s", "neutral", "Your tab's open. It's always going to be open. That's not a joke. You can tell, because I'm not laughing."],
		]},
	},
	"delia": {
		"kiss": {"title": "Before the Note Dies", "steps": [
			["n", "Later, the dock before dawn. Delia has struck the big fork and stood it on a crate, and she's sitting beside it, swinging her feet, waiting for the note to die away."],
			["s", "dozing", "Twenty seconds, maybe more. Nothing to do but listen. I'm bad at only listening. My hands get ideas."],
			["y", "What ideas?"],
			["s", "flustered", "...That's a dangerous question to ask a warden at five in the morning. I could tell you. I'd rather show you. Can I?"],
			["c", [
				["'Show me'", 1, [["n", "She kisses you, warm and a little shy, keeping her hands carefully in her lap as if someone told her not to touch the fork."]]],
				["Brush her hair out of her eyes first", 1, [["s", "flustered", "It's always in my eyes at the rail. The wind finds a way. ...Thank you."], ["n", "Then she kisses you, and the fork on the crate is still ringing."]]]]],
			["s", "bright", "There. That's the first one. Whatever happened before, I wasn't paying proper attention. I was listening for something."],
			["s", "neutral", "I wasn't listening for anything that time. Not even a bit. That's never happened."],
		]},
		"tiff": {"title": "In Order", "steps": [
			["n", "Later, you get up at five to surprise her, and by the time she comes back from the dock you've polished every fork in the velvet case and put them in a tidy row, lowest to highest."],
			["s", "neutral", "...Where's my low E?"],
			["y", "At the end. In order. It's much tidier."],
			["s", "flustered", "In order. They're not meant to be in order. They're in the order they came to me. That's how I find them in the dark. That's the only order I've ever had."],
			["s", "neutral", "Sorry. I'm cross and tired and it's five in the morning, and you were being lovely. I know you were being lovely."],
			["y", "I should have asked how you like it. It's your case."],
			["s", "neutral", "It's my case, and I want you in it. I just want the low E where my hands know it is."],
			["c", [
				["Put everything back with her", 1, [["n", "She hands you each fork and you slot it in: the one she filed at nine, the one tuned to the fountain, the tired Tuesday one. By the end she's laughing at where you'd put the A."]]],
				["Ask her to teach you the order", 1, [["s", "bright", "Strike, listen, let it ring. ...No, let go. You're gripping. Everybody grips."], ["n", "Your note comes out wobbly. She says it's the best one."]]]]],
			["s", "bright", "After an argument we play something ridiculous. That's the hall's rule. I'm going to play you the fish-market song on all nine."],
		]},
		"anniv": {"title": "Ten Chimes", "steps": [
			["n", "Ten evenings since your first. Delia hands you a little string of shells, still damp from the sea."],
			["s", "bright", "Ten chimes, one for every evening. Each one's a bit truer than the one before, because I've been practising on you."],
			["n", "The first shell is a little flat. The tenth rings perfectly, with a tiny star scratched into it."],
			["s", "flustered", "I know the first one's flat. I was nervous. You smiled at it anyway. That's when I knew."],
			["c", [
				["Ring the flat one first", 1, [["s", "flustered", "...You picked the flat one. On purpose. Wobbly, warm. You know what that means."]]],
				["Hang the star one by your bunk", 1, [["s", "neutral", "By your bunk. So it's the first thing you hear when the porthole's open. ...It's still you. It keeps being you."]]]]],
			["s", "neutral", "Thirty-nine chimes for the crew and one extra. I've tuned the extra for ten evenings now. My hands do it without asking."],
		]},
	},
	"charlotte": {
		"kiss": {"title": "Nothing Caught", "steps": [
			["n", "Later, on the sea wall. Charlotte is holding a tiny flame between her palms to keep her hands warm, and it flickers every time she looks at you."],
			["s", "flustered", "It goes wobbly when I'm nervous. Don't look at it. If you look at it, it gets worse."],
			["y", "Why are you nervous?"],
			["s", "flustered", "Because I want to kiss you, and the last time I really wanted something, a boat caught fire. I'm not saying that'll happen. I'm saying stand on the sand side."],
			["c", [
				["Close her hands over the flame, gently, and kiss her", 1, [["n", "The flame goes out between your fingers. Nothing catches. She kisses you back, warm all the way through, and laughs when she realises nothing is on fire."]]],
				["'I'll risk it'", 1, [["n", "She kisses you, quick and brave. The flame flares once, then settles small and steady, as if it's decided to behave."]]]]],
			["s", "bright", "Nothing's burning! Nothing at all! Somebody fetch the jar! The good jar!"],
			["s", "neutral", "That's the first one that counts. Before this I was too busy worrying about the furniture."],
		]},
		"tiff": {"title": "Cute", "steps": [
			["n", "Later, Charlotte shows you the flame she's been practising, steady as a candle. You tell her it's cute."],
			["s", "neutral", "Cute."],
			["y", "Very cute. In a good way."],
			["s", "flustered", "I've spent years trying to be dangerous, and you've called my best work cute. Like a kitten. Like a small loaf."],
			["n", "The flame goes out. She folds her arms and stares at the sea. The sea, sensibly, says nothing."],
			["y", "I didn't mean small like that. I meant I like it. I meant it's you."],
			["s", "neutral", "...I know you did. I'm prickly about small. Everyone always wanted me bigger. You're the first one who liked the small one, and I snapped at you for it. That's backwards."],
			["c", [
				["'Cute and terrifying. Both.'", 1, [["s", "bright", "Both! Yes! That's the right word! That's two words, but they're right!"]]],
				["Ask to see it again", 1, [["n", "She lights it again, cupped in her palms, and holds it out to you without a word. It's very small and very steady. It's very her."]]]]],
			["s", "flustered", "Next time you can say cute. Just warn me first. I'll brace."],
		]},
		"anniv": {"title": "Still Lit", "steps": [
			["n", "Ten evenings since your first. Charlotte meets you at the end of the boardwalk with a candle in a jar."],
			["n", "The glass is warm. The flame inside is no bigger than a fingernail, and perfectly steady."],
			["s", "neutral", "I lit this the evening we started. I've kept it going every evening since. I didn't fuss over it once, and it never went out."],
			["s", "flustered", "Ten evenings, one candle. I've never kept anything lit that long. Not even by accident. Especially not by accident."],
			["c", [
				["'Keep it going'", 1, [["s", "bright", "I will. I want to see how far it goes. A hundred. A thousand. I'll need more candle."]]],
				["Rest your hand on the jar beside hers", 1, [["n", "Her fingers touch yours on the glass. She doesn't say anything. The little flame leans towards you, very slightly, which she will deny later."]]]]],
			["s", "neutral", "It's the right size. Exactly the right size. So are we."],
		]},
	},
	"mara": {
		"kiss": {"title": "The One That Counts", "steps": [
			["n", "Later, on the dunes behind the resort. Mara has been sitting still for nineteen minutes, which you know because she's been counting out loud."],
			["s", "neutral", "Twenty. ...Twenty-one. That's my extra one. I always get an extra one when you're here."],
			["s", "flustered", "I want to ask you something, and I'm asking first, because I always just do things and you should get the chance to say no."],
			["s", "neutral", "Can I kiss you? Properly. A first-one kind. The kind that counts."],
			["c", [
				["'Yes'", 1, [["n", "She kisses you, and it isn't loud at all. It's the quietest thing she's ever done. Her hands shake a little, and she laughs into it."]]],
				["'You can always ask. I'll always say yes to this one.'", 1, [["s", "flustered", "Always? That's a big word. ...I'm going to test it. Right now."], ["n", "She does. It holds."]]]]],
			["s", "bright", "That one's going in my letter to Nadir. Underlined. Twice."],
		]},
		"tiff": {"title": "Quiet Hours", "steps": [
			["n", "Later, during the resort's quiet hours, Mara is telling you a story about Gerald the Third at full volume on the terrace, and you shush her."],
			["s", "flustered", "...You shushed me."],
			["y", "It's quiet hours. There's a sign."],
			["s", "neutral", "I know there's a sign. I saw the sign. It's just, people have shushed me my whole life. I thought you liked the loud."],
			["n", "She goes quiet, the wrong kind of quiet, and sits down on the terrace steps with her hands in her lap."],
			["y", "I love the loud. I just didn't want the manager throwing us out before the good bit."],
			["s", "neutral", "...Before the good bit?"],
			["y", "Gerald the Third was about to fall off the pier. I need to know if he's all right."],
			["s", "bright", "He's FINE. He's... shh. He's fine. He floated. Bears float."],
			["c", [
				["Ask her to finish it in a whisper", 1, [["n", "She does, whispering, waving her arms, doing every voice. It's the loudest whisper you've ever heard. Nobody complains."]]],
				["Walk her down to the beach, where she can be as loud as she likes", 1, [["n", "On the sand she tells the whole thing at full volume to you, the sea and one bewildered crab. The crab stays for the ending."]]]]],
			["s", "neutral", "I'm a lot. I know. Next time just say 'beach'. I'll know it means you want the story too."],
		]},
		"anniv": {"title": "Two Hundred and Ten Minutes", "steps": [
			["n", "Ten evenings since your first. Mara turns up with a blanket, Gerald the Third, and a very serious face."],
			["s", "neutral", "Ten evenings. I worked it out. Twenty-one minutes each. That's two hundred and ten minutes of sitting still with you. That's my record. That's anyone's record."],
			["s", "bright", "Nadir says two lines is enough for a letter. I wrote you eleven pages. I'll read you two lines. The rest are underlined."],
			["n", "She holds up the eleven pages. They are, in fact, mostly underlining."],
			["c", [
				["'Read me the two lines'", 1, [["s", "flustered", "'You're not too much. You're a lot, and a lot is good.' ...That's Nadir's, from years ago. I've just found someone else who means it."]]],
				["'Read me all eleven pages'", 1, [["s", "bright", "ALL of them? Really? Sit down. Get comfy. This is going to take more than twenty-one minutes."]]]]],
			["s", "neutral", "Same time tomorrow? Bring the blanket. Gerald's coming. He's family now."],
		]},
	},
}
