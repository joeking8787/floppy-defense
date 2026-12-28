# Current slice: Roads and stones with real texture

Status: agreed by the owner on 2026-12-28
Roadmap step: T1, texture back on the ground. Size: one coding session.

## Goal
She walks on dirt with grit and pebbles, and on paving and bridges built from separate stones. The calm look (G1) went too far and left flat colour. The owner, 2026-12-28: "Calm should not remove textures and realistic construction."

## Fits the game
- **Pillar and loop:** "The Academy is my place"; build. It gives G4 (laying paths) ground worth laying.
- **Locked decision 3** stands: painted storybook art, and characters stand out. Calm now means soft lines, quiet colours and no clutter. It never means flat.

## Files
1. `tools/make_painted_art.py`, edit: `WASHES` (126), `flagstones` (387), `wash` (404), `bridge` (500), `broken_bridge` (506), `bridge_across` (529). It repacks `ground/wash-path`, `ground/wash-stone` and `academy/bridge-{down,cracked,across,across-near}`.
2. `project/scenes/ground.gdshader`, edit: `washed` (49), and where it paints dirt (140) and stones (148).
3. `project/tests/tests.gd`, edit: beside `test_only_the_academy_has_a_calm_ground` (651).
4. `docs/painted-art.md`, edit: "The Academy's ground" (25 to 39) still says stones are told apart by pigment alone.

## What to know
- **Target:** `docs/screenshots/2026-12-28-texture-preview.jpg`, now on the left, a quick trial on the right. Go at least that far, and mend the weak points listed here.
- **Why it is flat:** `wash()` blurs each painting by 24 to 30 pixels, which wipes out stones and grit. The paintings in `art/academy/ground/` still have them, so nothing has to be painted in Gemini.
- **What the trial did:** it kept each wash's average colour and added the painting's own detail back, with the dark ink lifted: 80% of the detail for dirt with ink at 70%, and 62% for stone with ink at 30%. The spread of light (standard deviation of grey, 0 to 255) went from 4 to 12 for dirt and from 5.5 to 21 for stone. The inked cobbles have 52, which is too busy.
- **Pebbles** are drawn by the script, because the painted ones are only thin rings: ovals with a lit top left and a soft shadow, in warm, neutral and cool grey, 95 on each 640-pixel tile. In the trial they are too small and too close to the dirt's colour. Make some about twice as large, lighter and greyer, and gather them in loose clusters.
- **One layer, not three.** `washed()` lays a texture over itself at three sizes, which shows every stone three times. Dirt and stone need one layer each; grass and water keep `washed()`. To hide the repeat, the trial mixed dirt with a shifted copy of itself, using `hills()` as the mask, and gave both a slow change of light. Keep `textureGrad`, because the texture is only read where it shows.
- **Paving:** warm brown joints, never black. Vary the size and tone of the stones a little. Where paving meets grass, the stones look sliced off: end it with a kerb or let grass creep over the edge.
- **Bridge decks:** worn, squarish slabs that match the cut blocks of the walls, seen at the deck's tilt. In the trial, round cobbles looked blotchy there. Only the deck changes: the walls, planks, gap and picture sizes stay, so nobody's feet move.
- **Still no hard ink:** edges between grounds stay as they are (`ink` 0, `FRAY`, `FEATHER`).

## Out of scope
- **Grass, water, banks and cliffs**, and all buildings and characters.
- **Expeditions, Forays and battles:** their roads still have grit and pebbles. They must look exactly the same.
- **New path patterns and laying paths:** G4.

## Saving
Shape unchanged.

## Done means
- [ ] On the roads she sees grit and separate pebbles of different sizes, without zooming in.
- [ ] The plaza and the other paved places are separate stones with visible joints, and their edges look finished.
- [ ] All three kinds of bridge (across, upright, broken) have decks built of stone that match their walls.
- [ ] No pattern that repeats is noticeable along the long main road or across the plaza.
- [ ] Floppy, a student, a grey or brown friend and the planters are easy to find on dirt, paving and a bridge, also in a grey, slightly blurred screenshot.
- [ ] The average colour of dirt and stone stays within 3% of today's, and there are no black lines.
- [ ] Expeditions, Forays, battles and every character picture are unchanged.
- [ ] A test fails if dirt or stone goes flat again (spread of light under 10 for dirt, 18 for stone). Project check and tests pass, and it works offline.
