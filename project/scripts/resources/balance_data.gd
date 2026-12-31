class_name BalanceData
extends Resource
## Numbers that shape the whole game. Times are in seconds, distances in tiles.

@export_group("A battle")
@export var pylon_lights := 20
## Lights left for 3 stars and for 2. A battle with a retry in it is worth 1.
@export var three_star_lights := 17
@export var two_star_lights := 10
## A wave tried again starts with at least this many lights.
@export var retry_lights := 10
## And with this much more Stardust each time.
@export var retry_stardust := 60
## How long the bubble pays for calling the next wave early, and the most it pays.
@export var early_sec := 15.0
@export var early_stardust := 30
## The pause between two groups of a wave.
@export var group_gap_sec := 2.0

@export_group("Bricks for the Academy")
@export var bricks_per_star := 10
## For winning without a new star.
@export var bricks_for_win := 5

@export_group("Stardust")
## How long Stardust waits for Floppy before it flies to the total by itself.
@export var drop_sec := 2.5
## Times its worth when she scoops it up.
@export var pick_up_bonus := 1.5
## Biggest single sparkle. Larger drops fall as several.
@export var drop_size := 15
## How often a dinosaur leaves a Dino Pebble for the Academy.
@export var pebble_chance := 0.2

@export_group("Towers")
## Times the power of tier 1, for each tier.
@export var tier_power: Array[float] = [1.0, 1.8, 3.0]
## Chances of a Common, Rare, Epic and Legendary glow.
@export var glow_luck := Vector4(0.6, 0.25, 0.11, 0.04)
## After this many Common glows in a battle and nothing else, the next is Rare or better.
@export var most_common_start := 2
## What each glow adds to the power.
@export var glow_power: Array[float] = [0.0, 0.05, 0.1, 0.15]
## The share of its Stardust that comes back when a Lumari is sent home.
@export var send_home_share := 0.7
@export var hatch_sec := 1.4

@export_group("Holding")
## How close a dinosaur has to come to be held.
@export var hold_reach := 0.7
## How long someone sits down once they are out of puff.
@export var dizzy_sec := 5.0
## How long it takes to get all of it back.
@export var catch_breath_sec := 8.0

@export_group("Glow Weather")
## Never before this wave, and always on it.
@export var weather_first_wave := 2
@export var first_weather: StringName
## On every later wave without a Dragon.
@export var weather_chance := 0.5
## How far into the wave it comes.
@export var weather_start_min := 8.0
@export var weather_start_max := 16.0
@export var weather_sec := 20.0
@export var stars_per_weather := 4
@export var star_spread_sec := 4.0
@export var star_fall_sec := 1.2
## How long a star waits for Floppy once it has landed.
@export var star_sec := 7.0
## What a star is worth when no tower can use its shimmer.
@export var star_burst_stardust := 20

@export_group("Floppy")
@export var hero_speed := 5.0
@export var hero_reach := 2.4
@export var hero_power := 9
@export var hero_interval := 0.6667
@export var hero_puff := 100.0
@export var collect_reach := 1.3
@export var hop_speed := 1.4
@export var word_reach := 2.4
@export var word_power := 80
@export var word_push := 1.5
@export var word_recharge_sec := 20.0

@export_group("Helper on Clover Path")
## Who comes to help Floppy once they are open and not staying home. Their puff, their pace and how often they send
## magic are their own, but tiles are smaller here than on an Expedition, so how far and how strong is not.
@export var helper: StringName = &"sydney"
@export var helper_reach := 3.75
@export var helper_power := 7.0
## For the ray of the Lumari who flies with them.
@export var helper_partner_power := 2.0
@export var helper_skill_reach := 3.75
@export var helper_skill_spread := 1.5
@export var helper_skill_power := 30.0
## They wait at least this far from the Ward Pylon and from where Floppy starts.
@export var helper_stands_off := 1.4

@export_group("The Dragon")
@export var fire_sleep_sec := 4.0

@export_group("Expeditions")
## How close a hero wakes a dinosaur, and everyone in its group.
@export var wake_reach := 5.0
## The least time between a dinosaur's bumps.
@export var bump_rest_sec := 1.4
## Only this many get ready to bump at once.
@export var most_bumping := 2
## How much of a bump is felt on the gentle setting.
@export var gentle_share := 0.6
## The share of their puff heroes get back each second while nobody chases them.
@export var calm_breath := 0.1
## The share a dizzy hero gets up with.
@export var get_up_share := 0.4
@export var lantern_reach := 2.2
@export var lantern_sec := 4.0
## The share of everyone's puff a lit lantern gives back.
@export var lantern_puff := 0.5
@export var crate_reach := 1.6

@export_group("Running")
## Time for a sparkle to fly to its target.
@export var sparkle_flight_sec := 0.22
## Longest slice of time the game moves in one frame, so a stutter can't skip things.
@export var max_step_sec := 0.1
@export var autosave_sec := 10.0
