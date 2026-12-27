# Seal-Light Forays, Ward Pylons, Sydney & Milestone-Gated Battles

[Split into steps](2026-12-27-forays-steps.md), which wins where the two differ.

## Why
Currently, **Clover Path** (tower defense) and **Expeditions** (rescues) are repeatable on-demand modes used to farm Bricks, Dino Pebbles, and Stomp Stones. That breaks the story: the player can repeatedly "rescue" the same Badger family and re-fight a desperate gate defense on a whim.

This slice separates **one-time story milestones** from **on-demand resource gathering**, and adds two core squad features:
- **Expeditions** become one-time rescue events per family, featuring a **Ward Pylon** build-and-defend portal objective with **Cakey and Cakey**.
- **Clover Path / Sieges** become chapter-ending milestone battles (one-time victory per map).
- **Seal-Light Forays** (the new 3rd mode) becomes the repeatable, on-demand gathering mode using random Blight-portal breaches and **Ward Pylons / Lanterns**.
- **Sydney** (with **Mariposa**) joins as an unlockable long-range, high-power, low-stamina hero once her building project is complete.

## Spine
1. **Pillar:** *"The Academy is my place, and everything I do helps it"* and *"These are my friends."* Rescued families stay home for good; Forays supply the Academy without cheapening the story; building Sydney's Workshop/Library unlocks her directly in battles.
2. **Loop step:** Clear (on-demand foray) / rescue (one-time milestone) / defend (chapter finale) → collect → build → unlock next hero & chapter.
3. **Takes from:** Quest Book milestones (Academy Hall), unlocked buildings (Sydney's Workshop & Library), unlocked heroes/squad, and Lumari Book kinds.
4. **Gives to:**
   - *Seal-Light Forays:* Bricks, Dino Pebbles, Stomp Stones, Thorn Timber, and (later) Shell Tiles & Ember Glass.
   - *Expeditions:* One named family moving into the Academy + their unique craft/furniture/outfit.
   - *Clover Path / Sieges:* Chapter completion, anti-Dragon tactics, new region/map unlocks, and big keepsakes for Floppy's Cottage.
5. **Story:** Restructures Prologue and Chapter 1 so Badger Hollow is a one-time rescue and Clover Path is the Chapter 1 finale.
6. **Where she finds it:** All three launch from the **Portal Circle** with three distinct picture cards (*Seal-Light Foray*, *Rescue Expedition*, *Chapter Defense*). Sydney unlocks once her **Workshop and Library** is rebuilt at the Academy.
7. **Decisions:** Respects Locked Decisions #1–#28 in `ROADMAP.md`, refining #11 and #13 so TD and Expeditions are milestone-gated while Seal-Light Forays handle repeatable gathering.

## Lore: Lanterns, Ward Pylons & Seal-Light (confirmed by the owner on 2026-12-27)
In `story-dossier.md` and `game-lore-sheet.md`, the ancient Sovereign Seals—originally anchored by Biorn the Titan-Sleeper using Bear Mathematica and the Word of TRUTH—hold back Dragons, and full rifts require synchronized Bear Mathematica + TRUTH to close permanently. This is how **small, localized Blight Portals** (hairline fractures left in the wake of the Dragon breach) are sealed during Expeditions and Forays:
- **Star-Sap Ward Pylons & Lanterns:** Ward Pylons and Lanterns are Garland Academy field beacons charged with purified **Star-Sap** (the golden essence harvested from the Academy's Star Sap tree) and **Glow Moss resonance**, the Bio-Arcana counteragent to Dragon-Blight.
- **How a Ward Pylon looks:** a pale blue crystal held in a dark metal ring with claws, as in the owner's painting ("Magic Pylon" is the painting's name; in the game it is a Ward Pylon). Its Seal-Light is pale blue.
- **Why Cakey & Cakey Build Them:** Big Cakey and Little Cakey are native extra-dimensional entities whose home plane lies beyond Verdantis's portals. Because they are naturally attuned to dimensional thresholds, they can pop out of **Mushy's insulated leather hamper** in a puff of sparkles and set a Ward Pylon's Star-Sap core directly beside an open Blight Portal without suffering Blight-shock.
- **Seal-Light & Blight Attraction:** As the Ward Pylon chimes during assembly, its Star-Sap resonance irritates the brittle UNTRUTH / Dragon-Blight frenzy driving nearby dinosaurs, drawing them toward the beacon. Once completed, the Pylon emits a soft, pale blue dome of **Seal-Light** that calms the creeping charcoal-violet cracks and stitches the hairline breach shut.

## New Core Mechanic: Ward Pylon Construction & Defense
During **Expeditions** (and repeatable **Seal-Light Forays**), heroes close active Blight Portals using **Ward Pylons**:
1. **Place the Pylon:** Walk the squad within the portal's glowing placement ring (close proximity to the Blight Portal) and tap to drop a **Ward Pylon Blueprint**.
2. **Cakey & Cakey Appear:** Big Cakey and Little Cakey magically pop in from Mushy's hamper with a lively hammering/building animation. Construction runs for a configurable duration (`build_duration_sec` in `.tres`, e.g., `18–25s` depending on tier).
3. **Attracted Blight Waves:** The construction chimes draw nearby Blight-maddened dinosaurs toward the Pylon in short, telegraphed waves (1.5s swirl + chime before spawning from the portal).
4. **Defend the Builders:** Cakey and Cakey share a visible **Power Bar** (no harsh terms—gentle framing). If a dinosaur bumps them, their bar dips. The heroes must hold the line and beat the dinosaurs until construction finishes.
5. **Resolution:**
   - **Success:** When the build bar fills, the Ward Pylon flares with pale blue Seal-Light, snaps the Blight Portal shut, and Cakey and Cakey cheer and pop back into the hamper.
   - **Retreat (Gentle Loss):** If Cakey and Cakey's power bar empties, the extra-dimensional duo safely slip back into Mushy's insulated hamper unhurt, and the squad executes a **gentle retreat** to the Portal Circle. The player keeps all Bricks, Dino Pebbles, and materials already gathered—nothing owned is ever lost.

## New Unlockable Hero: Sydney (with Mariposa)
Once Sydney's Academy building project (**Workshop and Library**) is completed, she can be selected into the battle squad for Expeditions and Seal-Light Forays.
- **Archetype:** Long-range **"Glass Cannon" Sniper** — high Blight-clearing power at long range, balanced by a low stamina/power bar. As a **Raven Clan / Mason Guild scholar** focused on **Arcono-Engineering & Illusion** rather than frontline Kinetic Weaving, Sydney relies on Gregory (the Bear Clan's stoic anchor) or Floppy to hold the line in front of her.
- **Primary Attack (Sydney):** Fires focused, long-range **Arcono-Engineering light-vector pulses**—channeled safely through her Lumari Oath-Partner rather than an abandoned wooden wand, preventing nervous-system burnout—from well outside dinosaur bump range.
- **Support Familiar (Mariposa):** Flies beside Sydney and fires matching long-range **prism-dust light rays** at the same or nearest Blighted dinosaur, refracting light past tough Shellback shells.
- **Tunable Data (`project/data/heroes/sydney.tres`):** Keep `max_power` (low), `attack_range` (long), `attack_power` (high), `attack_cooldown`, and `mariposa_ray_power` in a typed `HeroData` resource—never hardcoded.
- **Squad Synergy:** Encourages classic team positioning—Gregory holds the line in front of Cakey and Cakey, Floppy dashes to cover flanks and place Ward Pylons, and Sydney + Mariposa snipe dinosaurs before they reach the builders.

## Design Research: Repeatable Breach-Clearing Modes
Drawing from well-reviewed cosy/action gathering loops (*Stardew Valley*'s Mines, *Hades*' chamber encounters, *Cult of the Lamb*'s Crusade clearings):
- **Short loops (2–4 minutes):** Clear 2–4 small portals, grab visible shiny drops, and return immediately with zero penalty.
- **Telegraphed randomness:** Blight Portals visibly swirl and chime **1.5 seconds** before a dinosaur steps out, keeping random spawns exciting rather than unfair.
- **Keep-what-you-gather exit:** A gentle **Go Home** button is always available; leaving early (or retreating during a Ward Pylon defense) keeps every Brick, Pebble, and Stone already picked up.
- **Variety without map bloat:** Rotating portal layouts, enemy mixes, and bonus rubble props keep repeat runs fresh using existing pocket-map art.

## Random Generation Engine (`ForayGenerator`)
All tuning numbers live in `project/data/forays/foray_balance.tres` (never hardcoded). Each visit generates a seeded `ForayPlan`:
- **Tier 1 (Gentle Drift):** 2 Blight Portals, Pip-Raptors only, slow cadence, `build_duration_sec: 16`. Drops: Bricks, Dino Pebbles.
- **Tier 2 (Stirring Rift):** 3 Blight Portals, Pip-Raptors + Stomposaurs, `build_duration_sec: 20`. Drops: + Stomp Stones.
- **Tier 3 (Heavy Breach):** 3–4 Blight Portals, mixed squad including Shellbacks, `build_duration_sec: 24`. Drops: + Thorn Timber (and later Shell Tiles).
- **Random Portal Placement:** Picks 2–4 valid pads away from Floppy's entry point.
- **Weighted Enemy Table:** Only spawns dinosaur types unlocked in the player's current chapter.
- **Bonus Props:** Randomly places 2–4 rubble piles/crates for Bricks and Timber.
- **Objective:** Build a Ward Pylon beside each active Blight Portal and defend Cakey and Cakey until Seal-Light closes the breach. Closing all portals grants a bonus chest.

## Sample Dialogue (To live in data `.tres`, never hardcoded)
- **Headmistress Olivia (Unlocking Forays):** *"The Sovereign Seals still shimmer thin where the Dragon passed, Floppy. When a hairline Blight-rift opens, carry a Ward Pylon blueprint to its edge. Cakey and Cakey will set the Star-Sap core—stand your ground, speak truth to your footing, and hold the line until its Seal-Light stitches the breach shut."*
- **Floppy (Approaching a Blight Portal):** *"Look at the moss around that purple crack—it's brittle from Dragon-Blight, and the air is humming off-key. Drop the Ward Pylon here, everyone. And do try not to step in the violet sparks."*
- **Gregory (Before a Foray / Pylon defense):** *"Fascinating timing, really. Strictly speaking, standing beside an unstable Blight rift has a notable rate of unexpected excitement—so I shall stand directly in front of the builders while Cakey and Cakey assemble the beacon. Do proceed when ready, Floppy."*
- **Big Cakey & Little Cakey (Popping in to build):**
  - **Big Cakey:** *"Stand back, everyone! Master builders at work! Keep those grumpy lizards away from the frosting while we set the Star-Sap core—precision, Little Cakey, precision!"*
  - **Little Cakey:** *"I'm hammering, I'm hammering! Look at the Seal-Light shimmer, Mushy—it's humming in B-flat major!"*
- **Sydney (Joining the squad after her building is rebuilt):** *"Oh! The Workshop and Library are finished! If we calibrate Mariposa's prismatic refraction grid at thirty-two degrees, we can clear Blighted shells from way across the meadow without... oh dear. I'm rambling about light vectors again, aren't I? Please don't stare—I'm terrible at getting bumped, so I'll just stay in the back and aim carefully!"*
- **Mushy (Returning from a Foray):** *"WHOA! Did you see that blue flash?! Bricks! Stomp Stones! Dino Pebbles! You stitched a whole breach shut—wait, did I leave the moon-berry tarts in the oven?! Quick, back to the Café!"*
- **Headmistress Olivia (Unlocking Clover Path Finale):** *"Our families are safe inside Garland's walls. Now the last great Blight-wave marches toward Clover Path. Light the Glow Lantern, trust your Oath-Partners, and let us finish this chapter together."*

## UX & UI Impact (Portal Circle Picker & In-Mission HUD)
- **Portal Circle Picker:** Replaces direct launch buttons with 3 picture-first cards (every tappable target ≥ 64×64 logical pixels):
  1. **Seal-Light Foray** *(Always Open)* — Tier badge (I / II / III), drop icon row, **Go** button.
  2. **Rescue Expedition** *(One-Time Milestone)* — **Locked** (Quest Book icon), **Ready** (gold glow + family silhouette), or **Home Safe!** (green check, disabled).
  3. **Chapter Defense** *(One-Time Finale per Map)* — **Locked** (chapter pip progress, e.g., `3/4`), **Ready** (glowing shield/lantern), or **Defended!** (crown badge).
- **Squad Selector:** Adds a **Sydney + Mariposa** hero slot (locked with a Workshop/Library icon until built; selectable alongside Floppy and Gregory once complete).
- **In-Mission HUD:** Adds a clean world-space **Build Progress Ring** and **Cakey & Cakey Power Bar** above an active Ward Pylon during construction, plus a clear **placement ring** when heroes approach a Blight Portal.

## What is touched
- **Data (`project/data/`):**
  - New `project/data/forays/` with `foray_balance.tres` and `ForayData` resource class.
  - New `project/data/heroes/sydney.tres` (low `max_power`, long `attack_range`, high `attack_power`, Mariposa ray stats, `unlock_building_id = "library"`).
  - Add `unlock_milestone_id: String` and `is_one_time: bool` to Expedition and Battle Map `.tres` resources.
  - Add Ward Pylon build config (`build_duration_sec`, `builder_max_power`, `portal_placement_radius`) to `ForayData` and Expedition data.
- **Rules (`project/scripts/`):**
  - New `project/scripts/foray/foray_generator.gd` (pure rules, no drawing, testable).
  - New `project/scripts/expedition/ward_pylon.gd` (placement proximity check, build timer, Cakey & Cakey power bar, wave attraction trigger, retreat signal).
  - Extend hero combat rules to support long-range firing + Familiar assist ray for Sydney and Mariposa.
  - Gate Expedition launch behind `completed_expeditions`; gate TD launch behind milestone + `defended_maps`.
- **Saving (`project/scripts/autoload/`):**
  - Bump `save_version` from `11` to `12`.
  - Add `completed_expeditions: Array[String]` and `defended_maps: Array[String]`.
  - **Migration (`v11 → v12`):**
    - If Badger family is already rescued, auto-add `"badger_hollow"` to `completed_expeditions`.
    - If Clover Path already has ≥ 1 star won, auto-add `"clover_path"` to `defended_maps`.
- **Tests (`project/tests/`):**
  - Determinism test for `ForayGenerator` (same seed = same layout, unlocked enemies only, safe distance from spawn).
  - Ward Pylon test: proximity placement succeeds, build timer completes and closes portal, emptying Cakey & Cakey power bar triggers gentle retreat while keeping gathered loot.
  - Sydney unlock & stats test: locked before Workshop/Library is built, selectable after, long range + high power + low `max_power`.
  - Migration test (`v11 → v12`) covering both Badger rescue and Clover Path stars.
  - Gating test confirming completed Expeditions cannot be restarted.

## Done means
- Seal-Light Forays launch on demand, spawn dinosaurs from random swirling Blight Portals, require placing & defending a Ward Pylon built by Cakey and Cakey to close each portal, and return gathered materials on completion or retreat.
- Badger Hollow Expedition is playable once; afterwards it shows **Home Safe!**.
- Clover Path TD is locked until its chapter milestone is met, and shows **Defended!** after victory. *(Decided by the owner on 2026-12-27: this holds even while Clover Path is the only map, and also for older saves with a star there.)*
- Sydney (+ Mariposa) unlocks once her Workshop & Library building project is complete and functions as a long-range, high-power, low-power-bar sniper.
- Save `v11 → v12` migrates cleanly with zero lost progress.
- `check_project.gd` and `tests.tscn` pass (using kind words only: `beat`, `blight`, `power`, `crumble`).

## Not in this slice
- New painted art for Chapters 2–4 maps, Hedgehog/Otter/Farmland families, or Siege gates (R2–R4).
- Fishing (R3) or Forest foraging (R2).
- Optional "Replay Memory" archive for already-defended TD maps.
