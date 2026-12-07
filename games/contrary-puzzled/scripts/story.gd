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
const INTROS := [
	[["wellbreaker", "Off to the Altar, champion? Mind the lane, somebody dropped breakfast."], ["hornwall", "...A crumb. Of course. I'll go round. For the exercise."]],
	[["hornwall", "It's in the gap. The only gap."], ["hornwall", "If I can't see it, it isn't there. That's science."]],
	[["grimgor", "My ants. Well, not mine. They just won't leave. Like everything I own."], ["hornwall", "They walk in lines. Lines I can read. Lines I can wait for."]],
	[["vex", "A ladybug! She likes you, Hornwall. She's coming to say hello."], ["hornwall", "Why is there a jar. Why is there a perfect, beautiful jar."]],
	[["hornwall", "Moths go to the light. Everybody knows that. Please let everybody be right."]],
	[["grimgor", "Ant traffic at this hour. Hoard your patience, I always do."]],
	[["hornwall", "The lamp is on. The moth is home. If I turn it off, she comes looking for the next brightest thing."], ["hornwall", "My armour is very shiny."]],
	[["vex", "Ladybugs come in pairs this time of year. Like vows. Best of seven."]],
	[["grimgor", "The Picnic Field. Crumbs, buttons, ants. Everything that ever made a grown Skulled One run."], ["hornwall", "I am not running. I am advancing quickly backwards."]],
	[["vorga", "Bring the Tithe, child. Mind the thimble on my step. I keep my needle in it."], ["hornwall", "The Gods of Death sew."]],
]

const OUTROS := [
	"Around. Like a champion.",
	"Out of sight. Out of mind. Out of the lane.",
	"Patience is a kind of headbutt.",
	"She's in the jar. She looks happy. I'm happy.",
	"Bright lamp. Happy moth. Dry armpits.",
	"Every ant got where it was going. So did I.",
	"Shine on, moth. Over there.",
	"Two jars. Two ladybugs. Zero hugs.",
	"I advanced quickly backwards through the entire picnic.",
	"The Tithe is given. The thimble is fine. I am fine.",
]

const ENDING := [
	["vorga", "Three hundred duels, and you walked round a crumb to get here."],
	["vorga", "The Gods of Death saw everything, Hornwall. We think it was the bravest thing you've done."],
	["hornwall", "...Please don't tell Wellbreaker."],
]

const REFUSE := {
	"crumb": ["Is that... a crumb? I'm going round.", "Nope. Crumb.", "That crumb is looking at me."],
	"button": ["A button. Shiny. Tiny. No.", "Buttons know things.", "Not near the button."],
	"pebble": ["It's round. It could roll. At me.", "Nope. Pebble.", "Pebbles are just very patient boulders."],
	"thimble": ["Mother Vorga's thimble. Too small to be safe.", "What lives in a thimble? I'm not finding out."],
	"ant": ["It has six legs and a plan.", "Ant. Ant. ANT.", "I'll wait for the ant. Champions wait."],
	"ladybug": ["She's so small. Why is she so small.", "Stay. Over there. Lovely. Stay.", "Spots. She has spots."],
	"moth": ["Dusty wings. Dusty WINGS.", "She'll flutter. They always flutter.", "Not the moth. Anything but the moth."],
}

const UNTOUCHABLE := ["He will not touch a jar with something in it.", "Sealed. Fine. Fine. Leave it.", "There's a bug in there. That jar lives here now."]
const FROZEN := "Hornwall has frozen solid. Undo (Z) or start the room again (R)."
const PANIC := ["EEK! (tactical retreat)", "I meant to come back here.", "Advancing quickly backwards!"]
