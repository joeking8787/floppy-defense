# Floppy Tales: building interiors plan

Dec 30, 2026

Every mended building gets one walkable interior map that works exactly like the Academy’s, with black past its walls, sized to its name, with the Academy Hall as a 14-room castle on four floors. Every room has a real job in the game and a story hook, and every professor has a name, with an elephant teaching Relicology. The first slice, **I1**, builds the shared way in and Mushy’s Café: one map with a dining room and a kitchen on a single screen, and Mushy’s Make panel at his counter. Design only, from `main` at `de5e620`; no code yet.

**Order:** I1 Café, I2 Greenhouse, then U1 Keepers’ wishes, then I3 Hall ground floor, I4 Student Dorms, I5 Hall first floor, I6 Hall second floor and tower, I7 Workshop and Library, I8 Observatory. The five buildings with no job yet get their interiors in their own slices.

**Art:** 174 new paintings: 147 for I1 to I8, 27 for the later five, plus 2 added to U1. 35 Gemini requests are written below.

**Your choices.** Each has a default, used unless you say otherwise.

| # | Choice | Default |
| --- | --- | --- |
| 1 | The look inside | Your pick: one walkable map per building, like the Academy, with black past the walls. Furniture and people keep the square-on painted look |
| 2 | Where each building’s job happens | Inside, at its keeper, a few steps from the door |
| 3 | Keepers’ pictures outside | They move inside, so each friend is in one place |
| 4 | When U1 comes | Right after I2, because it only needs the Café and the Greenhouse |
| 5 | Professors’ names and species | Orsino Quill (bear, Mathematica), Corvin Brassfeather (raven, Engineering), Thistle Hartwood (stag, Bio-Arcana), Sorrel Frostwing (snowy owl, Aurora Magic), Ellie Reedsong (elephant, Relicology) and Ambrose Rumblewick (heron, Philology). Change any you like |
| 6 | Professor Davey | Left out for now, because his story role is still open in the dossier |
| 7 | Training Hall teacher | Commander India, the Dawn-Valkyrie of kinetic weaving, as a visiting teacher |
| 8 | Infirmary healer | Valkyrie Margot, as the lore sheet suggests |
| 9 | Who eats in the Great Hall | Students and rescued families, appearing as each family comes home |
| 10 | Clan banners in the Entrance Hall | Lioness, Bear, Raven and Stag, with the Wolf Clan left out |
| 11 | The Library’s vault under the Founder’s Tree | Left out: it belongs to the books’ plot |
| 12 | Decorating outside the cottage | No: other rooms belong to their keepers |
| 13 | Stairs between I3 and I5 | Roped off with a sign until the first floor is built |
| 14 | Mushy’s first hello | “Welcome in! Mind the flour, Little Cakey got excited.” |

Two more, from the room purposes: **15.** The Hall’s lessons teach things already built that she can’t reach yet (Bunny Hop, Twinkle Twins, the Word of TRUTH, Frost Lumari). Default: yes. **16.** Story hooks marked *new* are new for the game, not from the books. Default: use them.

Two more, from the move to maps: **17.** Inside, the camera is closer than outside: 0.6 against the Academy’s 0.38, near the cottage’s 0.67, so rooms feel warm and Floppy looks the size she does at home. Small buildings still fit one screen. Default: 0.6. **18.** Floppy’s Cottage keeps its rooms and decorating for now; moving it onto a map later would remake decorating and its save. Default: keep it.

## Buildings today

Of the 13 buildings with walls on the Academy map, eight can be mended today (two stand from the start), and only Floppy’s Cottage has an inside. Every other mended building opens a panel at its door. Read from `main` at `de5e620` (F5a merged, save version 16).

| Building | Footprint (tiles) | Today | What its door does now | Interior class |
| --- | --- | --- | --- | --- |
| Academy Hall | 27 x 8 | Built from the start | Olivia and the Quest Book (panel) | Castle |
| Sydney’s Workshop and Library | 20 x 7 | Cracked, mend at level 2 for 60 Bricks | Sydney makes Glow Gear (panel) | Manor |
| Bio-Arcana Greenhouse | 13 x 5 | Cracked, level 2, 60 Bricks | Grows Glow Moss (tap) | Long hall |
| Senior Dorm | 12 x 5 | Cracked, no job yet | “One day” line | Manor |
| Mushy’s Café | 10 x 3 | Built from the start | Mushy makes Moss Muffins (panel) | House |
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

**Two parts of the Academy’s code change first** (in I1)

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

- Interiors are data, so nothing new is saved and the save version stays at 16. A first-visit hello uses the `asked` list that exists already.
- Continue still starts outside at the Academy (locked decision 18). Moving a building keeps its inside.
- An interior’s pictures load as she walks in and go when she leaves, and the Academy is let go while she is inside. The Hall is the one map large enough to load floor by floor with `RegionLoader`, as the Academy loads its regions.
- Everything tappable stays at least 64 x 64, with the Academy’s larger bubbles.

## Layouts for each building

Each building is one map with the rooms its name promises: a café has a dining room and a kitchen, a dorm has a common room and a bedroom upstairs, a tower is three round rooms stacked. Sizes are walkable floor in tiles, wide by deep, with the back wall’s face above. Pieces marked *reused* are cottage paintings already in `art/home/`.

**Mushy’s Café:** one map of 30 x 14 tiles, one screen

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Dining Room | 18 x 9 | West, front door in the south wall | Mushy behind the counter (Make panel); friends with an open order at the tables | Long counter, pastry case, menu board, mushroom lamps; café tables, stools and wide windows *reused* |
| Kitchen | 11 x 9 | East, through an open doorway | Cakey and Cakey | Oven (the bread oven *reused* until U1 paints the bigger one), Mushy’s hamper, flour sacks; counter, pantry, soup-pot shelf and herb rack *reused* |

**Bio-Arcana Greenhouse:** one map of 56 x 27 tiles, scrolls

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Glass Hall | 56 x 10 | South, front door in the middle | Badgers tending, once home | Rows of growing tables with Glow Moss (tap to tend: the Greenhouse’s job), potting bench, seed drawers, hanging baskets, watering can; ferns *reused* |
| Bio-Arcana Classroom | 18 x 10 | North of the hall’s middle, through a door | Professor Hartwood; Pip and Tansy | Teacher’s desk, student desks, chalkboard, mushroom terrarium, root chart |

**Student Dorm and Second Dorm:** one map each, two floors side by side, one screen per floor

| Room | Floor | Where on the map | Who | What stands there |
| --- | --- | --- | --- | --- |
| Common Room | 20 x 12 | Ground floor, front door south, stairs up in the north wall | Fennel, the fox student | Coat pegs, the dorm’s name on a pennant (the game writes the name she gave); fireplace, sofa and rug *reused* |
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
| Telescope Dome | 16 x 12, round | Top floor, stairs down | Fennel, at the eyepiece | The big telescope; later the weather forecast lives here |

**Floppy’s Cottage** stays as C1 and C2 built it, with rooms and decorating. Moving it onto a map like the others is a later choice for you, because it would remake decorating and the cottage’s save.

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
| Ground | Entrance Hall | 26 x 18 | Middle; front door south, grand stair in the north wall | Olivia at the Quest Book lectern (the Hall’s job) | Grand staircase, Quest Book lectern, four clan banners (Lioness, Bear, Raven, Stag), candle chandelier |
| Ground | Great Hall | 28 x 40 | West, through a tall archway | Students and rescued families at meals, as they come home | Three long tables with benches running north to south, the high table across the north end, tall arched windows, floating candles, the great hearth. In the books a volcanic golem attacked this hall |
| Ground | Training Hall | 24 x 18 | East, through a doorway | Commander India; Fennel and Saffron practising | Practice mats, balance beam, breathing chimes |
| First | Classroom Landing | 60 x 7 | A long corridor; the grand stair arrives in its middle, stairs up at its west end | Prickle and Nutmeg between classes | Long runner, portraits of everyone who lives at the Academy, stone benches, three classroom doors in the north wall |
| First | Mathematica Classroom | 18 x 12 | North of the corridor, west door | Professor Quill; Fennel at a desk | Teacher’s desk, rows of student desks, chalkboard, formula-scroll rack, big abacus |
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

The dossier names seven faculties but only two staff, Olivia and Professor Davey. The names in the last column are defaults, new for the game, and yours to change. Names live only in data and lines, and paintings are named by subject, so a new name later touches no picture.

| Classroom | Faculty, from the dossier | Suggested professor | Default Name |
| --- | --- | --- | --- |
| Mathematica Classroom | Mathematica (Evocation), from the Bear and Raven Clans | A Bear Clan professor, a brown bear | Professor Orsino Quill |
| Engineering Lab | Arcono-Engineering and Illusion | A Raven Clan professor of the Mason Guild, a raven | Professor Corvin Brassfeather |
| Bio-Arcana Classroom (in the Greenhouse) | Bio-Arcana and Herbal Symbiosis, Stag Clan | A Stag Clan professor, a stag | Professor Thistle Hartwood |
| Aurora Magic Classroom | Avian Aurora Magic, Aurora Clan | A snowy owl of the Aurora Clan | Professor Sorrel Frostwing |
| Relicology Classroom | Chrono-Lore and Relicology | An elephant | Professor Ellie Reedsong |
| Philology Classroom | Linguistic Philology | An Heron | Professor Ambrose Rumblewick |
| Training Hall | Kinetic Weaving and Somatic Focus | Commander India, the bunny Dawn-Valkyrie who masters kinetic weaving, as a visiting teacher | Commander India (from the dossier) |
| Infirmary | The healer | Valkyrie Margot, the axolotl healer, as the lore sheet already suggests | Valkyrie Margot (from the dossier) |

Olivia teaches Floppy one to one in her study in the books, so the study is hers and has no class. Commander India and Valkyrie Margot keep their names from the dossier.

**Everyone else, by name**

Every character who appears inside has a default name, new for the game unless marked. Families keep the surname she gives them (locked decision 14), so these are first names. Each person shows only once they live at the Academy. Students already stroll between places outside; inside, each stands at one of their spots on each visit.

| Name | Who | Lives in | Also found |
| --- | --- | --- | --- |
| Fennel | Fox student | Student Dorm | Training Hall, Mathematica, the Telescope Dome |
| Pip | Mouse student | Student Dorm | Bio-Arcana Classroom, the Reading Room, the Book Room |
| Saffron | Fox student | Second Dorm | Engineering Lab, the Chart Room, the Training Hall |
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
| Lesson | A professor wishes for a few things, then teaches her something that lasts | U1’s wish giving, and the skills and Lumari that are built but she has no way to get yet |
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
| Dorm: Common Room | Fennel asks for things. The pennant shows the name she gave the dorm | Ask, Show | Every student needs a home and brings a wish |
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

**Saving.** Lessons use U1’s wish giving and the `skills` list the save already has. A family resting in the Infirmary and a lesson heard are ids in `asked`. Show rooms only read the save. So the save version still changes only with U1.

## Slice order

Build the shared system on the small Café first, then the Greenhouse, because those two are exactly what U1 upgrades. The Academy Hall follows in three slices, then the rest by how early she can mend them. None of these slices changes the save, so they can’t clash with F5b or U1 over save versions.

| Step | Slice | She can | Size | Needs first | New art |
| --- | --- | --- | --- | --- | --- |
| **I1** | The way in, and Mushy’s Café | Walk into the Café, find Mushy at his counter for muffins, and go through to the kitchen | L: the Academy’s map code indoors, plus 2 rooms | F5b merged (both touch `academy_world.gd`) | 10 |
| **I2** | The Greenhouse | Walk the long glass hall, tend the Glow Moss on its tables, meet the Bio-Arcana class | M | I1 | 17 |
| U1 | Keepers’ wishes (planned already) | Upgrade the Café and the Greenhouse, and see the bigger oven and the sunroof inside | As planned | I1, I2 | 2 more than planned |
| **I3** | Academy Hall, ground floor | Find Olivia and the Quest Book inside, eat in the Great Hall, learn Bunny Hop in the Training Hall. Stairs, lessons and the stone look | L | I1 | 26 |
| **I4** | The Student Dorms | Visit both dorms: a common room and a bedroom upstairs, with the dorm’s name she chose | S | I3 (stairs) | 10 |
| **I5** | Academy Hall, first floor | Climb the grand stair to three classrooms, the Infirmary and the Staff Room, each with its professor, and learn Twinkle Twins | L | I3, your professor names | 34 |
| **I6** | Academy Hall, second floor and tower | Find Relicology, Aurora Magic and the Archives, and climb to the Headmistress’s Study for the Word of TRUTH; open Frost Lumari | M | I5 | 26 |
| **I7** | Sydney’s Workshop and Library | Visit Sydney at her bench, the Reading Room with the book of lost tactics, and the stacks upstairs | M | I3 | 16 |
| **I8** | Star Observatory | Climb the tower from the Lumari Book to the telescope dome | S | I3 | 8 |
| Later | Senior Dorm, Mill, Alchemy Shop, Owl Post, Lumari Meadow | Each one’s inside, in the slice that gives it a job | S each | That job’s slice | 27 |

**Until a building’s interior lands,** its door works as it does today. After I8 every building she can mend has an inside, and the later five keep the rule because they can’t be mended before their slice.

**What changes for U1, Keepers’ wishes**

- U1 moves to right after I2, as the table shows. Its wishes are asked inside: Mushy at his counter and the Badgers in the Glass Hall, with the same giving panel as the West Bridge.
- Level 2 shows inside as well as outside: the Kitchen’s bread oven becomes the bigger Café oven, and sunlight falls through a new sunroof onto two more growing tables in the Glass Hall.
- That adds two paintings to U1’s list: `cafe-oven-big` and `wall-glass-hall-sunroof`.
- U1’s save bump is unchanged. The interiors read the building’s level from the save U1 adds.

## First slice: I1, the way in and Mushy’s Café

Written in the shape of `docs/CURRENT_SLICE.md`, ready to copy in once you agree it. The plan file it names would hold this whole doc.

```markdown
# Current slice: The way in, and Mushy's Café

Status: waiting for the owner's agreement. Starts once F5b has merged.
Roadmap step: I1 of docs/plans/2026-12-30-interiors.md. One slice, one pull request.
Art: 10 paintings (list in the plan, requests I1-1 to I1-3), cut out in art/interiors/cafe/ and art/interiors/shared/.

## Goal
Floppy walks through the Café's door into one map of its inside, which works exactly like the
Academy: tap to walk, the same tiles and camera, things in front of and behind her, black past
the walls. The map holds a dining room and, through an open doorway, a kitchen, all on one
screen. Mushy stands behind his counter and a tap on him opens the same Make panel as today.
Every later building reuses what this slice builds.

## Fits the game
- Pillar and loop: "The Academy is my place": build. Takes the mended Café; gives the place
  where U1's upgrades will show.
- Locked decisions: 3 (painted, square on), 5 (reached from the map), 18 (Continue starts at the
  Academy), 26 (the cottage is untouched). None change.

## Files
Paths are under project/, apart from the first two.
1. docs/plans/2026-12-30-interiors.md, read: the interior system, the Café's map and its art.
2. tools/make_painted_art.py, edit: an interiors/ folder packed at the Academy's scale; floors
   made to repeat like the Academy's grounds; wall faces cut into tile-wide pieces that join.
3. scripts/resources/map_data.gd and region_data.gd, read: an interior is a MapData of its own.
   data/interiors/cafe_map.tres, new: the Café in letters (floor, wall, doorway, black).
   scripts/resources/building_data.gd, edit: interior (a path, never preloaded).
4. scripts/views/interior_floor_view.gd, new: each floor letter one repeating texture over its area,
   black where there is none. Leave ground_view.gd and ground.gdshader alone: they know only the
   Academy's six grounds and flood past the map with water.
5. scripts/academy/academy_ground.gd (_read_land 120 reads Catalog.map), scripts/views/scenery.gd
   (make 79), edit: AcademyGround's _land, _bare, reach() and nearest() are static and read
   Catalog.map, so make it one instance per map and update its callers, so the Academy's and an
   interior's walking grids never overwrite each other. Scenery takes the map it is given.
6. scripts/views/walls_view.gd, new: back walls' painted faces, tile-wide and joined like fences,
   and the thin ledge of side and front walls, like the kerb.
7. scripts/interior_world.gd and scenes/interior_world.tscn, new: the Academy's map code with
   the interior's map. Share what academy_world.gd does rather than copy it (_ready 74 to 83,
   the map 1037 to 1100, _use 373). scripts/follow_camera.gd, reuse with the map's bounds.
8. scripts/main.gd (_show_home 43, _leave_home 52), edit: _show_interior(id) and leaving to
   that building's door. scripts/academy_world.gd (_use 373), edit: a built building with an
   interior emits interior_pressed(id) instead of opening its panel.
9. data/interiors/pieces/, new: one data file per piece (picture, footprint in tiles).
   data/buildings/cafe.tres, edit.
10. tests/tests.gd, edit.

## What to know
- Same tile as the Academy, with a closer camera: World scale 0.6 (the Academy is 0.38, the cottage 0.67).
- The Café map: Dining Room 18 x 9 floor tiles in the west, Kitchen 11 x 9 in the east, an open
  doorway between them, a back wall face 4 tiles tall along the top, the doormat in the south wall.
  About 30 x 14 tiles in all, so it fits the screen at 0.6 and the camera stays still.
- Doors: the doormat takes her out at the Café's door, wherever it stands now. Doorways are just
  gaps in a wall. Stairs come in I3, but the data has room for them.
- People: Mushy (stand, blink, wave from art/academy/people/) behind the counter, his Make panel
  on a tap. Cakey and Cakey in the kitchen, with two short lines each on a tap. Mushy's outdoor
  picture by the Café goes, because he is inside now.
- Asks: a friend with an open order sits at a Dining Room table with an order bubble, and a tap
  opens that order. Orders already name who asks (order.from), so nothing new is saved.
- Reused cottage pieces, at 1.5 tiles to a cottage square: checkered café table x3, wooden stool
  x6, wide window x2, bread oven, kitchen counter, pantry cupboard, soup-pot shelf, herb drying rack.
- New pieces: café counter, pastry case, menu board, mushroom lamp, flour sacks, Mushy's hamper,
  timber back door (for later rooms). Walls and floors: dining wall, dining floor, terracotta floor.
- Pictures load as she walks in and go as she leaves. Measure picture memory in the Café as G2 did.
- A hello the first time: Mushy says "Welcome in! Mind the flour, Little Cakey got excited."
  (an id in asked). The line is a default the owner can change.

## The owner's answers
To fill in: where jobs happen, keepers outside, and Mushy's hello. The owner chose one map per
building, like the Academy, with black outside (2026-12-30).

## Out of scope
The Greenhouse and every other building (I2 to I8). Stairs and floors (I3). U1's upgrades.
Decorating outside the cottage. Moving the cottage onto a map. People walking about.

## Saving
No new keys and no version change: interiors are data, and the hello uses asked. A test loads a
version 16 save, opens the Café's map and comes out at the Café's door.

## Done means
- [ ] A tap at the mended Café's door fades into its map, with Floppy on the doormat.
- [ ] Tap and hold walk her around as at the Academy; she goes behind the counter and in front of
      the tables by their feet, and never through a wall.
- [ ] Everything past the walls is black, and the whole Café fits on the screen without scrolling.
- [ ] Mushy at his counter opens the Make panel, and Moss Muffins work as before.
- [ ] She walks through the doorway into the Kitchen. Cakey and Cakey talk on a tap.
- [ ] A friend with an open order sits at a table, and a tap on them opens that order.
- [ ] The doormat takes her out at the Café's door, also after the Café has been moved.
- [ ] Floppy's Cottage plays exactly as before. The Academy map looks and plays as before.
- [ ] Going in and out ten times leaves the Academy's walking grid exactly as it was.
- [ ] Every button and person is at least 64 x 64. Works offline. An older save loses nothing.
```

**Build prompt**, to paste into a coding session once the slice is agreed and its art is in `art/`:

```text
Read CLAUDE.md, then docs/CURRENT_SLICE.md (The way in, and Mushy's Café, I1), and only the files it lists. Build it as one pull request from main once F5b has merged. The Café's inside is one map that runs on the Academy's own map code (MapData, Scenery, the walker and FollowCamera, with AcademyGround made one instance per map and a floor view of its own instead of GroundView), with black past its walls; make those take the map they are given rather than copying them. Keep the Academy and Floppy's Cottage exactly as they are. Don't change the save version. Don't edit ROADMAP.md. Finish with a screenshot of the Café's map, the picture memory inside it, and 3 to 6 iPad steps covering touch, saving and offline.
```

## Art list

174 new paintings in all: 147 for I1 to I8 and 27 for the five later buildings, plus 2 that U1 adds. Reusing more than 20 cottage pieces and every character painting already in `art/academy/people/` keeps it to that.

**Where they go,** following the repo’s rules (`docs/painted-art.md`):

- Cut-outs: `art/interiors/<building>/<name>.webp`, and pieces more than one building uses in `art/interiors/shared/`. The paintings as they came: `art/originals/interiors-<slice>/`.
- Packed by `tools/make_painted_art.py` into `project/assets/painted/interiors/`, drawn at the Academy’s scale, unlike `home/`. Each piece gets a data file in `project/data/interiors/pieces/<id>.tres`, with `_` where the file name has `-`.
- People: `art/academy/people/<id>-stand.webp`, `-blink` and `-wave`, painted about 600 x 1,370 like Olivia, standing about 300 tall at the Academy’s scale.
- Walls are painted faces seen square on, 4 tiles tall, that repeat seamlessly left to right; the game cuts them into tile-wide pieces. Floors are seen from straight above and repeat on all four sides, like the Academy’s grounds. No shell pieces are needed: past the walls is black.
- Sizes are squares (wide x deep for what stands or lies, wide x high for what hangs) and pixels on the cottage’s screen, as in the decorating plan. On the map one square is 1.5 tiles, so every piece keeps its size next to Floppy.

**I1, the way in and Mushy’s Café: 10.** Folder `art/interiors/cafe/`.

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

**I2, the Greenhouse: 17.** Folder `art/interiors/greenhouse/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `wall-glass-hall` | wall | 896 x 270, repeats |
| `floor-flagstone` | floor | 896 x 384, repeats |
| `growing-table` | 3 x 1, stands | 190 x 110 |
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
| `shared/door-back-glass` | 2 x 3, hangs | 128 x 200 |
| `prof-bio-arcana` stand, blink, wave | person | 3 poses |

**I3, Academy Hall ground floor: 26.** Folder `art/interiors/hall/`.

| Picture | Squares | On screen |
| --- | --- | --- |
| `shared/door-back-stone` | 2 x 3, hangs | 128 x 200 |
| `shared/stairs-up-stone` | 4 x 1, stands | 254 x 300 |
| `shared/stairs-down-stone` | 3 x 1, lies | 190 x 90 |
| `wall-hall-stone`, `floor-hall-flagstone` | wall, floor | repeat |
| `quest-lectern` | 2 x 1, stands | 124 x 150 |
| `banner-lioness`, `-bear`, `-raven`, `-stag` | 1 x 3, hang | 60 x 190 each |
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
| `prof-kinetic` stand, blink, wave | person | 3 poses |

**I4, the Student Dorms: 10.** Folder `art/interiors/dorm/`.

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

**I5, Academy Hall first floor: 34.** Folder `art/interiors/hall/`.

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
| `prof-mathematica`, `prof-engineering`, `prof-philology`, `healer` | people | 3 poses each, 12 |

Added for the portraits on the Classroom Landing: `portrait-frame` (1 x 2, hangs, 60 x 120), an empty oval frame the game fills with each resident’s picture.

**I6, Academy Hall second floor and tower: 26.** Folder `art/interiors/hall/`.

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
| `prof-relicology`, `prof-aurora` | people | 3 poses each, 6 |

Added for the Show rooms: `region-map` (4 x 2, hangs, 254 x 120), with the four regions painted as separate areas the game can light, and `trophy-case` (2 x 1, stands, 124 x 170), with empty shelves for her keepsakes.

**I7, Sydney’s Workshop and Library: 16.** Folder `art/interiors/library/`. Stone stairs from I3.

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

## Gemini prompts

35 requests for I1 to I8, each complete on its own, for the skill `gemini-pictures` or for you in Gemini. Paint one request first (I1-1) and lay it in the cottage room beside Floppy before painting the rest, as the decorating plan did. Attachments are paths in the repo. Prompts for the five later buildings get written in their own slices. Every request with a wall or a floor also attaches art/academy/ground/cobbles.webp, so Gemini sees how the Academy’s ground is viewed from above. Furniture stays square on, like the cottage’s pieces.

**I1, Mushy’s Café** (attach `art/academy/buildings/cafe.webp`, `art/home/starter-bed.webp`, `art/home/wardrobe-chest.webp`)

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
I2-3. Paint five separate pieces for the inside of a magical greenhouse: (1) a long wooden growing table with three clay pots of pale blue glowing moss like the attached moss picture; (2) a potting bench with a trowel and stacked pots; (3) a chest of small wooden seed drawers with brass handles; (4) a hanging basket of trailing ferns; (5) a round copper watering can. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I2-4. Paint six separate pieces for a cosy magic-school classroom: (1) a teacher's wooden desk with a stack of books, 3 squares wide; (2) a small student desk with a bench seat; (3) a chalkboard in a wooden frame that hangs on a wall, blank with no writing; (4) a glass terrarium of small friendly mushrooms; (5) a hanging chart painted with roots and mushroom threads, no words; (6) a closed back door of white-painted iron and glass panes, 2 squares wide and 3 high. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. Carved wood with small round knobs. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I2-5. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind grown-up stag professor of plant magic at a woodland magic school, with gentle antlers, a long moss-green scholar's robe over trousers and a satchel of seedlings. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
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
I3-4. Paint seven separate pieces for the entrance hall of a warm storybook castle: (1) a carved wooden lectern holding a big open book with blank pages; (2) four tall cloth banners that hang on a wall, each with one emblem and no words: a gold lioness on cream, a white bear on soft blue, a black raven on soft lilac, a stag on moss green; (3) a round iron chandelier of warm candles; (4) two brass posts joined by a soft red rope. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-5. Paint five separate pieces for the great dining hall of a warm storybook castle: (1) a very long wooden dining table with benches on both sides, 6 squares wide; (2) a raised high table with carved chairs for the teachers; (3) a tall arched window with daylight, which hangs on a wall; (4) a row of tall candles floating in the air with warm flames; (5) a great stone fireplace with a low, friendly fire. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-6. Paint three separate pieces for a gentle movement-and-breathing class at a magic school: (1) a soft woven practice mat lying on the floor, seen from above; (2) a low wooden balance beam on two stands; (3) a wooden frame with a row of hanging brass chimes. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I3-7. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. Commander India, a calm and confident grown-up bunny who teaches movement and breathing at a woodland magic school: a fitted dawn-gold tunic and trousers with a short cape, soft boots, ears up. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

**I4, the Student Dorms** (attach `art/academy/buildings/dorm-mended.webp`, `art/home/starter-bed.webp`, `art/home/wall-cream-plaster.webp`)

```text
I4-1. Paint five separate pieces for a cosy school dormitory, matching the attached dorm building and bed: (1) a wooden staircase with a banister rising into the back wall, seen from the front, 3 squares wide; (2) wooden steps going down through the floor with a little railing, seen from above; (3) a small carved wooden student bed with a patchwork quilt, its foot towards us; (4) a blank cloth pennant that hangs on a wall, with no writing; (5) a row of wooden coat pegs with a scarf and a satchel. Soft watercolour with fine brown ink lines and warm light, seen square on like a dollhouse with its front wall open. No people, no words or letters, no shadows on the ground, no sparkles. Each piece separate with space between them, on a flat pure magenta background (#FF00FF). PNG.
```

```text
I4-2. Paint five textures for two cosy school dormitories in a storybook game whose maps are seen from above, like the attached Academy ground. Four wall faces seen square on, each 2048 x 1024 pixels with a low wooden skirting board and a plain top edge: (1) warm apricot plaster with tiny stars; (2) soft sky-blue stripes; (3) pale sage with small leaves; (4) soft lilac with tiny moons. (5) A floor seen from straight above: honey-coloured wooden planks, 2048 x 2048 pixels. Walls must join seamlessly when repeated side by side, and the floor on all four sides. Each fills its whole picture with no frame. Pale and calm, no dark lines. Soft watercolour, warm light. No people, words, furniture or shadows. PNG.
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
I5-6. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind grown-up brown bear professor of number magic at a woodland magic school, with small round spectacles, a deep blue scholar's robe over trousers and a rolled scroll under one arm. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-7. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind grown-up raven professor of light and gears at a woodland magic school, with a leather apron over a charcoal robe, brass goggles pushed up and a small gear in one wing. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-8. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind grown-up heron professor of words and runes at a woodland magic school, tall and slender, in a soft grey-blue robe with a small tuning fork on a ribbon. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I5-9. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. Valkyrie Margot, a gentle grown-up axolotl healer with soft pink frills, in a pale sea-green healer's coat with a satchel of moss and sap. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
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
I6-5. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind, wise grown-up elephant professor of history and old relics at a woodland magic school, with small round spectacles and a rust-brown robe, holding a magnifying glass on a chain. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
```

```text
I6-6. Paint one character in three poses side by side, the same size and standing on the same line: standing, blinking with eyes closed, and waving one hand. A kind grown-up snowy owl professor of northern-lights magic at a woodland magic school, in a pale icy-blue robe with a fur-trimmed collar. Full body, facing the viewer, clearly taller than the attached student, Floppy. Paint in the style of the attached Headmistress Olivia: soft watercolour with fine brown ink lines, warm light, a gentle face. No outline around the figure, no words, no shadow on the ground, no wand or weapon. Flat pure magenta background (#FF00FF). PNG.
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
