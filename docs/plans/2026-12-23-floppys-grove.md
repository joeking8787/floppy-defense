# Floppy's Grove

The slice that replaces the lane game. The owner's daughter found the lanes boring: nothing to do, own or look forward to.

## What she can do

1. Tap where Floppy should run. Twinkle pops stars at the nearest dinosaur, and Floppy scoops up Stardust as she passes.
2. Hatch eggs. Each is a Lumari of some rarity, which she names and puts on a tower stone, or rests in a nest to earn.
3. Between waves, level Lumari up, unlock new kinds and stones, and learn Floppy's skills at Sydney's camp.
4. Keep the Glow Lantern lit until the timer ends. If it goes out it's game over for that wave: she keeps everything and tries again.
5. Beat the Dragon on wave 5. After that the waves go on, tougher each round.

## Where the numbers differ from the design

A script played whole sessions with a clumsy, a good and an idle player to set these.

- The Dragon flies at 0.22 tiles a second, not 0.4: at 0.4 almost nobody could beat her.
- Pip-Raptors come in packs of 4. Later waves add Blight and pace, so waves 2 to 4 stay lively.
- Lumari reach 1.5 tiles, and the Unicorn the whole path.
- A newly unlocked kind always comes out of the next egg.
- Names are typed on letters in the game, because the iPad keyboard would push the page around.

In those runs waves 1 to 4 always lasted. A clumsy player beat the Dragon on the second try, a good one on the first or second, and one who never moved Floppy needed many.

## To watch when she plays

- Time away earns a lot next to a wave: four resting Lumari make about 10,000 in two hours, and a wave drops about 500. If the camp sells out too soon, lower `offline_rate_mult` or `offline_cap_sec` in `balance.tres`.
