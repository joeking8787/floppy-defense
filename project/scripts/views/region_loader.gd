class_name RegionLoader
extends RefCounted
## Has a region's pictures ready before Floppy gets there, and lets go of them once she is far away.
## They load one a frame, so walking stays smooth.

## Everything this region needs is here.
signal came(region: RegionData)
## It is far away now. Whatever still shows it has to go.
signal went(region: RegionData)

## In tiles from the region's edge. The screen shows about 25 to each side of her, and loading takes a second or two.
const COMES := 44.0
## A little further, so walking up and down the edge doesn't load it again and again.
const GOES := 60.0

var _map: MapData
var _held: Dictionary[RegionData, Array] = {}
var _waiting: Dictionary[RegionData, Array] = {}


func _init(map: MapData) -> void:
	_map = map


## Call it every frame with where she stands. `at_once` is for a dark screen, when nobody sees a pause.
func look(from: Vector2, at_once := false) -> void:
	for region in _map.regions:
		var far := region.distance_to(from)
		if region in _held:
			if far > GOES:
				_let_go(region)
		elif far <= COMES and not region.is_closed():
			_held[region] = []
			_waiting[region] = pictures(region)
	while _waiting:
		var region: RegionData = _waiting.keys()[0]
		if _waiting[region]:
			_held[region].append(load(_waiting[region].pop_back()))
		if _waiting[region].is_empty():
			_waiting.erase(region)
			came.emit(region)
		if not at_once:
			return


func has(region: RegionData) -> bool:
	return region in _held and region not in _waiting


## Its scenery and every building that stands in it.
func pictures(region: RegionData) -> Array[String]:
	var all := Scenery.pictures(region)
	if region.details:
		all.append(DetailsView.PICTURE)
	for building in Catalog.buildings():
		if _map.region_at(building.foot) == region and building.picture not in all:
			all.append(building.picture)
			if building.id == SpotView.COTTAGE:
				all.append_array(SpotView.wing_pictures())
	return all


func _let_go(region: RegionData) -> void:
	var was_whole := has(region)
	_held.erase(region)
	_waiting.erase(region)
	if was_whole:
		went.emit(region)
