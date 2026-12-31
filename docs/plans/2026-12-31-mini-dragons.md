# Mini Dragons, and more kinds of dinosaur

Status: draft from the owner's message of 2026-12-31, with defaults marked. Roadmap step: **F8**, after F5c (three heroes on Clover Path), because its numbers are tuned with three heroes. Size: one pull request, after its art is painted. Save shape unchanged.

## Why

The owner tried Sydney on Clover Path and the challenge wasn't right: battles need more kinds of trouble, not just more of the same. Mini Dragons are the first new kind: an elite that breathes dimming fire from far away, so the heroes have to move, freeze it, hold it, or mend each other.

## Spine

1. **Pillar:** the heroes' jobs matter. Gregory holds or freezes the Mini Dragon, Floppy pushes it back, Sydney mends whoever it reached.
2. **Loop step:** defend, then collect: an elite drops more Stardust on Clover Path and more Bricks on a Foray.
3. **Takes from:** F5b's aimed spells and mending, F5c's three heroes on Clover Path.
4. **Gives to:** Forays (tiers II and III) and Clover Path a harder, fairer fight.
5. **Story:** chapter 1. The Dragon that cracked the Academy left young ones behind in the rifts, too young to fly (a default; the owner may change it).
6. **Where she finds it:** Clover Path from wave 3; Stirring Rift and Heavy Breach Forays. Not in Badger Hollow, which stays the gentle story rescue.
7. **Decisions:** 8 (fire dims and tires, it never burns; it crumbles into dust), 10 (Dragons are the big enemies), 14 (she names the new kind the first time she beats one on Clover Path, as with every kind). None change.

## Today's dinosaurs

| Kind | Job | Where |
| --- | --- | --- |
| Pip-Raptor | Many and quick | Clover Path and every Foray tier |
| Stomposaur | Tough, bumps hard | Clover Path, Stirring Rift, Heavy Breach |
| Shellback | Shell halves stars and frost | Heavy Breach |
| Thornback | Very tough, tires holders | In the data, in no wave yet |
| Ember (the Dragon) | Boss, flies, fire puts towers to sleep | In the data, in no wave yet |

Clover Path's waves are only Pip-Raptors and Stomposaurs today. Nothing hits from far away, and nothing makes the heroes spread out.

## The Mini Dragon (defaults)

- **Look:** a small Red Dragon, walking on four legs, wings too small to fly, the same violet Blight cracks and frown. A gold ring under it marks an elite. Art to paint first: a dinosaur sheet in the same poses as the others (`DinosaurView`), its fire puff, and the elite ring, with the skill `gemini-pictures`.
- **Its fire:** every 6 s it picks the closest hero within 4 tiles (Expeditions 4.5), or, on Clover Path, the closest awake tower if no hero is in reach. A warning circle 1.0 tiles wide shows there for 1.2 s, then the fire lands: a hero still inside loses 30 puff; a tower sleeps `fire_sleep_sec` (4). It doesn't breathe while held, dazed or stopped.
- **Clover Path:** Blight 600, 0.7 tiles/s, drops 40 Stardust, dims 5 lights, tires holders 20/s. Waves: 1 in wave 3, 2 in wave 4, 3 in wave 5.
- **Expeditions:** Blight 500, chases at 1.3, bumps for 15 (warning 1.3 s, circle 1.2). Stirring Rift: 1 in its last wave. Heavy Breach: 1 in waves 2 and 4. An elite brings 3 more Bricks home.
- **Counters she can find by playing:** walk out of the circle; Gregory's Frost Stomp or his grip stops the fire; Floppy's Word pushes it back; Sydney's Prism Light and Mariposa give the puff back.

## What is touched

`data/enemies/mini_dragon.tres` (new) and `scripts/resources/enemy_data.gd` (`is_elite`, `fire_reach`, `fire_warn_sec`, `fire_puff`, `elite_bricks`), `scripts/grove/battle.gd` (`_breathe_fire` 447, at heroes too), `scripts/expedition/expedition.gd` (a ranged warning like the bump's), the dinosaur views in `scripts/grove_world.gd` and `scripts/expedition_world.gd`, `data/maps/clover_path.tres`, `data/forays/foray_balance.tres`, `tools/make_painted_art.py`, tests. Saving: unchanged, since `defeated` counts by id.

## Done means

- [ ] Mini Dragons come where listed above, with a gold ring, and she is asked to name the kind the first time she beats one on Clover Path.
- [ ] The warning circle always shows before the fire; stepping out of it avoids it; holding, dazing or stopping it stops the fire.
- [ ] Fire takes puff from heroes and puts towers to sleep, never more than that; it crumbles into dust like every dinosaur.
- [ ] Pretend players stay in the F5c targets on Clover Path, and the F5b targets in every Foray tier; careful slow players still shut every portal 9 times in 10.
- [ ] Offline. Project check and tests pass, with tests for the warning, the reach, holding stops fire, and where they appear.

## More kinds later (ideas for the owner to pick, not built)

Each one asks a different hero to shine. Names and looks wait for the owner.

1. **A flyer** that only Sydney, Star Lumari and the Word can reach: Sydney's long reach matters.
2. **A sprinter** that dashes past whoever stands still: moving Floppy and Gregory matters.
3. **A drummer** that makes the dinosaurs round it faster until it is beaten first: aiming matters.
