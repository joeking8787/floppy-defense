# Slice brief: Olivia's Quest Book, the first five tasks

Status: agreed by the owner on 2026-12-28
Roadmap step: R1a. Size: one coding session. It waits here because `docs/CURRENT_SLICE.md` holds T1, which isn't built yet.

## Goal
At Academy Hall she opens Olivia's Quest Book: one page with five picture tasks. Before and after each task her friends tell her, in short speech bubbles, why it matters while Dragons threaten Verdantis. She always knows what to do next.

## Fits the game
- **Pillar and loop:** "I can always see the next step". The page mixes orders, building, a Foray and a rescue.
- **Locked decisions:** 5, it lives at the Hall. 7, no deadlines. 8, gentle. 9, a finished task stays finished.

## Files
1. `project/scripts/resources/quest_data.gd` and `project/data/quests/` (five files), new: number, title, picture, book words, what finishes it, place, lines before and after. `catalog.gd`, edit: load them like `expeditions()`.
2. `project/scripts/ui/quest_panel.gd`, new: a `SidePanel`, see `talk_panel.gd` and `side_panel.gd`.
3. `project/scripts/academy_world.gd`, edit: `_open_hall` (540), `_advice` (550), `_greet` (754), `_tell_news` (770), `_teach` (873).
4. `project/scripts/autoload/game_state.gd`, edit: `asked` (48), `start_foray` (`portal_shut`), and which tasks are done.
5. `project/data/buildings/hall.tres`, edit: its bubble becomes `ui/bubble-book.webp`.
6. `project/tests/tests.gd`, edit: beside the Academy tests (from 1618).

## What to know
- **Every word is written:** `docs/plans/2026-12-28-quest-book.md`, only the parts "Rules for the words" and "R1a". Copy them exactly into the data.
- **The tasks:** 1. `sent` is 1 or more. 2. `dorm_1` is built. 3. A Blight Portal was shut. 4. `badgers` are in `rescued`. 5. `library` is built. She may do them in any order. The current one is the first that isn't done.
- **Pictures, all painted:** `ui/item-parcel`, `academy/dorm` (second frame), `small/blight-portal`, `small/badger-mum`, `academy/library` (second frame). `ui/icon-tick` for done.
- **Speech bubbles** are a `ChoicePopup` for each line: the speaker's name, picture, words and "Next". The last button of a new task says "Let's go!". Faces are in `OrdersPanel.FACES`; Floppy, the Cakeys and the badgers have to be added. `add_text` doesn't wrap, so these words need autowrap.
- **When they are told:** from `_tell_news`, after its other news, and only while no panel is open. First what comes after each newly finished task, then what comes before the current one. A task finished before its start was told only tells its end.
- **Told once:** `asked` gets `quest:<id>` and `quest:<id>:done`, and `portal_shut` the moment a portal shuts. An older game with no `quest:` in `asked` marks everything already done as told, silently, so she isn't met by ten bubbles.
- **The panel** has 704 pixels of height: the title, five rows of 72 (picture, title, tick), then the chosen task's book words, one line of help and one button. Olivia's picture doesn't fit. Tapping a row chooses it. An open task has "Show me", a finished one "Read again".
- **The line of help** says what is still missing, like `_advice` today: Bricks for the dorm, stars and then Bricks for the Library. The Academy level stays on the panel.
- **"Show me"** closes the panel and points `_teach`'s arrow at the place, until she gets there. When Bricks or stars are missing, that is the Order Board. The first-steps arrows stay as they are.
- **All five done:** the closing words, and `_advice` for what to rebuild next.

## Out of scope
R1b: a reason on every order card, and the Badgers asking for things. R1c: the West Bridge as task 6. F7: Clover Path as the page's finale. No presents for a finished task, and no new paintings.

## Saving
Shape unchanged: `save_version` stays 11, because `asked` already keeps what was told.

## Done means
- [ ] A new game opens with the prologue and Mushy's first task, and she can play all five tasks to the end by touch, also offline.
- [ ] The book at the Hall shows five pictures with ticks. "Show me" leads to the right place for each open task.
- [ ] Every task tells why it is needed before it starts and what it changed afterwards, once each. "Read again" repeats both.
- [ ] Tasks done in any order count, and nothing can leave her stuck.
- [ ] An older save with the dorm, the Badgers and the Library opens with those ticked, without telling their stories again.
- [ ] Closing the game between two bubbles never loses a task. At worst that story starts again.
- [ ] Every line fits its popup without being cut off, and every button is at least 64 high.
- [ ] Project check and tests pass, with new tests for each task, any order, and the older save.
