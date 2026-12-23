class_name Shop
extends RefCounted
## Sydney's Familiar House: a few of each portal-egg, with more after a while.

signal restocked

var balance: BalanceData
var stock: Dictionary[StringName, int] = {}
var restock_left := 0.0
var random := RandomNumberGenerator.new()


func _init(with_balance: BalanceData) -> void:
	balance = with_balance
	restock()
	restock_left = balance.first_restock_sec


func step(delta: float) -> void:
	restock_left -= delta
	if restock_left <= 0:
		restock()
		restocked.emit()


func restock() -> void:
	restock_left = balance.restock_interval_sec
	for id: StringName in Catalog.familiar_ids():
		var data := Catalog.familiar(id)
		stock[id] = data.restock_count if random.randf() < data.restock_odds else 0


func can_buy(data: FamiliarData, nook: Nook) -> bool:
	return stock.get(data.id, 0) > 0 and nook.stardust >= data.cost


func buy(data: FamiliarData, nook: Nook) -> bool:
	if not can_buy(data, nook):
		return false
	nook.spend(data.cost)
	stock[data.id] -= 1
	return true
