# Floppy and Gregory move smoothly and throw their magic

## Why

Heroes flipped between a few pictures when they walked, and stood stiff while magic left their middle. The owner asked for smooth movement, arms in one piece, a real throwing move for everyone, casting like two videos they sent but faster, magic that lands harder, and shoulders at a natural height.

## Spine

1. **Pillar:** the heroes feel alive, in the Academy and in every battle.
2. **Loop step:** defend and rescue.
3. **Takes from:** nothing new.
4. **Gives to:** every mode with a hero in it.
5. **Story:** no new chapter or task.
6. **Where she finds it:** wherever Floppy and Gregory are.
7. **Decisions:** none touched. Dinosaurs still crumble into dust.

## What she can do

1. Walk Floppy about the Academy, Clover Path and Badger Hollow, and see her run instead of flip.
2. Watch Floppy wind up like a pitcher and throw a star, and Gregory push out a blast of frost that kicks him back.
3. See the magic leave a paw with a streak behind it, burst open where it lands and rock the dinosaur.
4. Feel the big spells: a wide burst, a spray of sparks and a short shake of the picture.

## What is touched

- **Pictures:** `art/puppets/`, packed by `tools/make_painted_art.py`. The old walking sheets are gone. See "Puppets" in `docs/painted-art.md`.
- **Data:** `HeroData` says how each hero throws, what they throw and its colours.
- **Drawing:** `PuppetRig` (how the pieces hang together), `HeroPose` (the movements), `HeroPuppet` (draws one pose), `MagicBolt`, `MagicTrail` and `MagicBloom` (the magic).
- **Rules:** only a question the view can ask, `aim_of` and `hero_target`: who is next? Power, speed and reach are as they were.
- **Saving:** nothing.

The throw is timed from the hero's own countdown, so the paw lets go exactly when the rules send the magic. Floppy's throw takes 0.6 seconds and Gregory's 0.84, which fits between two throws.

## Done means

Agreed with the owner on 2026-12-25.

- **Arms:** each bends as one painted piece, with no gap or seam at the elbow or shoulder.
- **Walking and standing:** Floppy and Gregory move smoothly wherever each appears.
- **Attacks:** both wind up, throw with their paws and settle back. The magic leaves the paw, not the body.
- **Smoothness:** follows the iPad's screen, up to 60 pictures a second and never below 30. Only the owner can check this on the iPad.
- **Fairness:** attacks keep their power, speed and reach.
- **Big spells** keep their drawn pictures.
- **Calm** still turns extra motion off.
- **Saves and offline play** work as before.

## Not in this slice

Sydney and Mushy. Their pieces and throws are made, and go in when they join the squad.
