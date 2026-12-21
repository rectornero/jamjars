# Our Place: the phone

Owner: the thread "Expand Our Place into relationship stages". Code: `scripts/phone/`, `scripts/features/pocket.gd` (logic and save), `scripts/features/calls.gd`, `scripts/features/voices.gd`.

## What Nero asked (9 Dec 2026)

- 00:13: "Make the smartphone messages: group and direct, together with the calls. License-check against Mystic Messenger."
- 00:14: "The game turns vertical when in phone mode. It should be deep, and have many reply options that create long conversations that look like the character is actually typing. Make them as immersive as possible."
- 00:15: GPT Images for the chat UI too. 00:16: they also send you pictures. Voice messages maybe later (not built).

## How it works

- Opening the phone switches the window content to 720x1280 portrait (a windowed game also turns its window upright). Closing turns it back before `finished`.
- Messages: the crew's group chat (Pier Post), short notes (the older DMs), and deep chats. A deep chat is a tree in `data/chats.json`: each node's `say` plays as messages, then you pick a reply, which leads to the next node. A string is a message, `"~"` is typing that stops and starts again with nothing sent, and `{p, c}` is a photo with a caption. A node with no `opts` ends the chat. `{you}` is the player's name.
- After an evening, the person you spent it with sends the next unplayed chat for the stage you are at (getting to know, dating, together; see `scripts/features/stages.gd`). That chat replaces her short note for that evening.
- Typing: dots in a bubble and "typing…" under her name, for as long as the message would take her (`TYPING` in `phone.gd`). Aria stops and restarts on long messages, Mara sends bursts, Clem types fast, Delia types steadily. After you send, your message shows "Seen", then she starts typing. Your reply types itself into the input bar. A received message chirps in her keyboard voice. A tap or Space hurries the typing; nothing is skipped.
- No real clock: messages are dated by evening, nothing expires, nothing is missed, nothing is bought, and every reply helps a little (closeness +1).
- Calls tab: past late calls as transcripts, and voicemails.
- Art: `assets/phone/ui/wallpaper.png`, `assets/phone/ui/avatar_<id>.png`, `assets/phone/photos/<id>_<key>.png`. Until the wallpaper and avatars exist they are drawn in code.
- Photos wait for their paintings (21 Dec): a `{p, c}` message plays only once `assets/phone/photos/<id>_<p>.png` is in the game (`pocket.gd` `_fill_say`). Write the lines around a photo so they read well without it; the photo appears by itself when the art desk delivers it. `tests/phone_delia_test.gd` checks that no node goes silent without its photo.
- How many: a person sends the next unplayed chat of her stage, in the order of `data/chats.json`, after each evening with her; when her stage's chats are used up she sends short notes again. Delia has four per stage at dating and together (21 Dec); the others have one per stage.

## Licence check: Mystic Messenger (Cheritz, 2016)

What Mystic Messenger is known for (fan wiki and reviews, not official documentation): chatrooms that open at real-world times and play as if live; missed chatrooms that can be bought back with Hourglasses (its currency); calls after chatrooms, and calls you place that cost Hourglasses; texts you can answer but not start; emails for inviting party guests; five routes over eleven days. Sources: [Chatroom Timings (fan wiki)](https://mystic-messenger.fandom.com/wiki/Chatroom_Timings), [a review](https://joelngwt.github.io/posts/game-reviews/mystic-messenger/2018-07-30-mystic-messenger.html), [Wikipedia](https://en.wikipedia.org/wiki/Mystic_Messenger). No Cheritz patent or trademark on these mechanics turned up in a quick search, which does not prove none exists.

| # | Ours | Mystic Messenger | Call |
|---|---|---|---|
| PH-001 | Chat bubbles, typing dots, read marks, reply choices | Same general phone-chat conventions | Generic interface conventions, used by every messaging app and many games. Our look is drawn by us: plum night, paper bubbles, our own fonts. Clear. |
| PH-002 | No real-time clock: chats arrive after in-game evenings and wait forever | Chatrooms open at real times and can be missed | Deliberately different (also studio rule: no time pressure). Clear. |
| PH-003 | No currency anywhere in the phone | Hourglasses buy missed chats and calls | Different. Clear. |
| PH-004 | Branching one-to-one deep chats with several replies | Group chatrooms with choices, and texts | Branching dialogue is a general game mechanic. Our scripts, characters and setting are our own. Clear. |
| PH-005 | Group chat of the crew | RFA group chatroom | Group chats are generic. Ours has no route-deciding choices, no timing. Clear. |
| PH-006 | Late calls ring at night, voicemail if you let it ring | Calls after chatrooms, calls you place for Hourglasses | Calls existed in Our Place before (calls.gd, v1.5). Different trigger, no cost. Clear. |
| PH-007 | Portrait phone mode inside a landscape game | The whole game is a phone app | Different. Clear. |
| PH-008 | Photos in messages (our art, GPT Images via the art desk) | Characters send selfies (their art) | A general feature; every picture is ours. Register each painted photo like other art desk files. Check when art lands. |
| PH-009 | Keyboard voices (Starchasers' own synth) | None of note | Ours. Clear. |

Never use: Mystic Messenger's names, characters, RFA, Hourglass, its chatroom layout with large round portraits beside each line, its UI art or its sound. Nothing here copies them.

## Mara's chats (21 Dec 2026, writing provisional)

Mara now has four deep chats at the dating stage and four at the together stage (`lovers` in the data), so the evenings after her first kiss and after your first night bring a chat each time before she goes back to short notes. They play in list order: dating `sitting_still`, `practice_hands` (an egg named Gerald the Fourth, practising gentle hands), `toast` (nine slices, Sir the toaster is innocent), `three_words` (Nadir wants three words about you); together `nadir_wrote_back`, `crab_story` (she fell asleep mid-story; the rules of us), `parcel` (Nadir sends you hand wraps in your size: "softer" underlined), `the_sign` (a motto for Gerald's Gym). The six new ones carry `"draft": "provisional ..."` in `data/chats.json` until Nero reads them. Test: `tests/mara_chats_test.gd`.

Photos waiting for paint (until then they show as a soft card in her colour): `mara_egg.png`, `mara_toast_row.png`, `mara_wraps.png`, `mara_gym_sign.png`. The briefs are the captions in `data/chats.json`.

## Not built yet

- Incoming late calls inside the vertical phone (they still ring full screen, in landscape).
- Paintings for the photos in the 21 Dec deep chats: Delia's six (briefs below; until then her new chats play without them),
  Clem's five (`clem_lost_sock`, `clem_empty_bar`, `clem_mirror_chalk`, `clem_pin_dish`, `clem_ship_bell`, captions in
  `data/chats.json`; until then a captioned card) and Mara's four (above; until then a soft card in her colour).
- Voice messages (Nero: "maybe in the future").

## Delia's chats, 21 Dec 2026 (provisional: Claude's writing, Nero has not read it)

Six new deep chats in her polite voice, after the ones from 9 Dec. Each has 12 to 16 nodes and 35 to 47 messages; 216 paths in all of hers. Every chat carries a `provisional` note in `data/chats.json` until Nero has read it.

| Stage | Key | Title | What happens | Photo waiting (`assets/phone/photos/delia_<key>.png`) |
|---|---|---|---|---|
| dating | gallery_piano | Not my piano | A flat G on the old blue piano in the Lighthouse Gallery; she asks you to be firm so she won't fix it on holiday. | `piano_ribbon`: the blue upright piano in a quiet gallery, a sun-hat ribbon tied in a small bow round one key. No people. |
| dating | page_fifteen | Page fifteen | The apprentices send a fifteenth page of the rest list: "Let someone else choose the evening." You choose. | `page_fifteen`: a handwritten page in four different hands on a bedside table, beside a folded paper bird. No legible words needed. |
| dating | four_bars | Four bars | She has written four bars of music about the stairs, the first music she has written since she was an apprentice. Bar four is still empty. | `four_bars`: four bars of pencil music on the back of a breakfast menu, the last bar empty. |
| together | good_morning_sea | Good morning to the sea | She slips out at dawn to greet the sea and leaves the little brass fork on your pillow. | `hat_on_sand`: first light on an empty beach, tide coming in, a straw hat on the sand with a shell on the brim. |
| together | chalk_scores | Nine out of ten | Clem scores the two of you on the galley board: nine, minus one for checking the kettle twice. | `scoreboard`: the galley chalkboard with a column headed COUPLES, one row, a big 9 and a small chalk kettle. |
| together | postcard_home | Thirty words | She writes a postcard to the hall and asks how to describe you in thirty words. | `postcard`: a resort postcard on a café table, written edge to edge in small neat handwriting, a gap left at the bottom. |

Photo style: the existing phone photos (`delia_two_loaves.png`): a phone snapshot, painted, warm light, no faces. Paint with GPT Images under the Switchboard lock, register each in `LICENSES.md` (next free OD row) and PH-008.

## Clem's deep chats (21 Dec 2026, provisional)

Claude's writing, not yet seen by Nero; each of these chats carries `"draft"` in `data/chats.json`. Clem now has five
chats at the dating stage and five once you are together, so evenings with her keep bringing a new chat for longer.
They arrive in this order, one per evening with her; when a stage's five are used up, she sends short notes again.

| Stage | Key | Title | What it's about |
|---|---|---|---|
| dating | `the_specials` | Read the first letters | (9 Dec) the specials board spells your name |
| dating | `lost_property` | Lost property | your green sock with anchors in the bar's lost-property box, held to three rules |
| dating | `pouring_lessons` | Lesson one | a rainy, empty terrace bar, two stools pulled together, pouring taught by text |
| dating | `laura_frowned` | Laura frowned | Laura saw you holding hands on the steps; one word in the ship's log: "finally" |
| dating | `same_thing_said_early` | Ordering for her | she always orders what the other person has; she finds out she likes the lemon thing |
| together | `off_the_record` | No jokes allowed | (9 Dec) what she looks like asleep |
| together | `read_the_mirror` | Read the mirror | a chalk note on your mirror before her early shift; first letters read STAY |
| together | `the_silver_pin` | The silver pin | what to do with the old job's pin: it becomes the hook for her bar sign, one day |
| together | `your_bell` | I know your bell | she knows the Contrary's bell and answers it: "yeah. i'm here" |
| together | `day_off` | A whole day | her first day off; beach, food someone else made, and you |

Voice: lowercase, fast, capitals for emphasis, scores out of ten; the plain true line comes after a pause (`"~"`).
Every path ends without looping and has at least three replies; `tests/clem_chats_test.gd` checks the order, every
path (290) and the stage hand-off.

