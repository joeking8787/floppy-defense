class_name Nook
extends RefCounted
## The Cozy Nook: nests where rescued friends live and make Stardust, and the total she can spend.

signal earned(amount: int)


class Nest:
	var friend: Friend
	## Stardust waiting to be scooped up.
	var heap := 0.0
	## The light went out, so the friend sleeps and makes nothing until Floppy comes by.
	var dim := false

	func rate() -> float:
		return friend.rate() if friend and not dim else 0.0


var balance: BalanceData
var stardust := 0
var nests: Array[Nest] = []


func _init(with_balance: BalanceData) -> void:
	balance = with_balance
	stardust = balance.starting_stardust
	for i in balance.starting_nests:
		nests.append(Nest.new())


func step(delta: float) -> void:
	for nest in nests:
		nest.heap += nest.rate() * delta


## Stardust made each second by everyone.
func rate() -> float:
	return nests.reduce(func(sum: float, nest: Nest) -> float: return sum + nest.rate(), 0.0)


func earn(amount: int) -> void:
	stardust += amount
	earned.emit(amount)


func spend(amount: int) -> bool:
	if stardust < amount:
		return false
	stardust -= amount
	return true


func scoop(nest: Nest) -> int:
	var amount := floori(nest.heap)
	nest.heap -= amount
	if amount > 0:
		earn(amount)
	return amount


## Settles a friend in a nest. Whoever lived there goes home and leaves a gift, which is returned.
func settle(friend: Friend, nest: Nest) -> int:
	var gift := 0
	if nest.friend:
		gift = floori(nest.heap) + goodbye_gift(nest.friend)
		earn(gift)
	nest.friend = friend
	nest.heap = 0
	nest.dim = false
	return gift


func goodbye_gift(friend: Friend) -> int:
	return ceili(friend.rate() * balance.goodbye_gift_sec)


func bubble_gift(friend: Friend) -> int:
	return ceili(friend.rate() * balance.bubble_gift_sec)


## Puts out the light in one nest. Returns null when there is nobody awake.
func dim_one(random: RandomNumberGenerator) -> Nest:
	var awake := nests.filter(func(nest: Nest) -> bool: return nest.friend and not nest.dim)
	if awake.is_empty():
		return null
	var nest: Nest = awake[random.randi_range(0, awake.size() - 1)]
	nest.dim = true
	return nest


## The price of one more nest, or 0 when there is no room.
func next_nest_price() -> int:
	var bought := nests.size() - balance.starting_nests
	return balance.nest_prices[bought] if bought < balance.nest_prices.size() else 0


func buy_nest() -> bool:
	var price := next_nest_price()
	if price == 0 or not spend(price):
		return false
	nests.append(Nest.new())
	return true


## What everyone made while the game was closed.
func made_while_away(seconds: float) -> int:
	if seconds < balance.offline_min_sec:
		return 0
	return floori(rate() * minf(seconds, balance.offline_cap_sec) * balance.offline_rate_mult)
