# Current slice: why each friend asks

Status: agreed by the owner on 2026-12-28, built
Roadmap step: R1b. Size: one coding session. The next slice is R1c, the West Bridge.

## Goal
Every card on the Order Board says in one line why that friend needs the thing, so an order is helping somebody and not a shopping list. Once the Badgers are home, they ask for things too.

## Fits the game
- **Pillar and loop:** "These are my friends". Orders take from growing, making, Forays and rescues, and give Bricks and stars for building.
- **Locked decisions:** 7, no deadlines. 8, gentle. 14, she names the family. 17, saves survive.

## Files
1. `project/scripts/resources/item_data.gd` and `project/data/items/` (seven files), edit: each thing gets its lines, one for each friend.
2. `project/scripts/academy/academy.gd`, edit: `FRIENDS` (22), `has_rescued` (96), `_new_order` (351), `_is_wanted` (379), `_order` (383), `from_save` (541).
3. `project/scripts/autoload/game_state.gd`, edit: where `has_rescued` is set (129, 375), and `family_name` (179).
4. `project/scripts/ui/orders_panel.gd`, edit: `FACES` (12) and `_add_card` (68).
5. `project/scripts/academy_world.gd`, edit: the thank-you in `_on_order_sent` (651).
6. `project/tests/tests.gd`, edit: beside `test_orders_ask_for_what_she_can_get` (1958) and `test_a_version_10_save_opens_with_everything_where_it_was` (2934). Line 647 checks that every friend has a face.

## What to know
- **Every word is written:** `docs/plans/2026-12-28-quest-book.md`, only the part "R1b: why each friend asks". 49 lines: seven friends by seven things, 93 letters at most. Copy them exactly. Student (fox) is `fox`, Student (mouse) is `mouse`, and the Badgers are a new friend, `badgers`.
- **"The first" of two things** is the picture on the left. A saved game sorts its keys, so today two things can change places after closing the game, and the line would change with them. Put the needs in one fixed order in `_order`, such as the order of `Catalog.items()`, so that both stay the same.
- **The Badgers:** `rescued` holds `badgers`. `has_rescued` is true for any family, and more families come later, so give the Academy the list of who is home instead. It has to be set before `from_save`, as today, or a waiting Badger order is thrown away. A Badger order in a game without them home is replaced.
- **Their card** has the picture of `badger_mum` and "The Bramble family", with the name she gave (`family_name`, "Badger" if she gave none). The thank-you uses it too: "Thank you from the Bramble family!" "Badger mum" in the Quest Book's bubbles stays as it is.
- **What they ask for** already follows the rule in `_is_wanted`: Stomp Stones and Thorn Timber once a family is home, a Glow Gear once `library` is mended. Keep it.
- **Room on the panel:** 704 high. The title and three cards leave about 189 for each card, and today's cards nearly fill that. Beside the buttons the words have about 250 of width and need four lines at size 20. Across the whole card (about 520) the longest needs two lines at size 22, 54 high. That fits if Send and swap stand side by side, each at least 64 by 64. It is a suggestion. Words under size 20 are too small for her.
- **The name column** is 136 wide, so a long family name needs two lines or smaller letters.

## Out of scope
R1c: the West Bridge as task 6. No new things to ask for, no change to what orders pay or how often they ask, no longer thank-yous, no new paintings. Other families get their lines when they come home.

## Saving
Shape unchanged: `save_version` stays 11. No line is saved, because it follows from who asks and for what. `from` may now be `badgers`.

## Done means
- [ ] Every Order Board card shows one line saying why that friend needs the thing, copied exactly from the plan.
- [ ] A card asking for two things shows the line of the first, the picture on the left. Both stay the same after closing and opening the game.
- [ ] Once rescued, the Badgers place orders too, with Badger mum's picture and the family's name, also in the thank-you. Never before. Their waiting orders survive closing the game.
- [ ] Stomp Stones and Thorn Timber are only asked for once a family is home, and Glow Gear once the Workshop and Library is mended.
- [ ] Every line fits its card without being cut off, at size 20 or larger, with three cards on the panel and the longest family name. Send and swap stay at least 64 by 64.
- [ ] The save shape is unchanged. Orders in an older save get their lines too, and it works offline.
- [ ] Project check and tests pass, with new tests for every friend and thing, the Badgers before and after rescue, two things after a reload, and an older save.
