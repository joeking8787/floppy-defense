class_name BalanceData
extends Resource
## Numbers that shape the whole game. Times are in seconds, distances in tiles.

@export_group("Starting out")
@export var starting_stardust := 0
@export var first_familiar: StringName

@export_group("Waves")
@export var wave_sec := 60.0
@export var waves_per_round := 5
@export var boss_wave_sec := 120.0
## Each wave in a round is this much faster and closer together than the one before.
@export var wave_speed_growth := 0.04
@export var wave_pace_growth := 0.06
@export var wave_blight_growth := 0.2
## After the boss a new round starts, with this much more Blight on everyone.
@export var round_blight_growth := 0.6
## In the boss wave everyone else comes this much less often.
@export var boss_wave_gap := 2.0
@export var pack_spacing_sec := 0.45
## Once the boss is beaten, time to scoop up its Stardust.
@export var after_boss_sec := 8.0
@export var lantern_lights := 20
@export var lasted_bonus := 100

@export_group("Stardust and eggs")
## This much Stardust dropped in a wave pops an egg.
@export var stardust_per_egg := 150
@export var drop_sec := 14.0
@export var pick_up_bonus := 1.5
## Biggest single sparkle. Larger drops fall as several.
@export var drop_size := 15
## How often a dinosaur leaves a Dino Pebble for the Academy.
@export var pebble_chance := 0.2
## Chances of Common, Rare, Epic and Legendary for each kind of luck. Eggs in one wave move along the list.
@export var egg_luck: Array[Vector4] = []
## Eggs in a wave before the next step of luck.
@export var eggs_per_luck := 2
@export var first_egg_luck := Vector4(0, 1, 0, 0)
@export var boss_egg_luck := Vector4(0, 0, 0.75, 0.25)

@export_group("Lumari")
@export var rarity_power: Array[float] = [1.0, 1.5, 2.5, 4.0]
@export var level_power := 0.25
@export var level_prices: Array[int] = [40, 100, 250, 600]
## A resting one adds this share to the Stardust Floppy scoops up, by rarity, times level.
@export var cheer_share: Array[float] = [0.01, 0.02, 0.05, 0.12]
## All of them together never add more.
@export var most_cheer := 0.5
@export var starting_stones := 3
@export var stone_prices: Array[int] = [300, 700, 1500]

@export_group("Glow Weather")
## Never before this wave, and always on it.
@export var weather_first_wave := 2
@export var first_weather: StringName
## On every later wave without a boss.
@export var weather_chance := 0.5
## How far into the wave it comes.
@export var weather_start_min := 15.0
@export var weather_start_max := 30.0
@export var weather_sec := 20.0
@export var stars_per_weather := 4
@export var star_spread_sec := 4.0
@export var star_fall_sec := 1.2
## How long a star waits for Floppy once it has landed.
@export var star_sec := 7.0
## What a star is worth when no Lumari on a stone can use its shimmer.
@export var star_burst_stardust := 50
## For an egg that pops during weather.
@export var shimmer_egg_chance := 0.25

@export_group("Floppy")
@export var hero_speed := 3.4
@export var hero_reach := 2.0
@export var hero_power := 12
@export var hero_interval := 0.6667
@export var collect_reach := 1.5
@export var bump_reach := 0.6
@export var dizzy_sec := 3.0
## After being dizzy, time to get away.
@export var steady_sec := 4.0
@export var hop_speed := 1.5
@export var word_reach := 1.5
@export var word_power := 80
@export var word_push := 1.0
@export var word_recharge_sec := 20.0
## In guard mode she leaves her spot for dinosaurs this close to it.
@export var guard_reach := 3.0

@export_group("The Dragon")
@export var fire_sleep_sec := 4.0

@export_group("Running")
## Time for a sparkle to fly to its target.
@export var sparkle_flight_sec := 0.22
## Longest slice of time the game moves in one frame, so a stutter can't skip things.
@export var max_step_sec := 0.1
@export var autosave_sec := 10.0
