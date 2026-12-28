# Seal-Light Forays, split into steps

[The Forays plan](2026-12-27-seal-light-forays.md) says what the finished thing is. This page cuts it into slices for one coding session each, in the order they depend on each other. Where the two differ, this page wins. Each step still gets its own brief, and the owner agrees its finish line before any code.

## What main has today (checked 2026-12-27)

- **Save version 11.** Moving buildings is finished (G3a and G3b).
- **The squad already works:** `Expedition` has heroes who fight by themselves, dinosaurs with warning circles, crates and Dino Pebbles. A Foray is a second kind of mission on that engine, not a new engine.
- **What she has done is already saved:** `rescued` holds the families who are home, and `map_stars` holds the maps she has won. The two new lists in the plan aren't needed.
- **Painted and ready:** the Blight Portal open and shut, both Cakeys, Sydney walking, her spell, Mariposa, and the map markers. The Ward Pylon is in PR 43.
- **Missing:** Olivia's Quest Book (R1), and Sydney's puppet: its side view is painted but not in the repository yet, and its front and back aren't painted.

## The steps

| Step | She can | Needs | Save |
| --- | --- | --- | --- |
| **F1. Ward Pylon rules** | Nothing new yet. The rules are written and played by pretend players, as G3a was | Nothing | Unchanged |
| **F2. The first Foray** | Go to one small clearing, close two Blight Portals and bring home what she found | F1, PR 43 | Unchanged |
| **F3. A new Foray every time** | Choose Tier I, II or III, and find a different clearing each visit | F2 | Unchanged |
| **F4. The three cards** | Pick a Foray, a rescue or the chapter's battle from pictures. The Badgers are home for good | F3 | Unchanged |
| **F5. Sydney joins** | Bring Sydney and Mariposa once the Workshop and Library is mended | F2 | One version up |
| **F6. Pylons in a rescue** | Close a portal on the way to the hedgehogs | F2; part of R2 | Unchanged |
| **F7. The chapter finale** | Earn Clover Path by finishing the chapter, and win it once | F3, F4, R1 | R1's chapter pages |

**Why this order:** Forays have to pay for the town before the replays that pay today are closed. So F3 comes before F4, and F7 comes last.

### F1. Ward Pylon rules
- A portal is a new kind of place on a mission's map, and `ward_pylon.gd` holds its rules: placing it in the ring, the build time, the builders' power bar, the waves and the retreat.
- Dinosaurs can only choose heroes today. They learn to walk to the builders too, and still turn to a hero who stands in the way.
- If every hero is dizzy, the dinosaurs reach the builders and the bar runs out. So there is one way to lose, not two.
- **Done when:** a portal closes when the build is finished; an empty bar ends the mission and keeps everything found; pretend players on Gentle, careful and slow, close both portals at least 9 times out of 10; Badger Hollow plays exactly as before.

### F2. The first Foray
- One hand-made clearing with two portals and Pip-Raptors, reached by a new button at the Portal Circle.
- On screen: the placement ring, one big button to place the pylon, the build ring, the Cakeys' bar and Go Home. The portal swirls and chimes 1.5 seconds before anyone steps out.
- Everything is paid the moment she picks it up. Closing the game in a Foray brings her back to the Academy with all of it, so nothing new is saved.
- **Done when:** a Foray plays from the Academy and back, by touch and offline; going home early or retreating keeps every find; the Cakeys are never shown hurt.

### F3. A new Foray every time
- `ForayGenerator` picks the portals, dinosaurs and crates from a seed, with all its numbers in `foray_balance.tres`. A few hand-made clearings are shuffled, rather than inventing the ground.
- **When tiers open (a suggestion):** Tier II when the Badgers are home, Tier III when Clover Path is defended. Both are already in the save.
- **First numbers,** to be tuned by pretend players. Playing Badger Hollow again pays 10 Bricks, 2 Stomp Stones and 2 Thorn Timbers today:

| Tier | Bricks | Materials |
| --- | --- | --- |
| I | 10 | Dino Pebbles |
| II | 12 | and 2 Stomp Stones |
| III | 15 | and 2 Thorn Timbers |

- **Done when:** the same seed gives the same Foray; 200 seeds for each tier can all be walked and won; no portal opens beside the start; no dinosaur appears before its tier.
- **Thorn Timber:** until Tier III opens, it would come only from Badger Hollow. F4 closes that, so Tier II also gets one crate of timber from F4 on.

### F4. The three cards
- The picker replaces the Portal Circle's text buttons. The rescue card says **Home Safe!** once the family is in `rescued`. A rescue she is in the middle of can still be finished.
- The third card opens Clover Path as it is today. Its lock waits for F7.
- **Done when:** an older save with the Badgers home shows Home Safe!; a new game can still rescue them; orders never ask for something she has no way to get.

### F5. Sydney joins
- `sydney.tres` uses the numbers heroes already have: low `puff`, long `reach`, high `power`. Mariposa's ray gets numbers of its own.
- The picker shows who comes along, and the game remembers it. That is the one new thing to save.
- **Art first:** her puppet from the front and back, and a portrait. Until then her nine walking pictures can stand in.
- **Done when:** she is locked until her building is mended and then stays open; she helps from further away than any dinosaur can bump; Badger Hollow and Forays stay in their targets with and without her.

### F6. Pylons in a rescue
- This is the new idea the second Expedition was waiting for, so it is built with the hedgehog rescue in R2, not added to Badger Hollow. A player whose Badgers are home would never see it there.

### F7. The chapter finale
- Clover Path opens when the chapter's page in the Quest Book is finished, and shows **Defended!** after one win, also for older saves with a star there. A new game's first battle is then a Foray.
- The owner chose this on 2026-12-27, knowing that no tower battle is left until map 2. Building map 2 soon after would give Prism Lumari and the Academy's battle perks a use again.
- **Done when:** a new game can go from the first Foray to the finale without getting stuck; an older save loses no star, Lumari or building; a battle in progress can still be finished.

## Where it fits in the roadmap

**The order since 2026-12-28:** F1 and F2 are built. The owner put the Quest Book (R1) and Floppy's room (C1) next. Then F3, F4, G4, G5, F7. F5 fits anywhere after F2, once Sydney's art is ready, and F6 comes with R2. F3 and F4 come before G5 because it lets her build with materials, and Forays are where they will come from.

## For the owner to decide, each before its step

| Step | Question | If nothing is said |
| --- | --- | --- |
| F3 | When do Tiers II and III open? | As suggested above |
| F5 | How many go along? | All three heroes, with a tap to leave Sydney at home |
| F7 | A win is once only. May she try again for three stars before she accepts it? | Yes: the finale counts when she says she is happy with it |
| F7 | Where does Ember appear, now that Clover Path is the finale? | Not in chapter 1 |
