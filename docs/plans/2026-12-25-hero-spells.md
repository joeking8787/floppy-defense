# Hero spells: from art to game

**Goal:** the painted spells in `art/spells/` become what the heroes' skills look like, one hero at a time.

## The steps

1. **Floppy and Gregory cast in Expeditions.** Done in this slice.
2. **Sydney joins the squad** with Prism Flash. She needs a hero file, a rule for dazzled dinosaurs, a way to join, and `save_version` 9.
3. **Mushy joins, and she picks the squad.** Mushy needs walking and dizzy pictures first. The squad stays at three, because four portraits and four spell buttons fill the bottom of the screen.
4. **Clover Path.** The Word of TRUTH there gets the same pictures, once Floppy can learn it by playing.

The roadmap puts a playtest of Badger Hollow, Decorate Anywhere and a second rescue before step 2.

## How a cast works

- `Expedition.use()` holds the dinosaurs in reach and starts the cast. The hero stands still, but still sends sparkles.
- After `skill_lands_sec`, `skill_landed` comes and the spell takes off Blight, pushes or freezes. It lands even if the hero became dizzy.
- A hero who has somewhere to go walks on as soon as the spell lands.
- Starting again at a lantern clears a cast. A cast isn't saved, so saves don't change.
- `SpellView` plays the magic and `FloppyView.cast()` the hero. The timings are in `data/heroes/`.
- The sheets load with an Expedition, not with the game.

## Why half a second

100 pretend players who don't dodge played Badger Hollow for each time. This is how many never had to start again:

| The spell lands after | Gentle | Brave |
| --- | --- | --- |
| 0.02 s, almost as before | 100 | 65 |
| 0.3 s | 100 | 52 |
| 0.5 s | 100 | 57 |
| 0.7 s | 79 | 22 |
