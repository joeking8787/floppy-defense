---
name: gemini-pictures
description: Use when a picture for the game has to be painted, repainted or edited in Gemini, one or a whole batch, or when the owner says "Gemini", "batch", "paint this" or "use my Chrome" in this repository. Read it before any other Gemini skill, also when Chrome seems to be missing.
---

# Gemini pictures for Floppy Tales

Claude paints by working the owner's own Chrome, where they are signed in to Gemini. That only works in a session that can reach their Chrome, so check that before anything else.

## 1. Can this session reach Chrome?

1. Search the tools for `claude-in-chrome`, then call `tabs_context_mcp` with `createIfEmpty: true`.
2. Go by what happened:

| What happened | What to do |
| --- | --- |
| It lists tabs | Chrome works. Go to step 2 |
| "Claude in Chrome requires permission" | The connection is fine. Ask the owner to approve the question on screen, for the whole session. A run without a window (`claude -p`) can't ask, so use a normal session |
| The tools are there, but no browser is connected | Ask the owner to open Chrome, with the Claude extension on and signed in to the same Claude account and organization. In a terminal, `/chrome` > Reconnect extension. Then try once more |
| There are no such tools, and this runs on the owner's computer | In a terminal: leave, and start again with `claude --chrome`, or double-click `tools/paint-with-gemini.cmd` on Windows. In the desktop app: turn on Claude in Chrome for the session |
| There are no such tools, and this runs in the cloud (`CLAUDE_CODE_REMOTE` is `true`) | This session can never reach it. Do the handover below |

### Handover from the cloud

Say in the first line that this is a cloud session and can't use their Chrome. Then give the owner these two ways, and a message to paste that holds the whole task:

- **On the laptop:** a new Code session in the Claude desktop app with the `floppy-defense` folder and **Runs on** set to **Local**, both before the first message. Or `tools/paint-with-gemini.cmd`.
- **From any device:** a new thread in the Floppy Defense project, while the laptop is awake with Chrome open.

Push the batch file and references to a branch if they took work to make, and name the branch in the message to paste. The new session can't see this one's files.

End there. A card that starts another session opens it in the cloud again, so don't offer one. The paid Gemini API needs the owner's yes first: they have said no to it before.

## 2. Make the batch

If the account skill `gemini-batch-image-to-github` is available, follow it for the batch file, the hand-over to the Gemini Agent and the checks. Without it: write one markdown file in which every request is numbered and complete on its own, attach it with its references at https://gemini.google.com/agent , and send one message asking it to work through the whole file.

What this game adds:

- **The look** is in `docs/painted-art.md`, and names, looks and heights in `docs/game-lore-sheet.md`. A plan in `docs/plans/` may already hold the prompts. Put the style into every request.
- **References:** attach the character's own picture from `art/`, laid on the flat background colour. Characters drift without one.
- **Attaching files:** in a session on the owner's computer, use the browser's `file_upload` tool with the file's path (10 MB at most for one upload). In a project thread, put the files unconverted in a Google Drive folder, then in Gemini + > Add from Drive.
- **Downloading:** open each picture full size and use ... > Download there, with a real mouse click. The menu in the chat saves the first picture of the reply every time. If no file arrives, reload the page.
- **Characters** get the poses in the next section, never only a standing picture.
- **Maps and exact layouts** come out wrong. Ask for the pieces and put them together with a script.

### Poses for characters

The owner asked for this on 2026-12-31, because side characters looked stiff: **everyone she doesn't play gets six poses**. This wins over an older plan or brief that asks for three.

| Who | Poses, which are also the ends of the file names |
| --- | --- |
| People at the Academy: students, families, professors, keepers, and a hero who stands there as a neighbour | `stand`, `blink`, `wave`, `talk`, `act-1`, `act-2` |
| Lumari, for each tier, and magical friends | The three they have (listed in `tools/make_battle_art.py`), and `gather` (drawing in, before the magic), `sway` (leaning to one side), `happy` |
| Dinosaurs and Dragons | Two sheets of nine. The first is `WALKER` or `FLYER` in that script. The second is the **action sheet**, below |
| Heroes she plays | Puppet pieces and a spell sheet: `docs/painted-art.md`, "Puppets" and "Spells". A puppet needs no new picture for a new movement; ask for spare heads and hands instead |

- **`act-1` and `act-2`** are the two ends of one small movement the game can loop, such as lifting a seedling pot and holding it to the light. Take it from what the brief or lore sheet says they do or carry. If neither says, use a plain gesture, such as hands together and hands open. The Cakeys have theirs already: `lift` and `tap`.
- **Make the poses really differ.** Apart from `blink`, which is `stand` with the eyes closed, each needs its own arms, tilt of the head and lean of the body, clear enough to tell apart as a black shape. Say in the request what each arm, the head and the weight do. "Talking" alone comes back as standing.
- **What must not change:** size, clothes, colours, what they carry, the way they face, and where the feet stand. The game swaps the pictures on the spot, so a moved foot looks like a jump. A tail or ears may swing.
- **All six on one sheet,** three across and two down, so they match. Only one character on a sheet.
- **Someone who has three poses already** gets a new sheet of all six, with their `stand` picture attached: three new ones painted apart won't match the old. Show the owner old and new side by side before replacing any.
- **Nobody walks in these six.** If a brief has someone walk, add the nine walking poses in `docs/painted-art.md`, "Characters".

The request for a person, to fill in. Make the same kind for a Lumari or friend, with its own six:

```text
Paint one character sheet: the same cartoon character six times, in two rows of three, all the same size, whole, with wide space between them. The feet stand in the same place under the body in all six. [Who they are, clothes, what they carry.] Facing the viewer.
Top row: (1) standing relaxed, weight on one leg, arms loose. (2) Exactly the same as 1, with the eyes closed. (3) Waving: one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile.
Bottom row: (4) Talking: mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward. (5) [act-1: what each arm, the head and the body do]. (6) [act-2: the other end of the same movement, clearly different from 5].
Keep the face, clothes, colours, height and what they carry the same in all six. Change only the pose. Each pose must be easy to tell apart from its outline alone, except 1 and 2.
Paint in the style of the attached [reference]: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no movement lines, no sparkles, no words or numbers, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF), or green (#00FF00) for a pink, red or purple character. Square, PNG.
```

**The action sheet for a dinosaur or Dragon.** The owner asked for more attacks and defences on 2026-12-31, so battles look livelier. It has nine poses, three by three, facing left like the first sheet:

| Row | Names | What it shows |
| --- | --- | --- |
| 1 | `attack-1`, `attack-2`, `attack-3` | Winding up, on the way, and the furthest reach. `attack-3` is the moment it lands |
| 2 | `attack-4`, `guard-1`, `guard-2` | Getting its balance back; starting to cover up; fully covered |
| 3 | `guard-3`, `rocked-1`, `rocked-2` | Peeking out; rocked back by magic; shaking it off |

- Each kind has its own attack and its own way to guard, so she can tell them apart. The filled-in requests for all six kinds are in `docs/plans/2026-12-31-mini-dragons.md`, "Requests for Gemini". A new kind gets one like them.
- Attach its `stand` and `bump` pictures from `art/battle/<kind>/`. The sheet has no plain standing pose, so before cutting, compare the size of its head with `stand` and scale the whole sheet once to match, never one pose.
- Gentle: a push, a stomp or a puff, never a bite or claws in someone. `rocked` is surprised or dizzy, not hurt. No fire, dust, stars or impact marks in the picture: the game draws those.

**Check before cutting out:** six figures, or nine for a dinosaur; standing height within about 3% of each other, leaving out raised arms (for a dinosaur that crouches or curls up, compare the heads); feet on one line within each row; the same clothes and things in every one; and all but 1 and 2 plainly different. Ask once more for a sheet that fails, naming the pose and what is wrong. Lay the cut-outs on each other by the feet and flick through them: nobody may jump, grow or change clothes.

**What the game plays today:** `Person` and the packing script use `stand`, `blink` and `wave`, Lumari and friends their first three, and dinosaurs their first sheet. The new poses wait in `art/` and do no harm there. Showing them is a coding job of its own, so don't add it to a painting session, and don't say that they move in the game before it is done.

## 3. Put them in the game

New work goes on a branch: the cut-out in `art/`, packed as `docs/painted-art.md` says. Show the owner the first picture of a new style beside the current one before making the rest. This repository is public, so keep the owner's name, account and folder paths out of it.
