# Floppy Tales: Interiors and Reward Loop

Dec 31, 2026. The one plan for walk-in interiors and the reward loop she plays inside them.

**This plan replaces** the building interiors plan of Dec 30 (now in `docs/archive/`) and the "making building and gathering more fun" plan (a Claude page, never in the repo). Build from this file only. Every choice below is settled: the owner took all the defaults on 2026-12-31.

**What it is.** Every mended building gets one walkable map inside, like the Academy's, with black past its walls. Each building's keeper and job move inside. On top of that runs one reward loop: friends make wishes, she gathers and brings what they need a few at a time, the room changes for good, the friend thanks her, and something new arrives. Building upgrades, lessons, friends' wish chains and wishes to move a building are all the same kind of wish.

**Where it stands.** I1, the way in and Mushy's Café, is built (PR 73, from `main` at `5572414`, save version 16). F5b and F5c are built too (PRs 75 and 76, save version 17). The next coding slice is I2, in `docs/CURRENT_SLICE.md`, once its paintings are in.

**Order:** I1 (built), F5b, I2 Greenhouse with golden harvests, U1 Keepers' wishes (the wish engine), W2 Finds and the Pantry, I3 Hall ground floor, I4 Student Dorms with wish chains, I5 Hall first floor, I6 Hall second floor and tower, I7 Workshop and Library with recipe books, I8 Observatory, then Level 3 one building at a time. The five buildings with no job yet get their insides in the slices that give them jobs.

**Art:** 223 new paintings: 198 for the interiors (10 of them already painted for I1), 2 inside pieces for U1, and 23 for the reward loop. Gemini requests are at the end.

**Saving:** only U1 changes the save (one version up from `main` at the time). Every slice after it reuses U1's wish keys, the `asked` list and the cottage's `tray`.

## Decisions

All settled on 2026-12-31. Change one only with the owner's word.

| # | Decision |
| --- | --- |
| 1 | One walkable map per building, like the Academy, with black past the walls. Furniture and people keep the square-on painted look |
| 2 | Each building's job happens inside, at its keeper, a few steps from the door |
| 3 | Keepers' pictures move inside, so each friend is in one place. A star bubble on the building's door outside shows that someone inside has a wish |
| 4 | Inside, the camera is at 0.6 (the Academy is 0.38, the cottage 0.67) |
| 5 | Floppy's Cottage keeps its rooms and decorating; it is not moved onto a map |
| 6 | Decorating stays in Floppy's Cottage. Other rooms belong to their keepers |
| 7 | Professors: Orsino Quill (bear, Mathematica), Corvin Brassfeather (raven, Engineering), Thistle Hartwood (stag, Bio-Arcana), Sorrel Frostwing (snowy owl, Aurora Magic), Ellie Reedsong (elephant, Relicology), Ambrose Rumblewick (heron, Philology). Professor Davey is left out for now |
| 8 | Commander India teaches the Training Hall as a visitor; Valkyrie Margot runs the Infirmary |
| 9 | Students and rescued families eat in the Great Hall, appearing as each family comes home |
| 10 | Clan banners in the Entrance Hall: Lioness, Bear, Raven and Stag. The Wolf Clan's banner joins them when Selmeena's last wish is granted |
| 11 | The Library's vault under the Founder's Tree stays in the books |
| 12 | Stairs between I3 and I5 are roped off with a sign until the first floor is built |
| 13 | Mushy's first hello: "Welcome in! Mind the flour, Little Cakey got excited." (built) |
| 14 | The Hall's lessons teach things already built that she can't reach yet: Bunny Hop, Twinkle Twins, the Word of TRUTH, Frost Lumari |
| 15 | Story hooks marked *new* are new for the game, not from the books, and are used |
| 16 | U1 upgrades Mushy's Café and the Greenhouse first, once the Badgers are home. The new crop is moon-berries; the new recipes are Star Sap Tea and Moon-berry Tart. The Badgers make the Greenhouse wish |
| 17 | U1 costs: Café 30 Bricks, 6 Glow Moss, 3 Star Sap, 2 Stomp Stones. Greenhouse 40 Bricks, 6 Glow Moss, 2 Thorn Timber, 2 Stomp Stones |
| 18 | An upgrade shows twice: a third painting of the building outside, and a new piece in the room inside |
| 19 | U1 is not a Quest Book task |
| 20 | Keepsakes show in Floppy's Cottage as pieces she places, and small in the Relicology trophy case, from one picture each |
| 21 | Golden harvests and golden finds are the normal picture with a gold shimmer the game draws |
| 22 | Six friends have wish chains in I4: Selmeena, Pip, Saffron, Nutmeg, Mushy and the Badgers |
| 23 | Golden harvests come with I2; Finds and the Pantry (W2) come right after U1, before the Hall |
| 24 | Selmeena, the red fox, is a main character with her own wish chain. She takes the place the plans gave Fennel |

## Selmeena, the red fox

Selmeena is the red fox student who lives in the Student Dorm. The game uses the fox painting it already has (`art/academy/people/fox-stand.webp`, `-blink`, `-wave`, and `small/fox.webp` outside), so she needs no new picture. The pale fox in the Second Dorm is Saffron.

- **From the books** (`docs/story-dossier.md`, "Selmeena (Red Fox — Wolf Clan)"): a proud, envious rival from the Wolf Clan, infected by Dragon-Blight and used by the Silver Fox, who is saved by Floppy and turns humbled and grateful. The dossier leaves her fate open (contradiction 9); the owner settled it for the game on 2026-12-31: she is redeemed and is one of Floppy's friends.
- **In the game:** she is already redeemed when the player meets her. She is quieter than the others, a little shy, and works hard to make things right. Nothing in the game shows her as a villain; her wishes carry the story instead. Her lines are kind and a little hesitant ("I'd like to help, if that's all right?").
- **Where she is:** the Student Dorm's Common Room, and on visits the Training Hall, the Mathematica Classroom and the Telescope Dome (the spots the old plan gave Fennel).
- **Her wish chain, "Making things right":** a tart to say sorry, a home by the garden so she can help things grow, and a banner for the Wolf Clan. When the last one is granted, the Wolf Clan's banner hangs in the Entrance Hall beside the other four clans, and a Fox-fire Lantern arrives for Floppy's Cottage.
- **Why she took Fennel's place:** the red fox painting already lives in the Student Dorm, and Fennel was a name made up for the game, with no story. Saffron stays, so both dorms still have a fox.

## Buildings today

Of the 13 buildings with walls on the Academy map, eight can be mended today (two stand from the start), and Floppy’s Cottage and Mushy’s Café have insides. Every other mended building opens a panel at its door. Read from `main` at `5572414` (I1 merged, save version 16).

| Building | Footprint (tiles) | Today | What its door does now | Interior class |
| --- | --- | --- | --- | --- |
| Academy Hall | 27 x 8 | Built from the start | Olivia and the Quest Book (panel) | Castle |
| Sydney’s Workshop and Library | 20 x 7 | Cracked, mend at level 2 for 60 Bricks | Sydney makes Glow Gear (panel) | Manor |
| Bio-Arcana Greenhouse | 13 x 5 | Cracked, level 2, 60 Bricks | Grows Glow Moss (tap) | Long hall |
| Senior Dorm | 12 x 5 | Cracked, no job yet | “One day” line | Manor |
| Mushy’s Café | 10 x 3 | Built from the start | Walks in (I1): Mushy at his counter makes Moss Muffins | Has one |
| Alchemy Shop | 10 x 4 | Cracked, no job yet | “One day” line | House |
| Student Dorm and Second Dorm | 9 x 5 each | Cracked, 20 and 80 Bricks (level 3) | Name the dorm (panel); fox and mouse students | House |
| Moonwheat Mill | 9 x 4 | Cracked, no job yet | “One day” line | House |
| Floppy’s Cottage | 8 x 4 | Mend for 30 Bricks | Walks in: 14 x 6 room, two wings, decorating (C1, C2) | Has one |
| Lumari Meadow (barn) | 8 x 4 | Cracked, no job yet | “One day” line | House |
| Star Observatory | 7 x 3, a tower | Cracked, 30 Bricks | The Lumari Book (panel) | Tower |
| Owl Post | 4 x 2 | Cracked, no job yet | “One day” line | Nook |

No interior: the Portal Circle, the Order Board, the Market stall, garden beds and plots, the Star Sap tree, the gates and the bridges. They are open-air, so there is nothing to walk into.

The five buildings with no job yet can’t be mended today, so the rule holds by itself: each one gets its interior in the same slice that gives it a job.

## The interior system

Every building’s inside is one walkable map that works exactly like the Academy’s: the same tiles, the same tap-to-walk, the same camera and the same way of standing in front of or behind things. Small buildings fit on one screen; big ones scroll as she walks. Everything outside the walls is black, as in Stardew Valley.

**One map per building**

- An interior is a `MapData` of its own, written in letters like the Academy’s regions: floor letters (planks, flagstone, carpet, tiles), wall letters, doorway letters and black for nothing.
- Rooms are areas of that map, joined by open doorways in their walls, so she walks from the Café’s dining room into its kitchen without a cut.
- A building with more floors keeps every floor in the same map, side by side with black between them. Stairs move her to the matching stairs on the other floor with a short fade, as in Stardew Valley’s houses.
- The Academy’s code runs it: `MapData` and `RegionData` for the letters, a floor view of its own for the floors (below), `Scenery` and `Feet` for what stands, the walker’s path grid for walking, `FollowCamera` for the view, and the bubbles of `SpotView` for anything she can use.

**Two parts of the Academy’s code changed first** (built in I1)

- `AcademyGround` keeps its land, `reach()` and `nearest()` as static values read from the Academy’s map (`academy_ground.gd`). It becomes one instance per map, so walking indoors never overwrites the Academy’s walking grid.
- `GroundView` and `ground.gdshader` know only the Academy’s six grounds (grass, path, cobbles, water, cliff, bank) and flood everything past the map with water. Interiors get a floor view of their own: each floor letter is one repeating texture laid over the area it covers, with black where there is none. A `TileMapLayer` would also work; repeating textures are simpler and match how the floors are painted. The Academy’s shader stays as it is.

**Going in and out**

- Tapping a mended building’s door bubble fades to its map, with Floppy on the doormat inside the front door. Walking onto that doormat takes her back out to the building’s door, wherever she has moved it.
- A cracked building keeps its mend panel and has no way in.
- Each building’s job moves inside, to its keeper or its station: Mushy behind his counter opens the Make panel, a tap on a growing table tends the Glow Moss, Olivia at the lectern opens the Quest Book. Each stands a few tiles from the door.

**Size and the screen**

- One tile is the Academy’s tile, so a room’s size in tiles compares directly with its building outside. Only the camera is closer, as in Stardew Valley’s houses.
- Inside, the world is drawn at 0.6 instead of the Academy’s 0.38 (the cottage uses 0.67), so Floppy stands about 144 px tall and the screen shows about 30 x 21 tiles. A map that fits stays still; a bigger one scrolls with `FollowCamera` and stops at its edge, where only black shows past the walls.
- Back walls show their painted face, 4 tiles tall, along the top of each room. Side and front walls are a thin ledge the game draws, as the Academy draws its kerbs. Walls are cut into tile-wide pieces that join, as fences are.

| Kind | Fits on one screen? | Buildings |
| --- | --- | --- |
| One space | Yes | Owl Post, Lumari Meadow |
| House | Yes, one screen per floor | Café, Student Dorms, Observatory, Mill, Alchemy Shop, Senior Dorm |
| Long hall | Scrolls sideways | Greenhouse, Workshop and Library |
| Castle | Scrolls both ways, four floors | Academy Hall |

**People inside**

- Each person has a tile and the three poses everyone at the Academy already has (stand, blink, wave). A tap opens a talk panel with a few short lines, their order, a lesson or their job.
- They appear only when they are really there: students once their dorm is mended, families once they are rescued, Sydney once her Workshop is mended. The Great Hall fills up as families come home.
- The Academy’s people pictures are used as they are. Only the professors and the healer are new.

**Furniture**

- Furniture stands on tiles like the Academy’s benches and lamps: it blocks walking, sorts by its painted foot, and never blocks a doorway or a door. It is laid out in the map’s letters or a list, not placed by her.
- It keeps the square-on painted look, so many cottage pieces are reused. On the map one cottage square is 1.5 tiles, so a piece stands next to Floppy at the same size as in her cottage.
- Decorating stays in Floppy’s Cottage only. Other rooms belong to their keepers.

**Saving and memory**

- Interiors are data, so nothing new is saved. A first-visit hello uses the `asked` list that exists already.
- Continue still starts outside at the Academy (locked decision 18). Moving a building keeps its inside.
- An interior’s pictures load as she walks in and go when she leaves, and the Academy is let go while she is inside. The Hall is the one map large enough to load floor by floor with `RegionLoader`, as the Academy loads its regions.
- Everything tappable stays at least 64 x 64, with the Academy’s larger bubbles.

## Layouts for each building

Each building is one map with the rooms its name promises: a café has a dining room and a kitchen, a dorm has a common room and a bedroom upstairs, a tower is three round rooms stacked. Sizes are walkable floor in tiles, wide by deep, with the back wall’s face above. Pieces marked *reused* are cottage paintings already in `art/home/`.

**Mushy’s Café** (built in I1): one map of 30 x 14 tiles, one screen

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Dining Room | 18 x 9 | West, front door in the south wall | Mushy behind the counter (Make panel); friends with an open order at the tables | Long counter, pastry case, menu board, mushroom lamps; café tables, stools and wide windows *reused* |
| Kitchen | 11 x 9 | East, through an open doorway | Cakey and Cakey | Oven (the bread oven *reused* until U1 paints the bigger one), Mushy’s hamper, flour sacks; counter, pantry, soup-pot shelf and herb rack *reused* |

**Bio-Arcana Greenhouse:** one map of 56 x 30 tiles with its walls, scrolls

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Glass Hall | 56 x 10 | South, front door in the middle | Badgers tending, once home | Rows of growing tables with Glow Moss (tap to tend: the Greenhouse’s job), potting bench, seed drawers, hanging baskets, watering can; ferns *reused* |
| Bio-Arcana Classroom | 18 x 10 | North of the hall’s middle, through a door | Professor Hartwood; Pip and Tansy | Teacher’s desk, student desks, chalkboard, mushroom terrarium, root chart |

**Student Dorm and Second Dorm:** one map each, two floors side by side, one screen per floor

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Common Room | 20 x 12 | Ground floor, front door south, stairs up in the north wall | Selmeena, the red fox student | Coat pegs, the dorm’s name on a pennant (the game writes the name she gave); fireplace, sofa and rug *reused* |
| Bedroom | 20 x 12 | Upper floor, stairs down in the floor | Pip, the mouse student | Two student beds; writing desks, star lamp and toy box *reused* |

The Second Dorm is the same map mirrored, with its own wallpapers, so the two homes feel different.

**Sydney’s Workshop and Library:** one map, 58 tiles wide on the ground floor, scrolls sideways

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Workshop | 20 x 12 | Ground floor west, front door south | Sydney and Mariposa (Make panel: Glow Gear) | Gear bench, prism stand, a little unfinished golem, tool wall, gear crates, lens shelf |
| Reading Room | 36 x 14 | Ground floor east, through an open archway; stairs up in its north wall | Pip and Saffron reading | Rows of tall library shelves, reading tables, ladder, globe, and the lectern with the book of lost tactics |
| Upper Stacks | 28 x 12 | Upper floor | Nutmeg, browsing for recipe books | More tall shelves, map chest; window bench *reused* |

**Star Observatory:** one map, three round floors side by side, one screen each

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Book Room | 16 x 12, round | Ground floor, front door south, stairs up | Pip, reading the Lumari Book | The Lumari Book on its stand (Observatory panel), star chart |
| Chart Room | 16 x 12, round | Middle floor, stairs down and up | Saffron, charting stars | Orrery, chart table |
| Telescope Dome | 16 x 12, round | Top floor, stairs down | Selmeena, at the eyepiece | The big telescope; later the weather forecast lives here |

**Floppy’s Cottage** stays as C1 and C2 built it, with rooms and decorating. Moving it onto a map like the others stays out (decision 5), because it would remake decorating and the cottage’s save.

**Buildings that get their interior with their job** (one slice each, later)

| Building | Rooms and floor sizes | Screens |
| --- | --- | --- |
| Senior Dorm | Front Hall 20 x 10, Common Room 20 x 12, two Bedrooms 16 x 12 upstairs | Ground floor scrolls a little |
| Moonwheat Mill | Millstone Room 18 x 12, Flour Loft 14 x 10 above | One per floor |
| Alchemy Shop | Shop 17 x 10, Brewing Room 12 x 10 beside it | One |
| Owl Post | Sorting Room 14 x 9 | One |
| Lumari Meadow | Lumari Barn 20 x 12 | One |

## Academy Hall

The Hall is one map of four floors, laid side by side with black between them: 14 rooms and about 4,860 floor tiles, half as much ground as the Academy’s whole opening region. She walks it like a castle: corridors with classroom doors along their north walls, a Great Hall with tables running its whole length, and stairs from floor to floor. Every room is reached from the Entrance Hall, where Olivia keeps the Quest Book.

*Diagram: Academy Hall: 14 rooms on four floors, all reached from the Entrance Hall (Academy Hall floor plan · 14 rooms, 4 floors)*

Tower\
Second floor\
First floor\
Ground floor\
grand stair\
stairs\
spiral stair\
front door, from the Academy\
Headmistress's Study · 18 x 14, round\
Relicology · 20 x 12\
Aurora Magic · 18 x 12\
Archives · 18 x 12\
Upper Landing · 60 x 7 corridor\
Mathematica · 18 x 12\
Engineering Lab · 18 x 12\
Philology · 18 x 12\
Infirmary · 18 x 12\
Classroom Landing · 60 x 7 corridor\
Staff Room · 18 x 12\
Great Hall · 28 x 40, tables north to south\
Entrance Hall · 26 x 18, Olivia\
Training Hall · 24 x 18

Read it from the bottom: she comes in at the front door, the grand stair goes up to the classroom corridor, stairs at its west end go to the upper corridor, and a spiral stair climbs to the Headmistress’s Study. Sizes are floor tiles.

**The rooms**

| Floor | Room | Floor size | Where on the map | Who is there | What stands there |
| --- | --- | --- | --- | --- | --- |
| Ground | Entrance Hall | 26 x 18 | Middle; front door south, grand stair in the north wall | Olivia at the Quest Book lectern (the Hall’s job) | Grand staircase, Quest Book lectern, four clan banners (Lioness, Bear, Raven, Stag), and the Wolf Clan’s once Selmeena’s chain is done, candle chandelier |
| Ground | Great Hall | 28 x 40 | West, through a tall archway | Students and rescued families at meals, as they come home | Three long tables with benches running north to south, the high table across the north end, tall arched windows, floating candles, the great hearth. In the books a volcanic golem attacked this hall |
| Ground | Training Hall | 24 x 18 | East, through a doorway | Commander India; Selmeena and Saffron practising | Practice mats, balance beam, breathing chimes |
| First | Classroom Landing | 60 x 7 | A long corridor; the grand stair arrives in its middle, stairs up at its west end | Prickle and Nutmeg between classes | Long runner, portraits of everyone who lives at the Academy, stone benches, three classroom doors in the north wall |
| First | Mathematica Classroom | 18 x 12 | North of the corridor, west door | Professor Quill; Selmeena at a desk | Teacher’s desk, rows of student desks, chalkboard, formula-scroll rack, big abacus |
| First | Engineering Lab | 18 x 12 | North of the corridor, middle door | Professor Brassfeather | Prism bench, hologram lens, clockwork bird |
| First | Philology Classroom | 18 x 12 | North of the corridor, east door | Professor Rumblewick | Rune stones, tuning bells, chalkboard |
| First | Infirmary | 18 x 12 | West end of the corridor | Valkyrie Margot | Infirmary beds, remedy shelf with Glow Moss and Star Sap |
| First | Staff Room | 18 x 12 | East end of the corridor | Professors between lessons | Armchairs and tea table (reused), tea trolley, cork notice board |
| Second | Upper Landing | 60 x 7 | A long corridor; stairs down at its west end, spiral stair at its east end | Rowan and Juniper between classes, once the Senior Dorm opens | Runner, the region map on the wall, three doors in the north wall |
| Second | Relicology Classroom | 20 x 12 | North of the corridor, west door | Professor Reedsong | Trophy cases for her keepsakes, artifact cases, a painted map of Verdantis with no words, hourglass stand |
| Second | Aurora Magic Classroom | 18 x 12 | North of the corridor, middle door | Professor Frostwing | Frost crystal stand, a window of northern lights |
| Second | Archives | 18 x 12 | North of the corridor, east door | Nutmeg and Twig copying out a ledger | Ledger shelves, scroll pigeonholes, card drawers. In the books Gregory searched the ledgers here |
| Tower | Headmistress’s Study | 18 x 14, round | Its own floor, up the spiral stair | Olivia, only for the Word of TRUTH lesson; she keeps the Quest Book downstairs | Headmistress’s desk, painting easel (she painted the Forest Picture), big round tower window, glass bookcase |

**The professors**

The dossier names seven faculties but only two staff, Olivia and Professor Davey. The names in the last column are new for the game and settled (decision 7). Names live only in data and lines, and paintings are named by subject, so a new name later touches no picture.

| Classroom | Faculty, from the dossier | Who | Name |
| --- | --- | --- | --- |
| Mathematica Classroom | Mathematica (Evocation), from the Bear and Raven Clans | A Bear Clan professor, a brown bear | Professor Orsino Quill |
| Engineering Lab | Arcono-Engineering and Illusion | A Raven Clan professor of the Mason Guild, a raven | Professor Corvin Brassfeather |
| Bio-Arcana Classroom (in the Greenhouse) | Bio-Arcana and Herbal Symbiosis, Stag Clan | A Stag Clan professor, a stag | Professor Thistle Hartwood |
| Aurora Magic Classroom | Avian Aurora Magic, Aurora Clan | A snowy owl of the Aurora Clan | Professor Sorrel Frostwing |
| Relicology Classroom | Chrono-Lore and Relicology | An elephant | Professor Ellie Reedsong |
| Philology Classroom | Linguistic Philology | A heron | Professor Ambrose Rumblewick |
| Training Hall | Kinetic Weaving and Somatic Focus | Commander India, the bunny Dawn-Valkyrie who masters kinetic weaving, as a visiting teacher | Commander India (from the dossier) |
| Infirmary | The healer | Valkyrie Margot, the axolotl healer, as the lore sheet already suggests | Valkyrie Margot (from the dossier) |

Olivia teaches Floppy one to one in her study in the books, so the study is hers and has no class. Commander India and Valkyrie Margot keep their names from the dossier.

**Everyone else, by name**

Every character who appears inside has a name, new for the game unless marked. Families keep the surname she gives them (locked decision 14), so these are first names. Each person shows only once they live at the Academy. Students already stroll between places outside; inside, each stands at one of their spots on each visit.

| Name | Who | Lives in | Also found |
| --- | --- | --- | --- |
| Selmeena | Red fox student, Wolf Clan: a rival in the books, now redeemed (see Selmeena above) | Student Dorm | Training Hall, Mathematica, the Telescope Dome |
| Pip | Mouse student | Student Dorm | Bio-Arcana Classroom, the Reading Room, the Book Room |
| Saffron | Pale fox student | Second Dorm | Engineering Lab, the Chart Room, the Training Hall |
| Nutmeg | Mouse student | Second Dorm | Upper Stacks, the Archives, the Philology Classroom |
| Hollyhock | Badger mum | The Badgers’ home | The Glass Hall |
| Burdock | Badger dad | The Badgers’ home | The Great Hall, the Café |
| Tansy | Badger child | The Badgers’ home | The Glass Hall, the Great Hall |
| Bracken | Hedgehog dad, once rescued | Their dorm | The Great Hall |
| Gran Marigold | Hedgehog gran, once rescued | Their dorm | The Café |
| Prickle | Hedgehog child, once rescued | Their dorm | The Classroom Landing |
| Aunt Wren | Owl aunt, once rescued | The Owl Post | The Great Hall |
| Uncle Barnaby | Owl uncle, once rescued | The Owl Post | The Owl Post’s counter |
| Twig | Owl child, once rescued | The Owl Post | The Archives |
| Big Cakey and Little Cakey | From the dossier | Mushy’s hamper | The Café’s kitchen |
| Rowan and Juniper | Senior students, painted with the Senior Dorm | Senior Dorm | The Upper Landing |
| Miller Oakes | The miller, painted with the Mill | Moonwheat Mill | The Flour Loft |
| Alchemist Fizzwick | The Alchemy Shop’s keeper, painted with the shop | Alchemy Shop | The Brewing Room |

The otters and the farming family get their names when they are painted, in R3 and R4. Lumari keep going by their kind, as locked decision 12 says.

## What every room is for

Every room passes one test: she can do something there that changes her game, and someone has a reason to be there. Nothing below needs a new currency or a new save key. Each purpose is built from something the game has, or from U1’s wishes.

| Kind | What she does | Built from |
| --- | --- | --- |
| Job | Uses the building’s panel | Today’s panels: Make, Grow, Quest Book, Lumari Book |
| Ask | A friend in the room has an order or a wish; a tap on them gives it | Orders, which already name the friend who asks, and U1’s wishes |
| Lesson | A professor wishes for a few things, then teaches her something that lasts | the wish engine (U1), and the skills and Lumari that are built but she has no way to get yet |
| Make | Turns what she has into something new, or learns a new recipe | Today’s recipes, plus U1’s |
| Show | The room shows what she has done: families, stars, keepsakes, Lumari kinds, regions | What the save already holds |
| Story | A Quest Book task happens here | The Quest Book |

**Every room**

Hooks marked *new* are new for the game, not from the books. The rest come from the dossier, the lore sheet or the roadmap.

| Room | What she does there | Kind | Story hook |
| --- | --- | --- | --- |
| Café: Dining Room | Makes Moss Muffins with Mushy. Friends with an open order sit at the tables, and a tap on one opens that order | Job, Ask | Mushy feeds everyone who comes home, so a full table means a family has settled in (*new*) |
| Café: Kitchen | Bakes U1’s Moon-berry Tart at the oven. Cakey and Cakey give a cooking tip | Make | Big Cakey grumbles that the oven is too small, which starts Mushy’s wish in U1 (*new*) |
| Greenhouse: Glass Hall | Tends Glow Moss on the tables. The Badgers ask for what the beds need | Job, Ask | Glow Moss keeps the Ward Pylon bright, and later clears the Blight brambles at the east gate |
| Greenhouse: Bio-Arcana Classroom | Lesson: how to grow moon-berries, once U1’s sunroof is in. Before that, the professor explains that Glow Moss clears Blight | Lesson, Story | Bio-Arcana fails without warmth and moisture, which is why the sunroof matters |
| Dorm: Common Room | Selmeena and Pip make wishes (I4). The pennant shows the name she gave the dorm | Ask, Show | Every student needs a home and brings a wish |
| Dorm: Bedroom | A wish she grants appears here as a new piece in the student’s room | Show | She sees her gift in someone’s room (*new*) |
| Library: Workshop | Makes Glow Gear with Sydney, who mentions the next lesson waiting in the Engineering Lab | Job | Sydney rambles about light and gears, then blushes |
| Library: Reading Room | The Quest Book task “The lost book” happens here. The book of lost tactics lies on its lectern, and each tactic she recovers adds a page she can read | Story, Show | Sydney finds the book once the Library’s roof is mended |
| Library: Upper Stacks | Finds a recipe book each chapter, which opens a new recipe at the Café or the Workshop | Make | Old Academy recipes were shelved up here before the Dragon came (*new*) |
| Observatory: Book Room | The Lumari Book and inviting Lumari | Job | Familiar Houses look after the portal-eggs Lumari hatch from |
| Observatory: Chart Room | The constellations of the Great Animal Clans light up as she meets new Lumari kinds | Show | The clans’ giant constellations shine over the In-Between World |
| Observatory: Telescope Dome | Looks at the region behind the next closed gate. Later, the Glow Weather forecast for the next battle | Show, then Job | She always sees a region before it opens |
| Hall: Entrance Hall | The Quest Book with Olivia. Later, G5’s list of what she can build | Job, Story | Olivia leads every chapter |
| Hall: Great Hall | Families and students eat and ask for things. Each chapter ends with a feast here | Ask, Story | A volcanic golem once attacked this hall; now it fills up again |
| Hall: Training Hall | Lesson: Bunny Hop. Later, Slip-stones in chapter 3 | Lesson | Kinetic weavers turned a charging beast’s own weight against it |
| Hall: Classroom Landing | Portraits of everyone who lives at the Academy, one more for each family she brings home. Students passing ask for things | Show, Ask | A portrait for every family (*new*) |
| Hall: Mathematica Classroom | The professor counts her stars and shows her Academy level and what the next one opens. Later, the numbers for the Tuning-Fork Chime in chapter 2 | Show, Lesson | Tuning-fork spears were tuned with Bear Mathematica |
| Hall: Engineering Lab | Lesson: Twinkle Twins. Later, Mirror Wards in chapter 4 | Lesson | Arcono-Engineering bends light into pictures; Mirror-Ward shields bounced Dragon fire |
| Hall: Philology Classroom | Lesson, first part of the Word of TRUTH: how to make words ring. Later, the Chime’s pitch in chapter 2 | Lesson | Philology prepares mages to cast with their voice, and Professor Rumblewick’s clear voice rings down the whole corridor (new) |
| Hall: Infirmary | Families just home from an Expedition rest here first. A Moss Muffin from her settles them, and they move to their home | Ask, Story | Margot cures Dragon-Blight with moss and sap |
| Hall: Staff Room | The cork board lists every lesson open now and what each professor is waiting for. Their chatter gives hints | Show | The one place to see what every professor needs (*new*) |
| Hall: Upper Landing | The region map: four regions and their gates, lit as each opens, with what the next gate needs | Show | The Academy is one region of a larger world |
| Hall: Relicology Classroom | Trophy cases hold the keepsakes she wins in battles, rescues and regions. Professor Reedsong tells the story of each | Show | Relicology studies the runes of the old Dragon War; an elephant never forgets (*new*) |
| Hall: Aurora Magic Classroom | Lesson: Frost Lumari can then be invited at the Observatory | Lesson | The Aurora Clan guards the sealed Dragon Ridge in the north |
| Hall: Archives | The Family Ledger: every family and dorm with the names she gave, when they came home and where they live | Show | Gregory once searched these ledgers for his parents |
| Hall: Headmistress’s Study | Lesson, second part: Olivia teaches the Word of TRUTH | Lesson, Story | “You must always tell yourself the Truth first, Floppy” |
| Senior Dorm: Front Hall | Senior students ask for things from the newer regions | Ask | The big students wait for a home of their own |
| Senior Dorm: Common Room | Seniors’ wishes, which need materials from the Forest and the beach | Ask | (*new*) |
| Senior Dorm: Bedrooms | Granted wishes appear in their rooms | Show | (*new*) |
| Mill: Millstone Room | Turns Moonwheat into flour | Job | It will turn again one day |
| Mill: Flour Loft | Shows how much flour she has; the miller asks for sacks | Show, Ask | (*new*) |
| Alchemy Shop: Shop | Makes the treats she packs for battles | Job | Something will bubble in the cauldrons one day |
| Alchemy Shop: Brewing Room | Learns new treat recipes | Make | (*new*) |
| Owl Post: Sorting Room | Letters with wishes, and quick travel between regions | Job | The owls carry big parcels again |
| Lumari Meadow: Lumari Barn | Picks which Lumari help in the fields | Job | Lumari helpers work the Farmland |
| Floppy’s Cottage (3 rooms) | Decorating, and later outfits | Job | Already built |

**What the lessons teach**

The Hall’s lessons hand her things the game already has but she can’t reach: the roadmap lists “Floppy’s three battle skills: a way to learn them” as missing, and Frost Lumari as built but not met. Prices are first guesses for the data files.

| Where | Teacher | She brings | She learns, for good |
| --- | --- | --- | --- |
| Training Hall (I3) | Commander India | 20 Bricks, 2 Stomp Stones | Bunny Hop: Floppy runs faster in battles |
| Engineering Lab (I5) | Professor Brassfeather | 2 Glow Gear | Twinkle Twins: a second star helper |
| Philology Classroom (I5), then the Headmistress’s Study (I6) | Professor Rumblewick, then Olivia | 3 Star Sap, then nothing: Olivia asks only that she tells the truth | Word of TRUTH: the big ring of light |
| Aurora Magic Classroom (I6) | Professor Frostwing | 3 Glow Moss, 2 Dino Pebbles | Frost Lumari can be invited at the Observatory |
| Bio-Arcana Classroom (I2, with U1) | Professor Hartwood | Part of U1’s sunroof wish | Moon-berries to grow |

The three lost tactics come later, each as a chapter’s Quest Book page: the Tuning-Fork Chime (Philology and Mathematica, chapter 2), Slip-stones (Training Hall and Bio-Arcana, chapter 3) and Mirror Wards (Engineering Lab, chapter 4). Sunbeam Lumari stays for a later lesson.

**Saving.** Lessons use the wish engine (U1) and the `skills` list the save already has. A family resting in the Infirmary and a lesson heard are ids in `asked`. Show rooms only read the save. So the save version still changes only with U1.

## The reward loop

Every action she takes should leave a mark she can see and come back to. Today a building has two states, cracked and mended, and an order moves a number but changes nothing in the town. The reward loop fixes that inside the buildings, where the friends now live.

```mermaid
flowchart LR
  A["Walk the Academy and the rooms"] --> B["Pick up finds and harvests"]
  B --> C["Bring them to a friend's wish, a few at a time"]
  C --> D["The Cakeys build, or the friend teaches"]
  D --> E["The room changes for good, and the friend says thank you"]
  E --> F["Something new: a recipe, a crop, a skill, a keepsake"]
  F --> G["New wishes and orders ask for the new things"]
  G --> A
```

It borrows from games that have worked for years: Stardew Valley's bundles (each delivery repairs something you can see), Cozy Grove (one loop feeds another), Animal Crossing's Nook's Cranny (an upgrade brings more to choose from), Township (recipes a child can read: a tart is moon-berries and a muffin), A Short Hike (collectables that lead somewhere), and Stardew's pulsing icon for items a bundle needs. Locked decisions 7, 8, 9 and 25 hold: no deadlines, nothing withers, gifts stay given, nothing is earned while the game is closed.

### The wish engine (built in U1)

One rule set for every ask that takes a few gifts. It reuses the West Bridge's giving (`next_gift`, `give` and the give panel: a few at a time, stays given).

- **A wish is data:** `scripts/resources/wish_data.gd`, one `.tres` per wish under `project/data/wishes/`. Fields: `asker` (a person id), `where` (an interior id and a spot), `ask` (their line), `needs` (items and counts), `gifts` (any of: a building level, recipes, crops, a skill, a Lumari kind, a cottage piece to her tray, a room piece shown, a move of a building), `thanks` (their line), `next` (the next wish in a chain), `opens_after` (what must be true first, such as "badgers home" or another wish done).
- **Kinds that use it:** building upgrades (U1, Level 3), lessons (I2 with U1, I3, I5, I6), wish chains (I4), wishes to move a building (I4), and later the Senior Dorm's and families' wishes.
- **Saving:** a building's level is `tier` on its place (default 1). What she has given goes in one list keyed by wish id; a finished wish is `wish:<id>:done` in `asked`. A wish to move a building needs no gifts: it is granted when the building stands in the place it names. Lessons, chain steps and moves are just more data files, so no slice after U1 changes the save.
- **Where she meets it:** a star bubble over the building's door outside, and over the friend inside. A tap on the friend opens the give panel with the wish, a small picture of what it brings, and what is still needed.

### The features

| Feature | What she does | Where | Slice |
| --- | --- | --- | --- |
| Keepers' wishes | Mushy wants a big oven, the Badgers a sunroof. She brings what they need; the building grows outside and inside and opens new recipes and a crop | Café counter, Glass Hall | U1 |
| "Needed" glow | Items an open wish needs pulse in her basket and over the bed or building that makes them | Everywhere | U1 |
| Big build scene | The last gift brings the Cakeys and the scaffolding (`art/academy/buildings/scaffolding.webp`) for 10 seconds while the game is open, then dust and confetti | Outside | U1 |
| Thank-you moment | The friend thanks her where they stand, hearts rise, and the room's piece has changed for good: Mushy beside his four-legged oven | The asker's room | U1, then every wish |
| "New!" card | Anything new arrives gift-wrapped with a ribbon, and opens with a tap | Everywhere | U1 (card), W2 (wrap) |
| Golden harvest | Now and then a pot comes up golden and gives double. Nothing is lost when it doesn't | Glass Hall tables, garden beds | I2 |
| Finds | Sparkly finds lie about the Academy and in rooms; she walks over to pick them up; they come back while she plays; now and then a golden one | Academy map, one or two spots per room | W2 |
| The Pantry | A Book page of every item she has found, made or grown, with outlines of the ones still to find | The pantry cupboard in the Café kitchen | W2 |
| Wish chains | Six friends each have three linked wishes; the last brings a keepsake for Floppy's Cottage | Dorm Common Rooms, Café, Glass Hall | I4 |
| Wishes to move a building | A link in a chain: "Can our dorm stand by the garden?" Moving it there grants it | Outside | I4 |
| Keepsakes | Each finished chain sends a keepsake to her cottage tray; I6's trophy case shows them too | Cottage, Relicology | I4, I6 |
| More recipes | Two in U1; the Upper Stacks' recipe books open one more each chapter | Café, Upper Stacks | U1, I7 |
| Level 3 | A second wish per building, another piece inside, a fourth painting outside | Each building | L3 |
| Lumari helpers | Lumari from the Meadow pick what is ripe nearby while the game is open | Lumari Barn | With the Barn's job |

**Finds** (W2): a fallen star twig, a glowcap, a soft feather, a polished river pebble and a clover leaf, each a small picture with a sparkle. Up to six lie on the Academy's open region at once, at spots in the map's data, and each building's map lists one or two find spots of its own (glowcaps under the Glass Hall's tables, a feather on the Owl Post's perch later). A picked spot fills again after a few minutes of play. About one find in fifteen is golden and counts double. Finds go in her basket like any item, and wishes and orders can ask for them once she has found one.

**The Pantry** (W2): the Lumari Book's page code with a page for items. Each item she has had shows in colour with its name; the rest show as soft outlines with a hint of where they come from ("From the Greenhouse sunroof"). An item seen for the first time is `seen:<id>` in `asked`, so the page saves nothing new.

**Thank-you moments:** no friend walks across the map. The keeper is already inside, beside the thing that changed. The room reads the building's `tier` or the finished wish and swaps the piece: the Kitchen's bread oven becomes `cafe-oven-big`, the Glass Hall gets its sunroof and two more growing tables, a student's gift appears in their Bedroom.

### The wish chains (I4)

Six chains of three wishes. Each step opens once the one before is granted and what it needs exists in her game. Gifts to students appear in their Bedroom; gifts to Mushy and the Badgers appear in their rooms. Lines are defaults to tune in the brief.

| Friend | Chain | Wish 1 | Wish 2 | Wish 3 | Keepsake for the cottage |
| --- | --- | --- | --- | --- | --- |
| **Selmeena**, red fox, Student Dorm | Making things right | A Moon-berry Tart to say sorry to Sydney; it waits on the Great Hall's high table | Move the Student Dorm beside the garden beds, "so I can help things grow" | A Wolf Clan banner: 3 Thorn Timber, 2 Glow Moss, 1 feather. It hangs in the Entrance Hall | Fox-fire Lantern |
| **Pip**, mouse, Student Dorm | A reading nook | 3 glowcaps for a reading light (the star lamp appears by Pip's bed) | 2 Star Sap Tea for late reading | 1 Glow Gear and 10 Bricks for a little bookshelf | Book Nook Shelf |
| **Saffron**, pale fox, Second Dorm | Watching the stars | 2 feathers and 1 Glow Gear for a wind chime | 2 fallen star twigs and 1 Star Sap for a star mobile | 2 Dino Pebbles, which stay warm, for nights at the telescope | Star Mobile |
| **Nutmeg**, mouse, Second Dorm | A midnight feast | 2 moon-berries to try an old recipe | Move the Second Dorm beside Mushy's Café | 1 Moon-berry Tart and 1 Star Sap Tea for a feast in the Common Room | Cake Stand |
| **Mushy**, the Café | A kitchen for everyone | Move the Café beside the Greenhouse: "moon-berries straight through the back door!" | 4 Glow Moss and 2 glowcaps for glow soup | 3 Moss Muffins for the Cakeys' birthday | Mushroom Tea Set |
| **The Badgers**, the Glass Hall | A garden like the Hollow's | 2 Stomp Stones for a garden wall | 6 moon-berries for jam | 2 Thorn Timber and 1 Glow Gear for Tansy's swing (it hangs in the Glass Hall) | Badger Stone Planter |

Mushy's and the Badgers' chains open after their U1 wishes. Selmeena's and Pip's open once the Student Dorm is mended, Saffron's and Nutmeg's once the Second Dorm is. A move wish is granted as soon as the building stands in the place it names, wherever she drags it from; moving it away later takes nothing back (decision 9).

## Slice order

Each step is one slice and one pull request. The order builds the shared map code on the small Café, then the Greenhouse, because those two are what U1 upgrades; it puts the wish engine before every slice that uses it, and finds before the big Hall because they need no Hall code and are her second favourite thing.

| Step | Slice | What she gets | Size | Needs first | New art | Save |
| --- | --- | --- | --- | --- | --- | --- |
| **I1**, built | The way in, and Mushy's Café | Walks into the Café, finds Mushy at his counter for muffins, goes through to the kitchen; friends with an open order sit at the tables | Done (PR 73) | | 10, painted | None |
| **F5b, F5c** (built, PRs 75 and 76) | Sydney mends, aimed spells, three heroes on Clover Path | As in those pull requests | One session | F5a (built) | None | 16 to 17 |
| **I2** | The Greenhouse, with golden harvests | Walks the long Glass Hall, tends Glow Moss on its tables, meets the Bio-Arcana class; now and then a pot comes up golden and gives double | M | I1 | 17 | None |
| **U1** | Keepers' wishes: the wish engine | Mushy and the Badgers wish; needed items glow; the Cakeys build; she walks in to see the big oven and the sunroof; Mushy thanks her beside it; a "New!" card for Star Sap Tea, Moon-berry Tart and moon-berries | L | I1, I2 | 5 outside + 2 inside | +1 |
| **W2** | Finds and the Pantry | Sparkly finds on the map and in the Café and Greenhouse, a golden one now and then, gift-wrapped first finds, and the Pantry page from the Café's pantry cupboard | M | U1 | 8 | None |
| **I3** | Academy Hall, ground floor | Finds Olivia and the Quest Book inside, eats in the Great Hall, learns Bunny Hop in the Training Hall. Stairs, lessons and the stone look | L | I1, U1 | 27 | None |
| **I4** | The Student Dorms, with wish chains | Both dorms with their Common Rooms and Bedrooms; six wish chains, three with a move; gifts appear in the rooms; six keepsakes arrive for Floppy's Cottage; the Wolf Clan banner hangs | L | I3, W2 | 17 | None |
| **I5** | Academy Hall, first floor | Climbs the grand stair to three classrooms, the Infirmary and the Staff Room, each with its professor, and learns Twinkle Twins | L | I3 | 34 | None |
| **I6** | Academy Hall, second floor and tower | Finds Relicology (its trophy case shows her keepsakes), Aurora Magic and the Archives, and climbs to the Headmistress's Study for the Word of TRUTH; opens Frost Lumari | M | I5 | 26 | None |
| **I7** | Sydney's Workshop and Library, with recipe books | Visits Sydney at her bench, the Reading Room with the book of lost tactics, and the Upper Stacks, where a recipe book opens a new recipe each chapter | M | I3 | 18 | None |
| **I8** | Star Observatory | Climbs the tower from the Lumari Book to the telescope dome | S | I3 | 8 | None |
| **L3** | Level 3, a building at a time | A second wish per building; another piece inside; a fourth painting outside | S each | U1 | 2 per building | None |
| Later | Senior Dorm, Mill, Alchemy Shop, Owl Post, Lumari Meadow | Each one's inside, in the slice that gives it a job. The Lumari Barn brings Lumari helpers | S each | That job's slice | 27 + helpers | That slice's |

**Until a building's interior lands,** its door works as it does today. After I8 every building she can mend has an inside, and the later five keep the rule because they can't be mended before their slice.

**Saving across slices:** check `SaveManager.SAVE_VERSION` on `main` when a slice starts; only U1 bumps it (17 to 18). Interiors are data, a first hello is an id in `asked`, a lesson heard or a family settled is an id in `asked`, keepsakes land in the cottage's `tray`, and Show rooms only read the save.

## U1, Keepers' wishes: the wish engine

Written in the shape of `docs/CURRENT_SLICE.md`, ready to copy in once F5b and I2 have merged. Check the line numbers against `main` then; I2 will have moved some.

```markdown
# Current slice: Keepers' wishes, the wish engine (U1)

Status: agreed by the owner on 2026-12-31 (all defaults). Starts once F5b and I2 have merged.
Roadmap step: U1 of docs/plans/2026-12-31-interiors-and-reward-loop.md. One slice, one pull request.
Art: 5 outside (the Café and the Greenhouse at level 2, and icons for Star Sap Tea, moon-berries and Moon-berry Tart) and 2 inside (cafe-oven-big, wall-glass-hall-sunroof). Requests U1-1 to U1-3.

## Goal
Once the Badgers are home, Mushy and the Badgers each make a wish for their building. She brings
what they ask for a few at a time, the Cakeys build, and the building grows outside and inside:
Mushy's Café gets a big oven and two new recipes, and the Greenhouse gets a sunroof and a second
crop, moon-berries. It is built as the one wish engine every later slice uses for lessons, wish
chains and wishes to move a building.

## What she does
- A star bubble appears over the Café's door once the Badgers are home.
- Inside, Mushy has a star bubble too. A tap: "My oven has stood on three legs since the Dragon!
  Can we build a BIG one?" The give panel shows the wish, a picture of the Café at level 2, and what
  it needs: 30 Bricks, 6 Glow Moss, 3 Star Sap, 2 Stomp Stones.
- She gives a few at a time, as at the West Bridge. Everything stays given, with no deadline.
  Items the wish still needs glow in her basket and over the bed or building that makes them.
- The last gift brings the Cakeys and the scaffolding outside for 10 seconds while the game is open,
  then dust and confetti, the new painting, and a small star by the door.
- A "New!" card shows Star Sap Tea and Moon-berry Tart, gift-wrapped, opened with a tap.
- Inside, the Kitchen's bread oven is now the big oven, and Mushy thanks her beside it, with hearts.
- The Café's Make panel has Star Sap Tea (2 Star Sap, 25 s) and Moon-berry Tart (2 moon-berries and
  a Moss Muffin, 40 s), and one more place in its queue. The tart is pale with "Needs moon-berries
  from the Greenhouse sunroof" until she has them.
- The Greenhouse works the same way: the Badgers in the Glass Hall wish for a sunroof (40 Bricks,
  6 Glow Moss, 2 Thorn Timber, 2 Stomp Stones). Once built, sunlight falls on two more growing
  tables, each pot asks Glow Moss or moon-berries (45 s, 3 a pot), and every harvest is one bigger.
  Professor Hartwood's lesson in the Bio-Arcana Classroom is how the moon-berries are learned.
- Orders start asking for Star Sap Tea, moon-berries and Moon-berry Tart, with reasons, and pay more.

## Fits the game
- Pillar 1, "The Academy is my place": she sees her buildings grow because of what she brought.
  Loop step: build, then unlock. Takes Stomp Stones and Thorn Timber from Forays and crops from the
  beds; gives new items for orders and a bigger harvest. Chapter 1, after the Badgers come home.
  Not a Quest Book task.
- Locked decisions 7, 8, 9, 21 (upgraded buildings still move) and 25. None change.

## Files
Paths are under project/.
1. scripts/resources/wish_data.gd, new: asker, where (interior id and spot), ask, needs, gifts
   (tier, recipes, crops, skill, kind, cottage piece, room piece, move_to), thanks, next, opens_after.
2. data/wishes/cafe_2.tres and greenhouse_2.tres, new. data/buildings/cafe.tres and
   greenhouse.tres, edit (a third frame).
3. data/items/star_sap_tea.tres, moon_berry.tres, moon_berry_tart.tres, new, with reasons for every
   friend and the Badgers. data/recipes/star_sap_tea.tres and moon_berry_tart.tres, new.
4. scripts/academy/academy.gd, edit: tier on Spot; one wishes list keyed by wish id; has_wish,
   next_wish_gift, give_wish, grant; a chosen crop per growing pot; save and load. Reuse next_gift
   (555) and give (566) rather than copy them: a mended bridge's given is never touched.
5. scripts/interior_world.gd, edit: the keeper's star bubble and give panel indoors; pieces that
   swap by tier (the bread oven to cafe-oven-big; the Glass Hall's sunroof wall and two tables);
   the thank-you with hearts where the asker stands.
6. scripts/ui/give_panel.gd, edit: works for any wish. scripts/ui/make_panel.gd, edit: recipes that
   need a tier, and a pale card with what opens them.
7. scripts/academy_world.gd, edit: the star bubble on the door, the third frame, the build scene
   (art/academy/buildings/scaffolding.webp), the "New!" card, the needed glow.
8. scripts/autoload/save_manager.gd and older_saves.gd, edit. tests/tests.gd, edit.
9. tools/make_painted_art.py, edit: the two third frames, three icons and two inside pieces.

## What to know
- Every later ask that takes gifts is a WishData: lessons (I3, I5, I6), wish chains and moves (I4).
  Keep the engine free of Café or Greenhouse special cases; those two are data.
- One open wish per asker at a time. Level 3 is out of scope, but the data allows a next wish.
- The third frame sits beside cracked and built, so moving, shadows and window glow keep working.
  The window glow rects may need a second set for frame 3.
- Moon-berries are an ItemData with grow numbers in the wish's gifts, not in code.
- Orders ask for new items only once she can make or grow them (_is_wanted).

## Out of scope
Level 3. Other buildings. Finds, the Pantry, golden finds (W2). Wish chains and moves (I4).
Quest Book changes. New sounds. Lumari helpers.

## Saving
Version up by one from main (18 if F5b took 17). New keys: tier per place (default 1), one wishes
list keyed by wish id (default empty), crop per growing pot (default its old crop). A finished wish
is wish:<id>:done in asked. Tests load an older save with the Café and Greenhouse built and
something growing, and it plays on unchanged.

## Done means
- [ ] Before the Badgers are home: no star bubbles, nothing changes.
- [ ] After: a star bubble on the Café's door and over Mushy inside; the Greenhouse's once it stands.
- [ ] The give panel shows the wish, a picture of level 2 and what is still needed; each tap gives a
      few; closing the game keeps every gift.
- [ ] Items an open wish needs glow in her basket and over where they come from.
- [ ] The last gift brings the Cakeys and the scaffolding; then the new painting outside, the
      "New!" card, and inside the new piece with the keeper's thank-you.
- [ ] The Café makes Star Sap Tea and Moon-berry Tart, with a fourth queue place; the tart is pale
      until she has moon-berries.
- [ ] Greenhouse pots let her pick Glow Moss or moon-berries; harvests are one bigger; its battle
      light is unchanged.
- [ ] Orders ask for the new items only once she can get them, with a reason on every card.
- [ ] An upgraded building moves with its tier, queue and what is growing, and keeps its inside.
- [ ] Save version up with a migration and old-save tests; nothing earned while closed.
- [ ] Picture memory at the Academy within 10 MB of today. Taps at least 64 x 64. Offline.
      Project check and tests pass, with new tests for wishes, upgrades, recipes, crop choice and saving.
```

**Build prompt**, to paste into a coding session once the slice is agreed and its art is in `art/`:

```text
Read CLAUDE.md, then docs/CURRENT_SLICE.md (Keepers' wishes, the wish engine, U1), and only the files it lists. Build it as one pull request from main once F5b and I2 have merged. Build one wish engine on the West Bridge's giving rules that any person in any room can use; the Café and the Greenhouse are its first two wishes, as data. Bump the save version by one from main, with a migration and an old-save test. Don't edit ROADMAP.md. Finish with screenshots of the Café outside and its Kitchen inside, before and after, and 3 to 6 iPad steps covering touch, saving and offline.
```

### W2, Finds and the Pantry, in short

The planning session writes its brief once U1 has merged. What it holds: five find pictures with a sparkle; find spots as data in the Academy's map and in each interior's map; spots that fill again after a few minutes of play; one in about fifteen golden (the game's gold shimmer), counting double; first finds gift-wrapped with the "New!" card; the Pantry page from the Café's pantry cupboard, built on the Lumari Book's page code, with outlines and "where from" hints; `seen:<id>` in `asked`. No save change.

### Golden harvests in I2

I2 already moves the Greenhouse's job onto its tables indoors. Add: when a pot is picked, about one in ten comes up golden (shimmer drawn by the game) and gives double; the number lives in `data/academy/academy.tres`. Garden beds outside use the same rule. Nothing is saved.

### I4's wish chains

I4's brief adds the six chains above as WishData files, three move wishes (`move_to` with a target block or neighbour), the Bedroom pieces that appear when a student's wish is granted, the Wolf Clan banner in the Entrance Hall, and six keepsakes sent to the cottage's `tray`. No save change.

## Art list

223 new paintings in all: 198 for the interiors (171 for I1 to I8 and 27 for the five later buildings), 2 inside pieces U1 adds, and 23 for the reward loop (below). Reusing more than 20 cottage pieces and every character painting already in `art/academy/people/` keeps it to that.

**Where they go,** following the repo’s rules (`docs/painted-art.md`):

- Cut-outs: `art/interiors/<building>/<name>.webp`, and pieces more than one building uses in `art/interiors/shared/`. The paintings as they came: `art/originals/interiors-<slice>/`.
- Packed by `tools/make_painted_art.py` into `project/assets/painted/interiors/`, drawn at the Academy’s scale, unlike `home/`. Each piece gets a data file in `project/data/interiors/pieces/<id>.tres`, with `_` where the file name has `-`.
- People: `art/academy/people/<id>-stand.webp`, `-blink`, `-wave`, `-talk`, `-act-1` and `-act-2` (six since 2026-12-31; the game plays the first three until the others get their code), painted about 600 x 1,370 like Olivia, standing about 300 tall at the Academy’s scale.
- Walls are painted faces seen square on, 4 tiles tall, that repeat seamlessly left to right; the game cuts them into tile-wide pieces. Floors are seen from straight above and repeat on all four sides, like the Academy’s grounds. No shell pieces are needed: past the walls is black.
- Sizes are squares (wide x deep for what stands or lies, wide x high for what hangs) and pixels on the cottage’s screen, as in the decorating plan. On the map one square is 1.5 tiles, so every piece keeps its size next to Floppy.

**I1, the way in and Mushy’s Café: 10, painted and merged (PR 73).** Folder `art/interiors/cafe/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-cafe-dining` | wall | 896 x 270, repeats |
| `floor-cafe-dining` | floor | 896 x 384, repeats |
| `cafe-counter` | 4 x 1, stands | 254 x 150 |
| `pastry-case` | 2 x 1, stands | 124 x 130 |
| `menu-board` | 2 x 2, hangs | 124 x 120 |
| `mushroom-lamp` | 1 x 1, hangs | 60 x 90 |
| `flour-sacks` | 2 x 1, stands | 124 x 90 |
| `mushy-hamper` | 2 x 1, stands | 124 x 100 |
| `shared/door-back-timber` | 2 x 3, hangs | 128 x 200 |
| floor-terracotta-top (the kitchen’s tiles, seen from above) | floor | repeats |

**I2, the Greenhouse: 20.** Folder `art/interiors/greenhouse/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-glass-hall` | wall | 896 x 270, repeats |
| `floor-flagstone` | floor | 896 x 384, repeats |
| `growing-table` (its three pots empty; the game draws what grows) | 3 x 1, stands | 190 x 110 |
| `potting-bench` | 2 x 1, stands | 124 x 120 |
| `seed-drawers` | 2 x 1, stands | 124 x 130 |
| `hanging-basket` | 1 x 1, hangs | 60 x 90 |
| `watering-can` | 1 x 1, stands | 60 x 60 |
| `wall-bio-arcana` | wall | 896 x 270, repeats |
| `shared/teacher-desk` | 3 x 1, stands | 190 x 120 |
| `shared/student-desk` | 2 x 1, stands | 124 x 100 |
| `shared/chalkboard` | 3 x 2, hangs | 186 x 120 |
| `mushroom-terrarium` | 2 x 1, stands | 124 x 110 |
| `root-chart` | 2 x 2, hangs | 124 x 120 |
| `shared/door-back-glass` | 2 x 3, hangs | 128 x 170, so it fits a wall 4 tiles tall |
| `prof-bio-arcana` stand, blink, wave, talk, act-1, act-2 | person | 6 poses |

**I3, Academy Hall ground floor: 30.** Folder `art/interiors/hall/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `shared/door-back-stone` | 2 x 3, hangs | 128 x 200 |
| `shared/stairs-up-stone` | 4 x 1, stands | 254 x 300 |
| `shared/stairs-down-stone` | 3 x 1, lies | 190 x 90 |
| `wall-hall-stone`, `floor-hall-flagstone` | wall, floor | repeat |
| `quest-lectern` | 2 x 1, stands | 124 x 150 |
| `banner-lioness`, `-bear`, `-raven`, `-stag`, `-wolf` (hidden until Selmeena’s chain is done) | 1 x 3, hang | 60 x 190 each |
| `chandelier` | 3 x 1, hangs | 190 x 120 |
| `rope-barrier` | 3 x 1, stands | 190 x 90 |
| `wall-great-hall` | wall | repeats |
| `long-table` (with its benches) | 6 x 1, stands | 380 x 110 |
| `high-table` | 5 x 1, stands | 318 x 120 |
| `window-arched` | 2 x 3, hangs | 124 x 200 |
| `floating-candles` | 3 x 1, hangs | 190 x 80 |
| `great-hearth` | 4 x 1, stands | 254 x 200 |
| `wall-training`, `floor-training-boards` | wall, floor | repeat |
| `practice-mat` | 3 x 2, lies | 190 x 110 |
| `balance-beam` | 4 x 1, stands | 254 x 80 |
| `breathing-chimes` | 2 x 1, stands | 124 x 170 |
| `prof-kinetic` stand, blink, wave, talk, act-1, act-2 | person | 6 poses |

**I4, the Student Dorms and the wish chains: 17.** Folder `art/interiors/dorm/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `shared/stairs-up-timber` | 3 x 1, stands | 190 x 260 |
| `shared/stairs-down-timber` | 3 x 1, lies | 190 x 90 |
| `wall-dorm-common`, `wall-dorm-bedroom` | walls | repeat |
| `wall-dorm2-common`, `wall-dorm2-bedroom` | walls | repeat |
| `student-bed` | 2 x 1, stands | 124 x 120 |
| `name-pennant` (blank: the game writes the name) | 2 x 1, hangs | 124 x 70 |
| `coat-pegs` | 3 x 1, hangs | 190 x 90 |
| floor-dorm-planks (seen from above) | floor | repeats |

Added for the wish chains: six keepsakes for the cottage, painted at the cottage’s scale in `art/home/` like the decorating pieces: `fox-fire-lantern` (1 x 1, stands), `book-nook-shelf` (2 x 1, stands), `star-mobile` (1 x 1, hangs), `cake-stand` (1 x 1, stands), `mushroom-tea-set` (1 x 1, stands), `badger-stone-planter` (1 x 1, stands); and `tansys-swing` (2 x 2, hangs) for the Glass Hall in `art/interiors/greenhouse/`. Students’ Bedroom gifts reuse cottage pieces (star lamp, teacup shelf, bookshelf). The trophy case in I6 shows the keepsakes small, from the same pictures.

**I5, Academy Hall first floor: 46.** Folder `art/interiors/hall/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-landing`, `floor-landing-runner` | wall, floor | repeat |
| `landscape-paintings` | 3 x 2, hangs | 186 x 120 |
| `stone-bench` | 2 x 1, stands | 124 x 70 |
| `wall-mathematica` | wall | repeats |
| `scroll-rack` | 2 x 1, stands | 124 x 140 |
| `big-abacus` | 2 x 1, stands | 124 x 120 |
| `wall-engineering` | wall | repeats |
| `prism-bench` | 3 x 1, stands | 190 x 120 |
| `hologram-lens` | 1 x 1, stands | 60 x 110 |
| `clockwork-bird` | 1 x 1, hangs | 60 x 60 |
| `wall-philology` | wall | repeats |
| `rune-stones` | 2 x 1, stands | 124 x 80 |
| `tuning-bells` | 2 x 1, stands | 124 x 150 |
| `wall-staff-room` | wall | repeats |
| `tea-trolley` | 2 x 1, stands | 124 x 100 |
| `cork-board` | 2 x 2, hangs | 124 x 120 |
| `wall-infirmary`, `floor-infirmary-tiles` | wall, floor | repeat |
| `infirmary-bed` | 3 x 1, stands | 190 x 110 |
| `remedy-shelf` | 2 x 1, stands | 124 x 170 |
| `prof-mathematica`, `prof-engineering`, `prof-philology`, `healer` | people | 6 poses each, 24 |

Added for the portraits on the Classroom Landing: `portrait-frame` (1 x 2, hangs, 60 x 120), an empty oval frame the game fills with each resident’s picture.

**I6, Academy Hall second floor and tower: 32.** Folder `art/interiors/hall/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `shared/stairs-spiral-stone` | 2 x 1, stands | 124 x 300 |
| `wall-relicology` | wall | repeats |
| `artifact-case` | 2 x 1, stands | 124 x 150 |
| `map-verdantis` (no words) | 3 x 2, hangs | 186 x 120 |
| `hourglass-stand` | 1 x 1, stands | 60 x 110 |
| `wall-aurora` | wall | repeats |
| `frost-crystal-stand` | 1 x 1, stands | 60 x 130 |
| `aurora-window` | 3 x 2, hangs | 186 x 120 |
| `wall-archives` | wall | repeats |
| `ledger-shelves` | 2 x 1, stands | 124 x 190 |
| `scroll-pigeonholes` | 3 x 2, hangs | 186 x 120 |
| `card-drawers` | 2 x 1, stands | 124 x 110 |
| `wall-study`, `floor-study-parquet` | wall, floor | repeat |
| `headmistress-desk` | 3 x 1, stands | 190 x 120 |
| `easel` | 2 x 1, stands | 124 x 170 |
| `tower-window` | 3 x 3, hangs | 186 x 186 |
| `glass-bookcase` | 2 x 1, stands | 124 x 190 |
| `prof-relicology`, `prof-aurora` | people | 6 poses each, 12 |

Added for the Show rooms: `region-map` (4 x 2, hangs, 254 x 120), with the four regions painted as separate areas the game can light, and `trophy-case` (2 x 1, stands, 124 x 170), with empty shelves for her keepsakes.

**I7, Sydney’s Workshop and Library: 18.** Folder `art/interiors/library/`. Stone stairs from I3. Two of them are icons for the recipes the Upper Stacks’ books open, named in I7’s brief.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-workshop`, `floor-workshop-boards` | wall, floor | repeat |
| `gear-bench` | 4 x 1, stands | 254 x 130 |
| `prism-stand` | 1 x 1, stands | 60 x 130 |
| `little-golem` | 2 x 1, stands | 124 x 120 |
| `tool-wall` | 3 x 2, hangs | 186 x 120 |
| `gear-crates` | 2 x 1, stands | 124 x 90 |
| `lens-shelf` | 2 x 1, hangs | 124 x 60 |
| `wall-library-panels`, `floor-library-carpet` | wall, floor | repeat |
| `library-shelf` | 2 x 1, stands | 124 x 230 |
| `reading-table` | 4 x 1, stands | 254 x 100 |
| `library-ladder` | 1 x 1, stands | 60 x 220 |
| `tactics-lectern` | 2 x 1, stands | 124 x 150 |
| `globe` | 1 x 1, stands | 60 x 110 |
| `map-chest` | 2 x 1, stands | 124 x 80 |

**I8, Star Observatory: 8.** Folder `art/interiors/observatory/`. Stone stairs from I3.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-observatory`, `wall-dome` | walls | repeat |
| `floor-star-mosaic` | floor | repeats |
| `lumari-book-stand` | 2 x 1, stands | 124 x 140 |
| `star-chart` | 2 x 2, hangs | 124 x 120 |
| `orrery` | 2 x 1, stands | 124 x 150 |
| `chart-table` | 3 x 1, stands | 190 x 100 |
| `big-telescope` | 4 x 1, stands | 254 x 240 |

**Later, with each building’s job: 27.**

| Building | Pictures |
| --- | --- |
| Senior Dorm (6) | `wall-senior-hall`, `wall-senior-common`, `wall-senior-bedroom`, `senior-bed` 3 x 1, `trophy-shelf` 2 x 1, `clan-crest` 2 x 2 hangs |
| Moonwheat Mill (5) | `wall-mill`, `floor-mill-boards`, `millstone` 4 x 1, `grain-chute` 2 x 1, `wheel-window` 3 x 2 hangs |
| Alchemy Shop (7) | `wall-alchemy`, `floor-alchemy-tiles`, `alchemy-counter` 4 x 1, `cauldron` 2 x 1, `potion-shelf` 2 x 1, `herb-jars` 2 x 1 hangs, `brew-table` 3 x 1 |
| Owl Post (5) | `wall-owl-post`, `parcel-counter` 4 x 1, `owl-perches` 3 x 1, `letter-pigeonholes` 3 x 2 hangs, `parcel-pile` 2 x 1 |
| Lumari Meadow (4) | `wall-lumari-barn`, `floor-straw`, `lumari-nests` 3 x 1 lies, `hay-bales` 2 x 1 |

**Added to U1: 2.** `art/interiors/cafe/cafe-oven-big` (3 x 1, 190 x 200) and `art/interiors/shared/wall-glass-hall-sunroof` (a wall face that repeats; the game draws the sunlight on the floor).

**The reward loop: 23.**

| Slice | Pictures | Where |
| --- | --- | --- |
| U1 (5) | `cafe-2` and `greenhouse-2`: each building whole, at level 2, as a third frame beside cracked and mended; icons `star-sap-tea`, `moon-berry`, `moon-berry-tart`. The level star reuses `art/academy/items/star-badge.webp`, and the build scene reuses `art/academy/buildings/scaffolding.webp` | `art/academy/buildings/`, `art/academy/items/` |
| W2 (8) | Five finds: `find-star-twig`, `find-glowcap`, `find-feather`, `find-river-pebble`, `find-clover`; a `find-sparkle`; `gift-wrap` and `new-ribbon` for the "New!" card. Golden finds and harvests are a shimmer the game draws | `art/academy/items/`, `art/academy/ui/` |
| I3 (1) | `banner-wolf`, counted in I3 above | `art/interiors/hall/` |
| I4 (7) | Six keepsakes and Tansy’s swing, counted in I4 above | `art/home/`, `art/interiors/greenhouse/` |
| I7 (2) | Two recipe icons, counted in I7 above | `art/academy/items/` |

## Gemini prompts

42 requests for I1 to I8, U1 and W2, each complete on its own, for the skill `gemini-pictures` or for you in Gemini. Paint one request first (I1-1) and lay it in the cottage room beside Floppy before painting the rest, as the decorating plan did. Attachments are paths in the repo. Prompts for the five later buildings get written in their own slices. Every request with a wall or a floor also attaches art/academy/ground/cobbles.webp, so Gemini sees how the Academy’s ground is viewed from above. Furniture stays square on, like the cottage’s pieces.

**I1, Mushy’s Café**, painted and merged in PR 73 (attach `art/academy/buildings/cafe.webp`, `art/home/starter-bed.webp`, `art/home/wardrobe-chest.webp`)

```text
I1-1. Paint four separate pieces of furniture for the inside of a cosy mushroom chef's café, matching the attached café building and bed: (1) a long wooden café counter with a cake dome and a little brass bell, 4 squares wide; (2) a glass-fronted pastry case with muffins and tarts; (3) a menu board that hangs on a wall, with a carved frame and a blank board, no writing; (4) a hanging lamp shaped like a small red-and-white mushroom cap. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. Carved wood with small round knobs, like the bed. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I1-2. Paint three separate pieces for the inside of a cosy mushroom chef's café, matching the attached building and bed: (1) three plump flour sacks leaning together; (2) a large insulated leather culinary hamper with brass buckles and a lid open a crack, big enough for two small cakes to ride in; (3) a closed wooden back door with a rounded top, set in a plaster wall, 2 squares wide and 3 high. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I1-3. Paint three textures for the inside of a cosy café in a storybook game whose maps are seen from above, like the attached Academy ground. (1) A wall face seen square on: warm buttery plaster with a faint pattern of tiny mushrooms and leaves, a low wooden skirting board along the bottom and a plain wooden top edge, 2048 x 1024 pixels. (2) A floor seen from straight above: warm wooden boards with a soft checker of lighter and darker planks, 2048 x 2048 pixels. (3) A floor seen from straight above: warm terracotta tiles, 2048 x 2048 pixels. The wall must join seamlessly when repeated side by side, and each floor on all four sides. Each fills its whole picture with no frame. Pale and calm, small patterns, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

**I2, the Greenhouse** (attach `art/academy/buildings/greenhouse-mended.webp`, `art/academy/ground/cobbles.webp`, `art/academy/ground/path.webp`, `art/academy/items/moss.webp`)

```text
I2-2. Paint three textures for a glasshouse and its classroom in a storybook game whose maps are seen from above, like the attached Academy ground, matching the attached greenhouse building. (1) A wall face seen square on: tall glass panes in white frames with soft green leaves beyond, a low stone base and a white iron top edge, 2048 x 1024 pixels. (2) A floor seen from straight above: worn pale flagstones with moss in the cracks, 2048 x 2048 pixels. (3) A classroom wall face seen square on: soft leaf-green plaster with a few pressed leaves, a low wooden skirting board and a plain top edge, 2048 x 1024 pixels. Walls must join seamlessly when repeated side by side, and the floor on all four sides. Each fills its whole picture with no frame. Pale and calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I2-3. Paint five separate pieces for the inside of a magical greenhouse: (1) a long wooden growing table with three wide clay pots standing on it in a row, evenly spaced, filled with dark soil and with nothing growing in them; (2) a potting bench with a trowel and stacked pots; (3) a chest of small wooden seed drawers with brass handles; (4) a hanging basket of trailing ferns; (5) a round copper watering can. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I2-4. Paint six separate pieces for a cosy magic-school classroom: (1) a teacher's wooden desk with a stack of books, 3 squares wide; (2) a small student desk with a bench seat; (3) a chalkboard in a wooden frame that hangs on a wall, blank with no writing; (4) a glass terrarium of small friendly mushrooms; (5) a hanging chart painted with roots and mushroom threads, no words; (6) a closed back door of white-painted iron and glass panes, 2 squares wide and 3 high. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. Carved wood with small round knobs. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I2-5. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) holding a small potted seedling low in both hands and looking down at it; (6) lifting the same pot up to the light beside the face and smiling at it. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind grown-up stag professor of plant magic at a woodland magic school, with gentle antlers, a long moss-green scholar's robe over trousers and a satchel of seedlings. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

(For I2-5 attach `art/academy/people/olivia-stand.webp` and `art/floppy/front-stand.webp`, as for every person below.)

**I3, Academy Hall ground floor** (attach `art/academy/buildings/hall.webp`, `art/academy/ground/cobbles.webp`, `art/academy/ground/path.webp`, `art/home/starter-bed.webp`)

```text
I3-2. Paint three separate pieces for inside a warm storybook castle, matching the attached Academy Hall: (1) a tall closed oak door with a rounded top and iron studs, set in pale stone, 2 squares wide and 3 high; (2) a wide grand staircase of pale stone with carved banisters, rising from the floor into the back wall, seen from the front; (3) stone steps going down through the floor with a little railing, seen from above. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-3. Paint five textures for the ground floor of a warm storybook castle in a game whose maps are seen from above, like the attached Academy ground, matching the attached Academy Hall. Walls are faces seen square on, 2048 x 1024 pixels, with a low skirting along the bottom and a plain top edge; floors are seen from straight above, 2048 x 2048 pixels. (1) An entrance wall of pale honey stone blocks. (2) A floor of large worn flagstones. (3) A dining-hall wall of pale stone with tall shallow arches. (4) A training-hall wall of warm wood panelling. (5) A floor of long pale wooden boards. Walls must join seamlessly when repeated side by side, and floors on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I3-4. Paint eight separate pieces for the entrance hall of a warm storybook castle: (1) a carved wooden lectern holding a big open book with blank pages; (2) five tall cloth banners that hang on a wall, each with one emblem and no words: a gold lioness on cream, a white bear on soft blue, a black raven on soft lilac, a stag on moss green, a grey wolf on deep berry red; (3) a round iron chandelier of warm candles; (4) two brass posts joined by a soft red rope. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-5. Paint five separate pieces for the great dining hall of a warm storybook castle: (1) a very long wooden dining table with benches on both sides, 6 squares wide; (2) a raised high table with carved chairs for the teachers; (3) a tall arched window with daylight, which hangs on a wall; (4) a row of tall candles floating in the air with warm flames; (5) a great stone fireplace with a low, friendly fire. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-6. Paint three separate pieces for a gentle movement-and-breathing class at a magic school: (1) a soft woven practice mat lying on the floor, seen from above; (2) a low wooden balance beam on two stands; (3) a wooden frame with a row of hanging brass chimes. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-7. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) breathing out, knees soft, both arms low and wide with the palms down, eyes lowered; (6) breathing in, standing tall, both arms raised in a wide circle overhead, chin up. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. Commander India, a calm and confident grown-up bunny who teaches movement and breathing at a woodland magic school: a fitted dawn-gold tunic and trousers with a short cape, soft boots, ears up. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

**I4, the Student Dorms** (attach `art/academy/buildings/dorm-mended.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`)

```text
I4-1. Paint five separate pieces for a cosy school dormitory, matching the attached dorm building and bed: (1) a wooden staircase with a banister rising into the back wall, seen from the front, 3 squares wide; (2) wooden steps going down through the floor with a little railing, seen from above; (3) a small carved wooden student bed with a patchwork quilt, its foot towards us; (4) a blank cloth pennant that hangs on a wall, with no writing; (5) a row of wooden coat pegs with a scarf and a satchel. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I4-2. Paint five textures for two cosy school dormitories in a storybook game whose maps are seen from above, like the attached Academy ground. Four wall faces seen square on, each 2048 x 1024 pixels with a low wooden skirting board and a plain top edge: (1) warm apricot plaster with tiny stars; (2) soft sky-blue stripes; (3) pale sage with small leaves; (4) soft lilac with tiny moons. (5) A floor seen from straight above: honey-coloured wooden planks, 2048 x 2048 pixels. Walls must join seamlessly when repeated side by side, and the floor on all four sides. Each fills its whole picture with no frame. Pale and calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

**I4, the wish chains** (attach `art/home/star-lamp.webp`, `art/home/teacup-shelf.webp`, `art/home/starter-bed.webp`, so the keepsakes match the cottage’s pieces)

```text
I4-3. Paint six separate small keepsakes for a cosy bunny's cottage, in the style of the attached cottage furniture: (1) a little lantern with a soft orange fox-fire glow inside and a fox-tail curl in its iron handle; (2) a low wooden bookshelf, 2 squares wide, with a round mouse-hole arch at one end and tiny books; (3) a hanging mobile of five small painted stars on threads; (4) a tiered cake stand with three little moon-berry cakes; (5) a tea set shaped like small red-and-white mushrooms on a tray; (6) a round stone planter carved with a badger paw print, with a little flowering plant. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. Carved wood with small round knobs, like the bed. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I4-4. Paint one piece for the inside of a magical greenhouse, matching the attached cottage furniture: a small wooden swing for a badger child, hanging from two green ropes wound with leaves and tiny flowers, 2 squares wide and 2 high, the ropes running up out of the top of the picture. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Flat pure magenta background (#FF00FF). PNG.
```

**I5, Academy Hall first floor** (attach `art/academy/buildings/hall.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`, `art/home/floor-warm-plank.webp`)

```text
I5-1. Paint five textures for the classroom floor of a warm storybook castle in a game whose maps are seen from above, like the attached Academy ground, matching the attached Academy Hall. Walls are faces seen square on, 2048 x 1024 pixels, with a low skirting along the bottom and a plain top edge; the floor is seen from straight above, 2048 x 2048 pixels. (1) A corridor wall of pale stone with soft panelling. (2) A corridor floor of flagstones with a woven runner along the middle. (3) A number-magic classroom wall of deep green panels. (4) A light-and-gears workshop wall of warm brick. (5) A word-magic classroom wall of parchment-coloured plaster with faint carved symbols that are not letters. Walls must join seamlessly when repeated side by side, and the floor on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I5-2. Paint three textures for a castle's staff room and infirmary in a game whose maps are seen from above, like the attached Academy ground, matching the attached Academy Hall. (1) A staff-room wall face seen square on: warm honey wood panelling, 2048 x 1024 pixels. (2) An infirmary wall face seen square on: soft white-green plaster, 2048 x 1024 pixels. (3) An infirmary floor seen from straight above: small pale green-and-cream tiles, 2048 x 2048 pixels. Walls have a low skirting along the bottom and a plain top edge, and must join seamlessly when repeated side by side; the floor joins on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I5-3. Paint five separate pieces for a castle corridor and a number-magic classroom: (1) a group of three small framed landscape paintings that hang together on a wall, with hills, a lake and a forest, no people; (2) a low stone bench; (3) a wooden rack of rolled scrolls; (4) a big wooden abacus on a stand with coloured beads; (5) an empty oval portrait frame that hangs on a wall, with a plain cream inside. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I5-4. Paint five separate pieces for two magic-school classrooms: (1) a workbench with prisms, lenses and small brass gears; (2) a brass lens on a tall stand; (3) a small clockwork bird made of brass and wood, perched on a wall bracket; (4) a low wooden tray of smooth carved rune stones; (5) a wooden stand of hanging bells in a row from big to small. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I5-5. Paint four separate pieces for a castle staff room and infirmary: (1) a wooden tea trolley with a teapot and cups; (2) a cork notice board that hangs on a wall, with blank paper notes and pins, no writing; (3) a white infirmary bed with a soft quilt, its foot towards us; (4) a tall shelf of glass jars of pale blue glowing moss and golden sap, with rolled bandages. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I5-6. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) holding the scroll open low in both hands and reading it, head bent; (6) holding the scroll up in one hand and pointing at it with the other, eyebrows raised. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind grown-up brown bear professor of number magic at a woodland magic school, with small round spectacles, a deep blue scholar's robe over trousers and a rolled scroll under one arm. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-7. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) holding the gear close to the eye and peering at it, head bent; (6) holding the gear up high in one wing to show it, chest out. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind grown-up raven professor of light and gears at a woodland magic school, with a leather apron over a charcoal robe, brass goggles pushed up and a small gear in one wing. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-8. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) holding the tuning fork out at arm's length, head tilted; (6) holding the tuning fork close to the ear, eyes half closed, listening. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind grown-up heron professor of words and runes at a woodland magic school, tall and slender, in a soft grey-blue robe with a small tuning fork on a ribbon. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-9. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) looking down into the open satchel with one hand inside it; (6) holding out a soft tuft of pale moss in both hands, head tilted kindly. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. Valkyrie Margot, a gentle grown-up axolotl healer with soft pink frills, in a pale sea-green healer's coat with a satchel of moss and sap. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure green background (#00FF00). PNG.
```

**I6, Academy Hall second floor and tower** (attach `art/academy/buildings/hall.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`, `art/home/floor-warm-plank.webp`)

```text
I6-1. Paint five textures for the upper floor of a warm storybook castle in a game whose maps are seen from above, like the attached Academy ground, matching the attached Academy Hall. Walls are faces seen square on, 2048 x 1024 pixels, with a low skirting along the bottom and a plain top edge; the floor is seen from straight above, 2048 x 2048 pixels. (1) A history classroom wall of warm terracotta plaster. (2) A northern-lights classroom wall of pale ice blue with soft ribbons of green and violet light. (3) An archives wall of dark honey wood panelling. (4) A headmistress's study wall of soft purple damask. (5) A floor of warm herringbone parquet. Walls must join seamlessly when repeated side by side, and the floor on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I6-2. Paint five separate pieces for a castle's upper floor: (1) a narrow spiral stone staircase rising into the back wall, seen from the front; (2) a glass display case of old relics: a cracked bell, a stone tablet with no letters, a brass compass; (3) a painted map of an imaginary land of forests, rivers and hills that hangs on a wall, with no words or letters; (4) a large hourglass on a wooden stand; (5) a pale frost crystal on a carved stand. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I6-3. Paint six separate pieces for a castle's classrooms and archives: (1) a wide window that hangs on a wall, showing soft green and violet northern lights over snowy hills; (2) a tall shelf of thick leather ledgers; (3) a wall rack of pigeonholes full of rolled scrolls; (4) a low chest of small card drawers with brass handles; (5) a tall glass trophy case with empty wooden shelves; (6) a large map that hangs on a wall, of four lands side by side: a castle meadow, a forest, a river and beach, and farmland, with no words. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I6-4. Paint four separate pieces for the study of a wise rabbit headmistress who wears a purple cloak, like the attached Headmistress Olivia: (1) a large carved headmistress's desk with a quill, a teacup and neat papers with no writing; (2) a wooden painting easel holding a picture of trees and a path, no characters; (3) a big round tower window with a stone frame and daylight; (4) a tall glass-fronted bookcase. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I6-5. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) bending forward and looking through the magnifying glass held at one eye; (6) standing tall with the magnifying glass lowered and one finger raised, as if an idea came. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind, wise grown-up elephant professor of history and old relics at a woodland magic school, with small round spectacles and a rust-brown robe, holding a magnifying glass on a chain. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I6-6. Paint one character sheet: the same character six times, in two rows of three, all the same size, whole, with wide space between them, the feet in the same place under the body in all six. Top row: (1) standing relaxed, weight on one leg, arms loose; (2) exactly the same with the eyes closed; (3) waving, one arm raised high with an open hand, body leaning a little to the other side, head tilted, a big smile. Bottom row: (4) talking, mouth open, one hand held out palm up at waist height, the other on the chest, leaning a little forward; (5) wings folded close around the body, head sunk into the collar; (6) both wings spread wide and high, as if showing the whole sky, looking up. Keep the face, clothes, colours, height and what they carry the same in all six, and make every pose but 1 and 2 easy to tell apart from its outline alone. A kind grown-up snowy owl professor of northern-lights magic at a woodland magic school, in a pale icy-blue robe with a fur-trimmed collar. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

**I7, Sydney’s Workshop and Library** (attach `art/academy/buildings/library-mended.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`, `art/home/floor-warm-plank.webp`)

```text
I7-1. Paint four textures for a young inventor's workshop and a library in a game whose maps are seen from above, like the attached Academy ground, matching the attached building. Walls are faces seen square on, 2048 x 1024 pixels, with a low skirting along the bottom and a plain top edge; floors are seen from straight above, 2048 x 2048 pixels. (1) A workshop wall of warm red brick. (2) A workshop floor of scuffed wooden boards. (3) A library wall of dark carved wood panels. (4) A library floor of a soft deep-red patterned carpet. Walls must join seamlessly when repeated side by side, and floors on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I7-2. Paint six separate pieces for a young inventor's workshop: (1) a long workbench covered in brass gears, springs and a magnifying lamp; (2) a crystal prism on a tall stand; (3) a small friendly clockwork helper of brass and wood, half built, sitting still; (4) a wall board of hanging tools; (5) two wooden crates of gears; (6) a small wall shelf of round glass lenses. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I7-3. Paint six separate pieces for an old school library: (1) a very tall wooden bookshelf full of books; (2) a long reading table with two lamps; (3) a rolling library ladder; (4) a carved lectern holding one old, thick book with brass corners, closed; (5) a globe on a wooden stand, showing an imaginary world with no words; (6) a low wooden map chest. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

**I8, Star Observatory** (attach `art/academy/buildings/observatory-mended.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`, `art/home/floor-warm-plank.webp`)

```text
I8-1. Paint three textures for a stargazing tower in a game whose maps are seen from above, like the attached Academy ground, matching the attached observatory. (1) A wall face seen square on: deep twilight-blue plaster with tiny painted brass stars, 2048 x 1024 pixels. (2) A curved dome wall face seen square on: wooden ribs with a tall open slit showing a soft dusk sky, 2048 x 1024 pixels. (3) A floor seen from straight above: round stone mosaic with a star pattern, 2048 x 2048 pixels. Walls have a low skirting along the bottom and a plain top edge, and must join seamlessly when repeated side by side; the floor joins on all four sides. Each fills its whole picture with no frame. Calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
```

```text
I8-2. Paint five separate pieces for a stargazing tower: (1) a carved stand holding a large closed book with a starry cover; (2) a star chart that hangs on a wall, with constellations of animals and no words; (3) a brass orrery of planets on a stand; (4) a wooden chart table with rolled maps; (5) a big brass telescope on a wooden stand, pointing up. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

**U1, Keepers’ wishes** (attach `art/academy/buildings/cafe.webp`, `art/academy/buildings/greenhouse-mended.webp`, `art/academy/items/muffin.webp`, `art/academy/items/sap.webp`)

```text
U1-1. Repaint the attached mushroom chef's café building as it looks after an upgrade, keeping it exactly the same size, shape, viewpoint, colours and door position, so it can swap in place of the old picture: add a big round brick oven chimney rising through the roof at the back, with a curl of warm smoke, a new bay window beside the door showing loaves and tarts, and a small new sign bracket with no words. Everything else stays as it is. Soft watercolour with fine brown ink lines and warm light. No people, no words or letters, no shadow on the ground. Flat pure magenta background (#FF00FF). PNG.
```

```text
U1-2. Repaint the attached greenhouse building as it looks after an upgrade, keeping it exactly the same size, shape, viewpoint, colours and door position, so it can swap in place of the old picture: its roof now has a raised glass sunroof along the middle, with sunlight glinting on it, and through the glass you can see a few pots of round pale-blue berries among the glowing moss. Everything else stays as it is. Soft watercolour with fine brown ink lines and warm light. No people, no words or letters, no shadow on the ground. Flat pure magenta background (#FF00FF). PNG.
```

```text
U1-3. Paint five separate items for a cosy storybook game, in the style of the attached muffin and sap icons: (1) a cup of golden Star Sap tea in a little cup and saucer with a twinkle of steam; (2) a small bunch of round moon-berries, pale blue with a silver shine, on a leafy stem; (3) a moon-berry tart with a lattice top and berries peeking through; (4) a big round brick-and-iron café oven with a domed top, a little glowing door and four sturdy legs, 3 squares wide, seen square on like the cottage's bread oven; (5) a wall face seen square on, 2048 x 1024 pixels, of tall glass panes in white frames with a glass sunroof along the top and warm sunlight pouring in, that joins seamlessly when repeated side by side. Soft watercolour with fine brown ink lines and warm light. No people, no words or letters, no shadows on the ground. Items 1 to 4 separate with space between them on a flat pure magenta background (#FF00FF); item 5 fills its own picture with no frame. PNG.
```

**W2, Finds and the Pantry** (attach `art/academy/items/moss.webp`, `art/academy/items/pebble.webp`, `art/academy/items/parcel.webp`)

```text
W2-1. Paint six separate small things a child finds while walking around a magical woodland school, in the style of the attached icons: (1) a fallen twig with tiny star-shaped buds that glow faintly; (2) a small glowing mushroom with a soft blue cap; (3) a soft speckled feather; (4) a smooth polished river pebble with a ring of colour; (5) a four-leaf clover; (6) a little burst of soft gold sparkle, on its own, to sit over a find. Soft watercolour with fine brown ink lines and warm light. No people, no words or letters, no shadows on the ground. Each separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
W2-2. Paint two separate pieces for a gift reveal in a cosy storybook game, in the style of the attached parcel: (1) a small square present wrapped in cream paper with tiny gold stars, tied with a pink ribbon bow, with room on its front for something to show through when it opens; (2) a short curled pink ribbon banner with blank space on it and no words. Soft watercolour with fine brown ink lines and warm light. No people, no words or letters, no shadows on the ground. Each separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```
