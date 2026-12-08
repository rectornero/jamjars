extends RefCounted
## Callback lines: later evenings quote back a choice you made earlier with the same person.
## Each entry is tied to one real choice label in that person's scenes (scripts/data.gd ROUTES, scripts/extra/<id>.gd DATES).
##   key    unique per person (saved in cb_used once it has played)
##   scene  where the choice was made: "route:<step>" (0..4 dates, 5 finale), "epilogue", "night:<n>", "care:help", "care:rest"
##   pick   the exact choice label the player clicked
##   at     where it may play: "date" (a route evening), "night" (before a night conversation) or "ending"
##          (the morning after a Stay, or the ten-night story ending)
##   min    for "date": the earliest route step it may open (always later than its scene);
##          for "night": how many nights must already be behind you
##   steps  ordinary scene steps (["s", mood, text] / ["n", text] / ["y", text]); {name} works as usual
## tests/callbacks_test.gd checks every pick against the live scene data, so a renamed choice fails loudly.

const LINES := {
	"aria": [
		{"key": "clipboard", "scene": "route:0", "pick": "Take the clipboard. Gently. Hide it behind your back", "at": "date", "min": 1, "steps": [
			["s", "bright", "I found the clipboard, by the way. It still says 'be normal' twelve times. I've added a thirteenth: 'unless they hide your clipboard, in which case, relax'."]]},
		{"key": "welcome_game", "scene": "route:0", "pick": "Say welcome back. Make it a game", "at": "date", "min": 1, "steps": [
			["s", "bright", "Welcome! ...Sorry. That's your fault. Ever since you made it a game, every door I walk through, a little voice says 'welcome back', and it's yours. I've been winning on my own all week."]]},
		{"key": "terrible_face", "scene": "route:1", "pick": "Make a terrible face to set it off", "at": "date", "min": 2, "steps": [
			["s", "flustered", "Don't do the face. I'm warning you. I'm already doing the third smile just from remembering the face."]]},
		{"key": "wait_smile", "scene": "route:1", "pick": "Then I'll wait for it. No rush", "at": "date", "min": 2, "steps": [
			["s", "neutral", "You can't do the waiting thing again. 'No rush.' It works every single time. It's a flaw in my security and I can't patch it."]]},
		{"key": "laced", "scene": "route:2", "pick": "Lace your fingers with hers", "at": "night", "min": 0, "steps": [
			["s", "neutral", "Remember the handshake under the two moons, the one you turned into something else? Lace them again. ...There. Contract renewed. Indefinitely."]]},
		{"key": "knuckles", "scene": "route:2", "pick": "Kiss her knuckles instead", "at": "night", "min": 0, "steps": [
			["s", "flustered", "Last time you kissed my knuckles, the moons were watching. Tonight it's only the lamp, and I've had a firm word with the lamp."]]},
		{"key": "fork", "scene": "route:3", "pick": "Steal a bite off her fork instead", "at": "ending", "min": 0, "steps": [
			["s", "bright", "I'm keeping a list of us. Item one: the smoky noodles. Item two: you stealing the bite off my fork. I've ruled that it was better off my fork. That's official now. It's in green."]]},
		{"key": "on_three", "scene": "route:4", "pick": "Sit with her. Send it together, on three", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "We said 'on three' and I pressed it on two. I still count before every hard thing. One, two... and I never need three, because you're already there for three."]]},
	],
	"matilda": [
		{"key": "watch_door", "scene": "route:0", "pick": "I'll watch the door tonight. You watch me", "at": "date", "min": 1, "steps": [
			["n", "Matilda takes the seat with its back to the door. She sees you notice."],
			["s", "neutral", "You said you'd watch the door and I'd watch you. Standing order. I haven't cancelled it."]]},
		{"key": "my_exit", "scene": "route:0", "pick": "Which exit is mine?", "at": "date", "min": 1, "steps": [
			["s", "bright", "Your exit's the left one, still. The slow one. I checked it on the way in. Habit. ...Also I like knowing where you'll be."]]},
		{"key": "take_me", "scene": "route:1", "pick": "If you ever go, take me with you", "at": "date", "min": 2, "steps": [
			["s", "neutral", "'Take me with you.' I thought about that on watch. Still all walking. I've added you to the walking in my head. It's much better walking."]]},
		{"key": "unpack_one", "scene": "route:1", "pick": "Maybe unpack one thing?", "at": "date", "min": 2, "steps": [
			["s", "neutral", "I unpacked the coat. Like you said. It's on a hook. It's been on that hook for days. I go and look at it sometimes, like it might have left."]]},
		{"key": "seven_skips", "scene": "route:3", "pick": "Show off a seven-skip throw first", "at": "night", "min": 0, "steps": [
			["s", "bright", "Nine. Nine skips this morning while you were still asleep. Your seven is beaten. I'm insufferable now, as promised. Kiss the champion."]]},
		{"key": "wrist", "scene": "route:3", "pick": "Stand behind her and guide her wrist", "at": "night", "min": 0, "steps": [
			["s", "flustered", "Every stone I've thrown since the beach, I can feel you behind me, guiding my wrist. Terrible for my aim. I'm not asking you to stop."]]},
		{"key": "then_stay", "scene": "route:4", "pick": "Take her hand. 'Then stay'", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "'Then stay.' You made it sound easy. Report, for the record: it was. It was easy. It took me a whole holiday to find out."]]},
		{"key": "biscuit", "scene": "route:4", "pick": "Ask which moon she'd pick", "at": "ending", "min": 0, "steps": [
			["s", "bright", "You asked which moon I'd pick. Biscuit, still. ...Except I've been calling you Biscuit in my head for a week. Don't make that face. It's a field promotion."]]},
	],
	"wilhelm": [
		{"key": "table_perfect", "scene": "route:0", "pick": "The table's perfect. Leave it", "at": "date", "min": 1, "steps": [
			["s", "bright", "I didn't bring the table tonight. You said it was perfect, so I've retired it. Undefeated. It lives on a high shelf now, being perfect, and I visit it."]]},
		{"key": "carry_me", "scene": "route:0", "pick": "Can you carry me back like that too?", "at": "date", "min": 1, "steps": [
			["s", "flustered", "You asked if I could carry you back like the table. I've been practising. With sacks of flour. Delia thinks I've joined a strange religion."]]},
		{"key": "warm_cup", "scene": "route:0", "pick": "Wrap your hands around his on the cup", "at": "date", "min": 2, "steps": [
			["s", "neutral", "I keep warming my hands on cups, and it isn't the same without your hands round the outside of mine. I've tested this very carefully. Science."]]},
		{"key": "boots", "scene": "route:2", "pick": "Stand on his boots. Let him lead", "at": "night", "min": 0, "steps": [
			["s", "bright", "Stand on my boots? Just for a minute. No music. I liked it so much the first time I forgot how dancing goes, and I'd only just learned."]]},
		{"key": "not_too_much", "scene": "route:2", "pick": "You've never been too much for me", "at": "night", "min": 0, "steps": [
			["s", "neutral", "You told me I've never been too much for you. I believed it. I'm very gullible about you. Tonight I'd like to be exactly enough. Gently."]]},
		{"key": "brass_flower", "scene": "route:3", "pick": "Pin it to your collar, right now", "at": "ending", "min": 0, "steps": [
			["s", "flustered", "You still wear the brass flower. Every day. I see it across a room and I have to sit down. I'm a very big man. I sit down a lot now."]]},
		{"key": "first_cup", "scene": "route:4", "pick": "Take the first cup and drink it, slowly", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "You drank the first of the eleven cups. I drank the other ten in your honour, like I said. Very long night. Best I've ever slept."]]},
	],
	"martin": [
		{"key": "same_bet", "scene": "route:0", "pick": "Those are the same bet", "at": "date", "min": 1, "steps": [
			["s", "bright", "'Those are the same bet.' I've been turning that over like a coin. Nobody's ever caught me that fast. I've had to revise my estimate of you twice. Upwards."]]},
		{"key": "deal_me_in", "scene": "route:0", "pick": "Deal me in", "at": "date", "min": 1, "steps": [
			["s", "neutral", "You lost every hand that first night and smiled anyway. I have no system for a person who smiles at losing. Deal you in? I'll lose on purpose. Probably. Possibly."]]},
		{"key": "the_boy", "scene": "route:1", "pick": "I like the boy. Tell him I said so", "at": "date", "min": 2, "steps": [
			["s", "flustered", "The boy from behind the card table says hello. He's been unbearable since you said you liked him. He wants to know if the offer still stands. ...So do I."]]},
		{"key": "confess", "scene": "route:1", "pick": "Then confess something. I'm listening", "at": "date", "min": 2, "steps": [
			["s", "neutral", "I owe you another confession, since you asked for one. I didn't cheat once this week. Not at cards, not at anything. It felt very strange. I blame you."]]},
		{"key": "cheek", "scene": "route:2", "pick": "Kiss his cheek. Sixty percent he didn't see it coming", "at": "night", "min": 0, "steps": [
			["s", "bright", "Fifty-eight, I said, when you kissed my cheek. I see them coming now. I find I don't mind. Seeing it coming is half the pleasure. The other half is you."]]},
		{"key": "bet_on_me", "scene": "route:2", "pick": "Put your hand in his. 'Bet on me'", "at": "night", "min": 0, "steps": [
			["s", "neutral", "'Bet on me,' you said, and I went all in. I check my winnings every night. Still here. Still you. Best odds I've ever been given."]]},
		{"key": "bell", "scene": "route:3", "pick": "Ring his bell. 'Sure thing'", "at": "ending", "min": 0, "steps": [
			["s", "bright", "I kept the bell you rang at me. It chimes whenever anyone says 'sure thing'. I've stopped saying it. I don't need to. I've got the real one right here."]]},
		{"key": "scared_club", "scene": "route:4", "pick": "Me too. We can be scared together", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "We're still a club of two scared people. Membership is closed. The snacks have improved enormously."]]},
	],
	"clem": [
		{"key": "worse_joke", "scene": "route:0", "pick": "Tell her a worse one, on purpose", "at": "date", "min": 1, "steps": [
			["s", "bright", "I've spent all week trying to write a joke worse than your crumbs one. I can't. Nobody can. It's on the board in a little chalk frame."]]},
		{"key": "specials", "scene": "route:0", "pick": "Ask what the specials used to spell", "at": "date", "min": 1, "steps": [
			["s", "neutral", "You've had one word of the old code for days. You can have another tonight, if you've been good. ...You've been good. Lemon, iris, kirsch, elder. Read it down. That's all. Don't rush the code."]]},
		{"key": "customer_tax", "scene": "route:1", "pick": "Take hers and drink half of it back", "at": "date", "min": 2, "steps": [
			["s", "bright", "Customer's tax. You invented it and I've been charging it. Wilhelm paid it with a perfectly straight face. You've broken the economy of an entire holiday."]]},
		{"key": "room_awake", "scene": "route:1", "pick": "Tell her she kept the room awake", "at": "date", "min": 2, "steps": [
			["s", "neutral", "You said I kept the room awake. I wrote it on the board, very small, in the corner nobody reads. No code. It only means what it says. I read it every morning."]]},
		{"key": "good_column", "scene": "route:2", "pick": "Tell her to start a new column, just for us", "at": "night", "min": 0, "steps": [
			["s", "neutral", "The column for good ones. I count it before bed. It's getting long. ...Add tonight. Go on. You hold the chalk."]]},
		{"key": "best_of_three", "scene": "route:2", "pick": "'Best of three?'", "at": "night", "min": 0, "steps": [
			["s", "bright", "The silver pin still comes up heads every time I flip it. Ever since your best of three. It's the only thing it's good for now. I think it likes you. I think a few of us do."]]},
		{"key": "jetty", "scene": "route:3", "pick": "Lean the rest of the way in", "at": "ending", "min": 0, "steps": [
			["s", "flustered", "The jetty. You leaned the rest of the way in and there was chalk on both our noses. I gave it one mark. One. The best mark I've ever given anybody."]]},
		{"key": "not_visitor", "scene": "route:4", "pick": "Say the real thing: you don't want to be a visitor in her life", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "You said you didn't want to be a visitor in my life. You're not. You've got a box on the board and the stool on the right side of the counter. Visitors don't get the stool."]]},
	],
	"delia": [
		{"key": "fork_help", "scene": "route:0", "pick": "Pick up a fork and offer to help", "at": "date", "min": 1, "steps": [
			["s", "bright", "Show me your hands. ...Still gripping. By the stem, remember. I've been wanting to fix your grip since that first morning in the galley. For tuning reasons."]]},
		{"key": "his_hum", "scene": "route:0", "pick": "Ask what he sounded like", "at": "date", "min": 1, "steps": [
			["s", "neutral", "Nobody had asked what my father sounded like in years. Only you. I hummed flat on purpose this morning, at the rail. It sounded like him. It sounded a bit like you asking."]]},
		{"key": "wobbly_fork", "scene": "route:1", "pick": "Tell her it's wobbly, but it's yours, and you want it kept", "at": "date", "min": 2, "steps": [
			["s", "bright", "Your wobbly fork is still in the middle of the case. I struck it at midnight, on my own, standing up. Still wobbly. Every fork gets kept, and some of them get played by me."]]},
		{"key": "watch_hands", "scene": "route:1", "pick": "Ask her to tune one alone, so you can watch her hands", "at": "date", "min": 2, "steps": [
			["s", "flustered", "Since you watched my hands, I can't tune without wondering if you're looking. I've started gripping. The hall would be furious. Say something so I let go."]]},
		{"key": "to_her_ear", "scene": "route:2", "pick": "Strike it and hold it to her ear", "at": "night", "min": 0, "steps": [
			["s", "neutral", "You held the little fork to my ear, that night on the Bridge. I've brought it. You strike it. I'll pretend I'm not listening."]]},
		{"key": "warm_star", "scene": "route:2", "pick": "Point, carefully, at one small warm star", "at": "night", "min": 0, "steps": [
			["s", "neutral", "Your star. The small warm one that isn't Sonnet. I find it every night from the springs now. It keeps turning up, like somebody I know."]]},
		{"key": "float", "scene": "route:3", "pick": "Offer to teach her to float", "at": "ending", "min": 0, "steps": [
			["s", "bright", "I float now. On purpose. In the sea, which moves. You taught me, and I didn't sink, and I'll never forgive you for being right."]]},
		{"key": "let_it_be_tired", "scene": "route:4", "pick": "Take her father's side: let it be tired", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "You voted with the margin. LET IT BE TIRED. Against me. I've copied the Tuesday page out again: his writing, mine, and 'whatever {name} thinks' at the bottom, in pencil."]]},
	],
	"charlotte": [
		{"key": "read_page", "scene": "route:0", "pick": "Hold the page and read it out, slowly", "at": "date", "min": 1, "steps": [
			["s", "neutral", "I learned the spell you read me, the one among the scorched pages. I hear it in your voice when I cast it. Slowly. It works more often in your voice. Don't let that go to your head."]]},
		{"key": "worried", "scene": "route:0", "pick": "Say you heard the bangs and got worried", "at": "date", "min": 1, "steps": [
			["s", "flustered", "You said you heard the bangs and got worried. So I've been doing quieter bangs. For your nerves. Not because I care. I care a medium amount."]]},
		{"key": "stubborn", "scene": "route:1", "pick": "Tell her it suits her. Big and stubborn", "at": "date", "min": 2, "steps": [
			["s", "bright", "Big and stubborn. You said it suits me, so I've been stubborn all week to prove it. I lit a candle and refused to let it get any bigger. It tried. I won."]]},
		{"key": "home", "scene": "route:1", "pick": "Tell her the ship stays her home whatever she chooses", "at": "date", "min": 2, "steps": [
			["s", "neutral", "You said it stays my home whatever I choose. I wrote that down. In ink. Fireproof ink. I tested it. Twice. Mostly by accident."]]},
		{"key": "wish", "scene": "route:2", "pick": "Ask what the wish was", "at": "night", "min": 0, "steps": [
			["s", "neutral", "My lantern wish. 'That this keeps happening.' It keeps happening. I'm counting. Tonight's another one. Don't say it out loud, it'll get shy."]]},
		{"key": "firebreak", "scene": "route:2", "pick": "Stand next to her: 'I'll be your firebreak'", "at": "night", "min": 0, "steps": [
			["s", "flustered", "Still my firebreak? You're a person in a wool coat, I keep telling you. ...Hang the coat up, then. Over there. For fire safety. Strictly."]]},
		{"key": "write_back", "scene": "route:3", "pick": "Help her write back, tonight", "at": "ending", "min": 0, "steps": [
			["s", "bright", "The academy wrote back. To the third draft, the one we sent. They want me to visit. I said I'd come, and I'd bring my own firebreak."]]},
		{"key": "beret", "scene": "route:4", "pick": "Produce a straw beret you had Posy make", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "I still have the straw beret. Posy says it's the only straw anywhere near me that's never caught. I wear it to every sunset. It's a very serious hat."]]},
	],
	"mara": [
		{"key": "hello_gerald", "scene": "route:0", "pick": "Say hello to Gerald, properly", "at": "date", "min": 1, "steps": [
			["s", "bright", "Gerald says evening! He's been asking after you since you said hello properly. He's a sandbag. He doesn't ask about much. He asks about you."]]},
		{"key": "under_bag", "scene": "route:0", "pick": "Sit down under the bag with her", "at": "date", "min": 1, "steps": [
			["s", "neutral", "Sit with me a minute first? Like under the bag, that first night. I've tried it on my own. The bag swings, nobody sits, and it's just me and the crowd in my head."]]},
		{"key": "witness", "scene": "route:1", "pick": "Offer a line for the letter: 'She trains properly. I've watched'", "at": "date", "min": 2, "steps": [
			["s", "bright", "Nadir wrote back! He framed your witness statement AND he hated it. Both! I told you! He wants another one. I said you charge."]]},
		{"key": "not_porridge", "scene": "route:1", "pick": "Ask what's on the page under her arm", "at": "date", "min": 2, "steps": [
			["s", "flustered", "This week's letter goes out tomorrow. Four lines porridge, nine lines not porridge. You asked about the page once, and now there's twice as much not-porridge."]]},
		{"key": "a_lot", "scene": "route:2", "pick": "'You're a lot. That's not the same as too much'", "at": "night", "min": 0, "steps": [
			["s", "neutral", "A lot. Not too much. Say the difference again? ...I'm going to ask every time. It's my favourite sentence and I can't do it in your voice."]]},
		{"key": "walk_with", "scene": "route:2", "pick": "'Keep walking up to people. I'll walk with you'", "at": "night", "min": 0, "steps": [
			["s", "bright", "We take turns, remember? I go first. ...I walked all the way up to you. Your turn to walk the rest."]]},
		{"key": "yes", "scene": "route:3", "pick": "'Yes'", "at": "ending", "min": 0, "steps": [
			["s", "neutral", "Lantern Night. I asked first, and you said yes. One word. I've done a lot of loud things. That was the quietest, and it's the one I keep."]]},
		{"key": "sitter", "scene": "route:4", "pick": "'I'll be the someone. Professional sitter'", "at": "ending", "min": 0, "steps": [
			["s", "bright", "Gerald's Gym has a bench now, with a brass plate. 'Professional sitter. Do not disturb, they're working.' It's yours. You've got the job for life."]]},
	],
}
