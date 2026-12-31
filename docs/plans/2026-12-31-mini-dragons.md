# Mini Dragons, and more kinds of dinosaur

Status: draft from the owner's message of 2026-12-31, with defaults marked. Roadmap step: **F8**, after F5c (three heroes on Clover Path), because its numbers are tuned with three heroes. Size: two pull requests, each after its art is painted: **F8a** livelier dinosaurs, then **F8b** the Mini Dragon. Save shape unchanged.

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

## First, F8a: livelier dinosaurs

The owner asked on 2026-12-31 for more attack and defence movement, so that enemies are more dynamic in battle. This is a pull request of its own before the Mini Dragon (F8b), because it changes only how dinosaurs look and every kind gains from it. Today a dinosaur has two pictures for a bump, and none for guarding or being hit: it only squashes and tilts.

**What she sees.** Each kind attacks and guards in its own way:

| Kind | Attack | Guard |
| --- | --- | --- |
| Pip-Raptor | Crouches, springs, pushes with its head | Hides behind its tail |
| Stomposaur | Lifts a foot high and stomps | Lowers its domed head like a shield |
| Shellback | Swings its tail club round | Shuts itself in its shell |
| Thornback | Paws the ground and charges | Rolls up, spikes out |
| Ember | Beats its wings for a gust | Wraps itself in its wings |
| Mini Dragon (F8b) | Puffs up and breathes out | Folds its little wings over its head |

**The poses,** nine for each kind in `art/battle/<kind>/`: `attack-1` to `attack-4`, `guard-1` to `guard-3`, `rocked-1`, `rocked-2`. They are packed as a second picture, `<kind>-actions`, at the scale of `stand`, so the first nine and their order never change.

**How they play** (defaults):

- **Attack:** on an Expedition, `attack-1` shows through the warning, `attack-2` for its last 0.12 s, `attack-3` as the bump lands, for 0.25 s, then `attack-4` for 0.3 s. On Clover Path, whoever is held goes through all four in a loop. The warning circle and every time in the rules stay as they are.
- **Guard:** when magic lands on it and it isn't attacking, it guards for 0.5 s, at most once every 3 s. Shellback does it every time, because its shell really does halve stars and frost.
- **Rocked:** a hero's big spell plays `rocked-1`, then `rocked-2`, for 0.4 s in all, with the tilt it has today.
- An attack is never cut short by a guard. Crumbling cuts short everything.
- **Looks only:** guarding takes nothing off the magic, so no balance number moves. The owner may choose otherwise; then the balance checks have to run again.
- With the Calm setting on, the poses still play, but nothing shakes or tilts.
- A kind with no action sheet yet looks as it does today.

**Touches:** `scripts/views/dinosaur_view.gd`, `scripts/views/beast_view.gd`, `scripts/resources/enemy_data.gd` (`actions_texture`, and the times above), `data/enemies/`, `tools/make_battle_art.py`, tests. Saving: unchanged.

**Done means**

- [ ] Pip-Raptor, Stomposaur and Shellback each attack and guard in their own way, on Clover Path and on Expeditions, and rock back from a big spell.
- [ ] `attack-3` shows at the moment the bump lands, and a test checks it.
- [ ] No dinosaur changes size, jumps sideways or faces the wrong way when its picture changes.
- [ ] Battles come out the same as before: the balance checks give the same numbers.
- [ ] Offline. Project check and tests pass, also for a kind with no action sheet.

**Art first:** F8-1 to F8-3. Thornback and Ember are in no wave yet, so F8-4 and F8-5 can wait until they are.

## Then, F8b: the Mini Dragon (defaults)

- **Look:** a small Red Dragon, walking on four legs, wings too small to fly, the same violet Blight cracks and frown. A gold ring under it marks an elite. Art to paint first: its two sheets (F8-6 and F8-7 below), its fire puff, and the elite ring, with the skill `gemini-pictures`.
- **Its fire:** every 6 s it picks the closest hero within 4 tiles (Expeditions 4.5), or, on Clover Path, the closest awake tower if no hero is in reach. A warning circle 1.0 tiles wide shows there for 1.2 s, then the fire lands (`attack-1` and `attack-2` during the warning, `attack-3` as it lands): a hero still inside loses 30 puff; a tower sleeps `fire_sleep_sec` (4). It doesn't breathe while held, dazed or stopped.
- **Clover Path:** Blight 600, 0.7 tiles/s, drops 40 Stardust, dims 5 lights, tires holders 20/s. Waves: 1 in wave 3, 2 in wave 4, 3 in wave 5.
- **Expeditions:** Blight 500, chases at 1.3, bumps for 15 (warning 1.3 s, circle 1.2). Stirring Rift: 1 in its last wave. Heavy Breach: 1 in waves 2 and 4. An elite brings 3 more Bricks home.
- **Counters she can find by playing:** walk out of the circle; Gregory's Frost Stomp or his grip stops the fire; Floppy's Word pushes it back; Sydney's Prism Light and Mariposa give the puff back.

## What F8b touches

`data/enemies/mini_dragon.tres` (new) and `scripts/resources/enemy_data.gd` (`is_elite`, `fire_reach`, `fire_warn_sec`, `fire_puff`, `elite_bricks`), `scripts/grove/battle.gd` (`_breathe_fire` 447, at heroes too), `scripts/expedition/expedition.gd` (a ranged warning like the bump's), the dinosaur views in `scripts/grove_world.gd` and `scripts/expedition_world.gd`, `data/maps/clover_path.tres`, `data/forays/foray_balance.tres`, `tools/make_painted_art.py`, tests. Saving: unchanged, since `defeated` counts by id.

## F8b: done means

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

## Requests for Gemini

For the skill `gemini-pictures`, which says how to check and cut them. Each is complete on its own. Paint F8-1 first and show it to the owner beside the Pip-Raptor of today before the rest. Lay every reference on the background colour of its request.

**F8-1 to F8-5, the action sheets.** Attach `stand.webp` and `bump.webp` from the kind's folder in `art/battle/`; for Ember, `fly-level.webp` and `breathe-out.webp`.

```text
F8-1. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a small, quick teal raptor on two legs, with a big round head, a pale cream belly, an orange feather crest and an orange tail tip. Match the two attached pictures of it exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row, except where it jumps.
Row 1, its attack: (1) crouched very low, tail straight up, eyes fixed ahead; (2) springing forward through the air, both feet off the ground, arms back; (3) landing with a push of its round head, stretched out long and low.
Row 2: (4) skidding to a stop, leaning back on its heels, arms out for balance; (5) ducking, tail starting to curl round; (6) curled up small behind its own feathery tail, eyes shut tight.
Row 3: (7) one eye peeking over the tail; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

```text
F8-2. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a chubby orange-brown dinosaur on two legs, with a smooth domed head, round knobs down its back and a cream belly. Match the two attached pictures of it exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row, except where it jumps.
Row 1, its attack: (1) rearing up tall with one big foot lifted high; (2) tipping forward with the foot coming down, arms up; (3) foot planted flat, knees bent deep, whole body squashed low by the stomp.
Row 2: (4) wobbling upright again, arms out wide; (5) lowering its domed head, feet apart; (6) head right down like a shield, both arms folded in front, braced low.
Row 3: (7) lifting its head a little to look; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

```text
F8-3. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a slow green turtle-like dinosaur on four short legs, with a big round tan shell made of bumpy plates and a round club at the end of its tail. Match the two attached pictures of it exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row, except where it jumps.
Row 1, its attack: (1) turned half away with the tail club swung far back, looking over its shoulder; (2) body turning, tail club sweeping round low; (3) tail club swung all the way out in front, body leaning after it.
Row 2: (4) tail dropping, legs apart, a little dizzy from the turn; (5) head and legs half pulled into the shell; (6) only the closed shell on the ground, with no head, legs or tail showing.
Row 3: (7) just the eyes and nose peeking out of the shell; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure magenta background (#FF00FF) everywhere, also between the legs. Square, PNG.
```

```text
F8-4. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a large, heavy plum-pink dinosaur on four thick legs, with small cream horns and a row of tan spikes along its back and tail. Match the two attached pictures of it exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row, except where it jumps.
Row 1, its attack: (1) pawing the ground, head low, shoulders bunched; (2) charging, front legs off the ground, tail straight out; (3) front feet down hard, horns lowered, body stretched forward.
Row 2: (4) sliding to a stop, haunches low, head up; (5) turning its side, spikes beginning to lift; (6) rolled into a tight ball with the spikes standing out all round.
Row 3: (7) half unrolled, looking out; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

```text
F8-5. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a big red Dragon with a golden belly, cream horns, dark purple wings and a small flame at the tip of its tail. Match the two attached pictures of it exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. In all nine it hangs in the air at the same height.
Row 1, its attack: (1) hovering with both wings pulled far back, chest out; (2) wings halfway through a great sweep forward, body tilting; (3) wings swept fully forward to blow a gust, neck stretched out.
Row 2: (4) wings drooping, catching its breath in the air; (5) hovering, wings beginning to fold in front; (6) wrapped completely in its own wings like a cloak, only the horns showing.
Row 3: (7) one wing lowered, one eye looking over it; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

**F8-6 and F8-7, the Mini Dragon.** For F8-6 attach `art/battle/ember/stand.webp`, and `art/battle/thornback/stand.webp` for how a dinosaur on four legs stands. For F8-7 attach the finished F8-6.

```text
F8-6. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a small young red Dragon that walks on four legs, with a golden belly, stubby cream horns and dark purple wings much too small to fly. It is a young one of the attached big Dragon. Same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row.
Row 1: (1) standing still; (2) exactly the same with the eyes closed; (3) roaring, head up.
Row 2: (4) walking, near legs forward; (5) walking, legs together; (6) walking, far legs forward.
Row 3: (7) leaning back, ready to bump; (8) bumping forward with its head; (9) dizzy and tired, sitting down.
Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

```text
F8-7. Paint one sheet of the same cartoon creature nine times on a 3x3 grid, always seen from the side and facing left: a small young red Dragon that walks on four legs, with a golden belly, stubby cream horns and dark purple wings much too small to fly. Match the attached first sheet of the Mini Dragon exactly: same face, colours, markings and size every time. It is grumpy but cute, for an 8-year-old, with thin glowing violet cracks on its skin. The feet stand on one line in each row, except where it jumps.
Row 1, its attack: (1) sitting back with its chest and cheeks puffed up round, eyes squeezed; (2) head thrown up, neck stretched tall, mouth still closed; (3) leaning far forward with its mouth wide open and neck stretched out, but no fire drawn.
Row 2: (4) coughing, surprised, front feet apart, cheeks empty; (5) little wings lifting, head tucking down; (6) crouched flat with both small wings folded over its head.
Row 3: (7) peeking out between the wings; (8) rocked backwards by a push, eyes wide with surprise, front of the body lifted; (9) shaking its head to clear it, eyes shut, feet planted wide.
Every pose must be easy to tell apart from its outline alone. Soft watercolour with fine brown ink lines and warm light. No blood, wounds or sharp scary teeth. No fire, dust, stars, impact marks or movement lines. No outline around the creature, no grid lines, words or numbers, no shadow on the ground. Wide empty gaps between the drawings, nothing touching or cropped. Flat pure green background (#00FF00) everywhere, also between the legs. Square, PNG.
```

The fire puff and the elite ring are small pictures without a character. Write their requests with F8b's brief.
