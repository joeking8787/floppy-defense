class_name Weather
extends RefCounted
## Glow Weather: when it comes, and the wishing stars it drops beside the tower stones.
## Battle runs it during a wave and decides what happens when Floppy reaches a star.

signal came(kind: WeatherData)
signal cleared
signal star_fell(star: Star)
## Nobody reached it in time.
signal star_faded(star: Star)

## Stars land on grass this far from a stone.
const BESIDE_STONE := 1.5
## And at least this far from the path, the other stones and each other.
const CLEAR := 0.9
## Weather called from the test panel comes this soon.
const CALLED_SEC := 2.0


class Star:
	var kind: WeatherData
	var position: Vector2
	## Until it lands.
	var fall_left := 0.0
	## Until it fades, once it has landed.
	var left := 0.0

	func has_landed() -> bool:
		return fall_left <= 0


## Null while the sky is clear.
var kind: WeatherData
var stars: Array[Star] = []

var _balance: BalanceData
var _random: RandomNumberGenerator
var _next: WeatherData
var _starts_in := 0.0
var _left := 0.0
var _to_fall := 0
var _next_star_in := 0.0
var _called: WeatherData
var _curve: Curve2D
var _stones: PackedVector2Array


func _init(balance: BalanceData, random: RandomNumberGenerator, curve: Curve2D, stones: PackedVector2Array) -> void:
	_balance = balance
	_random = random
	_curve = curve
	_stones = stones


## Decides at the start of a wave whether weather will come, which one and when.
func plan(wave: int, has_boss: bool) -> void:
	_next = _pick(wave, has_boss)
	_starts_in = _random.randf_range(_balance.weather_start_min, _balance.weather_start_max)
	if _called:
		_next = _called
		_starts_in = CALLED_SEC
		_called = null


## What is on its way in this wave, or null.
func coming() -> WeatherData:
	return _next


## For the test panel: this weather comes in the next wave, whatever that wave is.
func call_for_next_wave(wanted: WeatherData) -> void:
	_called = wanted


func start(new_kind: WeatherData) -> void:
	_next = null
	kind = new_kind
	_left = _balance.weather_sec
	_to_fall = _balance.stars_per_weather
	_next_star_in = 0
	came.emit(kind)


func step(delta: float, floppy: Vector2) -> void:
	if _next:
		_starts_in -= delta
		if _starts_in <= 0:
			start(_next)
	for star: Star in stars.duplicate():
		if not star.has_landed():
			star.fall_left -= delta
			continue
		star.left -= delta
		if star.left <= 0:
			stars.erase(star)
			star_faded.emit(star)
	if not kind:
		return
	_left -= delta
	_next_star_in -= delta
	if _to_fall > 0 and _next_star_in <= 0:
		_to_fall -= 1
		_next_star_in += _balance.star_spread_sec
		_drop_star(floppy)
	if _left <= 0:
		kind = null
		cleared.emit()


## The wave is over.
func stop() -> void:
	_next = null
	for star in stars:
		star_faded.emit(star)
	stars.clear()
	if kind:
		kind = null
		cleared.emit()


func _pick(wave: int, has_boss: bool) -> WeatherData:
	if wave < _balance.weather_first_wave or has_boss:
		return null
	if wave == _balance.weather_first_wave:
		return Catalog.weather(_balance.first_weather)
	if _random.randf() >= _balance.weather_chance:
		return null
	var all := Catalog.weathers()
	var weights := PackedFloat32Array()
	for one in all:
		weights.append(one.likelihood)
	return all[_random.rand_weighted(weights)]


func _drop_star(floppy: Vector2) -> void:
	var places := _landing_places(floppy)
	if places.is_empty():
		return
	var star := Star.new()
	star.kind = kind
	star.position = places[_random.randi_range(0, places.size() - 1)]
	star.fall_left = _balance.star_fall_sec
	star.left = _balance.star_sec
	stars.append(star)
	star_fell.emit(star)


## Grass beside a stone, out of Floppy's reach, so she has to run for it.
func _landing_places(floppy: Vector2) -> Array[Vector2]:
	var places: Array[Vector2] = []
	for stone in _stones:
		for i in 12:
			var place := stone + Vector2.from_angle(TAU * i / 12) * BESIDE_STONE
			if place.y < Hero.TOP or not Hero.SCREEN.has_point(place) or floppy.distance_to(place) <= _balance.collect_reach:
				continue
			if _curve.get_closest_point(place).distance_to(place) < CLEAR:
				continue
			var crowded := func(other: Vector2) -> bool: return other.distance_to(place) < CLEAR
			if not Array(_stones).any(crowded) and not stars.any(func(star: Star) -> bool: return star.position.distance_to(place) < CLEAR):
				places.append(place)
	return places
