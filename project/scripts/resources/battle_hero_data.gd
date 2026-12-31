class_name BattleHeroData
extends Resource
## What one of Floppy's friends is like on Clover Path. Tiles are smaller there than on an Expedition, so how far and
## how strong they are is not the same. Everything that isn't here is as in their HeroData.

@export var id: StringName
## How many dinosaurs they can hold at once. Someone with 0 never stops any, but those who walk past close by tire them.
@export var holds := 0
## They start this far up the path from Floppy, unless they hold nobody: then they wait on a lookout beside the Ward Pylon.
@export var starts_ahead := 0.0
@export var reach := 1.2
@export var power := 10.0
@export var partner_mend := 0.0
@export var skill_reach := 1.9
@export var skill_spread := 1.5
@export var skill_power := 40.0
@export var skill_mend_spread := 0.0


## The hero with these numbers instead of their own.
func fit(hero: HeroData) -> HeroData:
	var fitted: HeroData = hero.duplicate()
	fitted.reach = reach
	fitted.power = power
	fitted.partner_mend = partner_mend
	fitted.skill_reach = skill_reach
	fitted.skill_spread = skill_spread
	fitted.skill_power = skill_power
	fitted.skill_mend_spread = skill_mend_spread
	return fitted
