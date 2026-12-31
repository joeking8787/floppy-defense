# Roadmap

The one list of what the game can do and how far along each part is. What the game is meant to be is in [the game spine](docs/GAME_SPINE.md). **Planning sessions keep it up to date from the merged pull requests; coding sessions don't open it.**

Last updated: 2026-12-31

## Locked decisions

Decisions the owner has made. A build may not undo one without the owner's word; change a row only in a PR that says so. Dates are in 2026.

| # | Decision | Why | Decided |
| --- | --- | --- | --- |
| 1 | Godot 4, exported as an offline web app for iPad Safari (gl_compatibility, Thread Support off, landscape), published on GitHub Pages | Works offline on her iPad with no app store | Dec 23 |
| 2 | Hosting stays on GitHub Pages; the Cloudflare move is shelved | A working game comes first | Dec 24 |
| 3 | Painted storybook art with smooth (`Linear`) filtering, set once in `project.godot`; characters outlined and battle and mission maps calmed so characters stand out | Matches the books; owner picked "Outline and calmer map" | Dec 24 |
| 4 | Town building is the heart; battles and rescues feed it | The player loves the Academy build most | Dec 25 |
| 5 | The Academy is the home base; every mode is reached from a place on its map | Nothing hidden behind shortcuts | Dec 25 |
| 6 | One story spine (`docs/GAME_SPINE.md`); every spec has a Spine section | Keeps every slice tied to the whole game | Dec 25 |
| 7 | Active play only: nothing is earned or progresses while the game is closed; timers run only while it's open; nothing pays Stardust for waiting between waves | No waiting or nagging | Dec 24 |
| 8 | Gentle, never cruel: dinosaurs crumble into dust; no blood, injury or wands; gentle difficulty by default; a loss keeps progress and allows a retry | Made for an 8-year-old | Dec 23 |
| 9 | Nothing she owns is ever taken away: the heroes' own Lumari, friends named in older saves, Book pages, families, buildings. Lumari on tower stones and their shimmers were never hers to keep: they last one battle | Losing a favourite causes real upset, and every battle starts fresh | Dec 25 |
| 10 | Enemies are Blight-maddened dinosaurs, with Dragons as the big bosses; Floppy, the squad and the Lumari beat them | Owner's choice for the game | Dec 23 |
| 11 | Chapter-ending battles are tower defense on Clover Path (and future maps): a Stardust purse per battle, Lumari hatched on tower stones, up to 3 stars. Triggered as one-time chapter milestones, not on-demand farming | Gives each battle narrative weight | Dec 27 |
| 12 | Lumari on tower stones have no names and go home after each battle. The Book keeps the kinds, glows and shimmers she has found, and her named friends from older saves. Bricks are the Academy's money; Stardust stays inside a battle | The owner chose "Keep battles as they are"; one clear job per currency | Dec 25 |
| 13 | Expeditions are one-time hero-squad rescue missions that bring a named family to live at the Academy. On-demand resource gathering lives in **Seal-Light Forays** (using Ward Pylons defended by heroes while Cakey and Cakey build) | Keeps rescues meaningful and solves repeatable gathering | Dec 27 |
| 14 | The player names things: rescued families and dorms, but not the Lumari in battles | Ownership is what she loves | Dec 23 |
| 15 | Story docs may live in the public repo (lore sheet, dossier) so code sessions can always read them; `docs/story-dossier.md` wins on lore, and `docs/game-lore-sheet.md` is its short version for the game | Owner is fine with them being public, and wants one source of truth | Dec 25 |
| 16 | Single player and offline: no network calls after the first visit, no accounts, no ads, no paid currency, no timers to skip | Safe and calm for a child | Dec 23 |
| 17 | Saves survive updates: every shape change gets a save_version bump, a migration and an old-save test | Her progress must never be lost | Dec 23 |
| 18 | Three saved games, side by side. Continue opens the last one played, at the Academy; New Game takes a free place, and only replaces a game after a clear warning | A tap on New Game must not cost her an Academy | Dec 26 |
| 19 | The main menu shows one place by two lights: day from 6am and twilight from 6pm by the iPad's clock. Both paintings line up exactly | The owner asked for it | Dec 26 |
| 20 | The Academy becomes a much larger world on a square grid: four big regions in one map, based on [the owner's region file](docs/plans/2026-12-26-world-regions.json). She starts in the first, and the others open later | Room to grow, and somewhere new to go | Dec 26 |
| 21 | Every building can be moved, and can stand anywhere except on locked ground such as rivers and lakes | The town is hers to arrange | Dec 26 |
| 22 | Buildings can be taken down | The owner asked for it. Row 9 still holds: only she does it, and everything comes back to her | Dec 26 |
| 23 | She can lay paths and repaint the ground itself, such as cobblestone or grassland, much as in Stardew Valley | Redecorating is part of building | Dec 26 |
| 24 | Each region opens when a new family arrives and everyone works together: mending a bridge, clearing old ruins | Families give each chapter a purpose | Dec 26 |
| 25 | Every building has a job in the game, and new features borrow from well-loved building games before inventing anything | Proven ideas are safer than new ones | Dec 26 |
| 26 | The cottage is Floppy's own home. It grows room by room, inside and outside, with new art for each part. She chooses what each room is, and changing one never loses anything. It can be moved but not taken down | Gives "Floppy is me" a place of its own in the town | Dec 26 |
| 27 | Each rescued family brings a craft for Floppy's home: furniture, walls and floors, or outfits. Outfits show in every mode and are only for looks | Every rescue brings something for her, too | Dec 26 |
| 28 | Decorating inside is one of the main loops: many pieces that mean something, from every part of the game, and more with later updates | It is what the player loves | Dec 26 |
| 29 | Every mended building gets a walkable inside like the Academy's, with black past its walls. Its keeper and its job move inside; decorating stays in Floppy's Cottage. Every ask that takes gifts (upgrades, lessons, friends' wish chains, moving a building) is one kind of wish. [The plan](docs/plans/2026-12-31-interiors-and-reward-loop.md) | The owner chose the look and took every default | Dec 31 |
| 30 | Selmeena, the red fox of the Wolf Clan, is redeemed in the game and is a main character with her own wish chain. She is the fox in the Student Dorm | The owner's word | Dec 31 |

Two rows take more than the owner's word to change. **Row 1** also needs a plan for rebuilding what exists and carrying saves over. **Row 3** also needs both looks side by side in the game, and new art for everything on screen.

## Phases

- **Phase 1 (now), the building world:** Garland Academy is the heart of the game. The calm look, the big grid and moving are built. Olivia's Quest Book is there with its first six tasks, every order says why a friend asks, and she can mend the West Bridge. Floppy's Cottage can be mended, decorated and grown with two wings, and Mushy's Café can be walked into. Next come [Interiors and Reward Loop](docs/plans/2026-12-31-interiors-and-reward-loop.md), a walkable inside for every building with wishes that change them, then the rest of the groundwork (laying paths, taking down) and the regions one by one. [The building world](#the-building-world) has the design and the order.
- **Phase 2, battles that feed the town:** Seal-Light Forays fetch Bricks and materials as often as she likes, each Expedition brings one family home, and a tower battle ends each chapter. A new battle feature should bring something home. Still to come: maps 1 to 3 with a map screen, the Dragon, Mushy's spore bomb and lasting skills for Floppy; then opening Lumari kinds and Gregory at the Academy, with a fourth tier; then the snow and marsh maps.
- **Phase 3, RPG:** walk around as the characters, befriend and quest, explore, Dragon mega-bosses.

The first slices of phases 1 and 2 are in the game. [The game spine](docs/GAME_SPINE.md) tells the same journey as chapters of the story.

## The building world

Designed 2026-12-26 from the owner's brief. Built so far: G1, G2, G3, T1, R1, C1, C2, F1 to F5 and I1. Names of regions are working names, prices are first guesses, and what the owner decided is under [What the owner answered](#what-the-owner-answered).

### The grid

| | Today | The new world |
| --- | --- | --- |
| Whole map | 96 x 54 tiles | 192 x 192 tiles, about seven times as much ground |
| One region | | 96 x 96 tiles: two screens wide, three tall, 14 seconds to cross |
| Building grid | None, everything is fixed | One tile, for buildings, pieces, paths and ground alike |

- **One cell in the region file is 1.5 tiles here.** Its buildings then come out about as wide as their paintings already are (the castle 25 tiles, the greenhouse 13), so the art keeps its size.
- **One map without loading screens.** Any building can go to any open region, and she can walk the whole way.
- **Two kinds of ground.** Locked: rivers, lakes, sea, waterfalls, cliffs, bridges and gates. Free: everything else, roads and plazas too.

**What to change in the region file before building from it:**

1. The main road east runs straight through the Library Manor. The Library moves off the road.
2. The river is one large box that covers the market, the plaza and part of the greenhouse. It needs a real course, along the edges of blocks and not through them.
3. The road south crosses that river without a bridge. That crossing becomes the south gate.
4. Doors there face southwest or southeast. Our paintings face the viewer, so every door faces south.
5. Regions 2 to 4 are empty. Each gets its own layout when it is built.
6. It has sheep, goats and calves as livestock. In the books the animals of Verdantis are people, so the paddocks are the Lumari Meadow instead.

### The opening region: nine neat blocks

Three by three blocks of 32 tiles, each small enough to see on one screen, with roads five tiles wide between them. The cracked buildings stand here from the start, in rows, each with free ground beside it. At least a third of the region stays empty for her.

| | West | Middle | East |
| --- | --- | --- | --- |
| **North** | Lumari Meadow, Owl Post, Senior Dorm | Academy Hall | Star Observatory, first dorm |
| **Centre** | Mill, Greenhouse, garden beds, Star Sap tree | Fountain plaza, Order Board | Workshop and Library, and **the east gate** |
| **South** | Mushy's Café, Alchemy Shop, Market | Portal Circle, amphitheater, and **the south gate** | Second dorm, Floppy's Cottage |

This is only how it begins. She can move all of it.

### What every building is for

| Building | Its job | Works today? |
| --- | --- | --- |
| Academy Hall | The story, Olivia's Quest Book, and the list of what she can build | Olivia is there |
| Portal Circle | The way to battles and rescues | Yes |
| Order Board | Friends ask for things and pay Bricks | Yes |
| Mushy's Café | Cooks what she grows and gathers | Yes, and she walks in to find Mushy at his counter (I1) |
| Garden beds, Star Sap tree | First crops, close to home | Yes |
| Workshop and Library | Glow Gear; later paint colours, furniture and the lost tactics | Glow Gear |
| Greenhouse | Grows any crop from any region; one more light in battles | Glow Moss only |
| Star Observatory | The Lumari Book, inviting Lumari, later the weather forecast | Yes, without the forecast |
| Dorms, Senior Dorm | Homes: every family and student needs one, and each brings a wish. Families bring a craft too | Two dorms |
| Floppy's Cottage | Her own home to grow, decorate and dress up in ([the plan](docs/plans/2026-12-26-floppy-cottage.md)) | Yes: mend, walk in, decorate, two wings (C1, C2) |
| Moonwheat Mill | Turns Moonwheat into flour | No |
| Alchemy Shop | Makes the treats she packs for battles | No |
| Market | Sells spare goods, seeds and patterns for paths | No |
| Owl Post | Letters with wishes, and quick travel between regions | No |
| Lumari Meadow | Home for her Lumari friends, who then help in the fields | No |

### Placing, moving and taking down

| She can | How it works | Tried and true in |
| --- | --- | --- |
| **Move** a building | Drag it, green where it fits, amber where it doesn't, tick to finish, undo. Free and instant. Keepers, residents and whatever is growing go along | [Stardew Valley](https://stardewvalleywiki.com/Carpenter%27s_Shop), where moving is free too |
| **Take down** a building | It folds up with a puff of dust, and all its Bricks and materials come back. Residents stay at the Hall until there is a home. Its name and upgrades are kept for when she builds it again | Stardew Valley, with everything given back |
| **Build** more | From a list at the Hall: another dorm, more garden beds, small buildings. One of each special building | Stardew Valley |
| **Lay paths** | Drag to paint, tile by tile: dirt, gravel, cobblestone, flagstone, brick, planks, stepping stones. Edges join by themselves. Lifting one gives it back. Floppy walks a little faster on them | [Stardew Valley's floors and paths](https://stardewvalleywiki.com/Flooring) |
| **Change the ground** | The same brush for what lies under everything: grassland, flower meadow, clover, moss, bare earth, sand, cobblestone. Free | [Animal Crossing's Island Designer](https://www.nookipedia.com/wiki/Terraforming) |
| **Place pieces** | Trees, bushes, hedges, fences, walls, lamps, banners, tables. Move, copy or put away | Both |

**Rules for all of it:**

- Anywhere that isn't locked ground. Trees, bushes and paths in the way go back to her tray by themselves.
- Nothing may shut in Floppy, or block a door, a gate or a bridge. A small picture of feet shows why it doesn't fit.
- Five places can be moved but never taken down: the Hall, the Portal Circle, the Order Board and the Café, because the game needs them, and Floppy's Cottage, because it is hers.
- Dirt paths are free. Others cost one small thing a tile, and each pattern is learned once.
- Every ground and path is painted in the calm look: soft lines and quiet colours, but always with its texture. Dirt has grit and pebbles, and paving and bridges are built of separate stones (the owner, 2026-12-28).

### The four regions

Each region has its own thing to do, its own material and its own family. Thorn Timber and Shell Tiles can be gathered in a region or won in battle, whichever she likes better. Stomp Stones still come only from battles and rescues, and every new region starts with a rescue.

| Region | Where | Opens | What only this region has | It gives the rest of the game |
| --- | --- | --- | --- | --- |
| **1. The Academy** | Northwest | From the start | Orders, making things, the story, the portal, most homes | Bricks, and everything made from the other regions' finds |
| **2. The Forest** | East | Chapter 2 | Gathering on foot | Thorn Timber for building; mushrooms, berries and honey for the Café |
| **3. River and Beach** | South | Chapter 3 | Fishing and beachcombing | Shell Tiles, sand and driftwood; small fish for the Café; the fish pages of the Book |
| **4. The Farmland** | Southeast | Chapter 4 | Large fields and an orchard | Moonwheat, fruit and vegetables for the Café, the Mill and battle treats |

The regions feed each other in a circle: forest timber mends the bridge to the beach, beach shells help to clear the farm, the farm fills the Café's kitchen, treats help in battle, and battles bring the families who open the next gate.

**2. The Forest: gather**
- **A visit:** she follows winding paths and picks what has grown: branches, mushrooms, berries. Things grow back while she plays, never while the game is closed. Rare finds hide in clearings she opens later.
- **Buildings:** the **Carpenter's Lodge** (planks, fences, furniture sets), beehives, a treehouse.
- **Family:** the hedgehogs, already painted.
- **Tried and true:** foraging, tree tapping and beehives in Stardew Valley.

**3. River and Beach: fish and find**
- **A visit:** shells and driftwood wash up along the shore, rock pools hide small creatures, and shadows of fish move in the water.
- **Fishing, a small game:** tap near a shadow to cast. The float bobs, and she taps when it dips. Then she holds and lets go to keep the fish in a wide green band. A fish that gets away just swims off, and nothing is lost. A Calm setting skips the last part. Different fish come by place, by day or evening, and by weather.
- **Small fish are food:** they go in the basket, and the Café cooks them. Every kind gets a page in the Book. Big and rare fish swim in her pond or go back.
- **Buildings:** the **Fishing Dock** (the only building that has to touch water), the **Tide-Pool House** to show what she has found, a pond she can place anywhere.
- **Family:** otters. The dossier has a water realm of otters and seals, the Tide-Court of Pelagia. They need painting.
- **Tried and true:** fishing, beach finds and the broken beach bridge in Stardew Valley; the museum in Animal Crossing.

**4. The Farmland: grow a lot**
- **A visit:** she draws a field with her finger, sows a row with one drag and harvests the same way. A few beds at the Academy teach it; here it gets big.
- **Lumari helpers:** Lumari from the Meadow live in a small hut and bring in what is ripe around it, while the game is open.
- **Nothing withers.** No watering chore, no seasons that spoil a crop.
- **Buildings:** the **Farmhouse** (seeds, and a harvest table where friends eat together), the **Lumari Hut**, an orchard, a barn for storing.
- **Family:** a farming family the owner chooses. They need painting.
- **Tried and true:** the farm itself and the [Junimo Hut](https://stardewvalleywiki.com/Junimo_Hut) in Stardew Valley.

**Why farming is the fourth, and not a mine:** the owner's brief names a farming region, and rescues and battles already do what a mine does in Stardew Valley: go down, face something, bring back stone.

### How a region opens

The same five steps each time, so she learns them once. Stardew Valley does this with [its broken beach bridge](https://stardewvalleywiki.com/The_beach) and the Community Center.

1. **She sees it early.** The gate stands at the end of a road from the first day, with a glimpse of what lies behind.
2. **A family is rescued** on an Expedition and moves in.
3. **They know what to do.** The gate becomes a page in the Quest Book, with pictures of what is needed.
4. **She brings it bit by bit.** Everything she gives stays given, with no deadline.
5. **Everyone builds together,** in a short scene. The region opens for good, with a quick-travel post.

| Gate | In the way | Family | She brings | Art |
| --- | --- | --- | --- | --- |
| Practice: the **West Bridge**, inside region 1, to the northwest block | A cracked bridge | The Badgers, who live there already | Bricks, Stomp Stones | Painted |
| **East**, to the Forest | Blight brambles | Hedgehogs | Glow Moss, which clears Blight | Brambles and hedgehogs are painted |
| **South**, to River and Beach | A broken bridge | Otters | Thorn Timber, Stomp Stones | Bridge painted, otters not |
| **Southeast**, to the Farmland | Old ruins on both roads in | A farming family | Shell Tiles, Thorn Timber, Bricks | Not painted |

This fits the chapters in the game spine as they are: Starlight brings the Forest, Across the River brings River and Beach, and the last families home bring the Farmland.

### The order to build it

Each step is one slice she can play. Agree the finish line of each with the owner before its code.

| Step | Slice | She can | Ready when |
| --- | --- | --- | --- |
| **G1**, built | [The calm look](docs/plans/2026-12-26-calm-look.md) | See everyone clearly on lineless ground, with matching bridges, fountain and benches, and a slimmer top bar | No character picture has changed, and grass, dirt, stone and water have no dark lines |
| **G2**, built | [The big grid](docs/plans/2026-12-26-big-grid.md): the engine (G2a), then the new layout with its gates (G2b) | Walk the opening region in its new neat blocks and find the closed gates | An older save opens with everything she had built, named, planted and decorated; it runs smoothly on the iPad |
| **Living ground**, built: the whole Academy has small details, soft shadows, frayed paths, brush strokes in the lawn, flowers, clover, stepping stones and water lilies, after [the owner's picture](docs/art/living-garden.jpg) ([before and after](docs/screenshots/2026-12-26-living-garden.jpg), [the rest](docs/screenshots/2026-12-26-living-ground.jpg)). Soft plants [sway, and lamps and windows glow](docs/plans/2026-12-26-sway-and-glow.md) ([before and after](docs/screenshots/2026-12-26-sway-and-glow.jpg)): a building she mends lights up. Buildings [stand in the ground](docs/screenshots/2026-12-26-building-shadows.jpg) instead of hovering over it | Small painted details on the calm ground: tufts, clover, leaves, pebbles, water lilies. They gather at edges and in little scenes, and sway | Find small things to look at everywhere, and still see everyone at once | Agree it with the owner first |
| **T1**, built | Texture back on the ground: dirt, paving and bridge decks | Walk on roads with pebbles and on real stonework | Nothing looks like flat colour, and everyone is still easy to find |
| **G3**, built | Moving buildings: the rules and the save (G3a), then dragging (G3b) | Move any building anywhere that isn't locked | No arrangement can trap Floppy or block a door; moves are saved |
| **R1**, built | [The Quest Book and the first gate](docs/plans/2026-12-28-quest-book.md): the book with five tasks (R1a, built), a reason on every order (R1b, built), mending the West Bridge (R1c, built), the bridge as task 6 (R1d, built) | Follow picture tasks and mend the West Bridge | The five steps work from start to finish |
| **C1**, built | [Floppy's room](docs/plans/2026-12-26-floppy-cottage.md): her own front door (C1a), then decorating (C1b) | Mend the cottage, walk in, and decorate the main room with furniture, wallpaper and floors | Moving the house keeps everything inside, and an older save opens with nothing lost |
| **F1 to F4**, built | [Seal-Light Forays](docs/plans/2026-12-27-forays-steps.md): the Ward Pylon rules, the first Foray, a new one every time, and the three cards at the Portal Circle | Fetch Bricks and materials as often as she likes. The Badgers are home for good | Forays pay for the town before the replays stop |
| **F5**, built | [Sydney joins](docs/plans/2026-12-30-sydney-joins.md): Forays and rescues (F5a, F5b), then Clover Path (F5c) | Take Sydney and Mariposa into every kind of battle | Older saves load with and without her |
| **G4** | Paths and ground | Lay paths, repaint the ground, place and move pieces | 300 pieces and 2,000 path tiles still run smoothly |
| **G5** | Building and taking down | Build from the Hall's list with Bricks and materials, and take down with everything returned | Building and taking down ten times loses nothing |
| **F7** | [Clover Path as the finale](docs/plans/2026-12-27-forays-steps.md) | Earn the battle by finishing the chapter, and win it once | An older save loses no star, Lumari or building |
| **C2**, built | [Floppy's Cottage](docs/plans/2026-12-26-floppy-cottage.md): more rooms (C2a), and the painted wings with three room sets (C2b) | Add a room, choose what it is, and see the house grow outside | Changing a room loses nothing, and a new wing never lands on something else |
| **I and U**, I1 built | [Interiors and Reward Loop](docs/plans/2026-12-31-interiors-and-reward-loop.md): I1 Café (built), I2 Greenhouse, U1 Keepers' wishes, W2 Finds and the Pantry, I3 to I8 the other buildings, L3 a third level | Walk into every mended building, find each friend inside, fill their wishes and see the rooms change, pick up finds, and collect keepsakes for her cottage | Each slice's finish line is in the plan |
| **R2**, with **F6** | The Forest | Rescue the hedgehogs with the help of a Ward Pylon, clear the brambles, gather, build the Carpenter's Lodge | |
| **C3 and C4**, beside R2 | [Floppy's Cottage](docs/plans/2026-12-26-floppy-cottage.md): furniture and outfits from the families | Ask the Badgers and hedgehogs to make things for her house, and change Floppy's clothes. The first keepsakes come earlier, from the wish chains in I4 | The outfit shows in every mode, also in a spell |
| **R3** | River and Beach | Mend the bridge, fish, comb the beach, fill the Tide-Pool House | |
| **R4** | The Farmland | Clear the ruins, farm big fields, get help from Lumari | |

The jobs still missing in region 1 come where they are needed: the Market with G4 (it sells patterns), the Owl Post with R2 (quick travel), the Alchemy Shop and the Mill by R4, and the Lumari Meadow just before R4 (the helpers).

**Groundwork the code needs:** today places are fixed in data files, the paths are worked out once at the start, and the ground is five textures from letters in one file.

- **G2:** `MapData` holds regions with locked and free ground. Only what is near the screen is drawn, and a region's pictures load when she comes near and are let go when she leaves. The Academy's screen already uses about 190 MB of picture memory (measured on a computer, 2026-12-26), so four regions at once would be too much for Safari to be trusted with. Done in G2a: `RegionData` and `RegionLoader`. Measured again on a computer, counting everything the game has loaded, before and after: main menu 242 and 163 MB, Academy 244 and 244 MB, battle 253 and 174 MB, Expedition 290 and 210 MB. The new layout (G2b) takes no more: the Academy alone, counted without the menu, went from 189 to 186 MB.
- **G3:** where a building stands moves from `BuildingData` into the save, and the walking grid can change while she plays.
- **G4:** ground and paths are two layers, a number for each tile. The save keeps only the tiles she changed.
- **G2 to G5** each change the save, so each needs a new `save_version`, a migration and a test with an older save. So does C1.

### Where the earlier plan went

[The twelve slices from Dec 24](https://claude.ai/artifact/WoXwX8V9TdLiDH5mPiwq3H) still hold most of the details. This is how they fit now:

| Earlier slice | Now |
| --- | --- |
| 1. Decorate Anywhere | G3 and G4 |
| 2. The Fetch List, West Bridge | G5 and R1 |
| 3. The Cozy Nook | Grown into [Floppy's Cottage](docs/plans/2026-12-26-floppy-cottage.md), C1 to C5. C1 is right after R1: buildings can move since G3 |
| 4. Paint and Carpentry | R2, at the Carpenter's Lodge |
| 5. Build Your Own | G5. Its brambles moved to the east gate |
| 6. Moonwheat Farm | More beds in G5; Moonwheat and the Mill by R4 |
| 7. Pack the Hamper | The Alchemy Shop, by R4 |
| 8. Lumari Meadow | Just before R4 |
| 9 to 12. Student Rooms, Café Day, Secret Rooms, Festival | After the regions |
| "The big buildings stay put" | No longer true: decision 21 |

### What the owner answered

On 2026-12-26 the owner read this plan and changed one thing, the fish.

| Question | Answer |
| --- | --- |
| Which opens first, the Forest or River and Beach? | The Forest: its timber mends the bridge, and its family and gate are painted |
| May the four places the game needs be moved but not taken down? | Yes |
| Hedgehogs for the Forest, otters for the beach? | Yes |
| Fish as friends, never food? | No: small fish are food |
| Livestock, when animals are people? | None. Lumari live in the paddocks |

Still open: which family comes to the Farmland, and what the regions are called.

## Where things stand

- **Floppy Tales: Garland Academy** (called Familiars until 2026-12-24; the creatures are still Familiars) is the Godot game in `project/`, built one slice at a time and published at `/floppy-defense/`. The old address, `/floppy-defense/familiars/`, leads there (`web_template/familiars/`).
- The battle is **Clover Path**, the first of nine planned maps. She hatches unnamed Lumari on tower stones, grows them through three tiers with Stardust, and calls five waves when she is ready. Floppy goes where she is tapped and holds a dinosaur in her way until she is out of puff. Lights left in the Ward Pylon are worth up to 3 stars, and stars pay Bricks. If it goes out she tries the same wave again. In some waves Glow Weather drops wishing stars that make a tower shimmer. The plan is `docs/plans/2026-12-24-new-battle.md`.
- **Expeditions** are the second kind of battle: Floppy and Gregory walk through Badger Hollow as a squad, light five Ward Pylons and bring a family home to the Academy. The way in is the Portal Circle. The rules are in `scripts/expedition/expedition.gd` and the plan is `docs/plans/2026-12-25-expeditions.md`. Clover Path will become the first Siege.
- **Every battle starts fresh.** What lasts belongs to the heroes and the Academy. Lumari from older saves are friends in the Lumari Book.
- Prism Lumari can be invited at the Observatory once Clover Path is won. Built but not met yet: Frost and Sunbeam Lumari, Floppy's skills, Shellbacks, Thornbacks and the Dragon. The test panel (three quick taps on the Stardust total) opens the Lumari and the skills.
- Beside it is **Garland Academy**: a map to walk, garden beds, Mushy's Café, orders, five buildings to rebuild, six garden plots to decorate, and the Portal Circle to the battle. Dinosaurs drop Dino Pebbles for it. Stars from orders raise the Academy to level 3, which opens more buildings. Once rebuilt, the Workshop adds Stardust and the Greenhouse adds a light to every new battle. The design and what is left are in `docs/plans/2026-12-24-academy.md`.
- The older Phaser game and the first lane game are gone from `main`. They are in Git history (`763a7b7`) if a number or a rule is ever needed.

## Where the game doesn't match the spine yet

| The spine says | The game today |
| --- | --- |
| Olivia's Quest Book leads each chapter | Chapter 1 has its first six tasks. The finale (F7) is still missing from the page |
| Clover Path is chapter 1's finale, won once | It is open from the start |
| The Observatory opens in chapter 2 | It can be rebuilt from Academy level 1 |
| Academy perks for battles come later | The Workshop and the Greenhouse already help every new battle |

## How mature is it?

| Level | What it means |
| --- | --- |
| **5. Settled** | Played on the iPad, adjusted after that, and tested |
| **4. Complete** | Plays from start to finish, is saved and tested, and has its painted art. Waiting for the owner's verdict on the iPad |
| **3. First version** | Playable in the live game, with parts still missing |
| **2. Built, not reachable** | The code works and is tested, but she can't meet it in the game yet |
| **1. Ready to build** | Designed, and its art is painted. No code |
| **0. Idea** | Not designed in detail |

Nothing is marked 5 until the owner says so.

## The Academy: building the town

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| Walking the map | 4 | Tap, hold or joystick, and the whole map | |
| Growing | 4 | Glow Moss, Star Sap | More crops: moon-berries come with U1 |
| Making | 4 | Moss Muffins at the Café, Glow Gear at the Workshop | More recipes: Star Sap Tea and Moon-berry Tart come with U1 |
| Orders | 4 | Three at a time, swapping, Bricks and stars, [a reason on every card](docs/screenshots/order-reasons.jpg), and the Badgers asking too (R1b) | The owner's look at the reasons on the iPad |
| Rebuilding | 3 | Five buildings and the cottage, Academy levels 1 to 3 | Mill, Meadow, Owl Post, Senior Dorm, Alchemy Shop, Market; a second level for buildings (U1) |
| Building interiors (I1 to I8) | 4 | [Mushy's Café](docs/screenshots/2026-12-31-cafe-inside.jpg): she walks in, Mushy makes muffins at his counter, friends with an open order sit at the tables, Cakey and Cakey are in the kitchen (I1, PR 73) | Seven more buildings ([the plan](docs/plans/2026-12-31-interiors-and-reward-loop.md)), the owner's look at the Café on the iPad |
| Wishes and rewards (U1, W2, I4) | 0 | Designed: keepers' wishes, finds, the Pantry, golden harvests, wish chains and keepsakes ([the plan](docs/plans/2026-12-31-interiors-and-reward-loop.md)) | Art, code |
| The West Bridge (R1c) | 4 | [She gives Bricks and Stomp Stones a few at a time](docs/screenshots/west-bridge.jpg), the Cakeys mend it, and she can walk and build on the northwest block (PR 57) | The owner's look at it on the iPad |
| The calm look (G1) | 4 | Lineless ground, new bridges, fountain and benches, soft outlines and shadows, a slimmer top bar | The owner's look at it on the iPad |
| Texture on the ground (T1) | 4 | [Grit and pebbles on dirt, separate stones on paving and bridges](docs/screenshots/2026-12-28-roads-and-stones.jpg) (PR 52) | The owner's look at it on the iPad |
| The big grid (G2) | 4 | [The plan](docs/plans/2026-12-26-big-grid.md) with the agreed layout. G2a: the map is made of regions, only scenery near the screen is drawn, and a region's pictures load when she comes near and go when she leaves. G2b: nine blocks, wide roads, three bridges, two closed gates with mist behind them, and the game remembers where she stood | The owner's look at it on the iPad |
| Moving buildings (G3) | 4 | She drags 23 of the 29 places to a new spot: green where it fits, amber where it doesn't, with Undo (PRs 39 and 41) | The owner's look at it on the iPad |
| Paths and ground (G4) | 0 | The design above | Ground and path paintings, code |
| Building and taking down (G5) | 0 | The design above | Code |
| The Forest (R2) | 0 | Hedgehogs, brambles, logs and ferns are painted | Layout, art, code |
| River and Beach (R3), with fishing | 0 | The broken bridge is painted | Layout, otters, fish, code |
| The Farmland (R4) | 0 | The design above | Everything |
| Garden plots | 3 | Six plots, six decorations | They become free pieces in G4 |
| Students | 3 | Stroll, wave and have something on their mind | Wishes and their own stories (I4). Selmeena, the red fox, has her own |
| Rescued families | 3 | The Badgers move in after their Expedition, with a name she gives | A home to choose, wishes, crafts (C3), more families |
| Olivia's Quest Book | 3 | [The first six tasks](docs/screenshots/quest-book.jpg) at Academy Hall, with the story before and after each, "Show me" and "Read again" (R1a, PR 54), and [friends who gather at the bridge](docs/screenshots/bridge-quest.jpg) (R1d, PR 59). [The plan with every word](docs/plans/2026-12-28-quest-book.md) | Clover Path as the finale (F7), the owner's look at it on the iPad |
| Floppy's room (C1) | 4 | She mends the cottage with 30 Bricks, [walks in](docs/screenshots/2026-12-28-floppy-cottage.jpg) (C1a, PR 62) and decorates it with furniture, wallpaper and floors (C1b, PR 64). [The plan](docs/plans/2026-12-26-floppy-cottage.md) | The owner's look at it on the iPad |
| Floppy's Cottage: more rooms (C2) | 4 | Two wings with rooms she chooses (C2a, PR 66), painted outside, with Kitchen, Living and Dressing sets (C2b, PR 67) | The later stages with R3 and R4, the owner's look at it on the iPad |
| Floppy's Cottage: made by friends (C3) | 0 | In the plan: a craft for each family, colours, keepsakes and trophies | Two sets of 12 pieces, code |
| Floppy's Cottage: new clothes (C4) | 0 | In the plan: outfits that show in every mode | Up to 20 pictures for each outfit, code |
| Floppy's Cottage: visitors (C5) | 0 | In the plan | Art, code |

## Expeditions: the hero squad

The plan is [docs/plans/2026-12-25-expeditions.md](docs/plans/2026-12-25-expeditions.md).

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| The rescue mission | 4 | Badger Hollow: five Ward Pylons, two crates, a hideout, starting again at the last lit pylon | More maps, each with one new idea |
| Moving the squad | 4 | Everyone together, one hero alone, or everyone on one dinosaur | Dragging from a hero to a place |
| Heroes | 3 | Floppy, Gregory and Sydney in every battle, one skill each; Gregory's and Sydney's are aimed, and Mariposa gives puff back (F5b and F5c, PRs 75 and 76) | Mushy, the owner's verdict on the iPad |
| Spell-casting animations | 3 | Floppy's golden lioness and Gregory's ice bear. Dinosaurs stop at the tap, and the spell works when the magic lands | Sydney, Mushy, Twinkle, Grizzla and Mariposa (all painted), and the Word on Clover Path |
| Smooth heroes and throws | 4 | Floppy and Gregory are puppets everywhere they appear: they run, wind up and throw from the paw, and the magic streaks and bursts. [The plan](docs/plans/2026-12-25-smooth-heroes.md) | Sydney and Mushy (their pieces are made), and the owner's verdict on the iPad |
| Dinosaurs that chase and bump | 3 | Pip-Raptor, Stomposaur, Shellback, with warning circles | Thornback, Ember |
| Gentle and Brave | 4 | In the Expedition's menu, gentle at first | |
| Building materials | 3 | Stomp Stone and Thorn Timber, wanted by orders | Shell Tile, Ember Glass (painted), things to build with them |
| Seal-Light Forays and Ward Pylons | 4 | [The plan](docs/plans/2026-12-27-seal-light-forays.md), [split into steps F1 to F7](docs/plans/2026-12-27-forays-steps.md). F1 and F2: the rules and the first Foray. F3: a new Foray every time, with tiers, crates, Stomp Stones and Thorn Timber. F4: three cards at the Portal Circle, Home Safe! and Tier II timber | F6 (pylons in a rescue), F7 (Clover Path as the finale) |
| Lumari helper groups | 0 | In the design | Code |
| Charms and treats | 1 | Six charms and three treats are painted | Code |
| Hero levels and traits | 1 | Six trait pictures are painted | Code |
| Region map | 1 | The Woodland map and four markers are painted | Code |
| Hedgehog and owl families | 1 | Painted | Maps for them |

## Defending: Clover Path and Sieges

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| Clover Path | 4 | Five waves she calls, up to three stars, trying a wave again | |
| Lumari on tower stones | 3 | Star and Prism, three tiers, glows and shimmers | |
| Glow Weather | 4 | Three weathers with wishing stars | |
| Frost and Sunbeam Lumari | 2 | Work in the test panel | A way to invite them |
| Floppy's three battle skills | 2 | Work in the test panel | A way to learn them |
| Shellbacks, Thornbacks and Ember | 2 | Work and are tested | A map that sends them |
| The Siege at the gate | 1 | The gate and its bell are painted | Code. Clover Path becomes the first one |

## Everything underneath

| Feature | Level | What is there |
| --- | --- | --- |
| Main menu | 4 | Continue, New Game and up to three saved games, over a painting that follows the clock. The way back is in Settings at the Academy |
| Playing offline | 4 | Works with no internet after the first visit |
| Updates | 4 | Every start looks for a newer game and gets it before playing. One that arrives while she plays opens at the main menu. Updates on the main menu gets it by hand, or downloads this one again |
| Saving | 4 | Version 16, with older saves brought up to date |
| Painted art | 4 | Everything on screen. Packed by two scripts, which also outline the characters and soften the battle maps |
| Automatic checks | 4 | Every file loads, 256 tests, pretend players for battles, Expeditions and Forays |
| Sound and music | 4 | Nineteen effects, and background music for each mode with an on/off button |

## Done

| Date | What |
| --- | --- |
| 2026-12-31 | Three heroes on Clover Path, with waves that are harder to match (F5c) |
| 2026-12-31 | Sydney mends, and Frost Stomp and Prism Light are aimed (F5b) |
| 2026-12-31 | Mushy's Café has an inside (I1): she walks in, finds Mushy at his counter and friends at the tables |
| 2026-12-30 | Sydney and Mariposa join Forays and rescues (F5a) |
| 2026-12-30 | Background music for each mode, with an on/off button |
| 2026-12-30 | A seven-tap test panel and a Quest Book button |
| 2026-12-30 | Three cards at the Portal Circle, Home Safe! and Tier II timber (F4) |
| 2026-12-30 | The cottage's painted wings and three room sets (C2b) |
| 2026-12-30 | New rooms in Floppy's Cottage (C2a) |
| 2026-12-29 | A new Foray every time (F3) |
| 2026-12-29 | Decorating Floppy's room (C1b) |
| 2026-12-28 | Floppy's own front door (C1a): she mends the cottage, walks into her room and out again |
| 2026-12-28 | The West Bridge is task 6 in the Quest Book (R1d), and friends gather beside it while it is mended |
| 2026-12-28 | She mends the West Bridge, a few gifts at a time (R1c), and the northwest block is hers to build on |
| 2026-12-28 | A reason on every order card, and the Badgers ask too (R1b) |
| 2026-12-28 | Olivia's Quest Book with its first five tasks (R1a): a prologue, and friends who tell why each task matters |
| 2026-12-28 | Roads and stones with real texture (T1) |
| 2026-12-28 | All text is 12% smaller |
| 2026-12-28 | The first Seal-Light Foray (F2), from the Portal Circle and back |
| 2026-12-27 | Ward Pylons replace the lanterns in every battle, with their own painting |
| 2026-12-27 | Ward Pylon rules (F1): the squad can close a Blight Portal. Nothing to see yet |
| 2026-12-27 | Moving buildings (G3a and G3b): she drags them with a finger, and the game keeps every door reachable |
| 2026-12-26 | The big grid, second part (G2b): the Academy in nine neat blocks, the east and south gates, and Floppy starts where she left off |
| 2026-12-26 | The big grid, first part (G2a): the Academy is a region of a larger world, and its pictures are let go in battles |
| 2026-12-26 | The calm look (G1): the Academy's ground without ink lines, five new props, softer outlines and a slimmer top bar |
| 2026-12-26 | The newest game arrives by itself at every start, and an Updates button on the main menu |
| 2026-12-26 | A new main menu: Continue, New Game, three saved games, and a day and a night painting |
| 2026-12-25 | Floppy and Gregory move smoothly and throw their magic, which lands harder |
| 2026-12-25 | Floppy and Gregory cast their spells in Expeditions |
| 2026-12-25 | Characters stand out: outlines, firmer shadows and calmer maps |
| 2026-12-25 | Expeditions, first slice: Badger Hollow with Floppy and Gregory |
| 2026-12-25 | 90 pictures for Expeditions and Sieges |
| 2026-12-25 | Gregory, Mushy and Headmistress Olivia repainted |
| 2026-12-24 | Garland Academy, parts 1 and 2 |
| 2026-12-24 | Clover Path, and painted art for the whole game |

## Next

1. The owner plays Badger Hollow on the iPad whenever it suits. New work doesn't wait for that, and what they notice comes first when it arrives.
2. **[Mini Dragons](docs/plans/2026-12-31-mini-dragons.md) (F8)**, once its art is painted. Three heroes, mending and aimed spells (F5b and F5c) are built (PRs 75 and 76).
3. **[Interiors and Reward Loop](docs/plans/2026-12-31-interiors-and-reward-loop.md)**, in its order: I2 the Greenhouse with golden harvests ([the current slice](docs/CURRENT_SLICE.md); its 17 paintings come first), U1 Keepers' wishes (the wish engine, the only one of these that changes the save), W2 Finds and the Pantry, I3 the Hall's ground floor, I4 the Student Dorms with wish chains, I5 and I6 the rest of the Hall, I7 the Workshop and Library, I8 the Observatory, then a third level a building at a time. I1, the Café, is built (PR 73). Each slice's art is painted first. The owner agreed the plan on 2026-12-31.
4. The Quest Book (R1) is built up to task 6. Its last page, Clover Path as the finale, is F7.
5. **The groundwork for the building world, G4 and G5**, in that order, and **F7**. They share no save keys with the interiors, so they can go between interior slices. C3 and C4 come beside R2.
6. The hedgehog rescue, a second Expedition with a Ward Pylon as its new idea (F6), and then **R2**, the Forest.
7. The first Lumari helper group, and the Lumari Barn's inside with it.
