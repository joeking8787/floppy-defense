# Glow Weather and shimmering Lumari

A surprise in the middle of a wave, and something new to collect.

## What she can do

1. Partway through some waves the sky changes for 20 seconds and 4 wishing stars fall beside the tower stones. A shadow shows where each will land.
2. Run Floppy to a star before it fades. Its light jumps to the Lumari on the nearest stone that it would make stronger, and that Lumari keeps the shimmer for good. If nobody there can use it, it bursts into 50 Stardust.
3. Hatch an egg that popped during weather: 1 in 4 shimmers.
4. Fill 12 shimmer frames in the collection book.

Wave 1 and Dragon waves never have weather, and wave 2 always has Starfall. Later waves have it half the time.

## Choices made while building

- Stars land on grass, and never where Floppy can already reach. Standing still catches nothing.
- Any open stone counts for where a star lands. With only guarded stones there wasn't always room for four.
- When a spare joins another Lumari, the better of the two shimmers stays.
- A light frost never undoes Grizzla's stronger one.
- Sydney's line comes back until the first star is caught.
- An egg keeps its shimmer secret until it hatches.

## The Dragon

`tests/balance.tscn` plays 60 sessions with each pretend player. Shimmers made the Dragon much easier, so her Blight went from 4,000 to 4,300. More than that was hard on someone who misses every star.

| Player | First Dragon beaten on try 1, before | Now | On try 1 or 2, before | Now |
| --- | --- | --- | --- | --- |
| Good, catches nearly every star | 42% | 88% | 59% | 91% |
| Clumsy, catches 3 in 4 | 40% | 77% | 55% | 82% |
| Good, but misses every star | 42% | 25% | 59% | 47% |

Everyone beat her in the end. The numbers to turn are `base_blight` in `ember.tres`, and `shimmer_power` in each weather file.
