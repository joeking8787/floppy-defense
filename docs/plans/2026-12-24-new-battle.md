# The new battle (step 1 of the new game loop)

One battle map from start to finish, in the style of the approved game loop: https://claude.ai/artifact/BLLaHp1m5CKEoYhPidJonp

## What she can do

1. Start Clover Path with a purse of Stardust. Nothing comes until she is ready.
2. Tap a tower stone and choose a kind. A portal-egg opens and a Lumari steps out with a lucky glow, Common to Legendary, worth up to 15% power.
3. Tap the bubble at the portal to call the wave. It shows who is next. From wave 2 its ring drains for 15 seconds, and calling before it is empty pays up to 30 Stardust.
4. Send Floppy onto the path, where she holds one dinosaur until her puff runs out.
5. Grow a tower to tier 2 and 3, or send it home for 70% of what it cost, at any moment.
6. Win up to three stars for the lights left in the Lantern, and Bricks for the Academy. If the Lantern goes out, try the same wave again, with at least 10 lights and 60 more Stardust each time. A win after that is worth one star.

A star she didn't have on this map pays 10 Bricks, and winning again pays 5.

## What is touched

- **Data:** `BattleMapData` (`data/maps/`, positions in units of the 1180 x 820 screen, waves as short lines of text). `FamiliarData` becomes a kind of tower with a price for each tier. `EnemyData` gains `hard_shell` and `tires`.
- **Rules:** `Battle` owns the Stardust, towers, glows and waves of one battle. `Tower` is new, and `Grip` is what lets Floppy or a Frost Lumari hold dinosaurs. `Nook`, eggs, levels, resting and cheering are gone.
- **Screen:** `grove_world` draws whatever map it is given. `StoneMenu`, `WaveBubble`, `ResultPopup`, `TowerView` are new. The camp, nests, basket and hatching card are gone.
- **Save version 6:** `friends`, `map_stars`, `battle` (how things stood when the wave began) and `moved_bricks`. The migration is in `scripts/autoload/older_saves.gd`, with the prices of the old game.

## Older saves

Every Lumari becomes a friend in the Book with its name, glow and shimmer, and waiting eggs hatch there. Opened kinds and learned skills stay. Stardust she held, and what she spent on levels and stones, becomes Bricks: 1 for every 50, up to 100. A card tells her once.

## Not in this step

- The Dragon, Shellbacks and Thornbacks arrive with maps 2 and 3 in step 2, with the map screen, hero XP and Mushy's and the Cakeys' help. Their rules are already here and tested.
- A new player only has Star Lumari until step 3 sells the others for Bricks. A new player can't learn Floppy's skills until step 2.

## How hard it is

From `balance.tscn` on 2026-12-25, 20 battles each, every glow Common, with only Star Lumari. The targets each player has to meet are at the top of `project/tests/balance.gd`.

| Pretend player | Won | Stars | Lights left | Minutes |
| --- | --- | --- | --- | --- |
| Builds, grows and moves Floppy well | 100% | 3 | 20 | 6.1 |
| Slow, taps beside things, only 4 towers | 100% | 3 in 35%, 2 in 55%, 1 in 10% | 15 | 6.4 |
| Never moves Floppy or grows anything, 3 towers | 0% | | | stuck on wave 3 |
