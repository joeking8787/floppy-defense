extends Node
## Signals that cross between parts of the game, so they never need to know each other.

@warning_ignore_start("unused_signal")
## Something happened that she would hate to lose, so the game should save now.
signal progress_made
## She went to another app or tab, so no finger is on the game any more.
signal page_hidden
## She came back to the game.
signal page_shown
