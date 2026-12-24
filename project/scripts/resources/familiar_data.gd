class_name FamiliarData
extends Resource
## One kind of Lumari that can stand on a tower stone. Distances are in tiles, times in seconds.

## How many poses its pictures have side by side, see TowerView.
const POSES := 3

@export var id: StringName
@export var display_name := ""
## The order in lists.
@export var number := 1
## Hers from the start.
@export var starts_open := false
## Can be invited at the Star Observatory once she has won this battle map.
@export var opens_after: StringName
## In Bricks.
@export var invite_price := 0
## What it does, in her words.
@export var about := ""

@export_group("Tower")
## Stardust for each tier, paid on top of the one before.
@export var tier_prices: Array[int] = [60, 90, 140]
## Blight taken off by each sparkle, before tier, glow and shimmer.
@export var power := 10
@export var attack_interval := 1.0
## Sparkles sent each time, shared between this many of the nearest. One alone takes them all.
@export var target_count := 1
## How far around its stone it can reach.
@export var reach := 2.5
## Its sparkle bursts and touches everyone this close to where it lands. 0 is no burst.
@export var burst_reach := 0.0
@export var reaches_flyers := false
## Hard shells don't halve its power.
@export var goes_through_shells := false
@export_range(0.0, 1.0) var slow_percent := 0.0
@export var slow_duration := 0.0
## How many dinosaurs it steps onto the path to hold. 0 stays on its stone.
@export var holds := 0
## How long it can hold before it needs a nap. See EnemyData.tires.
@export var puff := 0.0

@export_group("Look")
## One picture for each tier.
@export var tier_textures: Array[Texture2D] = []
## It hangs in the air instead of standing.
@export var hovers := false
## How the friends she hatched before the battle maps look in the Lumari Book.
@export var friend_texture: Texture2D
@export var sparkle_texture: Texture2D
@export var sparkle_colors: Array[Color] = [Color.WHITE]
