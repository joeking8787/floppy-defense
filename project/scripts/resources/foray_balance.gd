class_name ForayBalance
extends Resource
## All the numbers of Seal-Light Forays. ForayGenerator makes a clearing for one visit from them.

## The easiest first. She calls them I, II and III.
@export var tiers: Array[ForayTier]
## Maps with spare spots, see ExpeditionData. Every tier can use every one of them.
@export var clearings: Array[ExpeditionData]
## In tiles, in a straight line.
@export var least_from_start := 10.0
@export var least_between_portals := 6.0


## Tiers count from 1.
func tier(number: int) -> ForayTier:
	return tiers[number - 1]
