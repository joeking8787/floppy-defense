extends Node
## Signals that cross between parts of the game, so they never need to know each other.

@warning_ignore_start("unused_signal")
## Something happened that she would hate to lose, so the game should save now.
signal progress_made
## She was away long enough for her resting Lumari to make this much Stardust.
signal came_back(gift: int)
