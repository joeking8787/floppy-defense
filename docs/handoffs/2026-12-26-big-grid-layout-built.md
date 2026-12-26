# Handoff: the big grid's layout (G2b) is built

**Done:** all of `docs/plans/2026-12-26-big-grid.md`. Next is living ground, then G3.

- **Map:** `map.tres` has the Academy in 96 x 96 letters, and two regions without letters. Those are closed: nobody can walk there, and `MistView` covers them. Give one letters to open it.
- **Letters:** `A` is a bridge (the top left of its deck; its walls are solid), `W` and `V` are waterfalls.
- **Gates** are places with the job `LATER`. `sign_at` moves a sign that would stand in the way.
- **Saving:** version 10 adds `academy.at`. A place she can't walk to from the plaza becomes the plaza.
- **Ground shader:** the calm washes and an Expedition's painted grounds take different paths, on `ink`. Keep the second as it is.

**Checked:** 108 tests, balance, all older pictures byte for byte, a battle and an Expedition pixel for pixel, and the exported build at 1180 x 820 offline with the version 9 save in the tests. **Not checked:** a real iPad.

**For living ground:** details have to be flat, never block her, and give way to what she builds. Ferns, logs, stumps, rocks and tall grass are painted (`art/expedition/things/`), and so are the glowcaps.
