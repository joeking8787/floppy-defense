# Floppy Tales: Garland Academy — Game Spine

Last updated 2026-12-26. Read this first, before any spec; coding sessions work from `docs/CURRENT_SLICE.md` instead. If a slice can't say how it fits this page, it waits. Status and locked decisions live in `ROADMAP.md`, which also lists where the game doesn't match this page yet.

## The game in one sentence

Floppy rebuilds Garland Academy and brings its scattered families home, while battles and rescue missions bring back what the Academy needs, until the Dragons are driven back and the rift is closed.

## Pillars (how the player should feel)

1. **"The Academy is my place, and everything I do helps it."** Town building is the heart; battles and rescues feed it. She can always see the next step. Decorating inside Floppy's own house is as much a part of it as building the town.
2. **"These are my friends."** Rescued families move into the Academy with the names she gives them, and the heroes' own Lumari stay by their side. In battle, new Lumari come to help and go home afterwards, and her Book remembers every kind she has met. Nothing she owns is ever taken away.
3. **"Floppy is me, and I walk everywhere."** She taps to move Floppy in every mode.
4. **"Cosy, even when the Dragon comes."** Gentle by default, no deadlines, nothing lost on a retry, nothing earned while the game is closed.

## The loop

Clear, rescue or defend → collect → fill the Lumari Book and grow the heroes → build the Academy → unlock the next map, mission or hero → repeat.
Around it, each chapter is one page of Olivia's Quest Book: 4 to 6 picture tasks that mix every mode. Finishing the page plays the chapter's ending and opens the next.

| Mode | Gives to the others | Takes from the others |
| --- | --- | --- |
| Academy (home base) | Story beats, Quest Book; later perks for battles and the squad | Bricks, Stomp Stones, Thorn Timbers, Dino Pebbles, rescued families |
| **Clover Path / Sieges (chapter finale)** | Chapter completion, anti-Dragon tactics, new region/map unlocks, big keepsakes | Completed chapter tasks + rescued family |
| Glow Weather (in battles) | Shimmers that last one battle, and their Book pages | Later, forecasts from the Observatory |
| **Expeditions (one-time rescue)** | A named family (once), their unique craft/outfit for Floppy's Cottage | Quest Book milestone trigger, Ward Pylon defense with Cakey & Cakey |
| **Seal-Light Forays (on-demand)** | Bricks, Dino Pebbles, Stomp Stones, Thorn Timber, (later) Shell Tiles | Unlocked heroes (incl. Sydney once built), Lumari Book kinds, current chapter tier |
| Lumari Book, at the Observatory | New kinds of Lumari to call in battle | Kinds and glows met in battles, shimmers from weather, Bricks for an invitation |
| Floppy's Cottage | A home to grow and decorate, a reason to go out for more pieces, and outfits Floppy wears in every mode | Rescued families and their crafts, Bricks, Stomp Stones, Thorn Timbers, later Shell Tiles; trophies and keepsakes from battles, rescues and regions |

- **Everything starts at the Academy.** Battles and rescues from the Portal Circle, the Book at the Observatory, the Quest Book at Olivia's Hall. No hidden shortcuts.
- **Stardust** stays inside a battle. **Bricks** buy rebuilding and decorations. **Materials** go to orders now, crafting later. Families and the heroes' own Lumari are never spent.
- **Decorating is a loop of its own.** Rescue, win or explore → get a piece with a story → place it in the cottage → a friend notices → see what is still missing → go out again. Every mode gives pieces, and updates keep adding more.
- **Rescued families shape Floppy's home.** Each family brings a craft: furniture, walls and floors, or outfits for Floppy.

## The story

Lore comes from [the story dossier](story-dossier.md), which wins if this page differs; [the lore sheet](game-lore-sheet.md) is the short version.

The ancient Sovereign Seals that keep the Dragons out of Verdantis are failing. A Dragon came through a rift, cracked the Academy and scattered its families into the woods. The Dragon-Blight it left behind maddens the dinosaurs that march down Clover Path. In the rebuilt Library, Sydney finds three lost anti-Dragon tactics; each chapter recovers one.

| Chapter | Rescue and build | Recovers | Big fight |
| --- | --- | --- | --- |
| Prologue: The Rift (partly live) | Academy map, cracked; the first Seal-Light Foray, with Floppy and Gregory | — | None: the first small Blight Portals close |
| 1. The Cracked Academy (mostly live) | Badger Hollow rescue; dorms, Greenhouse, Workshop and Library, which brings Sydney into the squad; Decorate Anywhere; west bridge; Floppy's Cottage and its first wing | The book of lost tactics; first pages in the Lumari Book | Clover Path, the first chapter finale |
| 2. Starlight | Second rescue, Observatory; the hedgehogs bring the cottage's second wing and the first tailors | Tuning-Fork Chime (stops Dragon fire) | A new Red Dragon |
| 3. Across the River | Region map, Lumari helpers, Owl Post, Meadow; the otters bring the cottage's north room and shell furniture | Slip-stones (charging boss skids back) | A Siege at the gate |
| 4. The Black Dragon | The last families home; Senior Dorm, Market, clock tower; the cottage's loft and the last outfits | Mirror Wards (bounce dimming fire) | The Black Dragon; Floppy's Word of TRUTH and Gregory's Bear Mathematica close the rift together |
| After the story | Forays, decorating, more furniture and outfits | — | Harder maps, new Dragons |

At each beat friends talk in a few short speech bubbles, with their pictures: why it is needed before, and what it changed after. [The words for chapter 1](plans/2026-12-28-quest-book.md).

**Floppy's Cottage** starts in chapter 1, after the Quest Book and the West Bridge, and gets a new part in every chapter, inside and outside. It takes the place of the Cozy Nook. [The plan](plans/2026-12-26-floppy-cottage.md) has the rest.

**Open story questions (owner to decide):**
- Where does Ember, the first Dragon, appear? It was chapter 1's big fight until Clover Path became the finale (2026-12-27).
- Does the player name the Dragons that come after Ember?
- Is the Black Dragon cleansed and freed, or driven back?
- Is chapter 3's big fight a dinosaur boss or the volcanic golem from the books? (In the dossier, Floppy and Sydney already stopped it in the Great Hall in Year 1.)
- Which family comes to the Farmland in chapter 4? They bring weaving and cooking to Floppy's Cottage.

## Spine section for every spec

Each new spec in `docs/plans/` has a `## Spine` section right after Why. [The template](plans/TEMPLATE.md) has it ready to fill in:

1. **Pillar:** which one, and how will the player feel it?
2. **Loop step:** defend or rescue, collect, grow, build, or unlock?
3. **Takes from:** what does it use that another mode makes?
4. **Gives to:** what does it give another mode? (at least one link each way)
5. **Story:** which chapter, and which Quest Book task does it add?
6. **Where she finds it:** which place on the Academy map, or which moment in a battle or mission?
7. **Decisions:** does it touch a locked decision in `ROADMAP.md`? If so, it waits for the owner.

Also: nothing new to collect without a place to spend it; no new screens (the inside of Floppy's Cottage is the one the owner agreed to); every slice has a finish line.
