extends RefCounted
## Words. Hornwall walks the Horn Tithe to the Bone Altar. Everyone in the Marrow Country thinks he is
## the bravest Skulled One alive. He is, about everything over the size of a thumb.

const NAMES := {
	"hornwall": "Hornwall", "wellbreaker": "Wellbreaker", "grimgor": "Grimgor the Hoarder",
	"vex": "Sister Vex", "vorga": "Mother Vorga", "narrator": "",
}

const OPENING := [
	["narrator", "Hornwall has won three hundred duels, wrestled the river twice and headbutted a war-boar into politeness."],
	["narrator", "This morning he must carry the Horn Tithe to the Bone Altar. The road is full of very small things."],
	["hornwall", "Nobody can know."],
]

# One intro per room (index matches levels.gd). Short, so the puzzle comes first.
const INTROS := {
	"The Crumb": [["wellbreaker", "Off to the Altar, champion? Mind the lane, somebody dropped breakfast."], ["hornwall", "...A crumb. Of course. I'll go round. For the exercise."]],
	"Out of Sight": [["hornwall", "It's in the gap. The only gap."], ["hornwall", "If I can't see it, it isn't there. That's science."]],
	"Ant Lane": [["grimgor", "My ants. Well, not mine. They just won't leave. Like everything I own."], ["hornwall", "They walk in lines. Lines I can read. Lines I can wait for."]],
	"Jam Jar": [["vex", "A ladybug! She likes you, Hornwall. She's coming to say hello."], ["hornwall", "Why is there a jar. Why is there a perfect, beautiful jar."]],
	"Moth to Flame": [["hornwall", "Moths go to the light. Everybody knows that. Please let everybody be right."]],
	"The Picnic": [["grimgor", "The Picnic Field. Crumbs, buttons, ants. Everything that ever made a grown Skulled One run."], ["hornwall", "I am not running. I am advancing quickly backwards."]],
	"Lantern Garden": [["vex", "The lantern garden. Somebody lit one lamp and left a ladybug to mind it."], ["hornwall", "A lit lamp and a jar. Gifts. The garden is giving me gifts."]],
	"Coat Closet": [["wellbreaker", "Grandmother's coat closet. She swore she'd sew those buttons back on."], ["hornwall", "She didn't."]],
	"Picnic Leftovers": [["grimgor", "Leftovers! I'd hoard them, but they're mostly crumbs and one very keen ladybug."]],
	"Vorga's Sewing Room": [["vorga", "My sewing room, child. Thimbles, pebbles, a moth in the curtains. Mind my things."], ["hornwall", "I would never touch your things. I would never be near your things."]],
	"Button Hall": [["wellbreaker", "Button Hall. Grandmother's coat lost every button in the duel of '09."], ["hornwall", "Every single one. On this floor. Staring."]],
	"March of the Ants": [["grimgor", "It's the march. They march twice a year. Or every day. I lose count."], ["hornwall", "Left, right, left, right. I can count that. I'm good at counting from a distance."]],
	"Ant Traffic": [["grimgor", "Ant traffic at this hour. Hoard your patience, I always do."]],
	"Lamplighter": [["hornwall", "Two dark lamps, and a moth sitting by the gate. Without a lamp she comes looking for the next brightest thing."], ["hornwall", "My armour is very shiny."]],
	"Two Moths": [["vex", "Two moths and three lamps. Somebody's been reading poetry in here."], ["hornwall", "Every lamp is a promise. I intend to keep them all lit."]],
	"The Chase": [["vex", "This one's keen. She chases. It means she likes you."], ["hornwall", "Crates. Big, honest crates. Build me a wall, Hornwall."]],
	"Ladybugs in Pairs": [["vex", "Ladybugs come in pairs this time of year. Like vows. Best of seven."]],
	"The Pantry Run": [["grimgor", "My pantry. One ant, one ladybug, one crumb. I counted. I always count my pantry."], ["hornwall", "Then count me out of it, quickly."]],
	"Under the Table": [["wellbreaker", "Dinner's over. Under the table is where the brave ones hide the evidence."], ["hornwall", "I am not hiding. I am inspecting the floor. Closely. From the far end."]],
	"The Thimble Drawer": [["vorga", "My thimble drawer is open, child. Two thimbles, one moth, and you."], ["hornwall", "Thimbles are just very small helmets. Very small, very empty helmets."]],
	"Night Light": [["vex", "It's dark already. Light the night light, Hornwall, the moth gets lonely."], ["hornwall", "Everybody gets lonely. Some of us get lonely from a safe distance."]],
	"Back Through the Market": [["narrator", "The Tithe is given. Now Hornwall has to walk home, and the market has filled up behind him."], ["hornwall", "Same road. More crumbs. Somebody had a picnic in my honour."]],
	"The Long Way Round": [["vex", "You could take the short way, Hornwall. There's only one ladybug on it."], ["hornwall", "I'll take the long way. For the view. Of no ladybugs."]],
	"Rush Hour": [["grimgor", "Rush hour. Four ants, one road, everybody late. I'd hoard the quiet if I could find any."]],
	"Wellbreaker's Doorstep": [["wellbreaker", "Champion! You're back! Come in, come in, mind the doorstep, it's a bit... busy."], ["hornwall", "Busy with what. Wellbreaker. Busy with WHAT."]],
	"Lights Out": [["narrator", "That night, Wellbreaker walks Hornwall's road back to fetch the champion's lost cape. Wellbreaker fears nothing on this earth. Except the dark."], ["wellbreaker", "Crumbs? Lovely. Ants? Friends. But that corner has no lamp in it, and I'm not going in that corner."]],
	"The Moth Problem": [["wellbreaker", "The moths keep sitting on the lamps. Every time a moth sits down, a light goes out. On ME."], ["wellbreaker", "Jars. I need jars. Hornwall would understand. Hornwall would hate it, but he'd understand."]],
	"Bugs After Dark": [["vex", "Out late, Wellbreaker? The ladybug wants a cuddle."], ["wellbreaker", "She can have one. In the light. Everything's allowed in the light."]],
	"The Bone Altar": [["vorga", "Bring the Tithe, child. Mind the thimble on my step. I keep my needle in it."], ["hornwall", "The Gods of Death sew."]],
}

const OUTROS := {
	"The Crumb": "Around. Like a champion.",
	"Out of Sight": "Out of sight. Out of mind. Out of the lane.",
	"Ant Lane": "Patience is a kind of headbutt.",
	"Jam Jar": "She's in the jar. She looks happy. I'm happy.",
	"Moth to Flame": "Bright lamp. Happy moth. Dry armpits.",
	"The Picnic": "I advanced quickly backwards through the entire picnic.",
	"Lantern Garden": "One lamp, one jar, one ladybug. Nobody hugged anybody.",
	"Coat Closet": "Every button exactly where she left it. On the floor.",
	"Picnic Leftovers": "I left the leftovers. All of them.",
	"Vorga's Sewing Room": "I touched nothing. Nothing touched me. Perfect sewing room.",
	"Button Hall": "Not one button touched. They will tell their children about me.",
	"March of the Ants": "Every ant got where it was going. So did I.",
	"Ant Traffic": "Patience is a kind of headbutt. Twice.",
	"Lamplighter": "Shine on, moth. Over there.",
	"Two Moths": "Two moths. Three lamps. One very bright champion, standing well back.",
	"The Chase": "She chased. I built. The crate wall holds.",
	"Ladybugs in Pairs": "Two jars. Two ladybugs. Zero hugs.",
	"The Pantry Run": "The pantry is exactly as Grimgor counted it. Minus one champion.",
	"Under the Table": "Inspected. Thoroughly. From the far end.",
	"The Thimble Drawer": "Two little helmets. Nobody wore them. Nobody needed to.",
	"Night Light": "The moth has her lamp. I have my dignity, mostly.",
	"Back Through the Market": "Through the market. Bought nothing. Touched nothing. Perfect shopping.",
	"The Long Way Round": "The view was lovely. It had no ladybugs in it.",
	"Rush Hour": "Everybody got home late. Except me. I was very, very patient.",
	"Wellbreaker's Doorstep": "Home. Door shut. Nobody saw a thing.",
	"Lights Out": "Not one dark corner. I'm a champion too, you know. Of lamps.",
	"The Moth Problem": "Two moths, jarred, glowing a bit. That counts as a lamp. I'm counting it.",
	"Bugs After Dark": "Found the cape. Don't tell Hornwall I was scared. Don't tell him I was SO scared.",
	"The Bone Altar": "The Tithe is given. The thimble is fine. I am fine.",
}

# Rule cards, shown after a room's intro the first time a thing appears. Plain words, no jokes.
const RULES := {
	"Lights Out": "WELLBREAKER'S NIGHT: Wellbreaker isn't scared of small things, only of the dark. Every square needs a lit lamp within 2 squares (the shaded squares are dark). A moth sitting beside a lamp smothers its light. Walk into a lamp to switch it.",
	"The Crumb": "Hornwall won't stand on any square next to a small thing, diagonals included. Those squares are hatched red. Arrows or WASD move.",
	"Out of Sight": "CRATES: push a crate onto a still small thing (crumb, button, pebble, thimble) to cover it. Covered things stop counting. Push the crate off and the thing is back.",
	"Ant Lane": "ANTS: after each of his moves, every ant takes one step and turns round when blocked. Space waits a turn. If a small thing ends up beside him he panics and backs off the way he came.",
	"Jam Jar": "LADYBUGS walk one step toward him every turn. JAM JARS catch anything pushed into them or walking into them. A full jar can't be touched again.",
	"Moth to Flame": "MOTHS fly to the nearest lit lamp, or to him if no lamp is lit. Walk into a lamp to switch it on or off. Stuck? Z undoes, R restarts, H shows the next real step.",
}

const ENDING := [
	["vorga", "Three hundred duels, and you walked round a crumb to get here."],
	["vorga", "The Gods of Death saw everything, Hornwall. We think it was the bravest thing you've done."],
	["hornwall", "...Please don't tell Wellbreaker."],
]

const HOMECOMING := [
	["wellbreaker", "Three hundred duels, the Bone Altar AND rush hour. You're the bravest Skulled One I know."],
	["hornwall", "I am. I'm going to sit in the dark for a week. Bravely."],
	["wellbreaker", "Oh! Before you do. There's a crumb on your shoulder."],
	["narrator", "That evening Hornwall looked for a house with no small things in it. There is no such house. He is still looking, bravely."],
]

const DAWN := [
	["wellbreaker", "Here. Your cape. It was in the dark. I went into the dark for it. Mostly."],
	["hornwall", "You walked the whole road at night? For me? With the CRUMBS?"],
	["wellbreaker", "The crumbs were fine. It was the dark. Every champion has a thing."],
	["narrator", "They agreed never to tell anyone. Mother Vorga knew anyway. She sews in the dark."],
]

const DARK := ["Too dark. Not going.", "There is no lamp there. There is no Wellbreaker there either.", "Dark corner. Absolutely not.", "I need a light. Lights are a champion's friend."]

const REFUSE := {
	"crumb": ["Is that... a crumb? I'm going round.", "Nope. Crumb.", "That crumb is looking at me."],
	"button": ["A button. Shiny. Tiny. No.", "Buttons know things.", "Not near the button."],
	"pebble": ["It's round. It could roll. At me.", "Nope. Pebble.", "Pebbles are just very patient boulders."],
	"thimble": ["Mother Vorga's thimble. Too small to be safe.", "What lives in a thimble? I'm not finding out."],
	"ant": ["It has six legs and a plan.", "Ant. Ant. ANT.", "I'll wait for the ant. Champions wait."],
	"ladybug": ["She's so small. Why is she so small.", "Stay. Over there. Lovely. Stay.", "Spots. She has spots."],
	"moth": ["Dusty wings. Dusty WINGS.", "She'll flutter. They always flutter.", "Not the moth. Anything but the moth."],
}

const IDLE := [
	"Thinking. Champions think. Mostly about crumbs.",
	"Take your time. I'm not scared. I'm pacing, in my head.",
	"Every small thing on this floor is watching me think.",
	"I could stand here forever. Which is brave, actually.",
	"The hint (H) is there if you want it. Not that I need it. You. Not that you need it.",
]

const UNTOUCHABLE := ["He will not touch a jar with something in it.", "Sealed. Fine. Fine. Leave it.", "There's a bug in there. That jar lives here now."]
const FROZEN := "Hornwall has frozen solid. Undo (Z) or start the room again (R)."
const PANIC := ["EEK! (tactical retreat)", "I meant to come back here.", "Advancing quickly backwards!"]
