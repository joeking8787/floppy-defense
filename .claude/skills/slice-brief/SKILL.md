---
name: slice-brief
description: Turn a feature idea or roadmap step into docs/CURRENT_SLICE.md, the brief a coding session works from. Use when the owner says "brief", "plan the next slice" or names a roadmap step to prepare. Writes no code.
---

# Slice brief

Write `docs/CURRENT_SLICE.md`, 40 to 60 lines, then stop. No game code, scenes or data.

## 1. Look things up

This is a planning session, so it may read the Vault. If a Read is refused, say that planning runs in a Floppy Defense project thread, and stop. Don't work around it with another tool.

1. In `ROADMAP.md`: the locked decisions, and the step this belongs to. Search for it instead of reading it all.
2. In `docs/GAME_SPINE.md`: the pillars, the loop, and the chapter it belongs to.
3. Lore only if the slice shows a name, a look or a story line: search `docs/game-lore-sheet.md`, then `docs/story-dossier.md`, which wins.
4. In the code: search for the files the slice changes. Check that each path exists, and note line numbers in long files.

## 2. Bring the roadmap up to date

If pull requests merged since its "Last updated" line changed what is built, correct those rows in `ROADMAP.md` (what is built, how mature, what is next). Never change a locked decision without the owner's word.

## 3. Write the brief

Replace the whole file. Copy in the exact lore, names and decisions the coder needs, because the coding session can't open the Vault.

```markdown
# Current slice: <what she can do>

Status: draft | agreed by the owner on <date> | built in PR <n>
Roadmap step: <id>. Size: one coding session.

## Goal
<2 or 3 sentences: what the player can do, and why>

## Fits the game
<pillar, loop step, what it takes from and gives to other modes, locked decisions it touches>

## Files
<3 to 6 exact paths, each with "read" or "edit" and why, and line ranges for long files>

## What to know
<names, lore lines, sizes and existing functions, copied here>

## Out of scope
<what waits, and for which step>

## Saving
<"Shape unchanged", or: save_version N to N+1, what the migration does, which old save the test loads>

## Done means
<4 to 8 acceptance criteria someone can check, including save and reload, and offline>
```

If it needs more than 6 files or 60 lines, it is too big: propose how to split it and brief the first part.

## 4. Stop

Show the owner the acceptance criteria and ask them to agree. Set Status to agreed only after they do. The brief has to be on `main` before a new coding session can see it.
