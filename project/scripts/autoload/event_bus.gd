extends Node
## Signals that cross between parts of the game, so they never need to know each other.

@warning_ignore_start("unused_signal")
## A Familiar was put on a path, or moved to another space.
signal familiar_placed
## A cleansed friend arrived home with Floppy.
signal friend_welcomed(kind: StringName)
