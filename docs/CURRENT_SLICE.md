# Current slice: The way in, and Mushy's Café

Status: agreed by the owner on 2026-12-30. The owner chose to build it before F5b, whose brief waits in docs/plans/2026-12-30-f5b-clover-path-brief.md.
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
All agreed on 2026-12-30: one map per building, like the Academy, with black outside. The plan's defaults
for the open choices: each job happens inside, at its keeper; keepers' outdoor pictures move inside;
Mushy's hello as above; the camera is at 0.6 inside; Floppy's Cottage stays as it is.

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
