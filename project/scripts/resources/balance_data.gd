class_name BalanceData
extends Resource
## Numbers that shape the pace of the whole game. Times are in seconds.

@export_group("Starting out")
@export var starting_stardust := 100
## The friend already asleep in the first nest of a new grove.
@export var first_friend: StringName
## The very first egg hatches quickly.
@export var first_hatch_sec := 10.0

@export_group("Waves")
@export var wave_rest_sec := 20.0
@export var wave_size_start := 4
@export var wave_size_step := 1
@export var wave_size_max := 16
@export var wave_blight_growth := 0.12
@export var spawn_interval_start := 3.0
@export var spawn_interval_step := 0.1
@export var spawn_interval_min := 1.5
## Stardust for a wave where nobody reached the Cozy Nook, times the wave number.
@export var safe_wave_bonus := 10

@export_group("Surprises")
@export_range(0.0, 1.0) var big_chance := 0.17
@export var big_multiplier := 1.5
@export_range(0.0, 1.0) var shimmer_chance := 0.067
@export var shimmer_multiplier := 4.0

@export_group("Rescues and nests")
## How long a rescued friend waits in a bubble before floating home alone.
@export var bubble_sec := 20.0
## A friend who goes home leaves this many seconds of what they would have earned.
@export var bubble_gift_sec := 5.0
@export var goodbye_gift_sec := 30.0
@export var starting_nests := 3
@export var nest_prices: Array[int] = []
@export var hedge_price := 10

@export_group("Sydney's shop")
@export var first_restock_sec := 120.0
@export var restock_interval_sec := 180.0

@export_group("While away")
@export var offline_rate_mult := 0.25
@export var offline_cap_sec := 7200.0
## Shorter breaks than this don't get a welcome back.
@export var offline_min_sec := 60.0

@export_group("Running")
## Time for a sparkle to fly from a Familiar to its target.
@export var sparkle_flight_sec := 0.28
## Longest slice of time the game moves in one frame, so a stutter can't skip things.
@export var max_step_sec := 0.1
@export var autosave_sec := 10.0
